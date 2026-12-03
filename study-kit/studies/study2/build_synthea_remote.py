"""Synthea replication endpoint on the remote server (2026-08-25; replaces the local Docker copy,
which stopped four times in one day).

Creates database `s2_synthea` = TEMPLATE omop (full vocabulary, 13 GB), retypes the mis-loaded
concept_synonym column if needed, then K = 5 instance SCHEMAS `inst_1..5`, each holding copies of
the person-bearing clinical tables with a seeded 30% person subsample removed. Queries run with
search_path = inst_i, public, so clinical tables resolve in the instance and vocabulary tables in
public — no vocabulary duplication. Gold rows re-derived for base + every instance; questions whose
gold is identical on all instances or empty anywhere are excluded (same rules as build_endpoint.py).

Usage: uv run --no-project --with 'psycopg[binary]' python studies/study2/build_synthea_remote.py [--rebuild]
"""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from datetime import datetime
from pathlib import Path

import psycopg

HERE = Path(__file__).parent
RL = HERE / "corpus" / "rl_dataset.json"
HOST, USER, PW = "DB_HOST", "USER", "PASSWORD"
DB = "s2_synthea"
K, DROP_FRAC, SEED0 = 5, 0.30, 20260901
PERSON_TABLES = [  # every person_id-bearing CDM table present in the source
    "visit_detail",
    "condition_era",
    "dose_era",
    "drug_era",
    "episode",
    "note",
    "specimen",
    "payer_plan_period",
    "measurement",
    "observation",
    "procedure_occurrence",
    "device_exposure",
    "drug_exposure",
    "condition_occurrence",
    "death",
    "visit_occurrence",
    "observation_period",
    "person",
]


def connect(db: str) -> psycopg.Connection:
    return psycopg.connect(host=HOST, port=5432, dbname=db, user=USER, password=PW, autocommit=True)


def norm(rows) -> list[str]:
    return sorted(json.dumps([None if v is None else str(v) for v in row]) for row in rows)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--rebuild", action="store_true")
    args = ap.parse_args()
    admin = connect("omop").cursor()
    admin.execute("select 1 from pg_database where datname=%s", (DB,))
    if admin.fetchone():
        if not args.rebuild:
            sys.exit(f"{DB} exists; pass --rebuild")
        admin.execute(f"drop database {DB}")
    admin.execute(f"create database {DB} template omop")
    print("template copy done", flush=True)

    con = connect(DB)
    cur = con.cursor()
    cur.execute(
        "select data_type from information_schema.columns where table_schema='public' and table_name='concept_synonym' and column_name='concept_synonym_name'"
    )
    if cur.fetchone()[0] != "text":
        cur.execute("select count(*) from public.concept_synonym")
        assert cur.fetchone()[0] == 0
        cur.execute("alter table public.concept_synonym alter column concept_synonym_name type text")
    present = []
    for t in PERSON_TABLES:
        cur.execute("select 1 from information_schema.tables where table_schema='public' and table_name=%s", (t,))
        if cur.fetchone():
            present.append(t)
    for i in range(1, K + 1):
        sch = f"inst_{i}"
        cur.execute(f"drop schema if exists {sch} cascade")
        cur.execute(f"create schema {sch}")
        cur.execute("select setseed(%s)", ((SEED0 + i) % 10_000 / 10_000,))
        cur.execute(
            "create temp table drop_p as select person_id from public.person order by random() "
            "limit (select ceil(count(*) * %s) from public.person)",
            (DROP_FRAC,),
        )
        for t in present:
            cur.execute(
                f"create table {sch}.{t} as select * from public.{t} where person_id not in (select person_id from drop_p)"
            )
        cur.execute("drop table drop_p")
        cur.execute(f"select count(*) from {sch}.person")
        print(f"{sch}: {cur.fetchone()[0]} persons", flush=True)

    with open(RL) as fh:
        rl = json.load(fh)
    gold: dict[str, dict] = {}
    for r in rl:
        gold.setdefault(
            r["synthea_query_id"],
            {
                "synthea_query_id": r["synthea_query_id"],
                "user_query": r["user_query"],
                "gold_sql": r["ground_truth_query"],
            },
        )
    paths = {"base": "public", **{f"inst_{i}": f"inst_{i}, public" for i in range(1, K + 1)}}
    cur.execute("set statement_timeout = 30000")
    results, excluded = {}, {}
    for qid, g in gold.items():
        per = {}
        for name, sp in paths.items():
            cur.execute(f"set search_path to {sp}")
            try:
                cur.execute(g["gold_sql"])
                rows = cur.fetchall()
            except Exception as e:  # noqa: BLE001
                con.rollback()
                excluded[qid] = f"{name}: {str(e).splitlines()[0][:120]}"
                break
            if not rows:
                excluded[qid] = f"{name}: empty gold result"
                break
            per[name] = norm(rows)
        else:
            if len({json.dumps(v) for v in per.values()}) == 1:
                excluded[qid] = "gold result identical on all instances (non-discriminative)"
            else:
                results[qid] = {**g, "gold_rows": per}
    (HERE / "gold_results_synthea_remote.json").write_text(
        json.dumps({"questions": results, "excluded": excluded}, indent=1)
    )
    cur.execute("set search_path to public")
    cur.execute("select cdm_source_name, cdm_version, vocabulary_version from cdm_source limit 1")
    src = cur.fetchone()
    cur.execute("select count(*) from public.concept")
    n_concept = cur.fetchone()[0]
    meta = {
        "date": datetime.now().isoformat(timespec="seconds"),
        "endpoint": "synthea-remote",
        "dsn_host": f"{HOST}:5432/{DB}",
        "template": "omop",
        "cdm_source": src,
        "n_concept": n_concept,
        "K": K,
        "drop_frac": DROP_FRAC,
        "seed0": SEED0,
        "person_tables": present,
        "instances": {k: v for k, v in paths.items()},
        "statement_timeout_ms": 30000,
        "n_gold_questions": len(gold),
        "n_usable": len(results),
        "n_excluded": len(excluded),
        "rl_dataset_sha256": hashlib.sha256(RL.read_bytes()).hexdigest(),
    }
    (HERE / "endpoint_meta_synthea_remote.json").write_text(json.dumps(meta, indent=2))
    reasons = {}
    for v in excluded.values():
        k = "non-discriminative" if "identical" in v else ("empty" if "empty" in v else "error")
        reasons[k] = reasons.get(k, 0) + 1
    print(
        json.dumps(
            {
                "n_usable": len(results),
                "n_excluded": len(excluded),
                "reasons": reasons,
                "cdm_source": src,
                "n_concept": n_concept,
            }
        )
    )


if __name__ == "__main__":
    main()
