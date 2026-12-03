# Study 2 — Pre-specified protocol: feedback effectiveness across model scales

STATUS (2026-09-02): v4 — this copy in `studies/study2/` is the kit of record; amendments A1–A6 of
2026-09-02 (analysis-side only, no run parameter changed) are in the Amendment log and marked in §2, §4, §5.
Earlier status follows.

STATUS: v3 — FREEZE CANDIDATE (2026-08-25, after rehearsals 1–7; see DESIGN_DRAFT.md §7). Becomes binding on SS's local commit of this file; confirmatory runs start after that commit. Becomes binding when SS commits it (local
branch or private mirror; `experiments/` is gitignored) BEFORE any
confirmatory run. Rehearsal runs (`results/smoke/`, `results/rehearsal/`)
precede this freeze and are never pooled with confirmatory data. Design
rationale and the infrastructure gate are in `DESIGN_DRAFT.md`; changes
after the freeze go in the Amendment log below.

## 1. Question

Does static FastSSV feedback improve the correctness of LLM-generated OMOP
CDM SQL beyond (a) no feedback and (b) database execution-error feedback,
and does the effect hold across model scales?

## 2. Materials (frozen)

- Question datasets: `dataset/questions_mimic.csv` (285) and
  `dataset/questions_synthea.csv` (544), with `dataset/questions_all.csv`
  (all 562 with per-endpoint status), `dataset/manifest.json` (counts,
  exclusion reasons, 278 questions in both sets, family distribution,
  sha256) and `dataset/README.md` (provenance). Built by `build_dataset.py`;
  `template` — the reference template (`corpus/templates/F0001–F0056.sql`) each
  question was rendered from — is the cluster unit used by `analyze_study2.py`
  (amendment A1; `question_form` keeps the pre-amendment text mask for comparison).

- Questions: the 523 gold-referenced questions in `gold_results.json`
  (from the 562-question Synthea benchmark; 39 excluded by the rules in
  `build_endpoint.py`: gold identical on all instances = 33, gold empty on
  an instance = 6). Gold = the reference SQL; gold results are re-derived
  on the frozen endpoint.
  Provenance of the templates (recorded 2026-08-25): 56 question/SQL
  templates originate in Amazon Science's `nl2sql-omop-cdm` dataset
  (CC BY-NC 4.0; placeholder syntax `<ARG-DRUG><0>`, `<DRUG-TEMPLATE>`;
  Redshift SQL), redistributed with OHDSI/Nostos (Apache-2.0). The
  `nostos` rendering step transpiled them to PostgreSQL, an LLM-corrected
  pass was followed by manual curation (`manual_curated_queries.sql`, 56
  queries), and `foem` re-implemented each as a parameterised reference
  query (`template/F0001–F0056.sql`, 1:1 with the Nostos base questions)
  with data-driven entity discovery on the Synthea CDM (`query/Q*.sql`)
  producing 680 instances; 562 have agent traces; 523 pass the endpoint
  rules. Every question is therefore a template instance: linguistic
  variety is low (56 forms), and gold quality is that of 56 curated
  queries, not 523 independent ones.
- **Primary endpoint — MIMIC-IV** (`mimic_iv`, Postgres, OMOP CDM 5.3.1,
  364,627 persons; benchmark tables column-identical to CDM 5.4). Remote,
  read-only, statement timeout 60 s. Gold results re-derived from the
  reference SQL (`build_endpoint.py --endpoint mimic`); questions whose
  gold times out, errors, or is empty/zero are excluded by rule: **285
  usable of 562** (274 empty/zero, 3 timeouts; `endpoint_meta_mimic.json`;
  vocabulary v5.0 27-AUG-25).
  Single instance: chance agreement on the usable set is 0.006. Dates in
  MIMIC-IV are shifted (2100–2200), which is why year-anchored questions
  drop out. PhysioNet DUA: no row ever leaves the database (the model sees
  only its own SQL and Postgres error text); all models run locally.
