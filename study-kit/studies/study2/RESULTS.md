# Study 2 — machine results

Produced by `analyze_study2.py` and `churn_analysis.py` on 2026-09-02 from the seven confirmatory runs completed the
same day (validator tag `study1`, 157 rules; per-run provenance in each `results/<endpoint>/<model>/run_meta*.json`,
analysis provenance in `analysis_meta.json`). Definitions are in [PROTOCOL.md](PROTOCOL.md) — this file reports, it
does not re-specify. Confirmatory contrasts: A2 − A1 and A3 − A1; all other contrasts are exploratory.
Correctness = agreement with the reference result (all K instances); the validator's own verdicts appear only in the
round-0 detection tables and the churn breakdown.
The reviewer-requested post-hoc controls are reported separately in the last section.

Runs: MIMIC-IV (285 questions, single instance) for qwen3.5:9b, gpt-oss:20b, qwen3.8:27b; Synthea (544 questions,
base + 5 instance schemas) for the same three models and for gpt-4.1 (Azure; not run on MIMIC — PhysioNet human-review
opt-out not confirmed). The F0023 corrected-gold sensitivity (PROTOCOL amendment 2026-08-26) was not computed for
these runs.

## Arm tables, contrasts and round-0 detection (`analyze_study2.py`)

### qwen3.5-9b · mimic — 285 questions with all arms, 45 clusters (unit: template)

| Arm | correct (all K) | correct (base) | executes | silent-wrong | mean rounds | mean completion tokens | final timeouts (known) | any-round timeouts | truncated generations | context-budget stops | `public.` prefix |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A0 | 0.049 | 0.049 | 0.463 | 0.414 | 0.00 | 222 | 0/153 failures | 0 | 5 | 0 | 0 |
| A1 | 0.102 | 0.102 | 0.751 | 0.649 | 0.92 | 391 | 1/71 failures | 1 | 5 | 0 | 0 |
| A2 | 0.126 | 0.126 | 0.695 | 0.568 | 1.58 | 540 | 2/87 failures | 2 | 5 | 0 | 0 |
| A3 | 0.158 | 0.158 | 0.821 | 0.663 | 1.74 | 570 | 1/51 failures | 2 | 6 | 0 | 0 |
| A2e | 0.077 | 0.077 | 0.695 | 0.618 | 1.01 | 452 | 0/87 failures | 0 | 5 | 0 | 0 |
| A2E | 0.074 | 0.074 | 0.667 | 0.593 | 0.76 | 399 | 0/95 failures | 0 | 6 | 0 | 0 |
| A4 | 0.091 | 0.091 | 0.709 | 0.618 | 0.85 | 415 | 0/83 failures | 0 | 6 | 0 | 0 |

Final-round timeouts are only identifiable when the harness recorded `base_error` (runs after 2026-09-02); earlier runs show the any-round count from fed-back messages.

| Contrast | status | risk difference | 95% cluster-bootstrap CI | discordant (b/c) | McNemar p | MDE at observed discordance |
|---|---|---|---|---|---|---|
| A2 − A1 | confirmatory | +0.025 | [-0.020, +0.065] | 16/9 | 0.23 | 0.049 (ψ = 0.09) |
| A3 − A1 | confirmatory | +0.056 | [+0.017, +0.098] | 19/3 | 0.000855 | 0.046 (ψ = 0.08) |
| A1 − A0 | exploratory | +0.053 | [+0.023, +0.094] | 15/0 | 6.1e-05 | 0.038 (ψ = 0.05) |
| A2 − A0 | exploratory | +0.077 | [+0.045, +0.119] | 22/0 | 4.77e-07 | 0.046 (ψ = 0.08) |
| A3 − A0 | exploratory | +0.109 | [+0.068, +0.156] | 31/0 | 9.31e-10 | 0.055 (ψ = 0.11) |
| A2e − A0 | exploratory | +0.028 | [+0.006, +0.059] | 8/0 | 0.00781 | 0.028 (ψ = 0.03) |
| A2E − A1 | exploratory | -0.028 | [-0.063, -0.003] | 3/11 | 0.0574 | 0.037 (ψ = 0.05) |
| A4 − A1 | exploratory | -0.011 | [-0.033, +0.008] | 3/6 | 0.508 | 0.030 (ψ = 0.03) |
| A4 − A0 | exploratory | +0.042 | [+0.012, +0.082] | 12/0 | 0.000488 | 0.034 (ψ = 0.04) |

#### Round-0 detection (validator re-run on the shared round-0 query)

| round-0 outcome vs gold | n | error tier fired | any finding |
|---|---|---|---|
| crash | 153 | 147 (0.96) | 152 (0.99) |
| silent-wrong | 118 | 1 (0.01) | 115 (0.97) |
| correct | 14 | 0 (0.00) | 12 (0.86) |

Error tier: sensitivity for gold-wrong 0.546 (silent-wrong alone 0.008), specificity on gold-correct 1.000.
Cross-check against the run's own error-tier triggers (A2E/A4 round 1): 0/285 disagree.

### gpt-oss-20b · mimic — 285 questions with all arms, 45 clusters (unit: template)

| Arm | correct (all K) | correct (base) | executes | silent-wrong | mean rounds | mean completion tokens | final timeouts (known) | any-round timeouts | truncated generations | context-budget stops | `public.` prefix |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A0 | 0.804 | 0.804 | 0.905 | 0.102 | 0.00 | 758 | 0/27 failures | 0 | 0 | 0 | 0 |
| A1 | 0.860 | 0.860 | 0.996 | 0.137 | 0.10 | 837 | 0/1 failures | 0 | 0 | 0 | 0 |
| A2 | 0.842 | 0.842 | 0.968 | 0.126 | 0.25 | 930 | 0/9 failures | 0 | 3 | 0 | 0 |
| A3 | 0.863 | 0.863 | 1.000 | 0.137 | 0.24 | 925 | 0/0 failures | 0 | 3 | 0 | 0 |
| A2e | 0.846 | 0.846 | 0.975 | 0.130 | 0.10 | 856 | 0/7 failures | 0 | 1 | 0 | 0 |
| A2E | 0.853 | 0.853 | 0.986 | 0.133 | 0.09 | 807 | 0/4 failures | 0 | 0 | 0 | 0 |
| A4 | 0.867 | 0.867 | 1.000 | 0.133 | 0.10 | 816 | 0/0 failures | 0 | 0 | 0 | 0 |

