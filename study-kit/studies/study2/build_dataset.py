"""Materialise the frozen Study 2 question datasets as flat files under dataset/ (PROTOCOL.md §2).

From gold_results_synthea_remote.json (544 usable) and gold_results_mimic.json (285 usable), both derived from the
562 benchmark questions in corpus/rl_dataset.json:
  dataset/questions_synthea.csv   one row per usable Synthea question
  dataset/questions_mimic.csv     one row per usable MIMIC question
  dataset/questions_all.csv       all 562 with per-endpoint status (usable / exclusion reason)
  dataset/manifest.json           counts, overlap, template distribution, match methods, sha256 of every file
  dataset/README.md               provenance and column description

Cluster unit (amendment 2026-09-02): `template` = the foem reference template (corpus/templates/F0001–F0056.sql)
each question was rendered from. Matched by the normalised gold-SQL skeleton (exact); the 16 questions whose gold
SQL is an earlier rendering of a since-rewritten template are matched by the template's question pattern, taking
the most specific pattern when several fit. `template_match` records which. `question_form` keeps the earlier
text-mask family for comparison with the pre-amendment analysis.
Usage: uv run --frozen --no-sync python studies/study2/build_dataset.py
"""

from __future__ import annotations

import collections
import csv
import hashlib
import json
import re
from datetime import datetime
from pathlib import Path

HERE = Path(__file__).parent
OUT = HERE / "dataset"
RL = HERE / "corpus" / "rl_dataset.json"
TEMPLATES = HERE / "corpus" / "templates"
ENTITY_RES = [
    re.compile(r"vocabulary_id\s*=\s*'([^']+)'\s*AND\s*(?:\w+\.)?concept_code\s*=\s*'([^']+)'", re.I),
    re.compile(r"'([^']+)'::text\s+AS\s+vocabulary_id\s*,\s*'([^']+)'::text\s+AS\s+concept_code", re.I),
    re.compile(r"SELECT\s+'([^']+)'::text\s*,\s*'([^']+)'::text", re.I),
]
PLACEHOLDER = re.compile(r"<ARG-[A-Z]+>(?:<[0-9O]>)?")
NUMERIC_ARGS = ("TIMEDAYS", "TIMEYEARS", "AGE")


def norm_sql(sql: str) -> str:
    """Template and instance SQL reduced to a common skeleton: comments dropped, parameters, string literals and
    bare numbers replaced by `?`, whitespace collapsed."""
    s = re.sub(r"--[^\n]*", " ", sql)
    s = re.sub(r"%\([^)]+\)s", "?", s)
    s = re.sub(r"'[^']*'", "?", s)
    s = re.sub(r"(?<![\w.])\d+(\.\d+)?(?![\w])", "?", s)
    return re.sub(r"\s+", " ", s).strip().rstrip(";").strip().lower()


def question_regex(header: str) -> re.Pattern:
    parts, pos = [], 0
    for m in PLACEHOLDER.finditer(header):
        parts.append(re.escape(header[pos : m.start()]))
        parts.append(r"(\d+)" if any(a in m.group(0) for a in NUMERIC_ARGS) else r"(.+?)")
        pos = m.end()
    parts.append(re.escape(header[pos:]))
    pattern = "".join(parts).replace(r"\ ", r"\s+")
    # the headers use an Oxford comma ("A, B, and C") that the rendered questions drop
    pattern = re.sub(r",\\s\+(and|or)\b", r",?\\s+\1", pattern)
    return re.compile("^" + pattern + "$", re.I)


def load_templates() -> dict[str, dict]:
    out = {}
    for p in sorted(TEMPLATES.glob("F*.sql")):
        text = p.read_text()
        header = text.splitlines()[0].lstrip("-").strip()
        out[p.stem] = {
            "question": header,
            "regex": question_regex(header),
            "literal_len": len(PLACEHOLDER.sub("", header)),
            "skeleton": norm_sql(text),
        }
    return out


def match_template(user_query: str, gold_sql: str, templates: dict[str, dict]) -> tuple[str, str]:
    skel = norm_sql(gold_sql)
    by_skel = [k for k, t in templates.items() if t["skeleton"] == skel]
    if len(by_skel) == 1:
        return by_skel[0], "sql_skeleton"
    q = user_query.strip()
    cands = [k for k, t in templates.items() if t["regex"].match(q)]
    if not cands:
        raise SystemExit(f"no template matches question: {user_query!r}")
    # "A and B" also matches "A and B within N days": the pattern with the most literal text is the specific one
    return max(cands, key=lambda k: templates[k]["literal_len"]), "question_pattern"


