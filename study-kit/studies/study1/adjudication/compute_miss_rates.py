"""False-negative (miss) rates, from the two oracles that can supply one.

Precision comes from the census; neither census can give a miss rate, because a census only enumerates what
the validator flagged. Two independent oracles supply the negatives:

  seeded (E3)     — a known defect is injected into a clean expert template, so ground truth is exact. The
                    mutators produce SILENT defects: concept_swap turns `condition_concept_id` into
                    `condition_source_concept_id` inside a filter, which binds and executes and simply returns
                    the wrong rows. This is the oracle that speaks to the "silently wrong analytics" claim.
                    Its limit is that it only sees defect kinds we chose to inject.
  execution       — DuckDB refuses to bind a real agent query. Ground truth is external to us, on real code
                    rather than mutants, but it only sees defects that BREAK BINDING — the opposite class,
                    and the class a database would catch on its own anyway.

Neither is an ecological miss rate over all defects in the wild: that needs the blinded unflagged sample,
which has not been drawn. The two are reported separately and must not be pooled — different populations,
different defect classes, different denominators.

Usage: uv run --frozen --no-sync python studies/study1/adjudication/compute_miss_rates.py
"""

from __future__ import annotations

import csv
import sys
from pathlib import Path

HERE = Path(__file__).parent
E3 = HERE.parent / "results" / "E3_mutation_benchmark" / "recall.csv"
EXEC = HERE / "raw" / "exec_recall.csv"

sys.path.insert(0, str(HERE))
from compute_precision import clopper_pearson  # noqa: E402

# Whether the injected defect still binds and runs. A silent defect is the one the paper's claim is about.
SILENT = {
    "concept_swap": "silent — wrong rows returned",
    "join_key_break": "silent — wrong rows returned",
    "datetime_literal": "silent — boundary rows lost",
    "age_arithmetic": "silent — off-by-one ages",
    "limit_no_order": "silent — nondeterministic rows",
    "vocab_insert": "loud — writes to a vocabulary table",
    "type_mismatch": "loud — type error",
}


def pct(x: float) -> str:
    return f"{x:.1%}"


def main() -> None:
    print("# Study 1 — miss (false-negative) rates\n")
    print("Two oracles, two defect classes, reported separately. Neither is an ecological miss rate.\n")

    print("## Seeded defects (E3) — the silent-defect oracle\n")
    print("Miss rate = 1 - recall on templates where the mutator applied. Ground truth exact by construction.\n")
    print("| Injected defect | Character | Templates | Miss rate | 95% CI |\n|---|---|---|---|---|")
    with open(E3) as fh:
        rows = list(csv.DictReader(fh))
    for r in sorted(rows, key=lambda r: -float(r["recall"])):
        n, rec = int(r["eligible_templates"]), float(r["recall"])
        char = SILENT.get(r["mutator"], "?")
        if r["meets_floor"] != "True":
            print(f"| `{r['mutator']}` | {char} | {n} | — | below the pre-declared floor |")
            continue
        lo, hi = float(r["ci_low"]), float(r["ci_high"])
        print(f"| `{r['mutator']}` | {char} | {n} | **{pct(1 - rec)}** | [{pct(1 - hi)}, {pct(1 - lo)}] |")

    silent = [r for r in rows if r["meets_floor"] == "True" and SILENT.get(r["mutator"], "").startswith("silent")]
    if silent:
        worst = max(silent, key=lambda r: 1 - float(r["recall"]))
        print(
            f"\nAcross the silent classes that meet the floor, the miss rate ranges from "
            f"{pct(1 - max(float(r['recall']) for r in silent))} to "
            f"{pct(1 - min(float(r['recall']) for r in silent))}; the weak class is "
            f"`{worst['mutator']}` at {pct(1 - float(worst['recall']))}."
        )

    print("\n## Execution oracle (agent corpus) — the binding-defect class\n")
    with open(EXEC) as fh:
        er = list(csv.DictReader(fh))
    defect = [r for r in er if r["bucket"].startswith("defect_")]
    miss = [r for r in defect if r["flagged_error"] == "0"]
    lo, hi = clopper_pearson(len(miss), len(defect))
    print(
        f"Queries the database rejects, environment artifacts excluded: {len(defect)}. "
        f"FastSSV missed {len(miss)}.\n\n**Miss rate: {len(miss)}/{len(defect)} = {pct(len(miss) / len(defect))}** "
        f"[{pct(lo)}, {pct(hi)}]."
    )
    sem = [r for r in defect if r["bucket"] != "defect_syntax"]
    sem_miss = [r for r in sem if r["flagged_error"] == "0"]
    lo, hi = clopper_pearson(len(sem_miss), len(sem))
    print(
        f"\nExcluding syntax errors: {len(sem_miss)}/{len(sem)} = {pct(len(sem_miss) / len(sem))} [{pct(lo)}, {pct(hi)}]."
    )

    print("\n### Where the misses are\n")
    print("| Defect bucket | Rejected by DB | Missed | Miss rate |\n|---|---|---|---|")
    buckets: dict[str, list] = {}
    for r in defect:
        buckets.setdefault(r["bucket"], []).append(r)
    for b, rs in sorted(buckets.items(), key=lambda kv: -len(kv[1])):
        m = sum(1 for r in rs if r["flagged_error"] == "0")
        print(f"| `{b}` | {len(rs)} | {m} | {pct(m / len(rs))} |")

    print(
        "\nThese are the *least* costly misses: the database rejects the query, so the error surfaces on the "
        "first run rather than propagating into results. The costly misses are silent ones, which this oracle "
        "cannot see by construction — only the seeded benchmark above, and a blinded sample, can."
    )


if __name__ == "__main__":
    main()