Final-round timeouts are only identifiable when the harness recorded `base_error` (runs after 2026-09-02); earlier runs show the any-round count from fed-back messages.

| Contrast | status | risk difference | 95% cluster-bootstrap CI | discordant (b/c) | McNemar p | MDE at observed discordance |
|---|---|---|---|---|---|---|
| A2 − A1 | confirmatory | -0.018 | [-0.046, +0.003] | 1/6 | 0.125 | 0.025 (ψ = 0.02) |
| A3 − A1 | confirmatory | +0.004 | [+0.000, +0.012] | 1/0 | 1 | 0.004 (ψ = 0.00) |
| A1 − A0 | exploratory | +0.056 | [+0.024, +0.101] | 16/0 | 3.05e-05 | 0.040 (ψ = 0.06) |
| A2 − A0 | exploratory | +0.039 | [+0.011, +0.075] | 12/1 | 0.00342 | 0.036 (ψ = 0.05) |
| A3 − A0 | exploratory | +0.060 | [+0.027, +0.105] | 17/0 | 1.53e-05 | 0.041 (ψ = 0.06) |
| A2e − A0 | exploratory | +0.042 | [+0.017, +0.077] | 12/0 | 0.000488 | 0.034 (ψ = 0.04) |
| A2E − A1 | exploratory | -0.007 | [-0.030, +0.015] | 2/4 | 0.688 | 0.022 (ψ = 0.02) |
| A4 − A1 | exploratory | +0.007 | [+0.000, +0.023] | 2/0 | 0.5 | 0.008 (ψ = 0.01) |
| A4 − A0 | exploratory | +0.063 | [+0.030, +0.109] | 18/0 | 7.63e-06 | 0.042 (ψ = 0.06) |

#### Round-0 detection (validator re-run on the shared round-0 query)

| round-0 outcome vs gold | n | error tier fired | any finding |
|---|---|---|---|
| crash | 27 | 23 (0.85) | 25 (0.93) |
| silent-wrong | 29 | 0 (0.00) | 1 (0.03) |
| correct | 229 | 0 (0.00) | 26 (0.11) |

Error tier: sensitivity for gold-wrong 0.411 (silent-wrong alone 0.000), specificity on gold-correct 1.000.
Cross-check against the run's own error-tier triggers (A2E/A4 round 1): 0/285 disagree.

### qwen3.8-27b · mimic — 285 questions with all arms, 45 clusters (unit: template)

| Arm | correct (all K) | correct (base) | executes | silent-wrong | mean rounds | mean completion tokens | final timeouts (known) | any-round timeouts | truncated generations | context-budget stops | `public.` prefix |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A0 | 0.779 | 0.779 | 0.853 | 0.074 | 0.00 | 537 | 3/42 failures | 3 | 0 | 0 | 0 |
| A1 | 0.867 | 0.867 | 1.000 | 0.133 | 0.17 | 591 | 0/0 failures | 3 | 0 | 0 | 0 |
| A2 | 0.853 | 0.853 | 0.982 | 0.130 | 0.13 | 575 | 3/5 failures | 3 | 0 | 0 | 0 |
| A3 | 0.867 | 0.867 | 1.000 | 0.133 | 0.15 | 594 | 0/0 failures | 3 | 0 | 0 | 0 |
| A2e | 0.853 | 0.853 | 0.982 | 0.130 | 0.13 | 575 | 3/5 failures | 3 | 0 | 0 | 0 |
| A2E | 0.853 | 0.853 | 0.982 | 0.130 | 0.13 | 575 | 3/5 failures | 3 | 0 | 0 | 0 |
| A4 | 0.867 | 0.867 | 1.000 | 0.133 | 0.15 | 586 | 0/0 failures | 3 | 0 | 0 | 0 |

Final-round timeouts are only identifiable when the harness recorded `base_error` (runs after 2026-09-02); earlier runs show the any-round count from fed-back messages.

| Contrast | status | risk difference | 95% cluster-bootstrap CI | discordant (b/c) | McNemar p | MDE at observed discordance |
|---|---|---|---|---|---|---|
| A2 − A1 | confirmatory | -0.014 | [-0.036, +0.000] | 0/4 | 0.125 | 0.015 (ψ = 0.01) |
| A3 − A1 | confirmatory | +0.000 | [+0.000, +0.000] | 0/0 | 1 | — |
| A1 − A0 | exploratory | +0.088 | [+0.025, +0.170] | 25/0 | 5.96e-08 | 0.049 (ψ = 0.09) |
| A2 − A0 | exploratory | +0.074 | [+0.015, +0.157] | 21/0 | 9.54e-07 | 0.045 (ψ = 0.07) |
| A3 − A0 | exploratory | +0.088 | [+0.027, +0.175] | 25/0 | 5.96e-08 | 0.049 (ψ = 0.09) |
| A2e − A0 | exploratory | +0.074 | [+0.013, +0.151] | 21/0 | 9.54e-07 | 0.045 (ψ = 0.07) |
| A2E − A1 | exploratory | -0.014 | [-0.033, +0.000] | 0/4 | 0.125 | 0.015 (ψ = 0.01) |
| A4 − A1 | exploratory | +0.000 | [+0.000, +0.000] | 0/0 | 1 | — |
| A4 − A0 | exploratory | +0.088 | [+0.025, +0.170] | 25/0 | 5.96e-08 | 0.049 (ψ = 0.09) |

