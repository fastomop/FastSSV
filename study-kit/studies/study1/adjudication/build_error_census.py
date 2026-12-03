"""Build the error-severity census worksheets from the frozen E1/E2 raw outputs.

Expert corpus: every non-scope, non-syntactic finding is grouped into
(rule_id, normalized-message) patterns, per severity tier ->
expert_error_census.csv (P-prefixed ids) and expert_warning_census.csv
(W-prefixed ids; Amendment A2 triage) — one row per pattern, with up to 3
example SQL statements from distinct packages; every underlying instance
goes to raw/expert_{error,warning}_instances.jsonl for spot-checks and
pattern splitting.

Agent corpus: every error-severity finding -> agent_error_census.csv (one row
per finding, entry SQL joined from the source dataset).

Row order is shuffled (seed 20260823) to mitigate order effects. Label
columns are left empty for the annotator (see ANNOTATION_PROTOCOL.md).

Usage: uv run --frozen --no-sync python studies/study1/adjudication/build_error_census.py
"""

from __future__ import annotations

import argparse
import csv
import json
import random
import re
import sys
from pathlib import Path

import os

SCRIPT_DIR = Path(__file__).parent
sys.path.insert(0, str(SCRIPT_DIR.parent))
# FASTSSV_CENSUS_DIR lets a re-run build its worksheets beside, never over, labelled ones.
HERE = Path(os.environ.get("FASTSSV_CENSUS_DIR", SCRIPT_DIR))
from analysis_lib import (  # noqa: E402
    EXPERT_STRATA,
    is_syntactic,
    run_meta,
    scope_table,
    template_key,
)

RESULTS_ROOT = Path(os.environ.get("FASTSSV_RESULTS_ROOT", SCRIPT_DIR.parent / "results"))
E1_RAW = RESULTS_ROOT / "E1_headline_ai_corpus" / "raw" / "entries.jsonl"
E2_RAW = RESULTS_ROOT / "E2_expert_specificity" / "raw"
AGENT_DATASET = SCRIPT_DIR.parent / "corpus" / "agent" / "run_omop_query_dataset.json"

SEED = 20260823
LABEL_COLS = ["label", "confidence", "evidence", "session"]


_CDM_COLUMN = re.compile(r"\b[a-z][a-z0-9_]*_(?:concept_id|source_value|datetime|date|id)\b")
_CDM_TABLE = re.compile(
    r"\b(?:condition_occurrence|drug_exposure|procedure_occurrence|measurement|observation|visit_occurrence|"
    r"visit_detail|device_exposure|person|death|specimen|note|note_nlp|episode|episode_event|observation_period|"
    r"payer_plan_period|cost|concept|concept_ancestor|concept_relationship|concept_synonym|drug_strength|"
    r"drug_era|condition_era|dose_era|cohort|cohort_definition|fact_relationship|care_site|provider|location)\b"
)
_LIST = re.compile(r"(<col>|<table>|_)(\s*,\s*(?:<col>|<table>|_))+")


def pattern_key(message: str) -> str:
    """Collapse a message to its finding *kind*.

    Masking only quoted fragments and numbers leaves the object names in the prose, which splits one finding into
    dozens of look-alike patterns keyed on which column or table happened to be named — the A5/A6 artifact. Column
    and table names and comma lists are therefore masked too, so `observation_period joined to measurement …` and
    `… joined to drug_exposure …` are one pattern, judged once."""
    s = re.sub(r"`[^`]*`|'[^']*'|\d+", "_", message)
    s = _CDM_TABLE.sub("<table>", _CDM_COLUMN.sub("<col>", s))
    s = _LIST.sub(r"\1", s)
    return re.sub(r"\s+", " ", re.sub(r"_+", "_", s)).strip()[:120]


