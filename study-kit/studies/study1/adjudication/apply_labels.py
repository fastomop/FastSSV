"""Merge an annotator's app labels (second_rater/labels/<rater>_<task>.csv) into the primary census sheets.

The Streamlit app writes verdicts per rater and task; the census sheets carry the labels the analysis reads.
This copies one rater's verdicts across, expanding any family item (build_tasks.py collapses the
person_id-join patterns into one) back onto its member patterns. Idempotent: re-running with the same labels
changes nothing. An existing census label that disagrees is left alone and reported unless --force is given.

Usage: uv run --frozen --no-sync python studies/study1/adjudication/apply_labels.py --rater shihao [--force]
"""

from __future__ import annotations

import argparse
import csv
import json
from pathlib import Path

HERE = Path(__file__).parent
LABELS = HERE / "second_rater" / "labels"
TASKS = HERE / "second_rater" / "tasks"

# task -> (census sheet, id column)
SHEETS = {
    "expert_errors": ("expert_error_census.csv", "pattern_id"),
    "expert_warnings": ("expert_warning_census.csv", "pattern_id"),
    "agent_errors": ("agent_error_census.csv", "item_id"),
    "agent_warnings": ("agent_warning_census.csv", "item_id"),
    "blind_sample": ("blind_unflagged_sample.csv", "item_id"),
}

# The blinded sheet predates the census sheets and names its verdict columns differently.
BLIND_COLS = {"label": "error_found", "evidence": "error_description"}


def expand_families(task: str, verdicts: dict[str, dict]) -> dict[str, dict]:
    """A verdict on a family item applies to every pattern it merged."""
    fam_file = TASKS / f"{task}_families.json"
    if not fam_file.exists():
        return verdicts
    out = dict(verdicts)
    for fam_id, member_ids in json.loads(fam_file.read_text()).items():
        v = verdicts.get(fam_id)
        if v is None:
            continue
        out.pop(fam_id, None)
        for mid in member_ids:
            out[mid] = v
    return out


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--rater", required=True)
    ap.add_argument("--force", action="store_true", help="overwrite a census label that disagrees")
    args = ap.parse_args()

    for task, (sheet, id_col) in SHEETS.items():
        src = LABELS / f"{args.rater}_{task}.csv"
        if not src.exists():
            print(f"{task}: no labels from {args.rater} — skipped")
            continue
        with open(src, newline="") as f:
            verdicts = {r["item_id"]: r for r in csv.DictReader(f) if (r.get("label") or "").strip()}
        verdicts = expand_families(task, verdicts)

        blind = task == "blind_sample"
        label_col = BLIND_COLS["label"] if blind else "label"
        path = HERE / sheet
        with open(path, newline="") as f:
            reader = csv.DictReader(f)
            cols, rows = reader.fieldnames, list(reader)

        applied = kept = conflicts = 0
        for r in rows:
            v = verdicts.get(r[id_col])
            if v is None:
                continue
            existing = (r.get(label_col) or "").strip()
            if existing and existing != v["label"] and not args.force:
                conflicts += 1
                continue
            if existing == v["label"]:
                kept += 1
            else:
                applied += 1
            r[BLIND_COLS.get("label", "label") if blind else "label"] = v["label"]
            r["confidence"] = v.get("confidence", "")
            r[BLIND_COLS.get("evidence", "evidence") if blind else "evidence"] = v.get("evidence", "")
            r["session"] = f"app:{v.get('rater', args.rater)}@{v.get('saved_at', '')}"

        with open(path, "w", newline="") as f:
            w = csv.DictWriter(f, fieldnames=cols)
            w.writeheader()
            w.writerows(rows)

        unlabelled = sum(1 for r in rows if not (r.get(label_col) or "").strip())
        note = f", {conflicts} conflicts left as-is (use --force)" if conflicts else ""
        print(f"{task} -> {sheet}: {applied} written, {kept} already matching, {unlabelled} still blank{note}")


if __name__ == "__main__":
    main()
