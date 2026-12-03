"""E3 — mutation benchmark (PROTOCOL.md §5/E3).

Builds the mutation corpus from clean expert templates (every instance passes
the frozen validator with zero violations, warnings included), injects exactly
one known violation per mutator, and measures per-mutator recall with the
pre-specified eligibility floor (<20 templates or <5 packages → descriptive,
no CI).

Usage: uv run --frozen --no-sync python studies/study1/run_e3.py [--limit N]
--limit caps eligible templates per mutator (smoke test only).
"""

from __future__ import annotations

import argparse
import csv
import json
import sys
from pathlib import Path

import os

# FASTSSV_RESULTS_ROOT lets a re-run write beside, never over, an earlier run.
RESULTS_ROOT = Path(os.environ.get("FASTSSV_RESULTS_ROOT", Path(__file__).parent / "results"))

import sqlglot
from sqlglot import exp

sys.path.insert(0, str(Path(__file__).parent))
from analysis_lib import (  # noqa: E402
    cluster_bootstrap_ci,
    expert_corpus_files,
    run_meta,
    template_key,
)

import fastssv  # noqa: E402

E2_RAW = RESULTS_ROOT / "E2_expert_specificity" / "raw"
OUT_DIR = RESULTS_ROOT / "E3_mutation_benchmark"
RAW_DIR = OUT_DIR / "raw"

FLOOR_TEMPLATES = 20
FLOOR_PACKAGES = 5


def clean_templates() -> list[dict]:
    """One record per clean template: representative sql, package, stratum, dialect."""
    corpus = {c["package"]: c for c in expert_corpus_files()}
    best: dict[str, dict] = {}
    dirty: set = set()
    for pkg, rec in corpus.items():
        d = json.loads((E2_RAW / f"{pkg}.json").read_text())
        for r in d["results"]:
            sql = r.get("query", "")
            t = template_key(sql)
            if (r.get("errors") or []) or (r.get("warnings") or []):
                dirty.add(t)
            elif t not in best or len(sql) < len(best[t]["sql"]):
                best[t] = {"sql": sql, "package": pkg, "stratum": rec["stratum"], "dialect": rec["dialect"]}
    return [v | {"template": t} for t, v in best.items() if t not in dirty]


# Each mutator returns mutated SQL (str) or None if the template is not eligible.


def _parse(sql: str, dialect: str):
    try:
        return sqlglot.parse_one(sql, read=dialect)
    except Exception:
        return None


def mut_concept_swap(sql, dialect):
    """concept_standardization: *_concept_id -> *_source_concept_id in a filter/join."""
    t = _parse(sql, dialect)
    if t is None:
        return None
    for col in t.find_all(exp.Column):
        name = col.name
        if name.endswith("_concept_id") and "_source_" not in name and name != "cohort_definition_id":
            if col.find_ancestor(exp.Where, exp.Join):
                col.this.set("this", name.replace("_concept_id", "_source_concept_id"))
                return t.sql(dialect=dialect)
    return None


def mut_join_key_break(sql, dialect):
    """joins: person_id = person_id join becomes person_id = visit_occurrence_id."""
    t = _parse(sql, dialect)
    if t is None:
        return None
    for join in t.find_all(exp.Join):
        on = join.args.get("on")
        if on is None:
            continue
        for eq in on.find_all(exp.EQ):
            l, r = eq.this, eq.expression
            if (
                isinstance(l, exp.Column)
                and isinstance(r, exp.Column)
                and l.name == "person_id"
                and r.name == "person_id"
            ):
                r.this.set("this", "visit_occurrence_id")
                return t.sql(dialect=dialect)
    return None


_DATE_COLS = ("_start_date", "_end_date")


def mut_datetime_literal(sql, dialect):
    """temporal: *_start/end_date vs date literal becomes *_datetime vs date literal."""
    t = _parse(sql, dialect)
    if t is None:
        return None
    for node in t.find_all(exp.Binary):
        l, r = node.this, node.expression
        if (
            isinstance(l, exp.Column)
            and isinstance(r, exp.Literal)
            and r.is_string
            and any(l.name.endswith(sfx) for sfx in _DATE_COLS)
        ):
            l.this.set("this", l.name.replace("_date", "_datetime"))
            return t.sql(dialect=dialect)
    return None


def mut_vocab_insert(sql, dialect):
    """data_quality (vocabulary_table_protection): SELECT becomes INSERT into vocab table."""
    t = _parse(sql, dialect)
    if not isinstance(t, exp.Select):
        return None
    return "INSERT INTO concept_ancestor\n" + sql


