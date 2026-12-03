# Study 1 — miss (false-negative) rates

Two oracles, two defect classes, reported separately. Neither is an ecological miss rate.

## Seeded defects (E3) — the silent-defect oracle

Miss rate = 1 - recall on templates where the mutator applied. Ground truth exact by construction. Mutants were not executed: 53 of the 172 `concept_swap` mutants and 157 of the 262 `join_key_break` mutants name a column their table lacks (schema validation reports them); of the 119 swaps that remain valid, 60 draw no finding (A15, `e3_new_findings.py`).

| Injected defect | Character | Templates | Miss rate | 95% CI |
|---|---|---|---|---|
| `vocab_insert` | loud — writes to a vocabulary table | 2503 | **0.0%** | [0.0%, 0.0%] |
| `age_arithmetic` | silent — off-by-one ages | 4 | — | below the pre-declared floor |
| `join_key_break` | silent — wrong rows returned | 262 | **2.3%** | [0.0%, 5.1%] |
| `limit_no_order` | silent — nondeterministic rows | 2469 | **7.2%** | [2.1%, 16.6%] |
| `concept_swap` | silent — wrong rows returned | 172 | **65.7%** | [48.2%, 83.0%] |
| `datetime_literal` | silent — boundary rows lost | 2 | — | below the pre-declared floor |
| `type_mismatch` | loud — type error | 0 | — | below the pre-declared floor |

Across the silent classes that meet the floor, the miss rate ranges from 2.3% to 65.7%; the weak class is `concept_swap` at 65.7%.

## Execution oracle (agent corpus) — the binding-defect class

Queries the database rejects, environment artifacts excluded: 568 (1,013 excluded: 948 unknown schema prefixes, 65 source-dialect constructs DuckDB lacks — 22 functions and, re-bucketed 2026-09-06, 43 bare date-part units such as `DATEDIFF(day, a, b)` that DuckDB reports as a missing column). FastSSV missed 340.

**Miss rate: 340/568 = 59.9%** [55.7%, 63.9%].

Excluding syntax errors: 330/459 = 71.9% [67.5%, 76.0%].

### Where the misses are

| Defect bucket | Rejected by DB | Missed | Miss rate |
|---|---|---|---|
| `defect_unresolved_name` | 277 | 148 | 53.4% |
| `defect_type_mismatch` | 167 | 167 | 100.0% |
| `defect_syntax` | 109 | 10 | 9.2% |
| `defect_group_by` | 15 | 15 | 100.0% |

These are the *least* costly misses: the database rejects the query, so the error surfaces on the first run rather than propagating into results. The costly misses are silent ones, which this oracle cannot see by construction — only the seeded benchmark above, and a blinded sample, can.
