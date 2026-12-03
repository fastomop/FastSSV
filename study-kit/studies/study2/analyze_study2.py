"""Study 2 analysis (pre-specified in PROTOCOL.md §5, amended 2026-09-02).

Per run (one records.jsonl = one model on one endpoint):
  1. Arm table — final-round correctness (primary: correct on all K instances), single-instance correctness,
     execution rate, silent-wrong rate, revision rounds, completion tokens, and the guard/artifact counts added by
     the amendment: statement timeouts, truncated generations, context-budget stops, `public.`-prefixed queries.
  2. Paired risk differences with cluster-bootstrap CIs (cluster = reference template, B = 2000, seed 20260901)
     and exact McNemar p on discordant pairs. A2−A1 and A3−A1 are the confirmatory contrasts; the rest are
     exploratory. The minimum detectable difference at the observed discordance is printed for each.
  3. Round-0 detection — on the shared round-0 query: did the validator's error tier (and the full report) fire,
     cross-tabulated with what actually happened when the query ran against gold (crash / silent-wrong / correct).
     Sensitivity for gold-wrong queries (crashes and silent-wrong reported separately) and specificity on correct
     ones. The validator is re-run at analysis time; its identity is recorded in analysis_meta.json and
     cross-checked against the A2E/A4 records of the run.
Prints Markdown; writes analysis_meta.json next to each records file.

Usage: uv run --frozen --no-sync python studies/study2/analyze_study2.py <results/.../records.jsonl> [...] [--no-detection]
"""

from __future__ import annotations

import collections
import csv
import json
import math
import random
import re
import sys
from pathlib import Path

HERE = Path(__file__).parent
sys.path.insert(0, str(HERE))
from analysis_lib import run_meta  # noqa: E402

ARMS = ["A0", "A1", "A2", "A3", "A2e", "A2E", "A4", "A3c", "A1r", "A3L"]
CONFIRMATORY = {("A2", "A1"), ("A3", "A1")}
CONTRASTS = [
    ("A2", "A1"),
    ("A3", "A1"),
    ("A1", "A0"),
    ("A2", "A0"),
    ("A3", "A0"),
    ("A2e", "A0"),
    ("A2E", "A1"),
    ("A4", "A1"),
    ("A4", "A0"),
    ("A3", "A3c"),  # report content vs the extra revision opportunity alone
    ("A3c", "A1"),
    ("A3c", "A1r"),  # FastSSV's targeting: re-check only flagged queries vs every query
    ("A1r", "A1"),
    ("A3", "A1r"),
    ("A3", "A3L"),  # deterministic rules vs an LLM applying the same rules
    ("A3L", "A1"),
    ("A3L", "A3c"),
]
B, SEED = 2000, 20260901
Z_ALPHA, Z_BETA = 1.959964, 0.841621  # two-sided α = .05, power .80
PUBLIC_PREFIX = re.compile(r"\bpublic\.", re.I)


def _dataset_clusters() -> tuple[dict[str, str], str]:
    """Cluster label per question id from dataset/questions_all.csv: the reference template (amendment 2026-09-02),
    falling back to the pre-amendment question_form / family column if the dataset predates it."""
    p = HERE / "dataset" / "questions_all.csv"
    if not p.exists():
        return {}, "text-mask (dataset not built)"
    with open(p) as fh:
        rows = list(csv.DictReader(fh))
    for col in ("template", "question_form", "family"):
        if rows and col in rows[0]:
            return {r["question_id"]: r[col] for r in rows}, col
    return {}, "text-mask (no cluster column)"


_CLUSTERS, _CLUSTER_SOURCE = _dataset_clusters()


def cluster(rec: dict) -> str:
    if rec["question_id"] in _CLUSTERS:
        return _CLUSTERS[rec["question_id"]]
    q = rec["user_query"]
    for e in rec.get("entities", []):
        q = q.replace(e["concept_name"], "ENT")
    return re.sub(r"\d+(\.\d+)?", "N", q).strip()


def mcnemar(b: int, c: int) -> float:
    """Exact two-sided McNemar on discordant counts b (arm1 only) and c (arm2 only)."""
    n = b + c
    if n == 0:
        return 1.0
    k = min(b, c)
    p = sum(math.comb(n, i) for i in range(k + 1)) / 2**n
    return min(1.0, 2 * p)


def mde(n: int, psi: float) -> float | None:
    """Minimum detectable paired risk difference at discordance rate psi (Connor 1987 approximation, no cluster
    design effect — the cluster bootstrap CI is the inferential statement; this is an interpretive aid)."""
    if psi <= 0:
        return None
    d = 0.001
    while d < psi and (Z_ALPHA * math.sqrt(psi) + Z_BETA * math.sqrt(max(psi - d * d, 0))) ** 2 / (d * d) > n:
        d += 0.0005
    return d


def base_failed(rnd: dict, base_name: str) -> bool:
    return rnd["per_instance"].get(base_name) is None


