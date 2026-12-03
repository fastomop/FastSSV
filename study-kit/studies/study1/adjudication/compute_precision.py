"""Error-tier precision and warning-tier observation accuracy from the adjudicated census.

Implements ANNOTATION_PROTOCOL.md §Analysis exactly:

  precision = true_positive / (true_positive + false_positive), over IN-SCOPE findings, at the pre-declared
  primary unit — the distinct (rule_id, template) pair on the expert corpus, the finding on the agent corpus.
  `out_of_scope` is excluded from the denominator and reported separately. The census enumerates every
  error-tier finding, so precision is exact; the interval reported alongside is a Clopper–Pearson binomial CI
  covering annotator-level uncertainty, not sampling uncertainty (there is no sampling).

  warning-tier observation accuracy = (advisory_appropriate + underclaimed) / in-scope warning units, reported
  weighted and unweighted by instance count, with the `underclaimed` share as severity calibration. It is NOT
  precision and the protocol forbids combining or presenting it as such — the two tiers print separately here.

A pattern label propagates to every unit it covers.

Usage: uv run --frozen --no-sync python studies/study1/adjudication/compute_precision.py
"""

from __future__ import annotations

import collections
import csv
import json
import math
import sys
from pathlib import Path

HERE = Path(__file__).parent
sys.path.insert(0, str(HERE.parent))
sys.path.insert(0, str(HERE / "second_rater"))
from analysis_lib import template_key  # noqa: E402
from build_resolution_sheet import load_resolutions  # noqa: E402

ALL_SHEETS = (
    "expert_error_census.csv",
    "expert_warning_census.csv",
    "agent_error_census.csv",
    "agent_warning_census.csv",
)

E1_ENTRIES = 11654  # fallback when census_meta.json predates the entries key

MIN_N_FOR_RATE = 5  # below this a per-rule rate is noise; the count is printed without one


def warning_resolutions(task: str) -> dict[str, dict[str, str]]:
    """Item id -> resolution row for the warning items settled at resolution (ANNOTATION_PROTOCOL.md A11). The
    census sheet keeps the primary rater's original label; the resolved label is the label of record."""
    out: dict[str, dict[str, str]] = {}
    for sheet in sorted((HERE / "second_rater" / "resolution").glob("*_disagreements.csv")):
        for (t, item_id), row in load_resolutions(sheet.name[: -len("_disagreements.csv")]).items():
            if t == task and row["resolved_label"]:
                out[item_id] = row
    return out


def resolution_note(resolved: dict[str, dict[str, str]]) -> str:
    changes = "; ".join(f"{i} {r['primary_label']} → {r['resolved_label']}" for i, r in sorted(resolved.items()))
    return f"{len(resolved)} label(s) settled at resolution and used here in place of the primary label: {changes}.\n"


def clopper_pearson(k: int, n: int) -> tuple[float, float]:
    """Exact binomial interval. Uses the Beta quantile via the regularised incomplete beta inverse, computed
    by bisection so the module stays dependency-free (scipy is not a project dependency)."""
    if n == 0:
        return (0.0, 1.0)

    def betainc(a: float, b: float, x: float) -> float:
        # regularised incomplete beta by continued fraction (Lentz). The fraction only converges for
        # x below the distribution's mode; above it, evaluate the mirrored parameters instead.
        if x <= 0:
            return 0.0
        if x >= 1:
            return 1.0
        if x > (a + 1) / (a + b + 2):
            return 1.0 - betainc(b, a, 1 - x)
        lbeta = math.lgamma(a) + math.lgamma(b) - math.lgamma(a + b)
        front = math.exp(math.log(x) * a + math.log(1 - x) * b - lbeta) / a
        f, c, d = 1.0, 1.0, 0.0
        for i in range(0, 400):
            m = i // 2
            if i == 0:
                num = 1.0
            elif i % 2 == 0:
                num = (m * (b - m) * x) / ((a + 2 * m - 1) * (a + 2 * m))
            else:
                num = -((a + m) * (a + b + m) * x) / ((a + 2 * m) * (a + 2 * m + 1))
            d = 1.0 + num * d
            d = 1e-30 if abs(d) < 1e-30 else d
            d = 1.0 / d
            c = 1.0 + num / (c if abs(c) > 1e-30 else 1e-30)
            f *= c * d
            if abs(1.0 - c * d) < 1e-12:
                break
        return front * (f - 1.0)

    def invert(target: float, a: float, b: float) -> float:
        lo, hi = 0.0, 1.0
        for _ in range(200):
            mid = (lo + hi) / 2
            if betainc(a, b, mid) < target:
                lo = mid
            else:
                hi = mid
        return (lo + hi) / 2

    low = 0.0 if k == 0 else invert(0.025, k, n - k + 1)
    high = 1.0 if k == n else invert(0.975, k + 1, n - k)
    return low, high


