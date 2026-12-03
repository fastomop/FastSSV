# Study 2 — R5 runs (revised validator r4)

Sections: MIMIC on DuckDB (below); Synthea replications with GPT-4.1, including the R1/R2 controls
(`## Synthea replications`), and the three local models on Synthea with the qwen3.5-9b controls. All R5 runs
finished 2026-11-14 23:40 UTC.

## MIMIC on DuckDB

Run under amendment R5 (PROTOCOL.md; reporting per the 2026-11-15 entry). The frozen run is in `results/`. This run differs from
the September MIMIC run in three things at once: validator (85-rule r4 vs the frozen 157), engine (DuckDB
`mimic_to_omop.duckdb` vs the retired PostgreSQL), and the prompt's dialect name. Gold answers are identical on
all 285 frozen questions. Run 2026-11-13 22:35 to 2026-11-14 03:04 UTC on the database host; records, run_meta and
analysis_meta are copied here (SQL, scores, vocabulary concepts and engine error text only; no MIMIC rows).

Reproduce: `uv run --frozen --no-sync python studies/study2/analyze_study2.py studies/study2/results_r4/mimic-duckdb/<model>/records.jsonl`
(the detection table needs the DuckDB file, so it only runs on the DB host).

### Summary

| Model | A0 | A1 | A2 | A3 | A2 − A1 [95% CI] (b/c) | A3 − A1 [95% CI] (b/c) | Sept A2 − A1 (b/c) |
|---|---|---|---|---|---|---|---|
| qwen3.5-9b | .056 | .119 | .361 | .372 | +.242 [+.115, +.367] (75/6) | +.253 [+.128, +.369] (75/3) | +.025 (16/9) |
| gpt-oss-20b | .782 | .832 | .842 | .860 | +.011 [−.021, +.048] (9/6) | +.028 [−.005, +.073] (10/2) | −.018 (1/6) |
| qwen3.8-27b | .779 | .877 | .888 | .895 | +.011 [−.009, +.042] (4/1) | +.018 [+.000, +.059] (5/0) | −.014 (0/4) |

qwen3.5-9b: 67 of the 75 A2-over-A1 gains had the WARNING `concept_literal_without_hierarchy` in the round-1
feedback (the model then added a `concept_ancestor` descendant join); the gains span 18 of 45 templates, led by
F0008 (14), F0011 (14), F0005 (11), F0034 (9), F0052 (7). The error-tier-only arms (A2E, A4) equal A1 for every model.
Round-0 error tier: specificity 1.000 on gold-correct queries for all three models; 0 of 166 silent-wrong round-0
queries flagged at error tier; 0/285 trigger mismatches against the run.

### Full output

=== qwen3.5-9b

### qwen3.5-9b · mimic-duckdb — 285 questions with all arms, 45 clusters (unit: template)

| Arm | correct (all K) | correct (base) | executes | silent-wrong | mean rounds | mean completion tokens | final timeouts (known) | any-round timeouts | truncated generations | context-budget stops | `public.` prefix |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A0 | 0.056 | 0.056 | 0.456 | 0.400 | 0.00 | 231 | 0/155 failures | 0 | 6 | 0 | 0 |
| A1 | 0.119 | 0.119 | 0.737 | 0.618 | 0.94 | 391 | 0/75 failures | 0 | 6 | 0 | 0 |
| A2 | 0.361 | 0.361 | 0.779 | 0.418 | 1.59 | 493 | 0/63 failures | 0 | 6 | 0 | 0 |
| A3 | 0.372 | 0.372 | 0.811 | 0.439 | 1.61 | 496 | 0/54 failures | 0 | 6 | 0 | 0 |
| A2e | 0.123 | 0.123 | 0.779 | 0.656 | 0.87 | 391 | 0/63 failures | 0 | 6 | 0 | 0 |
| A2E | 0.116 | 0.116 | 0.712 | 0.596 | 0.84 | 378 | 0/82 failures | 0 | 6 | 0 | 0 |
| A4 | 0.116 | 0.116 | 0.726 | 0.611 | 0.87 | 384 | 0/78 failures | 0 | 6 | 0 | 0 |

Final-round timeouts are only identifiable when the harness recorded `base_error` (runs after 2026-09-02); earlier runs show the any-round count from fed-back messages.

| Contrast | status | risk difference | 95% cluster-bootstrap CI | discordant (b/c) | McNemar p | MDE at observed discordance |
|---|---|---|---|---|---|---|
| A2 − A1 | confirmatory | +0.242 | [+0.115, +0.367] | 75/6 | 2.91e-16 | 0.089 (ψ = 0.28) |
| A3 − A1 | confirmatory | +0.253 | [+0.128, +0.369] | 75/3 | 5.24e-19 | 0.087 (ψ = 0.27) |
| A1 − A0 | exploratory | +0.063 | [+0.028, +0.105] | 18/0 | 7.63e-06 | 0.042 (ψ = 0.06) |
| A2 − A0 | exploratory | +0.305 | [+0.194, +0.405] | 87/0 | 1.29e-26 | 0.092 (ψ = 0.31) |
| A3 − A0 | exploratory | +0.316 | [+0.206, +0.420] | 90/0 | 1.62e-27 | 0.093 (ψ = 0.32) |
| A2e − A0 | exploratory | +0.067 | [+0.029, +0.113] | 19/0 | 3.81e-06 | 0.043 (ψ = 0.07) |
| A2E − A1 | exploratory | -0.004 | [-0.016, +0.008] | 3/4 | 1 | 0.025 (ψ = 0.02) |
| A4 − A1 | exploratory | -0.004 | [-0.015, +0.008] | 3/4 | 1 | 0.025 (ψ = 0.02) |
| A4 − A0 | exploratory | +0.060 | [+0.029, +0.096] | 17/0 | 1.53e-05 | 0.041 (ψ = 0.06) |

#### Round-0 detection (validator re-run on the shared round-0 query)

| round-0 outcome vs gold | n | error tier fired | any finding |
|---|---|---|---|
| crash | 155 | 154 (0.99) | 154 (0.99) |
| silent-wrong | 114 | 0 (0.00) | 112 (0.98) |
| correct | 16 | 0 (0.00) | 12 (0.75) |

