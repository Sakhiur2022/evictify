# Evolving the xv6 buffer-cache replacement policy with OpenEvolve

OpenEvolve (vendored in `../third_party/openevolve`, Apache-2.0) asks an LLM to rewrite the
**replacement policy** in `policy_evolve.h`; `evaluator.py` scores every candidate by running the real
`bio.c` benchmark; the best candidates breed the next generation.

```
OpenEvolve  --mutates-->  policy_evolve.h  --compiled into-->  bio.c  --runs-->  workloads  --> cost model --> score
   ^                       (2 EVOLVE blocks)   (fixed: lookup, locking,            (train + held-out)            |
   +------------------------------------------ counters, safety checks) ------------------------------------------+
```

## What is evolvable, what is not
* **Evolvable:** `struct pol_meta` (per-buffer state), `struct pol_global`, and five hooks
  `pol_init / pol_on_hit / pol_on_load / pol_on_release / pol_victim`.
* **Fixed (cannot be changed; reverted by `enforce_evolve_blocks`):** hash lookup, locking, hit/miss accounting,
  victim validation (a busy or dirty victim is fatal), the counting macros, and the cost model.
* The lookup is always the hash table, so a policy is never rewarded for changing the lookup structure.

## Files
| file | purpose |
|---|---|
| `seeds/lru.h` | default xv6 LRU in the hook API (**the initial program**; scores 1.000 by definition) |
| `seeds/clock.h`, `seeds/clock_nr.h` | Clock (bit set on load) and Clock-NR (bit set on re-reference); seed islands 1 and 2 |
| `seeds/example_ghost_clock.h` | hand-written example with ghost entries, used to test the pipeline (NOT an evolved result) |
| `evaluator.py` | `evaluate(program_path)` -> metrics + artifacts for OpenEvolve; also a CLI |
| `suite.py` | train and held-out workload/cache-size suites |
| `lint.py` | rules that stop a program hiding state or work from the cost model |
| `harness.py` | build/run helpers (host build of the unmodified `bio.c`) |
| `selftest.py` | proves the framework is faithful and the guards work (run before every evolution) |
| `compare_best.py` | final table: evolved policy vs LRU / Clock / Clock-NR on train + held-out |
| `config.yaml`, `run_evolution.sh`, `install_best.sh` | run OpenEvolve; put the winner into the kernel |

## Run
```bash
pip install -e third_party/openevolve         # python>=3.10 (needs network + an LLM backend, see config.yaml)
bash evolve/run_evolution.sh 300              # runs selftest.py, then OpenEvolve
python3 evolve/compare_best.py evolve/openevolve_output/best/best_program.h
bash evolve/install_best.sh evolve/openevolve_output/best/best_program.h 60    # kernel build (needs -m32 toolchain)
```
Manual check of any policy file: `python3 evolve/evaluator.py path/to/policy.h`.

## The score
For each cell *c* (workload x cache size) the evaluator measures the modeled total cost `T` (same model as the
benchmark: miss 4000 us, hit 10 us, every inspection/read 1 us, every write 1 us) and compares with the LRU seed run
through the identical framework:

    r_c = T_LRU(c) / T_policy(c)          speedup = geometric mean of r_c over the training cells
    combined_score = speedup * (1 + w*f_LRU) / (1 + w*f_policy)       f = policy state bytes / cache data bytes, w = 0.25

`w` (`XV6_EVO_MEM_WEIGHT`, default 0.25, 0 = ignore memory) trades speed against memory. **Changing `w` can change the
ranking** (at w=1.0, plain Clock out-scores LRU on memory alone although it is slower), so state it when you report results.

Metrics returned: `combined_score`, `speedup_gm_train`, `miss_ratio_gm_train`, `worst_cell_speedup`, `cells_better/worse_than_lru`,
`mem_policy_pct_of_data`, `mgmt_share_pct`, and (not part of the fitness) `speedup_gm_heldout`, `miss_ratio_gm_heldout`,
`generalisation_gap`. MAP-Elites axes: `miss_ratio_gm_train` x `mgmt_share_pct`.

## What counts as cheating (and how it is stopped)
| attempt | defence |
|---|---|
| change the counters, cost macros or checks | text outside the EVOLVE blocks is reverted by OpenEvolve and re-checked by `lint.py` |
| keep state in globals / static locals / direct array access | lint rejects it; all state must be in `pol_meta`/`pol_global`, whose bytes are charged |
| hide work in libc / kernel calls, `#define`, asm | forbidden identifiers and preprocessor lines are rejected |
| return a busy or dirty buffer | the core validates every victim; the `safety` workload pins and dirties buffers |
| skip inspecting candidates | the core charges at least one inspection per miss |
| tune to the benchmark's block numbers or to NBUF values | numeric literals that look like block ids are rejected; the held-out suite uses other parameters, seeds and cache sizes (45/75/120) |

