# Study 2 question datasets

Frozen question sets for the feedback-effectiveness study (`../PROTOCOL.md` §2), built by
`../build_dataset.py` on 2026-09-02.

## Provenance
56 question/SQL templates (Amazon Science `nl2sql-omop-cdm`, CC BY-NC 4.0, redistributed with OHDSI/Nostos;
rendered to PostgreSQL and manually curated in `nostos`; re-implemented as parameterised reference queries in
`foem`, copied to `../corpus/templates/`) → 680 instances by data-driven entity discovery on the agent's Synthea CDM →
**562 questions with an agent trace** (`../corpus/rl_dataset.json`). The gold is the reference SQL; gold
*results* are re-derived on each endpoint.

## Files
| File | Rows | Content |
|---|---|---|
| `questions_synthea.csv` | 544 | usable on the Synthea replication endpoint (`s2_synthea` + 5 instance schemas) |
| `questions_mimic.csv` | 285 | usable on the MIMIC-IV primary endpoint |
| `questions_all.csv` | 562 | every benchmark question with its per-endpoint status (usable / exclusion reason) |
| `manifest.json` | — | counts, exclusion reasons, overlap (278 questions in both), template distribution, sha256 |
| `template_audit.md` | — | audit of the 56 reference templates (2026-08-26) |

Columns: `question_id` (benchmark id), `user_query` (natural-language question as posed to the model), `template`
(the reference template the question was rendered from, F0001–F0056 — **the cluster unit for the bootstrap**),
`template_match` (`sql_skeleton`: the gold SQL's normalised skeleton equals the template's, 546 questions;
`question_pattern`: the gold SQL is an earlier rendering of a template rewritten since, so the question text was
matched to the template's question pattern instead, 16 questions),
`template_question` (the template's question with placeholders), `question_form` (the pre-amendment text-mask family,
kept for comparison: it split entity names on words such as "of" and "with" and produced 107 Synthea /
61 MIMIC families from 55 / 45 templates), `entity_codes`
(`vocabulary:concept_code` of the clinical entities in the reference SQL — supplied to the model as resolved entities),
`n_entities`, `gold_sql` (the reference query).

## Exclusion rules (pre-specified)
- Synthea: gold identical on all six databases (non-discriminative) — 13; gold empty on an instance — 5.
- MIMIC: gold empty/zero — 274 (date-shifted years, entities absent in an ICU population); gold timeout at 60 s — 3.

Both sets descend from questions discovered on Synthea; a native MIMIC set is deferred.
The *Used* column of `template_audit.md` predates the template mapping; `manifest.json` →
`template_distribution` is authoritative (F0006, F0015, F0016 and F0018 are present; F0054 is not).
