"""A3(ii): draw the blinded unflagged sample (ANNOTATION_PROTOCOL.md).

n = 200: 100 agent entries with zero findings + 100 expert templates with
zero findings (one representative statement each), seed 20260823, shuffled.
Labels are left empty for the blinded annotator; estimator pre-specified in
A3 (rule of three if k=0, exact binomial CI otherwise).

Usage: uv run --frozen --no-sync python studies/study1/adjudication/draw_blind_sample.py
"""

from __future__ import annotations

import csv
import json
import random
import re
import sys
from pathlib import Path

HERE = Path(__file__).parent
sys.path.insert(0, str(HERE.parent))
from analysis_lib import EXPERT_STRATA, run_meta, template_key  # noqa: E402

E1_RAW = HERE.parent / "results" / "E1_headline_ai_corpus" / "raw" / "entries.jsonl"
E2_RAW = HERE.parent / "results" / "E2_expert_specificity" / "raw"
DATASET = HERE.parent / "corpus" / "agent" / "run_omop_query_dataset.json"
SEED = 20260823
N_AGENT = N_EXPERT = 100

COLS = ["item_id", "source", "sql", "error_found", "error_description", "confidence", "session"]


_CDM_TABLE = re.compile(
    r"\b(?:condition_occurrence|drug_exposure|procedure_occurrence|measurement|observation|visit_occurrence|"
    r"visit_detail|device_exposure|person|death|specimen|note|note_nlp|episode|episode_event|observation_period|"
    r"payer_plan_period|cost|concept|concept_ancestor|concept_relationship|concept_synonym|drug_strength|"
    r"drug_era|condition_era|dose_era|cohort|fact_relationship|care_site|provider|location)\b",
    re.IGNORECASE,
)
_CONCEPT_FILTER = re.compile(r"\b\w*concept_id\b\s*(?:=|<>|!=|\bin\b)", re.IGNORECASE)


def can_host_semantic_defect(sql: str) -> bool:
    """Pre-declared eligibility (Amendment A8).

    A statement can only *hide* a semantic defect if it relates more than one CDM table or constrains a
    concept id: `SELECT COUNT(*) FROM person` has nowhere for a wrong join key or a source-vs-standard
    mix-up to live, so including it would drive the miss rate toward zero by construction rather than by
    the validator being right."""
    tables = {m.group(0).lower() for m in _CDM_TABLE.finditer(sql)}
    return len(tables) >= 2 or bool(_CONCEPT_FILTER.search(sql))


def main() -> None:
    out_path = HERE / "blind_unflagged_sample.csv"
    if out_path.exists():
        with open(out_path) as f:
            if any(r["error_found"].strip() for r in csv.DictReader(f)):
                sys.exit("blind_unflagged_sample.csv already contains labels; refusing to overwrite.")

    rng = random.Random(SEED)

    # agent: entries with zero findings of any severity
    sql_by_id = {e["id"]: e["sql_query"] for e in json.loads(DATASET.read_text())}
    with open(E1_RAW) as fh:
        clean_entries = [json.loads(l)["id"] for l in fh if not json.loads(l)["violations"]]
    agent_ids = rng.sample(sorted(clean_entries), N_AGENT)
    rows = [{"item_id": f"U-A{i}", "source": "agent", "sql": sql_by_id[i]} for i in agent_ids]

    # expert: templates whose every instance is finding-free, restricted by A8 to statements that could
    # host a semantic defect, represented by their RICHEST instance rather than the first one seen
    pkg_stratum = {p: s for s, spec in EXPERT_STRATA.items() for p in spec["packages"]}
    clean: dict[str, tuple[str, str]] = {}
    dirty: set[str] = set()
    for path in sorted(E2_RAW.glob("*.json")):
        for stmt in json.loads(path.read_text())["results"]:
            sql = stmt["query"]
            t = template_key(sql)
            if (stmt.get("errors") or []) or (stmt.get("warnings") or []):
                dirty.add(t)
            elif t not in clean or len(sql) > len(clean[t][1]):
                clean[t] = (path.stem, sql)
    pool = sorted(t for t in clean if t not in dirty and can_host_semantic_defect(clean[t][1]))
    for t in rng.sample(pool, N_EXPERT):
        pkg, sql = clean[t]
        rows.append({"item_id": f"U-E{len(rows)}", "source": f"expert:{pkg}:{pkg_stratum.get(pkg, '?')}", "sql": sql})

    rng.shuffle(rows)
    for r in rows:
        r.update({c: "" for c in COLS if c not in r})
    with open(out_path, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=COLS)
        w.writeheader()
        w.writerows(rows)

    meta = run_meta(
        [E1_RAW, DATASET],
        {
            "study": "A3_blind_unflagged_sample",
            "seed": SEED,
            "agent_pool": len(clean_entries),
            "expert_eligible_template_pool": len(pool),
            "expert_eligibility": "A8: >=2 CDM tables or a concept_id filter; richest instance per template",
            "n_agent": N_AGENT,
            "n_expert": N_EXPERT,
        },
    )
    (HERE / "blind_sample_meta.json").write_text(json.dumps(meta, indent=2))
    print(
        f"wrote {out_path}: {len(rows)} items (agent pool {len(clean_entries)}, expert clean-template pool {len(pool)})"
    )


if __name__ == "__main__":
    main()
