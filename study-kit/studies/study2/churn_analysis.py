"""Study 2 churn analysis (PROTOCOL.md §4): why does FastSSV feedback help less than execution feedback?

Per run: (1) what FastSSV reported at round 0 (rules, severities, how often the error tier fired);
(2) A2 transitions correct→wrong / wrong→correct and which rules triggered them; (3) degradations classified as
validator false positive / convention conflict / misapplied advice, using Study 1's per-rule agent-census
precision and the known convention-conflict rules; (4) for questions A1 fixed but A2 did not: the DB error
class and whether FastSSV's report named the same problem.
Usage: uv run --frozen --no-sync python studies/study2/churn_analysis.py results/<ep>/<model>/records.jsonl [...]
"""

from __future__ import annotations

import collections
import csv
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).parent
CONVENTION_RULES = {
    "temporal.observation_period_anchoring",
    "joins.observation_period_join_validation",
    "concept_standardization.standard_concept_enforcement",
}
RULE_RE = re.compile(r"^\[(error|warning)\] ([a-z_]+\.[a-z0-9_]+):", re.M)


def census_precision() -> dict[str, tuple[int, int]]:
    """Study 1 agent census: rule -> (TP, FP)."""
    out: dict[str, list[int]] = collections.defaultdict(lambda: [0, 0])
    with open(HERE.parent / "study1" / "adjudication" / "agent_error_census.csv") as fh:
        for r in csv.DictReader(fh):
            if r["label"] == "true_positive":
                out[r["rule_id"]][0] += 1
            elif r["label"] == "false_positive":
                out[r["rule_id"]][1] += 1
    return {k: (v[0], v[1]) for k, v in out.items()}


def db_error_class(msg: str) -> str:
    m = msg.lower()
    if "does not exist" in m and "column" in m:
        return "missing column"
    if "does not exist" in m and ("relation" in m or "table" in m):
        return "missing table"
    if "operator does not exist" in m or "cannot be compared" in m or "invalid input syntax" in m or "type" in m:
        return "type error"
    if "syntax error" in m:
        return "syntax error"
    if "timeout" in m:
        return "timeout"
    if "ambiguous" in m or "must appear in the group by" in m or "missing from-clause" in m:
        return "semantic SQL error"
    return "other"


def analyze(path: Path) -> None:
    with open(path) as fh:
        recs = [json.loads(line) for line in fh]
    by = collections.defaultdict(dict)
    for r in recs:
        by[r["question_id"]][r["arm"]] = r
    prec = census_precision()
    print(f"\n## {path.parent.name} · {path.parent.parent.name} — {len(by)} questions")

    # (1) round-0 report: rules and severities (from A2 round-1 feedback)
    rules = collections.Counter()
    sev_q = collections.Counter()
    n_report = 0
    for arms in by.values():
        a2 = arms["A2"]
        if a2["n_rounds"]:
            fb = a2["rounds"][1].get("feedback", "")
            found = RULE_RE.findall(fb)
            if found:
                n_report += 1
                sev_q["any error" if any(s == "error" for s, _ in found) else "warnings only"] += 1
                for s, rid in found:
                    rules[(s, rid)] += 1
    print(f"\nRound-0 FastSSV report present on {n_report}/{len(by)} questions: {dict(sev_q)}")
    print("| severity | rule | questions | Study-1 agent precision |\n|---|---|---|---|")
    for (s, rid), n in rules.most_common(12):
        tp, fp = prec.get(rid, (0, 0))
        p = f"{tp}/{tp + fp}" if tp + fp else "not in census"
        print(f"| {s} | {rid} | {n} | {p} |")

    # (2)+(3) A2 transitions and degradation classes
    for arm in ("A2", "A3"):
        trans = collections.Counter()
        degr_rules = collections.Counter()
        impr_rules = collections.Counter()
        cls = collections.Counter()
        for arms in by.values():
            r = arms[arm]
            if not r["n_rounds"]:
                trans["no revision"] += 1
                continue
            r0, fin = r["round0_correct_all"], r["final_correct_all"]
            key = (
                "correct→wrong"
                if r0 and not fin
                else "wrong→correct"
                if not r0 and fin
                else "stayed correct"
                if r0
                else "stayed wrong"
            )
            trans[key] += 1
            fb_rules = [rid for _, rid in RULE_RE.findall(r["rounds"][1].get("feedback", ""))]
            if key == "correct→wrong":
                for rid in set(fb_rules):
                    degr_rules[rid] += 1
                if any(rid in CONVENTION_RULES for rid in fb_rules) and not any(
                    prec.get(rid, (0, 0))[0] > prec.get(rid, (0, 0))[1] for rid in fb_rules
                ):
                    cls["convention conflict"] += 1
                elif any(prec.get(rid, (0, 0))[1] > prec.get(rid, (0, 0))[0] for rid in fb_rules) or not fb_rules:
                    cls["validator false positive"] += 1
                else:
                    cls["misapplied advice"] += 1
            if key == "wrong→correct":
                for rid in set(fb_rules):
                    impr_rules[rid] += 1
        print(f"\n{arm} transitions: {dict(trans)}")
        if degr_rules:
            print(f"  degradations by triggering rule: {degr_rules.most_common(6)}\n  degradation classes: {dict(cls)}")
        if impr_rules:
            print(f"  improvements by triggering rule: {impr_rules.most_common(6)}")

    # (4) A1 fixed, A2 did not
    fixed_a1_not_a2 = [
        q
        for q, a in by.items()
        if not a["A0"]["final_correct_all"] and a["A1"]["final_correct_all"] and not a["A2"]["final_correct_all"]
    ]
    errs = collections.Counter()
    named = 0
    for q in fixed_a1_not_a2:
        a1 = by[q]["A1"]
        fb = a1["rounds"][1].get("feedback", "") if a1["n_rounds"] else ""
        errs[db_error_class(fb)] += 1
        a2fb = by[q]["A2"]["rounds"][1].get("feedback", "") if by[q]["A2"]["n_rounds"] else ""
        ident = re.findall(
            r"column \"?([a-z_0-9.]+)\"? does not exist|relation \"([a-z_0-9.]+)\" does not exist", fb.lower()
        )
        idents = [a or b for a, b in ident]
        if idents and any(i.split(".")[-1] in a2fb.lower() for i in idents):
            named += 1
    print(
        f"\nA1 fixed but A2 did not: {len(fixed_a1_not_a2)} questions | DB error classes: {dict(errs)} | FastSSV report named the same object in {named}"
    )
    a2_no_report = sum(1 for q in fixed_a1_not_a2 if not by[q]["A2"]["n_rounds"])
    print(f"  of these, FastSSV had NO finding at all (no revision possible): {a2_no_report}")


def main() -> None:
    for p in sys.argv[1:]:
        analyze(Path(p))


if __name__ == "__main__":
    main()