Error tier: sensitivity for gold-wrong 0.572 (silent-wrong alone 0.000), specificity on gold-correct 1.000.
Cross-check against the run's own error-tier triggers (A2E/A4 round 1): 0/285 disagree.
=== gpt-oss-20b

### gpt-oss-20b · mimic-duckdb — 285 questions with all arms, 45 clusters (unit: template)

| Arm | correct (all K) | correct (base) | executes | silent-wrong | mean rounds | mean completion tokens | final timeouts (known) | any-round timeouts | truncated generations | context-budget stops | `public.` prefix |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A0 | 0.782 | 0.782 | 0.877 | 0.095 | 0.00 | 804 | 0/35 failures | 0 | 0 | 0 | 0 |
| A1 | 0.832 | 0.832 | 0.989 | 0.158 | 0.16 | 1021 | 0/3 failures | 0 | 9 | 0 | 0 |
| A2 | 0.842 | 0.842 | 0.958 | 0.116 | 0.15 | 880 | 0/12 failures | 0 | 0 | 0 | 0 |
| A3 | 0.860 | 0.860 | 0.993 | 0.133 | 0.19 | 932 | 0/2 failures | 0 | 3 | 0 | 0 |
| A2e | 0.825 | 0.825 | 0.954 | 0.130 | 0.09 | 861 | 0/13 failures | 0 | 0 | 0 | 0 |
| A2E | 0.825 | 0.825 | 0.958 | 0.133 | 0.08 | 869 | 0/12 failures | 0 | 1 | 0 | 0 |
| A4 | 0.839 | 0.839 | 0.989 | 0.151 | 0.13 | 940 | 0/3 failures | 0 | 4 | 0 | 0 |

Final-round timeouts are only identifiable when the harness recorded `base_error` (runs after 2026-09-02); earlier runs show the any-round count from fed-back messages.

| Contrast | status | risk difference | 95% cluster-bootstrap CI | discordant (b/c) | McNemar p | MDE at observed discordance |
|---|---|---|---|---|---|---|
| A2 − A1 | confirmatory | +0.011 | [-0.021, +0.048] | 9/6 | 0.607 | 0.038 (ψ = 0.05) |
| A3 − A1 | confirmatory | +0.028 | [-0.005, +0.073] | 10/2 | 0.0386 | 0.034 (ψ = 0.04) |
| A1 − A0 | exploratory | +0.049 | [+0.027, +0.083] | 14/0 | 0.000122 | 0.037 (ψ = 0.05) |
| A2 − A0 | exploratory | +0.060 | [+0.025, +0.104] | 17/0 | 1.53e-05 | 0.041 (ψ = 0.06) |
| A3 − A0 | exploratory | +0.077 | [+0.036, +0.129] | 22/0 | 4.77e-07 | 0.046 (ψ = 0.08) |
| A2e − A0 | exploratory | +0.042 | [+0.019, +0.074] | 12/0 | 0.000488 | 0.034 (ψ = 0.04) |
| A2E − A1 | exploratory | -0.007 | [-0.029, +0.013] | 4/6 | 0.754 | 0.031 (ψ = 0.04) |
| A4 − A1 | exploratory | +0.007 | [-0.011, +0.029] | 5/3 | 0.727 | 0.028 (ψ = 0.03) |
| A4 − A0 | exploratory | +0.056 | [+0.027, +0.096] | 16/0 | 3.05e-05 | 0.040 (ψ = 0.06) |

#### Round-0 detection (validator re-run on the shared round-0 query)

| round-0 outcome vs gold | n | error tier fired | any finding |
|---|---|---|---|
| crash | 35 | 24 (0.69) | 25 (0.71) |
| silent-wrong | 27 | 0 (0.00) | 2 (0.07) |
| correct | 223 | 0 (0.00) | 13 (0.06) |

Error tier: sensitivity for gold-wrong 0.387 (silent-wrong alone 0.000), specificity on gold-correct 1.000.
Cross-check against the run's own error-tier triggers (A2E/A4 round 1): 0/285 disagree.

=== qwen3.8-27b

### qwen3.8-27b · mimic-duckdb — 285 questions with all arms, 45 clusters (unit: template)

| Arm | correct (all K) | correct (base) | executes | silent-wrong | mean rounds | mean completion tokens | final timeouts (known) | any-round timeouts | truncated generations | context-budget stops | `public.` prefix |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A0 | 0.779 | 0.779 | 0.867 | 0.088 | 0.00 | 541 | 0/38 failures | 0 | 0 | 0 | 0 |
| A1 | 0.877 | 0.877 | 0.996 | 0.119 | 0.16 | 592 | 0/1 failures | 0 | 0 | 0 | 0 |
| A2 | 0.888 | 0.888 | 1.000 | 0.112 | 0.17 | 599 | 0/0 failures | 0 | 1 | 0 | 0 |
| A3 | 0.895 | 0.895 | 1.000 | 0.105 | 0.17 | 589 | 0/0 failures | 0 | 0 | 0 | 0 |
| A2e | 0.860 | 0.860 | 1.000 | 0.140 | 0.13 | 591 | 0/0 failures | 0 | 1 | 0 | 0 |
| A2E | 0.853 | 0.853 | 1.000 | 0.147 | 0.13 | 589 | 0/0 failures | 0 | 1 | 0 | 0 |
| A4 | 0.853 | 0.853 | 1.000 | 0.147 | 0.13 | 588 | 0/0 failures | 0 | 1 | 0 | 0 |

Final-round timeouts are only identifiable when the harness recorded `base_error` (runs after 2026-09-02); earlier runs show the any-round count from fed-back messages.

