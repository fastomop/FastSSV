"""Re-derive every error-tier schema-validation finding against the official OHDSI CDM v5.4 field specification
(Amendment A10) — a source independent of FastSSV's own schema module.

For each finding (every expert instance and every agent member finding, not one per group) the claim in the message
is checked against raw/OMOP_CDMv5.4_Field_Level.csv:
  "Column C does not exist in table T"  holds iff T is a CDM table and C is not one of its fields
  "Table T does not exist ..."          holds iff T is not a CDM table
The schema qualifier on the table reference is recorded too: a claim can hold for the CDM table yet be about a
different object that shares its name (e.g. results.cohort_definition written by CohortGenerator), which is why
this check confirms the *claim*, while scope stays a human verdict.

Spec: OHDSI/CommonDataModel inst/csv/OMOP_CDMv5.4_Field_Level.csv, downloaded 2026-10-11,
sha256 1b727775c4bf470274d6bb7b5b20f447fac37184e11ac7c69c1e2d6c3c48d06c.

Usage: uv run --frozen --no-sync python studies/study1/adjudication/recheck_schema.py
Writes raw/schema_recheck.csv.
"""

from __future__ import annotations

import collections
import csv
import json
import re
from pathlib import Path

HERE = Path(__file__).parent
SPEC = HERE / "raw" / "OMOP_CDMv5.4_Field_Level.csv"
E1_RAW = HERE.parent / "results" / "E1_headline_ai_corpus" / "raw" / "entries.jsonl"
SCHEMA_RULE = "data_quality.schema_validation"
COLUMN_RE = re.compile(r"Column '(\w+)' does not exist in table '(\w+)'")
TABLE_RE = re.compile(r"Table '(\w+)' does not exist")


def load_spec() -> dict[str, set[str]]:
    spec: dict[str, set[str]] = {}
    with open(SPEC, encoding="utf-8-sig") as fh:
        for r in csv.DictReader(fh):
            spec.setdefault(r["cdmTableName"].lower(), set()).add(r["cdmFieldName"].lower())
    return spec


def check(message: str, spec: dict[str, set[str]]) -> tuple[str, str, str]:
    """(kind, object, verdict) where verdict is holds / fails / unparsed."""
    if m := COLUMN_RE.search(message):
        col, table = m.group(1).lower(), m.group(2).lower()
        return "column", f"{table}.{col}", "holds" if table in spec and col not in spec[table] else "fails"
    if m := TABLE_RE.search(message):
        table = m.group(1).lower()
        return "table", table, "holds" if table not in spec else "fails"
    return "?", "", "unparsed"


def qualifier(sql: str, table: str) -> str:
    quals = {q.lower() for q in re.findall(r"([\w@{}\[\]\"]+)\.\s*" + re.escape(table) + r"\b", sql, re.I)}
    return ";".join(sorted(quals)) or "(none)"


def main() -> None:
    spec = load_spec()
    rows = []
    with open(HERE / "raw" / "expert_error_instances.jsonl") as fh:
        for line in fh:
            i = json.loads(line)
            if i["pattern_rule"] != SCHEMA_RULE:
                continue
            kind, obj, verdict = check(i["message"], spec)
            rows.append(
                {
                    "corpus": "expert",
                    "group": i["pattern_id"],
                    "source": i["package"],
                    "kind": kind,
                    "object": obj,
                    "claim": verdict,
                    "qualifier": qualifier(i["sql"], obj.split(".")[0]),
                    "message": i["message"],
                }
            )

    entries = {}
    with open(E1_RAW) as fh:
        for line in fh:
            e = json.loads(line)
            entries[str(e["id"])] = (
                e["template"],
                json.loads(e["violations"]) if isinstance(e["violations"], str) else e["violations"],
            )
    members = json.loads((HERE / "raw" / "agent_error_members.json").read_text())
    with open(HERE / "agent_error_census.csv", newline="") as fh:
        for item in csv.DictReader(fh):
            if item["rule_id"] != SCHEMA_RULE:
                continue
            for eid in members.get(item["item_id"], [item["entry_id"]]):
                sql, viols = entries[str(eid)]
                for v in viols:
                    if (
                        v.get("rule_id") == SCHEMA_RULE
                        and v.get("severity") == "error"
                        and v["message"] == item["message"]
                    ):
                        kind, obj, verdict = check(v["message"], spec)
                        rows.append(
                            {
                                "corpus": "agent",
                                "group": item["item_id"],
                                "source": f"entry {eid}",
                                "kind": kind,
                                "object": obj,
                                "claim": verdict,
                                "qualifier": qualifier(sql, obj.split(".")[0]),
                                "message": v["message"],
                            }
                        )

    with open(HERE / "raw" / "schema_recheck.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]))
        w.writeheader()
        w.writerows(rows)
    for corpus in ("expert", "agent"):
        rs = [r for r in rows if r["corpus"] == corpus]
        print(f"{corpus}: {len(rs)} findings, claim {dict(collections.Counter(r['claim'] for r in rs))}")
        print(f"  table qualifiers: {dict(collections.Counter(r['qualifier'] for r in rs).most_common(6))}")
    print("wrote raw/schema_recheck.csv")


if __name__ == "__main__":
    main()
