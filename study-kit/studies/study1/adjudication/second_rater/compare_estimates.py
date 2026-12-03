"""Headline estimates under each label source: primary, every additional rater, and post-resolution.

Re-runs the paper's error-tier precision (expert: distinct (rule, template) units; agent: findings, each
verdict weighted by the findings it groups) split into schema validation vs every other rule, and the A3(ii)
blinded-sample miss rate with decoy sensitivity, under:

- primary          the labels of record (census sheets),
- <rater>          that rater's labels alone (items they did not label are reported as unlabelled),
- resolved:<rater> the primary labels with the A5 resolution of that rater's disagreements applied; reported
                   as provisional while any disagreement is still unresolved.

Intervals are exact (Clopper-Pearson), as in compute_precision.py; the miss rate is also shown divided by the
point decoy sensitivity, as in score_blind_sample.py.

Usage: uv run --frozen --no-sync python studies/study1/adjudication/second_rater/compare_estimates.py [--rater ID ...]
"""

from __future__ import annotations

import argparse
import collections
import csv
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).parent
SHEETS = HERE.parent
sys.path.insert(0, str(SHEETS))
sys.path.insert(0, str(SHEETS.parent))
from analysis_lib import template_key  # noqa: E402
from build_resolution_sheet import load_resolutions  # noqa: E402
from compute_precision import clopper_pearson  # noqa: E402

SCHEMA_RULE = "data_quality.schema_validation"
ERROR_TASKS = {  # task -> (primary sheet, id column, label column)
    "expert_errors": ("expert_error_census.csv", "pattern_id", "label"),
    "agent_errors": ("agent_error_census.csv", "item_id", "label"),
    "blind_sample": ("blind_unflagged_sample.csv", "item_id", "error_found"),
}

A10_TASK = "expert_units"  # within-group re-check (A10): per-unit labels that override the pattern label
Labels = dict[str, dict[str, str]]  # task -> item id -> label


def read_csv(path: Path) -> list[dict[str, str]]:
    with open(path, newline="") as f:
        return list(csv.DictReader(f))


def primary_rater() -> str:
    raters = json.loads((HERE / "raters.json").read_text())
    return min(raters, key=lambda r: raters[r].get("created", ""))


def primary_labels() -> Labels:
    out = {
        task: {r[idc]: r[labc].strip().lower() for r in read_csv(SHEETS / sheet)}
        for task, (sheet, idc, labc) in ERROR_TASKS.items()
    }
    a10 = HERE / "labels" / f"{primary_rater()}_{A10_TASK}.csv"
    if a10.exists():
        out[A10_TASK] = {r["item_id"]: r["label"].strip().lower() for r in read_csv(a10) if r["label"].strip()}
    return out


def rater_labels(rater: str) -> Labels:
    out: Labels = {}
    for task in (*ERROR_TASKS, A10_TASK):
        path = HERE / "labels" / f"{rater}_{task}.csv"
        if path.exists():
            out[task] = {r["item_id"]: r["label"].strip().lower() for r in read_csv(path) if r["label"].strip()}
    return out


def resolved_labels(rater: str, primary: Labels) -> tuple[Labels, int, int]:
    """Primary labels with resolved disagreements applied; also (pending, resolved) counts."""
    out = {task: dict(labels) for task, labels in primary.items()}
    pending = resolved = 0
    for (task, item_id), row in load_resolutions(rater).items():
        if task not in out:
            continue
        if row["resolved_label"]:
            out[task][item_id] = row["resolved_label"]
            resolved += 1
        else:
            pending += 1
    return out, pending, resolved


def resolution_direction(rater: str) -> collections.Counter:
    """Which side each resolution landed on — shows whether discussion simply deferred to the primary."""
    sides: collections.Counter = collections.Counter()
    for (task, _), row in load_resolutions(rater).items():
        label = row["resolved_label"]
        if (task in ERROR_TASKS or task == A10_TASK) and label:
            sides[
                "primary"
                if label == row["primary_label"]
                else "second rater"
                if label == row["second_label"]
                else "neither"
            ] += 1
    return sides


def expert_units() -> list[tuple[str, str, str | None]]:
    """(rule, pattern id, A10 item id or None) per distinct (rule, template) unit — the paper's expert analysis unit.

    The A10 item is the unit's own re-check (U01...) or, for the split schema pattern, its sub-group (P002a/b,
    lettered in sorted table order as build_unit_review.py assigns them)."""
    amap = HERE / "tasks" / "expert_units_map.json"
    single = (
        {(m["pattern_id"], m["template_key"]): uid for uid, m in json.loads(amap.read_text()).items()}
        if amap.exists()
        else {}
    )
    seen, raw = set(), []
    with open(SHEETS / "raw" / "expert_error_instances.jsonl") as f:
        for line in f:
            i = json.loads(line)
            unit = (i["pattern_rule"], template_key(i["sql"]))
            if unit not in seen:
                seen.add(unit)
                raw.append((i, unit[1]))
    split_tables = sorted(
        {
            (i["pattern_id"], re.search(r"in table '(\w+)'", i["message"]).group(1))
            for i, _ in raw
            if i["pattern_rule"] == SCHEMA_RULE
        }
    )
    split = {k: f"{k[0]}{'abcdefgh'[n]}" for n, k in enumerate(split_tables)}
    units = []
    for i, key in raw:
        if i["pattern_rule"] == SCHEMA_RULE:
            a10 = split[(i["pattern_id"], re.search(r"in table '(\w+)'", i["message"]).group(1))]
        else:
            a10 = single.get((i["pattern_id"], key))
        units.append((i["pattern_rule"], i["pattern_id"], a10))
    return units


