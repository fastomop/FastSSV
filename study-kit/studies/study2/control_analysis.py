"""Study 2 post-hoc controls (PROTOCOL.md amendment 2026-10-10, R1-R4): revision counts, exact McNemar tests,
the language-model critic's flagging and rule citations, re-run reproducibility, and full-schema repairs.

analyze_study2.py gives arm rates and cluster-bootstrap contrasts; this adds what it does not report:
- per arm: queries revised, correct round-0 drafts sent back, repaired / broken, revision calls;
- exact McNemar p for the control contrasts;
- A3L critic: rule ids cited that are not in the evaluated catalogue (release tag `study1`, loaded from git so the
  later warning-tier redesign cannot change the answer), split into miscategorised real rules and invented ids;
- per-question agreement of the re-run A1/A3 with the confirmatory runs;
- full-schema A3 repairs that followed a FastSSV report, and how many of those reports had no schema/parse finding.

Usage: uv run --frozen --no-sync python studies/study2/control_analysis.py [--results DIR] [--catalogue current]
`--results results_r4 --catalogue current` analyses the replication on the revised rule set, whose critic prompt
listed the working-tree catalogue rather than the `study1` tag.
"""

from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
import tarfile
import tempfile
from io import BytesIO
from math import comb
from pathlib import Path

HERE = Path(__file__).parent
REPO = HERE.parent.parent
FROZEN_TAG = "study1"
FINDING_RE = re.compile(r"\[(?:error|warning)\]\s+([a-z_]+\.[a-z0-9_]+)")
NON_SEMANTIC = ("data_quality.schema_validation", "parse.")


def load(path: Path) -> list[dict]:
    with open(path) as f:
        return [json.loads(line) for line in f]


def mcnemar(b: int, c: int) -> float:
    n, k = b + c, min(b, c)
    return min(1.0, 2 * sum(comb(n, i) for i in range(k + 1)) / 2**n) if n else 1.0


def frozen_catalogue() -> set[str]:
    """Rule ids registered at the frozen tag, read from a git archive of that tag's source."""
    archive = subprocess.run(["git", "archive", FROZEN_TAG, "src"], cwd=REPO, capture_output=True, check=True).stdout
    with tempfile.TemporaryDirectory() as tmp:
        with tarfile.open(fileobj=BytesIO(archive)) as tar:
            tar.extractall(tmp, filter="data")
        code = (
            "import json; from fastssv.core.registry import get_all_rules as g; r = g(); "
            "r = r.values() if isinstance(r, dict) else r; print(json.dumps(sorted(x.rule_id for x in r)))"
        )
        out = subprocess.run(
            [sys.executable, "-I", "-c", f"import sys; sys.path.insert(0, {str(Path(tmp) / 'src')!r}); {code}"],
            capture_output=True,
            text=True,
            check=True,
        ).stdout
    return set(json.loads(out))


def arm_counts(records: list[dict], arm: str) -> dict[str, int]:
    rs = [r for r in records if r["arm"] == arm]
    revised = [r for r in rs if r["n_rounds"] > 0]
    return {
        "questions": len(rs),
        "correct": sum(r["final_correct_all"] for r in rs),
        "revised": len(revised),
        "correct_drafts": sum(r["round0_correct_all"] for r in rs),
        "correct_drafts_sent_back": sum(r["round0_correct_all"] for r in revised),
        "repaired": sum(not r["round0_correct_all"] and r["final_correct_all"] for r in revised),
        "broken": sum(r["round0_correct_all"] and not r["final_correct_all"] for r in revised),
        "revision_calls": sum(r["n_rounds"] for r in rs),
    }


def paired(records: list[dict], x: str, y: str) -> str:
    by = {(r["arm"], r["question_id"]): r["final_correct_all"] for r in records}
    qs = [q for a, q in by if a == x and (y, q) in by]
    b = sum(by[(x, q)] and not by[(y, q)] for q in qs)
    c = sum(by[(y, q)] and not by[(x, q)] for q in qs)
    return f"| {x} − {y} | {b}/{c} | {mcnemar(b, c):.2g} |"


def current_catalogue() -> set[str]:
    from fastssv.core.registry import get_all_rules

    rules = get_all_rules()
    return {r.rule_id for r in (rules.values() if isinstance(rules, dict) else rules)}


