"""Shared analysis machinery for the Study-1 experiments (E1..E5).

Implements the pre-specified definitions in PROTOCOL.md §4:
template normalization, template-level aggregation with discordance,
cluster bootstrap, and run provenance metadata.
"""

from __future__ import annotations

import datetime
import hashlib
import platform
import random
import re
import subprocess
import sys
from pathlib import Path
from typing import Callable, Dict, List, Sequence

BOOTSTRAP_B = 2000
SEED = 20260823

_STRING_RE = re.compile(r"'[^']*'")
_NUMBER_RE = re.compile(r"\b\d+(\.\d+)?\b")
_WS_RE = re.compile(r"\s+")


def template_key(sql: str) -> str:
    """PROTOCOL.md §4.1 — literal- and whitespace-masked key."""
    s = sql.lower()
    s = _STRING_RE.sub("'S'", s)
    s = _NUMBER_RE.sub("N", s)
    return _WS_RE.sub(" ", s).strip()


def template_aggregate(records: List[dict], outcome: str) -> dict:
    """§4.2 — per-template mean outcome, stratum rate, discordance.

    records: dicts with keys 'template', 'package', and the binary outcome.
    Returns statement-level rate, template-level rate, template count and
    discordance rate (multi-instance templates with mixed outcomes).
    """
    by_template: Dict[str, List[int]] = {}
    for r in records:
        by_template.setdefault(r["template"], []).append(int(bool(r[outcome])))
    f_t = {t: sum(v) / len(v) for t, v in by_template.items()}
    multi = [t for t, v in by_template.items() if len(v) > 1]
    discordant = [t for t in multi if 0 < f_t[t] < 1]
    return {
        "statements": len(records),
        "statement_rate": (sum(int(bool(r[outcome])) for r in records) / len(records)) if records else 0.0,
        "templates": len(by_template),
        "template_rate": (sum(f_t.values()) / len(f_t)) if f_t else 0.0,
        "multi_instance_templates": len(multi),
        "discordance_rate": (len(discordant) / len(multi)) if multi else 0.0,
    }


def cluster_bootstrap_ci(
    records: List[dict],
    statistic: Callable[[List[dict]], float],
    cluster_field: str = "package",
    b: int = BOOTSTRAP_B,
    seed: int = SEED,
) -> dict:
    """§4.3 — percentile 95% CI, resampling clusters with replacement."""
    clusters: Dict[str, List[dict]] = {}
    for r in records:
        clusters.setdefault(r[cluster_field], []).append(r)
    keys = sorted(clusters)
    rng = random.Random(seed)
    stats: List[float] = []
    for _ in range(b):
        sample: List[dict] = []
        for k in (rng.choice(keys) for _ in keys):
            sample.extend(clusters[k])
        stats.append(statistic(sample))
    stats.sort()
    return {
        "point": statistic(records),
        "ci_low": stats[int(0.025 * b)],
        "ci_high": stats[int(0.975 * b) - 1],
        "clusters": len(keys),
        "B": b,
        "seed": seed,
    }


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def run_meta(inputs: Sequence[Path], extra: dict | None = None) -> dict:
    """§1 — provenance stamp for every run."""

    def git(*args: str) -> str:
        return subprocess.run(["git", *args], capture_output=True, text=True).stdout.strip()

    import importlib.metadata

    import fastssv

    meta = {
        "date": datetime.datetime.now().isoformat(timespec="seconds"),
        "git_commit": git("rev-parse", "HEAD"),
        "git_describe": git("describe", "--tags", "--always", "--dirty"),
        "git_dirty": bool(git("status", "--porcelain")),
        # A dirty tree is only reproducible if the diff itself is identified: post-fix re-runs precede the tag.
        "working_tree_diff_sha256": hashlib.sha256(git("diff", "HEAD", "--", "src").encode()).hexdigest()
        if git("status", "--porcelain")
        else None,
        "fastssv_version": importlib.metadata.version("fastssv"),
        "rule_count": len(fastssv.get_all_rules()),
        "sqlglot_version": importlib.metadata.version("sqlglot"),
        "python": sys.version.split()[0],
        "platform": platform.platform(),
        "command": " ".join(sys.argv),
        "inputs": {str(p): sha256(p) for p in inputs},
    }
    meta.update(extra or {})
    return meta


# Frozen corpus map (PROTOCOL.md §2.1)

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
CORPUS = HERE / "corpus"

EXPERT_STRATA: Dict[str, dict] = {
    "hades_hand_written": {
        "dialect": "postgres",
        "packages": [
            "Achilles",
            "CohortDiagnostics",
            "CohortMethod",
            "DataQualityDashboard",
            "FeatureExtraction",
            "Characterization",
            "MethodEvaluation",
            "CohortGenerator",
            "SelfControlledCaseSeries",
            "PatientLevelPrediction",
            "PheValuator",
            "SelfControlledCohort",
            "Keeper",
            "CohortIncidence",
            "OhdsiReportGenerator",
            "ROhdsiWebApi",
            "Eunomia",
        ],
        "root": CORPUS / "hades",
    },
    "darwin_hand_written": {
        "dialect": "postgres",
        "packages": ["CdmOnboarding", "DashboardExport", "AnalysisLibrary"],
        "root": CORPUS / "darwin",
    },
    "circe_generated": {
        "dialect": "postgres",
        "packages": ["PhenotypeLibrary", "CDMConnector_cohorts"],
        "root": None,  # resolved per package below
    },
    "dbplyr_runtime": {
        "dialect": "duckdb",
        "packages": [
            "CDMConnector",
            "CodelistGenerator",
            "CohortCharacteristics",
            "CohortSurvival",
            "DrugExposureDiagnostics",
            "DrugUtilisation",
            "IncidencePrevalence",
            "MeasurementDiagnostics",
            "PatientProfiles",
            "PregnancyIdentifier",
            "TreatmentPatterns",
            "omopgenerics",
        ],
        "root": CORPUS / "darwin",
    },
    # OHDSI-SQL (SQL Server flavor) — validated as tsql, not translated.
    "ohdsi_query_library": {
        "dialect": "tsql",
        "packages": ["QueryLibrary"],
        "root": CORPUS / "query_library",
    },
}

_CIRCE_ROOTS = {"PhenotypeLibrary": CORPUS / "hades", "CDMConnector_cohorts": CORPUS / "darwin"}


def expert_corpus_files() -> List[dict]:
    """One record per package: package, stratum, dialect, sql path."""
    out: List[dict] = []
    for stratum, spec in EXPERT_STRATA.items():
        for pkg in spec["packages"]:
            root = spec["root"] or _CIRCE_ROOTS[pkg]
            files = sorted((root / pkg).glob("*.sql"))
            assert len(files) == 1, f"{pkg}: expected exactly one combined file, got {files}"
            out.append({"package": pkg, "stratum": stratum, "dialect": spec["dialect"], "path": files[0]})
    return out


SCOPE_CLASS_RULE = "data_quality.schema_validation"
_SCOPE_TABLE_RE = re.compile(r"Table '([^']+)' does not exist")


def scope_table(violation: dict) -> str | None:
    """Return the offending table name if a violation is scope-class shaped."""
    if violation.get("rule_id") != SCOPE_CLASS_RULE:
        return None
    m = _SCOPE_TABLE_RE.search(violation.get("issue") or violation.get("message") or "")
    return m.group(1) if m else None


def is_syntactic(rule_id: str) -> bool:
    return rule_id.startswith("parse.") or rule_id.startswith("meta.")
