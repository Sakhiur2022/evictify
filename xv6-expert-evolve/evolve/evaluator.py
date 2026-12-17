"""OpenEvolve evaluator for the xv6 buffer-cache replacement policy.

    evaluate(program_path) -> EvaluationResult      (called by OpenEvolve for every candidate)
    python evaluator.py FILE.h [--heldout-off]       (manual check of one policy file)

Pipeline
  1. lint      (lint.py)   -- no hidden state, no forbidden calls, frame untouched
  2. sanity    -- compiles with -Wall -Werror, passes the `toy` and `safety` workloads
                  (safety pins one buffer and leaves one dirty: evicting either is fatal)
  3. TRAIN suite   (suite.TRAIN x TRAIN_NBUF)     -> combined_score
  4. HELDOUT suite (suite.HELDOUT x HELDOUT_NBUF) -> reported only (over-fitting detector)

Score (all against the hook-LRU seed in the SAME framework, identical hash lookup, request
sequences, cold start and unit costs):
  r_c       = T_lru(c) / T_policy(c)          modeled total cost ratio for cell c   (>1: better than LRU)
  speedup   = geometric mean of r_c over the cells
  mem_frac  = policy state bytes / cache data bytes (mean over cache sizes)
  combined  = speedup * (1 + W*mem_frac_LRU) / (1 + W*mem_frac_policy),   W = MEM_WEIGHT   (LRU seed == 1.0)
"""
import hashlib, json, math, os, sys, tempfile, shutil

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import harness, lint, suite

try:                                   # inside OpenEvolve
    from openevolve.evaluation_result import EvaluationResult
except Exception:                      # standalone use / tests without the package installed
    from dataclasses import dataclass, field

    @dataclass
    class EvaluationResult:
        metrics: dict
        artifacts: dict = field(default_factory=dict)

MEM_WEIGHT = float(os.environ.get("XV6_EVO_MEM_WEIGHT", "0.25"))   # 0 = ignore memory
DEFINES = ["-DBCACHE_EVOLVED", "-DBCACHE_LOOKUP_HASH"]
LRU_SEED = os.path.join(HERE, "seeds", "lru.h")
CACHE_DIR = os.path.join(HERE, ".cache")
# Feature dimensions used by config_gemini.yaml. OpenEvolve raises (and the whole run dies) when a program lacks one, failed programs
# included, so every failure result carries in-range neutral values (1.0 = LRU's miss ratio, 0.0 bytes of policy state).
FEATURES_NEUTRAL = {"miss_ratio_gm_train": 1.0, "mem_policy_pct_of_data": 0.0}
INFEASIBLE = {"combined_score": 0.0, "valid": 0.0, **FEATURES_NEUTRAL}
EXPERT_SEED = os.path.join(HERE, "seeds", "dual_expert.h")
EXPERT_REF = os.path.join(HERE, "expert_ref.json")
# XV6_EVO_FITNESS=raw      combined_score = memory-discounted speedup vs LRU (original behaviour)
# XV6_EVO_FITNESS=win_all  combined_score = min over TRAIN metrics of (candidate / expert); > 1.0 means the
#                          candidate beats the dual_expert seed on every one of them. Held-out is never part of
#                          the fitness (it stays an over-fitting detector); beat_expert.py checks it at the end.
FITNESS = os.environ.get("XV6_EVO_FITNESS", "raw")


def _gm(xs):
    return math.exp(sum(math.log(x) for x in xs) / len(xs))


def _fail(stage, msg, extra=None):
    m = dict(INFEASIBLE); m["failed_stage"] = {"lint": 1.0, "build": 2.0, "sanity": 3.0, "suite": 4.0, "internal": 5.0}[stage]
    a = {"error": f"{stage} failed", "details": msg[-2500:]}
    if extra: a.update(extra)
    return EvaluationResult(metrics=m, artifacts=a)


def _suite_runs(tmp, tag, policy, nbufs, cfgs):
    """-> {(name, nbuf): csv-dict}"""
    out = {}
    for nb in nbufs:
        exe = harness.build(tmp, f"{tag}_{nb}", nb, DEFINES, policy=policy)
        for name, cfg in cfgs:
            out[(name, nb)] = harness.run(exe, cfg)
    return out