#### Round-0 detection (validator re-run on the shared round-0 query)

| round-0 outcome vs gold | n | error tier fired | any finding |
|---|---|---|---|
| crash | 42 | 38 (0.90) | 38 (0.90) |
| silent-wrong | 21 | 0 (0.00) | 0 (0.00) |
| correct | 222 | 0 (0.00) | 0 (0.00) |

Error tier: sensitivity for gold-wrong 0.603 (silent-wrong alone 0.000), specificity on gold-correct 1.000.
Cross-check against the run's own error-tier triggers (A2E/A4 round 1): 0/285 disagree.

### qwen3.5-9b · synthea-remote — 544 questions with all arms, 55 clusters (unit: template)

| Arm | correct (all K) | correct (base) | executes | silent-wrong | mean rounds | mean completion tokens | final timeouts (known) | any-round timeouts | truncated generations | context-budget stops | `public.` prefix |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A0 | 0.211 | 0.213 | 0.428 | 0.217 | 0.00 | 268 | 0/311 failures | 0 | 14 | 0 | 0 |
| A1 | 0.388 | 0.390 | 0.717 | 0.329 | 0.97 | 551 | 0/154 failures | 0 | 15 | 0 | 0 |
| A2 | 0.392 | 0.393 | 0.704 | 0.312 | 1.62 | 656 | 0/161 failures | 0 | 15 | 1 | 0 |
| A3 | 0.449 | 0.450 | 0.824 | 0.375 | 1.71 | 702 | 0/96 failures | 0 | 15 | 0 | 0 |
| A2e | 0.377 | 0.379 | 0.700 | 0.324 | 1.06 | 545 | 0/163 failures | 0 | 15 | 1 | 0 |
| A2E | 0.351 | 0.353 | 0.673 | 0.322 | 0.81 | 474 | 0/178 failures | 0 | 15 | 1 | 0 |
| A4 | 0.369 | 0.371 | 0.697 | 0.327 | 0.86 | 484 | 0/165 failures | 0 | 15 | 1 | 0 |

Final-round timeouts are only identifiable when the harness recorded `base_error` (runs after 2026-09-02); earlier runs show the any-round count from fed-back messages.

| Contrast | status | risk difference | 95% cluster-bootstrap CI | discordant (b/c) | McNemar p | MDE at observed discordance |
|---|---|---|---|---|---|---|
| A2 − A1 | confirmatory | +0.004 | [-0.041, +0.044] | 37/35 | 0.906 | 0.044 (ψ = 0.13) |
| A3 − A1 | confirmatory | +0.061 | [+0.004, +0.123] | 57/24 | 0.000317 | 0.047 (ψ = 0.15) |
| A1 − A0 | exploratory | +0.176 | [+0.115, +0.247] | 96/0 | 2.52e-29 | 0.051 (ψ = 0.18) |
| A2 − A0 | exploratory | +0.180 | [+0.110, +0.255] | 102/4 | 1.27e-25 | 0.053 (ψ = 0.19) |
| A3 − A0 | exploratory | +0.237 | [+0.163, +0.321] | 133/4 | 1.66e-34 | 0.061 (ψ = 0.25) |
| A2e − A0 | exploratory | +0.165 | [+0.100, +0.247] | 90/0 | 1.62e-27 | 0.049 (ψ = 0.17) |
| A2E − A1 | exploratory | -0.037 | [-0.066, -0.012] | 9/29 | 0.00166 | 0.032 (ψ = 0.07) |
| A4 − A1 | exploratory | -0.018 | [-0.042, +0.004] | 9/19 | 0.0872 | 0.028 (ψ = 0.05) |
| A4 − A0 | exploratory | +0.158 | [+0.094, +0.236] | 86/0 | 2.58e-26 | 0.048 (ψ = 0.16) |

#### Round-0 detection (validator re-run on the shared round-0 query)

| round-0 outcome vs gold | n | error tier fired | any finding |
|---|---|---|---|
| crash | 311 | 304 (0.98) | 310 (1.00) |
| silent-wrong | 118 | 1 (0.01) | 113 (0.96) |
| correct | 115 | 0 (0.00) | 112 (0.97) |

Error tier: sensitivity for gold-wrong 0.711 (silent-wrong alone 0.008), specificity on gold-correct 1.000.
Cross-check against the run's own error-tier triggers (A2E/A4 round 1): 0/544 disagree.

### gpt-oss-20b · synthea-remote — 544 questions with all arms, 55 clusters (unit: template)

| Arm | correct (all K) | correct (base) | executes | silent-wrong | mean rounds | mean completion tokens | final timeouts (known) | any-round timeouts | truncated generations | context-budget stops | `public.` prefix |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A0 | 0.785 | 0.787 | 0.827 | 0.042 | 0.00 | 891 | 0/94 failures | 0 | 2 | 0 | 0 |
| A1 | 0.934 | 0.936 | 0.994 | 0.061 | 0.19 | 1036 | 0/3 failures | 0 | 3 | 0 | 0 |
| A2 | 0.897 | 0.899 | 0.960 | 0.062 | 0.37 | 1107 | 0/22 failures | 0 | 4 | 0 | 0 |
| A3 | 0.928 | 0.930 | 0.996 | 0.068 | 0.39 | 1130 | 0/2 failures | 0 | 7 | 0 | 0 |
| A2e | 0.904 | 0.906 | 0.961 | 0.057 | 0.16 | 1016 | 0/21 failures | 0 | 4 | 0 | 0 |
| A2E | 0.910 | 0.912 | 0.967 | 0.057 | 0.15 | 967 | 0/18 failures | 0 | 2 | 0 | 0 |
| A4 | 0.930 | 0.932 | 0.998 | 0.068 | 0.19 | 996 | 0/1 failures | 0 | 3 | 0 | 0 |

Final-round timeouts are only identifiable when the harness recorded `base_error` (runs after 2026-09-02); earlier runs show the any-round count from fed-back messages.

