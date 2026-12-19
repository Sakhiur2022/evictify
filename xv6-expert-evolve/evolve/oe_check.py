"""Preflight for the Gemini/OpenEvolve run.   python3 evolve/oe_check.py [--config FILE] [--no-api] [--no-chat]

Checks (nothing is modified, nothing in third_party is written):
  1 OpenEvolve found + importable from third_party, version
  2 python dependencies
  3 project files and gcc
  4 config keys known to THIS OpenEvolve, config loads with its own Config class
  5 API key present; Gemini endpoint reachable; every configured model answers a 1-token chat request (otherwise the next-best
    model that does is used, or the exact server error is shown)
"""
import json, os, re, shutil, sys, time, urllib.error, urllib.request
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


def _score(i):
    """(kind, sort key) for a usable gemini pro/flash id, else None. Higher key = newer / more stable."""
    m = re.match(r"gemini-(\d+(?:\.\d+)?)-(pro|flash)(.*)$", i)
    if not m or any(b in i for b in _BAD):
        return None
    suffix = m.group(3)
    stable = not re.search(r"preview|\d{2}-\d{2}|\d{3}$", suffix)
    return m.group(2), (float(m.group(1)), stable, -len(suffix))


def rank_models(available, kind):
    """Gemini `kind` ('pro'|'flash') ids, best first (newest version, stable before preview)."""
    sc = [(_score(i)[1], i) for i in available if _score(i) and _score(i)[0] == kind]
    return [i for _, i in sorted(sc, reverse=True)]


def pick_models(available):
    p, f = rank_models(available, "pro"), rank_models(available, "flash")
    return (p[0] if p else None), (f[0] if f else None)


def chat_ping(api_base, key, model, timeout=90, effort=None):
    """One tiny real chat request. -> (ok, detail) ; detail carries the server's error body on failure."""
    payload = {"model": model, "messages": [{"role": "user", "content": "reply with: ok"}], "max_tokens": 512}
    if effort:
        payload["reasoning_effort"] = effort                 # the same parameter OpenEvolve will send
    body = json.dumps(payload).encode()
    req = urllib.request.Request(api_base.rstrip("/") + "/chat/completions", data=body,
                                 headers={"Authorization": f"Bearer {key}", "Content-Type": "application/json"})
    for attempt in (0, 1):
        try:
            with urllib.request.urlopen(req, timeout=timeout) as r:
                d = json.load(r)
            return True, (d["choices"][0]["message"].get("content") or "")[:30]
        except urllib.error.HTTPError as e:
            txt = re.sub(r"\s+", " ", e.read()[:400].decode("utf8", "replace"))
            if e.code == 429 and attempt == 0:
                time.sleep(8)                                # maybe just a per-minute burst: try once more
                continue
            hint = ""
            if e.code == 429:
                hint = "   [quota/rate limit: the model exists but this key has no (or no more) quota for it: free tier often has none for *pro* models]"
            elif e.code == 404 and "no longer available" in txt:
                hint = "   [retired model: use a newer one]"
            return False, f"HTTP {e.code}: {txt}{hint}"
        except Exception as e:
            return False, f"{type(e).__name__}: {e}"
    return False, "unreachable"


def _working_name(api_base, key, name, effort=None):
    """Try `name` with the configured reasoning_effort, then the 'models/'-prefixed form.
    -> (usable name or None, detail/last error, effort_rejected: True if it only worked WITHOUT reasoning_effort)."""
    first_err = ""
    for cand in (name, name if name.startswith("models/") else "models/" + name):
        good, detail = chat_ping(api_base, key, cand, effort=effort)
        if good:
            return cand, detail, False
        first_err = first_err or detail
        if effort and detail.startswith("HTTP 400") and re.search(r"reason|effort|thinking", detail, re.I):
            good, detail2 = chat_ping(api_base, key, cand, effort=None)     # the model rejects the parameter itself
            if good:
                return cand, detail2, True
    return None, first_err, False