def _baseline(tmp, which, policy=None):
    """Reference-policy results (default: the LRU seed) for a suite, cached on disk (keyed by the sources that determine them)."""
    policy = policy or LRU_SEED
    nbufs, cfgs = (suite.TRAIN_NBUF, suite.TRAIN) if which == "train" else (suite.HELDOUT_NBUF, suite.HELDOUT)
    h = hashlib.sha1()
    for p in (os.path.join(harness.SRC, "bio.c"), policy, os.path.join(HERE, "suite.py")):
        h.update(open(p, "rb").read())
    tag = "lru" if policy == LRU_SEED else "ref"
    key = os.path.join(CACHE_DIR, f"{tag}_{which}_{h.hexdigest()[:12]}.json")
    if os.path.exists(key):
        d = json.load(open(key))
        return {tuple([k.split("|")[0], int(k.split("|")[1])]): v for k, v in d.items()}
    res = _suite_runs(tmp, f"base_{which}", policy, nbufs, cfgs)
    os.makedirs(CACHE_DIR, exist_ok=True)
    tmpf = key + f".{os.getpid()}.tmp"
    json.dump({f"{k[0]}|{k[1]}": v for k, v in res.items()}, open(tmpf, "w"))
    os.replace(tmpf, key)
    return res


def _score(pol, base, nbufs, cfgs):
    rows, r_all, m_all, mg = [], [], [], []
    for nb in nbufs:
        for name, _ in cfgs:
            p, b = pol[(name, nb)], base[(name, nb)]
            r = b["total_us"] / p["total_us"]
            m = p["misses"] / b["misses"]
            r_all.append(r); m_all.append(m)
            mg.append((p["lookup_us"] + p["repl_us"]) / p["total_us"])
            rows.append((name, nb, r, m, p["misses"], b["misses"]))
    return dict(speedup=_gm(r_all), miss_ratio=_gm(m_all), worst=min(r_all), mgmt=sum(mg) / len(mg), rows=rows,
                wins=sum(1 for r in r_all if r > 1.0005), losses=sum(1 for r in r_all if r < 0.9995), n=len(r_all))


# ======================================================================================================
# PARETO mode (XV6_EVO_FITNESS=pareto): NO cost model.  Four axes, all measured, none assumed:
#   miss   exact miss counts (geomean over cells, relative to LRU), expert/candidate        > 1 : fewer misses
#   worst  exact worst cell (min over cells of LRU_misses / misses), candidate/expert       > 1 : no bad cell
#   cpu    REAL TSC ticks of the live request loop, paired + interleaved vs the expert,     > 1 : faster
#          expert/candidate; within the calibrated noise floor it counts as a tie
#   mem    exact policy-state bytes, expert/candidate                                       > 1 : less state
# fitness (combined_score) = min of the axis gains, so > 1.0 means better on every axis.
# XV6_EVO_AXES=miss,worst,cpu,mem  (subset) ; XV6_EVO_CPU_REQUIRE=tie|win  (tie: cpu may equal the expert within noise)
# ======================================================================================================
AXES = [a for a in os.environ.get("XV6_EVO_AXES", "miss,worst,cpu,mem").split(",") if a]
CPU_REQUIRE = os.environ.get("XV6_EVO_CPU_REQUIRE", "tie")
EVO_BLOCKS = int(os.environ.get("XV6_EVO_BLOCKS", "5"))
EVO_REPS = int(os.environ.get("XV6_EVO_REPS", "10"))
SCREEN = float(os.environ.get("XV6_EVO_SCREEN", "0.97"))      # exact axis already below this -> not worth timing
HELDOUT_TIMING = os.environ.get("XV6_EVO_HELDOUT_TIMING", "0") == "1"


def _suite_of(which):
    return (suite.TRAIN_NBUF, suite.TRAIN) if which == "train" else (suite.HELDOUT_NBUF, suite.HELDOUT)


def _exact_axes(pol, base_lru, base_exp, nbufs, cfgs):
    """Exact (counter-based) axes of `pol` vs the expert; all from the same framework runs."""
    mc, me, wc, we, rows = [], [], [], [], []
    for nb in nbufs:
        for name, _ in cfgs:
            p, b, e = pol[(name, nb)]["misses"], base_lru[(name, nb)]["misses"], base_exp[(name, nb)]["misses"]
            mc.append(p / b); me.append(e / b); wc.append(b / p); we.append(b / e)
            rows.append((name, nb, e / p, p, e, b))
    mem = _gm([base_exp[(cfgs[0][0], nb)]["mem_policy"] / max(1, pol[(cfgs[0][0], nb)]["mem_policy"]) for nb in nbufs])
    return {"miss": _gm(me) / _gm(mc), "worst": min(wc) / min(we), "mem": mem,
            "miss_ratio_vs_lru": _gm(mc), "worst_vs_lru": min(wc), "rows": rows}


