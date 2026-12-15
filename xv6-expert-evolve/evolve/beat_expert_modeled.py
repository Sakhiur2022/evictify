"""Strict gate: does a policy beat the dual_expert seed on EVERY metric, train and held-out?

    python3 beat_expert_modeled.py PATH/best_program.h [--margin 0.0005]

Compares against seeds/dual_expert.h (all numbers measured with the same evaluator and unit costs).
Exit code 0 only if every ratio exceeds 1 + margin. Run it on the OpenEvolve winner.
"""
import json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
os.environ["XV6_EVO_FITNESS"] = "raw"
import evaluator

if len(sys.argv) < 2:
    sys.exit(__doc__)
margin = float(sys.argv[sys.argv.index("--margin") + 1]) if "--margin" in sys.argv else 0.0005
ref = evaluator._expert_ref()
r = evaluator.evaluate(sys.argv[1])
if r.metrics.get("valid", 0) != 1.0:
    print("INVALID:", r.artifacts.get("error"), r.artifacts.get("details", "")); sys.exit(2)
m = r.metrics
rat = evaluator.win_all_ratios(m, ref)
rows = [("combined (train, memory-discounted)", m["combined_score_raw"], ref["combined_score"], rat["combined"]),
        ("speedup vs LRU, train", m["speedup_gm_train"], ref["speedup_gm_train"], rat["speedup_train"]),
        ("miss ratio vs LRU, train (lower=better)", m["miss_ratio_gm_train"], ref["miss_ratio_gm_train"], rat["miss_train"]),
        ("worst cell, train", m["worst_cell_speedup"], ref["worst_cell_speedup"], rat["worst_train"]),
        ("speedup vs LRU, held-out", m["speedup_gm_heldout"], ref["speedup_gm_heldout"], rat["speedup_heldout"]),
        ("miss ratio vs LRU, held-out (lower=better)", m["miss_ratio_gm_heldout"], ref["miss_ratio_gm_heldout"], rat["miss_heldout"]),
        ("worst cell, held-out", m["worst_cell_speedup_heldout"], ref["worst_cell_speedup_heldout"], rat["worst_heldout"])]
ok = True
print(f"{'metric':46s} {'candidate':>10s} {'expert':>10s} {'gain':>8s}")
for name, c, e, g in rows:
    win = g > (1 if name.startswith("worst") else 1 + margin); ok &= win
    print(f"{name:46s} {c:10.4f} {e:10.4f} {g:8.4f}  {'WIN' if win else 'no'}")
print(f"policy state / cache data: candidate {m['mem_policy_pct_of_data']:.2f}%  expert {ref['mem_policy_pct_of_data']:.2f}%")
print("\nRESULT:", "BEATS THE EXPERT ON ALL METRICS" if ok else "does NOT beat the expert on every metric")
sys.exit(0 if ok else 1)
