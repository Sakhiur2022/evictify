"""Preflight for the Gemini/OpenEvolve run.   python3 evolve/oe_check.py [--config FILE] [--no-api] [--chat]

Checks (nothing is modified, nothing in third_party is written):
  1 OpenEvolve found + importable from third_party, version
  2 python dependencies
  3 project files and gcc
  4 config keys known to THIS OpenEvolve, config loads with its own Config class
  5 API key present; Gemini endpoint reachable; the configured model names exist for your key (suggests/auto-picks otherwise)
"""
import json, os, re, shutil, sys, urllib.error, urllib.request
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import oe_env

DEFAULT_CONFIG = os.path.join(HERE, "config_gemini.yaml")
DEPS = ["openai", "yaml", "numpy", "tqdm", "flask", "dacite", "cloudpickle"]
PIP_NAMES = {"yaml": "pyyaml"}
_BAD = ("lite", "image", "tts", "audio", "live", "embedding", "vision", "exp", "thinking", "customtools", "computer",
        "robotics", "native", "learnlm", "gemma", "aqa", "imagen", "veo")


def ok(msg): print(f"  [ok]   {msg}")
def warn(msg): print(f"  [warn] {msg}")
def bad(msg): print(f"  [FAIL] {msg}")


def list_models(api_base, key, timeout=25):
    """-> (ids or None, error text). Works with the Google OpenAI-compatible endpoint (ids come as 'models/<name>')."""
    req = urllib.request.Request(api_base.rstrip("/") + "/models", headers={"Authorization": f"Bearer {key}"})
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r:
            data = json.load(r)
    except urllib.error.HTTPError as e:
        return None, f"HTTP {e.code}: {e.read()[:200].decode('utf8', 'replace')}"
    except Exception as e:
        return None, f"{type(e).__name__}: {e}"
    ids = [(m.get("id") or m.get("name") or "").replace("models/", "") for m in data.get("data", data.get("models", []))]
    return [i for i in ids if i], None


def pick_models(available):
    """Newest non-lite/non-preview-of-lesser-version Gemini pro and flash model among `available`."""
    best = {}
    for i in available:
        m = re.match(r"gemini-(\d+(?:\.\d+)?)-(pro|flash)(.*)$", i)
        if not m or any(b in i for b in _BAD):
            continue
        ver, kind, suffix = float(m.group(1)), m.group(2), m.group(3)
        stable = not re.search(r"preview|\d{2}-\d{2}|\d{3}$", suffix)
        score = (ver, stable, -len(suffix))
        if kind not in best or score > best[kind][0]:
            best[kind] = (score, i)
    return best.get("pro", (None, None))[1], best.get("flash", (None, None))[1]


def check_models(cfg, key, auto=True, chat=False):
    """Verify cfg['llm']['models'] against the endpoint; replace unavailable names (when auto). Returns list of problems."""
    llm = cfg["llm"]
    ids, err = list_models(llm["api_base"], key)
    if ids is None:
        warn(f"could not list models at {llm['api_base']}: {err}")
        if "HTTP 401" in err or "HTTP 403" in err or "HTTP 400" in err:
            bad("the API key was rejected (check that OPENAI_API_KEY holds your Google AI Studio key)")
            return ["key"]
        if not err.startswith("HTTP"):                      # DNS / connection refused / timeout: every LLM call would fail and retry for minutes
            bad(f"cannot reach {llm['api_base']} ({err}). Check your network/proxy, or pass --no-api to skip this check")
            return ["network"]
        warn("endpoint answered but does not list models: continuing with the configured model names")
        return []
    ok(f"endpoint reachable, {len(ids)} models visible to this key")
    pro, fast = pick_models(ids)
    problems = []
    for m in llm["models"]:
        if m["name"] in ids:
            ok(f"model '{m['name']}' available")
            continue
        repl = pro if "pro" in m["name"] else fast if "flash" in m["name"] else (pro or fast)
        if auto and repl:
            warn(f"model '{m['name']}' is NOT available for this key -> using '{repl}' instead (set XV6_EVO_AUTO_MODELS=0 to disable)")
            m["name"] = repl
        else:
            bad(f"model '{m['name']}' is not available for this key; available gemini ids: " +
                ", ".join(sorted(i for i in ids if i.startswith('gemini'))[:25]))
            problems.append(m["name"])
    if chat and not problems:
        for m in llm["models"]:
            body = json.dumps({"model": m["name"], "messages": [{"role": "user", "content": "reply with: ok"}], "max_tokens": 64}).encode()
            req = urllib.request.Request(llm["api_base"].rstrip("/") + "/chat/completions", data=body,
                                         headers={"Authorization": f"Bearer {key}", "Content-Type": "application/json"})
            try:
                with urllib.request.urlopen(req, timeout=60) as r:
                    ok(f"chat ping '{m['name']}': {json.load(r)['choices'][0]['message']['content'][:30]!r}")
            except Exception as e:
                bad(f"chat ping '{m['name']}' failed: {e}"); problems.append(m["name"])
    return problems


