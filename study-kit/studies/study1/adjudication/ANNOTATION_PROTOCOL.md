# Adjudication Study — Error-Severity Census Protocol

Instructions for adjudicating FastSSV's error-severity findings on the
Study-1 corpora. Written BEFORE labeling begins; changes after labeling
starts must be logged in the Amendment log. Counts quoted inside the amendments
(pattern totals, decoy sensitivity, per-rule tallies) are those current when the
amendment was made and are kept as written rather than back-fitted, since an
amendment records when and why a decision was taken; the sheets themselves are
built fresh from the run being adjudicated, with every label cell empty. Sole annotator and decision
authority: SS (Amendment A4 — no second rater; a second rater was reinstated for agreement and
resolution by A5, labelled every item under A9, and every disagreement was resolved by discussion — A9
resolution log; propagated verdicts were re-checked under A10). Supersedes the sampled blinded design
(Amendment A1; artifacts retained under `superseded/`).

## Design

FastSSV's two severity tiers make different kinds of claims, and this
protocol validates them differently:

- **`error`** findings assert that the query's results are wrong — a claim
  that is objectively checkable against the OMOP CDM specification or by
  execution. Every error-severity finding on both corpora is adjudicated
  (a CENSUS, not a sample — precision figures are exact, no sampling CI).
- **`warning`** findings flag patterns whose verdict depends on author
  intent (advisory observations). They carry NO precision claim in the
  paper and are reported descriptively (flag rates, per-rule propensity).
  Additionally (Amendment A2), the expert-corpus warning tier gets a
  pattern-level TRIAGE with its own label set — measuring *observation
  accuracy* (did the rule correctly observe the pattern it describes?)
  and severity calibration, never error precision. Agent-corpus warnings
  stay out of scope.

The expert corpus (HADES + DARWIN, §2.1 of `../EXPERIMENTAL_SETUP.md`) is
treated as a **presumed-correct expert reference that is adjudicated, not
assumed**. It is NOT called a gold standard: if it were assumed correct,
every flag would be a false positive by definition and adjudication would
be meaningless. E2 already surfaced plausible genuine issues in it.

## Materials

Built by `build_error_census.py` from the frozen E1/E2 raw outputs
(provenance in `census_meta.json`; row order shuffled, seed 20260823):

- `expert_error_census.csv` — one row per PATTERN: a distinct
  (rule_id, normalized-message) pair over all non-scope, non-syntactic
  error-severity findings on the expert corpus. Columns include instance
  counts (violations, templates, packages) and up to 3 example SQL
  statements from distinct packages.
- `agent_error_census.csv` — one row per error-severity FINDING on the
  agent trace corpus (entry SQL included; entries may contribute more
  than one row). Syntactic findings (`parse.*` / `meta.*`) are excluded
  on both corpora: a parse failure is self-evident and carries no
  semantic claim to adjudicate (E1's 224 error-flagged entries = 124
  with semantic errors + 100 with parse errors only).
- `expert_warning_census.csv` (A2) — one row per PATTERN over all
  non-syntactic warning findings on the expert corpus; same columns as the
  error census, `W`-prefixed pattern ids, warning-triage labels (below).
- `raw/expert_error_instances.jsonl` and `raw/expert_warning_instances.jsonl`
  (gitignored, checksummed in `census_meta.json`) — every underlying
  instance, for spot-checks and pattern splitting.

## Units and denominators (pre-declared)

- Primary precision unit: distinct (rule_id, template) pair (expert) /
  finding (agent), consistent with §4.2 template weighting.
- Pattern rows are a labeling convenience; each pattern label propagates
  to its (rule, template) pairs unless the pattern is split (below).
- Raw violation counts are reported secondarily. Both denominators are
  fixed here, before any label is assigned.

## Labels

| Label | Meaning |
|---|---|
| true_positive | The asserted problem is real; results would be wrong |
| false_positive | The assertion is incorrect for this SQL (pattern absent, or present but results are right) |
| out_of_scope | The finding is about non-CDM pipeline scratch/results objects, not an OMOP semantic claim |

`confidence`: high / low. `evidence`: REQUIRED for every verdict — an
execution outcome, a CDM v5.4 / THEMIS citation, or the specific SQL
context that decides it. `session`: batch identifier.

Decision tree, in order:

**Q1. Is the pattern the finding describes actually present in the SQL?**
No → **false_positive** (rule misread the query). Stop.

**Q2. Is the finding about the OMOP CDM itself?** If the flagged object is
a pipeline scratch/results table or column outside the CDM (the E2 scope
class the classifier missed) → **out_of_scope**. Stop.

**Q3. Would the asserted problem make THIS query's results wrong?**
Yes → **true_positive**. No → **false_positive**, and if the pattern is
real but intent-dependent (i.e. the rule should have been a warning),
record `severity_misassigned` in the evidence — the frozen validator is NOT
edited (Variant B); severity corrections happen post-freeze with
disclosure.

There is deliberately no benign/intentional tier for errors: an error
finding that is only advisorily true is a false positive of the ERROR
claim. That is the cost of claiming the error tier is objective.

## Warning triage labels (A2; extended to the agent corpus by A7)