def timeout_evidence(rec: dict) -> tuple[bool, bool]:
    """(final round known to be a timeout, any round timed out). A timeout is visible when the harness recorded
    `base_error` (runs after 2026-09-02) or when the next round's feedback quotes the DB message."""
    rounds = rec["rounds"]
    any_to = any("statement timeout" in (r.get("feedback") or "") for r in rounds) or any(
        "timeout" in (r.get("base_error") or "") for r in rounds
    )
    final_to = "timeout" in (rounds[-1].get("base_error") or "")
    return final_to, any_to


def validator_verdicts(sql: str) -> tuple[bool, bool]:
    from fastssv import validate_sql_structured
    from fastssv.core.base import Severity

    vs = validate_sql_structured(sql, dialect="postgres")
    return any(v.severity == Severity.ERROR for v in vs), bool(vs)


def analyze(path: Path, gold: dict, base_name: str, detection: bool) -> dict:
    recs = collections.defaultdict(dict)
    with open(path) as fh:
        for line in fh:
            r = json.loads(line)
            r["user_query"] = gold[r["question_id"]]["user_query"]
            recs[r["question_id"]][r["arm"]] = r
    present = [a for a in ARMS if any(a in arms for arms in recs.values())]
    qids = [q for q, arms in recs.items() if all(a in arms for a in present)]
    clu = {q: cluster(recs[q][present[0]]) for q in qids}  # cluster depends on the question only, not the arm
    clusters = collections.defaultdict(list)
    for q in qids:
        clusters[clu[q]].append(q)
    n = len(qids)
    summary: dict = {
        "records": str(path),
        "n_questions": n,
        "n_clusters": len(clusters),
        "cluster_unit": _CLUSTER_SOURCE,
    }
    print(
        f"\n### {path.parent.name} · {path.parent.parent.name} — {n} questions with all arms, "
        f"{len(clusters)} clusters (unit: {_CLUSTER_SOURCE})\n"
    )
    print(
        "| Arm | correct (all K) | correct (base) | executes | silent-wrong | mean rounds | mean completion tokens "
        "| final timeouts (known) | any-round timeouts | truncated generations | context-budget stops | `public.` prefix |"
    )
    print("|---|---|---|---|---|---|---|---|---|---|---|---|")
    summary["arms"] = {}
    for a in present:
        rs = [recs[q][a] for q in qids]
        ca = sum(r["final_correct_all"] for r in rs) / n
        cb = sum(r["final_correct_base"] for r in rs) / n
        ex = sum(r["final_executes"] for r in rs) / n
        sw = sum(r["final_executes"] and not r["final_correct_all"] for r in rs) / n
        rounds = sum(r["n_rounds"] for r in rs) / n
        toks = sum(sum((x["usage"].get("completion_tokens") or 0) for x in r["rounds"]) for r in rs) / n
        to = [timeout_evidence(r) for r in rs]
        final_to, any_to = sum(f for f, _ in to), sum(x for _, x in to)
        n_fail = sum(not r["final_executes"] for r in rs)
        trunc = sum(any(x["usage"].get("output_truncated") for x in r["rounds"]) for r in rs)
        budget = sum(any(x.get("stopped_reason") == "context_budget" for x in r["rounds"]) for r in rs)
        prefix = sum(bool(PUBLIC_PREFIX.search(r["rounds"][-1]["sql"])) for r in rs)
        print(
            f"| {a} | {ca:.3f} | {cb:.3f} | {ex:.3f} | {sw:.3f} | {rounds:.2f} | {toks:.0f} "
            f"| {final_to}/{n_fail} failures | {any_to} | {trunc} | {budget} | {prefix} |"
        )
        summary["arms"][a] = {
            "correct_all": ca,
            "correct_base": cb,
            "executes": ex,
            "silent_wrong": sw,
            "mean_rounds": rounds,
            "final_failures": n_fail,
            "final_timeouts_known": final_to,
            "any_round_timeouts": any_to,
            "output_truncated": trunc,
            "context_budget_stops": budget,
            "public_prefix_final": prefix,
        }
    print(
        "\nFinal-round timeouts are only identifiable when the harness recorded `base_error` (runs after 2026-09-02); "
        "earlier runs show the any-round count from fed-back messages."
    )

    print(
        "\n| Contrast | status | risk difference | 95% cluster-bootstrap CI | discordant (b/c) | McNemar p | MDE at observed discordance |"
    )
    print("|---|---|---|---|---|---|---|")
    rng = random.Random(SEED)
    fams = list(clusters)
    summary["contrasts"] = {}
    for a1, a0 in CONTRASTS:
        if a1 not in present or a0 not in present:
            continue
        y1 = {q: recs[q][a1]["final_correct_all"] for q in qids}
        y0 = {q: recs[q][a0]["final_correct_all"] for q in qids}
        rd = (sum(y1.values()) - sum(y0.values())) / n
        boots = []
        for _ in range(B):
            samp = [q for f in rng.choices(fams, k=len(fams)) for q in clusters[f]]
            boots.append((sum(y1[q] for q in samp) - sum(y0[q] for q in samp)) / len(samp))
        boots.sort()
        lo, hi = boots[int(0.025 * B)], boots[int(0.975 * B) - 1]
        b = sum(y1[q] and not y0[q] for q in qids)
        c = sum(y0[q] and not y1[q] for q in qids)
        psi = (b + c) / n
        d = mde(n, psi)
        status = "confirmatory" if (a1, a0) in CONFIRMATORY else "exploratory"
        print(
            f"| {a1} − {a0} | {status} | {rd:+.3f} | [{lo:+.3f}, {hi:+.3f}] | {b}/{c} | {mcnemar(b, c):.3g} "
            f"| {'—' if d is None else f'{d:.3f} (ψ = {psi:.2f})'} |"
        )
        summary["contrasts"][f"{a1}-{a0}"] = {"status": status, "rd": rd, "ci": [lo, hi], "b": b, "c": c, "mde": d}

    if detection:
        summary["detection"] = detection_table(recs, qids, base_name, present)
    return summary


