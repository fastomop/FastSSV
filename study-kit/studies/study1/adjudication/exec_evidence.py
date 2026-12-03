"""Execution evidence for census adjudication (ANNOTATION_PROTOCOL.md, Procedure §2).

Runs census SQL against the read-only Eunomia GiBleed duckdb and prints the
runtime outcome (rows returned / empty result / execution error) as evidence
text for the annotator to record. It never assigns labels: execution outcomes
are evidence, the verdict stays human.

Schema handling: CDM schema prefixes (cdm./omop./vocab.) are rewritten to the
GiBleed main schema. Queries referencing pipeline schemas (results./scratch.)
will fail with a missing-table error — reported as "not executable in
Eunomia", itself useful evidence that the object is out of CDM scope.

Usage:
  uv run --frozen --no-sync --with duckdb python studies/study1/adjudication/exec_evidence.py \
      --sheet agent --id A123-1          # one agent finding
  ... --sheet expert --id P007           # up to 3 instances of one pattern
  ... --sheet agent --all                # sweep a whole sheet -> raw/exec_evidence_<sheet>.csv
"""

from __future__ import annotations

import argparse
import csv
import json
import re
from pathlib import Path

import duckdb

HERE = Path(__file__).parent
DB = Path.home() / "Documents" / "Data" / "DARWIN" / "eunomia_data" / "GiBleed_5.3_1.5.duckdb"

CDM_SCHEMA_RE = re.compile(r"\b(cdm|omop|vocab)\.", re.IGNORECASE)
MAX_INSTANCES_PER_PATTERN = 3


def rewrite(sql: str) -> str:
    return CDM_SCHEMA_RE.sub("", sql)


def run_one(con: duckdb.DuckDBPyConnection, sql: str) -> str:
    stmt = rewrite(sql).strip().rstrip(";")
    if not stmt.lower().lstrip("( \n\t").startswith(("select", "with")):
        return "not executed: not a SELECT (read-only evidence runs only)"
    try:
        rows = con.execute(stmt).fetchmany(1000)
    except Exception as e:  # noqa: BLE001 - the error text IS the evidence
        msg = str(e).splitlines()[0][:200]
        if "does not exist" in msg:
            return f"not executable in Eunomia (missing object): {msg}"
        return f"exec[GiBleed] ERROR: {msg}"
    if not rows:
        return "exec[GiBleed]: OK, 0 rows (silently-empty result)"
    return f"exec[GiBleed]: OK, {'1000+' if len(rows) == 1000 else len(rows)} rows"


def agent_items() -> list[dict]:
    with open(HERE / "agent_error_census.csv") as f:
        return list(csv.DictReader(f))


def expert_instances(pattern_id: str | None) -> list[dict]:
    out: list[dict] = []
    per_pattern: dict[str, int] = {}
    with open(HERE / "raw" / "expert_error_instances.jsonl") as f:
        for line in f:
            inst = json.loads(line)
            pid = inst["pattern_id"]
            if pattern_id is not None and pid != pattern_id:
                continue
            if per_pattern.get(pid, 0) >= MAX_INSTANCES_PER_PATTERN:
                continue
            per_pattern[pid] = per_pattern.get(pid, 0) + 1
            out.append(inst)
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--sheet", choices=["agent", "expert"], required=True)
    g = ap.add_mutually_exclusive_group(required=True)
    g.add_argument("--id", help="item_id (agent) or pattern_id (expert)")
    g.add_argument("--all", action="store_true")
    args = ap.parse_args()

    con = duckdb.connect(str(DB), read_only=True)

    if args.sheet == "agent":
        items = agent_items()
        if args.id:
            items = [r for r in items if r["item_id"] == args.id]
        results = [(r["item_id"], r["rule_id"], run_one(con, r["sql"])) for r in items]
    else:
        insts = expert_instances(None if args.all else args.id)
        results = [(f"{i['pattern_id']}/{i['package']}", i["pattern_rule"], run_one(con, i["sql"])) for i in insts]

    if not results:
        print("no matching items")
        return 1

    if args.all:
        out = HERE / "raw" / f"exec_evidence_{args.sheet}.csv"
        with open(out, "w", newline="") as f:
            w = csv.writer(f)
            w.writerow(["id", "rule_id", "evidence"])
            w.writerows(results)
        print(f"wrote {out} ({len(results)} rows)")
    else:
        for id_, rule, ev in results:
            print(f"{id_}  [{rule}]\n  {ev}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