def template_vocab(templates: dict[str, dict]) -> set[str]:
    vocab: set[str] = set()
    for t in templates.values():
        vocab |= {w.lower() for w in re.findall(r"[A-Za-z]+", PLACEHOLDER.sub(" ", t["question"]))}
    return vocab | {"n", "male", "female"}


def question_form(user_query: str, vocab: set[str]) -> str:
    """Pre-amendment family: numbers -> N, runs of non-template words -> ENT. Kept for comparison only."""
    q = re.sub(r"\d+(\.\d+)?", "N", user_query)
    out, run = [], False
    for tok in re.findall(r"[A-Za-z]+|N|[^\sA-Za-z]+", q):
        if tok.isalpha() and tok.lower() not in vocab or tok in {"/", "%", "-"}:
            if not run:
                out.append("ENT")
            run = True
        elif tok == "N" and run:
            continue
        else:
            out.append(tok)
            run = False
    return re.sub(r"\s+([.,?])", r"\1", " ".join(out))


def entity_codes(gold_sql: str) -> list[str]:
    seen: list[str] = []
    for rx in ENTITY_RES:
        for v, c in rx.findall(gold_sql):
            key = f"{v}:{c}"
            if key not in seen:
                seen.append(key)
    return seen


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main() -> None:
    OUT.mkdir(exist_ok=True)
    syn = json.loads((HERE / "gold_results_synthea_remote.json").read_text())
    mim = json.loads((HERE / "gold_results_mimic.json").read_text())
    templates = load_templates()
    vocab = template_vocab(templates)
    base: dict[str, dict] = {}
    with open(RL) as fh:
        for r in json.load(fh):
            base.setdefault(
                str(r["synthea_query_id"]),
                {
                    "question_id": str(r["synthea_query_id"]),
                    "user_query": r["user_query"],
                    "gold_sql": r["ground_truth_query"],
                },
            )
    for b in base.values():
        b["template"], b["template_match"] = match_template(b["user_query"], b["gold_sql"], templates)
        b["template_question"] = templates[b["template"]]["question"]
        b["question_form"] = question_form(b["user_query"], vocab)

    cols = [
        "question_id",
        "user_query",
        "template",
        "template_match",
        "template_question",
        "question_form",
        "entity_codes",
        "n_entities",
        "gold_sql",
    ]

    def rows_for(gold: dict) -> list[dict]:
        out = []
        for qid in sorted(gold["questions"], key=int):
            b = base[qid]
            codes = entity_codes(b["gold_sql"])
            out.append({**{c: b[c] for c in cols if c in b}, "entity_codes": ";".join(codes), "n_entities": len(codes)})
        return out

    syn_rows, mim_rows = rows_for(syn), rows_for(mim)
    for name, rows in (("questions_synthea.csv", syn_rows), ("questions_mimic.csv", mim_rows)):
        with open(OUT / name, "w", newline="") as f:
            w = csv.DictWriter(f, fieldnames=cols)
            w.writeheader()
            w.writerows(rows)

    all_cols = [
        "question_id",
        "user_query",
        "template",
        "template_match",
        "question_form",
        "synthea_status",
        "mimic_status",
        "gold_sql",
    ]
    all_rows = [
        {
            **{c: base[qid][c] for c in all_cols if c in base[qid]},
            "synthea_status": "usable" if qid in syn["questions"] else syn["excluded"].get(qid, "?"),
            "mimic_status": "usable" if qid in mim["questions"] else mim["excluded"].get(qid, "?"),
        }
        for qid in sorted(base, key=int)
    ]
    with open(OUT / "questions_all.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=all_cols)
        w.writeheader()
        w.writerows(all_rows)

    both = set(syn["questions"]) & set(mim["questions"])
    tpl_syn = collections.Counter(r["template"] for r in syn_rows)
    tpl_mim = collections.Counter(r["template"] for r in mim_rows)
    form_syn = collections.Counter(r["question_form"] for r in syn_rows)
    form_mim = collections.Counter(r["question_form"] for r in mim_rows)
    match_methods = collections.Counter(b["template_match"] for b in base.values())
    template_sha = hashlib.sha256(b"".join(p.read_bytes() for p in sorted(TEMPLATES.glob("F*.sql")))).hexdigest()
    manifest = {
        "date": datetime.now().isoformat(timespec="seconds"),
        "source": {
            "benchmark": "foem instances of the 56 Nostos/Amazon nl2sql-omop-cdm templates",
            "rl_dataset_sha256": sha(RL),
            "templates_sha256": template_sha,
            "n_benchmark_questions": len(base),
            "n_templates_used": len({b["template"] for b in base.values()}),
            "template_match_methods": dict(match_methods),
        },
        "synthea": {
            "n_usable": len(syn_rows),
            "n_excluded": len(syn["excluded"]),
            "exclusions": dict(
                collections.Counter(
                    ("non-discriminative" if "identical" in v else "empty" if "empty" in v else "error")
                    for v in syn["excluded"].values()
                )
            ),
            "templates": len(tpl_syn),
            "question_forms": len(form_syn),
            "endpoint_meta": "endpoint_meta_synthea_remote.json",
        },
        "mimic": {
            "n_usable": len(mim_rows),
            "n_excluded": len(mim["excluded"]),
            "exclusions": dict(
                collections.Counter(
                    ("timeout" if "timeout" in v else "empty/zero" if "empty" in v else "error")
                    for v in mim["excluded"].values()
                )
            ),
            "templates": len(tpl_mim),
            "question_forms": len(form_mim),
            "endpoint_meta": "endpoint_meta_mimic.json",
        },
        "overlap": {
            "in_both": len(both),
            "mimic_only": len(set(mim["questions"]) - both),
            "synthea_only": len(set(syn["questions"]) - both),
        },
        "template_distribution": {"synthea": sorted(tpl_syn.items()), "mimic": sorted(tpl_mim.items())},
        "files_sha256": {},
    }
    for name in ("questions_synthea.csv", "questions_mimic.csv", "questions_all.csv"):
        manifest["files_sha256"][name] = sha(OUT / name)
    (OUT / "manifest.json").write_text(json.dumps(manifest, indent=1))

    (OUT / "README.md").write_text(f"""# Study 2 question datasets

Frozen question sets for the feedback-effectiveness study (`../PROTOCOL.md` §2), built by
`../build_dataset.py` on {manifest["date"][:10]}.

## Provenance
56 question/SQL templates (Amazon Science `nl2sql-omop-cdm`, CC BY-NC 4.0, redistributed with OHDSI/Nostos;
rendered to PostgreSQL and manually curated in `nostos`; re-implemented as parameterised reference queries in
`foem`, copied to `../corpus/templates/`) → 680 instances by data-driven entity discovery on the agent's Synthea CDM →
**{len(base)} questions with an agent trace** (`../corpus/rl_dataset.json`). The gold is the reference SQL; gold
*results* are re-derived on each endpoint.

## Files
| File | Rows | Content |
|---|---|---|
| `questions_synthea.csv` | {len(syn_rows)} | usable on the Synthea replication endpoint (`s2_synthea` + 5 instance schemas) |
| `questions_mimic.csv` | {len(mim_rows)} | usable on the MIMIC-IV primary endpoint |
| `questions_all.csv` | {len(base)} | every benchmark question with its per-endpoint status (usable / exclusion reason) |
| `manifest.json` | — | counts, exclusion reasons, overlap ({len(both)} questions in both), template distribution, sha256 |
| `template_audit.md` | — | audit of the 56 reference templates (2026-08-26) |

Columns: `question_id` (benchmark id), `user_query` (natural-language question as posed to the model), `template`
(the reference template the question was rendered from, F0001–F0056 — **the cluster unit for the bootstrap**),
`template_match` (`sql_skeleton`: the gold SQL's normalised skeleton equals the template's, {match_methods["sql_skeleton"]} questions;
`question_pattern`: the gold SQL is an earlier rendering of a template rewritten since, so the question text was
matched to the template's question pattern instead, {match_methods.get("question_pattern", 0)} questions),
`template_question` (the template's question with placeholders), `question_form` (the pre-amendment text-mask family,
kept for comparison: it split entity names on words such as "of" and "with" and produced {len(form_syn)} Synthea /
{len(form_mim)} MIMIC families from {len(tpl_syn)} / {len(tpl_mim)} templates), `entity_codes`
(`vocabulary:concept_code` of the clinical entities in the reference SQL — supplied to the model as resolved entities),
`n_entities`, `gold_sql` (the reference query).

## Exclusion rules (pre-specified)
- Synthea: gold identical on all six databases (non-discriminative) — {manifest["synthea"]["exclusions"].get("non-discriminative", 0)}; gold empty on an instance — {manifest["synthea"]["exclusions"].get("empty", 0)}.
- MIMIC: gold empty/zero — {manifest["mimic"]["exclusions"].get("empty/zero", 0)} (date-shifted years, entities absent in an ICU population); gold timeout at 60 s — {manifest["mimic"]["exclusions"].get("timeout", 0)}.

Both sets descend from questions discovered on Synthea; a native MIMIC set is deferred.
The *Used* column of `template_audit.md` predates the template mapping; `manifest.json` →
`template_distribution` is authoritative (F0006, F0015, F0016 and F0018 are present; F0054 is not).
""")
    print(json.dumps({k: manifest[k] for k in ("source", "synthea", "mimic", "overlap")}, indent=1))


if __name__ == "__main__":
    main()