## Honest limits
* All costs are **modeled** (operation counts x unit costs), not measured time; the host build uses the same `bio.c`
  but not QEMU. Re-run the winner inside xv6 (`bcbench ...`) to confirm the counters.
* The guards are static and conservative, not a proof of honesty: **read the winning code** before trusting its score. Pure
  arithmetic inside a hook (no P_GET/P_SET) is free in the model; the 10 s run timeout stops runaway code but not mild abuse.
* Workloads are synthetic and deterministic. A policy that wins here may not win on real file-system traces.
* Reads of policy state are charged (1 us each), so hook-based Clock costs slightly more bookkeeping than the native Clock in
  `bio.c`; every candidate and baseline is charged the same way, and miss counts equal the native ones exactly (`selftest.py`).
* The kernel (`-m32 -Werror`) build of an evolved policy could not be tested in the authoring sandbox (no 32-bit toolchain); the
  host build uses the same warning flags and 32-bit-safe rules, but compile it in your xv6 tree before relying on it.
* No LLM run has been performed by the author of this integration; the baseline scores below are the only measured numbers.

## Baseline scores (measured with `evaluator.py`; train / held-out)
| policy | combined | train cost ratio | held-out cost ratio | train miss ratio | policy state / data |
|---|--:|--:|--:|--:|--:|
| LRU seed | 1.000 | 1.000 | 1.000 | 1.000 | 1.59% |
| Clock (bit on load) | 0.994 | 0.991 | 0.991 | 1.013 | 0.21% |
| Clock-NR | 1.022 | 1.019 | 1.023 | 0.986 | 0.21% |

The hand-written ghost-list example scores 1.010 (it pays for scanning its ghost ring on every miss). Any evolved policy should beat Clock-NR (combined about 1.022) to be interesting.

## Hand-found policies (added after the baselines; NOT produced by an LLM run)
Found by manually writing candidates and scoring them with `evaluator.py` (no LLM backend was available).
Both pass `lint.py` and `selftest.py`. Scores: combined / train / held-out cost ratio vs LRU.

| seed file | idea | combined | train | held-out | worst cell | policy state / data |
|---|---|--:|--:|--:|--:|--:|
| `seeds/gclock8.h` | GCLOCK: hit counter (cap 8), hand decrements, evict at 0 | 1.043 | 1.039 | 1.036 | 1.001 | 0.21% |
| `seeds/dual_expert.h` | two experts (GCLOCK / evict-newest-loaded) switched by ghost-regret counter; direct-mapped ghost table | 1.150 | 1.155 | 1.164 | 0.978 | 3.4% |

**Ceiling:** `python3 evolve/opt_bound.py` computes Belady's clairvoyant optimum on the same suites: **1.39 train / 1.34
held-out** versus LRU. No policy can exceed that under this cost model, so 1.5 or 2.0 is not reachable here.

### Run without QEMU (Ubuntu, bash only: gcc + python3)
```bash
sudo apt install -y gcc python3        # nothing else needed
cd xv6-openevolve
bash evolve/run_policies.sh            # selftest + score table + results_policies.md (all policies)
bash evolve/run_policies.sh --quick    # score table only
python3 evolve/score_all.py            # same table, all seeds
python3 evolve/evaluator.py evolve/seeds/dual_expert.h        # one policy, full JSON + worst cells
python3 evolve/compare_best.py evolve/seeds/dual_expert.h     # per-cell table vs LRU/Clock/Clock-NR/GCLOCK-8
python3 evolve/opt_bound.py            # Belady ceiling
```
To try your own policy, copy a seed, edit only the two EVOLVE blocks, and run `python3 evolve/evaluator.py your.h`.
Kernel check (needs the -m32 toolchain, still no QEMU to build): `bash evolve/install_best.sh evolve/seeds/dual_expert.h 60`.