def detection_table(recs: dict, qids: list[str], base_name: str, present: list[str]) -> dict:
    """Round-0 verification: validator verdict × gold outcome on the query every arm started from."""
    cells = {k: collections.Counter() for k in ("crash", "silent-wrong", "correct")}
    trigger_mismatch, trigger_checked = 0, 0
    for q in qids:
        r0 = recs[q]["A0"]["rounds"][0]
        outcome = "crash" if base_failed(r0, base_name) else ("correct" if r0["correct_all"] else "silent-wrong")
        err, anyf = validator_verdicts(r0["sql"])
        cells[outcome]["n"] += 1
        cells[outcome]["error_tier"] += err
        cells[outcome]["any_finding"] += anyf
        # A2E revises at round 1 iff the error tier fired on round 0: a mismatch means the validator has changed
        # since the run (or the run stopped on the context budget).
        for arm in ("A2E", "A4"):
            if arm in present:
                rec = recs[q][arm]
                if rec["rounds"][0].get("stopped_reason"):
                    continue
                fired_in_run = rec["n_rounds"] > 0 and (arm == "A2E" or rec["rounds"][1].get("channel") == "ssv")
                if arm == "A4" and rec["n_rounds"] > 0 and rec["rounds"][1].get("channel") != "ssv":
                    fired_in_run = False
                trigger_checked += 1
                trigger_mismatch += fired_in_run != err
                break
    wrong_n = cells["crash"]["n"] + cells["silent-wrong"]["n"]
    wrong_err = cells["crash"]["error_tier"] + cells["silent-wrong"]["error_tier"]
    print("\n#### Round-0 detection (validator re-run on the shared round-0 query)\n")
    print("| round-0 outcome vs gold | n | error tier fired | any finding |")
    print("|---|---|---|---|")
    for k in ("crash", "silent-wrong", "correct"):
        c = cells[k]
        print(
            f"| {k} | {c['n']} | {c['error_tier']} ({c['error_tier'] / max(c['n'], 1):.2f}) | {c['any_finding']} ({c['any_finding'] / max(c['n'], 1):.2f}) |"
        )
    sens = wrong_err / wrong_n if wrong_n else float("nan")
    sens_silent = (
        cells["silent-wrong"]["error_tier"] / cells["silent-wrong"]["n"] if cells["silent-wrong"]["n"] else float("nan")
    )
    spec = 1 - cells["correct"]["error_tier"] / cells["correct"]["n"] if cells["correct"]["n"] else float("nan")
    print(
        f"\nError tier: sensitivity for gold-wrong {sens:.3f} (silent-wrong alone {sens_silent:.3f}), "
        f"specificity on gold-correct {spec:.3f}."
    )
    if trigger_checked:
        print(
            f"Cross-check against the run's own error-tier triggers (A2E/A4 round 1): "
            f"{trigger_mismatch}/{trigger_checked} disagree"
            + (
                " — the validator differs from the one the run used; report the run's version."
                if trigger_mismatch
                else "."
            )
        )
    return {
        "cells": {k: dict(v) for k, v in cells.items()},
        "sensitivity_wrong": sens,
        "sensitivity_silent_wrong": sens_silent,
        "specificity_correct": spec,
        "trigger_mismatch": [trigger_mismatch, trigger_checked],
    }


def main() -> None:
    detection = "--no-detection" not in sys.argv
    paths = [Path(p) for p in sys.argv[1:] if not p.startswith("--")]
    for p in paths:
        # the run's endpoint (from run_meta.json next to the records) selects the gold file and base instance name
        meta_path = p.parent / "run_meta.json"
        endpoint = json.loads(meta_path.read_text()).get("endpoint", "synthea") if meta_path.exists() else "synthea"
        gold_file, base_name = {
            "mimic": ("gold_results_mimic.json", "mimic"),
            "mimic-duckdb": ("gold_results_mimic_duckdb.json", "mimic"),
            "synthea-remote": ("gold_results_synthea_remote.json", "base"),
        }.get(endpoint, ("gold_results.json", "s2_base"))
        gold = json.loads((HERE / gold_file).read_text())["questions"]
        summary = analyze(p, gold, base_name, detection)
        meta = run_meta([p, HERE / gold_file], {"study": "S2_analysis", "endpoint": endpoint, **summary})
        (p.parent / "analysis_meta.json").write_text(json.dumps(meta, indent=2, default=float))


if __name__ == "__main__":
    main()