| Contrast | status | risk difference | 95% cluster-bootstrap CI | discordant (b/c) | McNemar p | MDE at observed discordance |
|---|---|---|---|---|---|---|
| A2 − A1 | confirmatory | -0.037 | [-0.059, -0.016] | 4/24 | 0.00018 | 0.028 (ψ = 0.05) |
| A3 − A1 | confirmatory | -0.006 | [-0.016, +0.004] | 4/7 | 0.549 | 0.018 (ψ = 0.02) |
| A1 − A0 | exploratory | +0.149 | [+0.083, +0.229] | 81/0 | 8.27e-25 | 0.047 (ψ = 0.15) |
| A2 − A0 | exploratory | +0.112 | [+0.051, +0.183] | 66/5 | 1.19e-14 | 0.044 (ψ = 0.13) |
| A3 − A0 | exploratory | +0.143 | [+0.078, +0.217] | 81/3 | 1.02e-20 | 0.048 (ψ = 0.15) |
| A2e − A0 | exploratory | +0.119 | [+0.063, +0.185] | 65/0 | 5.42e-20 | 0.042 (ψ = 0.12) |
| A2E − A1 | exploratory | -0.024 | [-0.041, -0.008] | 3/16 | 0.00443 | 0.023 (ψ = 0.03) |
| A4 − A1 | exploratory | -0.004 | [-0.023, +0.010] | 3/5 | 0.727 | 0.015 (ψ = 0.01) |
| A4 − A0 | exploratory | +0.145 | [+0.086, +0.215] | 79/0 | 3.31e-24 | 0.046 (ψ = 0.15) |

#### Round-0 detection (validator re-run on the shared round-0 query)

| round-0 outcome vs gold | n | error tier fired | any finding |
|---|---|---|---|
| crash | 94 | 78 (0.83) | 84 (0.89) |
| silent-wrong | 23 | 0 (0.00) | 4 (0.17) |
| correct | 427 | 0 (0.00) | 65 (0.15) |

Error tier: sensitivity for gold-wrong 0.667 (silent-wrong alone 0.000), specificity on gold-correct 1.000.
Cross-check against the run's own error-tier triggers (A2E/A4 round 1): 0/544 disagree.

### qwen3.8-27b · synthea-remote — 544 questions with all arms, 55 clusters (unit: template)

| Arm | correct (all K) | correct (base) | executes | silent-wrong | mean rounds | mean completion tokens | final timeouts (known) | any-round timeouts | truncated generations | context-budget stops | `public.` prefix |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A0 | 0.803 | 0.805 | 0.860 | 0.057 | 0.00 | 635 | 2/76 failures | 2 | 1 | 0 | 0 |
| A1 | 0.926 | 0.930 | 1.000 | 0.074 | 0.17 | 695 | 0/0 failures | 2 | 1 | 0 | 0 |
| A2 | 0.925 | 0.926 | 0.985 | 0.061 | 0.22 | 725 | 2/8 failures | 2 | 3 | 0 | 0 |
| A3 | 0.934 | 0.939 | 1.000 | 0.066 | 0.24 | 721 | 0/0 failures | 2 | 1 | 0 | 0 |
| A2e | 0.921 | 0.923 | 0.989 | 0.068 | 0.14 | 686 | 2/6 failures | 2 | 1 | 0 | 0 |
| A2E | 0.921 | 0.923 | 0.989 | 0.068 | 0.13 | 681 | 2/6 failures | 2 | 1 | 0 | 0 |
| A4 | 0.925 | 0.928 | 0.998 | 0.074 | 0.15 | 699 | 0/1 failures | 2 | 2 | 0 | 0 |

Final-round timeouts are only identifiable when the harness recorded `base_error` (runs after 2026-09-02); earlier runs show the any-round count from fed-back messages.

| Contrast | status | risk difference | 95% cluster-bootstrap CI | discordant (b/c) | McNemar p | MDE at observed discordance |
|---|---|---|---|---|---|---|
| A2 − A1 | confirmatory | -0.002 | [-0.015, +0.018] | 7/8 | 1 | 0.020 (ψ = 0.03) |
| A3 − A1 | confirmatory | +0.007 | [-0.009, +0.030] | 9/5 | 0.424 | 0.020 (ψ = 0.03) |
| A1 − A0 | exploratory | +0.123 | [+0.050, +0.209] | 67/0 | 1.36e-20 | 0.043 (ψ = 0.12) |
| A2 − A0 | exploratory | +0.121 | [+0.048, +0.210] | 66/0 | 2.71e-20 | 0.042 (ψ = 0.12) |
| A3 − A0 | exploratory | +0.131 | [+0.052, +0.223] | 71/0 | 8.47e-22 | 0.044 (ψ = 0.13) |
| A2e − A0 | exploratory | +0.118 | [+0.036, +0.210] | 64/0 | 1.08e-19 | 0.042 (ψ = 0.12) |
| A2E − A1 | exploratory | -0.006 | [-0.014, +0.002] | 1/4 | 0.375 | 0.010 (ψ = 0.01) |
| A4 − A1 | exploratory | -0.002 | [-0.006, +0.000] | 2/3 | 1 | 0.010 (ψ = 0.01) |
| A4 − A0 | exploratory | +0.121 | [+0.043, +0.216] | 66/0 | 2.71e-20 | 0.042 (ψ = 0.12) |

#### Round-0 detection (validator re-run on the shared round-0 query)

| round-0 outcome vs gold | n | error tier fired | any finding |
|---|---|---|---|
| crash | 76 | 71 (0.93) | 72 (0.95) |
| silent-wrong | 31 | 0 (0.00) | 10 (0.32) |
| correct | 437 | 0 (0.00) | 25 (0.06) |

Error tier: sensitivity for gold-wrong 0.664 (silent-wrong alone 0.000), specificity on gold-correct 1.000.
Cross-check against the run's own error-tier triggers (A2E/A4 round 1): 0/544 disagree.

