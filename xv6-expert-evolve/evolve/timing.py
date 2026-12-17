"""Real-CPU-tick measurement for the pareto (no cost model) evaluation.

What is measured: TSC ticks of the live request loop of the real bio.c (see harness.build_timed).
Noise handling (noise is one-sided: interrupts, cache evictions and frequency changes only ADD time):
  * one process = WARMUP + REPS identical repetitions (each with its own cold start); the block statistic is the MIN
  * candidate and reference are measured in interleaved blocks in A B / B A order, so drift hits both equally
  * a cell's ratio is the median over blocks of min_ref / min_cand   (> 1 : candidate is faster)
  * the aggregate is the geometric mean over cells; its 95% CI comes from a bootstrap over blocks
  * the process is pinned to one CPU with ASLR off; the noise floor is calibrated by measuring the reference
    against an identical second build of itself (calibrate.py)
"""
import contextlib, fcntl, json, math, os, random, statistics, time

import harness

HERE = os.path.dirname(os.path.abspath(__file__))
CACHE = os.path.join(HERE, ".cache")


def _gm(xs):
    return math.exp(sum(math.log(x) for x in xs) / len(xs))


TARGET_TICKS = 20_000_000
MAX_REPS = 150


def pick_cpu():
    """CPU to time on: $XV6_EVO_CPU, else the core chosen by calibrate.py (stored in .cache/noise_floor.json), else the last allowed one."""
    env = os.environ.get("XV6_EVO_CPU")
    if env:
        return int(env)
    allowed = sorted(os.sched_getaffinity(0))
    d = load_noise()
    if d and d.get("cpu") is not None and int(d["cpu"]) in allowed:
        return int(d["cpu"])
    return allowed[-1]


def autotune_cpu(exe, cfg, max_cpus=32, blocks=5, reps=30):
    """Probe the allowed cores with the same fixed workload and return (best cpu, {cpu: (spread, median ticks)}).
    best = smallest block-to-block spread (quietest), ties -> fastest.  Avoids slow E-cores, busy SMT siblings, cores with interrupts."""
    allowed = sorted(os.sched_getaffinity(0))
    step = max(1, len(allowed) // max_cpus)
    old, res = os.sched_getaffinity(0), {}
    try:
        for c in allowed[::step]:
            try:
                os.sched_setaffinity(0, {c})
            except OSError:
                continue
            mins = [min(harness.run_timed(exe, cfg, reps)[1]) for _ in range(blocks)]
            res[c] = (max(mins) / min(mins), statistics.median(mins))
    finally:
        os.sched_setaffinity(0, old)
    best = min(res, key=lambda c: (round(res[c][0], 2), res[c][1]))
    return best, res


@contextlib.contextmanager
def exclusive_pinned(cpu=None):
    """Only ONE timing section at a time across all OpenEvolve worker processes, pinned to one CPU."""
    os.makedirs(CACHE, exist_ok=True)
    lock = open(os.path.join(CACHE, "timing.lock"), "w")
    fcntl.flock(lock, fcntl.LOCK_EX)
    old = os.sched_getaffinity(0)
    try:
        try:
            os.sched_setaffinity(0, {pick_cpu() if cpu is None else cpu})
        except OSError:
            pass
        yield
    finally:
        try:
            os.sched_setaffinity(0, old)
        except OSError:
            pass
        fcntl.flock(lock, fcntl.LOCK_UN)
        lock.close()


def governor():
    try:
        return open("/sys/devices/system/cpu/cpu%d/cpufreq/scaling_governor" % pick_cpu()).read().strip()
    except OSError:
        return "unknown"


def measure_cell(exe_ref, exe_cand, cfg, blocks, reps):
    """-> list of per-block (min_ref, min_cand) tuples, ref/cand interleaved (ref,cand),(cand,ref),..."""
    # short workloads: more repetitions per block so that a block spans ~TARGET ticks (jitter matters less, the min is cleaner)
    _, probe = harness.run_timed(exe_ref, cfg, 3, warmup=1)
    reps = min(MAX_REPS, max(reps, int(TARGET_TICKS / max(1, min(probe)))))
    out = []
    for b in range(blocks):
        first_ref = (b % 2 == 0)
        res = {}
        for who in (("ref", "cand") if first_ref else ("cand", "ref")):
            _, t = harness.run_timed(exe_ref if who == "ref" else exe_cand, cfg, reps)
            res[who] = min(t)
        out.append((res["ref"], res["cand"]))
    return out


def cell_ratio(pairs):
    return statistics.median(r / c for r, c in pairs)


def aggregate(cells, n_boot=400, seed=1):
    """cells: {name: pairs}.  -> (geomean ratio, ci_lo, ci_hi, per-cell ratios).  ratio > 1: candidate faster."""
    ratios = {k: cell_ratio(v) for k, v in cells.items()}
    gm = _gm(list(ratios.values()))
    rng = random.Random(seed)
    boots = []
    for _ in range(n_boot):
        rs = []
        for pairs in cells.values():
            smp = [pairs[rng.randrange(len(pairs))] for _ in pairs]
            rs.append(cell_ratio(smp))
        boots.append(_gm(rs))
    boots.sort()
    return gm, boots[int(0.025 * n_boot)], boots[int(0.975 * n_boot) - 1], ratios


def cycles_per_request(cells_pairs, requests):
    """candidate cycles/request, geometric mean over cells (min over blocks)."""
    return _gm([min(c for _, c in pairs) / requests[k] for k, pairs in cells_pairs.items()])


# ----------------------------------------------------------------------------------------------------
def noise_path():
    return os.path.join(CACHE, "noise_floor.json")


def load_noise():
    try:
        return json.load(open(noise_path()))
    except (OSError, ValueError):
        return None


def save_noise(d):
    os.makedirs(CACHE, exist_ok=True)
    tmp = noise_path() + f".{os.getpid()}.tmp"
    json.dump(d, open(tmp, "w"), indent=2)
    os.replace(tmp, noise_path())
