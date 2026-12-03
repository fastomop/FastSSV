"""E5 — discriminative validity (PROTOCOL.md §5/E5).

Contrasts semantic flag rates between the expert corpus (E2 outputs) and the
agent trace corpus (E1 outputs). Outcome = ≥1 semantic violation, with parse/
meta findings and the E2 scope class excluded (biases AGAINST the hypothesis).
Unit: package-template (expert) / entry (agent). Model: logistic mixed-effects
via lme4::glmer with a package random intercept; agent entries are singleton
clusters. Sensitivity: GEE-style cluster-robust contrast is left to the
analysis notebook if needed.

Usage: uv run --frozen --no-sync python studies/study1/run_e5.py
"""

from __future__ import annotations

import csv
import json
import subprocess
import sys
from pathlib import Path

import os

# FASTSSV_RESULTS_ROOT lets a re-run write beside, never over, an earlier run.
RESULTS_ROOT = Path(os.environ.get("FASTSSV_RESULTS_ROOT", Path(__file__).parent / "results"))

sys.path.insert(0, str(Path(__file__).parent))
from analysis_lib import (  # noqa: E402
    expert_corpus_files,
    is_syntactic,
    run_meta,
    scope_table,
    template_key,
)

E1_RAW = RESULTS_ROOT / "E1_headline_ai_corpus" / "raw" / "entries.jsonl"
E2_RAW = RESULTS_ROOT / "E2_expert_specificity" / "raw"
OUT_DIR = RESULTS_ROOT / "E5_discriminative_validity"


def semantic_nonscope(violations: list[dict]) -> bool:
    for v in violations:
        rid = v.get("rule_id", "")
        if is_syntactic(rid):
            continue
        if scope_table(v) is not None:
            continue
        return True
    return False


def main() -> int:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    rows = []

    # expert corpus: unit = (package, template), outcome = any instance semantic-nonscope
    for rec in expert_corpus_files():
        if rec["stratum"] == "ohdsi_query_library":
            continue  # added pre-freeze after E5's design was fixed (§2.1 note)
        d = json.loads((E2_RAW / f"{rec['package']}.json").read_text())
        by_template: dict[str, int] = {}
        for r in d["results"]:
            t = template_key(r.get("query", ""))
            flag = semantic_nonscope((r.get("errors") or []) + (r.get("warnings") or []))
            by_template[t] = max(by_template.get(t, 0), int(flag))
        for t, y in by_template.items():
            rows.append({"outcome": y, "corpus": "expert", "stratum": rec["stratum"], "cluster": rec["package"]})

    # agent corpus: unit = entry, singleton clusters
    with open(E1_RAW) as f:
        for line in f:
            r = json.loads(line)
            y = int(semantic_nonscope([{"rule_id": v["rule_id"], "issue": v.get("message")} for v in r["violations"]]))
            rows.append({"outcome": y, "corpus": "agent", "stratum": "agent_trace", "cluster": f"entry_{r['id']}"})

    data_csv = OUT_DIR / "e5_data.csv"
    with open(data_csv, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["outcome", "corpus", "stratum", "cluster"])
        w.writeheader()
        w.writerows(rows)

    with open(OUT_DIR / "descriptive_contrast.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["stratum", "units", "semantic_nonscope_rate"])
        for st in sorted({r["stratum"] for r in rows}):
            sub = [r for r in rows if r["stratum"] == st]
            w.writerow([st, len(sub), round(sum(r["outcome"] for r in sub) / len(sub), 4)])

    r_script = OUT_DIR / "glmer_fit.R"
    r_script.write_text("""
suppressPackageStartupMessages(library(lme4))
d <- read.csv(commandArgs(trailingOnly = TRUE)[1])
d$corpus <- relevel(factor(d$corpus), ref = "expert")
m <- glmer(outcome ~ corpus + (1 | cluster), data = d, family = binomial,
           control = glmerControl(optimizer = "bobyqa"))
s <- summary(m)
co <- s$coefficients["corpusagent", ]
or <- exp(co["Estimate"]); lo <- exp(co["Estimate"] - 1.96 * co["Std. Error"])
hi <- exp(co["Estimate"] + 1.96 * co["Std. Error"])
cat(sprintf("OR_agent_vs_expert %.4f CI95 [%.4f, %.4f] p %.3g\\n",
            or, lo, hi, co["Pr(>|z|)"]))
cat(sprintf("random_intercept_sd %.4f n_obs %d n_clusters %d\\n",
            attr(s$varcor$cluster, "stddev"), nrow(d), length(unique(d$cluster))))
capture.output(s, file = file.path(dirname(commandArgs(trailingOnly = TRUE)[1]),
                                   "glmer_summary.txt"))
""")
    # PRIMARY: cluster-bootstrap odds ratio (glmer degenerates on singleton
    # agent clusters — quasi-separation; kept as a documented secondary).
    import random as _random
    from analysis_lib import BOOTSTRAP_B, SEED

    def _or(rs):
        a = [r["outcome"] for r in rs if r["corpus"] == "agent"]
        e = [r["outcome"] for r in rs if r["corpus"] == "expert"]
        pa = max(min(sum(a) / len(a), 1 - 1e-9), 1e-9) if a else 0.5
        pe = max(min(sum(e) / len(e), 1 - 1e-9), 1e-9) if e else 0.5
        return (pa / (1 - pa)) / (pe / (1 - pe))

    clusters: dict = {}
    for r in rows:
        clusters.setdefault(r["cluster"], []).append(r)
    exp_keys = sorted(k for k, v in clusters.items() if v[0]["corpus"] == "expert")
    ag_keys = sorted(k for k, v in clusters.items() if v[0]["corpus"] == "agent")
    rng = _random.Random(SEED)
    stats = []
    for _ in range(BOOTSTRAP_B):
        sample = []
        for k in (rng.choice(exp_keys) for _ in exp_keys):
            sample.extend(clusters[k])
        for k in (rng.choice(ag_keys) for _ in ag_keys):
            sample.extend(clusters[k])
        stats.append(_or(sample))
    stats.sort()
    boot = {
        "or": _or(rows),
        "ci_low": stats[int(0.025 * BOOTSTRAP_B)],
        "ci_high": stats[int(0.975 * BOOTSTRAP_B) - 1],
        "expert_clusters": len(exp_keys),
        "agent_clusters": len(ag_keys),
        "B": BOOTSTRAP_B,
        "seed": SEED,
    }
    (OUT_DIR / "bootstrap_or.json").write_text(json.dumps(boot, indent=2))
    print(
        f"PRIMARY bootstrap OR agent-vs-expert: {boot['or']:.2f} [{boot['ci_low']:.2f}, {boot['ci_high']:.2f}]",
        flush=True,
    )

    print(f"units: {len(rows)} (expert templates + agent entries); fitting glmer (secondary)...", flush=True)
    res = subprocess.run(["Rscript", str(r_script), str(data_csv)], capture_output=True, text=True)
    (OUT_DIR / "glmer_result.txt").write_text(res.stdout + res.stderr)
    print(res.stdout.strip() or res.stderr.strip()[-500:])

    (OUT_DIR / "run_meta.json").write_text(
        json.dumps(
            run_meta([E1_RAW] + sorted(E2_RAW.glob("*.json")), {"experiment": "E5", "units": len(rows)}), indent=2
        )
    )
    print(f"E5 done -> {OUT_DIR}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
