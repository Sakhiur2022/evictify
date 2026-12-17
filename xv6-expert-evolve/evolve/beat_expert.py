"""Final gate, NO cost model: does a policy beat seeds/dual_expert.h on every measured axis?

    python3 beat_expert.py PATH/best_program.h [--blocks 12] [--reps 20] [--strict-cpu] [--no-heldout-timing]
    (old modeled-cost version: beat_expert_modeled.py)

Axes (train and held-out suites; gain > 1 means better than the expert):
  misses   exact miss counts, geomean relative to LRU              (deterministic)
  worst    exact worst cell relative to LRU                          (deterministic)
  memory   exact bytes of policy state                               (deterministic)
  cpu      REAL TSC ticks of the live request loop, paired and interleaved with the expert, min-of-reps per block,
           95% bootstrap CI over blocks; "tie" when within the calibrated noise floor (run calibrate.py first)

Verdict:  BEATS    every exact axis better AND cpu significantly faster (CI above 1)
          DOMINATES  every exact axis better AND cpu not worse (tie within noise)       [default pass]
          TRADE-OFF  better on some axes, worse on others  ->  Pareto-incomparable, NOT a win
Exit code 0 on BEATS/DOMINATES (with --strict-cpu: BEATS only), 1 otherwise, 2 invalid policy.
"""
import json, os, shutil, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
os.environ["XV6_EVO_FITNESS"] = "pareto"
import evaluator, harness, lint, suite

a = sys.argv
if len(a) < 2:
    sys.exit(__doc__)
opt = lambda k, d: type(d)(a[a.index(k) + 1]) if k in a else d
blocks, reps = opt("--blocks", 12), opt("--reps", 20)
strict = "--strict-cpu" in a
path = a[1]

probs = lint.check(open(path).read(), frame_reference=open(evaluator.LRU_SEED).read())
if probs:
    print("INVALID (lint):", *probs, sep="\n  "); sys.exit(2)
tmp = tempfile.mkdtemp(prefix="xv6beat_")
verdicts = {}
try:
    nf = evaluator._noise()
    import timing
    _n = timing.load_noise() or {}
    print(f"cpu noise floor (expert vs itself): {100 * nf:.2f}%   tick source: {_n.get('backend', '?')}   governor: {timing.governor()}   pinned cpu: {timing.pick_cpu()}")
    for which in ("train", "heldout"):
        r = evaluator._pareto(path, tmp, which, blocks, reps, do_timing=(which == "train" or "--no-heldout-timing" not in a), screen=False)
        print(f"\n== {which.upper()} ==")
        g = {"misses (exact)": r["miss"], "worst cell (exact)": r["worst"], "policy memory (exact)": r["mem"]}
        for k, v in g.items():
            print(f"  {k:24s} gain {v:8.4f}   {'BETTER' if v > 1 else ('same' if v == 1 else 'WORSE')}")
        v = {k: ("BETTER" if x > 1 else "SAME" if x == 1 else "WORSE") for k, x in g.items()}
        if r["timed"]:
            lo, hi, gm = r["cpu_lo"], r["cpu_hi"], r["cpu_gain"]
            cv = "BETTER" if lo > 1 and gm > 1 + nf else ("WORSE" if hi < 1 and gm < 1 - nf else "TIE")
            print(f"  {'cpu ticks (measured)':24s} gain {gm:8.4f}   95% CI [{lo:.4f}, {hi:.4f}]   {cv}   ({r['cycles_per_req']:.1f} cycles/request)")
            v["cpu"] = cv
        else:
            print("  cpu ticks: not measured for this suite")
        verdicts[which] = v
finally:
    shutil.rmtree(tmp, ignore_errors=True)

allv = [x for v in verdicts.values() for x in v.values()]
exact_ok = all(x == "BETTER" for v in verdicts.values() for k, x in v.items() if k != "cpu")
cpu = [v["cpu"] for v in verdicts.values() if "cpu" in v]
if exact_ok and cpu and all(c == "BETTER" for c in cpu):
    res = "BEATS THE EXPERT on every axis, train and held-out"
elif exact_ok and cpu and all(c in ("BETTER", "TIE") for c in cpu):
    res = "DOMINATES THE EXPERT (better on every exact axis, cpu equal or better within noise)"
elif "WORSE" in allv and "BETTER" in allv:
    res = "TRADE-OFF: better on some axes, worse on others (Pareto-incomparable; not a win)"
else:
    res = "does NOT beat the expert"
print("\nRESULT:", res)
sys.exit(0 if res.startswith(("BEATS", "DOMINATES")) and (not strict or res.startswith("BEATS")) else 1)
