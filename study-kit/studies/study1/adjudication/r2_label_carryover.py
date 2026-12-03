"""Carry adjudicated error-tier labels over to the r2 run (ANNOTATION_PROTOCOL.md A12(iv)).

An r2 error finding inherits the label of the frozen item with the same translated rule id and the same unit
(agent: entry; expert: template). The census filters apply unchanged: syntax findings are dropped on both
corpora, and expert findings the scope classifier assigns to a non-CDM table are out of scope. Findings with no such item are written to r2_new_error_items.csv for two-rater
labelling; frozen items r2 no longer reports are listed too, so a lost true positive is visible.

Usage: uv run --frozen --no-sync python studies/study1/adjudication/r2_label_carryover.py <r2_results_dir>
"""

from __future__ import annotations

import collections
import csv
import json
import sys
from pathlib import Path

HERE = Path(__file__).parent
sys.path.insert(0, str(HERE.parent))
from analysis_lib import is_syntactic, scope_table, template_key  # noqa: E402
from compare_revision import current_id  # noqa: E402


def frozen_agent() -> dict[tuple[str, str], tuple[str, str]]:
    members = json.loads((HERE / "raw" / "agent_error_members.json").read_text())
    out = {}
    with open(HERE / "agent_error_census.csv") as fh:
        for row in csv.DictReader(fh):
            for entry in members.get(row["item_id"], [row["entry_id"]]):
                out[(current_id(row["rule_id"]), str(entry))] = (row["item_id"], (row["label"] or "unlabelled").strip())
    return out


def frozen_expert() -> dict[tuple[str, str], tuple[str, str]]:
    with open(HERE / "expert_error_census.csv") as fh:
        patterns = {r["pattern_id"]: r for r in csv.DictReader(fh)}
    out = {}
    with open(HERE / "raw" / "expert_error_instances.jsonl") as fh:
        for line in fh:
            i = json.loads(line)
            pat = patterns.get(i["pattern_id"])
            if pat is not None:
                unit = (current_id(i["pattern_rule"]), template_key(i["sql"]))
                out[unit] = (pat["pattern_id"], (pat["label"] or "unlabelled").strip())
    return out


def r2_agent(root: Path) -> dict[tuple[str, str], str]:
    found = {}
    with open(root / "E1_headline_ai_corpus" / "raw" / "entries.jsonl") as fh:
        for line in fh:
            d = json.loads(line)
            for v in d["violations"]:
                if v.get("severity") == "error" and not is_syntactic(v["rule_id"]):
                    found.setdefault((current_id(v["rule_id"]), str(d["id"])), v.get("message", ""))
    return found


def r2_expert(root: Path) -> dict[tuple[str, str], tuple[str, str, str]]:
    found = {}
    for path in sorted((root / "E2_expert_specificity" / "raw").glob("*.json")):
        with open(path) as fh:
            for s in json.load(fh)["results"]:
                for v in s.get("errors") or []:
                    if is_syntactic(v["rule_id"]) or scope_table(v) is not None:
                        continue
                    unit = (current_id(v["rule_id"]), template_key(s["query"]))
                    found.setdefault(unit, (path.stem, v.get("issue", ""), s["query"]))
    return found


def main() -> None:
    root = Path(sys.argv[1])
    rows = []
    summary = []
    for corpus, frozen, revised in (
        ("agent", frozen_agent(), r2_agent(root)),
        ("expert", frozen_expert(), r2_expert(root)),
    ):
        inherited = collections.Counter()
        for unit, info in revised.items():
            if unit in frozen:
                inherited[frozen[unit][1]] += 1
                continue
            message = info if corpus == "agent" else info[1]
            where = f"entry {unit[1]}" if corpus == "agent" else info[0]
            sql = "" if corpus == "agent" else info[2]
            rows.append({"corpus": corpus, "rule_id": unit[0], "unit": where, "message": message, "sql": sql})
        dropped = collections.Counter(label for unit, (_, label) in frozen.items() if unit not in revised)
        summary.append(
            f"{corpus}: {len(revised)} r2 error units; inherited {sum(inherited.values())} {dict(inherited)}; "
            f"new {len(revised) - sum(inherited.values())}; frozen units no longer reported {dict(dropped)}"
        )
    with open(HERE / "r2_new_error_items.csv", "w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=["corpus", "rule_id", "unit", "message", "sql"])
        w.writeheader()
        w.writerows(sorted(rows, key=lambda r: (r["corpus"], r["rule_id"], r["unit"])))
    print("\n".join(summary))
    by_rule = collections.Counter((r["corpus"], r["rule_id"]) for r in rows)
    print("\nNew units by rule:")
    for (corpus, rule), n in by_rule.most_common():
        print(f"  {corpus:6} {rule}: {n}")


if __name__ == "__main__":
    main()
