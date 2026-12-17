"""Sanity checks for the real-tick layer (run before trusting cpu numbers):  python3 selftest_timing.py
 1. the timed build reproduces the plain build's counters exactly (the patch does not change behaviour)
 2. the timed build really skips only the per-request debug check (cycles/request is small, not O(NBUF))
 3. identical code measured against itself is a tie; a deliberately slower policy with identical decisions is detected
"""
import os, sys, tempfile, shutil, statistics
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import harness, suite, timing
D = ["-DBCACHE_EVOLVED", "-DBCACHE_LOOKUP_HASH"]
EXP = os.path.join(HERE, "seeds", "dual_expert.h")
tmp = tempfile.mkdtemp(prefix="xv6tst_")
try:
    cfg = suite.TRAIN[4][1]
    plain = harness.run(harness.build(tmp, "p", 60, D, policy=EXP), cfg)
    exe = harness.build_timed(tmp, "t", 60, D, policy=EXP)
    csv, t = harness.run_timed(exe, cfg, 10)
    assert all(csv[k] == plain[k] for k in plain), "timed build changes the counters"
    print("1. timed build == plain build counters: OK")
    cpr = min(t) / csv["requests"]
    assert cpr < 1000, f"cycles/request {cpr:.0f}: debug check not skipped?"
    print(f"2. cycles per request {cpr:.0f}: OK")
    src = open(EXP).read()
    slow = src.replace("  int r = P_GET(i, ref);\n\n  if(r < 8)", "  int r = P_GET(i, ref);\n  int q, acc = 0;\n\n  for(q = 0; q < NBUF; q++)\n    acc += P_GET(q, ref);\n  if(acc < 0)\n    return;\n  if(r < 8)")
    assert slow != src
    sp = os.path.join(tmp, "slow.h"); open(sp, "w").write(slow)
    cells_same, cells_slow = {}, {}
    with timing.exclusive_pinned():
        a = harness.build_timed(tmp, "a", 60, D, policy=EXP); b = harness.build_timed(tmp, "b", 60, D, policy=EXP)
        s = harness.build_timed(tmp, "s", 60, D, policy=sp)
        for name, c in suite.TRAIN:
            cells_same[name] = timing.measure_cell(a, b, c, 6, 10)
            cells_slow[name] = timing.measure_cell(a, s, c, 6, 10)
    g1, lo1, hi1, _ = timing.aggregate(cells_same)
    g2, lo2, hi2, _ = timing.aggregate(cells_slow)
    print(f"3. identical code: ratio {g1:.4f} CI [{lo1:.4f},{hi1:.4f}]   slower code: ratio {g2:.4f} CI [{lo2:.4f},{hi2:.4f}]")
    print(f"   tick source: {harness.LAST_BACKEND}   cpu: {timing.pick_cpu()}   governor: {timing.governor()}")
    noisy = abs(g1 - 1) >= 0.05 or not (hi2 < 1)
    if noisy:
        print("TIMING SELFTEST: structure OK, but this machine is TOO NOISY for cpu ticks (identical code should give ~1.00; a 25%-slower policy should be\n"
              "   clearly below 1). calibrate.py will measure the noise floor and tell you what to do (quiet core, perf counters, or skip the cpu axis).")
    else:
        print("TIMING SELFTEST PASSED")
finally:
    shutil.rmtree(tmp, ignore_errors=True)
