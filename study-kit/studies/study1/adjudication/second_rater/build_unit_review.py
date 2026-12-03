"""Build the within-group review task (Amendment A10): every expert error-tier unit outside schema validation whose
verdict was propagated from its pattern rather than inspected directly.

The census inspected up to three example queries per pattern and applied the verdict to all of its (rule, template)
units. Schema-validation units are mechanically decidable and are re-derived in code instead
(recheck_expert_schema.py); the remaining rules are context-sensitive, so each uninspected unit becomes its own item,
labelled independently by every rater with the same decision tree.

The schema pattern is also split by the table it resolves to (homogeneity guard, Amendment A10): its units do not
all reference the CDM table of that name, so each sub-group becomes one item with up to three examples from
different templates.

Writes tasks/expert_units.csv (one row per unit, in the expert task's columns so annotate_app.py renders it) and
tasks/expert_units_map.json (unit id -> pattern id and template key, for compare_estimates.py).

Usage: uv run --frozen --no-sync python studies/study1/adjudication/second_rater/build_unit_review.py
"""

from __future__ import annotations

import csv
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).parent
SHEETS = HERE.parent
sys.path.insert(0, str(SHEETS.parent))
from analysis_lib import template_key  # noqa: E402

SCHEMA_RULE = "data_quality.schema_validation"
COLS = [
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
    "parent_pattern",
]


def schema_split_items() -> list[dict]:
    """One item per (schema pattern, flagged table): P002a, P002b, ... with up to three examples from distinct templates."""
    groups: dict[tuple[str, str], dict] = {}
    with open(SHEETS / "raw" / "expert_error_instances.jsonl") as fh:
        for line in fh:
            i = json.loads(line)
            if i["pattern_rule"] != SCHEMA_RULE:
                continue
            table = re.search(r"in table '(\w+)'", i["message"]).group(1)
            g = groups.setdefault((i["pattern_id"], table), {"examples": {}, "templates": set(), "n": 0, "pkgs": set()})
            key = template_key(i["sql"])
            g["n"] += 1
            g["templates"].add(key)
            g["pkgs"].add(i["package"])
            if len(g["examples"]) < 3 and key not in g["examples"]:
                g["examples"][key] = i
    rows = []
    for n, ((pid, table), g) in enumerate(sorted(groups.items())):
        ex = list(g["examples"].values())
        row = {
            "pattern_id": f"{pid}{'abcdefgh'[n]}",
            "rule_id": SCHEMA_RULE,
            "message_pattern": ex[0]["pattern"],
            "example_message": f"{ex[0]['message']} (split of {pid}: every unit flagged on table '{table}')",
            "n_violations": g["n"],
            "n_templates": len(g["templates"]),
            "n_packages": len(g["pkgs"]),
            "packages": ";".join(sorted(g["pkgs"])),
            "parent_pattern": pid,
        }
        for k, i in enumerate(ex, 1):
            row[f"example_pkg_{k}"], row[f"example_sql_{k}"] = i["package"], i["sql"]
        rows.append(row)
    return rows


def main() -> None:
    with open(SHEETS / "expert_error_census.csv", newline="") as fh:
        patterns = {r["pattern_id"]: r for r in csv.DictReader(fh)}
    inspected = {
        pid: {template_key(r[f"example_sql_{k}"]) for k in (1, 2, 3) if r.get(f"example_sql_{k}", "").strip()}
        for pid, r in patterns.items()
    }
    units: dict[tuple[str, str], dict] = {}
    with open(SHEETS / "raw" / "expert_error_instances.jsonl") as fh:
        for line in fh:
            i = json.loads(line)
            if i["pattern_rule"] == SCHEMA_RULE:
                continue
            key = template_key(i["sql"])
            if key not in inspected[i["pattern_id"]]:
                units.setdefault((i["pattern_id"], key), i)  # first instance of the template stands for the unit

    rows, mapping = schema_split_items(), {}
    for n, ((pid, key), i) in enumerate(sorted(units.items()), 1):
        uid = f"U{n:02d}"
        mapping[uid] = {"pattern_id": pid, "template_key": key}
        rows.append(
            {
                "pattern_id": uid,
                "rule_id": i["pattern_rule"],
                "message_pattern": i["pattern"],
                "example_message": i["message"],
                "n_violations": 1,
                "n_templates": 1,
                "n_packages": 1,
                "packages": i["package"],
                "example_pkg_1": i["package"],
                "example_sql_1": i["sql"],
                "parent_pattern": pid,
            }
        )
    (HERE / "tasks").mkdir(exist_ok=True)
    with open(HERE / "tasks" / "expert_units.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=COLS)
        w.writeheader()
        w.writerows(rows)
    (HERE / "tasks" / "expert_units_map.json").write_text(json.dumps(mapping, indent=2))
    print(
        f"expert_units.csv: {len(rows)} items ({len(mapping)} single units, {len(rows) - len(mapping)} schema split groups)"
    )


if __name__ == "__main__":
    main()