| Contrast | status | risk difference | 95% cluster-bootstrap CI | discordant (b/c) | McNemar p | MDE at observed discordance |
|---|---|---|---|---|---|---|
| A2 − A1 | confirmatory | +0.011 | [-0.009, +0.042] | 4/1 | 0.375 | 0.018 (ψ = 0.02) |
| A3 − A1 | confirmatory | +0.018 | [+0.000, +0.059] | 5/0 | 0.0625 | 0.018 (ψ = 0.02) |
| A1 − A0 | exploratory | +0.098 | [+0.035, +0.175] | 28/0 | 7.45e-09 | 0.052 (ψ = 0.10) |
| A2 − A0 | exploratory | +0.109 | [+0.036, +0.211] | 31/0 | 9.31e-10 | 0.055 (ψ = 0.11) |
| A3 − A0 | exploratory | +0.116 | [+0.034, +0.217] | 33/0 | 2.33e-10 | 0.057 (ψ = 0.12) |
| A2e − A0 | exploratory | +0.081 | [+0.029, +0.147] | 23/0 | 2.38e-07 | 0.047 (ψ = 0.08) |
| A2E − A1 | exploratory | -0.025 | [-0.074, +0.000] | 0/7 | 0.0156 | 0.025 (ψ = 0.02) |
| A4 − A1 | exploratory | -0.025 | [-0.073, +0.000] | 0/7 | 0.0156 | 0.025 (ψ = 0.02) |
| A4 − A0 | exploratory | +0.074 | [+0.020, +0.142] | 21/0 | 9.54e-07 | 0.045 (ψ = 0.07) |

#### Round-0 detection (validator re-run on the shared round-0 query)

| round-0 outcome vs gold | n | error tier fired | any finding |
|---|---|---|---|
| crash | 38 | 38 (1.00) | 38 (1.00) |
| silent-wrong | 25 | 0 (0.00) | 1 (0.04) |
| correct | 222 | 0 (0.00) | 0 (0.00) |

Error tier: sensitivity for gold-wrong 0.603 (silent-wrong alone 0.000), specificity on gold-correct 1.000.
Cross-check against the run's own error-tier triggers (A2E/A4 round 1): 0/285 disagree.

## Synthea replications

Run under the two R5 addenda of 2026-11-14 (PROTOCOL.md; reporting per the 2026-11-15 entry). Same 544 questions, gold answers and
PostgreSQL endpoint as September; only the validator (r4, 85 rules) differs, plus run-to-run sampling. Records,
run_meta and analysis_meta in `synthea-remote/gpt-4.1-azure/`, `rebuttal/control/…` and `rebuttal/schema_full/…`.

Reproduce: `analyze_study2.py <records.jsonl>` (control records need `--no-detection`, as they have no A0) and
`control_analysis.py --results results_r4 --catalogue current`.

### GPT-4.1, main arms

| Run | A0 | A1 | A2 | A3 | A2 − A1 [95% CI] (b/c) | A3 − A1 [95% CI] (b/c) |
|---|---|---|---|---|---|---|
| r4 (2026-11-14) | .868 | .903 | .906 | .936 | +.004 [−.050, +.078] (22/20) | +.033 [−.009, +.102] (21/3) |
| September (frozen) | .868 | .899 | .912 | .941 | +.013 (28/21) | +.042 (28/5) |

Error-tier arms: A2E .871 (−.031 vs A1, 0/17), A4 = A1. Round 0: error tier fired on 3/24 crashes and 0/48
silent-wrong queries; specificity 1.000 on 472 gold-correct; 0/544 trigger mismatches.

### GPT-4.1, controls (R1): report content against revision opportunity

| Arm | Correct | Revised | Correct drafts sent back | Repaired / broken | Revision calls | Sept correct |
|---|---|---|---|---|---|---|
| A1 | 490/544 (.901) | 24 | 0/472 | 18 / 0 | 31 | 489 (.899) |
| A3 | 504/544 (.926) | 82 | 31/472 | 35 / 3 | 96 | 511 (.939) |
| A3c | 513/544 (.943) | 82 | 31/472 | 41 / 0 | 124 | 507 (.932) |
| A1r | 502/544 (.923) | 544 | 472/472 | 42 / 12 | 844 | 497 (.914) |
| A3L | 503/544 (.925) | 240 | 187/472 | 33 / 2 | 327 | 491 (.903) |

| Contrast | r4 risk difference [95% CI] (b/c), McNemar p | September (b/c), p |
|---|---|---|
| A3 − A1 | +.026 [−.010, +.083] (17/3), .0026 | +.040 (28/6), .0002 |
| A3 − A3c | **−.017 [−.034, −.002]** (1/10), .012 | +.007 (7/3), .34 |
| A3c − A1 | +.042 [+.004, +.099] (23/0), 2.4e-7 | +.033 (26/8), .0029 |
| A3 − A1r | +.004 [−.030, +.040] (17/15), .86 | +.026 (24/10), .024 |
| A1r − A1 | +.022 [−.033, +.091] (27/15), .088 | +.015 (30/22), .33 |
| A3 − A3L | +.002 [−.013, +.016] (9/8), 1 | +.037 (24/4), .0002 |
| A3L − A1 | +.024 [−.008, +.073] (17/4), .0072 | +.004 (12/10), .83 |
| A3L − A3c | −.018 [−.036, −.004] (2/12), .013 | — |

A1 and A3 here are re-runs from the main run's round 0; per-question agreement with it is 543/544 (A1) and
539/544 (A3).

For GPT-4.1 on r4, a neutral re-check request at the rounds FastSSV triggers does better than the FastSSV report
itself. In the 10 questions A3c got right and A3 did not, the A3 feedback carried
`data_quality.union_vs_union_all_clinical_events` (4), `temporal.nullable_date_column` (3; all three were correct
drafts that A3 then broke) or `temporal.observation_period_anchoring` with `joins.period_join_requires_date_overlap`
(3). With the report the model applied the suggested local fix (UNION → UNION ALL; add an observation_period join)
and kept the underlying error; with the neutral request it rewrote the query. The trigger, not the report text,
carries the A3 gain for this model, as in September (A3c − A1 +.033 then, +.042 now).

The LLM critic (A3L) now behaves like FastSSV rather than like a blanket re-check: it sent back 187/472 correct
drafts (40%) against 416/472 (88%) with the 157-rule catalogue, and A3 − A3L fell from +.037 to +.002. It cited
one id outside the catalogue, 3 times (`data_quality.event_rows_counted_as_persons` for
`domain_specific.event_rows_counted_as_persons`), against 57 citations of 11 ids in September.

### GPT-4.1, full column listing (R2)

