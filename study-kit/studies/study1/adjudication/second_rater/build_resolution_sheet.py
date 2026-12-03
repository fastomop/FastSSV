"""Build the disagreement sheet for the A5 resolution meeting, one per additional rater.

Every item on which the rater's label differs from the primary label of record goes to
resolution/<rater>_disagreements.csv with the SQL, both labels and both evidence fields. The meeting fills
`resolved_label` and `resolution_note`; the primary sheets and both raters' label files are never modified,
so both original labels stay released (A5). Re-running keeps every resolution already entered.

Blinded-sample decoys are left out: their truth is known from the sealed key, so a miss on a decoy is a
sensitivity measurement, not a disagreement to resolve.

Usage: uv run --frozen --no-sync python studies/study1/adjudication/second_rater/build_resolution_sheet.py \
           --rater niko [--tasks expert_errors agent_errors blind_sample expert_warnings agent_warnings]
"""

from __future__ import annotations

import argparse
import csv
import json
import os
import tempfile
from pathlib import Path

HERE = Path(__file__).parent
SHEETS = HERE.parent
OUT_DIR = HERE / "resolution"

# task -> (primary sheet, id column, label column, evidence column, context column, message column, sql column)
TASKS = {
    "expert_errors": (
        "expert_error_census.csv",
        "pattern_id",
        "label",
        "evidence",
        "rule_id",
        "example_message",
        "example_sql_1",
    ),
    "agent_errors": ("agent_error_census.csv", "item_id", "label", "evidence", "rule_id", "message", "sql"),
    "blind_sample": (
        "blind_unflagged_sample.csv",
        "item_id",
        "error_found",
        "error_description",
        "source",
        None,
        "sql",
    ),
    "expert_warnings": (
        "expert_warning_census.csv",
        "pattern_id",
        "label",
        "evidence",
        "rule_id",
        "example_message",
        "example_sql_1",
    ),
    "agent_warnings": ("agent_warning_census.csv", "item_id", "label", "evidence", "rule_id", "message", "sql"),
    # A10 has no census sheet: the item text comes from the task file, the primary verdict from the primary
    # rater's label file (PRIMARY_LABEL_FILES), merged in primary_rows().
    "expert_units": (
        "second_rater/tasks/expert_units.csv",
        "pattern_id",
        "label",
        "evidence",
        "rule_id",
        "example_message",
        "example_sql_1",
    ),
}
PRIMARY_LABEL_FILES = {"expert_units": "expert_units"}
DEFAULT_TASKS = ("expert_errors", "agent_errors", "blind_sample", "expert_units")
VALID = {
    "expert_errors": {"true_positive", "false_positive", "out_of_scope"},
    "agent_errors": {"true_positive", "false_positive", "out_of_scope"},
    "blind_sample": {"yes", "no"},
    "expert_warnings": {"advisory_appropriate", "underclaimed", "false_observation", "out_of_scope"},
    "agent_warnings": {"advisory_appropriate", "underclaimed", "false_observation", "out_of_scope"},
    "expert_units": {"true_positive", "false_positive", "out_of_scope"},
}
COLUMNS = [
    "task",
    "item_id",
    "rule_or_source",
    "message",
    "sql",
    "primary_label",
    "primary_evidence",
    "second_label",
    "second_confidence",
    "second_evidence",
    "resolved_label",
    "resolution_note",
]
RESOLUTION_FIELDS = ("resolved_label", "resolution_note")


def sheet_path(rater: str) -> Path:
    return OUT_DIR / f"{rater}_disagreements.csv"


def decoy_ids() -> set[str]:
    key = SHEETS / "raw" / "blind_sample_decoy_key.json"
    return {i for i, v in json.loads(key.read_text()).items() if v["decoy"]} if key.exists() else set()


def load_resolutions(rater: str) -> dict[tuple[str, str], dict[str, str]]:
    """(task, item_id) -> row, validating every filled resolved_label against its task's label set."""
    path = sheet_path(rater)
    if not path.exists():
        return {}
    rows = {}
    with open(path, newline="") as f:
        for r in csv.DictReader(f):
            label = r["resolved_label"].strip().lower()
            if label and label not in VALID[r["task"]]:
                raise ValueError(f"{path.name}: {r['task']} {r['item_id']} has invalid resolved_label {label!r}")
            r["resolved_label"] = label
            rows[(r["task"], r["item_id"])] = r
    return rows


