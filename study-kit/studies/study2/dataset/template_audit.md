# Audit of the 56 reference templates (Nostos/Amazon → nostos → foem)

Audited 2026-08-26 by the assistant at SS's request, against OMOP CDM v5.4 and the benchmark's own stated
conventions (count all recorded events; source code → `Maps to` → `concept_ancestor` descendants; one number for
"counts of patients"; `COUNT(DISTINCT person_id)`). Verdict scale: **OK** (correct answer to the question) ·
**OK-conv** (correct under the benchmark's conventions; differs from OHDSI best practice, e.g. no observation-period
anchoring) · **DEFECT** (would give a wrong answer to the question). "Used" = enabled in foem `main.py` (in the 562).

## Summary
- 56 templates: **1 defect** — F0023's boundary (`>=` where the question says "more than", i.e. `>`) changes
  **0 of 20** Synthea answers but **8 of 12** MIMIC answers (larger data, ties at exactly N days); 2 presentation
  inconsistencies (F0002 no `COALESCE('Unknown')`; F0031 depends on `drug_exposure_end_date` being populated — true
  on Synthea, 100%).
- All clinical templates apply the same vocabulary logic: source concept → `Maps to` (drug templates without a
  self-fallback, which is safe because every standard RxNorm concept carries a self `Maps to`: 155,805 ≥ 155,670) →
  descendants via `concept_ancestor`; condition templates additionally restrict descendants to
  `standard_concept = 'S' AND domain_id = 'Condition' AND invalid_reason IS NULL`. Drug templates do not filter
  `cr.invalid_reason IS NULL` on the `Maps to` row (minor; no effect observed).
- No template anchors to `observation_period`, restricts to standard concepts at the *event* table, or checks
  `Maps to` targets are standard — the three FastSSV warnings raised on 94% of reference queries. These are the
  benchmark's conventions, not defects; they are what makes those warnings "convention conflicts" in Study 2.

## Per-template verdicts
| Template | Used | Question | Verdict | Notes |
|---|---|---|---|---|
| F0001 | no | patients by gender and ethnicity | OK | LEFT JOIN + COALESCE 'Unknown' |
| F0002 | yes | patients by race | OK | no COALESCE → NULL race group shown as NULL (presentation only) |
| F0003 | yes | drug A and B within N days | OK | any pair of exposures with |Δstart| ≤ N days; same-day counts |
| F0004 | yes | drug A and B | OK | self-join, any time |
| F0005 | no | drug A or B | OK | union of concept sets |
| F0006 | no | 4 drugs within N days | OK (not deep-checked) | overlapping-quads CTE; unused |
| F0007 | no | 4 drugs (and) | OK | chained self-joins |
| F0008 | no | 4 drugs (or) | OK | |
| F0009 | no | 3 drugs within N days | OK | GREATEST−LEAST ≤ N |
| F0010 | yes | 3 drugs (and) | OK | |
| F0011 | no | 3 drugs (or) | OK | |
| F0012 | yes | condition A and B within N days | OK | ABS(date diff) ≤ N |
| F0013 | yes | condition A and B | OK | person-set intersection |
| F0014 | yes | condition A or B | OK | |
| F0015 | no | 4 conditions within N days | OK (not deep-checked) | unused |
| F0016 | no | 4 conditions (and) | OK | |
| F0017 | no | 4 conditions (or) | OK | |
| F0018 | no | 3 conditions within N days | OK (not deep-checked) | unused |
| F0019 | yes | 3 conditions (and) | OK | INTERSECT of person sets |
| F0020 | no | 3 conditions (or) | OK | |
| F0021 | yes | distribution by year of birth | OK | |
| F0022 | yes | condition A followed by condition B | OK | b.start > a.start (strict) |
| F0023 | yes | condition A more than N days after condition B | **DEFECT (boundary)** | Uses `>= N` where "more than N days" is `> N`. Direction verified correct on an instance (condition1 = the earlier condition, condition2 = the later; `con2 − con1`). Effect: **0/20 Synthea answers change; 8/12 MIMIC answers change** (e.g. 18,778 vs 18,739) — a model writing the literally correct strict comparison is scored wrong on those 8 MIMIC questions. See "F0023 re-scoring" below. |
| F0024 | yes | condition at age N | OK-conv | age = year(start) − year_of_birth (year granularity) |
| F0025 | yes | condition in race cohort | OK | race by name or synonym, case-insensitive |
| F0026 | yes | condition in state | OK | exact state match; excludes 'Unknown' |
| F0027 | yes | condition in year N | OK | |
| F0028 | yes | drug A more than N days after starting drug B | OK | A.start − B.start > N (strict) |
| F0029 | yes | drug A followed by drug B | OK | B.start − A.start > 0 |
| F0030 | yes | ethnicity cohort with condition | OK | exact concept_name match (names come from the DB) |
| F0031 | yes | taking drug in year N | OK | start_year ≤ N ≤ end_year; requires end date (100% populated on Synthea) |
| F0032 | yes | drug after diagnosis of condition | OK | drug_date > cond_date |
| F0033 | yes | drug more than N days after diagnosis | OK | strict `>` |
| F0034 | yes | gender patients with condition | OK | |
| F0035 | yes | born in year N | OK | |
| F0036–F0047 | yes | demographic groupings | OK | LEFT JOIN + COALESCE 'Unknown' consistently |
| F0048 | yes | number of patients | OK | |
| F0049–F0051 | yes | patients of ethnicity/race/gender | OK | exact name match |
| F0052 | yes | patients taking drug | OK | |
| F0053 | yes | patients with condition | OK | |
| F0054 | yes | patients in state | OK | |
| F0055 | yes | condition by year of diagnosis | OK | |
| F0056 | yes | drug by year of prescription | OK | |