## Run it (OpenEvolve from `third_party/`, unmodified)
Nothing here writes into `third_party/` and nothing needs `pip install -e` (that would create egg-info there). `evolve/run_openevolve.py`
finds `../third_party/openevolve` (or `$OPENEVOLVE_DIR`), puts it on `sys.path`, disables bytecode writing, and calls OpenEvolve's own CLI.
```bash
bash evolve/setup_env.sh                          # once: venv (if none active) + pip install -r evolve/requirements.txt + offline preflight
export OPENAI_API_KEY="your-gemini-api-key"       # sic: OpenEvolve reads OPENAI_API_KEY; GEMINI_API_KEY is accepted as a fallback
python3 evolve/oe_check.py                        # key ok? endpoint reachable? every model answers a 1-token chat request?
python3 evolve/run_openevolve.py 10 --dry-run     # shows the resolved config + the exact command
bash evolve/run_evolution_gemini.sh 10            # trial: preflight, selftests, noise calibration, 10 iterations, final gate vs the expert
bash evolve/run_evolution_gemini.sh 400           # the real run
```
What the launcher/preflight does for you
* `oe_check.py`: OpenEvolve importable + version, python deps, project files + gcc, **every config key checked against that OpenEvolve's own `Config`
  class** (unknown keys are dropped from the resolved copy with a warning, so older/newer OpenEvolve versions keep working), API key present,
  endpoint reachable, **model names verified against what your key can see** (unusable ones (listed but retired, e.g. `gemini-2.5-*` answers 404 "no longer available to new users", or no quota, HTTP 429) are replaced by the next-best
  model that actually answers: newest `gemini-*-pro`, then newest `gemini-*-flash`; if both slots end up on the same model they are merged into one entry. Announced loudly; `XV6_EVO_AUTO_MODELS=0` makes that an error instead). An unreachable endpoint fails in seconds, not after minutes of retries.
* A copy of OpenEvolve without `openevolve/__init__.py` (imports as an empty namespace package and dies with
  `cannot import name 'EvolutionFailedError' ... (unknown location)`) is repaired **in memory**.
* Writes `<output>/config.resolved.yaml` (absolute island-seed paths; no secrets, the key stays `${OPENAI_API_KEY}`) and runs
  `openevolve.cli.main()` with `evolve/evaluator_pareto.py`, an evaluator entry that defaults to the real-tick pareto fitness (no env var to forget).
* OpenEvolve's worker pool uses the `spawn` start method, which re-imports the launcher in every worker: the launcher keeps all work under `if __name__ == "__main__"`.
* **Thinking budget**: Gemini's hidden reasoning tokens count against `llm.max_tokens`. Unbounded, ~30k of 32k tokens went to thinking and the code came back cut off
  (`finish_reason=length`) or empty. `config_gemini.yaml` sets `reasoning_effort: "low"` + `max_tokens: 48000`; the preflight sends that same parameter in its chat ping
  and removes it (with a warning) if a model rejects it. Still truncated? try `"minimal"`, or raise `max_tokens` (Gemini allows up to ~65k output tokens).
* **Seed evaluation first** (step 6 of the launcher, `--no-seed-check` to skip): the three island seeds are evaluated in-process exactly as OpenEvolve will do it,
  so an infrastructure problem (compiler, unwritable cache, ...) fails immediately with a traceback instead of as an OpenEvolve error.
* **Feature dimensions** are `miss_ratio_gm_train` and `mem_policy_pct_of_data`: exact, bounded and present on EVERY program. Failed candidates carry neutral values
  (OpenEvolve raises, and the whole run dies, if a program lacks a configured feature, and it min-max scales features, so a placeholder outlier would
  collapse the grid). `evaluate()` never raises: an internal error becomes a failed result with the traceback in its artifacts.
* The expert's timed binaries are cached in `.cache/bin/` by copy + atomic rename inside that directory (works when `/tmp` and the project are on different filesystems).
* Other knobs: `--fitness pareto|win_all|raw`, `--seed FILE`, `--config FILE`, `--output DIR`, `--no-check`, `--no-api`, `--checkpoint DIR` (passed through).
* Resume: `bash evolve/run_evolution_gemini.sh 400 --checkpoint evolve/openevolve_gemini/checkpoints/checkpoint_100`.
* Tested against official OpenEvolve 0.4.1 (GitHub HEAD, Dec 2026) and against an older copy lacking `__init__.py`; `third_party/` hashed identical before and after a run.