| Run | A0 | A1 | A3 | A3c | A3 − A1 [95% CI] (b/c) | A3 − A3c [95% CI] (b/c) |
|---|---|---|---|---|---|---|
| r4 | .824 | .864 | .921 | .950 | +.057 [+.011, +.117] (34/3) | **−.029 [−.070, −.002]** (1/17) |
| September | — | .892 | .934 | .941 | — | −.007 [−.018, +.002] |

A3 repaired 56 and broke 3 (September 43 / 7); 37 repairs followed a FastSSV report, 34 of them with no schema or
parse finding. Of the 17 A3c-only wins, 12 had `union_vs_union_all_clinical_events` in the A3 feedback. Round 0:
error tier fired on 3/23 crashes and 1/73 silent-wrong; specificity 1.000 on 448 gold-correct.

### Local models on Synthea

qwen3.5-9b reproduced September exactly: all 544 round-0 drafts are identical and A0/A1 agree question by question,
so any per-question difference between the two 9b runs comes from the validator. qwen3.8-27b matched only
382/544 drafts (A0 differs on 19 questions, A1 on 14), so its cross-run comparison carries
some generation noise (paired r4 against September: A2 11 better / 9 worse, A3 9 / 7). GPT-4.1 matched 221/544.

| Model · run | A0 | A1 | A2 | A3 | A2 − A1 [95% CI] (b/c) | A3 − A1 [95% CI] (b/c) |
|---|---|---|---|---|---|---|
| qwen3.5-9b · r4 | .211 | .388 | .487 | .493 | +.099 [+.006, +.201] (87/33) | +.105 [+.018, +.213] (78/21) |
| qwen3.5-9b · September | .211 | .388 | .392 | .449 | +.004 [−.041, +.044] (37/35) | +.061 [+.004, +.123] (57/24) |
| qwen3.8-27b · r4 | .805 | .915 | .928 | .938 | +.013 [−.003, +.033] (10/3) | +.022 [−.002, +.049] (14/2) |
| qwen3.8-27b · September | .803 | .926 | .925 | .934 | −.002 [−.015, +.018] (7/8) | +.007 [−.009, +.030] (9/5) |

Paired r4 against September, qwen3.5-9b (same drafts): A2 +.096 (85 questions better, 33 worse; McNemar
p = 1.8e-6), A3 +.044 (63/39, p = .022), A2E −.024 (8/21), A4 −.020 (8/19). Of the 87 A2-over-A1 gains, 70 had
`concept_literal_without_hierarchy` in the round-1 feedback, 35 `schema_validation`, 15 each
`clinical_person_id_linkage_validation` and `observation_period_unlinked`. The 9b gain from r4 therefore holds on
the unchanged PostgreSQL endpoint, at about 40% of its size on MIMIC (A2 − A1 +.099 against +.242), and is driven
by the same warning. Error-tier-only feedback stays below database feedback for the 9b model (A2E − A1 −.061, A4 −
A1 −.039), as in September. Round 0 (9b): error tier fired on 299/311 crashes, 0/118 silent-wrong; specificity
1.000 on 115 gold-correct. Round 0 (27b): 67/71 crashes, 0/35 silent-wrong, specificity 1.000 on 438.

### gpt-oss-20b on Synthea

gpt-oss-20b samples, like GPT-4.1: only 50/544 round-0 drafts matched September, so the cross-run comparison
carries sampling noise (A0: 50 questions better, 50 worse).

| Run | A0 | A1 | A2 | A3 | A2 − A1 [95% CI] (b/c) | A3 − A1 [95% CI] (b/c) |
|---|---|---|---|---|---|---|
| r4 | .785 | .936 | .895 | .958 | −.040 [−.084, −.002] (8/30) | **+.022 [+.004, +.044] (12/0)** |
| September | .785 | .934 | .897 | .928 | −.037 [−.059, −.016] (4/24) | −.006 [−.016, +.004] (4/7) |

Paired r4 against September: A3 +.029 (22 better, 6 worse; p = .0037); A2E −.020 (21/32). A2 (report without the
database error) stays below A1 for this model, as in September; A3 now beats A1 with no losses.

Round 0: error tier fired on 72/97 crashes, 0/20 silent-wrong, and **1/427 gold-correct (specificity 0.998)**: question
545, whose draft ends `… = 8507;  -- Male;`. sqlglot parses the comment after the final semicolon as a separate
`Semicolon` expression, and `parse_sql` in `src/fastssv/core/helpers.py` reports any top-level node that is not a
statement as `parse.syntax_error`. The check predates r4 (it is in the `study1` tag). No outcome changed: every
arm that sent the draft back got the same correct query back. None of the 62,617 Study 1 statements has this
shape; in the r4 Study 2 records it occurs in 23 rounds across questions 311, 398 and 545.

### qwen3.5-9b controls (R1): report content against revision opportunity

| Endpoint | A1 | A3 | A3c | A3 − A3c [95% CI] (b/c) | A3c − A1 [95% CI] (b/c) | September A3 − A3c |
|---|---|---|---|---|---|---|
| synthea-remote | .388 | .493 | .419 | +.074 [−.027, +.194] (80/40) | +.031 [−.010, +.075] (28/11) | +.026 [−.026, +.078] |
| mimic-duckdb | .119 | .365 | .130 | **+.235 [+.101, +.356]** (74/7) | +.011 [−.014, +.036] (6/3) | +.056 [+.015, +.102] (PostgreSQL) |

For the 9b model the report's content carries the gain and a neutral re-check request at the same rounds does
almost nothing, the opposite of GPT-4.1 on r4 (A3 − A3c −.017). The MIMIC control analysis ran on the DB host;
only its output and `analysis_meta.json` are here.

### Full output (Synthea)

#### Main arms

##### gpt-4.1-azure · synthea-remote — 544 questions with all arms, 55 clusters (unit: template)

