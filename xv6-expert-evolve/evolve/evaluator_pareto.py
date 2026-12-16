"""Evaluator entry point for OpenEvolve: evaluator.py with the real-tick, no-cost-model (pareto) fitness as default.

   openevolve-run.py evolve/seeds/dual_expert.h evolve/evaluator_pareto.py --config evolve/config_gemini.yaml ...
works without exporting XV6_EVO_FITNESS (export XV6_EVO_FITNESS=win_all|raw first to get another fitness)."""
import os, sys
_HERE = os.path.dirname(os.path.abspath(__file__))
os.environ.setdefault("XV6_EVO_FITNESS", "pareto")
if _HERE not in sys.path:
    sys.path.insert(0, _HERE)
from evaluator import evaluate  # noqa: E402,F401
