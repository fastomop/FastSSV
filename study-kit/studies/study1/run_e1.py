"""E1 — headline figures on the agent trace corpus (PROTOCOL.md §5/E1).

Validates each dataset entry individually via the Python API (entry = unit of
analysis, IDs preserved). Writes raw per-entry results to
studies/study1/results/E1_headline_ai_corpus/raw/entries.jsonl and tracked
tables to studies/study1/results/E1_headline_ai_corpus/.

Usage: uv run --frozen --no-sync python studies/study1/run_e1.py [--limit N]
"""

from __future__ import annotations

import argparse
import collections
import csv
import json
import sys
from pathlib import Path

import os

# FASTSSV_RESULTS_ROOT lets a re-run write beside, never over, an earlier run.
RESULTS_ROOT = Path(os.environ.get("FASTSSV_RESULTS_ROOT", Path(__file__).parent / "results"))

sys.path.insert(0, str(Path(__file__).parent))
from analysis_lib import is_syntactic, run_meta, template_key  # noqa: E402

import fastssv  # noqa: E402

DATASET = Path(__file__).parent / "corpus" / "agent" / "run_omop_query_dataset.json"
OUT_DIR = RESULTS_ROOT / "E1_headline_ai_corpus"
RAW_DIR = OUT_DIR / "raw"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--limit", type=int, default=None, help="smoke-test on first N entries")
    args = ap.parse_args()

    entries = json.loads(DATASET.read_text())
    if args.limit:
        entries = entries[: args.limit]

    RAW_DIR.mkdir(parents=True, exist_ok=True)
    OUT_DIR.mkdir(parents=True, exist_ok=True)

    by_cat: collections.Counter = collections.Counter()
    by_rule: collections.Counter = collections.Counter()
    n_any = n_error = n_semantic = 0
    total_violations = 0
    rows = []

    with open(RAW_DIR / "entries.jsonl", "w") as raw:
        for i, e in enumerate(entries):
            sql = e["sql_query"]
            violations = fastssv.validate_sql_structured(sql, dialect="auto")
            vlist = [{"rule_id": v.rule_id, "severity": v.severity.value, "message": v.message} for v in violations]
            rec = {"id": e.get("id", i), "template": template_key(sql), "n_violations": len(vlist), "violations": vlist}
            raw.write(json.dumps(rec) + "\n")

            total_violations += len(vlist)
            if vlist:
                n_any += 1
            if any(v["severity"] == "error" for v in vlist):
                n_error += 1
            if any(not is_syntactic(v["rule_id"]) for v in vlist):
                n_semantic += 1
            for v in vlist:
                by_rule[v["rule_id"]] += 1
                by_cat[v["rule_id"].split(".")[0]] += 1
            rows.append(
                {
                    "id": rec["id"],
                    "n_violations": len(vlist),
                    "any_error": int(any(v["severity"] == "error" for v in vlist)),
                    "any_semantic": int(any(not is_syntactic(v["rule_id"]) for v in vlist)),
                }
            )
            if (i + 1) % 1000 == 0:
                print(f"[{i + 1}/{len(entries)}]", flush=True)

    n = len(entries)
    sem_violations = sum(c for r, c in by_rule.items() if not is_syntactic(r))
    with open(RAW_DIR / "entries.jsonl") as fh:
        unique_templates = len({r["template"] for r in map(json.loads, fh)})
    headline = {
        "entries": n,
        "entries_flagged_any": n_any,
        "pct_flagged_any": round(100 * n_any / n, 1),
        "entries_flagged_error": n_error,
        "pct_flagged_error": round(100 * n_error / n, 1),
        "entries_flagged_semantic": n_semantic,
        "pct_flagged_semantic": round(100 * n_semantic / n, 1),
        "total_violations": total_violations,
        "pct_violations_semantic": round(100 * sem_violations / total_violations, 1) if total_violations else 0.0,
        "unique_templates": unique_templates,
    }
    (OUT_DIR / "headline.json").write_text(json.dumps(headline, indent=2))

    with open(OUT_DIR / "per_category.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["category", "violations", "share_pct"])
        for c, cnt in by_cat.most_common():
            w.writerow([c, cnt, round(100 * cnt / total_violations, 2)])
    with open(OUT_DIR / "top_rules.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["rule_id", "violations"])
        for r, cnt in by_rule.most_common(25):
            w.writerow([r, cnt])
    with open(OUT_DIR / "entries_summary.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["id", "n_violations", "any_error", "any_semantic"])
        w.writeheader()
        w.writerows(rows)

    (OUT_DIR / "run_meta.json").write_text(
        json.dumps(
            run_meta([DATASET], {"experiment": "E1", "entries": n, "limit": args.limit, "dialect": "auto"}), indent=2
        )
    )
    print(json.dumps(headline, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