def mut_type_mismatch(sql, dialect):
    """data_quality (column_type_validation): string literal on *_source_value -> integer."""
    t = _parse(sql, dialect)
    if t is None:
        return None
    for node in t.find_all(exp.EQ):
        l, r = node.this, node.expression
        if (
            isinstance(l, exp.Column)
            and l.name.endswith("_source_value")
            and isinstance(r, exp.Literal)
            and r.is_string
        ):
            node.set("expression", exp.Literal.number(123))
            return t.sql(dialect=dialect)
    return None


def mut_age_arithmetic(sql, dialect):
    """domain_specific: append YEAR(CURRENT_DATE) - year_of_birth cutoff to WHERE."""
    t = _parse(sql, dialect)
    if t is None or not isinstance(t, exp.Select):
        return None
    if not any(tab.name.lower() == "person" for tab in t.find_all(exp.Table)):
        return None
    where = t.args.get("where")
    if where is None:
        return None
    cond = sqlglot.parse_one("SELECT 1 WHERE YEAR(CURRENT_DATE) - year_of_birth > 65", read=dialect).args["where"].this
    where.set("this", exp.and_(where.this, cond))
    return t.sql(dialect=dialect)


def mut_limit_no_order(sql, dialect):
    """anti_patterns: add LIMIT without ORDER BY."""
    t = _parse(sql, dialect)
    if not isinstance(t, exp.Select) or t.args.get("order") is not None or t.args.get("limit") is not None:
        return None
    return t.limit(10).sql(dialect=dialect)


MUTATORS = [
    ("concept_swap", "concept_standardization", mut_concept_swap),
    ("join_key_break", "joins", mut_join_key_break),
    ("datetime_literal", "temporal", mut_datetime_literal),
    ("vocab_insert", "data_quality", mut_vocab_insert),
    ("type_mismatch", "data_quality", mut_type_mismatch),
    ("age_arithmetic", "domain_specific", mut_age_arithmetic),
    ("limit_no_order", "anti_patterns", mut_limit_no_order),
]


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--limit", type=int, default=None, help="cap eligible templates per mutator (smoke test)")
    args = ap.parse_args()

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    RAW_DIR.mkdir(parents=True, exist_ok=True)

    clean = clean_templates()
    print(f"clean templates: {len(clean)} (packages: {len({c['package'] for c in clean})})", flush=True)

    rows = []
    with open(RAW_DIR / "mutations.jsonl", "w") as raw:
        for mname, target_cat, fn in MUTATORS:
            records = []
            for c in clean:
                mutated = fn(c["sql"], c["dialect"])
                if mutated is None or template_key(mutated) == c["template"]:
                    continue
                violations = fastssv.validate_sql_structured(mutated, dialect=c["dialect"])
                rids = [v.rule_id for v in violations]
                hit = any(r.startswith(target_cat + ".") for r in rids)
                records.append({"package": c["package"], "hit": hit})
                raw.write(
                    json.dumps(
                        {
                            "mutator": mname,
                            "target_category": target_cat,
                            "package": c["package"],
                            "stratum": c["stratum"],
                            "original": c["sql"],
                            "mutated": mutated,
                            "hit": hit,
                            "any_flag": bool(rids),
                            "rule_ids": rids[:8],
                        }
                    )
                    + "\n"
                )
                if args.limit and len(records) >= args.limit:
                    break
            n = len(records)
            pkgs = len({r["package"] for r in records})
            recall = (sum(r["hit"] for r in records) / n) if n else 0.0
            any_flag_note = ""
            row = {
                "mutator": mname,
                "target_category": target_cat,
                "eligible_templates": n,
                "packages": pkgs,
                "recall": round(recall, 4),
                "ci_low": "",
                "ci_high": "",
                "meets_floor": n >= FLOOR_TEMPLATES and pkgs >= FLOOR_PACKAGES,
            }
            if row["meets_floor"] and n:
                boot = cluster_bootstrap_ci(records, lambda rs: sum(r["hit"] for r in rs) / len(rs))
                row["ci_low"], row["ci_high"] = round(boot["ci_low"], 4), round(boot["ci_high"], 4)
            rows.append(row)
            print(
                f"{mname:18s} eligible={n:5d} pkgs={pkgs:2d} recall={recall:.3f}"
                f" floor={'ok' if row['meets_floor'] else 'BELOW'}{any_flag_note}",
                flush=True,
            )

    with open(OUT_DIR / "recall.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        w.writeheader()
        w.writerows(rows)

    (OUT_DIR / "run_meta.json").write_text(
        json.dumps(
            run_meta(
                sorted(E2_RAW.glob("*.json")),
                {
                    "experiment": "E3",
                    "clean_templates": len(clean),
                    "limit": args.limit,
                    "floor": {"templates": FLOOR_TEMPLATES, "packages": FLOOR_PACKAGES},
                },
            ),
            indent=2,
        )
    )
    print(f"E3 done -> {OUT_DIR}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
