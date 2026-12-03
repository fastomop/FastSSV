"""Build the second rater's task files (Amendment A5) from the Study-1 census sheets.

Tasks (labels, evidence and session of the primary annotator are STRIPPED):
  expert_errors   — every expert error pattern. Patterns of `joins.person_id_join_validation` that differ
                    only in the temp/cohort object named in the message (a masking artifact of the census
                    build) are merged into ONE family item (A5) when more than one is present; the member
                    ids go to tasks/expert_errors_families.json so a family verdict expands to its patterns
  expert_warnings — every expert warning pattern
  agent_warnings  — every agent warning pattern (Amendment A7)
  agent_errors    — the agent findings; the whole census for the primary annotator, or with --second-rater
                    the seeded 20% subset for kappa (seed 20260823, as pre-specified). Either way the
                    subset ids go to tasks/agent_errors_kappa_sample.json so it is fixed independently
  blind_sample    — the blinded items (SQL only; decoys included, key stays sealed); the whole sheet for
                    the primary annotator, or with --second-rater the seeded 20% subset, built only once the
                    blinded sample exists
Writes tasks/<task>.csv. The rater's labels go to labels/<rater>_<task>.csv via annotate_app.py;
the primary sheets are never modified.

Usage: uv run --frozen --no-sync python studies/study1/adjudication/second_rater/build_tasks.py
"""

from __future__ import annotations

import argparse
import csv
import json
import random
import re
from pathlib import Path

HERE = Path(__file__).parent
SHEETS = HERE.parent
SEED = 20260823
TASKS = HERE / "tasks"


def read(name: str) -> list[dict]:
    with open(SHEETS / name, newline="") as f:
        return list(csv.DictReader(f))


def write(name: str, rows: list[dict], cols: list[str]) -> None:
    TASKS.mkdir(exist_ok=True)
    with open(TASKS / name, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=cols)
        w.writeheader()
        w.writerows([{c: r.get(c, "") for c in cols} for r in rows])
    print(f"{name}: {len(rows)} items")


FAMILY_RULE = "joins.person_id_join_validation"
_OBJ_RE = re.compile(r"\S+\.(person_id|subject_id\w*)")  # object.column -> <object>.column


def merge_person_id_family(rows: list[dict]) -> list[dict]:
    """Collapse the person_id-join patterns (same finding, different object names) into one family row.
    Examples are taken from members in different packages; member ids go to tasks/expert_errors_families.json."""
    members = [r for r in rows if r["rule_id"] == FAMILY_RULE]
    if len(members) < 2:
        return rows
    examples: dict[str, str] = {}
    for r in members:
        for k in (1, 2, 3):
            pkg, sql = r.get(f"example_pkg_{k}", ""), r.get(f"example_sql_{k}", "")
            if sql and pkg not in examples:
                examples[pkg] = sql
            if len(examples) == 3:
                break
        if len(examples) == 3:
            break
    packages = sorted({p.strip() for r in members for p in r["packages"].split(";") if p.strip()})
    fam = {
        "pattern_id": "P-FAM-person_id_join",
        "rule_id": FAMILY_RULE,
        "message_pattern": _OBJ_RE.sub(lambda m: f"<object>.{m.group(1)}", members[0]["message_pattern"]),
        "example_message": members[0]["example_message"],
        "n_violations": str(sum(int(r["n_violations"]) for r in members)),
        "n_templates": str(sum(int(r["n_templates"]) for r in members)),
        "n_packages": str(len(packages)),
        "packages": "; ".join(packages),
    }
    for i, (pkg, sql) in enumerate(list(examples.items())[:3], 1):
        fam[f"example_pkg_{i}"], fam[f"example_sql_{i}"] = pkg, sql
    TASKS.mkdir(exist_ok=True)
    (TASKS / "expert_errors_families.json").write_text(
        json.dumps({fam["pattern_id"]: [r["pattern_id"] for r in members]}, indent=1)
    )
    first = min(i for i, r in enumerate(rows) if r["rule_id"] == FAMILY_RULE)
    out = [r for r in rows if r["rule_id"] != FAMILY_RULE]
    out.insert(min(first, len(out)), fam)
    print(f"merged {len(members)} {FAMILY_RULE} patterns into one family item")
    return out


def main(second_rater: bool = False) -> None:
    pat_cols = [
        "pattern_id",
        "rule_id",
        "message_pattern",
        "example_message",
        "n_violations",
        "n_templates",
        "n_packages",
        "packages",
        "example_pkg_1",
        "example_sql_1",
        "example_pkg_2",
        "example_sql_2",
        "example_pkg_3",
        "example_sql_3",
    ]
    write("expert_errors.csv", merge_person_id_family(read("expert_error_census.csv")), pat_cols)
    write("expert_warnings.csv", read("expert_warning_census.csv"), pat_cols)
    agent = read("agent_error_census.csv")
    # The primary annotator judges the whole census; a second rater judges a seeded 20% subset of it (A5).
    # The subset is recorded by id so it stays fixed whatever the task file holds, and is written out as its
    # own task only when a second rater actually needs one.
    rng = random.Random(SEED)
    sample = sorted(rng.sample(agent, round(0.2 * len(agent))), key=lambda r: r["item_id"])
    sampled_ids = [r["item_id"] for r in sample]
    agent_cols = [
        "item_id",
        "rule_id",
        "message",
        "n_findings",
        "n_entries",
        "entry_id",
        "sql",
        "example_entry_2",
        "example_sql_2",
        "example_entry_3",
        "example_sql_3",
    ]
    write("agent_errors.csv", sample if second_rater else agent, agent_cols)
    (TASKS / "agent_errors_kappa_sample.json").write_text(json.dumps(sampled_ids, indent=1))

    warn_sheet = SHEETS / "agent_warning_census.csv"
    if warn_sheet.exists():
        write(
            "agent_warnings.csv",
            read("agent_warning_census.csv"),
            ["item_id", "rule_id", "message_pattern", "message", "n_findings", "n_entries", "entry_id", "sql"]
            + ["example_entry_2", "example_sql_2", "example_entry_3", "example_sql_3"],
        )
    # The blinded sample is drawn after the census is adjudicated (its decoys include adjudicated agent
    # true positives), so it may not exist yet — build the other tasks and say so.
    if (SHEETS / "blind_unflagged_sample.csv").exists():
        blind = read("blind_unflagged_sample.csv")
        # Same split as the agent errors: the primary annotator judges the whole sheet, a second rater the
        # seeded 20% subset. The subset ids are recorded so it stays fixed whatever the task file holds.
        blind_sample = sorted(rng.sample(blind, round(0.2 * len(blind))), key=lambda r: r["item_id"])
        (TASKS / "blind_sample_kappa_subset.json").write_text(
            json.dumps([r["item_id"] for r in blind_sample], indent=1)
        )
        write("blind_sample.csv", blind_sample if second_rater else blind, ["item_id", "source", "sql"])
    else:
        print("blind_sample.csv: skipped — draw_blind_sample.py + add_decoys.py have not been run yet")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument(
        "--second-rater",
        action="store_true",
        help="restrict agent_errors.csv to the seeded 20% subset a second rater judges for kappa",
    )
    main(second_rater=ap.parse_args().second_rater)
