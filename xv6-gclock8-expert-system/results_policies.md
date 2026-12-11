# Evolved policy vs. baselines

Candidate: `dual_expert.h`. Hash lookup, identical request sequences, cold start and unit costs for all rows.
Cost ratio = LRU total modeled cost / policy total modeled cost (above 1.00 means cheaper than LRU).

## train suite

| policy | cost ratio (GM) | miss ratio (GM) | worst cell | cells better / worse | policy state (bytes, mid cache size) | mgmt share |
|---|--:|--:|--:|--:|--:|--:|
| LRU | 1.0000 | 1.0000 | 1.000 | 0 / 0 | 488 | 0.84% |
| Clock | 0.9910 | 1.0132 | 0.927 | 22 / 14 | 64 | 0.44% |
| Clock-NR | 1.0187 | 0.9859 | 1.001 | 36 / 0 | 64 | 0.40% |
| GCLOCK-8 | 1.0394 | 0.9656 | 1.001 | 36 / 0 | 64 | 0.44% |
| EVOLVED | 1.1552 | 0.8669 | 0.978 | 31 / 3 | 1036 | 0.63% |

## heldout suite

| policy | cost ratio (GM) | miss ratio (GM) | worst cell | cells better / worse | policy state (bytes, mid cache size) | mgmt share |
|---|--:|--:|--:|--:|--:|--:|
| LRU | 1.0000 | 1.0000 | 1.000 | 0 / 0 | 608 | 1.85% |
| Clock | 0.9908 | 1.0205 | 0.893 | 19 / 11 | 79 | 0.85% |
| Clock-NR | 1.0227 | 0.9881 | 1.001 | 30 / 0 | 79 | 0.83% |
| GCLOCK-8 | 1.0356 | 0.9750 | 1.001 | 30 / 0 | 79 | 0.89% |
| EVOLVED | 1.1644 | 0.8652 | 1.000 | 29 / 0 | 1291 | 1.07% |

## Per-cell cost ratio vs LRU (all cells)