| Arm | correct (all K) | correct (base) | executes | silent-wrong | mean rounds | mean completion tokens | final timeouts (known) | any-round timeouts | truncated generations | context-budget stops | `public.` prefix |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A0 | 0.868 | 0.868 | 0.956 | 0.088 | 0.00 | 159 | 4/24 failures | 4 | 0 | 0 | 0 |
| A1 | 0.903 | 0.903 | 1.000 | 0.097 | 0.06 | 179 | 0/0 failures | 4 | 0 | 0 | 0 |
| A2 | 0.906 | 0.906 | 0.961 | 0.055 | 0.12 | 172 | 4/21 failures | 4 | 0 | 0 | 0 |
| A3 | 0.936 | 0.936 | 1.000 | 0.064 | 0.17 | 191 | 0/0 failures | 4 | 0 | 0 | 0 |
| A2e | 0.871 | 0.871 | 0.961 | 0.090 | 0.01 | 160 | 4/21 failures | 4 | 0 | 0 | 0 |
| A2E | 0.871 | 0.871 | 0.961 | 0.090 | 0.01 | 160 | 4/21 failures | 4 | 0 | 0 | 0 |
| A4 | 0.903 | 0.903 | 1.000 | 0.097 | 0.06 | 179 | 0/0 failures | 4 | 0 | 0 | 0 |

Final-round timeouts are only identifiable when the harness recorded `base_error` (runs after 2026-09-02); earlier runs show the any-round count from fed-back messages.

| Contrast | status | risk difference | 95% cluster-bootstrap CI | discordant (b/c) | McNemar p | MDE at observed discordance |
|---|---|---|---|---|---|---|
| A2 − A1 | confirmatory | +0.004 | [-0.050, +0.078] | 22/20 | 0.878 | 0.034 (ψ = 0.08) |
| A3 − A1 | confirmatory | +0.033 | [-0.009, +0.102] | 21/3 | 0.000277 | 0.026 (ψ = 0.04) |
| A1 − A0 | exploratory | +0.035 | [+0.014, +0.064] | 19/0 | 3.81e-06 | 0.023 (ψ = 0.03) |
| A2 − A0 | exploratory | +0.039 | [-0.004, +0.107] | 24/3 | 4.92e-05 | 0.027 (ψ = 0.05) |
| A3 − A0 | exploratory | +0.068 | [+0.016, +0.132] | 40/3 | 3.02e-09 | 0.034 (ψ = 0.08) |
| A2e − A0 | exploratory | +0.004 | [+0.000, +0.009] | 2/0 | 0.5 | 0.004 (ψ = 0.00) |
| A2E − A1 | exploratory | -0.031 | [-0.059, -0.010] | 0/17 | 1.53e-05 | 0.022 (ψ = 0.03) |
| A4 − A1 | exploratory | +0.000 | [+0.000, +0.000] | 0/0 | 1 | — |
| A4 − A0 | exploratory | +0.035 | [+0.013, +0.062] | 19/0 | 3.81e-06 | 0.023 (ψ = 0.03) |

###### Round-0 detection (validator re-run on the shared round-0 query)

| round-0 outcome vs gold | n | error tier fired | any finding |
|---|---|---|---|
| crash | 24 | 3 (0.12) | 3 (0.12) |
| silent-wrong | 48 | 0 (0.00) | 27 (0.56) |
| correct | 472 | 0 (0.00) | 31 (0.07) |

Error tier: sensitivity for gold-wrong 0.042 (silent-wrong alone 0.000), specificity on gold-correct 1.000.
Cross-check against the run's own error-tier triggers (A2E/A4 round 1): 0/544 disagree.

#### Controls

##### gpt-4.1-azure · synthea-remote — 544 questions with all arms, 55 clusters (unit: template)

| Arm | correct (all K) | correct (base) | executes | silent-wrong | mean rounds | mean completion tokens | final timeouts (known) | any-round timeouts | truncated generations | context-budget stops | `public.` prefix |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A1 | 0.901 | 0.901 | 0.998 | 0.097 | 0.06 | 179 | 0/1 failures | 4 | 0 | 0 | 0 |
| A3 | 0.926 | 0.926 | 0.998 | 0.072 | 0.18 | 193 | 0/1 failures | 4 | 0 | 0 | 0 |
| A3c | 0.943 | 0.943 | 0.998 | 0.055 | 0.23 | 197 | 0/1 failures | 4 | 0 | 0 | 0 |
| A1r | 0.923 | 0.923 | 0.976 | 0.053 | 1.55 | 417 | 0/13 failures | 5 | 0 | 0 | 0 |
| A3L | 0.925 | 0.925 | 0.996 | 0.072 | 0.60 | 272 | 0/2 failures | 4 | 1 | 0 | 0 |

Final-round timeouts are only identifiable when the harness recorded `base_error` (runs after 2026-09-02); earlier runs show the any-round count from fed-back messages.

| Contrast | status | risk difference | 95% cluster-bootstrap CI | discordant (b/c) | McNemar p | MDE at observed discordance |
|---|---|---|---|---|---|---|
| A3 − A1 | confirmatory | +0.026 | [-0.010, +0.083] | 17/3 | 0.00258 | 0.023 (ψ = 0.04) |
| A3 − A3c | exploratory | -0.017 | [-0.034, -0.002] | 1/10 | 0.0117 | 0.018 (ψ = 0.02) |
| A3c − A1 | exploratory | +0.042 | [+0.004, +0.099] | 23/0 | 2.38e-07 | 0.025 (ψ = 0.04) |
| A3c − A1r | exploratory | +0.020 | [-0.005, +0.053] | 17/6 | 0.0347 | 0.025 (ψ = 0.04) |
| A1r − A1 | exploratory | +0.022 | [-0.033, +0.091] | 27/15 | 0.0884 | 0.034 (ψ = 0.08) |
| A3 − A1r | exploratory | +0.004 | [-0.030, +0.040] | 17/15 | 0.86 | 0.030 (ψ = 0.06) |
| A3 − A3L | exploratory | +0.002 | [-0.013, +0.016] | 9/8 | 1 | 0.022 (ψ = 0.03) |
| A3L − A1 | exploratory | +0.024 | [-0.008, +0.073] | 17/4 | 0.0072 | 0.024 (ψ = 0.04) |
| A3L − A3c | exploratory | -0.018 | [-0.036, -0.004] | 2/12 | 0.0129 | 0.020 (ψ = 0.03) |

Catalogue: 85 rules (working-tree)

##### GPT-4.1 · Synthea, control arms