def check_models(cfg, key, auto=True, chat=True):
    """Verify every configured model by LISTING and by a real 1-token chat request (a listed model can still be retired or
    uncallable, which shows up as a 404 only on chat). Unusable ones are replaced, when auto, by the next-best model that answers."""
    llm = cfg["llm"]
    base = llm["api_base"]
    ids, err = list_models(base, key)
    if ids is None:
        warn(f"could not list models at {base}: {err}")
        if "HTTP 401" in err or "HTTP 403" in err or "HTTP 400" in err:
            bad("the API key was rejected (check that OPENAI_API_KEY holds your Google AI Studio key)")
            return ["key"]
        if not err.startswith("HTTP"):                      # DNS / connection refused / timeout: every LLM call would fail and retry for minutes
            bad(f"cannot reach {base} ({err}). Check your network/proxy, or pass --no-api to skip this check")
            return ["network"]
        warn("endpoint answered but does not list models: continuing with the configured model names")
        ids = []
    else:
        ok(f"endpoint reachable, {len(ids)} models visible to this key")
    problems, tried_bad = [], set()
    effort = llm.get("reasoning_effort")
    dropped_effort = False
    for m in llm["models"]:
        name = m["name"]
        kind = "pro" if "pro" in name else "flash" if "flash" in name else None
        if chat:
            use, detail, rej = _working_name(base, key, name, effort)
            dropped_effort = dropped_effort or rej
            if use:
                if use != name:
                    warn(f"model '{name}' only works as '{use}': using that")
                    m["name"] = use
                ok(f"chat ping '{m['name']}': {detail!r}")
                continue
            tried_bad.add(name)
            warn(f"chat ping '{name}' FAILED: {detail}")
            if not auto:
                bad(f"model '{name}' is not usable (XV6_EVO_AUTO_MODELS=0: not replacing it)"); problems.append(name); continue
            pool = rank_models(ids, "pro") + rank_models(ids, "flash") if kind != "flash" else rank_models(ids, "flash")
            cands = [c for c in pool if c not in tried_bad][:6]          # a failing pro slot falls back to the best flash models
            for c in cands:
                use, d2, rej = _working_name(base, key, c, effort)
                dropped_effort = dropped_effort or rej
                if use:
                    warn(f"-> using '{use}' instead of '{name}' (it answered: {d2!r})")
                    m["name"] = use
                    break
                tried_bad.add(c)
                warn(f"   candidate '{c}' also failed: {d2}")
            else:
                bad(f"no working replacement found for '{name}'. Test by hand to see the exact error:\n"
                    f"        curl -s -i {base.rstrip('/')}/chat/completions -H \"Authorization: Bearer $OPENAI_API_KEY\" "
                    f"-H 'Content-Type: application/json' -d '{{\"model\":\"MODEL\",\"messages\":[{{\"role\":\"user\",\"content\":\"hi\"}}],\"max_tokens\":50}}'\n"
                    f"        gemini ids your key can list: " + ", ".join(sorted(i for i in ids if i.startswith("gemini"))[:30]))
                problems.append(name)
        elif name in ids:
            ok(f"model '{name}' listed")
        else:
            repl = (rank_models(ids, kind) or [None])[0] if kind else None
            if auto and repl:
                warn(f"model '{name}' is NOT listed for this key -> using '{repl}'"); m["name"] = repl
            else:
                bad(f"model '{name}' is not listed for this key"); problems.append(name)
    if dropped_effort:
        warn(f"a model rejected reasoning_effort='{effort}': removed it from the resolved config. Without it Gemini may spend most of max_tokens on "
             "hidden thinking and cut the code off (watch for 'cut off at the token limit' warnings)")
        llm.pop("reasoning_effort", None)
        for m in llm["models"]:
            m.pop("reasoning_effort", None)
    elif effort and chat:
        ok(f"reasoning_effort='{effort}' accepted (caps hidden thinking so the answer is not truncated)")
    merged = {}
    for m in llm["models"]:                                 # two slots may have ended on the same model: one entry, summed weight
        if m["name"] in merged:
            merged[m["name"]]["weight"] = merged[m["name"]].get("weight", 1.0) + m.get("weight", 1.0)
        else:
            merged[m["name"]] = m
    if len(merged) != len(llm["models"]):
        warn("both model slots resolved to the same model: merged into one entry")
        llm["models"] = list(merged.values())
    return problems


def run_checks(config=DEFAULT_CONFIG, api=True, chat=True, auto=True):
    """-> (ok?, cfg dict pruned for this OpenEvolve and with checked model names)."""
    import yaml
    fails = 0
    print(f"python {sys.version.split()[0]}")
    print("1) python packages")
    missing = []
    for mod in DEPS:
        try: __import__(mod)
        except ImportError: missing.append(PIP_NAMES.get(mod, mod))
    if missing:
        bad("missing: " + ", ".join(missing) + f"   ->  pip install -r {os.path.join(HERE, 'requirements.txt')}   (or: bash evolve/setup_env.sh)")
        print("\nPREFLIGHT FAILED (install the packages above first)")
        return False, None
    ok("all dependencies importable")
    print("2) OpenEvolve")
    oe, d = oe_env.import_openevolve()
    ok(oe_env.describe(oe, d))
    print("3) project files")
    for f in ("bio.c", "policy_evolve.h", "bcsim/stubs.c", "bcsim/main.c", "bcsim/defs.h", "evolve/evaluator.py", "evolve/seeds/dual_expert.h",
              "evolve/seeds/gclock8.h", "evolve/seeds/clock_nr.h", "evolve/csrc/timing.c", "evolve/csrc/main_time.c"):
        if not os.path.exists(os.path.join(oe_env.ROOT, f)):
            bad(f"missing {f}"); fails += 1
    if not shutil.which("gcc"):
        bad("gcc not found (sudo apt install gcc)"); fails += 1
    else:
        ok("project files and gcc present")
    try:
        par = int(open("/proc/sys/kernel/perf_event_paranoid").read().strip())
        if par <= 2:
            ok(f"perf counters allowed (paranoid={par}): cpu ticks use the quietest source if the CPU exposes a PMU (not in most VMs)")
        else:
            warn(f"perf counters blocked (kernel.perf_event_paranoid={par}): cpu ticks use thread CPU time instead. For the quietest source: "
                 "sudo sysctl kernel.perf_event_paranoid=1")
    except (OSError, ValueError):
        warn("cannot read perf_event_paranoid (not Linux?): cpu ticks use thread CPU time or the TSC")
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
    good, _ = run_checks(cfgp, api="--no-api" not in a, chat="--no-chat" not in a, auto=os.environ.get("XV6_EVO_AUTO_MODELS", "1") != "0")
    sys.exit(0 if good else 1)
