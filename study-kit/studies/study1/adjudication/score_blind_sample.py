"""A3(ii) analysis: score the labeled blinded sample against the sealed decoy key.

Run ONLY after every row of blind_unflagged_sample.csv is labeled (the key
is opened here for the first time). Reports decoy sensitivity, the miss-rate
point estimate with exact (Clopper–Pearson) 95% CIs — raw and
sensitivity-adjusted (÷ point sensitivity) — per corpus and at the template
unit for agent items, the exact corpus prevalence of the error families the
sample surfaced, and a Good–Turing estimate of error-type completeness over
census + sample true positives. Writes raw/blind_sample_scored.csv (sheet
joined with the key).

Usage: uv run --frozen --no-sync python studies/study1/adjudication/score_blind_sample.py [--exclude U-xxx ...] [--resolved RATER]
  --exclude   item ids whose "yes" label was overturned by a post-label context
              check (logged in ANNOTATION_PROTOCOL.md); reported alongside the
              as-labeled figures, never silently replacing them.
  --resolved  additionally report the consensus figures: the primary labels with
              that rater's A9 resolutions applied to the blinded items and to the
              census labels behind the Good-Turing count (A10 unit labels
              included); the as-labeled figures are always printed first.
"""

from __future__ import annotations

import argparse
import collections
import csv
import json
import math
import re
import sys
from pathlib import Path

HERE = Path(__file__).parent
sys.path.insert(0, str(HERE.parent))
sys.path.insert(0, str(HERE / "second_rater"))
from analysis_lib import template_key  # noqa: E402
from build_resolution_sheet import load_resolutions  # noqa: E402
from compare_estimates import A10_TASK, primary_rater  # noqa: E402

SHEET = HERE / "blind_unflagged_sample.csv"
KEY = HERE / "raw" / "blind_sample_decoy_key.json"
E1_RAW = HERE.parent / "results" / "E1_headline_ai_corpus" / "raw" / "entries.jsonl"
DATASET = HERE.parent / "corpus" / "agent" / "run_omop_query_dataset.json"

# Error TYPES discovered only by the sample, as coded from the annotator's free-text descriptions after
# unblinding (code_blind_error_types.py; the "_resolved" file codes the consensus items from the resolution
# notes). Item ids are specific to one draw, so this is loaded per run rather than hard-coded: a map carried
# over from a different sample would attach types to unrelated queries and silently corrupt the Good-Turing
# estimate. Absent the file, the taxonomy section is skipped rather than guessed.
TYPES_FILE = HERE / "raw" / "blind_sample_error_types.json"
TYPES_FILE_RESOLVED = HERE / "raw" / "blind_sample_error_types_resolved.json"
SCHEMA_RULE = "data_quality.schema_validation"


def sample_types(resolved: bool) -> dict[str, str]:
    path = TYPES_FILE_RESOLVED if resolved else TYPES_FILE
    return json.loads(path.read_text()) if path.exists() else {}


def schema_type(rule_id: str, message: str) -> str:
    if rule_id != "data_quality.schema_validation":
        return rule_id
    return rule_id + (":table" if message.lower().startswith("table") else ":column")


def binom_cdf(k: int, n: int, p: float) -> float:
    return sum(math.comb(n, i) * p**i * (1 - p) ** (n - i) for i in range(k + 1))


def clopper_pearson(k: int, n: int, alpha: float = 0.05) -> tuple[float, float]:
    def solve(pred, lo=0.0, hi=1.0):
        for _ in range(100):
            mid = (lo + hi) / 2
            lo, hi = (mid, hi) if pred(mid) else (lo, mid)
        return (lo + hi) / 2

    lo = 0.0 if k == 0 else solve(lambda p: 1 - binom_cdf(k - 1, n, p) < alpha / 2)
    hi = 1.0 if k == n else solve(lambda p: binom_cdf(k, n, p) > alpha / 2)
    return lo, hi


def resolved_blind_labels(rater: str, labels: dict[str, bool]) -> dict[str, bool]:
    """Primary blinded labels with the rater's A9 resolutions applied (decoys are never on that sheet)."""
    out, pending = dict(labels), []
    for (task, item), row in load_resolutions(rater).items():
        if task != "blind_sample":
            continue
        if row["resolved_label"]:
            out[item] = row["resolved_label"].strip().lower() == "yes"
        else:
            pending.append(item)
    if pending:
        sys.exit(f"{len(pending)} blinded disagreements still unresolved for {rater} ({pending[:5]}…)")
    return out