### gpt-4.1-azure · synthea-remote — 544 questions with all arms, 55 clusters (unit: template)

| Arm | correct (all K) | correct (base) | executes | silent-wrong | mean rounds | mean completion tokens | final timeouts (known) | any-round timeouts | truncated generations | context-budget stops | `public.` prefix |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A0 | 0.868 | 0.868 | 0.961 | 0.094 | 0.00 | 162 | 2/21 failures | 2 | 0 | 0 | 0 |
| A1 | 0.899 | 0.899 | 1.000 | 0.101 | 0.05 | 176 | 0/0 failures | 2 | 0 | 0 | 0 |
| A2 | 0.912 | 0.912 | 0.965 | 0.053 | 0.15 | 182 | 2/19 failures | 2 | 0 | 0 | 0 |
| A3 | 0.941 | 0.941 | 1.000 | 0.059 | 0.19 | 193 | 0/0 failures | 2 | 0 | 0 | 0 |
| A2e | 0.869 | 0.869 | 0.965 | 0.096 | 0.01 | 164 | 2/19 failures | 2 | 0 | 0 | 0 |
| A2E | 0.869 | 0.869 | 0.965 | 0.096 | 0.01 | 164 | 2/19 failures | 2 | 0 | 0 | 0 |
| A4 | 0.899 | 0.899 | 1.000 | 0.101 | 0.05 | 175 | 0/0 failures | 2 | 0 | 0 | 0 |

Final-round timeouts are only identifiable when the harness recorded `base_error` (runs after 2026-09-02); earlier runs show the any-round count from fed-back messages.

| Contrast | status | risk difference | 95% cluster-bootstrap CI | discordant (b/c) | McNemar p | MDE at observed discordance |
|---|---|---|---|---|---|---|
| A2 − A1 | confirmatory | +0.013 | [-0.045, +0.090] | 28/21 | 0.392 | 0.036 (ψ = 0.09) |
| A3 − A1 | confirmatory | +0.042 | [-0.010, +0.115] | 28/5 | 6.62e-05 | 0.030 (ψ = 0.06) |
| A1 − A0 | exploratory | +0.031 | [+0.014, +0.053] | 17/0 | 1.53e-05 | 0.022 (ψ = 0.03) |
| A2 − A0 | exploratory | +0.044 | [-0.008, +0.115] | 29/5 | 3.86e-05 | 0.030 (ψ = 0.06) |
| A3 − A0 | exploratory | +0.074 | [+0.018, +0.141] | 45/5 | 4.21e-09 | 0.037 (ψ = 0.09) |
| A2e − A0 | exploratory | +0.002 | [+0.000, +0.007] | 1/0 | 1 | 0.002 (ψ = 0.00) |
| A2E − A1 | exploratory | -0.029 | [-0.052, -0.011] | 0/16 | 3.05e-05 | 0.021 (ψ = 0.03) |
| A4 − A1 | exploratory | +0.000 | [+0.000, +0.000] | 0/0 | 1 | — |
| A4 − A0 | exploratory | +0.031 | [+0.013, +0.054] | 17/0 | 1.53e-05 | 0.022 (ψ = 0.03) |

#### Round-0 detection (validator re-run on the shared round-0 query)

| round-0 outcome vs gold | n | error tier fired | any finding |
|---|---|---|---|
| crash | 21 | 3 (0.14) | 5 (0.24) |
| silent-wrong | 51 | 0 (0.00) | 30 (0.59) |
| correct | 472 | 0 (0.00) | 45 (0.10) |

Error tier: sensitivity for gold-wrong 0.042 (silent-wrong alone 0.000), specificity on gold-correct 1.000.
Cross-check against the run's own error-tier triggers (A2E/A4 round 1): 0/544 disagree.

## Churn: what triggered the revisions and how they turned out (`churn_analysis.py`)

## qwen3.5-9b · mimic — 285 questions

Round-0 FastSSV report present on 279/285 questions: {'any error': 148, 'warnings only': 131}
| severity | rule | questions | Study-1 agent precision |
|---|---|---|---|
| error | data_quality.schema_validation | 273 | 50/50 |
| warning | concept_standardization.concept_domain_validation | 215 | 0/1 |
| warning | concept_standardization.standard_concept_enforcement | 125 | not in census |
| warning | concept_standardization.concept_literal_without_hierarchy | 48 | not in census |
| warning | concept_standardization.multiple_maps_to_targets | 47 | not in census |
| warning | anti_patterns.concept_name_lookup | 32 | not in census |
| warning | temporal.observation_period_anchoring | 27 | not in census |
| warning | data_quality.concept_name_whitespace | 19 | not in census |
| warning | temporal.nullable_end_date_null_handling | 18 | not in census |
| error | concept_standardization.concept_ancestor_max_levels_misuse | 15 | not in census |
| warning | anti_patterns.concept_code_requires_vocabulary_id | 13 | not in census |
| warning | concept_standardization.maps_to_target_standard_validation | 9 | not in census |

A2 transitions: {'stayed wrong': 245, 'wrong→correct': 22, 'stayed correct': 12, 'no revision': 6}
  improvements by triggering rule: [('data_quality.schema_validation', 12), ('concept_standardization.concept_literal_without_hierarchy', 11), ('concept_standardization.concept_domain_validation', 3), ('joins.observation_period_join_validation', 2), ('concept_standardization.standard_concept_enforcement', 2), ('anti_patterns.concept_name_lookup', 1)]

A3 transitions: {'stayed wrong': 237, 'wrong→correct': 31, 'stayed correct': 12, 'no revision': 5}
  improvements by triggering rule: [('data_quality.schema_validation', 18), ('concept_standardization.concept_literal_without_hierarchy', 13), ('concept_standardization.concept_domain_validation', 8), ('concept_standardization.standard_concept_enforcement', 6), ('joins.observation_period_join_validation', 2), ('temporal.observation_period_anchoring', 1)]

