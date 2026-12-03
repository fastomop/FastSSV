# Study 1 — Does FastSSV flag real errors, and does it stay quiet on correct SQL?

Self-contained reproduction kit: corpora, runners, analysis plan and the
adjudication tooling that turns machine findings into human verdicts. Nothing
outside this folder is needed except the `fastssv` package itself.

**Read [PROTOCOL.md](PROTOCOL.md) first** — it is the pre-specified analysis
plan, and every number produced here is defined there. [corpus/CORPUS.md](corpus/CORPUS.md)
documents where the SQL comes from.

## What the five experiments do

| | Question | Corpus | Output |
|---|---|---|---|
| **E1** | How often does the validator flag AI-generated OMOP SQL, and with which rules? | agent (11,654 entries) | `results/E1_headline_ai_corpus/` |
| **E2** | How often does it flag SQL written by OHDSI experts — the specificity side? | expert (35 packages, 50,963 statements) | `results/E2_expert_specificity/` |
| **E3** | When a known error is seeded into clean expert SQL, does the validator catch it? | mutation (built from E2) | `results/E3_mutation_benchmark/` |
| **E4** | Would a generic SQL linter (sqlfluff) or the syntactic rules alone do the same job? | mutation + expert sample | `results/E4_baselines_ablation/` |
| **E5** | Do expert and AI corpora actually differ in semantic flag rate, controlling for package? | E1 + E2 outputs | `results/E5_discriminative_validity/` |

E1 and E2 run the validator; E3 depends on E2's raw output; E4 and E5 are
analyses of what E1–E3 produced. `run_all.sh` runs them in that order.

## Re-creating the study

```sh
uv sync --frozen --extra dev            # from the repository root
bash studies/study1/run_all.sh          # ~25 min; writes studies/study1/results/
```

Each runner also works alone (`uv run --frozen --no-sync python studies/study1/run_e1.py --limit 100`
for a smoke test). To write elsewhere — comparing two validator versions, say —
set `FASTSSV_RESULTS_ROOT`:

```sh
FASTSSV_RESULTS_ROOT=/tmp/run_b bash studies/study1/run_all.sh
uv run --frozen --no-sync python studies/study1/compare_revision.py studies/study1/results /tmp/run_b
```

E4 additionally needs `sqlfluff` (pinned inside the runner) and E5 needs
`Rscript` with `lme4`; both say so and skip rather than fail if absent.

Every run writes `run_meta.json`: commit, dirty flag, `src/` diff checksum when
dirty, rule count, `fastssv`/`sqlglot`/Python versions, command line, and input
checksums. Re-running never overwrites silently — results carry their own
provenance, and a superseded run is kept, not replaced (PROTOCOL.md §1).

## Adjudication — [adjudication/](adjudication/)

A flag is not an error until a human says so. `adjudication/` holds that
pipeline; [ANNOTATION_PROTOCOL.md](adjudication/ANNOTATION_PROTOCOL.md) is its
plan, including the amendments (A1–A10) made while it ran.

```sh
uv run --frozen --no-sync python studies/study1/adjudication/build_error_census.py
```

builds three worksheets from the E1/E2 raw output: expert error patterns,
expert warning patterns, and agent-corpus error findings — each grouped into
finding *kinds* (one rule, one message shape) carrying ≤ 3 example queries, so
the same claim is judged once rather than once per occurrence. Every label cell
starts empty — no verdict is ever carried in from another run, so each set of results
is adjudicated on its own evidence. The annotator fills in `label` /
`confidence` / `evidence`; the builder refuses to overwrite a sheet that
already has labels.

Order matters: the census is adjudicated first, then `draw_blind_sample.py` and
`add_decoys.py` build the miss-rate sample (its positive controls include
adjudicated agent true positives), then `score_blind_sample.py` opens the key.
`second_rater/build_tasks.py` can run as soon as the census exists and skips the
blinded task until that sample is drawn.

The rest of the folder supports that judgement:

- `exec_evidence.py` — runs census SQL read-only against Eunomia GiBleed and
  reports rows / empty / error as *evidence*. It never assigns a label.
