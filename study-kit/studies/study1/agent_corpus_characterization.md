# Agent Trace Corpus — Characterization (§2.2 deliverable)

Source: `output/run_omop_query_dataset.json` (sha256 in E1 `run_meta.json`),
11,654 entries logged by the Langfuse-instrumented multi-agent system.
Fields per entry: `id`, `user_query` (natural-language question; 30 entries
carry a structured dict payload instead of a string), `sql_query`,
`trace_id`, `observation_id`. Computed 2026-08-24 on the frozen corpus.

## Volume and redundancy

| Metric | Value |
|---|---|
| Entries (unit of analysis) | 11,654 |
| Distinct trace ids | 11,654 (1 entry : 1 trace) |
| Distinct natural-language questions | 2,023 (each asked ~5.8× on average) |
| Exact-duplicate SQL strings | 0 |
| Unique templates (§4.1 normalization) | 6,356 (55%) |

No dedup policy was applied: every logged generation is retained, including
repeated attempts at the same question — SQL is never byte-identical across
entries, but 45% of entries share a literal-normalized template with
another entry.

## Query size and shape

| Metric | Value |
|---|---|
| SQL length (chars) | min 8 · p25 684 · median 1,410 · p75 1,744 · max 5,493 |
| CDM tables per entry | median 4 · p75 4 · max 7 |
| NL question length (chars) | median 103 · p90 174 |

Queries are predominantly single-statement CTE pipelines (vocabulary
expansion → clinical filter → aggregate).

## CDM table coverage

Concentrated on the vocabulary + drug/condition core: `concept` 82%,
`concept_ancestor` 68%, `concept_relationship` 63%, `drug_exposure` 55%,
`condition_occurrence` 45%, `person` 24%, `location` 1.3%; the other 11 referenced
tables appear in fewer than 1% of entries (`cohort`, `measurement`, `visit_occurrence`,
`drug_strength`, `procedure_occurrence`, `observation`, `relationship`,
`observation_period`, `concept_synonym`, `death`, `provider`). **21 of the 39 CDM
v5.4 tables are never referenced**: care_site, cdm_source, cohort_definition,
concept_class, condition_era, cost, device_exposure, domain, dose_era, drug_era,
episode, episode_event, fact_relationship, metadata, note, note_nlp,
payer_plan_period, source_to_concept_map, specimen, visit_detail, vocabulary.
Counted against the official specification's table list by `cdm_table_coverage.py`
(an earlier version of this note said thirteen). Validator results on this corpus therefore characterize
drug/condition/vocabulary workloads, not the full CDM surface.

## Schema-prefix and dialect fingerprints

- Schema prefixes: `omop.` 50%, `base.` 23%, none 16%, `public.` 2% — and
  **`omom.`/`omomop.` typo schemas in 974 entries (8.4%)**, the agent
  system's single largest crash cause in deployment (out of scope for
  static CDM validation; see RESULTS.md §4).
- Dialect fingerprints: PostgreSQL `::` casts in 643 entries, T-SQL
  `DATEDIFF(day,…)/DATEADD` in 51, SQLite `julianday` in 15, unrendered
  `{placeholder}` template variables in 4 — consistent with E1's
  `dialect=auto` validation policy.

## Not available in this export

Model identity/mix, generation timestamps, and per-entry agent-role
metadata are not present in the exported dataset (they live in the
upstream Langfuse traces, which `trace_id`/`observation_id` identify). Date range and model mix are
therefore not reported here.
