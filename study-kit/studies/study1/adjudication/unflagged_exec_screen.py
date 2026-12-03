"""A3(i): execution screen of unflagged agent entries (ANNOTATION_PROTOCOL.md).

Runs every agent entry with ZERO error-severity findings (parse included)
read-only against Eunomia GiBleed. A binder/catalog error referencing an
object absent from CDM v5.4 in a query FastSSV passed clean is a candidate
MISS; hits are triaged manually (5.3-vs-5.4 environment gaps are not
misses).

Writes raw/unflagged_exec_screen.csv (entry_id, outcome, detail).

Usage: uv run --frozen --no-sync --with duckdb python studies/study1/adjudication/unflagged_exec_screen.py
"""

from __future__ import annotations

import csv
import json
import re
from collections import Counter
from pathlib import Path

import duckdb

HERE = Path(__file__).parent
E1_RAW = HERE.parent / "results" / "E1_headline_ai_corpus" / "raw" / "entries.jsonl"
DATASET = HERE.parent / "corpus" / "agent" / "run_omop_query_dataset.json"
DB = Path.home() / "Documents" / "Data" / "DARWIN" / "eunomia_data" / "GiBleed_5.3_1.5.duckdb"

SCHEMA_RE = re.compile(r"\b(cdm|omop|vocab|base|public|main|results)\.", re.IGNORECASE)


def classify(con: duckdb.DuckDBPyConnection, sql: str) -> tuple[str, str]:
    stmt = SCHEMA_RE.sub("", sql).strip().rstrip(";")
    if not stmt.lower().lstrip("( \n\t").startswith(("select", "with")):
        return "skipped_non_select", ""
    try:
        rows = con.execute(stmt).fetchmany(5)
    except Exception as e:  # noqa: BLE001 - the message is the datum
        msg = str(e).splitlines()[0][:180]
        kind = msg.split(":")[0].strip().lower().replace(" ", "_")
        return kind, msg
    return ("ok_empty" if not rows else "ok_rows"), ""


def main() -> None:
    sql_by_id = {e["id"]: e["sql_query"] for e in json.loads(DATASET.read_text())}
    con = duckdb.connect(str(DB), read_only=True)

    out_rows = []
    outcomes: Counter = Counter()
    with open(E1_RAW) as fh:
        for line in fh:
            d = json.loads(line)
            if any(v.get("severity") == "error" for v in d["violations"]):
                continue
            outcome, detail = classify(con, sql_by_id[d["id"]])
            outcomes[outcome] += 1
            out_rows.append({"entry_id": d["id"], "outcome": outcome, "detail": detail})

    out = HERE / "raw" / "unflagged_exec_screen.csv"
    with open(out, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["entry_id", "outcome", "detail"])
        w.writeheader()
        w.writerows(out_rows)

    print(f"screened {len(out_rows)} unflagged entries -> {out}")
    for k, v in outcomes.most_common():
        print(f"  {v:6d}  {k}")
    err_msgs = Counter(r["detail"] for r in out_rows if r["detail"])
    print("top error messages:")
    for m, c in err_msgs.most_common(15):
        print(f"  {c:5d}  {m[:120]}")


if __name__ == "__main__":
    main()
