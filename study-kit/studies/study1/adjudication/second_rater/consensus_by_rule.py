"""Error-tier verdicts per rule under the consensus (resolved) labels, pooled over both corpora.

Uses the same units as compare_estimates.py (expert: distinct (rule, template) pair, with A10 re-check labels;
agent: findings, each verdict weighted by the findings it groups), so the column totals reproduce its
`resolved:<rater>` row. Answers which rules the error-tier evidence comes from and where the false positives sit.

Usage: uv run --frozen --no-sync python studies/study1/adjudication/second_rater/consensus_by_rule.py [--rater niko]
"""

from __future__ import annotations

import argparse
import collections

import compare_estimates as ce


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--rater", default="niko", help="second rater whose resolved disagreements to apply")
    args = ap.parse_args()

    labels, pending, _ = ce.resolved_labels(args.rater, ce.primary_labels())
    expert, a10, agent = labels["expert_errors"], labels.get(ce.A10_TASK, {}), labels["agent_errors"]
    counts: dict[str, collections.Counter] = collections.defaultdict(collections.Counter)
    for rule, pid, aid in ce.expert_units():
        counts[rule]["expert_" + (a10.get(aid) or expert.get(pid, ""))] += 1
    for rule, iid, weight in ce.agent_weights():
        counts[rule]["agent_" + agent.get(iid, "")] += weight

    print(f"Consensus labels (resolved:{args.rater}){' — PROVISIONAL, disagreements pending' if pending else ''}\n")
    print("| Rule | Expert TP | Expert FP | Agent TP | Agent FP | Out of scope |\n|---|---|---|---|---|---|")
    total = collections.Counter()
    order = sorted(counts, key=lambda r: (-(counts[r]["expert_false_positive"] + counts[r]["agent_false_positive"]), r))
    for rule in order:
        c = counts[rule]
        oos = c["expert_out_of_scope"] + c["agent_out_of_scope"]
        print(
            f"| `{rule}` | {c['expert_true_positive']} | {c['expert_false_positive']} | "
            f"{c['agent_true_positive']} | {c['agent_false_positive']} | {oos} |"
        )
        total.update(c)
    in_scope = [
        r
        for r in counts
        if any(counts[r][f"{k}_{v}"] for k in ("expert", "agent") for v in ("true_positive", "false_positive"))
    ]
    fp_rules = [r for r in counts if counts[r]["expert_false_positive"] + counts[r]["agent_false_positive"]]
    fp_only = [r for r in fp_rules if not counts[r]["expert_true_positive"] + counts[r]["agent_true_positive"]]
    print(
        f"\n{len(in_scope)} rules carry in-scope error-tier verdicts; "
        f"{total['expert_false_positive'] + total['agent_false_positive']} false positives from {len(fp_rules)} rules, "
        f"{len(fp_only)} of which never produced a true positive."
    )


if __name__ == "__main__":
    main()