def expert_instances() -> list[tuple[dict, str | None]]:
    """Every expert error instance with its A10 item: the unit's own re-check (U..) or, for the schema pattern
    split by table, its sub-group (P002a/b, lettered in sorted table order as build_unit_review.py assigns)."""
    with open(HERE / "raw" / "expert_error_instances.jsonl") as fh:
        insts = [json.loads(line) for line in fh]
    amap = HERE / "second_rater" / "tasks" / "expert_units_map.json"
    single = (
        {(m["pattern_id"], m["template_key"]): uid for uid, m in json.loads(amap.read_text()).items()}
        if amap.exists()
        else {}
    )
    table = lambda i: re.search(r"in table '(\w+)'", i["message"]).group(1)  # noqa: E731
    split_keys = sorted({(i["pattern_id"], table(i)) for i in insts if i["pattern_rule"] == SCHEMA_RULE})
    split = {k: f"{k[0]}{'abcdefgh'[n]}" for n, k in enumerate(split_keys)}
    return [
        (
            i,
            split[(i["pattern_id"], table(i))]
            if i["pattern_rule"] == SCHEMA_RULE
            else single.get((i["pattern_id"], template_key(i["sql"]))),
        )
        for i in insts
    ]


def census_tp_types(resolved_rater: str | None) -> collections.Counter[str]:
    """True-positive census instances per error type. With a rater, that rater's resolutions and the A10 unit
    labels override the pattern labels; without one, the counts are the as-labeled figures of record."""
    res: dict[str, dict[str, str]] = collections.defaultdict(dict)
    if resolved_rater:
        a10 = HERE / "second_rater" / "labels" / f"{primary_rater()}_{A10_TASK}.csv"
        if a10.exists():
            with open(a10) as fh:
                res[A10_TASK] = {
                    r["item_id"]: r["label"].strip().lower() for r in csv.DictReader(fh) if r["label"].strip()
                }
        for (task, item), row in load_resolutions(resolved_rater).items():
            if row["resolved_label"]:
                res[task][item] = row["resolved_label"]
    types: collections.Counter[str] = collections.Counter()
    with open(HERE / "agent_error_census.csv") as fh:
        for r in csv.DictReader(fh):
            if res["agent_errors"].get(r["item_id"], r["label"]) == "true_positive":
                types[schema_type(r["rule_id"], r["message"])] += 1
    with open(HERE / "expert_error_census.csv") as fh:
        pattern_label = {r["pattern_id"]: r["label"] for r in csv.DictReader(fh)}
    for inst, a10_id in expert_instances():
        label = (
            res[A10_TASK].get(a10_id or "")
            or res["expert_errors"].get(inst["pattern_id"])
            or pattern_label[inst["pattern_id"]]
        )
        if label == "true_positive":
            types[schema_type(inst["pattern_rule"], inst["message"])] += 1
    return types


def good_turing(
    tag: str,
    labels: dict[str, bool],
    excluded: set[str],
    census: collections.Counter[str],
    sample: dict[str, str],
    types_file: Path,
) -> None:
    types = collections.Counter(census)
    for iid, t in sample.items():
        if labels.get(iid) and iid not in excluded:
            types[t] += 1
    n_total, n1 = sum(types.values()), sum(v == 1 for v in types.values())
    print(
        f"\n== Good–Turing ({tag}): {len(types)} error types over {n_total} TP instances; singletons n1={n1}; "
        f"P(unseen type) ≈ n1/N = {n1 / n_total:.3f}"
    )
    print("  types:", dict(types.most_common()))
    if not sample:
        print(
            f"  NOTE: no error-type coding for this sample ({types_file.name} absent), so the estimate covers\n"
            "  census types only and UNDERSTATES completeness uncertainty — the sample's own discoveries, which\n"
            "  are the types most likely to be singletons, are not counted. Code the free-text descriptions in\n"
            "  raw/blind_sample_scored.csv into that file (code_blind_error_types.py) and re-run to complete it."
        )


