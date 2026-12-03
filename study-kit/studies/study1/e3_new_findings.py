"""E3 re-scored on findings the mutation adds (ANNOTATION_PROTOCOL.md A15).

run_e3.py validates each mutant on its own and counts a hit when any rule of the target category fires. Its
`any_flag` field cannot be read as "some rule caught the mutation": a template is clean in its file context, but
validated alone it often draws findings of its own (a temporary table defined earlier in the file, for example).
This script validates the original statement and the mutant the same way and counts only findings the mutant
has and the original does not. It also separates mutants that name a column their table does not have (schema
validation reports those, and a database would reject them) from mutants that remain valid against the CDM.

Uses the installed fastssv, so check out the tag to score: `study1` with FASTSSV_RESULTS_ROOT=studies/study1/results,
`study-r4` with FASTSSV_RESULTS_ROOT=studies/study1/results_r4. Writes <root>/E3_mutation_benchmark/new_findings.json.

Usage: FASTSSV_RESULTS_ROOT=<root> uv run --frozen --no-sync python studies/study1/e3_new_findings.py
"""

from __future__ import annotations

import collections
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import run_e3  # noqa: E402

import fastssv  # noqa: E402

MISSING_COLUMN = re.compile(r"[Cc]olumn .*(does not exist|is not in the CDM)")


def findings(sql: str, dialect: str) -> list[tuple[str, str, str]]:
    try:
        return [(v.rule_id, v.severity.value, v.message) for v in fastssv.validate_sql_structured(sql, dialect=dialect)]
    except Exception:
        return []


def main() -> None:
    clean = run_e3.clean_templates()
    out = {}
    for name, target_cat, mutate in run_e3.MUTATORS:
        cells: collections.Counter = collections.Counter()
        for t in clean:
            mutated = mutate(t["sql"], t["dialect"])
            if mutated is None or run_e3.template_key(mutated) == t["template"]:
                continue
            base = collections.Counter((r, s) for r, s, _ in findings(t["sql"], t["dialect"]))
            seen: collections.Counter = collections.Counter()
            new = []
            for r, s, msg in findings(mutated, t["dialect"]):
                seen[(r, s)] += 1
                if seen[(r, s)] > base[(r, s)]:
                    new.append((r, msg))
            missing = any(r.endswith("schema_validation") and MISSING_COLUMN.search(msg) for r, msg in new)
            target = any(r.startswith(target_cat + ".") for r, _ in new)
            other = any(not r.startswith(target_cat + ".") and not r.endswith("schema_validation") for r, _ in new)
            outcome = "target rule" if target else "other rule" if other else "schema only" if new else "nothing new"
            cells["n"] += 1
            cells["new_target"] += target
            cells["new_any"] += bool(new)
            cells[f"{'missing column' if missing else 'valid columns'} | {outcome}"] += 1
        if cells["n"]:
            out[name] = dict(sorted(cells.items()))
    dest = run_e3.OUT_DIR / "new_findings.json"
    dest.write_text(json.dumps(out, indent=1) + "\n")
    print(json.dumps(out, indent=1))


if __name__ == "__main__":
    main()
