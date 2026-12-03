"""E4 — baselines and ablation (PROTOCOL.md §5/E4).

Part 1 (analytic ablation, no new validator runs): syntactic-only (`parse.*`)
flag rates vs the full rule set, derived from E1 and E3 raw outputs.

Part 2 (generic-linter baseline): sqlfluff (pinned, postgres dialect, raw
templater, default rules) on (a) the full E3 mutation corpus and (b) a
2,000-statement expert sample (seed 20260823). Reports any-finding rates and
the distribution of sqlfluff rule codes; semantic correspondence to seeded
errors is assessed by rule-code mapping.

Usage: uv run --frozen --no-sync python studies/study1/run_e4.py [--limit N]
--limit caps files per sqlfluff corpus (smoke test).
"""

from __future__ import annotations

import argparse
import collections
import csv
import json
import random
import subprocess
import sys
from pathlib import Path

import os

# FASTSSV_RESULTS_ROOT lets a re-run write beside, never over, an earlier run.
RESULTS_ROOT = Path(os.environ.get("FASTSSV_RESULTS_ROOT", Path(__file__).parent / "results"))

sys.path.insert(0, str(Path(__file__).parent))
from analysis_lib import SEED, expert_corpus_files, is_syntactic, run_meta  # noqa: E402

RESULTS = RESULTS_ROOT
E1_RAW = RESULTS / "E1_headline_ai_corpus" / "raw" / "entries.jsonl"
E2_RAW = RESULTS / "E2_expert_specificity" / "raw"
E3_RAW = RESULTS / "E3_mutation_benchmark" / "raw" / "mutations.jsonl"
OUT_DIR = RESULTS / "E4_baselines_ablation"
RAW_DIR = OUT_DIR / "raw"

SQLFLUFF_VERSION = "4.3.0"
EXPERT_SAMPLE_N = 2000

# sqlfluff codes that could plausibly correspond to a seeded SEMANTIC error.
# sqlfluff's rule set is layout/style/reference-oriented; no code checks OMOP
# semantics. RF-class (references) codes are the closest and are counted as
# "plausible" to bias in sqlfluff's favour.
PLAUSIBLE_SEMANTIC_PREFIXES = ("RF",)


def ablation() -> list[dict]:
    rows = []
    n = any_full = any_syn = 0
    with open(E1_RAW) as f:
        for line in f:
            r = json.loads(line)
            rids = [v["rule_id"] for v in r["violations"]]
            n += 1
            any_full += bool(rids)
            any_syn += any(is_syntactic(x) for x in rids)
    rows.append(
        {
            "corpus": "agent_trace (E1)",
            "units": n,
            "full_ruleset_flag_rate": round(any_full / n, 4),
            "syntactic_only_flag_rate": round(any_syn / n, 4),
        }
    )

    n = any_full = any_syn = 0
    with open(E3_RAW) as f:
        for line in f:
            r = json.loads(line)
            n += 1
            any_full += bool(r["rule_ids"]) or r["any_flag"]
            any_syn += any(is_syntactic(x) for x in r["rule_ids"])
    rows.append(
        {
            "corpus": "mutation_corpus (E3)",
            "units": n,
            "full_ruleset_flag_rate": round(any_full / n, 4),
            "syntactic_only_flag_rate": round(any_syn / n, 4),
        }
    )
    return rows


def write_corpus_dir(name: str, queries: list[tuple[str, str]]) -> Path:
    d = RAW_DIR / name
    d.mkdir(parents=True, exist_ok=True)
    for qid, sql in queries:
        (d / f"{qid}.sql").write_text(sql + ("\n" if not sql.endswith("\n") else ""))
    return d


