# Experimental Setup — Validator Correctness Studies (Study 1)

Pre-specified analysis plan for the validator-correctness experiments (Study 1
of the paper). This document is committed BEFORE the confirmatory runs; its
commit hash is the one cited in the paper. Everything needed to re-create the
results — corpora, runners, adjudication tooling — is in this folder.
Exploratory analyses that preceded this plan (corpus construction, aggregate
flag summaries, one bug fix) are listed in §8 Disclosures. Study 2 (feedback
loop across model scales) and Study 3 (deployment audit) have separate protocols and are out of scope here,
except where this document fixes shared corpora definitions.

Design decision of record (2026-08-23): **Variant B — descriptive,
no-refinement evaluation.** The validator is frozen and run once per corpus.
No rule is edited in response to any confirmatory run in this plan. Defects
discovered by these runs are fixed in the codebase afterwards and disclosed;
reported figures reflect the evaluated (frozen) version.

---

## 1. Validator version policy

- Every reported number is produced by a single pinned version, recorded in
  each experiment's `run_meta.json` (commit, dirty flag and — when the tree
  was dirty — the sha256 of the `src/` diff, so the exact validator is
  identifiable even before a tag exists).
- Freeze precondition: all class-1 bugs known at freeze time are fixed
  (currently: the `vocabulary_table_protection` write-target misattribution,
  fixed 2026-08-23 — see §8).
- Runs record: git commit, dirty flag, `fastssv` version string, rule count,
  Python version, sqlglot version, date, command line, and input checksums.
- If a run must be repeated (harness bug), the defective run's outputs are
  retained under `<experiment>/superseded/` with a note; silent replacement
  is prohibited.

## 2. Corpora

### 2.1 Expert corpus (all 35 packages; no dev/held-out split — Variant B)

50,762 statements of SQL from OHDSI HADES and DARWIN EU packages (one
combined `.sql` per package, extracted from the packages' public GitHub
sources — see `corpus/CORPUS.md` for the source repositories and extraction
rules), plus 201 statements from the OHDSI QueryLibrary (added 2026-08-24; see
notes). The combined per-package files live in `studies/study1/corpus/hades/`,
`corpus/darwin/` and `corpus/query_library/QueryLibrary/`.
Stratified by provenance; the stratum assignment below is FROZEN:

| Stratum | Packages | Statements | Dialect for validation |
|---|---|---|---|
| `hades_hand_written` (17) | Achilles, CohortDiagnostics, CohortMethod, DataQualityDashboard, FeatureExtraction, Characterization, MethodEvaluation, CohortGenerator, SelfControlledCaseSeries, PatientLevelPrediction, PheValuator, SelfControlledCohort, Keeper, CohortIncidence, OhdsiReportGenerator, ROhdsiWebApi, Eunomia | 2,928 | postgres |
| `darwin_hand_written` (3) | CdmOnboarding, DashboardExport, AnalysisLibrary | 169 | postgres |
| `circe_generated` (2) | PhenotypeLibrary (1,105 cohorts), CDMConnector_cohorts (17 cohorts) | 42,812 | postgres |
| `dbplyr_runtime` (12) | CDMConnector, CodelistGenerator, CohortCharacteristics, CohortSurvival, DrugExposureDiagnostics, DrugUtilisation, IncidencePrevalence, MeasurementDiagnostics, PatientProfiles, PregnancyIdentifier, TreatmentPatterns, omopgenerics | 4,853 | duckdb |
| `ohdsi_query_library` (1) | QueryLibrary | 201 | tsql |

Notes frozen with this plan:
- PhenotypeLibrary is validated in FULL (no cohort sampling). Its redundancy
  is handled by template-level analysis (§4), not by subsampling.
- AnalysisLibrary contains 2 Circe-generated files among 3; it stays in
  `darwin_hand_written` per the recorded assignment — reclassification after
  seeing results is prohibited.
- `tasks/eval_split.json` (a dev/held-out split drawn 2026-08-23) is NOT used
  in this plan; it is retained for a possible post-paper refinement cycle.
