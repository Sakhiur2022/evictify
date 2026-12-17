"""Noise-floor calibration for real-tick measurements:  python3 calibrate.py [--blocks 8] [--reps 20]

Measures the reference policy (seeds/dual_expert.h) against an IDENTICAL second build of itself over the train cells.
Any ratio != 1 is pure measurement noise (+ code-layout luck).  Result -> .cache/noise_floor.json:
   nf = max(|geomean - 1|, half-width of the 95% CI)   (fractional, e.g. 0.004 = 0.4%)
Differences between policies smaller than `nf` cannot be resolved: they are reported as TIES.
"""
import os, sys, tempfile, shutil, json
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import harness, suite, timing

DEFINES = ["-DBCACHE_EVOLVED", "-DBCACHE_LOOKUP_HASH"]
EXPERT = os.path.join(HERE, "seeds", "dual_expert.h")


def calibrate(blocks=8, reps=20, nbufs=None, cfgs=None, verbose=True, tune=True):
    nbufs = nbufs or suite.TRAIN_NBUF
    cfgs = cfgs or suite.TRAIN
    tmp = tempfile.mkdtemp(prefix="xv6cal_")
    try:
        cells = {}
        saved_cpu = os.environ.get("XV6_EVO_CPU")
        chosen = None
        if saved_cpu is None and tune:                      # no core forced by the user: probe them, take the quietest
            probe = harness.build_timed(tmp, "probe", nbufs[0], DEFINES, policy=EXPERT)
            chosen, res = timing.autotune_cpu(probe, cfgs[min(4, len(cfgs) - 1)][1])
            os.environ["XV6_EVO_CPU"] = str(chosen)
            if verbose:
                print("core probe (block-to-block spread, median ticks):  " +
                      "  ".join(f"cpu{c}:{v[0]:.2f}/{v[1]:.0f}" for c, v in sorted(res.items())))
                print(f"-> timing on cpu {chosen}")
        with timing.exclusive_pinned():
            for nb in nbufs:
                a = harness.build_timed(tmp, f"a{nb}", nb, DEFINES, policy=EXPERT)
                b = harness.build_timed(tmp, f"b{nb}", nb, DEFINES, policy=EXPERT)
                for name, cfg in cfgs:
                    cells[(name, nb)] = timing.measure_cell(a, b, cfg, blocks, reps)
        gm, lo, hi, ratios = timing.aggregate(cells)
        nf = max(abs(gm - 1), (hi - lo) / 2)
        worst = max(ratios.values(), key=lambda r: abs(r - 1))
        if saved_cpu is None:
            os.environ.pop("XV6_EVO_CPU", None)
        d = {"cpu_chosen_by_probe": chosen, "backend": harness.LAST_BACKEND, "nf": nf, "geomean": gm, "ci": [lo, hi], "worst_cell_ratio": worst, "cells": len(cells), "blocks": blocks,
             "reps": reps, "cpu": chosen if chosen is not None else timing.pick_cpu(), "governor": timing.governor()}
        timing.save_noise(d)
        if verbose:
            print(json.dumps(d, indent=2))
            print(f"\ntick source: {d['backend']}   cpu: {d['cpu']}   governor: {d['governor']}")
            print(f"noise floor nf = {100 * nf:.2f}%  (reference vs identical copy of itself)")
            if d["governor"] not in ("performance", "unknown"):
                print(f"WARNING: cpu governor is '{d['governor']}'; use `sudo cpupower frequency-set -g performance`")
            if nf > 0.03:
                print("WARNING: noise floor > 3%: close the browser/IDE, pin to an isolated core (XV6_EVO_CPU=N, boot with isolcpus=N), disable turbo.")
        return d
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


GUIDANCE = """
This machine is too noisy to resolve cpu-tick differences (noise floor {nf:.1f}% > {lim:.1f}% allowed). Options, best first:
  1. quiet it down and re-run:  close browsers/IDEs/VMs; plug in AC; `sudo cpupower frequency-set -g performance`;
     turbo off (Intel: echo 1 | sudo tee /sys/devices/system/cpu/intel_pstate/no_turbo); force a core: export XV6_EVO_CPU=<n>
     (`lscpu -e` lists cores; avoid E-cores and SMT siblings); counters: `sudo sysctl kernel.perf_event_paranoid=1` enables the
     quietest tick source (user-mode cycle counter; shown above as 'tick source').
  2. optimise on the exact axes only (misses, worst cell, policy bytes) and skip cpu:   XV6_EVO_AXES=miss,worst,mem bash evolve/run_evolution_gemini.sh ...
  3. accept the noise anyway (cpu differences below {nf:.1f}% are then reported as ties):  XV6_EVO_ACCEPT_NOISE=1 bash evolve/run_evolution_gemini.sh ...
"""

if __name__ == "__main__":
    a = sys.argv
    d = calibrate(int(a[a.index("--blocks") + 1]) if "--blocks" in a else 8, int(a[a.index("--reps") + 1]) if "--reps" in a else 20,
                  tune="--no-tune" not in a)
    lim = float(os.environ.get("XV6_EVO_NF_MAX", "0.05"))
    axes = os.environ.get("XV6_EVO_AXES", "miss,worst,cpu,mem").split(",")
    if d["nf"] > lim and "cpu" in axes and os.environ.get("XV6_EVO_ACCEPT_NOISE") != "1":
        print(GUIDANCE.format(nf=100 * d["nf"], lim=100 * lim))
        sys.exit(3)