def expert_units(sheet: str, instances: str) -> tuple[dict[str, list[tuple[str, str]]], dict[str, dict]]:
    """(rule, template) pairs grouped by label, plus the pattern rows keyed by id."""
    with open(HERE / sheet) as fh:
        patterns = {r["pattern_id"]: r for r in csv.DictReader(fh)}
    by_label: dict[str, list[tuple[str, str]]] = collections.defaultdict(list)
    seen: set[tuple[str, str]] = set()
    with open(HERE / "raw" / instances) as fh:
        for line in fh:
            i = json.loads(line)
            pat = patterns.get(i["pattern_id"])
            if pat is None:
                continue
            unit = (i["pattern_rule"], template_key(i["sql"]))
            if unit in seen:
                continue
            seen.add(unit)
            by_label[(pat["label"] or "unlabelled").strip().lower()].append(unit)
    return by_label, patterns


def rate_row(name: str, tp: int, fp: int, extra: str = "") -> str:
    n = tp + fp
    if n == 0:
        return f"| {name} | 0 | 0 | — |{extra}"
    p = tp / n
    if n < MIN_N_FOR_RATE:
        return f"| {name} | {tp} | {fp} | {p:.0%} (n = {n}, too few for a rate) |{extra}"
    lo, hi = clopper_pearson(tp, n)
    return f"| {name} | {tp} | {fp} | {p:.1%} [{lo:.1%}, {hi:.1%}] |{extra}"