A1 fixed but A2 did not: 9 questions | DB error classes: {'missing column': 8, 'other': 1} | FastSSV report named the same object in 7
  of these, FastSSV had NO finding at all (no revision possible): 1

## gpt-oss-20b · mimic — 285 questions

Round-0 FastSSV report present on 52/285 questions: {'any error': 23, 'warnings only': 29}
| severity | rule | questions | Study-1 agent precision |
|---|---|---|---|
| warning | concept_standardization.standard_concept_enforcement | 31 | not in census |
| error | data_quality.schema_validation | 28 | 50/50 |
| warning | concept_standardization.concept_ancestor_self_include_redundancy | 22 | not in census |
| error | temporal.date_diff_interval_comparison | 7 | 5/5 |
| warning | domain_specific.drug_exposure_cardinality_validation | 6 | not in census |
| warning | anti_patterns.duplicate_column_alias | 1 | not in census |

A2 transitions: {'wrong→correct': 12, 'no revision': 233, 'stayed correct': 25, 'stayed wrong': 14, 'correct→wrong': 1}
  degradations by triggering rule: [('concept_standardization.standard_concept_enforcement', 1)]
  degradation classes: {'convention conflict': 1}
  improvements by triggering rule: [('data_quality.schema_validation', 9), ('temporal.date_diff_interval_comparison', 3), ('concept_standardization.standard_concept_enforcement', 3), ('anti_patterns.duplicate_column_alias', 1)]

A3 transitions: {'wrong→correct': 17, 'no revision': 231, 'stayed correct': 26, 'stayed wrong': 11}
  improvements by triggering rule: [('data_quality.schema_validation', 10), ('concept_standardization.standard_concept_enforcement', 5), ('temporal.date_diff_interval_comparison', 3), ('domain_specific.drug_exposure_cardinality_validation', 1), ('anti_patterns.duplicate_column_alias', 1)]

A1 fixed but A2 did not: 5 questions | DB error classes: {'syntax error': 1, 'missing column': 4} | FastSSV report named the same object in 2
  of these, FastSSV had NO finding at all (no revision possible): 2

## qwen3.8-27b · mimic — 285 questions

Round-0 FastSSV report present on 38/285 questions: {'any error': 38}
| severity | rule | questions | Study-1 agent precision |
|---|---|---|---|
| error | data_quality.schema_validation | 44 | 50/50 |

A2 transitions: {'no revision': 247, 'wrong→correct': 21, 'stayed wrong': 17}
  improvements by triggering rule: [('data_quality.schema_validation', 21)]

A3 transitions: {'no revision': 243, 'wrong→correct': 25, 'stayed wrong': 17}
  improvements by triggering rule: [('data_quality.schema_validation', 21)]

A1 fixed but A2 did not: 4 questions | DB error classes: {'other': 1, 'timeout': 3} | FastSSV report named the same object in 0
  of these, FastSSV had NO finding at all (no revision possible): 4

## qwen3.5-9b · synthea-remote — 544 questions

Round-0 FastSSV report present on 535/544 questions: {'any error': 305, 'warnings only': 230}
| severity | rule | questions | Study-1 agent precision |
|---|---|---|---|
| error | data_quality.schema_validation | 502 | 50/50 |
| warning | concept_standardization.concept_domain_validation | 408 | 0/1 |
| warning | concept_standardization.standard_concept_enforcement | 216 | not in census |
| warning | concept_standardization.concept_literal_without_hierarchy | 122 | not in census |
| warning | anti_patterns.concept_name_lookup | 90 | not in census |
| warning | concept_standardization.multiple_maps_to_targets | 66 | not in census |
| warning | data_quality.concept_name_whitespace | 60 | not in census |
| warning | temporal.observation_period_anchoring | 45 | not in census |
| warning | anti_patterns.concept_code_requires_vocabulary_id | 45 | not in census |
| warning | temporal.nullable_end_date_null_handling | 30 | not in census |
| error | concept_standardization.concept_ancestor_max_levels_misuse | 27 | not in census |
| warning | joins.observation_period_join_validation | 21 | not in census |

A2 transitions: {'stayed wrong': 321, 'wrong→correct': 102, 'stayed correct': 108, 'correct→wrong': 4, 'no revision': 9}
  degradations by triggering rule: [('concept_standardization.concept_domain_validation', 4), ('anti_patterns.concept_name_lookup', 4), ('data_quality.concept_name_whitespace', 4)]
  degradation classes: {'validator false positive': 4}
  improvements by triggering rule: [('data_quality.schema_validation', 91), ('concept_standardization.concept_domain_validation', 61), ('concept_standardization.standard_concept_enforcement', 41), ('concept_standardization.concept_literal_without_hierarchy', 28), ('joins.observation_period_join_validation', 20), ('temporal.observation_period_anchoring', 18)]

A3 transitions: {'wrong→correct': 133, 'stayed wrong': 291, 'stayed correct': 108, 'correct→wrong': 4, 'no revision': 8}
  degradations by triggering rule: [('concept_standardization.concept_domain_validation', 4), ('anti_patterns.concept_name_lookup', 4), ('data_quality.concept_name_whitespace', 4)]
  degradation classes: {'validator false positive': 4}
  improvements by triggering rule: [('data_quality.schema_validation', 115), ('concept_standardization.concept_domain_validation', 77), ('concept_standardization.standard_concept_enforcement', 53), ('concept_standardization.concept_literal_without_hierarchy', 34), ('temporal.observation_period_anchoring', 25), ('joins.observation_period_join_validation', 20)]

A1 fixed but A2 did not: 31 questions | DB error classes: {'missing column': 27, 'other': 3, 'type error': 1} | FastSSV report named the same object in 24
  of these, FastSSV had NO finding at all (no revision possible): 1

## gpt-oss-20b · synthea-remote — 544 questions

