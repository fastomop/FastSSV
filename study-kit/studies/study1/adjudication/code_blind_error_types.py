"""Code the blinded sample's free-text descriptions into error TYPES for the Good-Turing estimate.

The completeness estimate asks how much probability mass sits on defect kinds nothing has seen. That only
works if a type means the same thing on both sides of the join: a miss whose defect an existing rule already
targets is a RECALL gap and must merge with that rule's census type, while a miss no rule targets is a
genuinely new type and is what the estimate is about. So each item maps either to an existing `rule_id` or to
a new slug, and the mapping records which.

Classification keys on the PRIMARY (first-stated) defect in each description; several items describe more
than one, and the protocol's unit is one type per item. Writes raw/blind_sample_error_types.json plus a
reviewable raw/blind_sample_error_types_audit.csv pairing every verdict with the text it came from.

With --resolved RATER the consensus labels are coded instead (A9): that rater's resolutions override the
primary label, and an item that went through resolution is coded from its resolution note, because the note
states which claims survived discussion and the original description may lead with one that did not. Output
goes to the "_resolved" files so the as-labeled coding is never overwritten.

Usage: uv run --frozen --no-sync python studies/study1/adjudication/code_blind_error_types.py [--resolved RATER]
"""

from __future__ import annotations

import argparse
import csv
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).parent
sys.path.insert(0, str(HERE / "second_rater"))
from build_resolution_sheet import load_resolutions  # noqa: E402

SCORED = HERE / "raw" / "blind_sample_scored.csv"

# (regex on the primary defect, type, covered-by-an-existing-rule?). First match wins, so the more specific
# patterns come first.
RULES: list[tuple[str, str, bool]] = [
    (r"observation_period join can fan out", "observation_period_join_fanout", False),
    (
        r"self-join pairs every|join pairs every|joins all occurrences of both|produces every pairing|any-pair self-join",
        "unordered_pair_join_sequencing",
        False,
    ),
    (
        r"GROUP BY .* groups on (the )?raw column|GROUP BY on the raw (concept )?name with COALESCE",
        "group_by_raw_vs_coalesced_projection",
        False,
    ),
    (r"GETDATE\(\) is SQL Server|DATEADD is SQL Server", "tsql_function_in_postgres", False),
    (r"WITH \.\.\. INSERT must", "cte_preceding_insert_syntax", False),
    (r"is unqualified|are unqualified", "anti_patterns.ambiguous_column_reference", True),
    (r"EXTRACT\(epoch FROM", "temporal.date_diff_interval_comparison", True),
    (r"NULL = 0 is UNKNOWN|NULL can .*=|can produce NULL, and NULL", "anti_patterns.null_comparison_operator", True),
    (r"no lower bound", "unbounded_signed_interval", False),
    (r"sentinel that must exceed", "sentinel_ceiling_assumption", False),
    (r"No division guard|NULLIF", "unguarded_division", False),
    (r"lowercase domain literals|case-sensitive", "case_mismatched_vocabulary_literal", False),
    (
        r"collides with the .* analysis of the same ID|the same ID that .* writes into the same",
        "analysis_id_collision",
        False,
    ),
    (r"not unique|is not unique|non-unique", "join_on_non_unique_key", False),
    (r"outer join to .* is redundant", "redundant_rejoin_of_subquery", False),
    (r"lacks PARTITION BY", "window_missing_partition_by", False),
    (r"hardcoded literal", "hardcoded_value_reported_as_computed", False),
    (r"Age is computed against CURRENT_DATE", "age_anchored_to_wrong_date", False),
    (
        r"are (SNOMED|RxNorm) concept codes, not OMOP concept IDs|concept codes .{0,80}passed here as OMOP concept IDs",
        "concept_code_used_as_concept_id",
        False,
    ),
    (
        r"which is acetaminophen|the comment says|the constant and the comment disagree|counts the opposite ethnicity",
        "wrong_concept_id_for_stated_intent",
        False,
    ),
    (r"Propagates the .* defect", "join_on_non_unique_key", False),
    (r"TO_CHAR\(n, '00'\)", "to_char_numeric_sign_space", False),
    # Patterns below occur only in resolution notes (consensus coding), where the note restates the defect
    # that survived discussion rather than the description's first-stated claim.
    (
        r"applied to the ancestor alias|filter belongs on the descendant alias",
        "vocabulary_filter_on_wrong_alias",
        False,
    ),
    (r"COUNT\(\*\) AS num_patients counts", "count_rows_not_persons", False),
    (r"Exact concept_name match|exact ingredient-name matching", "anti_patterns.concept_name_lookup", True),
]