| suite | workload | NBUF | Clock | Clock-NR | EVOLVED | misses LRU / EVOLVED |
|---|---|--:|--:|--:|--:|--:|
| train | hotscan s120 | 30 | 1.001 | 1.046 | 1.190 | 660 / 554 |
| train | hotscan s120 | 60 | 0.963 | 1.002 | 1.320 | 604 / 457 |
| train | hotscan s120 | 90 | 1.001 | 1.002 | 1.709 | 604 / 352 |
| train | hotscan s240 | 30 | 1.001 | 1.049 | 1.096 | 1320 / 1204 |
| train | hotscan s240 | 60 | 0.963 | 1.002 | 1.100 | 1204 / 1094 |
| train | hotscan s240 | 90 | 1.001 | 1.002 | 1.171 | 1204 / 1027 |
| train | loop L100 | 30 | 1.001 | 1.001 | 1.168 | 400 / 342 |
| train | loop L100 | 60 | 1.001 | 1.001 | 1.415 | 400 / 282 |
| train | loop L100 | 90 | 1.001 | 1.001 | 2.596 | 400 / 153 |
| train | loop L45 | 30 | 1.001 | 1.001 | 1.632 | 270 / 165 |
| train | loop L45 | 60 | 1.011 | 1.011 | 1.009 | 45 / 45 |
| train | loop L45 | 90 | 1.011 | 1.011 | 1.009 | 45 / 45 |
| train | mixed s120 | 30 | 1.033 | 1.052 | 1.096 | 840 / 766 |
| train | mixed s120 | 60 | 0.937 | 1.002 | 0.978 | 688 / 704 |
| train | mixed s120 | 90 | 0.990 | 1.002 | 1.001 | 688 / 688 |
| train | mixed s240 | 30 | 1.022 | 1.028 | 1.132 | 1560 / 1377 |
| train | mixed s240 | 60 | 0.927 | 1.002 | 0.994 | 1288 / 1296 |
| train | mixed s240 | 90 | 0.995 | 1.002 | 1.025 | 1288 / 1257 |
| train | pollute s120 | 30 | 1.001 | 1.002 | 0.984 | 648 / 659 |
| train | pollute s120 | 60 | 1.001 | 1.002 | 1.065 | 648 / 608 |
| train | pollute s120 | 90 | 1.001 | 1.053 | 1.065 | 648 / 608 |
| train | pollute s40 | 30 | 1.002 | 1.109 | 1.192 | 248 / 208 |
| train | pollute s40 | 60 | 0.931 | 1.003 | 1.001 | 208 / 208 |
| train | pollute s40 | 90 | 0.966 | 1.003 | 1.001 | 208 / 208 |
| train | seq s240 | 30 | 1.001 | 1.001 | 1.000 | 720 / 720 |
| train | seq s240 | 60 | 1.001 | 1.001 | 1.000 | 720 / 720 |
| train | seq s240 | 90 | 1.001 | 1.001 | 1.012 | 720 / 711 |
| train | wset h48 | 30 | 1.001 | 1.001 | 1.696 | 720 / 423 |
| train | wset h48 | 60 | 1.028 | 1.028 | 1.025 | 48 / 48 |
| train | wset h48 | 90 | 1.028 | 1.028 | 1.025 | 48 / 48 |
| train | zipf U200 k3 | 30 | 0.958 | 1.034 | 1.172 | 1790 / 1526 |
| train | zipf U200 k3 | 60 | 0.965 | 1.065 | 1.243 | 822 / 662 |
| train | zipf U200 k3 | 90 | 0.976 | 1.077 | 1.229 | 387 / 317 |
| train | zipf U300 k2 | 30 | 0.999 | 1.011 | 1.034 | 3678 / 3555 |
| train | zipf U300 k2 | 60 | 0.981 | 1.013 | 1.063 | 2942 / 2765 |
| train | zipf U300 k2 | 90 | 0.987 | 1.031 | 1.135 | 2300 / 2025 |
| heldout | hotscan s180 I30 | 45 | 0.928 | 1.002 | 1.091 | 906 / 830 |
| heldout | hotscan s180 I30 | 75 | 1.001 | 1.002 | 1.201 | 906 / 754 |
| heldout | hotscan s180 I30 | 120 | 1.002 | 1.002 | 1.589 | 906 / 568 |
| heldout | hotscan s300 I50 | 45 | 1.001 | 1.089 | 1.150 | 1344 / 1168 |
| heldout | hotscan s300 I50 | 75 | 0.959 | 1.002 | 1.127 | 1206 / 1070 |
| heldout | hotscan s300 I50 | 120 | 1.001 | 1.002 | 1.229 | 1206 / 980 |
| heldout | loop L130 | 45 | 1.001 | 1.001 | 1.202 | 520 / 432 |
| heldout | loop L130 | 75 | 1.001 | 1.001 | 1.395 | 520 / 372 |
| heldout | loop L130 | 120 | 1.001 | 1.001 | 2.818 | 520 / 183 |
| heldout | loop L70 | 45 | 1.001 | 1.001 | 1.611 | 420 / 260 |
| heldout | loop L70 | 75 | 1.011 | 1.011 | 1.009 | 70 / 70 |
| heldout | loop L70 | 120 | 1.011 | 1.011 | 1.009 | 70 / 70 |
| heldout | mixed s160 I30 | 45 | 0.893 | 1.053 | 1.039 | 980 / 944 |
| heldout | mixed s160 I30 | 75 | 0.989 | 1.002 | 1.001 | 932 / 932 |
| heldout | mixed s160 I30 | 120 | 0.977 | 1.003 | 1.085 | 932 / 859 |
| heldout | pollute s80 | 45 | 1.001 | 1.002 | 1.145 | 472 / 412 |
| heldout | pollute s80 | 75 | 1.001 | 1.115 | 1.145 | 472 / 412 |
| heldout | pollute s80 | 120 | 0.947 | 1.002 | 1.001 | 412 / 412 |
| heldout | seq s300 | 45 | 1.001 | 1.001 | 1.000 | 900 / 900 |
| heldout | seq s300 | 75 | 1.001 | 1.001 | 1.089 | 900 / 826 |
| heldout | seq s300 | 120 | 1.001 | 1.001 | 1.151 | 900 / 781 |
| heldout | wset h36 | 45 | 1.034 | 1.034 | 1.031 | 36 / 36 |
| heldout | wset h36 | 75 | 1.034 | 1.034 | 1.031 | 36 / 36 |
| heldout | wset h36 | 120 | 1.034 | 1.034 | 1.031 | 36 / 36 |
| heldout | zipf U150 k4 | 45 | 0.920 | 1.034 | 1.172 | 255 / 221 |
| heldout | zipf U150 k4 | 75 | 0.964 | 1.110 | 1.118 | 102 / 96 |
| heldout | zipf U150 k4 | 120 | 1.072 | 1.072 | 1.070 | 88 / 88 |
| heldout | zipf U350 k2 | 45 | 0.993 | 1.011 | 1.045 | 3950 / 3778 |
| heldout | zipf U350 k2 | 75 | 0.986 | 1.026 | 1.080 | 3200 / 2962 |
| heldout | zipf U350 k2 | 120 | 0.977 | 1.032 | 1.162 | 2223 / 1911 |