- **Replication endpoint — Synthea (remote)**: database `s2_synthea` on
  the same server, a template copy of the agent's production `omop`
  database (27 persons, FULL vocabulary — the copy the traces were
  generated against; `concept_synonym.concept_synonym_name` retyped to
  text if mis-loaded, the table is empty). K = 5 instance SCHEMAS
  `inst_1..5`, each holding the person-bearing clinical tables with a
  seeded 30% person subsample removed (seeds 20260902–06), resolved via
  `search_path = inst_i, public` so the vocabulary is shared, not copied.
  Chance control for the 0.27 single-instance chance agreement. **544
  usable of 562** (13 non-discriminative, 5 empty on an instance;
  `endpoint_meta_synthea_remote.json`; vocabulary v5.0 29-FEB-24,
  9,922,358 concepts). 519 questions are shared with the retired local
  copy; the base gold differs on 5 of them (vocabulary subset). Same arms
  and models; reported as a transfer check across data scale, with the
  shared question subset compared directly.
  History: the first build used a local Docker copy with a 32k-concept
  vocabulary subset (`s2_base`, `build_endpoint.py`); Docker Desktop
  stopped four times on 2026-08-25, so the endpoint was rebuilt on the
  server before the freeze (`build_synthea_remote.py`). Rehearsals 1–4
  ran on the local copy; 5/523 gold results differ between the two
  vocabularies — disclosed.
- Validator: `study1-freeze` (155 rules), `dialect="postgres"`, full report.
- Harness: `run_study2.py` (system prompt sha256 recorded in `run_meta`;
  temperature 0, seed 20260901, one completion per call; Ollama models are
  called through the native API with a 16,384-token context window —
  the OpenAI-compatible endpoint truncates silently at 4,096 — and one
  request at a time per GPU). Grounding in the
  prompt: the benchmark's answer conventions, the gold entities
  (concept_id/code/vocabulary/name/domain), and the CDM **table names
  only** (`--schema tables`, primary) — mirroring the production agent
  measured in Study 1, whose confirmed errors were dominated by
  hallucinated columns. `--schema full` (every column listed) is a
  secondary condition run for one model if time allows; rehearsal 3
  showed it produces a ceiling (0.96 at round 0 for gpt-oss:20b).
