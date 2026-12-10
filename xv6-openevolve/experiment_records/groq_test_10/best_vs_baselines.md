# Evolved policy vs. baselines

Candidate: `best_program.h`. Hash lookup, identical request sequences, cold start and unit costs for all rows.
Cost ratio = LRU total modeled cost / policy total modeled cost (above 1.00 means cheaper than LRU).

## train suite

| policy | cost ratio (GM) | miss ratio (GM) | worst cell | cells better / worse | policy state (bytes, mid cache size) | mgmt share |
|---|--:|--:|--:|--:|--:|--:|
| LRU | 1.0000 | 1.0000 | 1.000 | 0 / 0 | 488 | 0.84% |
| Clock | 0.9910 | 1.0132 | 0.927 | 22 / 14 | 64 | 0.44% |
| Clock-NR | 1.0187 | 0.9859 | 1.001 | 36 / 0 | 64 | 0.40% |
| EVOLVED | 1.0556 | 0.9409 | 1.001 | 36 / 0 | 124 | 1.43% |

## heldout suite

| policy | cost ratio (GM) | miss ratio (GM) | worst cell | cells better / worse | policy state (bytes, mid cache size) | mgmt share |
|---|--:|--:|--:|--:|--:|--:|
| LRU | 1.0000 | 1.0000 | 1.000 | 0 / 0 | 608 | 1.85% |
| Clock | 0.9908 | 1.0205 | 0.893 | 19 / 11 | 79 | 0.85% |
| Clock-NR | 1.0227 | 0.9881 | 1.001 | 30 / 0 | 79 | 0.83% |
| EVOLVED | 1.0398 | 0.9643 | 1.001 | 30 / 0 | 154 | 1.56% |

## Per-cell cost ratio vs LRU (all cells)

