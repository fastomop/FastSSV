"""E2 — expert-corpus specificity, the Variant B definitive run
(PROTOCOL.md §5/E2).

Runs the frozen CLI over all 35 expert packages (dialect per stratum), stores
raw per-statement reports in studies/study1/results/E2_expert_specificity/raw/,
then computes the
pre-specified tables: per-stratum rates (raw + template-deduplicated, cluster
bootstrap over packages), per-rule propensity, scope-class share, and the
candidate true-positive list for adjudication.

Usage:
  uv run --frozen --no-sync python studies/study1/run_e2.py [--packages A,B]
                                                         [--skip-validate]
--skip-validate reuses existing raw reports and only recomputes the analysis.
"""

from __future__ import annotations

import argparse
import collections
import csv
import json
import random
import shutil
import subprocess
import sys
from pathlib import Path

import os

# FASTSSV_RESULTS_ROOT lets a re-run write beside, never over, an earlier run.
RESULTS_ROOT = Path(os.environ.get("FASTSSV_RESULTS_ROOT", Path(__file__).parent / "results"))

sys.path.insert(0, str(Path(__file__).parent))
from analysis_lib import (  # noqa: E402
    BOOTSTRAP_B,
    REPO,
    SEED,
    expert_corpus_files,
    is_syntactic,
    run_meta,
    scope_table,
    template_key,
)

OUT_DIR = RESULTS_ROOT / "E2_expert_specificity"
RAW_DIR = OUT_DIR / "raw"


def _fastssv_cli() -> list[str]:
    """The console script if the repo venv or PATH has it, else the module in the running interpreter — so the kit
    works under `uv run`, an activated venv, or a plain `python`."""
    venv = REPO / ".venv" / "bin" / "fastssv"
    if venv.exists():
        return [str(venv)]
    found = shutil.which("fastssv")
    return [found] if found else [sys.executable, "-m", "fastssv.cli"]


FASTSSV = _fastssv_cli()


def validate_package(rec: dict) -> Path:
    out = RAW_DIR / f"{rec['package']}.json"
    cmd = [*FASTSSV, "--dialect", rec["dialect"], "--log-level", "ERROR", "--output", str(out), str(rec["path"])]
    print(f"validating {rec['package']} ({rec['stratum']}, {rec['dialect']})", flush=True)
    subprocess.run(cmd, check=False, capture_output=True, text=True)
    if not out.exists():
        raise RuntimeError(f"{rec['package']}: no report produced")
    return out


def load_statements(rec: dict) -> list[dict]:
    d = json.loads((RAW_DIR / f"{rec['package']}.json").read_text())
    stmts = []
    for r in d["results"]:
        viols = (r.get("errors") or []) + (r.get("warnings") or [])
        stmts.append(
            {
                "package": rec["package"],
                "stratum": rec["stratum"],
                "template": template_key(r.get("query", "")),
                "violations": viols,
                "any_violation": bool(viols),
                "any_error": any(v.get("severity") == "error" for v in viols),
                "any_semantic": any(not is_syntactic(v.get("rule_id", "")) for v in viols),
            }
        )
    return stmts


def package_template_counter(stmts: list[dict], outcome: str) -> dict:
    """template -> [outcome_sum, count] for one package's statements."""
    c: dict = {}
    for s in stmts:
        e = c.setdefault(s["template"], [0, 0])
        e[0] += int(bool(s[outcome]))
        e[1] += 1
    return c


def template_rate(counters: list[dict]) -> float:
    merged: dict = {}
    for c in counters:
        for t, (s, n) in c.items():
            e = merged.setdefault(t, [0, 0])
            e[0] += s
            e[1] += n
    if not merged:
        return 0.0
    return sum(s / n for s, n in merged.values()) / len(merged)