def sqlfluff_lint(directory: Path) -> dict:
    """filepath -> list of rule codes."""
    cmd = [
        "uvx",
        f"sqlfluff@{SQLFLUFF_VERSION}",
        "lint",
        "--dialect",
        "postgres",
        "--templater",
        "raw",
        "--format",
        "json",
        "--nofail",
        str(directory),
    ]
    res = subprocess.run(cmd, capture_output=True, text=True)
    out: dict = {}
    try:
        for entry in json.loads(res.stdout):
            out[Path(entry["filepath"]).stem] = [v.get("code", "?") for v in entry.get("violations", [])]
    except json.JSONDecodeError:
        raise RuntimeError(f"sqlfluff output unparseable: {res.stdout[:300]} / {res.stderr[:300]}")
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--limit", type=int, default=None)
    args = ap.parse_args()
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    RAW_DIR.mkdir(parents=True, exist_ok=True)

    abl = ablation()
    with open(OUT_DIR / "ablation.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(abl[0].keys()))
        w.writeheader()
        w.writerows(abl)
    print("ablation:", abl, flush=True)

    mutations = []
    with open(E3_RAW) as f:
        for i, line in enumerate(f):
            r = json.loads(line)
            mutations.append((f"m{i:05d}_{r['mutator']}", r["mutated"], r["mutator"]))
    if args.limit:
        mutations = mutations[: args.limit]

    stmts = []
    for rec in expert_corpus_files():
        d = json.loads((E2_RAW / f"{rec['package']}.json").read_text())
        for j, r in enumerate(d["results"]):
            stmts.append((f"{rec['package']}_{j:05d}", r.get("query", "")))
    rng = random.Random(SEED)
    expert_sample = rng.sample(sorted(stmts), min(EXPERT_SAMPLE_N, len(stmts)))
    if args.limit:
        expert_sample = expert_sample[: args.limit]

    mut_dir = write_corpus_dir("sqlfluff_mutations", [(q, s) for q, s, _ in mutations])
    exp_dir = write_corpus_dir("sqlfluff_expert", expert_sample)

    rows, code_counter = [], collections.Counter()
    for label, d, total in [
        ("mutation_corpus", mut_dir, len(mutations)),
        ("expert_sample", exp_dir, len(expert_sample)),
    ]:
        print(f"sqlfluff on {label} ({total} files)...", flush=True)
        findings = sqlfluff_lint(d)
        any_f = sum(1 for codes in findings.values() if codes)
        plaus = sum(1 for codes in findings.values() if any(c.startswith(PLAUSIBLE_SEMANTIC_PREFIXES) for c in codes))
        for codes in findings.values():
            code_counter.update(codes)
        rows.append(
            {
                "corpus": label,
                "files": total,
                "any_finding_rate": round(any_f / total, 4) if total else 0,
                "plausible_semantic_rate": round(plaus / total, 4) if total else 0,
            }
        )
        (RAW_DIR / f"sqlfluff_{label}.json").write_text(json.dumps(findings))

    mut_findings = json.loads((RAW_DIR / "sqlfluff_mutation_corpus.json").read_text())
    per_mut: dict = collections.defaultdict(lambda: [0, 0])
    for qid, _, mname in mutations:
        per_mut[mname][1] += 1
        if mut_findings.get(qid):
            per_mut[mname][0] += 1

    with open(OUT_DIR / "sqlfluff_baseline.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        w.writeheader()
        w.writerows(rows)
    with open(OUT_DIR / "sqlfluff_per_mutator.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["mutator", "files", "any_finding_rate"])
        for m, (hit, tot) in sorted(per_mut.items()):
            w.writerow([m, tot, round(hit / tot, 4)])
    with open(OUT_DIR / "sqlfluff_top_codes.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["code", "count"])
        for c, n in code_counter.most_common(20):
            w.writerow([c, n])

    (OUT_DIR / "run_meta.json").write_text(
        json.dumps(
            run_meta(
                [E1_RAW, E3_RAW],
                {
                    "experiment": "E4",
                    "sqlfluff_version": SQLFLUFF_VERSION,
                    "expert_sample_n": len(expert_sample),
                    "mutations": len(mutations),
                    "limit": args.limit,
                },
            ),
            indent=2,
        )
    )
    print(f"E4 done -> {OUT_DIR}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