def critic_citations(records: list[dict], catalogue: set[str], label: str) -> None:
    by_name: dict[str, set[str]] = {}
    for rid in catalogue:
        by_name.setdefault(rid.split(".", 1)[-1], set()).add(rid)
    unknown: dict[str, int] = {}
    for r in records:
        if r["arm"] != "A3L":
            continue
        for rd in r["rounds"]:
            for rid in re.findall(r'"rule_id"\s*:\s*"([^"]+)"', (rd.get("critic") or {}).get("raw") or ""):
                if rid not in catalogue:
                    unknown[rid] = unknown.get(rid, 0) + 1
    print(f"\nCritic rule ids not in the {label} catalogue: {sum(unknown.values())} citations, {len(unknown)} ids\n")
    print("| Cited id | Citations | Catalogue rule with that name |\n|---|---|---|")
    for rid, n in sorted(unknown.items(), key=lambda kv: -kv[1]):
        real = ", ".join(sorted(by_name.get(rid.split(".", 1)[-1], ()))) or "none (invented)"
        print(f"| `{rid}` | {n} | {real} |")


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--results", default="results", help="results directory under studies/study2")
    ap.add_argument("--catalogue", choices=("frozen", "current"), default="frozen")
    args = ap.parse_args()
    results = HERE / args.results
    control = results / "rebuttal" / "control"
    schema_full = results / "rebuttal" / "schema_full" / "synthea-remote" / "gpt-4.1-azure" / "records.jsonl"
    if args.catalogue == "frozen":
        catalogue, label = frozen_catalogue(), f"`{FROZEN_TAG}`"
    else:
        catalogue, label = current_catalogue(), "working-tree"
    print(f"Catalogue: {len(catalogue)} rules ({label})")

    gpt = load(control / "synthea-remote" / "gpt-4.1-azure" / "records.jsonl")
    print("\n## GPT-4.1 · Synthea, control arms\n")
    print("| Arm | Correct | Revised | Correct drafts sent back | Repaired / broken | Revision calls |")
    print("|---|---|---|---|---|---|")
    for arm in ("A1", "A3", "A3c", "A1r", "A3L"):
        c = arm_counts(gpt, arm)
        print(
            f"| {arm} | {c['correct']}/{c['questions']} | {c['revised']} | "
            f"{c['correct_drafts_sent_back']}/{c['correct_drafts']} | {c['repaired']} / {c['broken']} | {c['revision_calls']} |"
        )
    print("\n| Contrast | Discordant (b/c) | Exact McNemar p |\n|---|---|---|")
    for x, y in (
        ("A3", "A1"),
        ("A3", "A3c"),
        ("A3c", "A1"),
        ("A3", "A1r"),
        ("A1r", "A1"),
        ("A3", "A3L"),
        ("A3L", "A1"),
    ):
        print(paired(gpt, x, y))
    critic_citations(gpt, catalogue, label)

    print("\n## Re-run reproducibility (per-question final outcome vs the confirmatory run)\n")
    print("| Run | A1 | A3 |\n|---|---|---|")
    for ep, model in (("mimic", "qwen3.5-9b"), ("synthea-remote", "qwen3.5-9b"), ("synthea-remote", "gpt-4.1-azure")):
        if not (control / ep / model / "records.jsonl").exists():
            continue
        conf = {
            (r["arm"], r["question_id"]): r["final_correct_all"] for r in load(results / ep / model / "records.jsonl")
        }
        rerun = {
            (r["arm"], r["question_id"]): r["final_correct_all"] for r in load(control / ep / model / "records.jsonl")
        }
        cells = []
        for arm in ("A1", "A3"):
            keys = [k for k in rerun if k[0] == arm and k in conf]
            cells.append(f"{sum(rerun[k] == conf[k] for k in keys)}/{len(keys)}")
        print(f"| {model} · {ep} | {cells[0]} | {cells[1]} |")

    full = load(schema_full)
    c = arm_counts(full, "A3")
    after_report = semantic_only = 0
    for r in full:
        if r["arm"] != "A3" or r["round0_correct_all"] or not r["final_correct_all"]:
            continue
        ids = [i for rd in r["rounds"][1:] for i in FINDING_RE.findall(rd.get("feedback", ""))]
        if ids:
            after_report += 1
            semantic_only += not any(i.startswith(NON_SEMANTIC) for i in ids)
    print(
        f"\n## GPT-4.1 · Synthea, full column listing\n\nA3 repaired {c['repaired']} and broke {c['broken']}; "
        f"{after_report} repairs followed a FastSSV report, {semantic_only} of them with no schema or parse finding."
    )


if __name__ == "__main__":
    main()
