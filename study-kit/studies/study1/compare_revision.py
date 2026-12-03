"""Frozen (study1-freeze) vs revised validator: side-by-side headline, per-rule and E3 recall tables.

Usage: uv run --frozen --no-sync python studies/study1/compare_revision.py <frozen_results_dir> <revised_results_dir>

Frozen rule ids are translated through the revision's rule_id_map_r<N>.json (old id -> current id, or null when the
rule was retired without a successor) so each row compares the same check; a retired rule's findings show as "(retired) <old id>".
"""

from __future__ import annotations

import csv
import json
import os
import sys
from collections import Counter
from pathlib import Path

# The map that matches the revised run being compared; FASTSSV_RULE_ID_MAP selects another revision's map.
RULE_ID_MAP = json.loads((Path(__file__).parent / os.environ.get("FASTSSV_RULE_ID_MAP", "rule_id_map_r4.json")).read_text())


def current_id(rule_id: str) -> str:
    if rule_id not in RULE_ID_MAP:
        return rule_id
    return RULE_ID_MAP[rule_id] or f"(retired) {rule_id}"


def e1_rules(root: Path) -> tuple[int, Counter, Counter]:
    n, by_rule, any_err = 0, Counter(), Counter()
    with open(root / "E1_headline_ai_corpus" / "raw" / "entries.jsonl") as fh:
        for line in fh:
            d = json.loads(line)
            n += 1
            seen = set()
            for v in d["violations"]:
                if v.get("severity") == "error":
                    seen.add(current_id(v["rule_id"]))
            for r in seen:
                by_rule[r] += 1
            if seen:
                any_err["entries_with_error"] += 1
    return n, by_rule, any_err


def e2_rules(root: Path) -> tuple[int, Counter, Counter]:
    seen_stmts, by_rule, any_err = set(), Counter(), Counter()
    for path in sorted((root / "E2_expert_specificity" / "raw").glob("*.json")):
        with open(path) as fh:
            for s in json.load(fh)["results"]:
                q = s["query"]
                if q in seen_stmts:
                    continue
                seen_stmts.add(q)
                # Translated per statement so two frozen rules merged into one count once.
                rules = {current_id(v.get("rule_id")) for v in (s.get("errors") or [])}
                for r in rules:
                    by_rule[r] += 1
                if rules:
                    any_err["statements_with_error"] += 1
    return len(seen_stmts), by_rule, any_err


def e3_recall(root: Path) -> dict[str, str]:
    p = root / "E3_mutation_benchmark" / "recall.csv"
    if not p.exists():
        return {}
    with open(p) as fh:
        return {r[list(r)[0]]: r for r in csv.DictReader(fh)}


def main() -> None:
    frozen, revised = Path(sys.argv[1]), Path(sys.argv[2])
    for name, fn in (
        ("E1 agent entries (error-tier, per entry)", e1_rules),
        ("E2 expert distinct statements (error-tier)", e2_rules),
    ):
        n0, r0, a0 = fn(frozen)
        n1, r1, a1 = fn(revised)
        print(f"\n### {name}: n={n0} → {n1}; with ≥1 error: {sum(a0.values())} → {sum(a1.values())}\n")
        print("| rule | frozen | revised | Δ |\n|---|---|---|---|")
        for rule in sorted(set(r0) | set(r1), key=lambda r: -(r0[r] + r1[r])):
            if r0[rule] != r1[rule] or r0[rule] >= 20:
                print(f"| {rule} | {r0[rule]} | {r1[rule]} | {r1[rule] - r0[rule]:+d} |")
    e0, e1 = e3_recall(frozen), e3_recall(revised)
    if e0 and e1:
        print("\n### E3 mutation recall\n")
        cols = [c for c in next(iter(e1.values())) if c != list(next(iter(e1.values())))[0]]
        print("| mutator | frozen | revised |\n|---|---|---|")
        for m in sorted(set(e0) | set(e1)):
            f = ", ".join(f"{c}={e0[m][c]}" for c in cols if m in e0 and c in e0[m]) if m in e0 else "—"
            r = ", ".join(f"{c}={e1[m][c]}" for c in cols if m in e1 and c in e1[m]) if m in e1 else "—"
            print(f"| {m} | {f} | {r} |")


if __name__ == "__main__":
    main()
