# Study 1 — machine results

Produced by `run_all.sh` (157 rules, `fastssv` 0.3.0, sqlglot 28.6.0); full
provenance in each experiment's `run_meta.json`. Definitions are in
[PROTOCOL.md](PROTOCOL.md) — this file reports, it does not re-specify.

**These are counts of flags, not counts of errors.** Whether a flag is a real
defect is decided by human adjudication ([adjudication/](adjudication/)), whose
status is at the bottom of this file.

## E1 — AI-generated corpus (11,654 entries)

| | Entries | Share |
|---|---|---|
| Any finding | 10,477 | 89.9% |
| Semantic finding | 10,374 | 89.0% |
| **Error-severity finding** | 239 | **2.1%** |

15,785 findings in total, 99.3% of them
semantic (not syntax). The gap between 89.9% *any* and 2.1% *error* is the tiers
doing their job: most of what the validator says is advisory, and the error tier
— the one an agent should act on — is rare.

## E2 — expert corpus (35 packages, 50,963 statements)

| Stratum | Packages | Statements | Statements with an error flag | Templates with an error flag (95% CI) |
|---|---|---|---|---|
| `circe_generated` | 2 | 42,812 | 7.7% | 0.6% [0.000, 0.006] |
| `darwin_hand_written` | 3 | 169 | 18.3% | 21.2% [0.000, 0.263] |
| `dbplyr_runtime` | 12 | 4,853 | 7.8% | 7.0% [0.059, 0.089] |
| `hades_hand_written` | 17 | 2,928 | 9.8% | 11.2% [0.035, 0.227] |
| `ohdsi_query_library` | 1 | 201 | 5.5% | 5.5% [0.055, 0.055] |

Template rates de-duplicate generated SQL (PROTOCOL.md §4.1); the Circe stratum
is 42,812 statements from 1,177 templates, so the statement rate there mostly
measures code generation, not validator behaviour. Single-package strata
(`ohdsi_query_library`) are descriptive — no cluster bootstrap.

## E3 — seeded-error recall

| Mutator | Target category | Eligible templates | Recall (95% CI) | Meets eligibility floor |
|---|---|---|---|---|
| `concept_swap` | concept_standardization | 172 | 34.3% [0.17, 0.52] | yes |
| `join_key_break` | joins | 262 | 97.7% [0.95, 1.00] | yes |
| `datetime_literal` | temporal | 2 | 0.0% | no — descriptive only |
| `vocab_insert` | data_quality | 2503 | 100.0% [1.00, 1.00] | yes |
| `type_mismatch` | data_quality | 0 | — | no — descriptive only |
| `age_arithmetic` | domain_specific | 4 | 100.0% | no — descriptive only |
| `limit_no_order` | anti_patterns | 2469 | 92.8% [0.83, 0.98] | yes |

The floor (≥ 20 templates and ≥ 5 packages) is pre-specified; below it a number
is reported without a CI and carries no weight. `type_mismatch` produced no
eligible templates at all — the mutation corpus cannot speak to that category.

## E4 — is a generic linter enough?

| Corpus | Units | Full rule set | Syntactic rules only |
|---|---|---|---|
| agent_trace (E1) | 11,654 | 89.9% | 0.88% |
| mutation_corpus (E3) | 5,412 | 99.2% | 0.00% |

sqlfluff (pinned, postgres dialect, default rules) on the same material:

| Corpus | Files | Any finding | Plausibly semantic |
|---|---|---|---|
| mutation_corpus | 5,412 | 96.9% | 10.8% |
| expert_sample | 2,000 | 59.2% | 13.1% |

sqlfluff flags nearly everything in the mutation corpus (96.9%) but only ~11% of
those findings map to anything semantic, and it flags 59.2% of *expert* SQL —
style, not correctness. The syntactic-only ablation catches 0% of seeded
semantic errors. Neither substitutes for the semantic rules.

## E5 — do the corpora actually differ?

Semantic non-scope flag rate: **89%** on the agent corpus against
9.6–76% across expert strata. Cluster bootstrap over packages (B=2,000,
seed 20260823): **OR 32.4, 95% CI [13.6, 85.7]**.
The mixed-effects fit (`glmer`, package random intercept) agrees in direction
and significance but is numerically unstable — a near-separation artifact of one
corpus being 89% positive — so the bootstrap OR is the estimate of record and
the `glmer` output is reported only as a consistency check.