def classify(text: str) -> tuple[str, bool] | None:
    """Pick the EARLIEST-matching pattern, not the first in list order.

    Many descriptions report several defects ("Two errors. (1) ... (2) ..."), and the protocol's unit is one
    type per item, so the type must be the primary one. Scanning in list order captured a secondary defect
    whenever a later-mentioned pattern happened to sit higher in the list — six items were mis-typed that way.
    Position in the annotator's own text is the ordering they gave."""
    head = " ".join(text.split())
    best: tuple[int, int, str, bool] | None = None
    for i, (pat, name, covered) in enumerate(RULES):
        m = re.search(pat, head, re.IGNORECASE)
        if m and (best is None or (m.start(), i) < (best[0], best[1])):
            best = (m.start(), i, name, covered)
    return (best[2], best[3]) if best else None


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--resolved", metavar="RATER", help="code the consensus labels after this rater's resolution")
    args = ap.parse_args()

    with open(SCORED) as fh:
        rows = [r for r in csv.DictReader(fh) if r["decoy"] == "False"]
    label = {r["item_id"]: r["error_found"].strip().lower() for r in rows}
    notes: dict[str, str] = {}
    if args.resolved:
        for (task, item), res in load_resolutions(args.resolved).items():
            if task == "blind_sample" and res["resolved_label"]:
                label[item] = res["resolved_label"].strip().lower()
                notes[item] = res["resolution_note"]
    marked = [r for r in rows if label[r["item_id"]] == "yes"]
    suffix = "_resolved" if args.resolved else ""

    types: dict[str, str] = {}
    audit = []
    unmatched = []
    for r in marked:
        text = notes.get(r["item_id"]) or r["error_description"]
        hit = classify(text)
        if hit is None:
            unmatched.append(r["item_id"])
            continue
        name, covered = hit
        types[r["item_id"]] = name
        audit.append(
            {
                "item_id": r["item_id"],
                "source": r["source"].split(":")[0],
                "error_type": name,
                "covered_by_existing_rule": covered,
                "coded_from": "resolution note" if r["item_id"] in notes else "description",
                "text_head": " ".join(text.split())[:180],
            }
        )

    if unmatched:
        print(f"UNCLASSIFIED ({len(unmatched)}): {unmatched}")
        for r in marked:
            if r["item_id"] in unmatched:
                print(
                    f"  {r['item_id']}: {' '.join((notes.get(r['item_id']) or r['error_description']).split())[:170]}"
                )

    (HERE / "raw" / f"blind_sample_error_types{suffix}.json").write_text(json.dumps(types, indent=1, sort_keys=True))
    with open(HERE / "raw" / f"blind_sample_error_types{suffix}_audit.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(audit[0].keys()))
        w.writeheader()
        w.writerows(sorted(audit, key=lambda r: (r["error_type"], r["item_id"])))

    import collections

    c = collections.Counter(t for t in types.values())
    cov = {name for _, name, covered in RULES if covered}
    print(f"\ncoded {len(types)}/{len(marked)} marked items into {len(c)} types\n")
    print("| Error type | Items | Covered by an existing rule |\n|---|---|---|")
    for t, n in c.most_common():
        print(f"| `{t}` | {n} | {'yes' if t in cov else 'NO'} |")
    new_types = [t for t in c if t not in cov]
    print(
        f"\n{len(new_types)} of {len(c)} types have no rule; they cover "
        f"{sum(n for t, n in c.items() if t not in cov)} of {len(types)} coded misses."
    )


if __name__ == "__main__":
    main()