| Arm | Correct | Revised | Correct drafts sent back | Repaired / broken | Revision calls |
|---|---|---|---|---|---|
| A1 | 490/544 | 24 | 0/472 | 18 / 0 | 31 |
| A3 | 504/544 | 82 | 31/472 | 35 / 3 | 96 |
| A3c | 513/544 | 82 | 31/472 | 41 / 0 | 124 |
| A1r | 502/544 | 544 | 472/472 | 42 / 12 | 844 |
| A3L | 503/544 | 240 | 187/472 | 33 / 2 | 327 |

| Contrast | Discordant (b/c) | Exact McNemar p |
|---|---|---|
| A3 − A1 | 17/3 | 0.0026 |
| A3 − A3c | 1/10 | 0.012 |
| A3c − A1 | 23/0 | 2.4e-07 |
| A3 − A1r | 17/15 | 0.86 |
| A1r − A1 | 27/15 | 0.088 |
| A3 − A3L | 9/8 | 1 |
| A3L − A1 | 17/4 | 0.0072 |

Critic rule ids not in the working-tree catalogue: 3 citations, 1 ids

| Cited id | Citations | Catalogue rule with that name |
|---|---|---|
| `data_quality.event_rows_counted_as_persons` | 3 | domain_specific.event_rows_counted_as_persons |

##### Re-run reproducibility (per-question final outcome vs the confirmatory run)

| Run | A1 | A3 |
|---|---|---|
| gpt-4.1-azure · synthea-remote | 543/544 | 539/544 |

##### GPT-4.1 · Synthea, full column listing

A3 repaired 56 and broke 3; 37 repairs followed a FastSSV report, 34 of them with no schema or parse finding.

#### Full column listing

##### gpt-4.1-azure · synthea-remote — 544 questions with all arms, 55 clusters (unit: template)

| Arm | correct (all K) | correct (base) | executes | silent-wrong | mean rounds | mean completion tokens | final timeouts (known) | any-round timeouts | truncated generations | context-budget stops | `public.` prefix |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A0 | 0.824 | 0.824 | 0.958 | 0.134 | 0.00 | 172 | 4/23 failures | 4 | 0 | 0 | 0 |
| A1 | 0.864 | 0.864 | 1.000 | 0.136 | 0.05 | 188 | 0/0 failures | 4 | 0 | 0 | 0 |
| A3 | 0.921 | 0.921 | 1.000 | 0.079 | 0.19 | 206 | 0/0 failures | 4 | 0 | 0 | 0 |
| A3c | 0.950 | 0.950 | 1.000 | 0.050 | 0.25 | 210 | 0/0 failures | 4 | 0 | 0 | 0 |

Final-round timeouts are only identifiable when the harness recorded `base_error` (runs after 2026-09-02); earlier runs show the any-round count from fed-back messages.

| Contrast | status | risk difference | 95% cluster-bootstrap CI | discordant (b/c) | McNemar p | MDE at observed discordance |
|---|---|---|---|---|---|---|
| A3 − A1 | confirmatory | +0.057 | [+0.011, +0.117] | 34/3 | 1.23e-07 | 0.032 (ψ = 0.07) |
| A1 − A0 | exploratory | +0.040 | [+0.018, +0.069] | 22/0 | 4.77e-07 | 0.025 (ψ = 0.04) |
| A3 − A0 | exploratory | +0.097 | [+0.050, +0.162] | 56/3 | 1.19e-13 | 0.040 (ψ = 0.11) |
| A3 − A3c | exploratory | -0.029 | [-0.070, -0.002] | 1/17 | 0.000145 | 0.022 (ψ = 0.03) |
| A3c − A1 | exploratory | +0.086 | [+0.020, +0.165] | 47/0 | 1.42e-14 | 0.036 (ψ = 0.09) |

###### Round-0 detection (validator re-run on the shared round-0 query)

| round-0 outcome vs gold | n | error tier fired | any finding |
|---|---|---|---|
| crash | 23 | 3 (0.13) | 3 (0.13) |
| silent-wrong | 73 | 1 (0.01) | 49 (0.67) |
| correct | 448 | 0 (0.00) | 21 (0.05) |

Error tier: sensitivity for gold-wrong 0.042 (silent-wrong alone 0.014), specificity on gold-correct 1.000.

#### qwen3.5-9b, main arms

##### qwen3.5-9b · synthea-remote — 544 questions with all arms, 55 clusters (unit: template)

| Arm | correct (all K) | correct (base) | executes | silent-wrong | mean rounds | mean completion tokens | final timeouts (known) | any-round timeouts | truncated generations | context-budget stops | `public.` prefix |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A0 | 0.211 | 0.213 | 0.428 | 0.217 | 0.00 | 268 | 0/311 failures | 0 | 14 | 0 | 0 |
| A1 | 0.388 | 0.390 | 0.717 | 0.329 | 0.97 | 551 | 0/154 failures | 0 | 15 | 0 | 0 |
| A2 | 0.487 | 0.489 | 0.726 | 0.239 | 1.56 | 611 | 0/149 failures | 0 | 14 | 1 | 0 |
| A3 | 0.493 | 0.494 | 0.754 | 0.261 | 1.62 | 636 | 0/134 failures | 0 | 14 | 0 | 0 |
| A2e | 0.388 | 0.390 | 0.726 | 0.338 | 0.97 | 502 | 0/149 failures | 0 | 14 | 1 | 0 |
| A2E | 0.327 | 0.329 | 0.653 | 0.325 | 0.78 | 463 | 0/189 failures | 0 | 14 | 1 | 0 |
| A4 | 0.349 | 0.351 | 0.682 | 0.333 | 0.85 | 475 | 0/173 failures | 0 | 14 | 1 | 0 |

Final-round timeouts are only identifiable when the harness recorded `base_error` (runs after 2026-09-02); earlier runs show the any-round count from fed-back messages.

