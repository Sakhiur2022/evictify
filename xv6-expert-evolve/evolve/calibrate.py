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


def calibrate(blocks=8, reps=20, nbufs=None, cfgs=None, verbose=True):
    nbufs = nbufs or suite.TRAIN_NBUF
    cfgs = cfgs or suite.TRAIN
    tmp = tempfile.mkdtemp(prefix="xv6cal_")
    try:
        cells = {}
        with timing.exclusive_pinned():
            for nb in nbufs:
                a = harness.build_timed(tmp, f"a{nb}", nb, DEFINES, policy=EXPERT)
                b = harness.build_timed(tmp, f"b{nb}", nb, DEFINES, policy=EXPERT)
                for name, cfg in cfgs:
                    cells[(name, nb)] = timing.measure_cell(a, b, cfg, blocks, reps)
        gm, lo, hi, ratios = timing.aggregate(cells)
        nf = max(abs(gm - 1), (hi - lo) / 2)
        worst = max(ratios.values(), key=lambda r: abs(r - 1))
        d = {"nf": nf, "geomean": gm, "ci": [lo, hi], "worst_cell_ratio": worst, "cells": len(cells), "blocks": blocks,
             "reps": reps, "cpu": timing.pick_cpu(), "governor": timing.governor()}
        timing.save_noise(d)
        if verbose:
            print(json.dumps(d, indent=2))
            print(f"\nnoise floor nf = {100 * nf:.2f}%  (reference vs identical copy of itself)")
            if d["governor"] not in ("performance", "unknown"):
                print(f"WARNING: cpu governor is '{d['governor']}'; use `sudo cpupower frequency-set -g performance`")
            if nf > 0.03:
                print("WARNING: noise floor > 3%: close the browser/IDE, pin to an isolated core (XV6_EVO_CPU=N, boot with isolcpus=N), disable turbo.")
        return d
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


if __name__ == "__main__":
    a = sys.argv
    calibrate(int(a[a.index("--blocks") + 1]) if "--blocks" in a else 8, int(a[a.index("--reps") + 1]) if "--reps" in a else 20)