- Models (D4, fixed 2026-08-25 with SS): four capability tiers —
  **qwen3.5:9b** (small, local; same Qwen-3.x lineage as the large tier), **gpt-oss:20b** (mid, local; the
  production agent's model family, in-distribution anchor),
  **qwen3.8:27b-mlx** (large, local), **gpt-4.1** (frontier, Azure OpenAI;
  the production Database Agent's model per `agno_fastomop/config.toml`,
  second in-distribution anchor). Ollama tags/digests and the Azure
  deployment + API version recorded in `run_meta`; keys from the
  environment only. Hardware: gpt-oss:20b and qwen3.5:9b run on the GPU
  server hosting the databases (RTX 5060 Ti 16 GB, Ollama 0.20.3, models
  fully in VRAM; ~85 tok/s for gpt-oss:20b); qwen3.8:27b-mlx runs on the
  study lead's Mac (Apple-only build; a 27B does not fit 16 GB VRAM).
  Hardware does not change model outputs at temperature 0 beyond
  floating-point nondeterminism, and the Ollama tag/quantisation is
  recorded per run. gpt-oss:120b (the traced production model) is out of
  scope — limitation. Claim wording: "across capability tiers", not
  "scales" (different families).
- MIMIC data-use: gpt-4.1 runs on the MIMIC endpoint only if the Azure
  resource has PhysioNet's required human-review (abuse-monitoring)
  opt-out; otherwise gpt-4.1 runs on Synthea only and this is reported.
  In every arm the model receives only its own SQL, table names and
  Postgres error text — never rows.
- Run order (pre-specified): gpt-4.1 (API, fast) then MIMIC for every
  local model in the order gpt-oss:20b, qwen3.5:9b, qwen3.8:27b; then
  Synthea in the same order. If the deadline forces truncation, models are
  dropped from the END of this order and the truncation is reported.

## 3. Design

Within-question, between-arm. Round 0 is generated once per (model,
question) and shared. Arms branch for ≤ 3 revision rounds:

| Arm | Feedback | Revision trigger |
|---|---|---|
| A0 | none | — |
| A1 | DB error message from `s2_base` (never rows) | query fails to execute |
| A2 | FastSSV report (errors + warnings, message + suggested fix), as the deployed tool returns it | report non-empty; the model is asked to revise only if the feedback identifies a real problem |
| A3 | both, concatenated | either channel non-empty |
| A2e | FastSSV report | ≥ 1 error-severity finding (secondary arm) |
| A2E | FastSSV **error tier only** (warnings withheld — the MCP tool's `include_warnings=false` default) | ≥ 1 error-severity finding |
| A4 | **gate**: FastSSV error tier first; the query is executed only when the error tier is clean, and then the DB error (if any) is fed back | validator error, else execution failure |

A round also stops when the model returns unchanged SQL (the model's
"no real problem" verdict). Rationale for the A2 trigger (rehearsal 1,
before freeze): the error tier alone rarely fires on gold-entity-grounded
SQL from a 20B model, so an error-only trigger would test almost nothing;
feeding the whole report is the deployed usage, and the churn analysis
(§4) prices its cost. The model never
sees result rows, gold SQL, or the instances.

## 4. Endpoints

- Primary: final-round **correctness on all K = 5 instances** (multiset row
  equality with the gold result, order-insensitive, values compared as
  strings, column names ignored).
- Secondary: correctness on `s2_base` alone; execution rate; silent-wrong
  rate (executes, wrong); revision rounds; completion tokens; validator-clean
  rate (reported last, labeled circular). Per arm, also (amendment A4): statement
  timeouts, truncated generations, context-budget stops and `public.`-prefixed
  final queries, so a correctness drop can be separated from a slowness or
  schema-resolution artifact.
- Round-0 detection (amendment A2): on the shared round-0 query, the validator's
  verdict (error tier fired / any finding) cross-tabulated with the gold outcome
  (crash / silent-wrong / correct), per model: sensitivity for gold-wrong queries
  with silent-wrong reported separately from crashes, and specificity on correct
  ones. This is the verification claim — can the tool tell a wrong query before
  the database does — and is independent of any arm.
- Feedback-induced churn (A2/A3): every revision triggered by a FastSSV
  finding is cross-tabulated (correct→wrong / wrong→correct / unchanged)
  against the triggering finding's class. Degradations are classified,
  pre-declared, as (i) **validator false positive** (the finding's (rule,
  pattern) was FP in Study 1's agent census or is absent from the SQL);
  (ii) **convention conflict** — the finding recommends an OHDSI practice
  the reference queries deliberately do not follow (e.g.
  `temporal.observation_period_anchoring`: the reference counts all
  recorded events); (iii) **misapplied advice** — a valid finding the
  model acted on incorrectly. Convention conflicts are reported
  separately and discussed as a property of the benchmark, not of the
  validator. Rehearsal 6 (gpt-4.1, remote Synthea) produced one such
  case before the freeze; the reference's convention is now stated in the
  prompt. A blinded 200-edit sample with sealed ids is labeled
  improved / neutral / degraded by SS if time allows (optional).

## 5. Analysis (pre-specified; `analyze_study2.py`)

- Per model: arm-wise rates; paired risk differences A1−A0, A2−A0, A3−A0,
  **A2−A1 and A3−A1 (effects of interest)**, A2e−A0, with 95% cluster-bootstrap CIs
  (cluster = reference template, amendment A1; B = 2,000; seed 20260901) and exact McNemar p on discordant pairs.
  Confirmatory contrasts (amendment A3): A2−A1 and A3−A1 only; every other
  contrast, including those of the A2E and A4 arms added at the restart, is
  exploratory and reported without a claim.
- Power (amendment A5, restated for the primary endpoint): with 285 paired MIMIC
  questions and 15% discordance a risk difference of ≈ 6.5 points is detectable
  at 80% power (α = .05, two-sided); ≈ 5.3 at 10% and ≈ 7.4 at 20% discordance;
  on Synthea (544) ≈ 4.7 / 3.8 / 5.4. These ignore the cluster design effect
  (45 templates on MIMIC, 55 on Synthea); the cluster-bootstrap CI is the
  inferential statement and `analyze_study2.py` prints the minimum detectable
  difference at the observed discordance of each contrast.
- Across models: risk differences plotted against log parameter count;
  descriptive (4 points), no trend test; tiers are different
  families, so no within-family scaling claim is made.
- Across endpoints: arm rates and A2−A1 / A3−A1 on the question subset
  shared by both endpoints (paired by question), descriptive.
- No interim analyses; no arm or model is dropped after seeing results.
- Contamination: gpt-oss-family results are labeled in-distribution
  (rules were developed while observing the gpt-oss:120b agent on these
  questions); other models are the generalization test.

## 6. Exclusions and failure handling

- Reasoning mode (pre-specified): every model runs in its vendor-default
  reasoning mode, recorded in `run_meta`, unless on the rehearsal prompts
  the default fails to produce a *complete* answer within the 4,096-token
  output cap — then thinking is disabled for that model and the exception
  is recorded. Applied: qwen3.5:9b (thinking on: exhausts the cap with the
  SQL cut mid-answer; off: complete answers in ~150 tokens) →
  `think=false`. (qwen3.5:4b was rehearsed first and is at the floor —
  4% correct, 8% executing in every arm — so it is not a tier.)
  gpt-oss:20b (default reasoning, ~1k tokens/answer) and qwen3.8:27b
  (default, ~0.8k) terminate and keep their defaults. The mode is
  identical across arms within a model, so arm contrasts are unaffected.
- Context and output guards (pre-specified): Ollama context window 16,384;
  generation capped at 4,096 tokens (`output_truncated` recorded when a
  model hits it — reasoning models can run away); the FastSSV report fed
  back is capped at 15 findings / ~1,000 tokens, errors first, with the
  number omitted stated (the largest report in the agent corpus is ~1,050
  tokens, so the cap rarely binds); a further revision round is refused
  when the estimated input exceeds 12,288 tokens (`stopped_reason:
  context_budget`) so the window can never overflow silently. A truncated
  or empty generation is scored as it stands (no SQL → execution failure).

- A model call that errors after 3 retries → the question is recorded as
  failed for that arm and excluded from paired contrasts (count reported).
- A response with no extractable SQL → treated as a non-executing query.
- Statement timeout 30 s → treated as execution failure (message fed back
  in A1/A3).

## 7. Disclosures

- The endpoint is a 27-person CDM: absolute correctness rates are
  specific to it; the K-instance design addresses chance agreement
  (0.26 single-instance) but not the small-data ceiling.
- `state`-family gold results differ from the benchmark's stored values
  (DB-version difference); the gold SQL is authoritative.
- The 33 non-discriminative and 6 empty-gold questions are excluded by
  rule; these are disproportionately "born in year N" and rare-entity
  questions.

## Amendment log

- **Launch note (2026-08-25).** Confirmatory run 1 (qwen3.5:9b, MIMIC,
  285 questions × 5 arms) launched at SS's instruction before the local
  commit of this file and ahead of gpt-4.1 in the pre-specified order
  (gpt-4.1 awaits the Azure abuse-monitoring check). The protocol text
  was final at launch; no design parameter changed after it. The order
  deviation has no analytic consequence (models are analysed
  independently; truncation, if any, still proceeds from the end of the
  list). Run 2 (qwen3.8:27b-mlx, MIMIC) launched concurrently on the Mac
  on 2026-08-25 — different inference host, shared database only.
- **gpt-4.1 endpoint decision (2026-08-25).** The Azure abuse-monitoring
  (human-review) opt-out is not confirmed, so gpt-4.1 runs on the Synthea
  endpoint only (synthetic data); it is NOT run on MIMIC. Launched on
  Synthea 2026-08-25. If the opt-out is later confirmed before the
  analysis, a MIMIC run may be added and this note updated.
- **Analysis note (2026-08-25).** The completed run 1 (qwen3.5:9b, MIMIC)
  was analysed with `analyze_study2.py` at SS's request before the local
  commit of this file; no parameter of any running or pending run was
  changed afterwards.
- **Reference audit (2026-08-26).** All 56 reference templates were audited
  (`dataset/template_audit.md`). One defect: F0023 uses `>=` for "more than
  N days"; it changes 0/20 Synthea and 8/12 MIMIC reference answers, and
  the models were scored wrong on ~8/285 MIMIC questions per model for
  writing the strict comparison. Pre-declared handling: primary results
  stay on the pre-registered reference; a corrected-gold sensitivity
  (those 12 questions re-scored against the strict value, all arms and
  models) is reported alongside. No other template changes any answer.
- **Restart on the revised validator (2026-08-26).** Study 1's
  adjudication found that most error-tier firings on expert SQL were
  validator defects (scope blindness, INSERT targets, provenance
  filters, profiling reads). The validator was revised (CHANGELOG
  `[Unreleased]`: 2 new rules, 18 rule fixes; working-tree `src/` diff
  sha256 prefix `3cd5ab8ac37d18e9`, to be committed and tagged by SS).
  SS's decision: the revised validator is *the* validator under test
  and both studies are run from scratch on it — new round 0, every arm,
  every model — rather than layering an ablation on the earlier runs.
  Consequences, stated plainly: (i) the earlier Study-2 runs
  (`results/archive_prerevision_*`) are no longer confirmatory; they are
  kept and disclosed as the pre-revision pilot that motivated the fixes;
  (ii) the study is therefore a develop-then-evaluate cycle, and the
  paper must say that the rule fixes were informed by Study 1's
  adjudication on the same expert corpus (Study 2's questions and
  models were not used to tune any rule); (iii) arms A2E and A4, which
  operationalise two questions raised during the pilot (does the
  warning tier help or hurt; should the validator gate execution), are
  added to §3 for every model before any run starts. Everything else —
  materials, prompts, caps, reasoning settings, endpoints, §4–§6 — is
  unchanged. Run order: MIMIC qwen3.5:9b → gpt-oss:20b (server GPU,
  sequential), qwen3.8:27b-mlx (Mac, concurrent), gpt-4.1 on Synthea
  (Azure, concurrent; still not run on MIMIC); Synthea replications for
  the local models follow if time allows, truncating from the end of
  the list as in §6. The `--round0-from` harness option exists but is
  not used.
- **Amendments A1–A6 (2026-09-02, analysis-side; no run parameter, prompt,
  arm, model or endpoint changed; the runs launched 2026-08-26 continue).**
  Made after the kit of record moved to `studies/study2/` and before the
  confirmatory analysis of any restarted run.
  - **A1 — cluster unit.** The pre-registered cluster ("question family =
    question text with entities and numbers masked") was found to be
    mis-implemented: the mask split entity names on words such as "of" and
    "with" ("Fracture of ankle" → "ENT of ENT") and yielded 107 Synthea / 61
    MIMIC families from 55 / 45 reference templates, 57 of them singletons —
    under-clustering that narrows the bootstrap CIs. The cluster is now the
    reference template each question was rendered from (`dataset/*.csv`
    column `template`), matched by the normalised gold-SQL skeleton (546
    questions, exact) or, for 16 questions whose gold SQL is an earlier
    rendering of a since-rewritten template (F0015/F0016/F0018), by the
    template's question pattern (`template_match` records which). The old
    mask is kept as `question_form` so the pre-amendment CIs can be
    reproduced as a sensitivity. F0054 is not represented in the 562.
  - **A2 — round-0 detection endpoint** (§4): validator verdict × gold outcome
    on the shared round-0 query, per model. Derivable from records already on
    disk; the validator is re-run at analysis time with its identity recorded
    in `analysis_meta.json` and cross-checked against the run's A2E/A4
    triggers.
  - **A3 — confirmatory contrasts** (§5): A2−A1 and A3−A1; all others
    exploratory.
  - **A4 — artifact counts** (§4): per-arm statement timeouts, truncated
    generations, context-budget stops, `public.`-prefixed final queries.
    Timeouts on a *final* round are only identifiable from records written
    after this amendment: the harness now stores the base execution error
    text per round (`base_error`, never shown to the model; the feedback
    channels re-execute as before). Runs already in progress carry it only
    for records written after the harness copy is swapped, which is
    reported; earlier records show any-round timeouts from fed-back messages.
  - **A5 — power restated** for 285 / 544 questions (§5).
  - **A6 — freeze record.** `experiments/` and `studies/` are gitignored, so
    the protocol's commit hash cannot be cited. The sha256 of this file, of
    `dataset/manifest.json` and of the validator's working-tree diff at run
    start (`run_meta.working_tree_diff_sha256`) are to be committed to the
    main tree (or the validator tagged) by SS before the analysis is
    unblinded; until then the freeze rests on the dated amendment log alone.
  Reporting consequences agreed with SS: the paper describes one
  develop-then-evaluate cycle (Study 1 adjudication → rule revision → Study 2
  on the same questions and models; pre-revision pilots archived and
  disclosed) rather than a pre-registration, states that the prompt supplies
  gold entities, answer conventions and OMOP resolution rules so the estimate
  is the validator's marginal value for a well-briefed model, and reports a
  rule-level breakdown of findings on Study 2 SQL marking the rules touched by
  the revision.
- **2026-10-10 — Post-hoc reviewer-requested experiments (ML4H review).**
  Specified before any of these runs started; both are post-hoc relative to
  the September confirmatory runs, so every contrast below is reported as
  exploratory and the confirmatory results are not re-stated.
  - **R1 — revision-opportunity control.** New arm **A3c**: A3's trigger
    (DB error, or a non-empty FastSSV report) and A3's DB-error text, but a
    fixed neutral request ("Re-check your query: confirm that it answers the
    question correctly under OMOP CDM v5.4 conventions.") in place of the
    report. A3c therefore revises in exactly the rounds A3 does; only the
    report content is withheld. Arms A1, A3 and A3c are re-run together in
    one session (round 0 replayed from the confirmatory run via
    `--round0-from`, so all three start from the same draft), for gpt-4.1 on
    Synthea and qwen3.5-9b on MIMIC-IV and Synthea. Contrasts: A3 − A3c
    (report content over the extra chance to revise) and A3c − A1. The
    re-run A1/A3 are compared with the confirmatory A1/A3 as a
    reproducibility check. Output: `results/rebuttal/control/<endpoint>/<model>/`.
  - **R2 — full column listing.** The pre-specified secondary condition
    (`--schema full`, §2), gpt-4.1 on Synthea, arms A0, A1, A3, A3c with a
    fresh round 0 (the prompt differs). Contrasts: A3 − A1, A3 − A3c,
    A1 − A0. Output: `results/rebuttal/schema_full/synthea-remote/gpt-4.1-azure/`.
  - Validator, harness settings, models, seeds and analysis
    (`analyze_study2.py`, cluster bootstrap B = 2,000, exact McNemar) are
    unchanged from the confirmatory runs (commit 9b1b881); the harness gains
    only the A3c arm, so its checksum changes and is recorded in `run_meta`.
  - **R3 — always-re-check control (added 2026-10-10, after the R1 gpt-4.1
    result and before any A1r run).** R1 showed A3c recovering most of
    A3 − A1 for gpt-4.1, but A3c's re-check is still triggered by FastSSV.
    New arm **A1r**: A1's DB error plus the same neutral re-check request
    after *every* round, regardless of FastSSV (stops on unchanged SQL or
    after MAX_ROUNDS). Contrasts: A3c − A1r (value of FastSSV's targeting:
    which queries are sent back) and A1r − A1; also reported: queries
    revised and correct queries broken per arm. Run for gpt-4.1 on Synthea
    into the R1 output folder (same round 0); for qwen3.5-9b after its R1
    runs, if time allows. Exploratory, like R1–R2.
    *Added after the gpt-4.1 A1r results were seen:* the A3 − A1r contrast
    (full report vs blanket re-check). Reported as post-hoc.
  - **R4 — LLM-critic baseline (Reviewer 3; specified 2026-10-10 before any
    A3L run).** New arm **A3L**: as A3, but the FastSSV report is replaced
    by the report of an LLM critic. The critic is the generator's own model
    (gpt-4.1, same deployment, temperature 0, same seed) given the same
    information FastSSV has: the candidate SQL only (no question, no rows),
    the full FastSSV rule catalogue (all 157 rules: id, severity,
    description, suggested fix) and the CDM v5.4 column listing. It must
    return JSON findings (rule_id, severity, message, suggested_fix; an
    empty list when it finds nothing); unparseable output counts as no
    findings and is recorded. Findings are rendered and capped exactly as
    the FastSSV report (errors first, 15 findings / 4,000 chars) and fed
    under the same header wording minus the tool name; the trigger is A3's
    (DB error, or a non-empty critic report). Raw critic output and its
    token usage are stored per round. Contrasts: A3 − A3L, A3L − A1,
    A3L − A3c; also reported: queries flagged, revised, repaired, broken,
    extra calls and critic tokens. gpt-4.1 on Synthea only (the ~16k-token
    catalogue does not fit the local models' 16,384-token window, and the
    MIMIC data-use terms keep API models off MIMIC). Output: the R1 folder,
    so A3L shares round 0 with A1/A3/A3c/A1r. Exploratory.
- **2026-11-13 — R5: re-run on the revised validator r4, MIMIC-IV served
  from DuckDB.** Specified before any r4 run. Post hoc relative to the
  September confirmatory runs, which are neither re-stated nor replaced:
  every r4 result is reported beside them as exploratory.
  - *Why.* After Study 1's source audit the validator was revised to r4
    (85 rules; strict OMOP scope; every verdict independent of the SQL
    dialect; Study 1 ANNOTATION_PROTOCOL.md A12). The Postgres copy of
    MIMIC-IV used in September no longer exists.
  - *Endpoint `mimic-duckdb`.* The same MIMIC-IV OMOP ETL output the
    Postgres copy was loaded from (`mimic_to_omop.duckdb`, OMOP CDM 5.3.1,
    364,627 persons, vocabulary v5.0 27-AUG-25), queried in place and
    read-only on the database host, schemas `omop_gold` then `athena`,
    60 s timeout by interrupting the query. Gold re-derived with the same
    procedure and exclusions (`build_endpoint.py --endpoint mimic-duckdb`,
    `endpoint_meta_mimic_duckdb.json`): 288 usable; all 285 frozen
    questions are usable, with gold identical to September's on every
    one. The run uses the frozen 285 (`dataset/questions_mimic.csv`).
  - *What differs from September, all on this endpoint only.* The system
    prompt says "writing DuckDB SQL" instead of "writing PostgreSQL"; the
    database error text fed back in A1, A3 and A4 is DuckDB's; ids keep the
    ETL's unsigned values; the validator is r4, run with dialect `duckdb`.
    The Postgres endpoints, their prompt (sha256 prefix `c95a153db07a`)
    and every other setting are unchanged.
  - *Arms and models.* The seven §3 arms (A0, A1, A2, A3, A2e, A2E, A4),
    fresh round 0. Controls R1–R4 are not repeated. qwen3.5:9b then
    gpt-oss:20b on the server GPU (sequential), qwen3.8:27b-mlx on the Mac
    concurrently, reached over a private network. Local models only, so
    the PhysioNet terms hold: no row leaves the database host, and the
    harness refuses API models on every `mimic*` endpoint unless the
    opt-out is asserted. Synthea replications on r4 follow if time allows.
  - *Analysis.* `analyze_study2.py` unchanged. A2 − A1 and A3 − A1 are
    reported as exploratory contrasts within the r4 run. Comparison with
    the September runs is descriptive only, since validator, engine and
    prompt dialect all changed at once.
  - *Output.* `results_r4/mimic-duckdb/<model>/`, never pooled with
    `results/`. `run_meta.json` records the commit, the working-tree diff
    hash and the rule count.
- **2026-11-14 — R5, Synthea replication with gpt-4.1.** Specified before
  the run, after the R5 MIMIC results were seen; exploratory like the rest
  of R5. gpt-4.1 (Azure OpenAI, the September deployment and settings) on
  `synthea-remote` with validator r4 at dialect `postgres`; the seven §3
  arms, fresh round 0, the September question set, system prompt
  (`c95a153db07a`), caps, seed and worker count. The only change from the
  September gpt-4.1 run is the validator (85 rules instead of 157), so the
  comparison with it is a validator-only contrast on one model, still
  descriptive. Synthetic data only; no MIMIC endpoint is involved. Output
  `results_r4/synthea-remote/gpt-4.1-azure/`. The local models' Synthea
  replications are not part of this addendum.
- **2026-11-14 — R5, remaining replications on r4.** Specified before any
  of these runs, after the R5 MIMIC and before the r4 gpt-4.1 Synthea
  results were seen. Every September experiment is repeated with validator
  r4, harness settings otherwise unchanged; all exploratory. Output under
  `results_r4/`, mirroring `results/`.
  - *Synthea main runs*, seven §3 arms, fresh round 0: qwen3.5:9b and
    gpt-oss:20b (server GPU, sequential), qwen3.8:27b-mlx (Mac, local
    Ollama). On Synthea only the validator differs from September, so these
    separate the validator's effect from R5's MIMIC engine and prompt change.
  - *R1 (A1, A3, A3c, round 0 replayed with `--round0-from` from the r4 main
    run of the same model and endpoint)*: gpt-4.1 and qwen3.5:9b on Synthea,
    qwen3.5:9b on `mimic-duckdb` (local model, on the database host).
  - *R3 (A1r)* and *R4 (A3L, `--workers 2`)*: gpt-4.1 on Synthea, into the
    R1 folder. A3L's critic catalogue is the registry, so it lists r4's 85
    rules instead of 157; this is part of the validator change.
  - *R2 (`--schema full`, A0, A1, A3, A3c, fresh round 0)*: gpt-4.1 on Synthea.
  - Analysis: `analyze_study2.py` and `control_analysis.py`, unchanged in
    method; comparisons with the September runs are descriptive.
- **2026-11-15 — Reporting of the r4 runs.** Decision of the study lead,
  after all R5 runs were analysed. The paper reports the r4 results as the
  results of the final rule set and does not label them, or the R1–R4
  controls and secondary arms, "exploratory". This changes the label only.
  What was specified before which runs is unchanged and is stated in the
  paper: A2 − A1 and A3 − A1 on the frozen validator were fixed before the
  September runs and are the primary contrasts; the controls and every r4
  run were specified in the dated amendments above, each before its own
  runs and after the primary results. Where earlier entries say an analysis
  is "exploratory" or "descriptive", read that as this timing.
