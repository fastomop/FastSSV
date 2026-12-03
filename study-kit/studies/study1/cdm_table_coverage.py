"""CDM v5.4 table coverage of the agent corpus: how many of the specification's tables the E1 entries reference.

Tables come from the official OHDSI field-level specification (adjudication/raw/OMOP_CDMv5.4_Field_Level.csv), not
FastSSV's schema module, which carries two extra tables. References are table nodes in the sqlglot AST of each entry;
entries sqlglot cannot parse fall back to a word-boundary match on the table name.

Usage: uv run --frozen --no-sync python studies/study1/cdm_table_coverage.py
"""

from __future__ import annotations

import collections
import csv
import json
import re
from pathlib import Path

import sqlglot
from sqlglot import exp

HERE = Path(__file__).parent
SPEC = HERE / "adjudication" / "raw" / "OMOP_CDMv5.4_Field_Level.csv"
ENTRIES = HERE / "results" / "E1_headline_ai_corpus" / "raw" / "entries.jsonl"
RARE = 0.01


def referenced_tables(sql: str, cdm: set[str]) -> set[str]:
    try:
        trees = sqlglot.parse(sql, read="postgres")
        names = {t.name.lower() for tree in trees if tree is not None for t in tree.find_all(exp.Table)}
    # sqlglot raises internal errors (e.g. AttributeError) on some truncated entries, not only SqlglotError.
    except Exception:
        low = sql.lower()
        names = {t for t in cdm if re.search(rf"\b{t}\b", low)}
    return names & cdm


def main() -> None:
    with open(SPEC, encoding="utf-8-sig") as f:
        cdm = {row["cdmTableName"].lower() for row in csv.DictReader(f)}
    with open(ENTRIES) as f:
        entries = [json.loads(line) for line in f]
    hits: collections.Counter = collections.Counter()
    for e in entries:
        hits.update(referenced_tables(e["template"], cdm))

    n = len(entries)
    never = sorted(t for t in cdm if not hits[t])
    rare = sorted((t for t in cdm if 0 < hits[t] < n * RARE), key=lambda t: -hits[t])
    common = sorted((t for t in cdm if hits[t] >= n * RARE), key=lambda t: -hits[t])
    print(f"{n} agent entries; CDM v5.4 specification: {len(cdm)} tables\n")
    print(
        f"Referenced in >= {RARE:.0%} of entries ({len(common)}): "
        + ", ".join(f"{t} {hits[t] / n:.1%}" for t in common)
    )
    print(f"Referenced in < {RARE:.0%} of entries ({len(rare)}): " + ", ".join(f"{t} ({hits[t]})" for t in rare))
    print(f"Never referenced ({len(never)}): " + ", ".join(never))


if __name__ == "__main__":
    main()
