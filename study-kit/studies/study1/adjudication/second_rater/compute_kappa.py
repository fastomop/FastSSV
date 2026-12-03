"""Inter-rater agreement (Amendment A5) for any number of raters.

Per task: raw agreement and Cohen's κ of every rater against the primary annotator's frozen labels, pairwise κ
between raters on their overlap, and the disagreement list for the resolution meeting. Rater ids come from
labels/<rater>_<task>.csv (names from raters.json).

Usage: uv run --frozen --no-sync python studies/study1/adjudication/second_rater/compute_kappa.py [--rater ID ...]
"""

from __future__ import annotations

import argparse
import collections
import csv
import itertools
import json
from pathlib import Path

HERE = Path(__file__).parent
SHEETS = HERE.parent
PRIMARY = {  # task -> (primary sheet, id column, label column)
    "expert_errors": ("expert_error_census.csv", "pattern_id", "label"),
    "expert_warnings": ("expert_warning_census.csv", "pattern_id", "label"),
    "agent_errors": ("agent_error_census.csv", "item_id", "label"),
    "agent_warnings": ("agent_warning_census.csv", "item_id", "label"),
    "blind_sample": ("blind_unflagged_sample.csv", "item_id", "error_found"),
}
# A5 pre-specified the κ overlap as seeded 20% subsets of these tasks; a rater who labels more is still
# reported on the pre-specified subset first, so the full-overlap figure is never the only one.
A5_SUBSETS = {
    "agent_errors": "agent_errors_kappa_sample.json",
    "blind_sample": "blind_sample_kappa_subset.json",
}


def kappa(pairs: list[tuple[str, str]]) -> float:
    n = len(pairs)
    po = sum(a == b for a, b in pairs) / n
    ca, cb = collections.Counter(a for a, _ in pairs), collections.Counter(b for _, b in pairs)
    pe = sum(ca[k] * cb[k] for k in set(ca) | set(cb)) / (n * n)
    return 1.0 if pe == 1 else (po - pe) / (1 - pe)


def read_labels(path: Path) -> dict[str, str]:
    with open(path, newline="") as f:
        return {r["item_id"]: r["label"].strip().lower() for r in csv.DictReader(f) if r["label"].strip()}


def families() -> dict[str, list[str]]:
    p = HERE / "tasks" / "expert_errors_families.json"
    return json.loads(p.read_text()) if p.exists() else {}


def expand(second: dict[str, str], fams: dict[str, list[str]]) -> dict[str, str]:
    """A family verdict applies to every member pattern (pattern-level κ, disclosed)."""
    out = dict(second)
    for fid, members in fams.items():
        if fid in out:
            for m in members:
                out[m] = out[fid]
            del out[fid]
    return out


def collapse_primary(primary: dict[str, str], fams: dict[str, list[str]]) -> dict[str, str]:
    """Primary labels at family level: majority label over the members."""
    out = dict(primary)
    for fid, members in fams.items():
        labs = [primary[m] for m in members if m in primary]
        if labs:
            out[fid] = collections.Counter(labs).most_common(1)[0][0]
            for m in members:
                out.pop(m, None)
    return out


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--rater", nargs="*", default=None, help="rater ids (default: every rater with a labels file)")
    args = ap.parse_args()
    names = json.loads((HERE / "raters.json").read_text()) if (HERE / "raters.json").exists() else {}  # id -> {name}
    label_files = sorted((HERE / "labels").glob("*.csv")) if (HERE / "labels").exists() else []
    raters: dict[str, dict[str, Path]] = collections.defaultdict(dict)
    for p in label_files:
        for task in PRIMARY:
            if p.name.endswith(f"_{task}.csv"):
                raters[p.name[: -len(f"_{task}.csv")]][task] = p
    if args.rater:
        raters = {r: t for r, t in raters.items() if r in args.rater}
    if not raters:
        print("no rater label files found")
        return
    disp = lambda r: names.get(r, {}).get("name", r)  # noqa: E731

    fams = families()
    print("| Task | Unit | Rater | n overlap | agreement | Cohen's κ vs primary |\n|---|---|---|---|---|---|")
    disagreements = []
    per_task_second: dict[str, dict[str, dict[str, str]]] = collections.defaultdict(dict)
    for task, (sheet, idc, labc) in PRIMARY.items():
        with open(SHEETS / sheet, newline="") as f:
            primary = {r[idc]: r[labc].strip().lower() for r in csv.DictReader(f)}
        for rid, files in sorted(raters.items()):
            if task not in files:
                continue
            second = read_labels(files[task])
            per_task_second[task][rid] = second
            is_fam = task == "expert_errors" and bool(fams)
            # (unit, primary labels, rater labels, whether this view feeds the disagreement list)
            views = [("pattern", primary, expand(second, fams), False)] if is_fam else []
            if task in A5_SUBSETS and (HERE / "tasks" / A5_SUBSETS[task]).exists():
                subset = set(json.loads((HERE / "tasks" / A5_SUBSETS[task]).read_text()))
                views.append(("item, A5 subset", primary, {i: v for i, v in second.items() if i in subset}, False))
            views.append(
                (
                    "family" if is_fam else "item",
                    collapse_primary(primary, fams) if is_fam else primary,
                    second,
                    True,
                )
            )
            for unit, prim, sec, collect in views:
                pairs = [(prim[i], sec[i]) for i in sec if i in prim]
                if not pairs:
                    continue
                agree = sum(a == b for a, b in pairs) / len(pairs)
                print(f"| {task} | {unit} | {disp(rid)} | {len(pairs)} | {agree:.3f} | {kappa(pairs):.3f} |")
                if collect:
                    disagreements += [
                        (task, disp(rid), i, prim[i], sec[i]) for i in sec if i in prim and prim[i] != sec[i]
                    ]

    pair_rows = []
    for task, by_rater in per_task_second.items():
        for r1, r2 in itertools.combinations(sorted(by_rater), 2):
            common = set(by_rater[r1]) & set(by_rater[r2])
            if common:
                pairs = [(by_rater[r1][i], by_rater[r2][i]) for i in common]
                pair_rows.append((task, disp(r1), disp(r2), len(pairs), kappa(pairs)))
    if pair_rows:
        print("\n| Task | Rater A | Rater B | n overlap | κ between raters |\n|---|---|---|---|---|")
        for row in pair_rows:
            print(f"| {row[0]} | {row[1]} | {row[2]} | {row[3]} | {row[4]:.3f} |")

    if disagreements:
        print("\nDisagreements with the primary (task, rater, item, primary, rater's label):")
        for d in disagreements:
            print("  ", *d)


if __name__ == "__main__":
    main()