## Where the flag volume comes from

Eight rules account for 91% of findings on the agent corpus and 97% on the
expert corpus, and they are largely different rules: concept-standardisation
advice dominates generated SQL, schema and alias checks dominate production
packages. `concept_ancestor_self_include_redundancy` alone is 66% of the expert
total — an artifact of Circe emitting the same hierarchy idiom in every
generated cohort, which is why the analysis reports template rates, not
statement rates.

## Adjudication

One annotator (the author) has judged **every item in all four censuses** — 187
items covering 42,818 findings. Verdicts live in the census sheets; the computed
figures are in [`adjudication/METRICS.md`](adjudication/METRICS.md), regenerated
by `adjudication/compute_precision.py`.

| Sheet | Items | Judged | Findings covered |
|---|---|---|---|
| `adjudication/expert_error_census.csv` | 11 error patterns | 11 (100%) | 89 |
| `adjudication/expert_warning_census.csv` | 60 warning patterns | 60 (100%) | 27,047 |
| `adjudication/agent_error_census.csv` | 64 error items | 64 (100%) | 163 |
| `adjudication/agent_warning_census.csv` | 52 warning patterns | 52 (100%) | 15,519 |

Items are finding *kinds*: one rule, one message shape, judged once (Amendment
A6). Each carries up to three member queries so the annotator can confirm the
verdict travels; membership is recorded, so a verdict expands back to
per-finding counts. No verdict is carried in from any earlier run: every item is
judged against this run's evidence. Because the censuses are exhaustive rather
than sampled, these precisions are exact; the intervals cover annotator-level
uncertainty, not sampling uncertainty.

### Error tier

| Corpus | Unit | Precision | 95% CI | Out of scope |
|---|---|---|---|---|
| Expert (OHDSI packages) | distinct (rule, template) pair | **92.5%** (74/80) | [84.4%, 97.2%] | 1 unit |
| Agent (LLM-generated) | finding | **95.0%** (153/161) | [90.4%, 97.8%] | 2 findings |