- `ohdsi_query_library` was added pre-freeze on 2026-08-24: the 201
  community-approved queries of the [OHDSI QueryLibrary](https://github.com/OHDSI/QueryLibrary),
  the only stratum whose items were individually vetted by the OHDSI
  community (item-level correctness warrant, unlike the production-code
  strata). Extraction: `corpus/query_library/script.py` (markdown → SQL,
  schema params `@cdm`/`@vocab` → `cdm`, `@results` → `results`); validated
  as `tsql` since OHDSI-SQL is SQL Server flavored (translation is not
  applied). Single-package stratum: reported descriptively, no
  cluster-bootstrap CI (same floor rationale as §E3), and excluded from
  E5 (added after that design was fixed).

### 2.2 Agent trace corpus (AI-generated)

`corpus/agent/run_omop_query_dataset.json`: 11,654 entries (id, sql_query) logged
by the Langfuse-instrumented multi-agent system. Unit of analysis = entry
(one generated query; may contain multiple statements). Validated
individually via the Python API so entry IDs are preserved (the paper's
earlier headline figures were entry-level). Characterization (model mix,
date range, dedup policy, length, table coverage) is a separate deliverable
feeding the paper's corpora section.

### 2.3 Mutation corpus (constructed by E3)

Base population: unique templates (§4.1) from the expert corpus whose every
instance passes the frozen validator with zero violations ("clean
templates"). Each mutator (§E3) is applied to eligible clean templates,
injecting exactly one violation; a (template, mutator) pair yields one
known-bad query. The corpus, generator code, and eligibility rules are
released.

## 3. Results layout

All results live under `studies/study1/results/<experiment>/`: derived
tables (CSV), summaries (MD/JSON), `run_meta.json` — plus a `raw/`
subdirectory holding the bulk per-statement JSON reports, referenced by
checksum from the metadata.

```
studies/study1/
  README.md                      # how to re-create the study
  PROTOCOL.md                    # this plan
  analysis_lib.py, run_e*.py     # runners + shared analysis machinery
  run_all.sh                     # E1..E5 in dependency order
  corpus/                        # expert corpus (hades/, darwin/, query_library/) + agent/ corpus
  adjudication/                  # census builders, annotation protocol, blinded-sample tooling, second-rater app
  results/
    E1_headline_ai_corpus/       # headline + per-category table, agent corpus
    E2_expert_specificity/       # per-stratum specificity on expert corpus
    E3_mutation_benchmark/       # per-rule/category recall on seeded errors
    E4_baselines_ablation/       # sqlfluff baseline + syntactic-only ablation
    E5_discriminative_validity/  # expert vs AI contrast (mixed-effects)
```

## 4. Shared analysis definitions

### 4.1 Template normalization

A statement's template key is produced by, in order: lowercase; replace
single-quoted string literals (`'[^']*'`) with `'S'`; replace numeric
literals (`\b\d+(\.\d+)?\b`) with `N`; collapse all whitespace runs to one
space; strip. Identifiers and aliases are NOT masked; template counts are
therefore upper bounds on structural diversity (stated as such in the paper).

### 4.2 Template-level aggregation

The validator runs on EVERY statement (literals can change verdicts — e.g.
type-mismatch rules read literal types). Aggregation:
- For template t with instances i: f_t = mean_i 1[instance i has ≥1
  violation]; per-rule/per-category f_t analogous.
- Stratum flag rate = mean over templates of f_t (each template weight 1).
- Raw statement-level rates are also reported for transparency.
- **Discordance rate** = fraction of multi-instance templates with
  0 < f_t < 1, reported per stratum (quantifies literal-sensitivity).

### 4.3 Uncertainty

Cluster bootstrap: the cluster is the PACKAGE (expert corpus) or ENTRY (agent
corpus). B = 2,000 resamples with replacement within stratum; percentile 95%
CIs. Seed 20260823 for all resampling. No statement-level tests anywhere.

### 4.4 Rule taxonomy for interpreting expert-corpus flags

Flags on expert SQL are classified (post-hoc, descriptive — no rule edits):
(a) scope class — references to non-CDM pipeline scratch/results tables,
expected to dominate; (b) candidate false positives outside the scope class;
(c) candidate true positives (genuine issues in expert code). (b) and (c)
are resolved by the separate adjudication study; this plan only fixes the
categories.

## 5. Experiments

### E1 — Headline figures on the agent trace corpus

- Input: §2.2, per entry, dialect auto (matching original deployment usage).
- Procedure: Python-API runner validates each entry; output one record per
  entry: id, statement count, per-rule violations, severities.
- Deliverables (tracked): headline table (entries flagged %, total
  violations, % semantic vs syntactic), per-category and top-rule
  distribution table (reviewer R2-minor), entry-level CSV.
- Note: figures refresh the paper's earlier numbers on the frozen version;
  deltas vs the published 47.5% / 12,413 are reported and explained
  (rule-set version difference).

### E2 — Expert-corpus specificity (the Variant B definitive run)

- Input: §2.1, all 35 packages, dialect per stratum table.
- Procedure: one run per package file with the frozen CLI; per-statement
  reports to `studies/study1/results/E2_expert_specificity/raw/`; analysis per §4.
- Deliverables: per-stratum table (raw statements, unique templates,
  statement flag rate, template flag rate, 95% cluster-bootstrap CI,
  discordance rate); per-rule flag propensity table; scope-class share;
  the raw-vs-deduped appendix table; list of candidate true positives for
  the adjudication study.

### E3 — Mutation benchmark (sensitivity)

- Mutators (≥1 per rule category; exact transformations in the released
  generator; each produces syntactically valid SQL):
  1. concept-standardization: swap `*_concept_id` → `*_source_concept_id`
     in a filter/join.
  2. joins: retarget a join key to a wrong column (e.g. `person_id` =
     `visit_occurrence_id`).
  3. temporal: replace date-interval logic with `YEAR(x) - year_of_birth`
     age arithmetic; or compare `*_datetime` to a date literal.
  4. data-quality: introduce an INSERT/UPDATE targeting a vocabulary table;
     or change a literal's type against the column's declared type.
  5. domain-specific: drop a required `episode_concept_id` /
     `*_type_concept_id` filter; introduce a cross-unit value comparison.
  6. anti-patterns: add `LIMIT` without `ORDER BY`; duplicate column alias.
- Application: each mutator applied to every eligible clean template (§2.3);
  eligibility = the template contains the syntactic site the mutator needs.
- Eligibility floor (pre-specified): eligibility counts are reported per
  mutator. A mutator with fewer than 20 eligible templates OR eligible
  templates drawn from fewer than 5 packages is reported descriptively
  (recall as a fraction, no CI) and excluded from category-level pooling —
  cluster-bootstrap CIs over 2–3 clusters are not meaningful. Known risk
  cases: the episode-filter and cross-unit mutators (episode usage is
  concentrated in ~3 packages).
- Metric: per-mutator and per-category recall = fraction of mutated queries
  on which the frozen validator reports ≥1 violation of the targeted rule
  family (any-flag recall reported secondarily), with cluster-bootstrap CIs
  (cluster = source package of the base template) where the floor is met.
- Deliverables: recall table, mutation corpus, generator code.

### E4 — Baselines and ablation

- Generic-linter baseline: sqlfluff (version pinned in `run_meta.json`;
  4.3.0 at plan time; postgres dialect, default rule set) on (a) the E3
  mutation corpus, (b) a fixed random sample of expert statements
  (n = 2,000, seed 20260823). Metrics: fraction of mutated queries on which
  sqlfluff reports ANY finding, and the fraction where a finding plausibly
  corresponds to the seeded semantic error (expected ≈ 0; assessed by
  rule-code mapping, not manual review).
- Ablation (computed analytically, no separate run): the frozen validator
  has no parse-only mode and none is added — the syntactic-only condition
  is derived from the E1/E3 full reports by counting queries flagged by
  `parse.*` findings alone, vs the full 155-rule set. This isolates the
  semantic layer's contribution without modifying the frozen tool.
- LLM-as-judge baseline is DEFERRED: if reported, it runs on the
  adjudicated error census (`adjudication/`); not part of this plan's runs.

### E5 — Discriminative validity

- Question: does the validator separate AI-generated from expert SQL?
- Unit: template (expert corpus) / entry (agent corpus); binary outcome =
  ≥1 semantic violation (parse errors and the E2 scope class excluded, to
  bias AGAINST the hypothesis).
- PRIMARY analysis: cluster-bootstrap odds ratio (§4.3 machinery; resample
  expert packages and agent entries independently, B = 2,000, seed 20260823).
  Amended 2026-08-23 after the pipeline rehearsal: the originally specified
  `lme4::glmer` mixed-effects model degenerates on this data (quasi-complete
  separation; the singleton agent clusters let the random intercept absorb
  the corpus effect, SD ≈ 43, meaningless CI). The glmer fit is retained and
  reported as a documented-degenerate secondary. Report OR with 95%
  bootstrap CI and the per-stratum descriptive contrast.
- Contamination caveat (stated with results): historical rule development
  drew on observations of the agent system; the expert corpus was not used
  for rule tuning (Variant B). The contrast is therefore conservative on
  the expert side only.

## 6. Execution order & gating

1. Freeze: user commits + tags (includes this document).
2. E1, E2 (independent; E2 budget: PhenotypeLibrary >10 min).
3. E3 build + run; E4 after E3 (shares the mutation corpus).
4. E5 from E1+E2 outputs.
5. Adjudication study (separate protocol) consumes the E1/E2 raw outputs
   (error-severity census built by `adjudication/build_error_census.py`).

## 7. What this plan does NOT cover

Study 2 (execution endpoint on synthetic CDM; separate protocol), Study 3
(trace audit), the adjudication study (separate protocol:
`adjudication/ANNOTATION_PROTOCOL.md` — an exhaustive census of
error-severity findings on both corpora, with the warning tier defined as
advisory and carrying no precision claim), and the `ohdsi-studies` reserve
corpus (untouched; reserved for a post-paper refinement cycle).

## 8. Disclosures (exploratory work preceding this plan)

- The expert corpus was constructed and exploratorily summarized (aggregate
  flag counts, top rules, example inspection) across ALL packages during
  corpus development (2026-08-20 → 23), before this plan.
- One rule defect surfaced by that exploration was fixed pre-freeze:
  `data_quality.vocabulary_table_protection` reported tables merely READ
  inside INSERT…SELECT / UPDATE…FROM / MERGE…USING as write targets
  (17 false positives on Circe cohort SQL). Fixed 2026-08-23 with
  regression tests; no other rule was edited in response to corpus
  observations, and none will be (Variant B).
- Template-duplication measurements (2026-08-21) informed the §4 analysis
  design; measured on a pre-freeze validator version, they will be
  recomputed by E2.
- A dev/held-out split was drawn (2026-08-23) under a since-abandoned
  refinement design; it was never used to edit rules and is not used here.