Round-0 FastSSV report present on 153/544 questions: {'any error': 78, 'warnings only': 75}
| severity | rule | questions | Study-1 agent precision |
|---|---|---|---|
| error | data_quality.schema_validation | 87 | 50/50 |
| warning | concept_standardization.standard_concept_enforcement | 45 | not in census |
| warning | temporal.observation_period_anchoring | 30 | not in census |
| warning | domain_specific.drug_exposure_cardinality_validation | 29 | not in census |
| warning | concept_standardization.concept_ancestor_self_include_redundancy | 29 | not in census |
| error | temporal.date_diff_interval_comparison | 20 | 5/5 |
| warning | data_quality.concept_name_whitespace | 9 | not in census |
| warning | anti_patterns.concept_name_lookup | 8 | not in census |
| warning | anti_patterns.concept_code_requires_vocabulary_id | 3 | not in census |
| warning | domain_specific.event_cardinality_validation | 3 | not in census |
| warning | concept_standardization.concept_literal_without_hierarchy | 1 | not in census |
| warning | anti_patterns.duplicate_column_alias | 1 | not in census |

A2 transitions: {'wrong→correct': 66, 'no revision': 391, 'stayed correct': 60, 'stayed wrong': 22, 'correct→wrong': 5}
  degradations by triggering rule: [('concept_standardization.standard_concept_enforcement', 3), ('domain_specific.drug_exposure_cardinality_validation', 2), ('temporal.observation_period_anchoring', 2), ('concept_standardization.concept_ancestor_self_include_redundancy', 1)]
  degradation classes: {'convention conflict': 5}
  improvements by triggering rule: [('data_quality.schema_validation', 56), ('concept_standardization.standard_concept_enforcement', 13), ('temporal.date_diff_interval_comparison', 11), ('temporal.observation_period_anchoring', 10), ('anti_patterns.concept_name_lookup', 5), ('data_quality.concept_name_whitespace', 5)]

A3 transitions: {'wrong→correct': 81, 'no revision': 381, 'stayed correct': 62, 'stayed wrong': 17, 'correct→wrong': 3}
  degradations by triggering rule: [('temporal.observation_period_anchoring', 2), ('domain_specific.drug_exposure_cardinality_validation', 1), ('concept_standardization.standard_concept_enforcement', 1)]
  degradation classes: {'convention conflict': 3}
  improvements by triggering rule: [('data_quality.schema_validation', 61), ('concept_standardization.standard_concept_enforcement', 14), ('temporal.date_diff_interval_comparison', 11), ('data_quality.concept_name_whitespace', 9), ('temporal.observation_period_anchoring', 9), ('anti_patterns.concept_name_lookup', 8)]

A1 fixed but A2 did not: 19 questions | DB error classes: {'type error': 3, 'other': 2, 'syntax error': 2, 'missing column': 12} | FastSSV report named the same object in 7
  of these, FastSSV had NO finding at all (no revision possible): 8

## qwen3.8-27b · synthea-remote — 544 questions

Round-0 FastSSV report present on 107/544 questions: {'warnings only': 36, 'any error': 71}
| severity | rule | questions | Study-1 agent precision |
|---|---|---|---|
| error | data_quality.schema_validation | 83 | 50/50 |
| warning | temporal.observation_period_anchoring | 34 | not in census |
| warning | joins.visit_occurrence_inner_join_validation | 7 | not in census |
| warning | domain_specific.drug_exposure_cardinality_validation | 1 | not in census |
| warning | concept_standardization.standard_concept_enforcement | 1 | not in census |
| warning | concept_standardization.concept_literal_without_hierarchy | 1 | not in census |
| warning | anti_patterns.join_key_validation | 1 | not in census |
| warning | joins.care_site_join_validation | 1 | not in census |

A2 transitions: {'no revision': 437, 'stayed correct': 25, 'wrong→correct': 66, 'stayed wrong': 16}
  improvements by triggering rule: [('data_quality.schema_validation', 61), ('temporal.observation_period_anchoring', 5), ('joins.visit_occurrence_inner_join_validation', 4), ('concept_standardization.standard_concept_enforcement', 1)]

A3 transitions: {'no revision': 433, 'wrong→correct': 71, 'stayed wrong': 15, 'stayed correct': 25}
  improvements by triggering rule: [('data_quality.schema_validation', 63), ('joins.visit_occurrence_inner_join_validation', 6), ('temporal.observation_period_anchoring', 6), ('concept_standardization.standard_concept_enforcement', 1), ('concept_standardization.concept_literal_without_hierarchy', 1), ('anti_patterns.join_key_validation', 1)]

A1 fixed but A2 did not: 8 questions | DB error classes: {'other': 3, 'timeout': 1, 'missing column': 4} | FastSSV report named the same object in 4
  of these, FastSSV had NO finding at all (no revision possible): 3

## gpt-4.1-azure · synthea-remote — 544 questions

Round-0 FastSSV report present on 80/544 questions: {'warnings only': 77, 'any error': 3}
| severity | rule | questions | Study-1 agent precision |
|---|---|---|---|
| warning | temporal.observation_period_anchoring | 41 | not in census |
| warning | data_quality.union_vs_union_all_clinical_events | 30 | not in census |
| warning | concept_standardization.standard_concept_enforcement | 7 | not in census |
| warning | domain_specific.year_of_birth_age_arithmetic | 7 | not in census |
| error | temporal.date_diff_interval_comparison | 2 | 5/5 |
| error | parse.syntax_error | 1 | not in census |
| warning | joins.left_join_then_where_on_right_table | 1 | not in census |

A2 transitions: {'no revision': 464, 'wrong→correct': 29, 'stayed correct': 40, 'stayed wrong': 6, 'correct→wrong': 5}
  degradations by triggering rule: [('temporal.observation_period_anchoring', 5), ('domain_specific.year_of_birth_age_arithmetic', 4)]
  degradation classes: {'convention conflict': 5}
  improvements by triggering rule: [('data_quality.union_vs_union_all_clinical_events', 28), ('temporal.date_diff_interval_comparison', 1), ('concept_standardization.standard_concept_enforcement', 1)]