## Consequence for Study 2
The reference is internally consistent and answers its questions under its stated conventions; no reference answer in
either dataset is changed by the one boundary inconsistency found. Absolute correctness figures remain "agreement with
the reference"; the convention-dependent nature of three FastSSV warnings is a property of the benchmark's design
choices (no anchoring, no standard-concept restriction, no `Maps to` target check), now documented here.

## F0023 re-scoring (MIMIC, 12 instances)
Final A0/A1 queries of two models re-executed and compared with the stored gold (`>=`) and the strict value (`>`):

| Model | Arm | matches gold (`>=`) | matches strict (`>`) only | error |
|---|---|---|---|---|
| qwen3.8:27b | A0 | 3 | 4 | 5 |
| qwen3.8:27b | A1 | 4 | **8** | 0 |
| gpt-oss:20b | A0 | 4 | 7 | 1 |
| gpt-oss:20b | A1 | 4 | **8** | 0 |

The models mostly wrote the literally correct strict comparison and were scored wrong for it: 8 of 285 questions
per model (2.8 points of absolute correctness) in the feedback arms. Because every arm is scored against the same
reference, the effect on arm contrasts is small and is quantified in `results/mimic/f0023_strict_rescoring.json`
(all five arms, three models) and reported in the Study 2 results as a corrected-gold sensitivity. Recommended fix in
the benchmark: `> %(days)s` in `foem/template/F0023.sql`, then re-derive gold.

### All-arms sensitivity (12 MIMIC F0023 questions, corrected gold `>`)
| Model | Correct on these 12 with recorded gold (A0/A1/A2/A3/A2e) | with corrected gold |
|---|---|---|
| qwen3.5:9b | 0 / 0 / 0 / 0 / 0 | 0 / 0 / 1 / 1 / 1 |
| gpt-oss:20b | 4 / 4 / 4 / 4 / 4 | 11 / 12 / 11 / 12 / 11 |
| qwen3.8:27b | 3 / 4 / 4 / 4 / 4 | 7 / 12 / 11 / 12 / 11 |

Effect on the 285-question rates: up to +2.8 points absolute in the feedback arms for the two larger models;
A1 − A0 widens by ~1.4 points for the 27b (the DB repair fixed several of these) and by ~0.4 for gpt-oss; A3 − A1 and
A2 − A1 change by ≤ 0.4 points. Data: `results/mimic/f0023_strict_rescoring.json`.
