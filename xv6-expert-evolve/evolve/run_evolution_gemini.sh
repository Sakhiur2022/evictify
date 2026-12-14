#!/usr/bin/env bash
# Evolve the buffer-cache policy with Gemini, starting from the expert (island 0) + gclock8 + clock_nr islands.
# Fitness: NO cost model. Exact misses + exact policy bytes + REAL cpu ticks (see evaluator.py, XV6_EVO_FITNESS=pareto).
#   export GEMINI_API_KEY=...
#   bash evolve/run_evolution_gemini.sh [iterations] [extra openevolve args, e.g. --checkpoint openevolve_gemini/checkpoints/checkpoint_100]
# Optional, for cleaner cpu numbers:  export XV6_EVO_CPU=3   (pin timing to that core; best with boot option isolcpus=3)
# Needs: python>=3.10, gcc, `pip install -e third_party/openevolve`.
set -euo pipefail
cd "$(dirname "$0")"
: "${GEMINI_API_KEY:?export GEMINI_API_KEY first (Google AI Studio key)}"
ITER="${1:-400}"; shift || true
export XV6_EVO_FITNESS=pareto
python3 selftest.py                      # framework faithful? guards work?
python3 selftest_timing.py               # real-tick layer sane? (timed build == plain build; slower code is detected)
rm -f .cache/noise_floor.json
python3 calibrate.py --blocks 8 --reps 20   # noise floor: expert vs identical copy of itself (differences below it = TIE)
OUT="${OUT:-openevolve_gemini}"
python3 ../third_party/openevolve/openevolve-run.py seeds/dual_expert.h evaluator.py \
        --config config_gemini.yaml --iterations "$ITER" --output "$OUT" "$@"
echo
echo "== final gate vs the expert (exact misses/worst/memory + real cpu ticks, train and held-out) =="
python3 beat_expert.py "$OUT/best/best_program.h" --blocks 12 --reps 20 || true
echo "Per-cell table (modeled, for reference):  python3 compare_best.py $OUT/best/best_program.h"
echo "Kernel install:  bash install_best.sh $OUT/best/best_program.h 60   (then run bcbench in xv6 to confirm the counters)"