def line(label: str, k: int, n: int, sens: float | None = None) -> str:
    lo, hi = clopper_pearson(k, n)
    s = f"{label:42s} {k:3d}/{n:<4d} {100 * k / n:5.1f}%  95% CI {100 * lo:4.1f}–{100 * hi:4.1f}%"
    if sens:
        s += f"   adj: {100 * k / n / sens:5.2f}% (upper {100 * hi / sens:5.2f}%)"
    return s


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--exclude", nargs="*", default=[])
    ap.add_argument("--resolved", metavar="RATER", help="also report consensus figures with this rater's resolutions")
    args = ap.parse_args()

    with open(SHEET) as fh:
        rows = list(csv.DictReader(fh))
    unlabeled = [r["item_id"] for r in rows if not r["error_found"].strip()]
    if unlabeled:
        sys.exit(f"{len(unlabeled)} rows still unlabeled ({unlabeled[:5]}…); the key stays sealed")
    with open(KEY) as fh:
        key = json.load(fh)
    yes = {r["item_id"]: r["error_found"].strip().lower() == "yes" for r in rows}

    decoys = [r for r in rows if key[r["item_id"]]["decoy"]]
    real = [r for r in rows if not key[r["item_id"]]["decoy"]]
    caught = sum(yes[r["item_id"]] for r in decoys)
    sens = caught / len(decoys)
    print("== Positive controls")
    by_kind = collections.defaultdict(lambda: [0, 0])
    for r in decoys:
        k = key[r["item_id"]]["kind"]
        by_kind[k][1] += 1
        by_kind[k][0] += yes[r["item_id"]]
    for k, (c, n) in sorted(by_kind.items()):
        print(f"  {k:28s} {c}/{n}")
    print(line("sensitivity", caught, len(decoys)))
    print("  missed decoys:", [r["item_id"] for r in decoys if not yes[r["item_id"]]])

    def report(tag: str, excluded: set[str], labels: dict[str, bool]) -> None:
        print(f"\n== Miss rate ({tag}); sensitivity-adjusted = ÷{sens:.2f}")
        hit = lambda r: labels[r["item_id"]] and r["item_id"] not in excluded  # noqa: E731
        print(line("all unflagged items", sum(map(hit, real)), len(real), sens))
        for src in ("agent", "expert"):
            sub = [r for r in real if r["source"].split(":")[0] == src]
            print(line(f"  {src}", sum(map(hit, sub)), len(sub), sens))
        agent = [r for r in real if r["source"] == "agent"]
        tmpl = collections.defaultdict(list)
        for r in agent:
            tmpl[template_key(r["sql"])].append(r)
        print(line("  agent, template unit", sum(any(map(hit, v)) for v in tmpl.values()), len(tmpl), sens))
        print("  items marked yes:", [r["item_id"] for r in real if hit(r)])

    report("as labeled", set(), yes)
    if args.exclude:
        report(f"excluding {args.exclude}", set(args.exclude), yes)
    consensus = resolved_blind_labels(args.resolved, yes) if args.resolved else None
    if consensus is not None:
        report(f"consensus: resolved with {args.resolved}", set(args.exclude), consensus)

    # Exact corpus prevalence of the sample-discovered agent families (whole-pool, not sampled).
    with open(DATASET) as fh:
        ds = {e["id"]: e["sql_query"] for e in json.load(fh)}
    with open(E1_RAW) as fh:
        e1 = [json.loads(l) for l in fh]
    year_pat = re.compile(r"(?:birth_datetime\)|year_of_birth)\s*=\s*(\d{4})", re.I)
    future = lambda s: any(int(y) > 2026 for y in year_pat.findall(s))  # noqa: E731
    fut_all = [e for e in e1 if future(ds[e["id"]])]
    fut_clean = [e for e in fut_all if not e["violations"]]
    clean_pool = [e for e in e1 if not e["violations"]]
    print("\n== Family prevalence (exact, whole agent corpus)")
    print(
        f"  future birth-year literal: {len(fut_all)} entries; flagged {len(fut_all) - len(fut_clean)} "
        f"(all by domain_specific.person_birth_field_validation on year_of_birth); "
        f"unflagged {len(fut_clean)} = {100 * len(fut_clean) / len(clean_pool):.1f}% of the {len(clean_pool)}-entry clean pool "
        f"(EXTRACT(YEAR FROM birth_datetime) shape not covered)"
    )
    curly = [e for e in e1 if re.search(r"\{[a-z_]+\}", ds[e["id"]])]
    print(f"  curly-brace placeholders: {len(curly)} entries, {sum(not e['violations'] for e in curly)} unflagged")

    # Good–Turing completeness over error TYPES (census TPs + sample discoveries).
    excluded = set(args.exclude)
    good_turing("as labeled", yes, excluded, census_tp_types(None), sample_types(False), TYPES_FILE)
    if consensus is not None:
        good_turing(
            f"consensus: resolved with {args.resolved}",
            consensus,
            excluded,
            census_tp_types(args.resolved),
            sample_types(True),
            TYPES_FILE_RESOLVED,
        )

    out = HERE / "raw" / "blind_sample_scored.csv"
    with open(out, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()) + ["decoy", "kind", "orig_item", "expected_error"])
        w.writeheader()
        for r in rows:
            k = key[r["item_id"]]
            w.writerow(
                {
                    **r,
                    "decoy": k["decoy"],
                    "kind": k.get("kind", ""),
                    "orig_item": k.get("orig_item", ""),
                    "expected_error": k.get("expected_error", ""),
                }
            )
    print(f"\nwrote {out}")


if __name__ == "__main__":
    main()