A warning claims "this pattern merits human attention", so it is judged
against THAT claim, with four labels:

| Label | Meaning |
|---|---|
| advisory_appropriate | Pattern present; warning strength is right (deliberate idiom, handled in context, or judgment call) |
| underclaimed | Pattern present AND it makes THIS query's results wrong — the warning tier is hiding a genuine error (severity miscalibration; fixed post-freeze with disclosure, never in the frozen version) |
| false_observation | The described pattern is absent — the rule misread the query |
| out_of_scope | The observation concerns non-CDM pipeline objects |

Same `confidence` / `evidence` / `session` columns and the same
homogeneity guard as the error census. Pace: ~5 min per pattern.

## Procedure

1. **Homogeneity guard:** for any expert pattern with more than 10
   instances, inspect at least 3 instances from different packages
   (`raw/expert_error_instances.jsonl`) before labeling. If instances
   would receive different labels, SPLIT the pattern and label at the
   (rule, template) level; record the split in the evidence.
2. **Execution evidence** where the claim is executable: run against the
   read-only Eunomia GiBleed duckdb (schema-qualify as needed) and record
   the outcome (cast error, empty result, row-count change vs corrected
   query). Execution outcomes outrank reading.
3. **Never consult FastSSV's implementation or docs to decide a label** —
   judge the SQL against OMOP knowledge. The CDM spec, THEMIS conventions,
   and vocabulary documentation are allowed and encouraged. Package source
   context (the surrounding script) is allowed for Q3.
4. **Pace:** ~10 min per expert pattern (including spot-checks), ~2 min
   per agent finding. Batches with breaks; record the session column.
5. **Second rater:** ~~the supervisor independently labels ALL expert
   patterns and a random 20% of agent findings (seed 20260823); Cohen's κ
   on the overlap~~ — WITHDRAWN by Amendment A4: there is no second rater.
   Any label overturned after a post-label check retains the original
   label in the released sheets (as done for U-161).

## Analysis

- Precision (per rule, per category, per corpus) = true_positive /
  (true_positive + false_positive) over in-scope findings, at the primary
  unit. Census ⇒ exact; no bootstrap.
- Warning triage (A2): observation accuracy = (advisory_appropriate +
  underclaimed) / all in-scope warning patterns (weighted and unweighted
  by instance count); underclaimed share reported as severity
  calibration. NEVER combined with, or presented as, error precision.
- out_of_scope share reported separately (extends E2's scope-class
  accounting); excluded from the precision denominator.
- All headline figures in the paper are split by severity tier so warning
  counts are never presented as validated errors.

## Recorded limitations

- Miss-rate evidence is the A3 execution screen and the A3(ii) blinded sample
  (this run: 31.0% [24.7–37.9%] as labelled by the primary annotator, 7.0%
  [3.9–11.5%] at consensus after A9 resolution, both at 90% measured
  sensitivity), alongside E3's seeded mutations. No ecological estimate exists for the expert corpus beyond
  the A8-eligible population.
- The primary annotator is the tool's author and unblinded to the flags;
  mitigations are the mandatory evidence field, execution grounding, the
  sealed positive controls in the blinded sample (18/20), and the released
  per-verdict evidence that lets readers re-adjudicate; there is NO
  independent second rater (A4). Superseded by A5 and A9: one additional rater
  labelled every item; agreement and the resolution of disagreements are
  reported under A9.
- Warnings are unvalidated by design; the paper states this explicitly.

## Amendment log

- **A1 (2026-08-23).** Superseded the original blinded 460-item sampled
  design (160 flagged / 300 unflagged, single annotator, Tier-1 execution
  pre-screen) with this census design, BEFORE any item was labeled.
  Rationale: error-severity findings are few enough to adjudicate
  exhaustively on both corpora (no sampling error); the warning tier is
  redefined as intent-dependent advisory with no precision claim; Tier-1
  execution verification (0/80 auto-resolved due to environment-dependent
  failures) is folded into per-verdict evidence instead of a separate
  tier. Artifacts retained under `superseded/`.
- **A1 sign-off (2026-08-23).** Design approved by the supervisor (their only
  input to the study; see A4).
  Labeling begins after the Study-1 freeze (commit + tag), with the
  census worksheets rebuilt once on the clean tagged tree so
  `census_meta.json` records the frozen version.
- **A2 (2026-08-24, before any labeling).** Added a pattern-level triage
  of the expert-corpus warning tier (75 patterns over 27,724 warnings at
  time of writing; 5 patterns carry 95% of volume), with a
  warning-specific label set measuring observation accuracy and severity
  calibration — not precision. Rationale: the flag volume on both corpora
  is warning-dominated; leaving the tier entirely unexamined invites the
  "validated 2%, reported 87%" objection. Agent-corpus warnings remain
  out of scope. Sign-off: SS, 2026-08-24 (A4).
