"""Study 2 endpoint build (PROTOCOL.md §2).

Creates, on the local synthea-postgres server (never touching `gold`):
  s2_base       — TEMPLATE gold, with concept_synonym.concept_synonym_name
                  retyped INTEGER→TEXT (loader defect; table is empty).
  s2_inst_1..K  — TEMPLATE s2_base, each with a seeded 30% person subsample
                  removed (all person_id-bearing tables; FK checks off on
                  the clone via session_replication_role).
Re-derives every gold result on s2_base and each instance and writes
gold_results.json + endpoint_meta.json (row counts, sha256 of pg_dump
schema+data per DB). Questions whose gold query fails or is empty on any DB
are listed under `excluded` with the reason.

Usage: uv run --no-project --with 'psycopg[binary]' python studies/study2/build_endpoint.py [--rebuild]
       ... --endpoint mimic | --endpoint mimic-duckdb (add --with duckdb; run on the host holding the file)
"""

from __future__ import annotations

import argparse
import hashlib
import json
import subprocess
import sys
from datetime import datetime
from pathlib import Path

import psycopg

HERE = Path(__file__).parent
RL = HERE / "corpus" / "rl_dataset.json"
DSN = "postgresql://USER:PASSWORD@localhost:5432/{db}"
K, DROP_FRAC, SEED0 = 5, 0.30, 20260901
PERSON_TABLES = [  # children before parents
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
    return psycopg.connect(DSN.format(db=db), autocommit=True)


def db_exists(cur, name: str) -> bool:
    cur.execute("select 1 from pg_database where datname=%s", (name,))
    return cur.fetchone() is not None


def norm(rows) -> list[str]:
    return sorted(json.dumps([None if v is None else str(v) for v in row]) for row in rows)


def dump_sha(db: str) -> str:
    out = subprocess.run(
        ["docker", "exec", "synthea-postgres", "pg_dump", "-U", "root", "--no-owner", db],
        capture_output=True,
        check=True,
    ).stdout
    return hashlib.sha256(out).hexdigest()


MIMIC_DSN = "postgresql://USER:PASSWORD@DB_HOST:5433/mimic_iv"


def build_mimic() -> None:
    """MIMIC-IV endpoint: remote, read-only, single instance (chance agreement 0.006 on non-zero gold).
    Gold results re-derived with a 60 s cap; questions with a timeout, error, empty or all-zero gold are excluded."""
    con = psycopg.connect(MIMIC_DSN, autocommit=True)
    cur = con.cursor()
    cur.execute("set search_path to public")
    cur.execute("set default_transaction_read_only = on")
    cur.execute("set statement_timeout = 60000")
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
    results, excluded = {}, {}
    for qid, g in gold.items():
        try:
            cur.execute(g["gold_sql"])
            rows = norm(cur.fetchall())
        except Exception as e:  # noqa: BLE001
            con.rollback()
            excluded[qid] = f"mimic: {str(e).splitlines()[0][:120]}"
            continue
        if not rows or rows == ['["0"]']:
            excluded[qid] = "mimic: empty or zero gold result"
            continue
        results[qid] = {**g, "gold_rows": {"mimic": rows}}
    (HERE / "gold_results_mimic.json").write_text(json.dumps({"questions": results, "excluded": excluded}, indent=1))
    cur.execute("select cdm_source_name, cdm_version, vocabulary_version from cdm_source limit 1")
    src = cur.fetchone()
    counts = {}
    for t in ("person", "drug_exposure", "condition_occurrence", "observation_period", "concept"):
        cur.execute("select reltuples::bigint from pg_class where relname=%s", (t,))
        counts[t] = cur.fetchone()[0]
    meta = {
        "date": datetime.now().isoformat(timespec="seconds"),
        "endpoint": "mimic",
        "dsn_host": "DB_HOST:5433/mimic_iv",
        "cdm_source": src,
        "row_estimates": counts,
        "statement_timeout_ms": 60000,
        "instances": [],
        "n_gold_questions": len(gold),
        "n_usable": len(results),
        "n_excluded": len(excluded),
        "rl_dataset_sha256": hashlib.sha256(RL.read_bytes()).hexdigest(),
    }
    (HERE / "endpoint_meta_mimic.json").write_text(json.dumps(meta, indent=2))
    reasons = {}
    for v in excluded.values():
        k = "timeout" if "timeout" in v else ("empty/zero" if "empty" in v else "error")
        reasons[k] = reasons.get(k, 0) + 1
    print(json.dumps({"n_usable": len(results), "n_excluded": len(excluded), "reasons": reasons, "cdm_source": src}))


def build_mimic_duckdb() -> None:
    """The MIMIC-IV OMOP ETL output queried in place from its DuckDB file (run on the host that holds it; no row
    leaves it). Same procedure and exclusions as build_mimic(); DuckDB has no statement_timeout, so a timer
    interrupts the connection after 60 s."""
    import os
    import threading

    import duckdb

    path = os.environ.get("FASTSSV_S2_MIMIC_DUCKDB", "~/orin/mimic_to_omop.duckdb")
    con = duckdb.connect(path, read_only=True)
    con.execute("SET memory_limit = '12GB'")
    con.execute("SET search_path = 'omop_gold,athena'")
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
    results, excluded = {}, {}
    for qid, g in gold.items():
        timer = threading.Timer(60, con.interrupt)
        timer.start()
        try:
            rows = norm(con.execute(g["gold_sql"]).fetchall())
        except duckdb.InterruptException:
            excluded[qid] = "mimic: statement timeout (60 s)"
            continue
        except Exception as e:  # noqa: BLE001
            excluded[qid] = f"mimic: {str(e).splitlines()[0][:120]}"
            continue
        finally:
            timer.cancel()
        if not rows or rows == ['["0"]']:
            excluded[qid] = "mimic: empty or zero gold result"
            continue
        results[qid] = {**g, "gold_rows": {"mimic": rows}}
    (HERE / "gold_results_mimic_duckdb.json").write_text(
        json.dumps({"questions": results, "excluded": excluded}, indent=1)
    )
    src = con.execute("select cdm_source_name, cdm_version, vocabulary_version from cdm_source limit 1").fetchone()
    counts = {
        t: con.execute(f"select count(*) from {t}").fetchone()[0]
        for t in ("person", "drug_exposure", "condition_occurrence", "observation_period", "concept")
    }
    st = os.stat(path)
    meta = {
        "date": datetime.now().isoformat(timespec="seconds"),
        "endpoint": "mimic-duckdb",
        "engine": f"duckdb {duckdb.__version__}",
        "source_file": {"path": path, "bytes": st.st_size, "mtime": datetime.fromtimestamp(st.st_mtime).isoformat()},
        "search_path": "omop_gold,athena",
        "cdm_source": list(src),
        "row_counts": counts,
        "statement_timeout_ms": 60000,
        "instances": [],
        "n_gold_questions": len(gold),
        "n_usable": len(results),
        "n_excluded": len(excluded),
        "rl_dataset_sha256": hashlib.sha256(RL.read_bytes()).hexdigest(),
    }
    (HERE / "endpoint_meta_mimic_duckdb.json").write_text(json.dumps(meta, indent=2))
    reasons = {}
    for v in excluded.values():
        k = "timeout" if "timeout" in v else ("empty/zero" if "empty" in v else "error")
        reasons[k] = reasons.get(k, 0) + 1
    print(json.dumps({"n_usable": len(results), "n_excluded": len(excluded), "reasons": reasons, "cdm_source": src}))


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--rebuild", action="store_true", help="drop and recreate s2_* databases")
    ap.add_argument("--endpoint", choices=["synthea", "mimic", "mimic-duckdb"], default="synthea")
    args = ap.parse_args()
    if args.endpoint == "mimic":
        build_mimic()
        return
    if args.endpoint == "mimic-duckdb":
        build_mimic_duckdb()
        return

    admin = connect("gold").cursor()
    names = ["s2_base"] + [f"s2_inst_{i}" for i in range(1, K + 1)]
    if args.rebuild:
        for n in reversed(names):
            admin.execute(f"drop database if exists {n}")
    if any(db_exists(admin, n) for n in names) and not args.rebuild:
        sys.exit("s2_* databases already exist; pass --rebuild to recreate")

    admin.execute("create database s2_base template gold")
    with connect("s2_base") as base_conn:  # closed before templating: CREATE DATABASE needs no other sessions
        base = base_conn.cursor()
        base.execute("select count(*) from concept_synonym")
        assert base.fetchone()[0] == 0, "concept_synonym is not empty; retype needs a real migration"
        base.execute("alter table concept_synonym alter column concept_synonym_name type text")

    for i in range(1, K + 1):
        admin.execute(f"create database s2_inst_{i} template s2_base")
        cur = connect(f"s2_inst_{i}").cursor()
        cur.execute("set session_replication_role = replica")
        cur.execute("select setseed(%s)", ((SEED0 + i) % 10_000 / 10_000,))
        cur.execute(
            "create temp table drop_p as select person_id from person order by random() "
            "limit (select ceil(count(*) * %s) from person)",
            (DROP_FRAC,),
        )
        for t in PERSON_TABLES:
            cur.execute(f"delete from {t} where person_id in (select person_id from drop_p)")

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
    results, excluded = {}, {}
    cursors = {n: connect(n).cursor() for n in names}
    for qid, g in gold.items():
        per_db = {}
        for n, cur in cursors.items():
            try:
                cur.execute(g["gold_sql"])
                rows = cur.fetchall()
            except Exception as e:  # noqa: BLE001
                excluded[qid] = f"{n}: {str(e).splitlines()[0][:120]}"
                break
            if not rows:
                excluded[qid] = f"{n}: empty gold result"
                break
            per_db[n] = norm(rows)
        else:
            if len({json.dumps(v) for v in per_db.values()}) == 1:
                excluded[qid] = "gold result identical on all instances (non-discriminative)"
            else:
                results[qid] = {**g, "gold_rows": per_db}
    (HERE / "gold_results.json").write_text(json.dumps({"questions": results, "excluded": excluded}, indent=1))

    counts = {}
    for n, cur in cursors.items():
        cur.execute("select count(*) from person")
        counts[n] = {"person": cur.fetchone()[0]}
        cur.execute("select count(*) from drug_exposure")
        counts[n]["drug_exposure"] = cur.fetchone()[0]
    meta = {
        "date": datetime.now().isoformat(timespec="seconds"),
        "K": K,
        "drop_frac": DROP_FRAC,
        "seed0": SEED0,
        "person_tables": PERSON_TABLES,
        "counts": counts,
        "pg_dump_sha256": {n: dump_sha(n) for n in names},
        "n_gold_questions": len(gold),
        "n_usable": len(results),
        "n_excluded": len(excluded),
        "rl_dataset_sha256": hashlib.sha256(RL.read_bytes()).hexdigest(),
    }
    (HERE / "endpoint_meta.json").write_text(json.dumps(meta, indent=2))
    print(json.dumps({k: meta[k] for k in ("counts", "n_gold_questions", "n_usable", "n_excluded")}, indent=1))
    reasons = {}
    for v in excluded.values():
        reasons[v.split(":")[0] if ":" in v else v] = reasons.get(v.split(":")[0] if ":" in v else v, 0) + 1
    print("exclusion reasons:", reasons)


if __name__ == "__main__":
    main()