These are the primary annotator's labels as recorded. After the A10 re-check
(55 expert schema units query a CohortGenerator results table, not the CDM
table of that name, and are out of scope) and the A9 resolution with the second
rater, the figures of record are **72.0%** (18/25) expert and **95.1%**
(155/163) agent — see [Consensus after A9/A10](#consensus-after-a9a10).

The two corpora barely overlap in which rules they exercise — 10 error rules
fire on expert code, 9 on agent code, only 3 on both — so these are two
independent readings rather than one measurement taken twice.

**All 14 false positives come from 6 rules, and none of those 6 ever produced a
true positive**, pooled across both corpora:

| Rule | TP | FP |
|---|---|---|
| `concept_standardization.standard_concept_value_validation` | 0 | 4 |
| `joins.concept_join_validation` | 0 | 3 |
| `joins.drug_exposure_drug_strength_join_validation` | 0 | 3 |
| `concept_standardization.concept_domain_validation` | 0 | 1 |
| `joins.concept_relationship_concept_join_validation` | 0 | 1 |
| `joins.person_id_join_validation` | 0 | 1 |

Every other error rule adjudicated at 100%, including `schema_validation` at
**208/208** across both corpora — the highest-volume rule in the study.

### Warning tier — observation accuracy (NOT precision)

**34.5%** of in-scope warning patterns (20/58, 95% CI [22.5%, 48.1%]) describe
something actually present in the query; weighted by instance count, **1.7%** of
warning violations. 38 of 58 in-scope patterns are `false_observation` — the
rule misread the query. The weighted figure is dominated by one rule:
`concept_ancestor_self_include_redundancy` contributes 20,766 of the 26,575
false-observation violations. Only 1 pattern was `underclaimed`, so severity
calibration is not the problem; observation correctness is. The protocol forbids
presenting this as precision, and the two tiers are never combined.

The rule-fix cycle behind this run targeted error-tier rules only. These numbers
say the warning tier never received that treatment, and the two tiers carry very
different evidential weight.

### Adjudicated flag rate — the headline number

E1 reports how often the validator *fires*; expanding every verdict back over
the entries its pattern covers gives how often it fires *defensibly*.

| Measure | Entries | Share |
|---|---|---|
| Flagged by the validator (unadjudicated) | 10,477 | 89.9% |
| **Flagged defensibly** | **3,347** | **28.7%** |
| — error-tier true positive | 132 | 1.1% |
| — warning that should have been an error | 1,371 | 11.8% |

The unadjudicated firing rate must not be reported as a violation rate: the gap
is warning-tier volume judged to be the rule misreading the query.

### Warning tier — agent corpus

**57.7%** of agent warning patterns (30/52, 95% CI [43.2%, 71.3%]) describe
something actually present; weighted by finding count, **26.5%**. Materially
better than the expert corpus's 34.5%, and the severity story is the reverse: 5
patterns are `underclaimed` (against 1 on expert code), covering 1,371 entries —
the tier is understating real errors on generated SQL as often as it overstates.
One item was settled at resolution (ANNOTATION_PROTOCOL.md A11): the 167
`year_of_birth` findings, first labelled `underclaimed`, are
`advisory_appropriate`; before that the counts were 6 patterns and 1,538 entries.

The four highest-volume rules decide the headline, and they split:

| Rule | Findings | Verdict |
|---|---|---|
| `standard_concept_enforcement` | 6,762 | false_observation |
| `maps_to_target_standard_validation` | 2,247 | false_observation |
| `concept_literal_without_hierarchy` | 1,358 | **underclaimed** |
| `multiple_maps_to_targets` | 856 | false_observation |

Three of the four are the rule misreading the query, and together they account
for 9,865 of the 15,519 agent warning findings — the whole of the gap between
89.9% and 28.7%.

### Miss (false-negative) rates

Neither census can give a miss rate — a census enumerates only what the validator
flagged. Two independent oracles supply the negatives, and they see opposite
classes of defect, so they are reported separately and never pooled. Full tables
in [`adjudication/MISS_RATES.md`](adjudication/MISS_RATES.md).

**Seeded defects (E3) — the silent-defect oracle.** Each mutator injects a defect
that still binds and runs, so the wrongness reaches the results rather than the
error log. This is the oracle that speaks to the "silently wrong analytics"
claim.

| Injected defect | Templates | Miss rate | 95% CI |
|---|---|---|---|
| `join_key_break` | 262 | 2.3% | [0.0%, 5.1%] |
| `limit_no_order` | 2,469 | 7.2% | [2.1%, 16.6%] |
| `concept_swap` | 172 | **65.7%** | [48.2%, 83.0%] |

`concept_swap` — a standard `*_concept_id` replaced by its `*_source_concept_id`
inside a filter — is the weak class, and it is the canonical silent OMOP error.
`vocab_insert` is 0% but is a loud defect; `datetime_literal`, `age_arithmetic`
and `type_mismatch` fall below the pre-declared eligibility floor.

**Execution oracle (agent corpus) — the binding-defect class.** Of 568 agent
queries DuckDB refuses to bind (1,013 environment artifacts excluded; the
2026-09-06 re-bucket moved 43 bare date-part units such as `DATEDIFF(day, a, b)`,
valid in their source dialect, from unresolved names to `env_dialect`), FastSSV
flagged 228: **miss rate 59.9%** [55.7%, 63.9%], or 71.9% excluding syntax
errors. The misses concentrate in two buckets no rule covers at error tier:
all 167 `EXTRACT(epoch FROM (date - date))` type errors and all 15 GROUP BY
violations. These are the *least* costly misses — the database rejects the
query, so the error surfaces on the first run.

**Blinded unflagged sample (A3(ii)) — the ecological oracle.** 220 items (200
sample + 20 sealed controls), labelled blind and scored against the key only
afterwards.

| Population | Miss rate | 95% CI | Sensitivity-adjusted |
|---|---|---|---|
| All unflagged | **31.0%** (62/200) | [24.7%, 37.9%] | 34.4% |
| Agent | 22.0% (22/100) | [14.3%, 31.4%] | 24.4% |
| Expert (A8-eligible) | 40.0% (40/100) | [30.3%, 50.3%] | 44.4% |

Annotator sensitivity, measured on the sealed controls, is **18/20 = 90%**
[68.3%, 98.8%]; both misses were `vocab_insert` mutants (a prepended write to a
vocabulary table rather than a logic error), so sensitivity on the semantic
control classes was 18/18. The expert row is over the A8-eligible population —
statements capable of carrying a semantic defect — not over all clean expert
statements.

The table is the primary annotator's labels as recorded. At consensus with the
second rater (A9) the ecological miss rate is **7.0%** (14/200), see
[Consensus after A9/A10](#consensus-after-a9a10); execution 59.9% and seeded
`concept_swap` 65.7% are judgement-free and unchanged.

**What the misses are, and why they were missed (as labelled).** The 62 descriptions code into
21 error types, of which **18 are covered by no rule at all**, accounting for 56
of the 62 misses. These are coverage gaps, not detection failures: the rule set
has nothing aimed at them. Two families dominate.

| Error type | Misses | Rule covering it |
|---|---|---|
| `observation_period_join_fanout` | 16 | none |
| `unordered_pair_join_sequencing` | 12 | none |
| `tsql_function_in_postgres` | 6 | none |
| `group_by_raw_vs_coalesced_projection` | 4 | none |
| `anti_patterns.ambiguous_column_reference` | 4 | existing rule |

The first is joining `observation_period` as an in-observation filter, where a
person with several periods fans the row out and inflates the count — it should
be `EXISTS`. The second is the any-pair self-join: pairing every occurrence of
two conditions so "B after A" is satisfied whenever *any* B follows *any* A,
which counts co-occurrence rather than sequence. Both are silent, both are
common, and neither is among the 157 rules.

Good–Turing over census plus sample types gives 30 types over 201 true-positive
instances with 14 singletons, so **P(unseen type) = 0.070** — roughly double the
0.036 obtainable from census types alone, which understated it because the
sample's own discoveries are exactly the singleton-rich ones.

### Consensus after A9/A10

A second rater labelled every item independently (A9); propagated expert
verdicts were re-checked unit by unit and the schema claims re-derived against
the official CDM v5.4 specification (A10); all 73 disagreements were then
resolved by discussion (A9 resolution log). These are the figures of record for
publication; the as-labelled figures above remain as the primary annotator's run.
Agreement: expert errors 72.7% (κ 0.43, 11 patterns), agent errors 90.6%
(κ 0.50, 64 items), A10 re-check 7/10, blinded sample 71.4% (κ 0.27, 220 items
incl. decoys). Of the 73 resolutions, 53 went to the second rater's label and 20
to the primary's.

| Error-tier precision | Primary (A10 applied) | Second rater | **Consensus** |
|---|---|---|---|
| Expert, all error rules | 76.0% (19/25) | 91.3% (21/23) | **72.0%** (18/25) [50.6%, 87.9%] |
| Expert, schema validation / other rules | 8/8 / 11/17 | 8/8 / 13/15 | **8/8** / **10/17** |
| Agent, all error rules | 95.0% (153/161) | 96.2% (153/159) | **95.1%** (155/163) [90.6%, 97.9%] |
| Agent, schema validation / other rules | 145/145 / 8/16 | 145/145 / 8/14 | **145/145** / **10/18** |

The consensus is below both raters on expert SQL because they disagreed on
different units and every expert disagreement resolved to false positive.

| Blinded sample | Primary | Second rater | **Consensus** |
|---|---|---|---|
| Decoys caught | 18/20 | 16/20 | 18/20 (decoys are not resolved) |
| All unflagged | 31.0% (62/200) | 2.5% (5/200) | **7.0%** (14/200) [3.9%, 11.5%]; 7.8% adjusted |
| Agent | 22.0% | 4.0% | **11.0%** (11/100) [5.6%, 18.8%] |
| Expert (A8-eligible) | 40.0% | 1.0% | **3.0%** (3/100) [0.6%, 8.5%] |

Of the 61 disputed items, 59 were primary "yes" labels, of which 49 were withdrawn
and 10 upheld; of the two disputed primary "no" labels, one became "yes" (U-197). The withdrawals were, from the resolution
notes: a CDM convention rules the mechanism out (20 — observation periods do not
overlap, so the in-observation join cannot fan out; a missing unit is concept 0),
the any-pair "followed by" join is a defensible literal reading (11), refuted by
executing the query on Postgres 16 (9), SqlRender pre-translation dialect (6),
and the package's runtime SQL or analysis header disproved the premise (4). The
two families the as-labelled analysis called dominant are therefore the ones
withdrawn, and the as-labelled error-type table above does not describe the
consensus misses.

**The 14 consensus misses** (`code_blind_error_types.py --resolved niko`, coded
from the resolution notes) fall into 11 types; 9 have no rule and cover 12
misses, 2 are recall gaps of existing rules:

| Error type | Misses | Rule covering it |
|---|---|---|
| `group_by_raw_vs_coalesced_projection` | 3 | none |
| `wrong_concept_id_for_stated_intent` | 2 | none |
| `concept_code_used_as_concept_id` | 1 | none |
| `vocabulary_filter_on_wrong_alias` | 1 | none |
| `analysis_id_collision` | 1 | none |
| `count_rows_not_persons` | 1 | none |
| `age_anchored_to_wrong_date` | 1 | none |
| `unordered_pair_join_sequencing` | 1 | none |
| `unbounded_signed_interval` | 1 | none |
| `anti_patterns.concept_name_lookup` | 1 | existing rule |
| `temporal.date_diff_interval_comparison` | 1 | existing rule |

Good–Turing over consensus census and sample types: 20 types over 91
true-positive instances with 12 singletons, **P(unseen type) = 0.132** (0.070
as labelled). Scripts: `second_rater/compare_estimates.py --rater niko`,
`score_blind_sample.py --resolved niko`, `code_blind_error_types.py --resolved
niko`; audit trail in `raw/blind_sample_error_types_resolved_audit.csv`.

### Error-tier evidence by rule (consensus)

`second_rater/consensus_by_rule.py --rater niko` splits the consensus figures by rule, pooled over both corpora.

| Rule group | Rules | Expert | Agent | Pooled |
|---|---|---|---|---|
| `data_quality.schema_validation` | 1 | 8/8 | 145/145 | **153/153** |
| All other rules with error-tier verdicts | 15 | 10/17 | 10/18 | **20/35 = 57.1%** [39.4%, 73.7%] |

- **16 rules** carry in-scope error-tier verdicts: 14 of the 77 rules declared `ERROR` at tag `study1`, plus
  `concept_standardization.concept_domain_validation` and `concept_standardization.domain_vocabulary_validation`,
  which are declared `WARNING` but raise `ERROR` findings in specific cases (wrong domain). The ML4H rebuttal's
  "15 of 77 error-severity rules fire" counted the rule set differently; 16 is the figure that follows from the
  census sheets.
- The 15 consensus false positives come from 8 rules, 7 of which never produced a true positive; 10 of the 15 come
  from three rules (`standard_concept_value_validation` 4, `concept_join_validation` 3,
  `drug_exposure_drug_strength_join_validation` 3).
- Schema validation is 81% of the in-scope error-tier evidence (153 of 188 units/findings), so the overall precision
  describes this finding mix, not the 77-rule catalogue.
- Rules that never fired lacked opportunity rather than failing: the agent corpus never references 21 of the 39
  CDM v5.4 tables, and 11 more appear in fewer than 1% of entries (`cdm_table_coverage.py`;
  [agent_corpus_characterization.md](agent_corpus_characterization.md)). Earlier figures, thirteen in that note and
  25 in the ML4H rebuttal, are not reproduced against the specification's table list.

Every number above is for the frozen validator (tag `study1`, 157 rules). The revised rule set (tag `study-r4`, 85
rules) is reported in the last section.

### Validation cost (E6)

| Corpus | Statements | Rate | Per statement |
|---|---|---|---|
| Agent | 11,654 | 38.6/s | 25.9 ms |
| Expert | 50,963 | 78.7/s | 12.7 ms |

Single process, best of two passes, warm-up excluded, no database and no
network. Per-statement latency tracks query size, not statement count — agent
queries are ~4x slower each because they are ~4x longer. The claim this supports
is latency inside a generation loop (26 ms against the seconds an LLM spends
writing the query), not bulk corpus throughput.

### Not done

- Warning-tier disagreements between the raters (expert 45.0% agreement,
  κ 0.15; agent 63.5%, κ 0.35) are reported as computed; they were not resolved (A9).
- The 183 candidate misses from `raw/unflagged_exec_screen.csv` were not triaged.

Per-statement verdict tables follow from `statement_verdicts.py`; the miss-rate
estimate from `score_blind_sample.py`.

## Revised validator r4 — in-sample (ANNOTATION_PROTOCOL.md A12–A14)

Everything above is the frozen, pre-declared run. r4 is the rule set after the
source audit and the strict-OMOP scope decision: 85 rules (34 ERROR, 51 WARNING), every verdict independent of the
SQL dialect. Its Study 1 run is in `results_r4/` (side-by-side tables: `results_r4/compare_frozen_vs_r4.md`). The
revision re-ran both corpora and was prompted in part by the frozen run's adjudicated false positives, so these
numbers are in-sample.

| | Frozen | r4 |
|---|---|---|
| Rules registered (`run_meta.json`) | 157 | 85 |
| E1 agent entries with an error finding | 239 (2.1%) | 239 (2.1%) |
| E2 expert distinct statements with an error finding | 633 / 9,411 | 623 / 9,411 |
| E4 agent flag rate, any finding | 89.9% | 28.9% |
| E5 agent vs expert OR, cluster bootstrap | 32.4 [13.6, 85.7] | 13.0 [6.2, 72.0] |
| E5 agent vs expert OR, mixed model | degenerate | 30.6 [20.9, 44.6] |

E5: removing `limit_without_order_by` cut the dbplyr stratum's flag rate from 5.3% to 0.2% (dbplyr writes `LIMIT`
for `head()`), so the expert side flags less and the odds ratio rises; few expert clusters are flagged, hence the
wide bootstrap interval.

E3, per mutator: pre-declared category recall / any finding the mutation adds (A12(vi), corrected by A15;
`e3_new_findings.py`, output in `results*/E3_mutation_benchmark/new_findings.json`). The clean-template pool depends
on each run's E2 output, so eligible counts differ. Mutants were not executed; "valid" means the mutant names no
column its table lacks.

| Mutator | Frozen (n) | Frozen | r4 (n) | r4 |
|---|---|---|---|---|
| concept_swap | 172 | 0.343 / 0.651; valid: 59 of 119 flagged | 1,107 | 0.018 / 0.421; valid: 36 of 677 flagged |
| join_key_break | 262 | 0.977 / 1.000; valid: 105 of 105 flagged | 854 | 0.437 / 0.526; valid: 102 of 507 flagged |
| vocab_insert | 2,503 | 1.000 / 1.000 | 2,815 | 1.000 / 1.000 |
| limit_no_order | 2,469 | 0.928 / 0.928 | 2,549 | not applicable (target rule out of scope) |
| age_arithmetic, datetime_literal | below floor | | below floor | |

The figures first reported here as "detection by any rule" (0.913, 0.988, 0.965, 1.000) counted findings the
original statement also draws when validated alone and are withdrawn (A15). Seeded-defect detection fell with r4.

Error-tier labels (A12(iv), (v), A13). Agent corpus: 141 r4 error units, 125 inherit a true-positive label, 16 are new.
Expert corpus: 11 units, 9 inherit a true-positive label, 2 are new. The 18 new items
(`adjudication/r4_new_items_labelling.csv`) were labelled by the primary rater only, because the second rater was
not available before submission (A13); all 18 are true positives (17 `schema_validation`, 1
`domain_vocabulary_validation`; `adjudication/second_rater/labels/shihao_r4_errors.csv`).

| r4 error tier, in-scope units | True positive | False positive | Precision (95% Clopper–Pearson) | Label source |
|---|---|---|---|---|
| Agent corpus | 141 | 0 | 100% [97.4%, 100%] | 125 inherited from the frozen adjudication, 16 single rater |
| Expert corpus | 11 | 0 | 100% [71.5%, 100%] | 9 inherited from the frozen adjudication, 2 single rater |

The inherited units are true positives under the consensus labels as well as the primary rater's (checked against
`second_rater/compare_estimates.py`'s resolved labels, with the A10 schema split). Under the consensus labels r4 no
longer reports any of the frozen run's 15 false positives (8 agent, 7 expert), and it also no longer reports 9 of
the 18 expert true-positive units and 9 agent true-positive (entry, rule) units; the 65 expert instances in A12(v)
are counted under the primary pattern labels, 56 of which the consensus places out of scope.

This is in-sample (A12(vii)) and partly single-rater, so it is weaker evidence than the frozen run's consensus
precision above and is never reported in its place. Frozen
error-tier true positives r4 no longer reports: 7 agent (6 from the retired date-difference rule, A027) and 65
expert (58 P002, 3 `cost_event_id`, 4 from merged or retired rules). Frozen false positives r4 no longer reports:
8 agent, 6 expert.

Study 2 SQL under r4 (`../study2/heldout_validator_r4/`, post hoc): every ERROR was a real failure or wrong result
(Synthea 441/441, MIMIC 206/206).