def run_checks(config=DEFAULT_CONFIG, api=True, chat=False, auto=True):
    """-> (ok?, cfg dict pruned for this OpenEvolve and with checked model names)."""
    import yaml
    fails = 0
    print(f"python {sys.version.split()[0]}")
    print("1) OpenEvolve")
    oe, d = oe_env.import_openevolve()
    ok(oe_env.describe(oe, d))
    print("2) python packages")
    missing = []
    for mod in DEPS:
        try: __import__(mod)
        except ImportError: missing.append(mod)
    if missing:
        bad("missing: " + ", ".join(missing) + "   ->  pip install -r evolve/requirements.txt"); fails += 1
    else:
        ok("all dependencies importable")
    print("3) project files")
    for f in ("bio.c", "policy_evolve.h", "bcsim/stubs.c", "bcsim/main.c", "bcsim/defs.h", "evolve/evaluator.py", "evolve/seeds/dual_expert.h",
              "evolve/seeds/gclock8.h", "evolve/seeds/clock_nr.h", "evolve/csrc/timing.c", "evolve/csrc/main_time.c"):
        if not os.path.exists(os.path.join(oe_env.ROOT, f)):
            bad(f"missing {f}"); fails += 1
    if not shutil.which("gcc"):
        bad("gcc not found (sudo apt install gcc)"); fails += 1
    else:
        ok("project files and gcc present")
    print("4) config")
    cfg = yaml.safe_load(open(config))
    try:
        from openevolve.config import Config
        cfg, dropped = oe_env.prune_unknown(cfg, Config)
        for k in dropped:
            warn(f"this OpenEvolve has no config key '{k}': dropped from the resolved config (evolve/lint.py still enforces the EVOLVE-block frame)")
        ok(f"{os.path.basename(config)} keys match this OpenEvolve ({len(dropped)} dropped)")
    except Exception as e:
        bad(f"could not inspect the OpenEvolve Config class: {e}"); fails += 1
    print("5) Gemini API")
    key = os.environ.get("OPENAI_API_KEY") or os.environ.get("GEMINI_API_KEY")
    if not key:
        bad("OPENAI_API_KEY not set (OpenEvolve reads that name; put your Google AI Studio key in it)"); fails += 1
    elif api:
        if check_models(cfg, key, auto=auto, chat=chat):
            fails += 1
    else:
        warn("API check skipped (--no-api)")
    print("\nPREFLIGHT " + ("FAILED" if fails else "OK"))
    return fails == 0, cfg


if __name__ == "__main__":
    a = sys.argv
    cfgp = a[a.index("--config") + 1] if "--config" in a else DEFAULT_CONFIG
    good, _ = run_checks(cfgp, api="--no-api" not in a, chat="--chat" in a, auto=os.environ.get("XV6_EVO_AUTO_MODELS", "1") != "0")
    sys.exit(0 if good else 1)