def bootstrap_template_rate(pkg_counters: dict, b: int = BOOTSTRAP_B, seed: int = SEED) -> dict:
    keys = sorted(pkg_counters)
    rng = random.Random(seed)
    stats = []
    for _ in range(b):
        stats.append(template_rate([pkg_counters[rng.choice(keys)] for _ in keys]))
    stats.sort()
    return {
        "point": template_rate(list(pkg_counters.values())),
        "ci_low": stats[int(0.025 * b)],
        "ci_high": stats[int(0.975 * b) - 1],
        "clusters": len(keys),
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--packages", default=None, help="comma-separated subset (smoke test)")
    ap.add_argument("--skip-validate", action="store_true")
    args = ap.parse_args()

    corpus = expert_corpus_files()
    if args.packages:
        wanted = set(args.packages.split(","))
        corpus = [c for c in corpus if c["package"] in wanted]

    RAW_DIR.mkdir(parents=True, exist_ok=True)
    OUT_DIR.mkdir(parents=True, exist_ok=True)

    if not args.skip_validate:
        for rec in corpus:
            validate_package(rec)

    all_stmts: list[dict] = []
    for rec in corpus:
        all_stmts.extend(load_statements(rec))

    strata = sorted({s["stratum"] for s in all_stmts})
    with open(OUT_DIR / "per_stratum.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(
            [
                "stratum",
                "packages",
                "statements",
                "templates",
                "stmt_any_violation_rate",
                "stmt_any_error_rate",
                "template_any_violation_rate",
                "ci_low",
                "ci_high",
                "template_any_error_rate",
                "err_ci_low",
                "err_ci_high",
                "template_semantic_rate",
                "discordance_rate",
            ]
        )
        for st in strata:
            stmts = [s for s in all_stmts if s["stratum"] == st]
            pkgs = sorted({s["package"] for s in stmts})
            counters = {
                p: package_template_counter([s for s in stmts if s["package"] == p], "any_violation") for p in pkgs
            }
            boot = bootstrap_template_rate(counters)
            err_counters = {
                p: package_template_counter([s for s in stmts if s["package"] == p], "any_error") for p in pkgs
            }
            err_boot = bootstrap_template_rate(err_counters)
            sem_counters = {
                p: package_template_counter([s for s in stmts if s["package"] == p], "any_semantic") for p in pkgs
            }
            merged: dict = {}
            for c in counters.values():
                for t, (sm, n) in c.items():
                    e = merged.setdefault(t, [0, 0])
                    e[0] += sm
                    e[1] += n
            multi = [v for v in merged.values() if v[1] > 1]
            disc = sum(1 for sm, n in multi if 0 < sm < n) / len(multi) if multi else 0.0
            w.writerow(
                [
                    st,
                    len(pkgs),
                    len(stmts),
                    len(merged),
                    round(sum(s["any_violation"] for s in stmts) / len(stmts), 4),
                    round(sum(s["any_error"] for s in stmts) / len(stmts), 4),
                    round(boot["point"], 4),
                    round(boot["ci_low"], 4),
                    round(boot["ci_high"], 4),
                    round(err_boot["point"], 4),
                    round(err_boot["ci_low"], 4),
                    round(err_boot["ci_high"], 4),
                    round(template_rate(list(sem_counters.values())), 4),
                    round(disc, 4),
                ]
            )

    # ---- per-rule propensity + scope class + candidate TPs -----------------
    rule_counts: collections.Counter = collections.Counter()
    rule_pkgs: dict = collections.defaultdict(set)
    scope_tables: collections.Counter = collections.Counter()
    n_viol = n_scope = 0
    candidates = []
    for s in all_stmts:
        for v in s["violations"]:
            rid = v.get("rule_id", "?")
            n_viol += 1
            rule_counts[rid] += 1
            rule_pkgs[rid].add(s["package"])
            t = scope_table(v)
            if t is not None:
                n_scope += 1
                scope_tables[t] += 1
            elif not is_syntactic(rid):
                candidates.append(
                    {
                        "package": s["package"],
                        "stratum": s["stratum"],
                        "rule_id": rid,
                        "severity": v.get("severity"),
                        "message": (v.get("issue") or v.get("message") or "")[:220],
                    }
                )

    with open(OUT_DIR / "per_rule.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["rule_id", "violations", "packages", "share_pct"])
        for rid, cnt in rule_counts.most_common():
            w.writerow([rid, cnt, len(rule_pkgs[rid]), round(100 * cnt / n_viol, 2)])

    with open(OUT_DIR / "scope_class.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["metric", "value"])
        w.writerow(["total_violations", n_viol])
        w.writerow(["scope_class_violations", n_scope])
        w.writerow(["scope_class_share_pct", round(100 * n_scope / n_viol, 2) if n_viol else 0])
        w.writerow(["top_tables", "; ".join(f"{t}:{c}" for t, c in scope_tables.most_common(15))])

    with open(OUT_DIR / "candidate_true_positives.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["package", "stratum", "rule_id", "severity", "message"])
        w.writeheader()
        w.writerows(candidates)

    (OUT_DIR / "run_meta.json").write_text(
        json.dumps(
            run_meta(
                [c["path"] for c in corpus],
                {"experiment": "E2", "packages": len(corpus), "statements": len(all_stmts), "subset": args.packages},
            ),
            indent=2,
        )
    )

    print(
        f"E2 done: {len(corpus)} packages, {len(all_stmts)} statements, "
        f"{n_viol} violations ({n_scope} scope-class), "
        f"{len(candidates)} candidate TPs -> {OUT_DIR}"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
