"""Recall against an execution oracle: of the agent queries a database provably rejects, how many did
FastSSV flag at error severity?

The census gives precision but no recall, and E3's seeded recall is measured against defects we injected —
it cannot see defect kinds nobody thought to mutate. This uses an oracle we did not author: DuckDB binding
the query against Eunomia GiBleed. A query the database refuses to bind is wrong by a standard external to
FastSSV, so the flagged/rejected 2x2 is a non-circular recall on real agent-written SQL.

It measures only the defects that *break binding*. Semantic defects that execute happily (a wrong join, a
source concept where a standard one belongs) are invisible to this oracle and are the reason the number is a
recall on one class of defect, not on defects in general.

Two failure classes are environment artifacts, not defects, and are excluded from the denominator (counted
and reported so the exclusion is auditable):
  env_schema_prefix — a schema that does not exist in the fixture (`omom.`); FastSSV deliberately treats an
                      unknown schema-qualified name as a non-CDM object, so flagging it is out of scope
  env_dialect       — DuckDB lacks a function or signature the source dialect provides (julianday, 3-arg
                      datediff, variadic min); the query is valid where it was written to run

Usage: uv run --frozen --no-sync --with duckdb python studies/study1/adjudication/exec_recall.py
       ... exec_recall.py --rebucket   # re-derive buckets from the recorded outcomes, no database needed
"""

from __future__ import annotations

import csv
import json
import re
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).parent
E1_RAW = HERE.parent / "results" / "E1_headline_ai_corpus" / "raw" / "entries.jsonl"
DATASET = HERE.parent / "corpus" / "agent" / "run_omop_query_dataset.json"
DB = Path.home() / "Documents" / "Data" / "DARWIN" / "eunomia_data" / "GiBleed_5.3_1.5.duckdb"
SCREEN = HERE / "raw" / "unflagged_exec_screen.csv"
OUT = HERE / "raw" / "exec_recall.csv"

sys.path.insert(0, str(HERE))
from compute_precision import clopper_pearson  # noqa: E402

_DIALECT = re.compile(
    r"function with name (julianday|datediff|dateadd|strftime)|"
    r"No function matches the given name and argument types '(datediff|min|max|julianday|strftime)",
    re.IGNORECASE,
)
_UNKNOWN_SCHEMA = re.compile(r'schema "(\w+)" does not exist', re.IGNORECASE)
# A bare date-part unit (T-SQL `DATEDIFF(day, a, b)`, BigQuery `DATE_DIFF(a, b, DAY)`) is valid in its source
# dialect; DuckDB binds the unit as a column reference and reports "Referenced column "day" not found" before
# it ever reaches the function signature, so `_DIALECT` cannot see it. Added 2026-09-06 (rebucket; 43 entries).
_BARE_UNIT = re.compile(
    r'Referenced column "(day|days|month|months|year|years|week|weeks|hour|hours|minute|minutes|second|seconds|'
    r'quarter|dayofyear|dd|mm|yy|yyyy|wk|ww|hh|mi|ss)" not found',
    re.IGNORECASE,
)
_UNIT_FN = re.compile(r"\b(DATEDIFF|DATE_DIFF|DATEADD|DATE_ADD|DATE_SUB|TIMESTAMPDIFF|TIMESTAMP_DIFF|DATEPART)\s*\(", re.IGNORECASE)


def bucket(outcome: str, detail: str, sql: str = "") -> str:
    if outcome.startswith("ok") or outcome == "skipped_non_select":
        return "runs"
    if _UNKNOWN_SCHEMA.search(detail):
        return "env_schema_prefix"
    if _DIALECT.search(detail):
        return "env_dialect"
    if _BARE_UNIT.search(detail) and _UNIT_FN.search(sql):
        return "env_dialect"
    # EXTRACT(epoch FROM (date - date)): DATE - DATE is already an integer count of days, so the extract has
    # nothing to take an epoch from. Postgres rejects it too, so this is a defect, not a DuckDB dialect gap.
    if "date_part(STRING_LITERAL, BIGINT)" in detail:
        return "defect_type_mismatch"
    if "must appear in the GROUP BY" in detail or "must be part of an aggregate" in detail:
        return "defect_group_by"
    if outcome == "parser_error":
        return "defect_syntax"
    return "defect_unresolved_name"


