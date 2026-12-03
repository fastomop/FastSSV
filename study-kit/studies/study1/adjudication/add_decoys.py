"""A3 addendum: embed positive-control decoys into the blinded sample.

Adds 20 known-error items to blind_unflagged_sample.csv (12 E3 mutants in
expert style: 5 join_key_break, 5 concept_swap, 2 vocab_insert; 8 agent
entries with adjudicated schema true positives, excluding items discussed
individually during the census). The sheet is re-shuffled and renumbered
with opaque sequential ids so decoys are indistinguishable; the mapping and
expected errors go to raw/blind_sample_decoy_key.json — SEALED: not to be
opened until analysis. Decoys score annotator sensitivity and are excluded
from the miss-rate estimate.

Usage: uv run --frozen --no-sync python studies/study1/adjudication/add_decoys.py
"""

from __future__ import annotations

import csv
import hashlib
import json
import random
import sys
from collections import defaultdict
from pathlib import Path

HERE = Path(__file__).parent
SHEET = HERE / "blind_unflagged_sample.csv"
KEY = HERE / "raw" / "blind_sample_decoy_key.json"
MUTATIONS = HERE.parent / "results" / "E3_mutation_benchmark" / "raw" / "mutations.jsonl"
SEED = 20260824  # distinct stream from the base draw (20260823)
EXCLUDE_AGENT = {"A10586-1", "A2153-1", "A10358-1"}  # discussed individually in S3
MUTATOR_MIX = {"join_key_break": 5, "concept_swap": 5, "vocab_insert": 2}

with open(SHEET) as fh:
    rows = list(csv.DictReader(fh))
if any(r["error_found"].strip() for r in rows):
    sys.exit("sheet already contains labels; decoys must be embedded before labeling starts")
if len(rows) != 200:
    sys.exit(f"expected the 200-item base sheet, found {len(rows)} rows (decoys already added?)")

rng = random.Random(SEED)
decoys: list[tuple[dict, dict]] = []  # (sheet_row, key_record)

by_mut = defaultdict(list)
with open(MUTATIONS) as fh:
    for line in fh:
        d = json.loads(line)
        by_mut[d["mutator"]].append(d)
for mut, k in MUTATOR_MIX.items():
    pool = by_mut[mut]
    # spread across packages where possible
    rng.shuffle(pool)
    seen_pkgs: set[str] = set()
    picked = []
    for d in pool:
        if len(picked) == k:
            break
        if d["package"] in seen_pkgs and len(pool) > k:
            continue
        seen_pkgs.add(d["package"])
        picked.append(d)
    for d in picked[:k]:
        decoys.append(
            (
                {"source": f"expert:{d['package']}:{d['stratum']}", "sql": d["mutated"]},
                {
                    "decoy": True,
                    "kind": f"e3_mutant:{mut}",
                    "package": d["package"],
                    "expected_error": f"seeded {mut} mutation (see E3 generator)",
                },
            )
        )

with open(HERE / "agent_error_census.csv") as fh:
    agent_tp = [
        r
        for r in csv.DictReader(fh)
        if r["label"] == "true_positive"
        and r["rule_id"] == "data_quality.schema_validation"
        and r["item_id"] not in EXCLUDE_AGENT
    ]
seen_entries: set[str] = set()
agent_pool = []
for r in agent_tp:
    if r["entry_id"] not in seen_entries:
        seen_entries.add(r["entry_id"])
        agent_pool.append(r)
for r in rng.sample(agent_pool, 8):
    decoys.append(
        (
            {"source": "agent", "sql": r["sql"]},
            {
                "decoy": True,
                "kind": "adjudicated_agent_tp",
                "orig_item": r["item_id"],
                "expected_error": r["message"][:160],
            },
        )
    )

merged = [({k: r[k] for k in ("source", "sql")}, {"decoy": False, "orig_item": r["item_id"]}) for r in rows]
merged += decoys
rng.shuffle(merged)

COLS = ["item_id", "source", "sql", "error_found", "error_description", "confidence", "session"]
out_rows, key = [], {}
for i, (sheet_part, key_rec) in enumerate(merged, 1):
    iid = f"U-{i:03d}"
    row = {c: "" for c in COLS}
    row.update({"item_id": iid, **sheet_part})
    out_rows.append(row)
    key[iid] = key_rec

with open(SHEET, "w", newline="") as f:
    w = csv.DictWriter(f, fieldnames=COLS)
    w.writeheader()
    w.writerows(out_rows)
KEY.write_text(json.dumps(key, indent=1))

meta = json.loads((HERE / "blind_sample_meta.json").read_text())
meta.update(
    {
        "n_items_with_decoys": len(out_rows),
        "n_decoys": len(decoys),
        "decoy_seed": SEED,
        "decoy_mix": {**{f"e3:{m}": k for m, k in MUTATOR_MIX.items()}, "agent_tp": 8},
        "decoy_key_sha256": hashlib.sha256(KEY.read_bytes()).hexdigest(),
    }
)
(HERE / "blind_sample_meta.json").write_text(json.dumps(meta, indent=2))
print(f"sheet now {len(out_rows)} items ({len(decoys)} decoys embedded); key sealed at {KEY}")