def _noise():
    import calibrate, timing
    d = timing.load_noise()
    if d is None:
        d = calibrate.calibrate(blocks=6, reps=10, verbose=False)
    return d["nf"]


def _expert_timed(nb):
    """Timed build of the expert, cached on disk (built once, shared by every evaluation)."""
    h = hashlib.sha1()
    for p in (os.path.join(harness.SRC, "bio.c"), EXPERT_SEED, os.path.join(HERE, "csrc", "timing.c"),
              os.path.join(HERE, "csrc", "main_time.c"), os.path.join(HERE, "harness.py")):
        h.update(open(p, "rb").read())
    d = os.path.join(CACHE_DIR, "bin", h.hexdigest()[:12])
    exe = os.path.join(d, f"simt_{nb}")
    if not os.path.exists(exe):
        os.makedirs(d, exist_ok=True)
        t = tempfile.mkdtemp(prefix="xv6exp_")
        try:
            built = harness.build_timed(t, f"e{nb}", nb, DEFINES, policy=EXPERT_SEED)
            part = exe + f".{os.getpid()}.part"
            shutil.copy2(built, part)                       # copy (not rename): /tmp and the project may be different filesystems
            os.replace(part, exe)                           # atomic: same directory
        finally:
            shutil.rmtree(t, ignore_errors=True)
    return exe


def _cpu_axis(program_path, tmp, nbufs, cfgs, blocks, reps, nf):
    import timing
    cells = {}
    cand = {nb: harness.build_timed(tmp, f"c{nb}", nb, DEFINES, policy=program_path) for nb in nbufs}
    exp = {nb: _expert_timed(nb) for nb in nbufs}
    with timing.exclusive_pinned():
        for nb in nbufs:
            for name, cfg in cfgs:
                cells[(name, nb)] = timing.measure_cell(exp[nb], cand[nb], cfg, blocks, reps)
    gm, lo, hi, ratios = timing.aggregate(cells)
    if CPU_REQUIRE == "win":
        term = gm if lo > 1 else min(gm, 1.0) / (1 + nf)
    elif gm > 1 + nf:
        term = gm
    elif gm >= 1 - nf:
        term = 1.0
    else:
        term = gm / (1 - nf)
    return {"cpu": term, "cpu_gain": gm, "cpu_lo": lo, "cpu_hi": hi, "ratios": ratios, "cells": cells}


def _pareto(program_path, tmp, which, blocks, reps, do_timing, screen=True):
    nbufs, cfgs = _suite_of(which)
    pol = _suite_runs(tmp, f"p_{which}", program_path, nbufs, cfgs)
    ax = _exact_axes(pol, _baseline(tmp, which), _baseline(tmp, which, policy=EXPERT_SEED), nbufs, cfgs)
    out = dict(ax); out["timed"] = False
    reqs = {k: v["requests"] for k, v in pol.items()}
    exact_terms = [ax[a] for a in ("miss", "worst", "mem") if a in AXES]
    if do_timing and "cpu" in AXES and not (screen and exact_terms and min(exact_terms) < SCREEN):
        nf = _noise()
        c = _cpu_axis(program_path, tmp, nbufs, cfgs, blocks, reps, nf)
        out.update(c); out["timed"] = True; out["nf"] = nf
        import timing
        out["cycles_per_req"] = timing.cycles_per_request({k: [(r, cc) for r, cc in v] for k, v in c["cells"].items()}, reqs)
    out["fitness"] = min([out[a] for a in AXES if a in out] or [0.0])
    out["pol"] = pol
    return out


def _expert_ref():
    """Metrics of the expert seed (cached in expert_ref.json; delete the file to recompute)."""
    if os.path.exists(EXPERT_REF):
        return json.load(open(EXPERT_REF))
    r = evaluate(EXPERT_SEED, heldout=True, _raw=True)
    ref = {k: v for k, v in r.metrics.items() if isinstance(v, float)}
    json.dump(ref, open(EXPERT_REF + f".{os.getpid()}.tmp", "w"), indent=2)
    os.replace(EXPERT_REF + f".{os.getpid()}.tmp", EXPERT_REF)
    return ref


def win_all_ratios(m, ref):
    """candidate/expert ratios, each oriented so that > 1.0 means the candidate is better."""
    r = {"combined": m["combined_score_raw"] / ref["combined_score"],
         "speedup_train": m["speedup_gm_train"] / ref["speedup_gm_train"],
         "miss_train": ref["miss_ratio_gm_train"] / m["miss_ratio_gm_train"],
         "worst_train": m["worst_cell_speedup"] / ref["worst_cell_speedup"]}
    if "speedup_gm_heldout" in m and "speedup_gm_heldout" in ref:
        r["speedup_heldout"] = m["speedup_gm_heldout"] / ref["speedup_gm_heldout"]
        r["miss_heldout"] = ref["miss_ratio_gm_heldout"] / m["miss_ratio_gm_heldout"]
        r["worst_heldout"] = m["worst_cell_speedup_heldout"] / ref["worst_cell_speedup_heldout"]
    return r