| Contrast | status | risk difference | 95% cluster-bootstrap CI | discordant (b/c) | McNemar p | MDE at observed discordance |
|---|---|---|---|---|---|---|
| A2 − A1 | confirmatory | +0.099 | [+0.006, +0.201] | 87/33 | 8.68e-07 | 0.057 (ψ = 0.22) |
| A3 − A1 | confirmatory | +0.105 | [+0.018, +0.213] | 78/21 | 6.88e-09 | 0.052 (ψ = 0.18) |
| A1 − A0 | exploratory | +0.176 | [+0.115, +0.247] | 96/0 | 2.52e-29 | 0.051 (ψ = 0.18) |
| A2 − A0 | exploratory | +0.276 | [+0.188, +0.366] | 152/2 | 1.05e-42 | 0.064 (ψ = 0.28) |
| A3 − A0 | exploratory | +0.281 | [+0.197, +0.380] | 155/2 | 1.36e-43 | 0.065 (ψ = 0.29) |
| A2e − A0 | exploratory | +0.176 | [+0.112, +0.248] | 96/0 | 2.52e-29 | 0.051 (ψ = 0.18) |
| A2E − A1 | exploratory | -0.061 | [-0.099, -0.030] | 6/39 | 5.42e-07 | 0.035 (ψ = 0.08) |
| A4 − A1 | exploratory | -0.039 | [-0.071, -0.009] | 7/28 | 0.000508 | 0.031 (ψ = 0.06) |
| A4 − A0 | exploratory | +0.138 | [+0.079, +0.213] | 75/0 | 5.29e-23 | 0.045 (ψ = 0.14) |

###### Round-0 detection (validator re-run on the shared round-0 query)

| round-0 outcome vs gold | n | error tier fired | any finding |
|---|---|---|---|
| crash | 311 | 299 (0.96) | 307 (0.99) |
| silent-wrong | 118 | 0 (0.00) | 112 (0.95) |
| correct | 115 | 0 (0.00) | 107 (0.93) |

Error tier: sensitivity for gold-wrong 0.697 (silent-wrong alone 0.000), specificity on gold-correct 1.000.
Cross-check against the run's own error-tier triggers (A2E/A4 round 1): 0/544 disagree.

#### qwen3.8-27b, main arms

##### qwen3.8-27b · synthea-remote — 544 questions with all arms, 55 clusters (unit: template)

| Arm | correct (all K) | correct (base) | executes | silent-wrong | mean rounds | mean completion tokens | final timeouts (known) | any-round timeouts | truncated generations | context-budget stops | `public.` prefix |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A0 | 0.805 | 0.807 | 0.869 | 0.064 | 0.00 | 635 | 2/71 failures | 2 | 1 | 0 | 0 |
| A1 | 0.915 | 0.919 | 1.000 | 0.085 | 0.16 | 702 | 0/0 failures | 2 | 2 | 0 | 0 |
| A2 | 0.928 | 0.930 | 0.991 | 0.062 | 0.20 | 696 | 2/5 failures | 2 | 1 | 0 | 0 |
| A3 | 0.938 | 0.943 | 1.000 | 0.062 | 0.21 | 704 | 0/0 failures | 2 | 2 | 0 | 0 |
| A2e | 0.915 | 0.917 | 0.991 | 0.075 | 0.12 | 676 | 2/5 failures | 2 | 1 | 0 | 0 |
| A2E | 0.912 | 0.914 | 0.991 | 0.079 | 0.12 | 676 | 2/5 failures | 2 | 1 | 0 | 0 |
| A4 | 0.915 | 0.919 | 1.000 | 0.085 | 0.13 | 681 | 0/0 failures | 2 | 1 | 0 | 0 |

Final-round timeouts are only identifiable when the harness recorded `base_error` (runs after 2026-09-02); earlier runs show the any-round count from fed-back messages.

| Contrast | status | risk difference | 95% cluster-bootstrap CI | discordant (b/c) | McNemar p | MDE at observed discordance |
|---|---|---|---|---|---|---|
| A2 − A1 | confirmatory | +0.013 | [-0.003, +0.033] | 10/3 | 0.0923 | 0.019 (ψ = 0.02) |
| A3 − A1 | confirmatory | +0.022 | [-0.002, +0.049] | 14/2 | 0.00418 | 0.021 (ψ = 0.03) |
| A1 − A0 | exploratory | +0.110 | [+0.044, +0.191] | 60/0 | 1.73e-18 | 0.040 (ψ = 0.11) |
| A2 − A0 | exploratory | +0.123 | [+0.050, +0.218] | 67/0 | 1.36e-20 | 0.043 (ψ = 0.12) |
| A3 − A0 | exploratory | +0.132 | [+0.052, +0.229] | 72/0 | 4.24e-22 | 0.044 (ψ = 0.13) |
| A2e − A0 | exploratory | +0.110 | [+0.040, +0.194] | 60/0 | 1.73e-18 | 0.040 (ψ = 0.11) |
| A2E − A1 | exploratory | -0.004 | [-0.012, +0.005] | 2/4 | 0.688 | 0.012 (ψ = 0.01) |
| A4 − A1 | exploratory | +0.000 | [-0.007, +0.007] | 2/2 | 1 | 0.008 (ψ = 0.01) |
| A4 − A0 | exploratory | +0.110 | [+0.041, +0.194] | 60/0 | 1.73e-18 | 0.040 (ψ = 0.11) |

###### Round-0 detection (validator re-run on the shared round-0 query)

| round-0 outcome vs gold | n | error tier fired | any finding |
|---|---|---|---|
| crash | 71 | 67 (0.94) | 67 (0.94) |
| silent-wrong | 35 | 0 (0.00) | 5 (0.14) |
| correct | 438 | 0 (0.00) | 15 (0.03) |

Error tier: sensitivity for gold-wrong 0.632 (silent-wrong alone 0.000), specificity on gold-correct 1.000.
Cross-check against the run's own error-tier triggers (A2E/A4 round 1): 0/544 disagree.

#### qwen3.5-9b controls, Synthea

##### qwen3.5-9b · synthea-remote — 544 questions with all arms, 55 clusters (unit: template)

| Arm | correct (all K) | correct (base) | executes | silent-wrong | mean rounds | mean completion tokens | final timeouts (known) | any-round timeouts | truncated generations | context-budget stops | `public.` prefix |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A1 | 0.388 | 0.390 | 0.719 | 0.331 | 0.96 | 506 | 0/153 failures | 0 | 15 | 0 | 0 |
| A3 | 0.493 | 0.494 | 0.754 | 0.261 | 1.60 | 634 | 0/134 failures | 0 | 14 | 1 | 0 |
| A3c | 0.419 | 0.421 | 0.744 | 0.325 | 1.56 | 605 | 0/139 failures | 0 | 15 | 0 | 0 |

