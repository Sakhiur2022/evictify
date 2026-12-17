"""Build + run helpers shared by selftest.py and evaluator.py (host build of the real bio.c)."""
import os, re, shutil, subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.dirname(HERE)                      # xv6-lru/
CC = os.environ.get("CC", "gcc")
CFLAGS = ["-Wall", "-Werror", "-O2", "-fno-strict-aliasing", "-fno-builtin"]   # same strictness as the xv6 kernel build


class BuildError(Exception):
    pass


class RunError(Exception):
    pass


def build(tmp, tag, nbuf, defines, policy=None):
    """Compile bio.c (unmodified) + host stubs.  `policy` is copied to policy_evolve.h next to bio.c."""
    d = os.path.join(tmp, tag)
    os.makedirs(d, exist_ok=True)
    shutil.copy(os.path.join(SRC, "bio.c"), os.path.join(d, "bio.c"))
    if policy:
        shutil.copy(policy, os.path.join(d, "policy_evolve.h"))
    exe = os.path.join(d, "sim")
    cmd = [CC, *CFLAGS, *defines, f"-DNBUF={nbuf}", "-I" + d, "-I" + os.path.join(SRC, "bcsim"), "-I" + SRC,
           "-o", exe, os.path.join(d, "bio.c"), os.path.join(SRC, "bcsim", "stubs.c"), os.path.join(SRC, "bcsim", "main.c")]
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        raise BuildError(r.stderr[-3000:])
    return exe


def _num(x):
    try:
        return int(x)
    except ValueError:
        return x


def run(exe, cfg, timeout=10):
    """cfg = (workload, scan, hot, interval, passes, rounds[, trace]).  Returns the CSV line as a dict."""
    try:
        r = subprocess.run([exe, *map(str, cfg)], capture_output=True, text=True, timeout=timeout)
    except subprocess.TimeoutExpired:
        raise RunError("timeout (policy too slow or looping)")
    if r.returncode != 0:
        msg = (r.stderr.strip() or r.stdout.strip()[-400:])
        raise RunError(msg[-600:])
    hdr = row = None
    for l in r.stdout.splitlines():
        if l.startswith("CSVH,"):
            hdr = l.split(",")[1:]
        elif l.startswith("CSV,"):
            row = l.split(",")[1:]
    if not hdr or not row:
        raise RunError("no CSV line in benchmark output")
    return {k: _num(v) for k, v in zip(hdr, row)}


# ---------------------------------------------------------------------------------------------------
# Timed build (pareto mode): REAL cycles of the live request loop, no cost model.
# bio.c is patched in the temporary COPY only (the tree's bio.c is never touched): host_timer_start/stop
# are inserted around the live generate(workload) call, i.e. cold start / dry run / checks are not timed.
# ---------------------------------------------------------------------------------------------------
_TIMER_DECL = "void host_timer_start(void);\nvoid host_timer_stop(void);\n"
_LIVE = "  release(&bcache.lock);\n\n  generate(workload);\n\n  acquire(&bcache.lock);\n  bench_running = 0;"
# bench_req() runs the O(NBUF) debug assertion bcache_check() after EVERY request; it is policy independent and
# would drown the policy's own cost (~90% of the cycles), so the timed copy skips that one call site.
# bcache_check() still runs at cold start and after the run, so a broken policy is still caught.
_CHK = "      bench_stats.hot_hits++;\n  }\n  bcache_check();\n"
_CHK_T = "      bench_stats.hot_hits++;\n  }\n"
_LIVE_T = "  release(&bcache.lock);\n\n  host_timer_start();\n  generate(workload);\n  host_timer_stop();\n\n  acquire(&bcache.lock);\n  bench_running = 0;"


def build_timed(tmp, tag, nbuf, defines, policy=None):
    d = os.path.join(tmp, tag)
    os.makedirs(d, exist_ok=True)
    src = open(os.path.join(SRC, "bio.c")).read()
    if src.count(_LIVE) != 1:
        raise BuildError("timing patch: cannot find the live request loop in bio.c (anchor changed?)")
    if src.count(_CHK) != 1:
        raise BuildError("timing patch: cannot find the per-request bcache_check() in bench_req() (anchor changed?)")
    open(os.path.join(d, "bio.c"), "w").write(_TIMER_DECL + src.replace(_LIVE, _LIVE_T).replace(_CHK, _CHK_T))
    if policy:
        shutil.copy(policy, os.path.join(d, "policy_evolve.h"))
    exe = os.path.join(d, "simt")
    cmd = [CC, *CFLAGS, *defines, f"-DNBUF={nbuf}", "-I" + d, "-I" + os.path.join(SRC, "bcsim"), "-I" + SRC,
           "-o", exe, os.path.join(d, "bio.c"), os.path.join(SRC, "bcsim", "stubs.c"),
           os.path.join(HERE, "csrc", "timing.c"), os.path.join(HERE, "csrc", "main_time.c")]
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        raise BuildError(r.stderr[-3000:])
    return exe


def _no_aslr():
    """Child pre-exec: disable address-space randomisation (less run-to-run cache-layout noise)."""
    try:
        import ctypes
        libc = ctypes.CDLL(None)
        cur = libc.personality(0xffffffff)
        libc.personality(cur | 0x0040000)          # ADDR_NO_RANDOMIZE
    except Exception:
        pass


LAST_BACKEND = "unknown"      # tick source of the last timed run: perf-cycles-user | thread-cpu-time | tsc-wall


def run_timed(exe, cfg, reps, warmup=2, timeout=120):
    """cfg as in run().  Returns (csv dict of the printed run, [TSC cycles of each timed repetition])."""
    try:
        r = subprocess.run([exe, str(warmup), str(reps), *map(str, cfg[:6])], capture_output=True, text=True,
                           timeout=timeout, preexec_fn=_no_aslr)
    except subprocess.TimeoutExpired:
        raise RunError("timeout (policy too slow or looping)")
    if r.returncode != 0:
        raise RunError((r.stderr.strip() or r.stdout.strip()[-400:])[-600:])
    hdr = row = times = None
    for l in r.stdout.splitlines():
        if l.startswith("BACKEND,"):
            global LAST_BACKEND
            LAST_BACKEND = l.split(",", 1)[1].strip()
        if l.startswith("CSVH,"):
            hdr = l.split(",")[1:]
        elif l.startswith("CSV,"):
            row = l.split(",")[1:]
        elif l.startswith("TIMES,"):
            times = [int(x) for x in l.split(",")[1:]]
    if not hdr or not row or not times:
        raise RunError("no CSV/TIMES line in timed benchmark output")
    return {k: _num(v) for k, v in zip(hdr, row)}, times
