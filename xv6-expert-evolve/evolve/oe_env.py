"""Find and import the OpenEvolve that ships in  <project>/third_party/openevolve  WITHOUT modifying it.

* No `pip install -e` needed (that would write egg-info into third_party): the package directory is put on sys.path.
* Bytecode writing is disabled, so no __pycache__ appears inside third_party.
* If that copy has no openevolve/__init__.py (it then imports as an empty "namespace package" and openevolve-run.py dies with
  "cannot import name 'EvolutionFailedError' from 'openevolve' (unknown location)"), the missing root exports are attached in memory.
* Config keys the bundled OpenEvolve does not know are dropped from the *resolved* config copy (with a warning), so this
  evolve/ folder keeps working with older or newer OpenEvolve versions.
Override the location with:  export OPENEVOLVE_DIR=/path/to/openevolve   (the folder that contains openevolve-run.py)
"""
import dataclasses, importlib, os, re, sys, typing

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)


def find_openevolve():
    cands = [os.environ.get("OPENEVOLVE_DIR", ""), os.path.join(ROOT, "third_party", "openevolve")]
    for c in cands:
        if c and os.path.isfile(os.path.join(c, "openevolve", "cli.py")):
            return os.path.abspath(c)
    return None


def import_openevolve():
    """-> (openevolve module, directory it was loaded from or None if it came from site-packages)."""
    sys.dont_write_bytecode = True
    os.environ["PYTHONDONTWRITEBYTECODE"] = "1"
    d = find_openevolve()
    if d:
        if d not in sys.path:
            sys.path.insert(0, d)
        pp = os.environ.get("PYTHONPATH", "")
        if d not in pp.split(os.pathsep):                     # inherited by evaluation worker processes
            os.environ["PYTHONPATH"] = d + (os.pathsep + pp if pp else "")
    try:
        oe = importlib.import_module("openevolve")
    except ImportError as e:
        name = getattr(e, "name", None)
        if isinstance(e, ModuleNotFoundError) and name and name.split(".")[0] != "openevolve":
            raise SystemExit(f"OpenEvolve needs the python package '{name}', which is not installed in this environment ({sys.executable}).\n"
                             f"  fix:  pip install -r {os.path.join(HERE, 'requirements.txt')}      (or: bash evolve/setup_env.sh)")
        raise SystemExit(f"cannot import openevolve ({e}).\n  looked in: {d or '(no third_party/openevolve found; set OPENEVOLVE_DIR)'}")
    if d and not os.path.abspath(getattr(oe, "__file__", None) or "").startswith(d) and getattr(oe, "__file__", None):
        print(f"WARNING: openevolve was imported from {oe.__file__}, not from {d} (a pip-installed copy shadows it)", file=sys.stderr)
    if getattr(oe, "__file__", None) is None:                 # namespace package: that copy lacks openevolve/__init__.py
        _attach_root_exports(oe, d)
    return oe, d


def _attach_root_exports(oe, d):
    ver = "unknown (no _version.py)"
    try:
        m = re.search(r'__version__\s*=\s*["\']([^"\']+)', open(os.path.join(d, "openevolve", "_version.py")).read())
        ver = m.group(1) if m else ver
    except OSError:
        pass
    oe.__version__ = ver
    ctl = importlib.import_module("openevolve.controller")
    oe.OpenEvolve = ctl.OpenEvolve
    oe.EvolutionFailedError = getattr(ctl, "EvolutionFailedError", RuntimeError)
    for mod, name in (("openevolve.config", "Config"), ("openevolve.evaluation_result", "EvaluationResult")):
        try:
            setattr(oe, name, getattr(importlib.import_module(mod), name))
        except Exception:
            pass
    oe._root_exports_shimmed = True


def describe(oe, d):
    shim = " (root exports attached in memory: that copy has no __init__.py)" if getattr(oe, "_root_exports_shimmed", False) else ""
    return f"openevolve {getattr(oe, '__version__', '?')} from {d or os.path.dirname(oe.__file__)}{shim}"


# ---------------------------------------------------------------------------------------------------------------
def _unwrap_optional(t):
    if typing.get_origin(t) is typing.Union:
        args = [a for a in typing.get_args(t) if a is not type(None)]
        if len(args) == 1:
            return args[0]
    return t


def prune_unknown(d, cls, path="", dropped=None):
    """Return a copy of dict `d` without keys that dataclass `cls` (recursively) does not have."""
    dropped = [] if dropped is None else dropped
    try:
        hints = typing.get_type_hints(cls)
    except Exception:
        return d, dropped                                   # cannot introspect: leave untouched
    out = {}
    for k, v in d.items():
        if k not in hints:
            dropped.append(path + k)
            continue
        t = _unwrap_optional(hints[k])
        if isinstance(v, dict) and dataclasses.is_dataclass(t):
            v, _ = prune_unknown(v, t, path + k + ".", dropped)
        elif isinstance(v, list) and typing.get_origin(t) in (list, typing.List):
            inner = _unwrap_optional((typing.get_args(t) or (None,))[0])
            if dataclasses.is_dataclass(inner):
                v = [prune_unknown(x, inner, f"{path}{k}[].", dropped)[0] if isinstance(x, dict) else x for x in v]
        out[k] = v
    return out, dropped