- **A3 (2026-08-24, before any unflagged item was examined).** Scoped
  miss-rate estimation, reviving a bounded Part 2:
  (i) **Execution screen** — every agent entry with ZERO error-severity
  findings (including parse) is executed read-only against Eunomia GiBleed
  (schema prefixes normalized). A binder/catalog error referencing an
  object absent from CDM v5.4 in a query FastSSV passed clean is a
  candidate MISS; hits are triaged (CDM 5.3-vs-5.4 environment gaps and
  multi-dialect artifacts are not misses) and confirmed misses are
  reported with counts.
  (ii) **Blinded sample** — n = 200 unflagged items (stratified: 100 agent
  entries with zero findings; 100 expert templates with zero findings,
  template-weighted per §4.2), drawn with seed 20260823, labeled blinded
  per the original Part-2 checklist. Estimator pre-specified: if k = 0
  errors found, report the rule-of-three 95% upper bound (3/n = 1.5%);
  if k > 0, exact binomial CI. Free-text descriptions feed the error-type
  taxonomy; Good–Turing singleton estimate over discovered error TYPES
  (census + sample) reported as taxonomy-completeness.
  Sign-off: SS, 2026-08-24 (A4).
- **A3 addendum (2026-08-24, before any label).** Positive controls: 20
  decoy items with KNOWN errors embedded into the blinded sheet (12 E3
  mutants — 5 join_key_break, 5 concept_swap, 2 vocab_insert — labeled
  with their source package; 8 agent entries with adjudicated schema true
  positives, excluding items discussed individually during the census).
  The sheet is renumbered with opaque sequential ids (U-001…U-220,
  decoy seed 20260824); the mapping and expected errors are SEALED in
  `raw/blind_sample_decoy_key.json` (sha256 in `blind_sample_meta.json`)
  and must not be opened until analysis. Scoring: decoys measure annotator
  detection sensitivity (caught/20, with binomial CI) and are EXCLUDED
  from the miss-rate estimate; the miss-rate bound is reported both raw
  and sensitivity-adjusted (bound ÷ point sensitivity). Rationale: removes
  the "every item is known-passed" bias and converts the perfect-detection
  assumption of the rule-of-three into a measured parameter. Limits noted:
  20 controls give a coarse sensitivity CI; sensitivity is measured on
  KNOWN error families only.
- **A3(ii) analysis log (2026-08-30).** All 220 rows were labelled before the
  decoy key was opened. Controls: 18/20 caught (both misses `vocab_insert`
  mutants, i.e. a prepended write to a vocabulary table rather than a logic
  error; 18/18 on the semantic control classes), sensitivity 90.0%
  [68.3–98.8%]. Marked items: 62/200 — miss rate 31.0% [24.7–37.9%], 34.4%
  sensitivity-adjusted; agent 22/100, expert 40/100. The expert figure is over
  the A8-eligible population (statements capable of carrying a semantic
  defect), not over all clean expert statements, and must be reported as such.
  Every marked item carries a free-text description. Those 62 descriptions were
  coded into error types by `code_blind_error_types.py`, which keys on the
  primary (earliest-stated) defect and maps each item either to an existing
  `rule_id`, where a rule already targets that defect, or to a new slug where
  none does; `raw/blind_sample_error_types_audit.csv` pairs every verdict with
  the text it came from so the coding is reviewable. The coding is an analysis
  step performed on the annotator's descriptions, not a further judgement of the
  queries. Result: 21 types, of which **18 are covered by no rule**, accounting
  for 56 of the 62 misses. Good-Turing over census plus sample types: 30 types
  over 201 true-positive instances, 14 singletons, P(unseen type) = 0.070
  (against 0.036 from census types alone, which understated it because the
  sample's own discoveries are the singleton-rich ones).
  Scorer: `score_blind_sample.py`.
- **A4 (2026-08-24, after all labeling).** The supervisor's participation
  is limited to the A1 design approval; the planned independent second
  rating (Procedure step 5) and the A2/A3 sign-offs pass to the primary
  annotator, who is the sole decision authority for this study. No
  inter-rater κ will be reported. Consequences: (i) the paper states
  plainly that all labels come from one annotator who is also the tool's
  author; (ii) reliability evidence is the blinded sample's sealed
  positive controls (18/20 on this run), the mandatory per-verdict evidence column, the
  execution grounding, and the full release of the sheets for
  re-adjudication; (iii) an intra-rater test–retest (blind re-labeling of
  a seeded 20% subset after a washout) is the recommended substitute if
  time allows — declined 2026-08-24 (SS). Assistance disclosure (restated for
  this run, 2026-08-30): across every sheet — the four censuses and the A3(ii)
  blinded sample — the verdicts and the written justifications are the
  annotator's own; supporting per-item evidence (execution traces, CDM column
  lookups) was compiled programmatically. Every "pending supervisor" reference
  in RESULTS.md is updated accordingly.
