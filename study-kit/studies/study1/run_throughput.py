"""E6: validation throughput — how fast the validator clears a corpus, with no database and no network.

Static validation is only useful in a pre-execution or agent loop if it is cheap relative to the query it is
checking. This times the same entry point E1 uses (`fastssv.validate_sql_structured`, dialect="auto") over
both corpora, single-process, after a warm-up pass that pays the registry-import and sqlglot-cache costs so
they are not charged to the first statement.

Writes results/E6_throughput/throughput.json and run_meta.json. It reads the frozen corpora and writes only
under its own directory, so it cannot disturb E1-E5.

Usage: uv run --frozen --no-sync python studies/study1/run_throughput.py [--repeats 3]
"""

from __future__ import annotations

import argparse
import json
import os
import statistics
import sys
import time
from pathlib import Path

HERE = Path(__file__).parent
sys.path.insert(0, str(HERE))
from analysis_lib import run_meta  # noqa: E402

import fastssv  # noqa: E402

RESULTS_ROOT = Path(os.environ.get("FASTSSV_RESULTS_ROOT", HERE / "results"))
OUT = RESULTS_ROOT / "E6_throughput"
AGENT_DATASET = HERE / "corpus" / "agent" / "run_omop_query_dataset.json"
E2_RAW = RESULTS_ROOT / "E2_expert_specificity" / "raw"


def time_pass(statements: list[str]) -> tuple[float, int]:
    """Wall-clock seconds for one pass, and the number of statements that raised nothing."""
    ok = 0
    t0 = time.perf_counter()
    for sql in statements:
        try:
            fastssv.validate_sql_structured(sql, dialect="auto")
            ok += 1
        except Exception:  # noqa: BLE001
            # a statement the validator rejects still consumed time, so it stays in the measurement
            pass
    return time.perf_counter() - t0, ok


def summarize(name: str, statements: list[str], repeats: int) -> dict:
    time_pass(statements[: min(200, len(statements))])  # warm-up: registry import, sqlglot caches
    runs = [time_pass(statements) for _ in range(repeats)]
    secs = [r[0] for r in runs]
    chars = sum(len(s) for s in statements)
    best = min(secs)
    d = {
        "corpus": name,
        "statements": len(statements),
        "total_chars": chars,
        "repeats": repeats,
        "seconds_median": round(statistics.median(secs), 3),
        "seconds_best": round(best, 3),
        "statements_per_second": round(len(statements) / best, 1),
        "ms_per_statement_mean": round(1000 * best / len(statements), 3),
    }
    print(
        f"{name}: {len(statements):,} statements in {best:.2f}s "
        f"({d['statements_per_second']:,.0f}/s, {d['ms_per_statement_mean']:.2f} ms each)"
    )
    return d


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--repeats", type=int, default=3)
    args = ap.parse_args()

    agent = [e["sql_query"] for e in json.loads(AGENT_DATASET.read_text())]
    expert = [
        stmt["query"]
        for path in sorted(E2_RAW.glob("*.json"))
        for stmt in json.loads(path.read_text())["results"]
        if stmt.get("query")
    ]

    OUT.mkdir(parents=True, exist_ok=True)
    results = [summarize("agent", agent, args.repeats), summarize("expert", expert, args.repeats)]
    combined = sum(r["statements"] for r in results) / sum(r["seconds_best"] for r in results)
    print(f"combined: {combined:,.0f} statements/s")

    (OUT / "throughput.json").write_text(
        json.dumps({"per_corpus": results, "combined_statements_per_second": round(combined, 1)}, indent=2)
    )
    (OUT / "run_meta.json").write_text(
        json.dumps(
            run_meta([AGENT_DATASET], {"experiment": "E6", "design": "timing", "repeats": args.repeats}), indent=2
        )
    )


if __name__ == "__main__":
    main()