Final-round timeouts are only identifiable when the harness recorded `base_error` (runs after 2026-09-02); earlier runs show the any-round count from fed-back messages.

| Contrast | status | risk difference | 95% cluster-bootstrap CI | discordant (b/c) | McNemar p | MDE at observed discordance |
|---|---|---|---|---|---|---|
| A3 − A1 | confirmatory | +0.105 | [+0.020, +0.210] | 78/21 | 6.88e-09 | 0.052 (ψ = 0.18) |
| A3 − A3c | exploratory | +0.074 | [-0.027, +0.194] | 80/40 | 0.00033 | 0.057 (ψ = 0.22) |
| A3c − A1 | exploratory | +0.031 | [-0.010, +0.075] | 28/11 | 0.00948 | 0.033 (ψ = 0.07) |

#### qwen3.5-9b controls, MIMIC (run on the DB host)

##### qwen3.5-9b · mimic-duckdb — 285 questions with all arms, 45 clusters (unit: template)

| Arm | correct (all K) | correct (base) | executes | silent-wrong | mean rounds | mean completion tokens | final timeouts (known) | any-round timeouts | truncated generations | context-budget stops | `public.` prefix |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A1 | 0.119 | 0.119 | 0.733 | 0.614 | 0.92 | 391 | 0/76 failures | 0 | 6 | 0 | 0 |
| A3 | 0.365 | 0.365 | 0.800 | 0.435 | 1.62 | 514 | 0/57 failures | 0 | 6 | 0 | 0 |
| A3c | 0.130 | 0.130 | 0.726 | 0.596 | 1.59 | 469 | 0/78 failures | 0 | 6 | 0 | 0 |

Final-round timeouts are only identifiable when the harness recorded `base_error` (runs after 2026-09-02); earlier runs show the any-round count from fed-back messages.

| Contrast | status | risk difference | 95% cluster-bootstrap CI | discordant (b/c) | McNemar p | MDE at observed discordance |
|---|---|---|---|---|---|---|
| A3 − A1 | confirmatory | +0.246 | [+0.120, +0.368] | 73/3 | 1.94e-18 | 0.086 (ψ = 0.27) |
| A3 − A3c | exploratory | +0.235 | [+0.101, +0.356] | 74/7 | 3.17e-15 | 0.089 (ψ = 0.28) |
| A3c − A1 | exploratory | +0.011 | [-0.014, +0.036] | 6/3 | 0.508 | 0.030 (ψ = 0.03) |

#### gpt-oss-20b, main arms

##### gpt-oss-20b · synthea-remote — 544 questions with all arms, 55 clusters (unit: template)

| Arm | correct (all K) | correct (base) | executes | silent-wrong | mean rounds | mean completion tokens | final timeouts (known) | any-round timeouts | truncated generations | context-budget stops | `public.` prefix |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A0 | 0.785 | 0.785 | 0.822 | 0.037 | 0.00 | 907 | 0/97 failures | 0 | 1 | 0 | 0 |
| A1 | 0.936 | 0.936 | 0.987 | 0.051 | 0.22 | 1121 | 0/7 failures | 0 | 8 | 0 | 0 |
| A2 | 0.895 | 0.895 | 0.943 | 0.048 | 0.22 | 1038 | 0/31 failures | 0 | 3 | 0 | 0 |
| A3 | 0.958 | 0.958 | 1.000 | 0.042 | 0.28 | 1064 | 0/0 failures | 0 | 4 | 0 | 0 |
| A2e | 0.895 | 0.895 | 0.947 | 0.051 | 0.14 | 981 | 0/29 failures | 0 | 1 | 0 | 0 |
| A2E | 0.890 | 0.890 | 0.941 | 0.051 | 0.14 | 1008 | 0/32 failures | 0 | 5 | 0 | 0 |
| A4 | 0.939 | 0.939 | 0.993 | 0.053 | 0.20 | 1044 | 0/4 failures | 0 | 3 | 0 | 0 |

Final-round timeouts are only identifiable when the harness recorded `base_error` (runs after 2026-09-02); earlier runs show the any-round count from fed-back messages.

| Contrast | status | risk difference | 95% cluster-bootstrap CI | discordant (b/c) | McNemar p | MDE at observed discordance |
|---|---|---|---|---|---|---|
| A2 − A1 | confirmatory | -0.040 | [-0.084, -0.002] | 8/30 | 0.000472 | 0.032 (ψ = 0.07) |
| A3 − A1 | confirmatory | +0.022 | [+0.004, +0.044] | 12/0 | 0.000488 | 0.018 (ψ = 0.02) |
| A1 − A0 | exploratory | +0.151 | [+0.094, +0.219] | 82/0 | 4.14e-25 | 0.047 (ψ = 0.15) |
| A2 − A0 | exploratory | +0.110 | [+0.063, +0.171] | 60/0 | 1.73e-18 | 0.040 (ψ = 0.11) |
| A3 − A0 | exploratory | +0.173 | [+0.110, +0.245] | 94/0 | 1.01e-28 | 0.050 (ψ = 0.17) |
| A2e − A0 | exploratory | +0.110 | [+0.061, +0.176] | 60/0 | 1.73e-18 | 0.040 (ψ = 0.11) |
| A2E − A1 | exploratory | -0.046 | [-0.086, -0.007] | 7/32 | 7.03e-05 | 0.033 (ψ = 0.07) |
| A4 − A1 | exploratory | +0.004 | [-0.006, +0.015] | 7/5 | 0.774 | 0.018 (ψ = 0.02) |
| A4 − A0 | exploratory | +0.154 | [+0.100, +0.215] | 84/0 | 1.03e-25 | 0.048 (ψ = 0.15) |

###### Round-0 detection (validator re-run on the shared round-0 query)

| round-0 outcome vs gold | n | error tier fired | any finding |
|---|---|---|---|
| crash | 97 | 72 (0.74) | 73 (0.75) |
| silent-wrong | 20 | 0 (0.00) | 3 (0.15) |
| correct | 427 | 1 (0.00) | 34 (0.08) |

Error tier: sensitivity for gold-wrong 0.615 (silent-wrong alone 0.000), specificity on gold-correct 0.998.
Cross-check against the run's own error-tier triggers (A2E/A4 round 1): 0/544 disagree.

