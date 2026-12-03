"""Per-statement verdict distribution with severity tiers separated (RESULTS.md §1.3a).

Expert corpus: distinct statements (identical generated copies counted once) classified by FastSSV's verdict —
clean / warnings only / error flag true / error flag false / out-of-scope only / parse only — using the
adjudicated census labels. Agent corpus: the same per entry.
Usage: uv run --frozen --no-sync python studies/study1/adjudication/statement_verdicts.py
"""

from __future__ import annotations

import collections
import csv
import glob
import json
import sys
from pathlib import Path

HERE = Path(__file__).parent
sys.path.insert(0, str(HERE.parent))
from analysis_lib import is_syntactic, scope_table  # noqa: E402


def table(title: str, rows: list[tuple[str, int]], n: int) -> None:
    print(f"\n{title} — {n:,}\n\n| Verdict | Count | Rate |\n|---|---|---|")
    for k, v in rows:
        print(f"| {k} | {v:,} | {100 * v / n:.2f}% |")


def main() -> None:
    with open(HERE / "expert_error_census.csv") as fh:
        labels = {r["pattern_id"]: r["label"] for r in csv.DictReader(fh)}
    by_sql: dict[str, set[str]] = collections.defaultdict(set)
    with open(HERE / "raw" / "expert_error_instances.jsonl") as fh:
        for line in fh:
            i = json.loads(line)
            by_sql[i["sql"]].add(labels.get(i["pattern_id"], "?"))
    stmts: dict[str, dict] = {}
    for path in sorted(glob.glob(str(HERE.parent / "results" / "E2_expert_specificity" / "raw" / "*.json"))):
        with open(path) as fh:
            for s in json.load(fh)["results"]:
                q, errs, warns = s["query"], s.get("errors") or [], s.get("warnings") or []
                f = stmts.setdefault(q, {"oos": False, "par": False, "warn": False})
                f["oos"] |= any(scope_table(x) is not None for x in errs)
                f["par"] |= any(is_syntactic(x.get("rule_id", "")) for x in errs)
                f["warn"] |= bool(warns)
    n = len(stmts)
    tp = sum("true_positive" in by_sql.get(q, set()) for q in stmts)
    fp = sum(
        bool(by_sql.get(q)) and "true_positive" not in by_sql[q] and bool(by_sql[q] - {"out_of_scope"}) for q in stmts
    )
    oos = sum((by_sql.get(q) == {"out_of_scope"}) or (q not in by_sql and f["oos"]) for q, f in stmts.items())
    par = sum(q not in by_sql and not f["oos"] and f["par"] for q, f in stmts.items())
    clean = sum(q not in by_sql and not f["oos"] and not f["par"] and not f["warn"] for q, f in stmts.items())
    warn = n - tp - fp - oos - par - clean
    table(
        "Expert corpus (HADES / DARWIN / QueryLibrary), distinct statements",
        [
            ("Clean — no flag", clean),
            ("Warnings only (advisory)", warn),
            ("Error flag — true", tp),
            ("Error flag — false", fp),
            ("Error flag — out-of-scope only (non-CDM objects)", oos),
            ("Error flag — parse/syntax only", par),
        ],
        n,
    )

    with open(HERE.parent / "results" / "E1_headline_ai_corpus" / "raw" / "entries.jsonl") as fh:
        e1 = [json.loads(line) for line in fh]

    def norm(x) -> str:  # census entry ids are strings, E1 ids ints
        return str(x).lstrip("A")

    # A census item stands for every entry in its member list (A6), not only the representative entry it shows.
    members = json.loads((HERE / "raw" / "agent_error_members.json").read_text())
    with open(HERE / "agent_error_census.csv") as fh:
        items = list(csv.DictReader(fh))
    covered = {r["item_id"]: {norm(e) for e in members.get(r["item_id"], [r["entry_id"]])} for r in items}
    tp_e = set().union(*(covered[r["item_id"]] for r in items if r["label"] == "true_positive"))
    fl_e = set().union(*covered.values())
    c = collections.Counter()
    for e in e1:
        v = e["violations"]
        sem = any(x["severity"] == "error" and not is_syntactic(x["rule_id"]) for x in v)
        parse = any(x["severity"] == "error" and is_syntactic(x["rule_id"]) for x in v)
        if sem:
            c["true" if norm(e["id"]) in tp_e else "false"] += 1
        elif parse:
            c["parse"] += 1
        elif any(x["severity"] == "warning" for x in v):
            c["warn"] += 1
        else:
            c["clean"] += 1
    assert c["true"] + c["false"] == len(fl_e)
    table(
        "Agent corpus, queries",
        [
            ("Clean — no flag", c["clean"]),
            ("Warnings only (not adjudicated, A2)", c["warn"]),
            ("Error flag — true", c["true"]),
            ("Error flag — false", c["false"]),
            ("Error flag — parse/syntax only", c["parse"]),
        ],
        len(e1),
    )


if __name__ == "__main__":
    main()