def primary_rater() -> str:
    raters = json.loads((HERE / "raters.json").read_text())
    return min(raters, key=lambda r: raters[r].get("created", ""))


def primary_rows(task: str) -> dict[str, dict[str, str]]:
    sheet, idc, labc, evc, *_ = TASKS[task]
    with open(SHEETS / sheet, newline="") as f:
        rows = {r[idc]: r for r in csv.DictReader(f)}
    if task in PRIMARY_LABEL_FILES:
        with open(HERE / "labels" / f"{primary_rater()}_{PRIMARY_LABEL_FILES[task]}.csv", newline="") as f:
            labels = {r["item_id"]: r for r in csv.DictReader(f)}
        for item_id, r in rows.items():
            r[labc] = labels.get(item_id, {}).get("label", "")
            r[evc] = labels.get(item_id, {}).get("evidence", "")
    return rows


def build(rater: str, tasks: list[str]) -> tuple[list[dict[str, str]], int]:
    previous = load_resolutions(rater)
    decoys = decoy_ids()
    rows = []
    for task in tasks:
        sheet, idc, labc, evc, ctxc, msgc, sqlc = TASKS[task]
        rater_file = HERE / "labels" / f"{rater}_{task}.csv"
        if not rater_file.exists():
            print(f"{task}: no labels for {rater}, skipped")
            continue
        with open(rater_file, newline="") as f:
            second = {r["item_id"]: r for r in csv.DictReader(f) if r["label"].strip()}
        primary = primary_rows(task)
        for item_id, p in primary.items():
            s = second.get(item_id)
            if s is None or (task == "blind_sample" and item_id in decoys):
                continue
            p_label, s_label = p[labc].strip().lower(), s["label"].strip().lower()
            if p_label == s_label:
                continue
            row = {
                "task": task,
                "item_id": item_id,
                "rule_or_source": p[ctxc],
                "message": p[msgc] if msgc else "",
                "sql": p[sqlc],
                "primary_label": p_label,
                "primary_evidence": p[evc],
                "second_label": s_label,
                "second_confidence": s["confidence"],
                "second_evidence": s["evidence"],
                "resolved_label": "",
                "resolution_note": "",
            }
            old = previous.pop((task, item_id), None)
            if old:
                row.update({k: old[k] for k in RESOLUTION_FIELDS})
            rows.append(row)
    # A resolution entered for an item that no longer disagrees (e.g. a rater relabelled it) is kept, not dropped.
    carried = [r for r in previous.values() if r["resolved_label"] or r["resolution_note"]]
    return rows + carried, len(carried)


def write_atomic(path: Path, rows: list[dict[str, str]]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp = tempfile.mkstemp(dir=path.parent, suffix=".tmp")
    with os.fdopen(fd, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=COLUMNS, extrasaction="ignore")
        w.writeheader()
        w.writerows(rows)
    os.replace(tmp, path)


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--rater", required=True, help="rater id as in labels/<rater>_<task>.csv")
    ap.add_argument("--tasks", nargs="+", choices=sorted(TASKS), default=list(DEFAULT_TASKS))
    args = ap.parse_args()
    rows, carried = build(args.rater, args.tasks)
    write_atomic(sheet_path(args.rater), rows)
    by_task: dict[str, list[int]] = {}
    for r in rows:
        done, total = by_task.setdefault(r["task"], [0, 0])
        by_task[r["task"]] = [done + bool(r["resolved_label"]), total + 1]
    print(f"wrote {sheet_path(args.rater).relative_to(SHEETS.parent.parent.parent)}")
    for task, (done, total) in by_task.items():
        print(f"  {task}: {total} disagreements, {done} resolved")
    if carried:
        print(f"  {carried} earlier resolutions kept for items that no longer disagree")


if __name__ == "__main__":
    main()