def main() -> None:
    print("# Study 1 — adjudicated metrics\n")
    print("Error-tier precision and warning-tier observation accuracy, per ANNOTATION_PROTOCOL.md §Analysis.")
    print("The two tiers are never combined: warnings carry no precision claim.\n")

    # ---- error tier, expert corpus (unit = distinct (rule, template) pair) -------------------------
    by_label, patterns = expert_units("expert_error_census.csv", "expert_error_instances.jsonl")
    unlabelled = len(by_label.get("unlabelled", []))
    tp, fp, oos = (len(by_label.get(k, [])) for k in ("true_positive", "false_positive", "out_of_scope"))
    print("## Error tier — expert corpus\n")
    print(f"Unit: distinct (rule, template) pair. {tp + fp + oos + unlabelled} units from {len(patterns)} patterns.\n")
    if unlabelled:
        print(f"**{unlabelled} units are still unlabelled — the numbers below are incomplete.**\n")
    print("| Scope | True positive | False positive | Precision (95% CI) |\n|---|---|---|---|")
    print(rate_row("all in-scope", tp, fp))
    print(f"\nOut of scope (excluded from the denominator): {oos} units.\n")

    per_rule: dict[str, collections.Counter] = collections.defaultdict(collections.Counter)
    for label, units in by_label.items():
        for rule, _ in units:
            per_rule[rule][label] += 1
    print("### By rule\n")
    print("| Rule | True positive | False positive | Precision (95% CI) | Out of scope |\n|---|---|---|---|---|")
    for rule, c in sorted(per_rule.items(), key=lambda kv: -(kv[1]["true_positive"] + kv[1]["false_positive"])):
        print(rate_row(f"`{rule}`", c["true_positive"], c["false_positive"], f" {c['out_of_scope']} |"))

    # ---- error tier, agent corpus (unit = finding) ------------------------------------------------
    members = json.loads((HERE / "raw" / "agent_error_members.json").read_text())
    with open(HERE / "agent_error_census.csv") as fh:
        agent = list(csv.DictReader(fh))
    counts: collections.Counter = collections.Counter()
    per_rule_agent: dict[str, collections.Counter] = collections.defaultdict(collections.Counter)
    for r in agent:
        label = (r["label"] or "unlabelled").strip().lower()
        weight = len(members.get(r["item_id"], [])) or 1  # a verdict covers every finding it groups
        counts[label] += weight
        per_rule_agent[r["rule_id"]][label] += weight
    print("\n## Error tier — agent corpus\n")
    print(f"Unit: finding. {sum(counts.values())} findings grouped into {len(agent)} judged items.\n")
    if counts["unlabelled"]:
        print(f"**{counts['unlabelled']} findings are still unlabelled — the numbers below are incomplete.**\n")
    print("| Scope | True positive | False positive | Precision (95% CI) |\n|---|---|---|---|")
    print(rate_row("all in-scope", counts["true_positive"], counts["false_positive"]))
    print(f"\nOut of scope (excluded from the denominator): {counts['out_of_scope']} findings.\n")
    print("### By rule\n")
    print("| Rule | True positive | False positive | Precision (95% CI) | Out of scope |\n|---|---|---|---|---|")
    for rule, c in sorted(per_rule_agent.items(), key=lambda kv: -(kv[1]["true_positive"] + kv[1]["false_positive"])):
        print(rate_row(f"`{rule}`", c["true_positive"], c["false_positive"], f" {c['out_of_scope']} |"))

    # ---- warning tier, reported separately and never as precision ---------------------------------
    # Unit is the pattern (protocol §Analysis), not the (rule, template) pair used on the error tier.
    with open(HERE / "expert_warning_census.csv") as fh:
        warn = list(csv.DictReader(fh))
    wcount: collections.Counter = collections.Counter()
    winst: collections.Counter = collections.Counter()
    per_rule_warn: dict[str, collections.Counter] = collections.defaultdict(collections.Counter)
    ew_resolved = warning_resolutions("expert_warnings")
    for r in warn:
        label = (
            (ew_resolved.get(r["pattern_id"], {}).get("resolved_label") or r["label"] or "unlabelled").strip().lower()
        )
        wcount[label] += 1
        winst[label] += int(r["n_violations"] or 0)
        per_rule_warn[r["rule_id"]][label] += 1

    OK_LABELS = ("advisory_appropriate", "underclaimed")
    SKIP = ("out_of_scope", "unlabelled")
    in_scope = sum(v for k, v in wcount.items() if k not in SKIP)
    ok = sum(wcount[k] for k in OK_LABELS)
    inst_in_scope = sum(v for k, v in winst.items() if k not in SKIP)
    inst_ok = sum(winst[k] for k in OK_LABELS)

    print("\n## Warning tier — observation accuracy (NOT precision)\n")
    print(f"Unit: warning pattern. {len(warn)} patterns covering {sum(winst.values())} violations.\n")
    if ew_resolved:
        print(resolution_note(ew_resolved))
    if wcount["unlabelled"]:
        print(f"**{wcount['unlabelled']} patterns are still unlabelled — the numbers below are incomplete.**\n")
    if in_scope:
        lo, hi = clopper_pearson(ok, in_scope)
        print(
            f"Pattern present and severity defensible, **unweighted**: **{ok}/{in_scope} = "
            f"{ok / in_scope:.1%}** [{lo:.1%}, {hi:.1%}]."
        )
        if inst_in_scope:
            print(
                f"\nSame quantity **weighted by instance count**: {inst_ok}/{inst_in_scope} = "
                f"{inst_ok / inst_in_scope:.1%} of warning violations."
            )
        under = wcount["underclaimed"]
        print(
            f"\nSeverity calibration — warnings that should have been errors (`underclaimed`): "
            f"{under}/{in_scope} = {under / in_scope:.1%} of in-scope patterns."
        )
        print(f"\nOut of scope (excluded from the denominator): {wcount['out_of_scope']} patterns.\n")
        print("### By rule\n")
        print(
            "| Rule | Advisory appropriate | Underclaimed | False observation | Accuracy | Violations |"
            "\n|---|---|---|---|---|---|"
        )
        for rule, c in sorted(per_rule_warn.items(), key=lambda kv: -kv[1]["false_observation"]):
            n = sum(v for k, v in c.items() if k not in SKIP)
            good = sum(c[k] for k in OK_LABELS)
            acc = f"{good / n:.0%}" if n else "—"
            viol = sum(int(r["n_violations"] or 0) for r in warn if r["rule_id"] == rule)
            print(
                f"| `{rule}` | {c['advisory_appropriate']} | {c['underclaimed']} | "
                f"{c['false_observation']} | {acc} | {viol} |"
            )
    else:
        print("No warning patterns labelled yet.")

    # ---- warning tier, agent corpus (Amendment A7) --------------------------------------------------
    aw_sheet = HERE / "agent_warning_census.csv"
    if aw_sheet.exists():
        with open(aw_sheet) as fh:
            aw = list(csv.DictReader(fh))
        awc: collections.Counter = collections.Counter()
        awf: collections.Counter = collections.Counter()
        per_rule_aw: dict[str, collections.Counter] = collections.defaultdict(collections.Counter)
        aw_resolved = warning_resolutions("agent_warnings")
        for r in aw:
            label = (
                (aw_resolved.get(r["item_id"], {}).get("resolved_label") or r["label"] or "unlabelled").strip().lower()
            )
            awc[label] += 1
            awf[label] += int(r["n_findings"] or 0)
            per_rule_aw[r["rule_id"]][label] += 1
        in_scope = sum(v for k, v in awc.items() if k not in SKIP)
        ok = sum(awc[k] for k in OK_LABELS)
        f_in_scope = sum(v for k, v in awf.items() if k not in SKIP)
        f_ok = sum(awf[k] for k in OK_LABELS)
        print("\n## Warning tier — agent corpus (NOT precision)\n")
        print(f"Unit: warning pattern. {len(aw)} patterns covering {sum(awf.values())} findings.\n")
        if aw_resolved:
            print(resolution_note(aw_resolved))
        if awc["unlabelled"]:
            print(f"**{awc['unlabelled']} patterns are still unlabelled — the numbers below are incomplete.**\n")
        if in_scope:
            lo, hi = clopper_pearson(ok, in_scope)
            print(
                f"Pattern present and severity defensible, **unweighted**: **{ok}/{in_scope} = "
                f"{ok / in_scope:.1%}** [{lo:.1%}, {hi:.1%}]."
            )
            if f_in_scope:
                print(
                    f"\nSame quantity **weighted by finding count**: {f_ok}/{f_in_scope} = "
                    f"{f_ok / f_in_scope:.1%} of agent warning findings."
                )
            print(f"\nUnderclaimed (should have been errors): {awc['underclaimed']}/{in_scope}.")
            print(f"Out of scope (excluded): {awc['out_of_scope']} patterns.\n")
            print("### By rule\n")
            print(
                "| Rule | Advisory appropriate | Underclaimed | False observation | Accuracy | Findings |"
                "\n|---|---|---|---|---|---|"
            )
            for rule, c in sorted(per_rule_aw.items(), key=lambda kv: -kv[1]["false_observation"]):
                n = sum(v for k, v in c.items() if k not in SKIP)
                good = sum(c[k] for k in OK_LABELS)
                acc = f"{good / n:.0%}" if n else "—"
                find = sum(int(r["n_findings"] or 0) for r in aw if r["rule_id"] == rule)
                print(
                    f"| `{rule}` | {c['advisory_appropriate']} | {c['underclaimed']} | "
                    f"{c['false_observation']} | {acc} | {find} |"
                )
        else:
            print("No agent warning patterns labelled yet.")

    # ---- adjudicated flag rate, agent corpus ---------------------------------------------------------
    # E1 reports how often the validator fires; this reports how often it fires *defensibly*, by expanding
    # each verdict back over the entries its pattern covers. It is the headline number the study can support.
    wm_file = HERE / "raw" / "agent_warning_members.json"
    if wm_file.exists():
        wm = json.loads(wm_file.read_text())
        em = json.loads((HERE / "raw" / "agent_error_members.json").read_text())
        settled = warning_resolutions("agent_warnings")
        with open(aw_sheet) as fh:
            wl = {
                r["item_id"]: (settled.get(r["item_id"], {}).get("resolved_label") or r["label"] or "").strip().lower()
                for r in csv.DictReader(fh)
            }
        with open(HERE / "agent_error_census.csv") as fh:
            el = {r["item_id"]: (r["label"] or "").strip().lower() for r in csv.DictReader(fh)}
        entries = int(json.loads((HERE / "census_meta.json").read_text()).get("entries", 0) or E1_ENTRIES)
        err_tp = {e for i, lab in el.items() if lab == "true_positive" for e in em.get(i, [])}
        warn_ok = {e for i, lab in wl.items() if lab in OK_LABELS for e in wm.get(i, [])}
        under = {e for i, lab in wl.items() if lab == "underclaimed" for e in wm.get(i, [])}
        defensible = warn_ok | err_tp
        print("\n## Adjudicated flag rate — agent corpus\n")
        print(f"Of {entries} generated queries, expanding every verdict back over the entries it covers:\n")
        print("| Measure | Entries | Share |\n|---|---|---|")
        print(f"| Flagged by the validator (E1, unadjudicated) | 10477 | {10477 / entries:.1%} |")
        print(
            f"| **Flagged defensibly** (error TP or warning judged sound) | **{len(defensible)}** | **{len(defensible) / entries:.1%}** |"
        )
        print(f"| — of which an error-tier true positive | {len(err_tp)} | {len(err_tp) / entries:.1%} |")
        print(f"| — of which a warning that should have been an error | {len(under)} | {len(under) / entries:.1%} |")
        print(
            "\nThe gap between the two rows is warning-tier volume the annotator judged to be the rule "
            "misreading the query, and is why the unadjudicated firing rate must not be reported as a "
            "violation rate."
        )


if __name__ == "__main__":
    main()