def main() -> None:
    sql_by_id = {str(e["id"]): e["sql_query"] for e in json.loads(DATASET.read_text())}
    flagged = {}
    with open(E1_RAW) as fh:
        for line in fh:
            d = json.loads(line)
            flagged[str(d["id"])] = any(v.get("severity") == "error" for v in d["violations"])

    if "--rebucket" in sys.argv:
        # Re-derive every bucket from the outcomes already recorded in OUT; no database needed.
        with open(OUT) as fh:
            screened = {r["entry_id"]: (r["outcome"], r["detail"]) for r in csv.DictReader(fh)}
        missing = [i for i in flagged if i not in screened]
        if missing:
            sys.exit(f"{len(missing)} entries have no recorded outcome; run without --rebucket first")
        print(f"re-bucketing {len(screened)} recorded outcomes (no execution)")
    else:
        import duckdb  # noqa: WPS433 - only needed when queries are actually executed

        from unflagged_exec_screen import classify  # noqa: E402  - same classifier, same fixture

        with open(SCREEN) as fh:
            screened = {r["entry_id"]: (r["outcome"], r["detail"]) for r in csv.DictReader(fh)}
        con = duckdb.connect(str(DB), read_only=True)
        todo = [i for i in flagged if i not in screened]
        print(f"{len(screened)} entries already screened; running the {len(todo)} error-flagged ones")
        for i in todo:
            screened[i] = classify(con, sql_by_id[i])

    rows = []
    for i, is_flagged in flagged.items():
        outcome, detail = screened[i]
        rows.append(
            {
                "entry_id": i,
                "flagged_error": int(is_flagged),
                "outcome": outcome,
                "bucket": bucket(outcome, detail, sql_by_id.get(i, "")),
                "detail": detail,
            }
        )
    with open(OUT, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["entry_id", "flagged_error", "outcome", "bucket", "detail"])
        w.writeheader()
        w.writerows(rows)

    by_bucket: dict[str, Counter] = {}
    for r in rows:
        by_bucket.setdefault(r["bucket"], Counter())[r["flagged_error"]] += 1

    print(f"\n{len(rows)} agent entries screened -> {OUT}\n")
    print("| Outcome bucket | Entries | FastSSV flagged | Rate |\n|---|---|---|---|")
    for b, c in sorted(by_bucket.items(), key=lambda kv: -sum(kv[1].values())):
        n, hit = sum(c.values()), c[1]
        print(f"| `{b}` | {n} | {hit} | {hit / n:.1%} |")

    defect = [r for r in rows if r["bucket"].startswith("defect_")]
    hit = sum(r["flagged_error"] for r in defect)
    excluded = sum(1 for r in rows if r["bucket"].startswith("env_"))
    print(f"\nDatabase-rejected, environment artifacts excluded ({excluded} excluded): {len(defect)} entries.")
    if defect:
        lo, hi = clopper_pearson(hit, len(defect))
        print(
            f"**Recall against the execution oracle: {hit}/{len(defect)} = {hit / len(defect):.1%} [{lo:.1%}, {hi:.1%}]**"
        )
    # Parse failures are error-severity findings but are not the semantic claim the tool is built on, so the
    # recall is also reported without them.
    sem = [r for r in defect if r["bucket"] != "defect_syntax"]
    sem_hit = sum(r["flagged_error"] for r in sem)
    lo, hi = clopper_pearson(sem_hit, len(sem))
    print(f"Excluding syntax errors: {sem_hit}/{len(sem)} = {sem_hit / len(sem):.1%} [{lo:.1%}, {hi:.1%}]")

    runs = [r for r in rows if r["bucket"] == "runs"]
    run_flagged = sum(r["flagged_error"] for r in runs)
    print(
        f"\nExecutes cleanly: {len(runs)} entries, {run_flagged} error-flagged ({run_flagged / len(runs):.1%}) "
        "— semantic defects that still bind, plus any false positives."
    )

    # Independent corroboration of the adjudicated precision: the oracle never saw the annotator's verdicts.
    all_flagged = [r for r in rows if r["flagged_error"]]
    conc = sum(1 for r in all_flagged if r["bucket"].startswith("defect_"))
    lo, hi = clopper_pearson(conc, len(all_flagged))
    print(
        f"\nConcordance: {conc}/{len(all_flagged)} = {conc / len(all_flagged):.1%} [{lo:.1%}, {hi:.1%}] of "
        "error-flagged entries are rejected by the database, an oracle independent of the adjudication."
    )


if __name__ == "__main__":
    main()