- `draw_blind_sample.py` + `add_decoys.py` — the miss-rate estimate: 200
  statements the validator passed clean, plus 20 known-bad decoys shuffled in
  under opaque ids with the key sealed. Decoys measure whether the annotator
  was actually looking; `score_blind_sample.py` opens the key and reports the
  miss rate with Clopper–Pearson intervals, sensitivity-adjusted;
  `code_blind_error_types.py` codes the marked items' descriptions into error
  types for the Good–Turing estimate. Both take `--resolved <rater>` to add the
  consensus figures after resolution (A9), alongside the as-labelled ones.
- `recheck_schema.py` — re-derives every error-tier schema-validation claim
  against the official OHDSI CDM v5.4 field specification, independently of the
  validator's own schema module, and records the schema qualifier of the flagged
  table (A10).
- `unflagged_exec_screen.py` — executes every clean-passing agent entry to
  surface candidate misses the sample might not reach.
- `statement_verdicts.py` — the per-statement verdict table (clean /
  warnings-only / true error / false error / out-of-scope), errors and warnings
  kept separate.
- `second_rater/` — a Streamlit app for additional annotators, one file per
  person, no one seeing anyone else's labels; `compute_kappa.py` reports
  agreement and Cohen's κ against the primary annotator (A5 subsets first,
  then the full overlap); `build_resolution_sheet.py` writes each rater's
  disagreements to `resolution/<rater>_disagreements.csv` for the resolution
  meeting; `resolve_app.py` is the Streamlit app for that meeting, showing both
  labels and evidence side by side and saving the agreed label with its reason;
  `build_unit_review.py` builds the within-group re-check task (A10): every
  propagated expert error unit as its own item, and the schema pattern split by
  the table it flags, labelled by every rater in the same app;
  `compare_estimates.py` reports precision and the blinded-sample miss
  rate under the primary labels, each rater's labels, and the resolved labels
  (Amendments A9 and A10).

```sh
uv run --frozen --no-sync python studies/study1/adjudication/second_rater/build_tasks.py
uv run --frozen --no-sync python studies/study1/adjudication/second_rater/build_unit_review.py
uv run --frozen --no-sync --with streamlit streamlit run studies/study1/adjudication/second_rater/annotate_app.py
uv run --frozen --no-sync python studies/study1/adjudication/second_rater/compute_kappa.py
uv run --frozen --no-sync python studies/study1/adjudication/second_rater/build_resolution_sheet.py --rater <id>
uv run --frozen --no-sync --with streamlit streamlit run studies/study1/adjudication/second_rater/resolve_app.py -- --rater <id>
uv run --frozen --no-sync python studies/study1/adjudication/second_rater/compare_estimates.py --rater <id>
uv run --frozen --no-sync python studies/study1/adjudication/recheck_schema.py
uv run --frozen --no-sync python studies/study1/adjudication/code_blind_error_types.py --resolved <id>
uv run --frozen --no-sync python studies/study1/adjudication/score_blind_sample.py --resolved <id>
```

[RESULTS.md](RESULTS.md) reports what the current run produced.

## Known limitation found during this run

A CTE named after a CDM table suppresses `data_quality.schema_validation` on the
real table in the same statement, even when the reference is schema-qualified:

```sql
-- flagged: drug_exposure has no invalid_reason column
WITH x AS (SELECT de.invalid_reason FROM omop.drug_exposure de) SELECT * FROM x;
-- NOT flagged: the CTE name shadows the table for the resolver
WITH drug_exposure AS (SELECT de.invalid_reason FROM omop.drug_exposure de) SELECT * FROM drug_exposure;
```

Shadowing is right for an unqualified reference and wrong for a qualified one.
It costs sensitivity on AI-written SQL, which names CTEs after CDM tables often.
Not fixed in this run — fixing it would invalidate the results above — and
recorded here so the next cycle starts from it.

## Honest limitations

- The expert corpus is production analytics code, not certified-correct SQL;
  "expert wrote it" is a strong prior, not proof. QueryLibrary is the one
  stratum vetted item by item.
- The agent corpus comes from one multi-agent system over one period. It shows
  what that system produced, not what LLMs produce in general.
