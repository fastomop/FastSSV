# The revised rule set on Study 2's first-round SQL

A check made after the revision: does every error-tier finding of the 85-rule version mark a query that really
failed or returned a wrong result?

Data: the first-round SQL of every Study 2 trace, written before any validator feedback and deduplicated per
endpoint (`round0.json`: 3,456 queries from four models on Synthea and MIMIC-IV, each with its recorded outcome —
failed to execute, executed but wrong, or correct — and the database's error text). No rows of either database
are included.

| File | Contents |
|---|---|
| `validate.py` | runs the installed FastSSV over `round0.json` |
| `frozen_out.json` | findings of the 157-rule version |
| `r4_out.json` | findings of the 85-rule version (tag `study-r4`) |
| `metrics.py` | precision of error findings and recall of execution failures, per endpoint |
| `metrics.txt` | its output |

Reproduce, from this folder, with the software checked out at `study-r4`:

```sh
uv run --frozen --no-sync python validate.py round0.json r4_out.json
uv run --frozen --no-sync python metrics.py . > metrics.txt
```

The rule set did not use this SQL: an intermediate catalogue that had been fitted to its misses was discarded,
and the 85-rule version is the earlier audited catalogue less seven general-SQL rules, made independent of the
SQL dialect.