| suite | workload | NBUF | Clock | Clock-NR | EVOLVED | misses LRU / EVOLVED |
|---|---|--:|--:|--:|--:|--:|
| train | hotscan s120 | 30 | 1.001 | 1.046 | 1.093 | 660 / 604 |
| train | hotscan s120 | 60 | 0.963 | 1.002 | 1.001 | 604 / 604 |
| train | hotscan s120 | 90 | 1.001 | 1.002 | 1.001 | 604 / 604 |
| train | hotscan s240 | 30 | 1.001 | 1.049 | 1.097 | 1320 / 1204 |
| train | hotscan s240 | 60 | 0.963 | 1.002 | 1.001 | 1204 / 1204 |
| train | hotscan s240 | 90 | 1.001 | 1.002 | 1.001 | 1204 / 1204 |
| train | loop L100 | 30 | 1.001 | 1.001 | 1.001 | 400 / 400 |
| train | loop L100 | 60 | 1.001 | 1.001 | 1.001 | 400 / 400 |
| train | loop L100 | 90 | 1.001 | 1.001 | 1.001 | 400 / 400 |
| train | loop L45 | 30 | 1.001 | 1.001 | 1.001 | 270 / 270 |
| train | loop L45 | 60 | 1.011 | 1.011 | 1.010 | 45 / 45 |
| train | loop L45 | 90 | 1.011 | 1.011 | 1.010 | 45 / 45 |
| train | mixed s120 | 30 | 1.033 | 1.052 | 1.190 | 840 / 704 |
| train | mixed s120 | 60 | 0.937 | 1.002 | 1.013 | 688 / 680 |
| train | mixed s120 | 90 | 0.990 | 1.002 | 1.013 | 688 / 680 |
| train | mixed s240 | 30 | 1.022 | 1.028 | 1.208 | 1560 / 1288 |
| train | mixed s240 | 60 | 0.927 | 1.002 | 1.026 | 1288 / 1256 |
| train | mixed s240 | 90 | 0.995 | 1.002 | 1.027 | 1288 / 1256 |
| train | pollute s120 | 30 | 1.001 | 1.002 | 1.066 | 648 / 608 |
| train | pollute s120 | 60 | 1.001 | 1.002 | 1.066 | 648 / 608 |
| train | pollute s120 | 90 | 1.001 | 1.053 | 1.066 | 648 / 608 |
| train | pollute s40 | 30 | 1.002 | 1.109 | 1.193 | 248 / 208 |
| train | pollute s40 | 60 | 0.931 | 1.003 | 1.002 | 208 / 208 |
| train | pollute s40 | 90 | 0.966 | 1.003 | 1.002 | 208 / 208 |
| train | seq s240 | 30 | 1.001 | 1.001 | 1.001 | 720 / 720 |
| train | seq s240 | 60 | 1.001 | 1.001 | 1.001 | 720 / 720 |
| train | seq s240 | 90 | 1.001 | 1.001 | 1.001 | 720 / 720 |
| train | wset h48 | 30 | 1.001 | 1.001 | 1.001 | 720 / 720 |
| train | wset h48 | 60 | 1.028 | 1.028 | 1.024 | 48 / 48 |
| train | wset h48 | 90 | 1.028 | 1.028 | 1.024 | 48 / 48 |
| train | zipf U200 k3 | 30 | 0.958 | 1.034 | 1.249 | 1790 / 1361 |
| train | zipf U200 k3 | 60 | 0.965 | 1.065 | 1.239 | 822 / 621 |
| train | zipf U200 k3 | 90 | 0.976 | 1.077 | 1.070 | 387 / 320 |
| train | zipf U300 k2 | 30 | 0.999 | 1.011 | 1.080 | 3678 / 3347 |
| train | zipf U300 k2 | 60 | 0.981 | 1.013 | 1.139 | 2942 / 2506 |
| train | zipf U300 k2 | 90 | 0.987 | 1.031 | 1.174 | 2300 / 1875 |
| heldout | hotscan s180 I30 | 45 | 0.928 | 1.002 | 1.002 | 906 / 906 |
| heldout | hotscan s180 I30 | 75 | 1.001 | 1.002 | 1.002 | 906 / 906 |
| heldout | hotscan s180 I30 | 120 | 1.002 | 1.002 | 1.002 | 906 / 906 |
| heldout | hotscan s300 I50 | 45 | 1.001 | 1.089 | 1.115 | 1344 / 1206 |
| heldout | hotscan s300 I50 | 75 | 0.959 | 1.002 | 1.002 | 1206 / 1206 |
| heldout | hotscan s300 I50 | 120 | 1.001 | 1.002 | 1.002 | 1206 / 1206 |
| heldout | loop L130 | 45 | 1.001 | 1.001 | 1.001 | 520 / 520 |
| heldout | loop L130 | 75 | 1.001 | 1.001 | 1.001 | 520 / 520 |
| heldout | loop L130 | 120 | 1.001 | 1.001 | 1.001 | 520 / 520 |
| heldout | loop L70 | 45 | 1.001 | 1.001 | 1.001 | 420 / 420 |
| heldout | loop L70 | 75 | 1.011 | 1.011 | 1.010 | 70 / 70 |
| heldout | loop L70 | 120 | 1.011 | 1.011 | 1.010 | 70 / 70 |
| heldout | mixed s160 I30 | 45 | 0.893 | 1.053 | 1.037 | 980 / 944 |
| heldout | mixed s160 I30 | 75 | 0.989 | 1.002 | 1.026 | 932 / 908 |
| heldout | mixed s160 I30 | 120 | 0.977 | 1.003 | 1.028 | 932 / 908 |
| heldout | pollute s80 | 45 | 1.001 | 1.002 | 1.146 | 472 / 412 |
| heldout | pollute s80 | 75 | 1.001 | 1.115 | 1.146 | 472 / 412 |
| heldout | pollute s80 | 120 | 0.947 | 1.002 | 1.002 | 412 / 412 |
| heldout | seq s300 | 45 | 1.001 | 1.001 | 1.001 | 900 / 900 |
| heldout | seq s300 | 75 | 1.001 | 1.001 | 1.001 | 900 / 900 |
| heldout | seq s300 | 120 | 1.001 | 1.001 | 1.001 | 900 / 900 |
| heldout | wset h36 | 45 | 1.034 | 1.034 | 1.029 | 36 / 36 |
| heldout | wset h36 | 75 | 1.034 | 1.034 | 1.029 | 36 / 36 |
| heldout | wset h36 | 120 | 1.034 | 1.034 | 1.029 | 36 / 36 |
| heldout | zipf U150 k4 | 45 | 0.920 | 1.034 | 1.075 | 255 / 229 |
| heldout | zipf U150 k4 | 75 | 0.964 | 1.110 | 1.130 | 102 / 94 |
| heldout | zipf U150 k4 | 120 | 1.072 | 1.072 | 1.062 | 88 / 88 |
| heldout | zipf U350 k2 | 45 | 0.993 | 1.011 | 1.073 | 3950 / 3597 |
| heldout | zipf U350 k2 | 75 | 0.986 | 1.026 | 1.123 | 3200 / 2745 |
| heldout | zipf U350 k2 | 120 | 0.977 | 1.032 | 1.149 | 2223 / 1847 |