def _evaluate_pareto(program_path, tmp, heldout):
    try:
        tr = _pareto(program_path, tmp, "train", EVO_BLOCKS, EVO_REPS, do_timing=True)
    except (harness.BuildError, harness.RunError) as e:
        return _fail("suite", str(e))
    m = {"combined_score": tr["fitness"], "valid": 1.0, "miss_gain_train": tr["miss"], "worst_gain_train": tr["worst"],
         "mem_gain_train": tr["mem"], "miss_ratio_gm_train": tr["miss_ratio_vs_lru"], "worst_cell_vs_lru": tr["worst_vs_lru"],
         "timed": 1.0 if tr["timed"] else 0.0}
    nbufs, cfgs = _suite_of("train")
    m["mem_policy_pct_of_data"] = 100 * sum(tr["pol"][(cfgs[0][0], nb)]["mem_policy"] / (nb * suite.BLOCK_BYTES) for nb in nbufs) / len(nbufs)
    art = {}
    if tr["timed"]:
        m.update({"cpu_gain_train": tr["cpu_gain"], "cpu_ci_lo": tr["cpu_lo"], "cpu_ci_hi": tr["cpu_hi"], "cpu_noise_floor": tr["nf"],
                  "cycles_per_request": tr["cycles_per_req"]})
        slow = sorted(tr["ratios"].items(), key=lambda kv: kv[1])[:5]
        art["slowest_cells_vs_expert"] = "workload | NBUF | cpu ratio expert/candidate (<1: candidate slower)\n" + \
            "\n".join(f"{k[0]} | {k[1]} | {v:.3f}" for k, v in slow)
    else:
        art["note"] = "exact axis below the screening threshold: not timed (fitness = weakest exact axis)"
    terms = {a: tr[a] for a in ("miss", "worst", "cpu", "mem") if a in AXES and a in tr}
    art["vs_expert"] = ("axis gain vs the expert (>1 better; fitness = min):\n" + "\n".join(f"{k}: {v:.4f}" for k, v in terms.items()) +
                        (f"\nweakest axis: {min(terms, key=terms.get)}" if terms else ""))
    art["worst_miss_cells"] = "workload | NBUF | miss gain expert/candidate | misses cand/expert/LRU\n" + "\n".join(
        f"{n} | {nb} | {g:.3f} | {p}/{e}/{b}" for n, nb, g, p, e, b in sorted(tr["rows"], key=lambda x: x[2])[:6])
    if heldout:
        try:
            ho = _pareto(program_path, tmp, "heldout", EVO_BLOCKS, EVO_REPS, do_timing=HELDOUT_TIMING, screen=False)
            m.update({"miss_gain_heldout": ho["miss"], "worst_gain_heldout": ho["worst"], "mem_gain_heldout": ho["mem"],
                      "miss_ratio_gm_heldout": ho["miss_ratio_vs_lru"]})
            if ho["timed"]:
                m["cpu_gain_heldout"] = ho["cpu_gain"]
        except (harness.BuildError, harness.RunError) as e:
            art["heldout_error"] = str(e)[-500:]
    return EvaluationResult(metrics=m, artifacts=art)