def agent_weights() -> list[tuple[str, str, int]]:
    """(rule, item id, findings grouped by the item) — the agent analysis unit is the finding."""
    members = json.loads((SHEETS / "raw" / "agent_error_members.json").read_text())
    return [
        (r["rule_id"], r["item_id"], len(members.get(r["item_id"], [])) or 1)
        for r in read_csv(SHEETS / "agent_error_census.csv")
    ]


def rate(k: int, n: int) -> str:
    if n == 0:
        return "—"
    lo, hi = clopper_pearson(k, n)
    return f"{k}/{n} = {k / n:.1%} [{lo:.1%}, {hi:.1%}]"


def precision(weighted: list[tuple[str, str, int]]) -> dict[str, str]:
    """weighted: (rule, label, weight). Returns formatted all / schema / other precision plus unlabelled count."""
    counts = {s: collections.Counter() for s in ("all", "schema", "other")}
    for rule, label, w in weighted:
        counts["all"][label] += w
        counts["schema" if rule == SCHEMA_RULE else "other"][label] += w
    out = {s: rate(c["true_positive"], c["true_positive"] + c["false_positive"]) for s, c in counts.items()}
    out["unlabelled"] = str(counts["all"][""])
    return out


def blind(labels: dict[str, str]) -> dict[str, str]:
    key = json.loads((SHEETS / "raw" / "blind_sample_decoy_key.json").read_text())
    decoys = [i for i, v in key.items() if v["decoy"]]
    real = [i for i, v in key.items() if not v["decoy"]]
    caught = sum(labels.get(i) == "yes" for i in decoys)
    sens = caught / len(decoys) if decoys else 0.0

    def miss(ids: list[str]) -> str:
        k = sum(labels.get(i) == "yes" for i in ids)
        adj = f"; ÷ sensitivity {min(k / len(ids) / sens, 1):.1%}" if sens and ids else ""
        return rate(k, len(ids)) + adj

    by_src = collections.defaultdict(list)
    for i in real:
        by_src["agent" if key[i]["orig_item"].startswith("U-A") else "expert"].append(i)
    return {
        "sensitivity": rate(caught, len(decoys)),
        "all": miss(real),
        "agent": miss(by_src["agent"]),
        "expert": miss(by_src["expert"]),
        "unlabelled": str(sum(i not in labels for i in key)),
    }


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--rater", nargs="*", default=None, help="additional rater ids (default: all with label files)")
    args = ap.parse_args()
    primary = primary_labels()
    names = json.loads((HERE / "raters.json").read_text()) if (HERE / "raters.json").exists() else {}
    primary_id = min(names, key=lambda r: names[r].get("created", "")) if names else None
    raters = args.rater or sorted(
        {p.name.split("_", 1)[0] for p in (HERE / "labels").glob("*.csv")} - {primary_id} if primary_id else set()
    )

    sources: list[tuple[str, Labels]] = [("primary", primary)]
    notes = []
    for r in raters:
        sources.append((r, rater_labels(r)))
        res, pending, done = resolved_labels(r, primary)
        if pending or done:
            tag = f"resolved:{r}" + (" (provisional)" if pending else "")
            sources.append((tag, res))
            sides = resolution_direction(r)
            moved = ", ".join(f"{n} to {side}" for side, n in sides.most_common())
            notes.append(f"{tag}: {done} disagreements resolved ({moved or 'none yet'}), {pending} pending")

    units, agent = expert_units(), agent_weights()
    print("## Error-tier precision by label source\n")
    print(
        "| Source | Corpus | All error rules | Schema validation | Other rules | Unlabelled |\n|---|---|---|---|---|---|"
    )
    for name, labels in sources:
        exp = labels.get("expert_errors", {})
        a10 = labels.get(A10_TASK, {})
        ag = labels.get("agent_errors", {})
        for corpus, weighted in (
            ("expert", [(rule, a10.get(aid) or exp.get(pid, ""), 1) for rule, pid, aid in units]),
            ("agent", [(rule, ag.get(iid, ""), w) for rule, iid, w in agent]),
        ):
            p = precision(weighted)
            print(f"| {name} | {corpus} | {p['all']} | {p['schema']} | {p['other']} | {p['unlabelled']} |")

    print("\n## Blinded sample (A3(ii)) by label source\n")
    print("| Source | Decoy sensitivity | Miss rate, all | Agent items | Expert items | Unlabelled |")
    print("|---|---|---|---|---|---|")
    for name, labels in sources:
        if "blind_sample" in labels:
            b = blind(labels["blind_sample"])
            print(f"| {name} | {b['sensitivity']} | {b['all']} | {b['agent']} | {b['expert']} | {b['unlabelled']} |")

    if notes:
        print()
        for n in notes:
            print(n)


if __name__ == "__main__":
    main()