## Beat the expert with Gemini (`dual_expert.h` = the bar), NO cost model
```bash
pip install -e third_party/openevolve
export OPENAI_API_KEY="your-gemini-api-key"     # sic: OpenEvolve reads OPENAI_API_KEY (GEMINI_API_KEY also accepted)
export XV6_EVO_CPU=3                            # optional: core to time on (best: boot with isolcpus=3)
bash evolve/run_evolution_gemini.sh 400         # selftests -> noise calibration -> OpenEvolve (3 islands) -> final gate
python3 evolve/beat_expert.py evolve/openevolve_gemini/best/best_program.h
```
**Fitness = `XV6_EVO_FITNESS=pareto`: nothing is priced by assumption.** Four axes, each measured:

| axis | what | how it is obtained | noise |
|---|---|---|---|
| miss | miss count, geomean vs LRU | exact counters of the real `bio.c` | none |
| worst | worst cell vs LRU | exact counters | none |
| mem | bytes of `pol_meta`+`pol_global` | exact `sizeof` | none |
| cpu | TSC ticks of the live request loop | `rdtsc` in a timed copy of `bio.c` (C sources in `evolve/csrc/`), see below | calibrated, ~1% |

`combined_score` = min over the four axis gains vs the expert (>1 = better; 1.000 = the expert), so a candidate scores above 1 only when it is
better on every axis. A policy that cuts misses but costs more CPU is a **TRADE-OFF** (Pareto-incomparable), not a win. Knobs:
`XV6_EVO_AXES=miss,worst,cpu,mem` (subset), `XV6_EVO_CPU_REQUIRE=tie|win` (tie: cpu may equal the expert within noise; win: must be significantly faster).

**Real ticks without non-determinism**
* The timed copy of `bio.c` (made at build time; your tree is untouched) wraps only the live request loop in `host_timer_start/stop`
  and skips the per-request O(NBUF) debug assertion `bcache_check()` (policy independent, ~90% of the cycles otherwise; it still runs at cold start and after the run).
  Counters of the timed build equal the plain build exactly (`selftest_timing.py`).
* One process runs warmup + REPS identical repetitions (each with its own cold start); the block statistic is the **minimum** (noise only adds time).
* Candidate and expert are measured in interleaved blocks (A B / B A) on one pinned CPU with ASLR off; the cell ratio is the median over blocks,
  the aggregate is the geomean over cells with a 95% bootstrap CI over blocks.
* `calibrate.py` measures the expert against an identical second build of itself -> noise floor `nf`; cpu differences within `nf` are a TIE.
* Timing sections are serialised across OpenEvolve workers with a file lock. Candidates whose exact axes are already clearly worse (<0.97) are not timed.
* `beat_expert.py` is the final gate (train + held-out, 12 blocks x 20 reps): verdict BEATS / DOMINATES / TRADE-OFF.
* **Tick source** (`csrc/timing.c`, env `XV6_EVO_TICKS=auto|perf|thread|tsc`, default `auto` = first that works): `perf` = user-mode CPU cycle counter of
  the thread (not wall time: descheduling/interrupts/other processes are not counted, frequency independent; needs `kernel.perf_event_paranoid<=2` and a PMU),
  else `thread` = thread CPU time, else `tsc` = wall-clock TSC (noisiest). Reported by `calibrate.py`, `beat_expert.py` and `selftest_timing.py`.
* **Core choice**: `calibrate.py` probes the allowed cores with a fixed workload and times on the quietest one (stored in `.cache/noise_floor.json`);
  `export XV6_EVO_CPU=N` forces one. (Avoid E-cores and SMT siblings; `lscpu -e`.)
* **Noisy machine**: if the calibrated noise floor exceeds `XV6_EVO_NF_MAX` (default 5%) the runner stops with options instead of optimising against noise:
  quiet the machine / enable perf counters, drop the cpu axis (`XV6_EVO_AXES=miss,worst,mem`), or accept it (`XV6_EVO_ACCEPT_NOISE=1`: cpu differences below the noise floor become ties).
* Limits: this measures CPU cost of the policy path on the host; it does not include disk latency (a miss is counted, not timed), and ticks are
  specific to your CPU. Confirm the winner in xv6 (`bcbench`). Quiet machine: `sudo cpupower frequency-set -g performance`, turbo off, nothing else running.

Why the Groq runs never beat the expert: 429 rate limits plus every completion truncated at 3072 tokens, so ~5 iterations per island ran and every
diff was rejected. This config uses full-file rewrites and `max_tokens: 32000`. Hand tweaks of the expert (counter range, ghost size, GCLOCK cap) all
score slightly below it: it is a local optimum, so wins need structural changes. The old modeled-cost fitness (`win_all`) is kept; its final gate is `beat_expert_modeled.py`.