- **A5 (2026-08-25, before the second rater starts).** One or more additional raters
  (independent of the tool's development) becomes available; Procedure
  step 5 is REINSTATED with the second rater in place of the supervisor:
  all 11 expert error patterns, all 60 expert warning patterns, a seeded
  20% of agent error findings (13 of 64, seed 20260823) and a seeded 20% of the
  blinded sample (44 of 220, decoys included, key still sealed); the 52 agent
  warning patterns of A7 are added to the primary sheets only. Counts are this
  run's; the design is unchanged. Tooling:
  `second_rater/build_tasks.py` strips every primary label, evidence, note
  and session before a rater sees an item; `second_rater/annotate_app.py`
  (Streamlit; several raters may work in parallel on one server or on
  their own machines) identifies each rater by the name they type
  (lower-cased first name; a returning rater reloads their own file by
  typing the same name); raters are never shown each other's names,
  existence, or work,
  records label, confidence, optional evidence and notes per
  item (evidence was mandatory for the primary annotator; optional for
  additional raters to keep the task light — disclosed) to
  `second_rater/labels/<rater>_<task>.csv` (atomic, locked writes) and
  keeps an append-only timestamped history of every save, including
  overwrites, in `second_rater/history/<rater>.jsonl`;
  `second_rater/compute_kappa.py` reports raw agreement and Cohen's κ per
  rater against the primary, pairwise κ between raters, and the
  disagreement list. The second
  rater judges against OMOP knowledge with the same decision rules, with no
  access to the primary sheets, RESULTS.md, or the validator's
  implementation. Disagreements are resolved by discussion; both original
  labels are retained and released. A4's "no inter-rater κ" statement is
  superseded for the overlapping items; the primary labels remain the
  labels of record unless changed at resolution (logged).
- **A5 addendum (2026-08-25, before any second-rater label).** The 43
  `joins.person_id_join_validation` patterns in the expert error census are
  one finding kind split by unquoted object names in the message (a
  masking artifact of `build_error_census.py`; all 43 labeled
  false_positive by the primary annotator). For the second rater they are
  merged into a single family item (`P-FAM-person_id_join`, examples from
  three packages; members listed in `tasks/expert_errors_families.json`),
  so the expert-error task has 40 items. κ is reported at the family level
  (40 items; the honest unit of judgment) and at the pattern level with
  the family verdict expanded to its 43 members (disclosed). The
  pre-declared analysis units are unaffected; RESULTS.md now labels the
  pattern-count view as keying-dependent and reports both 82/0.075 and
  40/0.158.
- **A6 (2026-08-26, before any label on this run's sheets).** The annotation
  unit is the finding *kind*, not the message string. Two keying artifacts were
  splitting one finding into many items: (i) on the expert sheets
  `pattern_key` masked only quoted fragments and numbers, leaving object names
  in the prose, so `observation_period joined to measurement without date
  overlap constraint` and the same sentence with `drug_exposure` were separate
  patterns (6 patterns for that rule; 15 for
  `concept_standardization.concept_literal_without_hierarchy`, each with
  n_violations = 1); (ii) the agent sheet had one row per finding, so the
  identical claim `Column 'invalid_reason' does not exist in table
  'concept_ancestor'` appeared 37 times. `pattern_key` now masks CDM column and
  table names and comma lists as well, and the agent sheet is grouped by (rule,
  exact message). Effect: expert warnings 89 → 60 patterns, agent 162 findings
  → 64 items, expert errors unchanged at 11; 262 → 135 items to judge, with no
  finding dropped. The agent message is deliberately *not* masked — `Column
  'state' does not exist in table 'person'` is a different factual claim from
  the concept_ancestor one and needs its own verification. Each item carries up
  to three member queries (packages for expert items, entries for agent items):
  the verdict is given on the first and the others are there to confirm it
  carries over; where it does not, the annotator labels the majority and writes
  `split: …` in the notes, as under A5. Membership is recorded
  (`raw/agent_error_members.json`, `raw/expert_*_instances.jsonl`) so a verdict
  expands back to per-finding and per-statement counts, and the analysis
  denominators of §"Units and denominators" are unchanged — only the unit of
  *judgment* is coarser, which is disclosed wherever pattern counts are
  reported. This supersedes A5's bespoke `person_id_join_validation` merge: the
  general keying now covers it, and that rule yields a single pattern on this
  run.

- **A7 — agent warning census (2026-08-30, after the error censuses were
  adjudicated).** The three original censuses cover every error-tier finding
  plus the expert warning tier. They leave the agent corpus's warning tier —
  15,519 findings on 10,352 of the 11,654 entries, and therefore almost all of
  the headline flag rate — unadjudicated, resting the study's most visible
  number on its least examined evidence. `agent_warning_census.csv` enumerates
  all 52 (rule, masked-message) patterns covering those findings, built by
  `build_error_census.py --agent-warnings`. Grouping is by masked pattern rather
  than exact message (916 distinct messages collapse to 52); each row carries a
  concrete example message and up to three member queries, and
  `raw/agent_warning_members.json` records membership so a verdict expands back
  to per-finding counts. Labels, unit and analysis follow the existing warning
  tier (§"Warning triage labels", which A7 extends from the expert corpus to
  both): the pattern is the unit, observation accuracy is reported unweighted
  and weighted by finding count, and it is never presented as precision. The
  sheet is generated independently of the labelled error sheets, which the
  builder refuses to overwrite, so no existing verdict is touched.

- **A8 — blinded-sample eligibility and representative choice (2026-08-30, before
  any blinded labelling).** The A3(ii) draw as originally specified took, per
  clean expert template, the first instance encountered. On this corpus that
  systematically selected trivial dbplyr runtime fragments: 80% of the expert
  half was <=80 characters, 51% contained neither a JOIN nor a WHERE, and only
  7% contained a JOIN. Two consequences, both discovered on inspection of the
  drawn sheet and neither acceptable. First, such a statement cannot host the
  semantic defects the validator targets — a wrong join key or a
  source-vs-standard mix-up has nowhere to live in `SELECT COUNT(*) FROM
  person` — so the expert half would have returned a near-zero miss rate by
  construction rather than by the validator being right. Second, it broke the
  blind: the mutant decoys had median length 782 characters against 52 for the
  expert non-decoys, a cue an annotator could learn and which would inflate
  measured sensitivity.

  The expert half is therefore drawn from clean templates that **could host a
  semantic defect** — pre-declared as referencing >=2 distinct CDM tables or
  constraining a `*_concept_id` — and represented by the **longest** rather than
  the first instance of each template. Pool 5,662 -> 471 eligible templates.
  After the change the expert non-decoys have median length 654 against the
  decoys' 782, 84% contain a JOIN, none are <=80 characters, and 46% of all
  non-decoys exceed the decoy median, so length no longer identifies a control.
  The agent half is untouched and was already balanced (decoy median 686 vs 684).

  The estimand changes accordingly and must be reported as such: the miss rate
  is over clean expert statements *capable of carrying a semantic defect*, not
  over all clean statements. No labelling had begun when this was made.

- **A9 — second rater on every item, and resolution (2026-10-08, after the
  second rater's labels, before any resolution).** One additional rater
  labelled 2026-10-06 to 2026-10-08 under A5's procedure (task files stripped of
  every primary label; evidence optional, as A5 disclosed), but labelled every
  item of all five sheets rather than only A5's pre-specified subsets: 11 expert
  error patterns, 64 agent error items, 60 expert and 52 agent warning
  patterns, and all 220 blinded items with the decoy key still sealed. Agreement
  is reported on the A5 subsets first and on the full overlap second, so the
  extra coverage never replaces the pre-specified figure
  (`second_rater/compute_kappa.py`). Every disagreement on the error censuses and
  the blinded sample goes to `second_rater/resolution/<rater>_disagreements.csv`
  (`build_resolution_sheet.py`), which carries the SQL and both labels and
  evidence; this run: 3 expert error patterns, 6 agent error items and 61
  blinded items. Blinded decoys are excluded, because the key already fixes
  their truth and a miss on one is a sensitivity measurement. Resolution is by
  discussion, as A5 specifies: the meeting fills `resolved_label` and
  `resolution_note`, the sheet is the resolution log, and both raters' original
  label files stay unmodified and released. Warning-tier disagreements are not
  resolved in this round; their agreement is reported as computed.
  `second_rater/compare_estimates.py` reports every headline estimate under
  the primary labels, the second rater's labels alone, and the primary labels
  with resolutions applied, marking the last as provisional while any
  disagreement is open. The primary labels stay the labels of record for every
  item not changed at resolution.

- **A9 resolution log (2026-10-11, after all second-rater labels and the A10
  re-check).** All 73 disagreements — 3 expert error patterns, 6 agent error
  items, 3 A10 units and 61 blinded items — were resolved by discussion between
  the two raters in one session; every row of
  `second_rater/resolution/niko_disagreements.csv` carries the agreed label and
  its reason. Direction: 53 to the second rater's label, 20 to the primary's.
  Error censuses: P006 true → false positive (the unlinked
  visit_detail/visit_occurrence rows are discarded by `rn = 1` before they can
  affect the result); P009, P011 and the A10 units U04–U06 stay false positive
  (a CASE-aliased `standard_concept` shadows the CDM column); A020 and A048
  out_of_scope → true positive; A024, A038, A055 and A059 unchanged. Blinded
  sample: of the primary's 61 disputed "yes" labels, 49 were withdrawn and 10
  upheld; one primary "no" became "yes" (U-197, agreeing with the second rater
  and with the primary's own evidence text) and one second-rater "yes" was
  withdrawn. Reasons for the 50 withdrawals, from the notes: a CDM convention
  rules the claimed mechanism out (20 — a person's OBSERVATION_PERIOD records do
  not overlap, so an in-observation join cannot fan out; a missing unit is
  stored as concept 0), the any-pair "followed by" join is a defensible literal
  reading of the question (11), the claim was refuted by executing the query on
  Postgres 16 (9), the flagged function is correct pre-translation SqlRender
  source (6), and the package's runtime SQL or analysis header disproved the
  premise (4). Consensus figures (`second_rater/compare_estimates.py --rater
  niko`; `score_blind_sample.py --resolved niko`): expert error-tier precision
  18/25 = 72.0% [50.6–87.9%] (schema 8/8, other rules 10/17), agent 155/163 =
  95.1% [90.6–97.9%] (schema 145/145, other rules 10/18); blinded miss rate
  14/200 = 7.0% [3.9–11.5%], 7.8% sensitivity-adjusted — agent 11/100, expert
  3/100 over the A8-eligible population; decoy sensitivity unchanged at 18/20
  because decoys are not on the resolution sheet. `code_blind_error_types.py
  --resolved niko` codes the 14 consensus misses, taking the text from the
  resolution note where an item went through resolution (the note states which
  claim survived; the original description may lead with one that did not):
  11 types, of which 9 are covered by no rule and account for 12 misses
  (GROUP BY on the raw column with COALESCE in the projection 3; wrong concept
  id for the stated intent 2; one each of concept code used as concept id,
  vocabulary filter on the wrong alias, analysis_id collision, rows counted
  instead of persons, age anchored to the wrong date, any-pair sequencing,
  unbounded signed interval), plus 2 recall gaps of existing rules
  (`anti_patterns.concept_name_lookup`, `temporal.date_diff_interval_comparison`).
  Good–Turing over consensus census and sample types: 20 types over 91
  true-positive instances, 12 singletons, P(unseen type) = 0.132 (0.070 as
  labelled: resolution removed many repeated instances and the A10 split removed
  63 schema instances, but few types). The two families the as-labelled analysis
  called dominant — observation-period fan-out and any-pair sequencing — are
  precisely the ones withdrawn, so the as-labelled "what the misses are"
  narrative does not survive resolution and must not be reused. The consensus
  figures are the figures of record for publication; the as-labelled figures
  remain in RESULTS.md as the primary annotator's run, and both raters' original
  label files are released unmodified.

- **A10 — within-group re-check and schema split (2026-10-11, after A9's labels,
  before resolution).** Prompted by a peer-review comment on label propagation
  (§Procedure: a verdict is given on up to three inspected examples and carried
  to the rest of the kind). Three steps, none touching a recorded label.
  (i) `recheck_schema.py` re-derives every error-tier
  `data_quality.schema_validation` claim — each expert instance and each agent
  member finding, 71 + 145 — against the official OHDSI CDM v5.4 field
  specification (`raw/OMOP_CDMv5.4_Field_Level.csv`, sha256 1b727775…,
  independent of FastSSV's own schema module) and records the schema qualifier
  on the flagged table (`raw/schema_recheck.csv`). Every claim holds; 63 expert
  findings carry a `results.` qualifier. (ii) The homogeneity guard failed on
  the largest expert pattern, P002 (schema_validation, 63 units / 71 instances):
  one of its inspected examples queried CohortGenerator's
  `results.cohort_definition`, a package-written table that shares the CDM
  table's name but not its columns, yet the pattern took the verdict of the CDM
  example instead of being split. `second_rater/build_unit_review.py` splits it
  by flagged table into P002a (`cohort_definition`, 55 units / 63 instances, one
  package) and P002b (`concept`, 8 units, CDM v4 columns absent from v5.4),
  each with up to three examples from distinct templates. (iii) The 8 expert
  units of context-sensitive rules whose verdict was propagated (U01–U08; all
  18 agent non-schema findings had been inspected individually) become one item
  each. Both raters labelled the 10 items independently in `annotate_app.py`
  (task `expert_units`, same decision tree; `labels/<rater>_expert_units.csv`;
  `tasks/expert_units_map.json` maps each unit to its pattern and template).
  Unit labels override the pattern label in `compare_estimates.py` and in
  `score_blind_sample.py --resolved`. Result: both raters independently
  labelled P002a out_of_scope (the claim is true of the CDM table, but the query
  is correct for the non-CDM table it reads) and P002b true_positive; the
  primary confirmed all 8 propagated verdicts, the second rater 5, with U04–U06
  going to resolution where the P009 precedent settled them as false positive;
  agreement 7/10. Effect: expert error-tier precision 92.5% (74/80) as labelled
  → 76.0% (19/25) under the primary's labels, 91.3% (21/23) under the second
  rater's, 72.0% (18/25) at consensus (A9 log); the 55 out-of-scope units leave
  the denominator. Agent precision, schema precision (100% in both corpora) and
  Study 2 are unaffected. Limitation recorded: the validator resolves tables by
  name, so a non-CDM table sharing a CDM name can draw error-tier findings on
  correct code; a fix recognising OHDSI results-table layouts belongs to the
  next release, and the evaluated version stays frozen.

- **A11 — one warning item resolved, and three scope decisions for the revised
  validator (2026-11-11, before the revised-validator re-run).** Four decisions
  by the primary rater, recorded before any result of the revised validator
  exists.
  (i) **AW047 resolved.** `domain_specific.person_birth_field_validation`,
  "year_of_birth = N is above maximum value M", 167 findings on 167 entries.
  The primary rater had labelled it `underclaimed` ("no person record can
  match, so the query returns 0 regardless of data"); the second rater,
  independently, `advisory_appropriate` (2026-10-08). A9 left warning-tier
  disagreements unresolved. This one is resolved because the primary's evidence
  rested on an assumption that was never checked: that birth years are
  calendar-true. All 167 entries answer the question "Number of patients born
  in year YYYY" (YYYY from 2077 to 2126) with exactly that filter, so the SQL
  is faithful to the request, and birth years in that range are what a
  date-shifted database holds (MIMIC-IV shifts dates into 2100–2200). The
  primary rater withdraws `underclaimed`; the resolved label is
  `advisory_appropriate`, the second rater's independent label. It is recorded
  as a resolution row (`second_rater/resolution/niko_disagreements.csv`, task
  `agent_warnings`); the census sheet and both raters' label files are
  unmodified, and agreement statistics are still computed on the original
  labels. `compute_precision.py` and the two figure scripts that read warning
  labels now use the resolved label for a warning item settled at resolution.
  Effect on the frozen-run figures: agent `underclaimed` patterns 6/52 → 5/52,
  entries they cover 1,538 (13.2%) → 1,371 (11.8%); observation accuracy
  (30/52, 26.5% weighted), the defensible flag rate (28.7%), the error tier and
  Study 2 are unchanged. Limitation recorded: the corpus does not record which
  database each trace ran against, so the resolution rests on the questions
  and the SQL, not on re-execution. Every other warning-tier disagreement
  stays unresolved, as in A9.
  (ii) **A027 under the revised validator.** A027
  (`anti_patterns.type_concept_id_misuse`, agent entry 2153, a filter
  `condition_type_concept_id = 38000280`) keeps its frozen label
  `true_positive` from both raters. The frozen rule raised its ERROR from
  hand-coded id ranges that also rejected valid Type Concepts; the revised
  rule checks the full Type Concept list and reports this query as a WARNING
  (38000280 is an Observation Type concept used on a condition table). The
  downgrade is accepted. In the revised run A027 counts as an adjudicated true
  positive that the error tier no longer reports, and is reported as such; the
  new warning is labelled under the warning procedure.
  (iii) **Non-CDM results tables.** The revised validator still reports tables
  outside the CDM (Circe and other pipeline results tables) as
  `data_quality.schema_validation` errors. This is kept. Such findings stay
  `out_of_scope` under §Labels Q2 and outside the precision denominator, as in
  the frozen run.
  (iv) **Three true-positive instances no longer reported.** The revised
  validator resolves an unqualified column outward through enclosing queries,
  as PostgreSQL does, and stays silent when an enclosing query reads a table
  whose columns it cannot know. Three expert instances adjudicated true
  positive under P002 (FeatureExtraction results 181, 184 and 187: the CDM v4
  column `concept_class`, unqualified, in a subquery whose outer query reads a
  temporary table) are therefore no longer flagged. The loss is accepted in
  exchange for removing the correlated-column false positive; the three count
  as error-tier misses of the revised validator and are not relabelled.
- **A12 — revised rule set r4 and its scope (2026-11-13).** Decisions by the
  primary rater, recorded after the r4 run (`results_r4/`) and before any r4
  item is labelled.
  (i) **What changed.** All 119 rules of the A11 revision were audited for
  fidelity to their published source, generalisation and usefulness, then
  rewritten, merged or retired, giving r2 (fastSSV commit `7272952`, 92
  rules; run `results_r2/`, kept as a record). A post hoc check of r2 on
  Study 2's first-round SQL (`studies/study2/heldout_validator_r2/`) found
  every r2 ERROR to be a real failure, and missed execution failures. An
  attempt to close those gaps with checks of general SQL validity (r3, run
  `results_r3/`) was discarded unused when the scope below was fixed. The
  scope of FastSSV is OMOP compliance: a finding must rest on what the OMOP
  CDM defines (tables, columns, column types, vocabulary values, OHDSI
  conventions); whether SQL is valid on a given engine is left to the engine.
  Applying it gave r4: seven rules that need no OMOP knowledge were retired
  (`having_without_group_by`, `null_comparison_operator`,
  `limit_without_order_by`, `comma_separated_cross_join`,
  `left_join_then_where_on_right_table`, `date_diff_interval_comparison`,
  `non_standard_date_literal_format`), and every verdict was made
  independent of the SQL dialect, which is now used only to parse. r4 has 85
  rules, 34 at ERROR class severity and 51 at WARNING. Every rule cites the
  sources it is derived from and carries examples checked by the test suite,
  which also checks that each rule's examples give identical findings on
  PostgreSQL, DuckDB and SQL Server. `studies/study1/rule_id_map_r4.json`
  maps each frozen or A11 rule id to its r4 id (82 entries; 41 retired
  without a successor).
  (ii) **Severity policy.** ERROR means the SQL deviates from what the CDM
  defines (a table or column it does not define, a value outside a value set
  the CDM or vocabulary defines, including its case, a comparison with a
  type other than the column's CDM type, a key relationship the CDM does not
  define), or is certain to return wrong rows on any conformant CDM. The
  verdict is the same on every dialect. Anything that depends on data or
  intent is a WARNING. Two ERRORs are declared policy: a write to a CDM or
  vocabulary table, and a table that is neither in the CDM v5.4
  specification nor defined in the same input (closed schema). This replaces
  the frozen run's reading of ERROR as certain failure. For §Labels Q3, a
  CDM deviation whose effect depends on the engine (a case-only vocabulary
  mismatch under a case-insensitive collation) is `true_positive` when the
  deviation is present, and the evidence says so; no r4 item depends on this.
  (iii) **A11(iii) stands.** Findings on tables outside the CDM stay
  `out_of_scope` under §Labels Q2 and outside the precision denominator.
  (iv) **Carrying labels over.** An r4 finding inherits the adjudicated label
  of the frozen item with the same translated rule id and the same unit
  (agent: entry; expert: template), provided it describes the same defect.
  The r4 error-tier findings with no counterpart, 16 agent and 2 expert
  units (`r2_new_error_items.csv`, written by `r2_label_carryover.py`), are
  labelled by both raters under §Procedure, with the CDM specification entry
  as evidence, before r4 precision is computed.
  (v) **Error-tier true positives r4 no longer reports.** Agent corpus 7:
  six from `temporal.date_diff_interval_comparison`, retired as out of scope
  under (i), and A027 (accepted under A11). Expert corpus 65: 58 P002
  instances (`cohort_definition` columns, now WARNINGs because the results
  schema is configuration-dependent), 3 `cost_event_id` (WARNING), 1
  `visit_detail` reference rule finding, 1 retired NULL comparison and 2
  retired percentile findings. They are accepted as error-tier misses of r4
  and reported; their labels are not changed.
  (vi) **E3.** The `limit_no_order` mutator targets a defect r4 places out
  of scope, so its recall is reported as not applicable for r4. The
  pre-declared per-category recall is reported unchanged, with detection by
  any rule beside it, since several mutations are now caught by a rule of a
  different category. The clean-template pool depends on each run's E2
  output, so eligible counts differ between runs.
  (vii) **In-sample caveat.** Rules were derived from their sources, not from
  either corpus, but both corpora were re-run during the revision to check
  its effect, and the frozen run's adjudicated false positives prompted some
  of the fixes. The r4 results on Study 1 are therefore in-sample. The frozen
  run stays the primary, pre-declared result; r4 is reported beside it as the
  revised validator's behaviour, never in its place. None of r4's changes was
  derived from Study 2 SQL, so its Study 2 check
  (`studies/study2/heldout_validator_r4/`) is reported as post hoc evidence of
  ERROR precision.
- **A13 — the r4 items were labelled by the primary rater only (2026-11-15).**
  Deviation from A12(iv), recorded after the primary rater's labels and
  before r4 precision was computed. The second rater was not available before
  submission, so the 18 r4 error-tier units with no frozen counterpart (16
  agent, 2 expert; sheet `r4_new_items_labelling.csv`, item ids R4-A01 to
  R4-A16, R4-E01, R4-E02, built from `r2_new_error_items.csv`) carry one
  rater's label, not a consensus label. The primary rater labelled them on
  2026-11-15 in the annotation app (task `r4_errors`), with the CDM v5.4
  specification entry shown as evidence; labels in
  `second_rater/labels/shihao_r4_errors.csv`, keystroke history in
  `second_rater/history/shihao_r4_errors.jsonl`. All 18 are `true_positive`
  (17 `data_quality.schema_validation`, 1
  `concept_standardization.domain_vocabulary_validation`). r4 error-tier
  precision is therefore reported as 125 units with an inherited adjudicated
  label plus 16 single-rater units (agent) and 9 plus 2 (expert), and is marked as such
  wherever it appears; no agreement statistic is available for the 18. The
  primary rater is the tool's author, and the r4 results are in-sample
  (A12(vii)), so this figure is weaker evidence than the frozen run's
  consensus precision. The packaged task (`second_rater/tasks/r4_errors.csv`)
  stays in the kit so a second rating can be added later.
- **A14 — reporting of the r4 results (2026-11-15).** Decision of the primary
  rater, after A13. The paper reports the r4 results as the results of the
  final rule set, beside the frozen run's, and no longer describes them as
  "secondary" or "exploratory"; this supersedes the wording of A12(vii) that
  r4 is reported "never in its place". The facts A12(vii) and A13 record are
  unchanged and are stated in the paper: the revision drew on Study 1's
  adjudication, so the r4 results on Study 1 are in-sample, and 18 of the
  152 r4 error-tier units carry one rater's label.
- **A15 — E3 re-scored on findings the mutation adds (2026-11-15).** Correction
  to A12(vi), found while checking the manuscript. `run_e3.py` validates each
  mutant on its own, and its `any_flag` was reported under A12(vi) as
  "detection by any rule". That reading is wrong: a template is clean in its
  file context, but validated alone it often draws findings of its own (a
  temporary table defined earlier in the file), so `any_flag` is set for most
  mutants whatever the mutation. `e3_new_findings.py` validates the original
  statement and the mutant the same way and counts only findings the mutant
  has and the original does not; it also separates mutants that name a column
  their table lacks from those that remain valid against the CDM. Mutants were
  never executed, so "every mutant binds and executes" does not hold: 53 of
  the 172 frozen concept swaps and 157 of the 262 join-key breaks name a
  missing column. The pre-declared category recall is unchanged. Corrected
  figures (frozen / r4): concept swaps with any new finding 65.1% / 42.1%;
  of swaps that remain valid, 59 of 119 / 36 of 677 flagged; join-key breaks
  with any new finding 100% / 52.6%; of those that remain valid, 105 of 105 /
  102 of 507 flagged. The statement in A12(vi) that several mutations "are
  now caught by a rule of a different category" is withdrawn: seeded-defect
  detection fell with r4.