def _evaluate_checked(program_path, heldout=True, _raw=False):
    src = open(program_path).read()
    ref = open(LRU_SEED).read()
    # 1. lint ------------------------------------------------------------------------------
    probs = lint.check(src, frame_reference=ref)
    if probs:
        return _fail("lint", "\n".join(probs), {"hint": "See the ALLOWED INTERFACE comment at the top of the file."})
    tmp = tempfile.mkdtemp(prefix="xv6evo_")
    try:
        # 2. sanity ---------------------------------------------------------------------------
        try:
            exe = harness.build(tmp, "sanity", suite.SANITY_NBUF, DEFINES, policy=program_path)
        except harness.BuildError as e:
            return _fail("build", str(e))
        for label, cfg in (("toy", (0, 1, 1, 1, 1, 1)), ("safety", (6, 1, 1, 1, 1, 1))):
            try:
                harness.run(exe, cfg)
            except harness.RunError as e:
                return _fail("sanity", f"workload '{label}': {e}",
                             {"hint": "pol_victim must return a free buffer (use pol_cand_ok); hooks must not loop forever."})
        if FITNESS == "pareto" and not _raw:
            return _evaluate_pareto(program_path, tmp, heldout)
        # 3. train suite ----------------------------------------------------------------------
        try:
            pol_tr = _suite_runs(tmp, "tr", program_path, suite.TRAIN_NBUF, suite.TRAIN)
        except (harness.BuildError, harness.RunError) as e:
            return _fail("suite", str(e))
        tr = _score(pol_tr, _baseline(tmp, "train"), suite.TRAIN_NBUF, suite.TRAIN)
        mem_frac = sum(pol_tr[(suite.TRAIN[0][0], nb)]["mem_policy"] / (nb * suite.BLOCK_BYTES) for nb in suite.TRAIN_NBUF) / len(suite.TRAIN_NBUF)
        base_tr = _baseline(tmp, "train")
        mem_frac_lru = sum(base_tr[(suite.TRAIN[0][0], nb)]["mem_policy"] / (nb * suite.BLOCK_BYTES) for nb in suite.TRAIN_NBUF) / len(suite.TRAIN_NBUF)
        mem_factor = (1 + MEM_WEIGHT * mem_frac_lru) / (1 + MEM_WEIGHT * mem_frac)
        combined = tr["speedup"] * mem_factor
        metrics = {
            "combined_score": combined, "valid": 1.0,
            "speedup_gm_train": tr["speedup"], "miss_ratio_gm_train": tr["miss_ratio"],
            "worst_cell_speedup": tr["worst"], "cells_better_than_lru": float(tr["wins"]), "cells_worse_than_lru": float(tr["losses"]),
            "mem_policy_pct_of_data": 100 * mem_frac, "mgmt_share_pct": 100 * tr["mgmt"],
        }
        art = {"train_cells": "workload | NBUF | cost ratio vs LRU (>1 better) | misses policy/LRU\n" +
               "\n".join(f"{n} | {nb} | {r:.3f} | {pm}/{bm}" for n, nb, r, m, pm, bm in sorted(tr["rows"], key=lambda x: x[2])[:10]),
               "note": "10 worst training cells shown"}
        # 4. held-out -------------------------------------------------------------------------
        if heldout:
            try:
                pol_ho = _suite_runs(tmp, "ho", program_path, suite.HELDOUT_NBUF, suite.HELDOUT)
                ho = _score(pol_ho, _baseline(tmp, "heldout"), suite.HELDOUT_NBUF, suite.HELDOUT)
                metrics.update({"speedup_gm_heldout": ho["speedup"], "miss_ratio_gm_heldout": ho["miss_ratio"],
                                "worst_cell_speedup_heldout": ho["worst"],
                                "generalisation_gap": tr["speedup"] - ho["speedup"]})
                art["heldout_worst_cells"] = "\n".join(f"{n} | {nb} | {r:.3f}" for n, nb, r, m, pm, bm in sorted(ho["rows"], key=lambda x: x[2])[:5])
            except (harness.BuildError, harness.RunError) as e:
                art["heldout_error"] = str(e)[-500:]
        metrics["combined_score_raw"] = combined
        if FITNESS == "win_all" and not _raw:
            ref = _expert_ref()
            rat = win_all_ratios(metrics, ref)
            train_keys = ("combined", "speedup_train", "miss_train", "worst_train")
            metrics["combined_score"] = min(rat[k] for k in train_keys)
            for k, v in rat.items():
                metrics["vs_expert_" + k] = v
            art["vs_expert"] = ("ratio candidate/expert, >1 = better (fitness = min of the first four):\n" +
                                "\n".join(f"{k}: {v:.4f}" for k, v in rat.items()) +
                                f"\nweakest train metric: {min(train_keys, key=lambda k: rat[k])}")
        return EvaluationResult(metrics=metrics, artifacts=art)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def evaluate(program_path, heldout=True, _raw=False):
    """Entry point used by OpenEvolve. Never raises: an internal error becomes a failed result (with feature values) plus the traceback
    in the artifacts, so one broken evaluation cannot kill the run. (run_openevolve.py evaluates the seeds first, where such errors are loud.)"""
    try:
        return _evaluate_checked(program_path, heldout, _raw)
    except Exception:
        import traceback
        return _fail("internal", traceback.format_exc())


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    r = evaluate(sys.argv[1], heldout="--heldout-off" not in sys.argv)
    print(json.dumps(r.metrics, indent=2))
    for k, v in r.artifacts.items():
        print(f"--- {k}\n{v}")