def build_expert(severity: str, id_prefix: str) -> tuple[list[dict], list[dict]]:
    pkg_stratum = {p: s for s, spec in EXPERT_STRATA.items() for p in spec["packages"]}
    patterns: dict[tuple[str, str], dict] = {}
    instances: list[dict] = []
    finding_key = "errors" if severity == "error" else "warnings"
    for path in sorted(E2_RAW.glob("*.json")):
        pkg = path.stem
        for stmt in json.loads(path.read_text())["results"]:
            for v in stmt.get(finding_key) or []:
                rid = v.get("rule_id", "?")
                if v.get("severity") != severity or is_syntactic(rid) or scope_table(v) is not None:
                    continue
                msg = v.get("issue") or v.get("message") or ""
                key = (rid, pattern_key(msg))
                p = patterns.setdefault(
                    key,
                    {
                        "rule_id": rid,
                        "message_pattern": key[1],
                        "example_message": msg,
                        "n_violations": 0,
                        "templates": set(),
                        "packages": set(),
                        "examples": {},  # package -> sql
                    },
                )
                p["n_violations"] += 1
                p["templates"].add(template_key(stmt["query"]))
                p["packages"].add(pkg)
                if len(p["examples"]) < 3 and pkg not in p["examples"]:
                    p["examples"][pkg] = stmt["query"]
                instances.append(
                    {
                        "pattern_rule": rid,
                        "pattern": key[1],
                        "package": pkg,
                        "stratum": pkg_stratum.get(pkg, "?"),
                        "message": msg,
                        "sql": stmt["query"],
                    }
                )

    rows = []
    for (rid, _), p in sorted(patterns.items()):
        ex = list(p["examples"].items())
        row = {
            "pattern_id": "",  # assigned after shuffling
            "rule_id": rid,
            "message_pattern": p["message_pattern"],
            "example_message": p["example_message"],
            "n_violations": p["n_violations"],
            "n_templates": len(p["templates"]),
            "n_packages": len(p["packages"]),
            "packages": ";".join(sorted(p["packages"])),
        }
        for i in range(3):
            row[f"example_pkg_{i + 1}"] = ex[i][0] if i < len(ex) else ""
            row[f"example_sql_{i + 1}"] = ex[i][1] if i < len(ex) else ""
        row.update({c: "" for c in LABEL_COLS})
        rows.append(row)

    random.Random(SEED).shuffle(rows)
    for i, row in enumerate(rows, 1):
        row["pattern_id"] = f"{id_prefix}{i:03d}"
    for inst in instances:
        inst["pattern_id"] = next(
            r["pattern_id"]
            for r in rows
            if r["rule_id"] == inst["pattern_rule"] and r["message_pattern"] == inst["pattern"]
        )
    return rows, instances


def build_agent() -> tuple[list[dict], dict[str, list[str]]]:
    """One row per (rule, exact message) — the same factual claim, however many queries it fired on.

    The message is NOT masked here: `Column 'state' does not exist in table 'person'` and
    `Column 'invalid_reason' does not exist in table 'concept_ancestor'` are different claims needing separate
    verification, so they stay separate items. Up to three member queries are carried so the annotator can check
    that the verdict holds across them (and say so in the evidence if it does not)."""
    sql_by_id = {e["id"]: e["sql_query"] for e in json.loads(AGENT_DATASET.read_text())}
    groups: dict[tuple[str, str], dict] = {}
    with open(E1_RAW) as f:
        for line in f:
            d = json.loads(line)
            for v in d["violations"]:
                rid = v.get("rule_id", "?")
                if v.get("severity") != "error" or is_syntactic(rid):
                    continue
                msg = v.get("message") or v.get("issue") or ""
                g = groups.setdefault(
                    (rid, msg),
                    {"rule_id": rid, "message": msg, "n_findings": 0, "entries": [], "examples": {}},
                )
                g["n_findings"] += 1
                if d["id"] not in g["entries"]:
                    g["entries"].append(d["id"])
                if len(g["examples"]) < 3 and d["id"] not in g["examples"]:
                    g["examples"][d["id"]] = sql_by_id.get(d["id"], "")

    rows = []
    for g in groups.values():
        ex = list(g["examples"].items())
        row = {
            "item_id": "",  # assigned after shuffling
            "rule_id": g["rule_id"],
            "message": g["message"],
            "n_findings": g["n_findings"],
            "n_entries": len(g["entries"]),
            "entry_id": ex[0][0],
            "sql": ex[0][1],
        }
        for i in range(1, 3):
            row[f"example_entry_{i + 1}"] = ex[i][0] if i < len(ex) else ""
            row[f"example_sql_{i + 1}"] = ex[i][1] if i < len(ex) else ""
        row.update({c: "" for c in LABEL_COLS})
        row["_entries"] = g["entries"]
        rows.append(row)

    random.Random(SEED).shuffle(rows)
    members = {}
    for i, row in enumerate(rows, 1):
        row["item_id"] = f"A{i:03d}"
        members[row["item_id"]] = [str(e) for e in row.pop("_entries")]
    return rows, members


def build_agent_warnings() -> tuple[list[dict], dict[str, list[str]]]:
    """One row per (rule, masked message pattern).

    Warning volume on the agent corpus is far more repetitive than error volume — 916 distinct messages over
    52 masked patterns — so exact-message grouping would produce hundreds of near-identical judgements. The
    same masking the expert warning census uses applies here. `message` carries a concrete instance, so the
    annotator judges a real claim rather than a template, with the pattern alongside it for transparency."""
    sql_by_id = {e["id"]: e["sql_query"] for e in json.loads(AGENT_DATASET.read_text())}
    groups: dict[tuple[str, str], dict] = {}
    with open(E1_RAW) as f:
        for line in f:
            d = json.loads(line)
            for v in d["violations"]:
                rid = v.get("rule_id", "?")
                if v.get("severity") != "warning" or is_syntactic(rid):
                    continue
                msg = v.get("message") or v.get("issue") or ""
                g = groups.setdefault(
                    (rid, pattern_key(msg)),
                    {
                        "rule_id": rid,
                        "message_pattern": pattern_key(msg),
                        "message": msg,
                        "n_findings": 0,
                        "entries": [],
                        "examples": {},
                    },
                )
                g["n_findings"] += 1
                if d["id"] not in g["entries"]:
                    g["entries"].append(d["id"])
                if len(g["examples"]) < 3 and d["id"] not in g["examples"]:
                    g["examples"][d["id"]] = sql_by_id.get(d["id"], "")

    rows = []
    for g in groups.values():
        ex = list(g["examples"].items())
        row = {
            "item_id": "",  # assigned after shuffling
            "rule_id": g["rule_id"],
            "message_pattern": g["message_pattern"],
            "message": g["message"],
            "n_findings": g["n_findings"],
            "n_entries": len(g["entries"]),
            "entry_id": ex[0][0],
            "sql": ex[0][1],
        }
        for i in range(1, 3):
            row[f"example_entry_{i + 1}"] = ex[i][0] if i < len(ex) else ""
            row[f"example_sql_{i + 1}"] = ex[i][1] if i < len(ex) else ""
        row.update({c: "" for c in LABEL_COLS})
        row["_entries"] = g["entries"]
        rows.append(row)

    random.Random(SEED).shuffle(rows)
    members = {}
    for i, row in enumerate(rows, 1):
        row["item_id"] = f"AW{i:03d}"
        members[row["item_id"]] = [str(e) for e in row.pop("_entries")]
    return rows, members


