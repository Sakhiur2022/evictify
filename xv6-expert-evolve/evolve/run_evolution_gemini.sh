#!/usr/bin/env bash
# Evolve the buffer-cache policy with Gemini through the UNMODIFIED OpenEvolve in third_party/.
# Islands: 0 = seeds/dual_expert.h (the expert), 1 = gclock8, 2 = clock_nr.  Fitness: real cpu ticks + exact counters (no cost model).
#   export OPENAI_API_KEY="your-gemini-api-key"      # sic: OpenEvolve reads OPENAI_API_KEY; GEMINI_API_KEY is accepted too
#   export XV6_EVO_CPU=3                              # optional: core to time on (best with boot option isolcpus=3)
#   bash evolve/run_evolution_gemini.sh [iterations] [launcher args, e.g. --checkpoint evolve/openevolve_gemini/checkpoints/checkpoint_100]
# Env: OUT=dir (default evolve/openevolve_gemini)   XV6_EVO_AUTO_MODELS=0 (never replace unavailable model names)
set -euo pipefail
cd "$(dirname "$0")"
export PYTHONDONTWRITEBYTECODE=1
export OPENAI_API_KEY="${OPENAI_API_KEY:-${GEMINI_API_KEY:-}}"
: "${OPENAI_API_KEY:?export OPENAI_API_KEY=<your Gemini API key> first}"
ITER="${1:-400}"; [ $# -gt 0 ] && shift
OUT="${OUT:-$PWD/openevolve_gemini}"
export XV6_EVO_FITNESS=pareto

python3 oe_check.py                      # fast fail: OpenEvolve importable, deps, config vs its Config, API key, model names
python3 selftest.py                      # framework faithful? guards work?
python3 selftest_timing.py               # real-tick layer sane?
rm -f .cache/noise_floor.json
python3 calibrate.py --blocks 8 --reps 20   # noise floor: expert vs identical copy of itself (differences below it = TIE)
python3 run_openevolve.py "$ITER" --output "$OUT" "$@"     # preflight inside: OpenEvolve found, deps, config vs its Config, API key, model names (auto-fixed in the resolved config)
echo
echo "== final gate vs the expert (exact misses/worst/memory + real cpu ticks, train and held-out) =="
python3 beat_expert.py "$OUT/best/best_program.h" --blocks 12 --reps 20 || true
echo "Kernel install:  bash install_best.sh $OUT/best/best_program.h 60   (then run bcbench in xv6 to confirm the counters)"