A3 transitions: {'no revision': 448, 'wrong→correct': 45, 'stayed correct': 40, 'stayed wrong': 6, 'correct→wrong': 5}
  degradations by triggering rule: [('temporal.observation_period_anchoring', 5), ('domain_specific.year_of_birth_age_arithmetic', 4)]
  degradation classes: {'convention conflict': 5}
  improvements by triggering rule: [('data_quality.union_vs_union_all_clinical_events', 28), ('concept_standardization.standard_concept_enforcement', 3), ('parse.syntax_error', 1), ('temporal.date_diff_interval_comparison', 1)]

A1 fixed but A2 did not: 16 questions | DB error classes: {'semantic SQL error': 8, 'syntax error': 2, 'type error': 1, 'timeout': 2, 'missing column': 1, 'other': 2} | FastSSV report named the same object in 0
  of these, FastSSV had NO finding at all (no revision possible): 13

## Post-hoc controls (PROTOCOL amendment 2026-10-10, R1–R4)

Reviewer-requested arms, each specified in the amendment log before its own runs and after the confirmatory results,
so every contrast here is exploratory. Validator tag `study1` (157 rules), as for the confirmatory runs; the
revised rule set (tag `study-r4`) is reported in [`results_r4/ANALYSIS.md`](results_r4/ANALYSIS.md). Arm rates and
cluster-bootstrap contrasts from `analyze_study2.py` on `results/rebuttal/*/*/*/records.jsonl` (`analysis_meta.json`
beside each); counts, exact McNemar p, critic citations, reproducibility and full-schema repairs from
`control_analysis.py`.

A3c: A3's trigger and database message, FastSSV report replaced by a fixed neutral re-check request. A1r: the same
request after every round. A3L: FastSSV report replaced by a GPT-4.1 critic given the SQL, the full 157-rule catalogue
and the CDM column listing. Full columns: the pre-specified `--schema full` prompt condition.

### Report content against revision opportunity (correct, all K)

| Run | A1 | A3 | A3c | A3 − A3c | A3c − A1 |
|---|---|---|---|---|---|
| qwen3.5-9b · mimic | 0.102 | 0.161 | 0.105 | **+0.056** [+0.015, +0.102] | +0.004 [−0.017, +0.020] |
| qwen3.5-9b · synthea-remote | 0.388 | 0.449 | 0.423 | +0.026 [−0.026, +0.078] | +0.035 [−0.006, +0.078] |
| gpt-4.1 · synthea-remote | 0.899 | 0.939 | 0.932 | +0.007 [−0.006, +0.021] | +0.033 [−0.017, +0.096] |
| gpt-4.1 · synthea-remote, full columns | 0.892 | 0.934 | 0.941 | −0.007 [−0.018, +0.002] | +0.050 [−0.005, +0.119] |

For the smallest model on MIMIC-IV the report's content carries the gain; for GPT-4.1 a neutral request at the rounds
FastSSV triggers recovers most of it.

### Blanket re-check and language-model critic (gpt-4.1 · synthea-remote)

| Arm | Correct | Revised | Correct drafts sent back | Repaired / broken | Revision calls |
|---|---|---|---|---|---|
| A1 | 489/544 | 21 | 0/472 | 17 / 0 | 24 |
| A3 | 511/544 | 96 | 45/472 | 45 / 6 | 104 |
| A3c | 507/544 | 96 | 45/472 | 41 / 6 | 127 |
| A1r | 497/544 | 544 | 472/472 | 44 / 19 | 878 |
| A3L | 491/544 | 482 | 416/472 | 27 / 8 | 1015 |

| Contrast | Risk difference [95% CI] | Discordant (b/c) | Exact McNemar p |
|---|---|---|---|
| A3 − A1 | +0.040 [−0.012, +0.117] | 28/6 | 0.0002 |
| A3 − A3c | +0.007 [−0.006, +0.021] | 7/3 | 0.34 |
| A3c − A1r | +0.018 [−0.019, +0.056] | 19/9 | 0.087 |
| A3 − A1r | +0.026 [−0.016, +0.066] | 24/10 | 0.024 |
| A1r − A1 | +0.015 [−0.049, +0.085] | 30/22 | 0.33 |
| A3 − A3L | +0.037 [+0.000, +0.087] | 24/4 | 0.0002 |
| A3L − A1 | +0.004 [−0.026, +0.035] | 12/10 | 0.83 |

A3 − A1r was added after the A1r results were seen (post hoc). The critic sent 88% of correct drafts back against
FastSSV's 9.5% and gained nothing over database feedback.

**Critic rule citations.** The critic cited rule ids absent from the `study1` catalogue 57 times, across 11 distinct
ids. Nine are real rules under the wrong category (55 citations; 36 are `data_quality.date_diff_interval_comparison`
for `temporal.date_diff_interval_comparison`); two are garbled variants of
`concept_standardization.concept_literal_without_hierarchy` (2 citations). The ML4H rebuttal's "cited 55 rules that
do not exist in the catalogue" is wrong on both counts: 55 is the number of citations of real but miscategorised
rules, not a number of non-existent rules.

### Reproducibility of the re-run arms

Per-question final outcome against the confirmatory run, same round 0: A1 285/285 (qwen3.5-9b · mimic), 544/544
(qwen3.5-9b · synthea-remote), 544/544 (gpt-4.1 · synthea-remote); A3 284/285, 544/544, 543/544.

### Full column listing (gpt-4.1 · synthea-remote)

A3 repaired 43 queries and broke 7. 31 of the 43 repairs followed a FastSSV report, and 30 of those reports had no
schema or parse finding. (The ML4H rebuttal's "Of the 43 queries repaired after a FastSSV report, 30…" conflates the
43 repairs with the 31 that followed a report; "30 of 43 repairs followed reports containing only non-schema
findings" is correct.)