def write_csv(path: Path, rows: list[dict]) -> None:
    with open(path, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        w.writeheader()
        w.writerows(rows)


ALL_SHEETS = (
    "expert_error_census.csv",
    "expert_warning_census.csv",
    "agent_error_census.csv",
    "agent_warning_census.csv",
)


def refuse_if_labeled(names: tuple[str, ...] = ALL_SHEETS) -> None:
    """Regenerating shuffles rows and empties label columns — never clobber started work."""
    for name in names:
        path = HERE / name
        if not path.exists():
            continue
        with open(path) as f:
            if any(any(r.get(c, "").strip() for c in LABEL_COLS) for r in csv.DictReader(f)):
                sys.exit(f"{name} already contains labels; refusing to overwrite. Move it aside to rebuild.")


def main(agent_warnings_only: bool = False) -> None:
    # The error censuses are adjudicated; the agent warning sheet was added afterwards (Amendment A7) and is
    # built on its own so regenerating it cannot disturb labelled work.
    if agent_warnings_only:
        refuse_if_labeled(("agent_warning_census.csv",))
        rows, members = build_agent_warnings()
        write_csv(HERE / "agent_warning_census.csv", rows)
        (HERE / "raw").mkdir(parents=True, exist_ok=True)
        (HERE / "raw" / "agent_warning_members.json").write_text(json.dumps(members, indent=1))
        print(
            f"agent warnings: {len(rows)} patterns / {sum(r['n_findings'] for r in rows)} findings / "
            f"{len({e for es in members.values() for e in es})} entries"
        )
        return

    refuse_if_labeled()
    expert_rows, instances = build_expert("error", "P")
    warn_rows, warn_instances = build_expert("warning", "W")
    agent_rows, agent_members = build_agent()

    write_csv(HERE / "expert_error_census.csv", expert_rows)
    write_csv(HERE / "expert_warning_census.csv", warn_rows)
    write_csv(HERE / "agent_error_census.csv", agent_rows)

    HERE.mkdir(parents=True, exist_ok=True)
    (HERE / "raw").mkdir(exist_ok=True)
    for name, insts in (("expert_error_instances", instances), ("expert_warning_instances", warn_instances)):
        with open(HERE / "raw" / f"{name}.jsonl", "w") as f:
            for inst in insts:
                f.write(json.dumps(inst) + "\n")
    # item -> the agent entries it covers, so one verdict expands back to per-finding counts
    (HERE / "raw" / "agent_error_members.json").write_text(json.dumps(agent_members, indent=1))

    meta = run_meta(
        [E1_RAW, AGENT_DATASET, HERE / "raw" / "expert_error_instances.jsonl"],
        {
            "study": "adjudication_error_census",
            "design": "census",
            "seed": SEED,
            "expert_patterns": len(expert_rows),
            "expert_error_violations": sum(r["n_violations"] for r in expert_rows),
            "expert_instances": len(instances),
            "expert_warning_patterns": len(warn_rows),
            "expert_warning_violations": sum(r["n_violations"] for r in warn_rows),
            "agent_error_items": len(agent_rows),
            "agent_error_findings": sum(r["n_findings"] for r in agent_rows),
            "agent_entries_with_error": len({e for es in agent_members.values() for e in es}),
        },
    )
    (HERE / "census_meta.json").write_text(json.dumps(meta, indent=2))
    print(
        f"expert errors: {len(expert_rows)} patterns / {len(instances)} instances; "
        f"expert warnings: {len(warn_rows)} patterns / {len(warn_instances)} instances; "
        f"agent: {len(agent_rows)} items / {sum(r['n_findings'] for r in agent_rows)} findings / "
        f"{len({e for es in agent_members.values() for e in es})} entries"
    )


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument(
        "--agent-warnings",
        action="store_true",
        help="build only agent_warning_census.csv, leaving the adjudicated error sheets untouched",
    )
    main(agent_warnings_only=ap.parse_args().agent_warnings)
