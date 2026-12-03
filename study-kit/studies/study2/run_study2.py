"""Study 2 harness: generate → feedback → revise, scored on K data instances.

Design: PROTOCOL.md §3. Round 0 (no feedback, temperature 0) is generated
once per (model, question) and shared by all arms; arms then branch:
  A0  no feedback (round 0 only)
  A1  execution feedback: the s2_base error message if the query fails
  A2  FastSSV feedback: the frozen validator's full report (errors +
      warnings) whenever non-empty — the model decides whether to revise
      (unchanged SQL ends the loop), as the deployed tool is used
  A3  both channels
  A2e FastSSV feedback, revision requested only on >=1 error-severity finding
  A2E FastSSV error tier only (warnings withheld), revision on >=1 error
  A4  gate: FastSSV error tier first; executed only when clean, then the DB error if any
  A3c revision-opportunity control: A3's trigger and DB error, but a neutral re-check request
      in place of the FastSSV report (post-hoc, reviewer-requested; PROTOCOL.md amendment)
  A1r always-re-check control: A1's DB error plus the same neutral request after every round,
      FastSSV not consulted (PROTOCOL.md amendment R3)
  A3L LLM-critic baseline: A3 with the FastSSV report replaced by the generator model's own critique of the SQL
      against the full rule catalogue and column listing (PROTOCOL.md amendment R4)
Up to MAX_ROUNDS revisions; a round stops when the channel is silent or the
model returns unchanged SQL. Every distinct query is executed once per database
for scoring; round 0 is scored once per question and shared, and the execution
channels reuse the scoring result rather than running the query again. Scoring: multiset row equality with the gold
result on ALL K instances (primary) and on s2_base alone (secondary). The
model never sees rows or instances.

Providers: any OpenAI-compatible chat endpoint (Ollama /v1, Azure, OpenRouter).
Configure in PROVIDERS below; keys come from environment variables only.

Usage:
  uv run --frozen --no-sync --with 'psycopg[binary]' --with openai --with requests python studies/study2/run_study2.py \
      --model gpt-oss-20b [--arms A0 A1 A2 A3] [--limit N] [--workers 1] [--selftest]
Output: results/<endpoint>/<model>/records.jsonl (one line per (question, arm); resumable), run_meta.json.
"""

from __future__ import annotations

import argparse
import hashlib
import csv
import json
import os
import re
import sys
import threading
import time
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime
from pathlib import Path

import psycopg

HERE = Path(__file__).parent
sys.path.insert(0, str(HERE))
from analysis_lib import run_meta  # noqa: E402

from fastssv import validate_sql_structured  # noqa: E402
from fastssv.core.base import Severity  # noqa: E402
from fastssv.schemas import CDM_COLUMNS  # noqa: E402

# An "instance" is (name, database, search_path); gold_rows are keyed by name. Base = execution feedback +
# entity lookup; instances = chance-robust scoring (none = single instance).
ENDPOINTS = {
    "synthea": {
        "dsn": "postgresql://USER:PASSWORD@localhost:5432/{db}",
        "base": ("s2_base", "s2_base", None),
        "instances": [(f"s2_inst_{i}", f"s2_inst_{i}", None) for i in range(1, 6)],
        "gold": "gold_results.json",
        "meta": "endpoint_meta.json",
        "timeout_ms": 30_000,
    },
    "synthea-remote": {
        "dsn": "postgresql://USER:PASSWORD@DB_HOST:5432/{db}",
        "base": ("base", "s2_synthea", "public"),
        "instances": [(f"inst_{i}", "s2_synthea", f"inst_{i}, public") for i in range(1, 6)],
        "gold": "gold_results_synthea_remote.json",
        "meta": "endpoint_meta_synthea_remote.json",
        "timeout_ms": 30_000,
    },
    "mimic": {
        "dsn": "postgresql://USER:PASSWORD@DB_HOST:5433/{db}",
        "base": ("mimic", "mimic_iv", "public"),
        "instances": [],
        "gold": "gold_results_mimic.json",
        "meta": "endpoint_meta_mimic.json",
        "timeout_ms": 60_000,
    },
    # The same MIMIC-IV OMOP ETL output, queried in place from its DuckDB file on the database host (the harness
    # runs there; the file never leaves it). omop_gold holds the CDM tables, athena the vocabulary tables omop_gold
    # does not materialise. Ids keep the ETL's unsigned values, so gold is derived on this endpoint itself.
    "mimic-duckdb": {
        "engine": "duckdb",
        "path": os.environ.get("FASTSSV_S2_MIMIC_DUCKDB", "~/orin/mimic_to_omop.duckdb"),
        "search_path": "omop_gold,athena",
        "base": ("mimic", None, None),
        "instances": [],
        "gold": "gold_results_mimic_duckdb.json",
        "meta": "endpoint_meta_mimic_duckdb.json",
        "timeout_ms": 60_000,
        "dialect": "duckdb",
        # The frozen MIMIC question set; DuckDB's gold also yields three questions Postgres excluded.
        "questions": "dataset/questions_mimic.csv",
    },
}
DIALECT_NAMES = {"postgres": "PostgreSQL", "duckdb": "DuckDB SQL"}
EP = ENDPOINTS["synthea"]  # set from --endpoint in main()
GOLD: dict = {}
INSTANCES: list[str] = []
MAX_ROUNDS = 3
# arm -> (exec feedback, fastssv feedback, fastssv trigger: "any" finding or "error"-severity only)
# (use_exec, use_ssv, trigger_mode, report_mode). A2E feeds the error tier only (the MCP tool's default); A4 is the
# sequential gate — a round consults FastSSV first and only executes when the error tier is clean, so a failed
# execution is avoided whenever the gate fires (PROTOCOL.md §3).
ARMS = {
    "A0": (False, False, None, "full"),
    "A1": (True, False, None, "full"),
    "A2": (False, True, "any", "full"),
    "A3": (True, True, "any", "full"),
    "A2e": (False, True, "error", "full"),
    "A2E": (False, True, "error", "errors"),
    "A4": (True, True, "gate", "errors"),
    # The report still decides whether a round happens, so A3c revises exactly when A3 would; only its content is
    # withheld. A3 − A3c therefore separates what the report says from the extra chance to revise.
    "A3c": (True, True, "any", "withheld"),
    # A3c − A1r isolates FastSSV's targeting: A1r sends every query back, A3c only those FastSSV flags.
    "A1r": (True, False, "always", "withheld"),
    "A3L": (True, False, "critic", "full"),
}
NEUTRAL_RECHECK = "Re-check your query: confirm that it answers the question correctly under OMOP CDM v5.4 conventions."

# Reasoning mode per model: None = vendor default (kept when the model answers within the output cap);
# False = thinking disabled (pre-specified rule: only when the default never yields an answer within the cap).
THINK = {"qwen3.5-4b": False, "qwen3.5-9b": False}

PROVIDERS = {
    # name: (base_url, api-key env var, model id sent to the API)
    # Local models run on the GPU server (RTX 5060 Ti 16 GB, same host as the databases) unless noted.
    "gpt-oss-20b": ("http://DB_HOST:11434/v1", None, "gpt-oss:20b"),  # production-family anchor
    "qwen3.5-4b": (
        "http://DB_HOST:11434/v1",
        None,
        "qwen3.5:4b",
    ),  # rehearsed only: at floor (4% correct), not a tier
    "qwen3.5-9b": ("http://DB_HOST:11434/v1", None, "qwen3.5:9b"),  # small tier (same lineage as the large tier)
    "qwen3.8-27b": (
        # FASTSSV_S2_MAC_OLLAMA lets a harness on the database host reach the Mac's Ollama over a private network.
        os.environ.get("FASTSSV_S2_MAC_OLLAMA", "http://localhost:11434") + "/v1",
        None,
        "qwen3.8:27b-mlx",
    ),  # large tier: Apple-only build, runs on the Mac (27B does not fit 16 GB VRAM)
    # Azure OpenAI: base_url = "azure"; deployment name from AZURE_OPENAI_DEPLOYMENT (endpoint/version/key from env)
    "gpt-4.1-azure": ("azure", "AZURE_OPENAI_API_KEY", "AZURE_OPENAI_DEPLOYMENT"),
}

SCHEMA_TABLES = [
    "person",
    "observation_period",
    "visit_occurrence",
    "condition_occurrence",
    "drug_exposure",
    "procedure_occurrence",
    "measurement",
    "observation",
    "death",
    "location",
    "concept",
    "concept_ancestor",
    "concept_relationship",
    "concept_synonym",
    "drug_era",
    "condition_era",
]

# Answer conventions are those of the benchmark's reference queries (derived from the gold SQL before
# the protocol freeze); they remove question-interpretation noise so the endpoint measures SQL correctness.
SYSTEM_PROMPT = """You are an expert in the OMOP Common Data Model v5.4 writing PostgreSQL.
Write ONE SQL query answering the user's question against the OMOP CDM tables below (all in the default schema; use no schema prefix).

Answer conventions:
- "Counts of patients ..." / "How many people ..." / "Number of patients ..." means ONE number: COUNT(DISTINCT person_id) over the whole cohort, unless the question says "grouped by".
- "A or B" means patients with ANY of the entities; "A, B and C" (no time window) means patients with ALL of them; "A and B within N days" means patients with both events whose start dates are within N days of each other.
- Resolve each clinical entity to its standard concept (concept_relationship 'Maps to' from the given source concept, or the given concept_id if it is standard) and include all descendants via concept_ancestor; match events on the *_concept_id column.
- When grouping by gender, race, ethnicity or another concept, output the concept_name (COALESCE(..., 'Unknown')), not the id; when grouping by year, output the year as an integer.
- Do not restrict events to observation periods or require prior observation unless the question asks for it; the reference answers count all recorded events.
- Return only the columns the question asks for.

Respond with the SQL only, inside a single ```sql code block, no commentary."""


SCHEMA_MODE = "tables"  # "tables": names only (primary; mirrors the Study-1 agent corpus) | "full": every column


def schema_text() -> str:
    return ", ".join(SCHEMA_TABLES) if SCHEMA_MODE == "tables" else full_schema_text()


def full_schema_text() -> str:
    lines = []
    for t in SCHEMA_TABLES:
        cols = CDM_COLUMNS.get(t) or CDM_COLUMNS.get(t.upper()) or {}
        names = list(cols.keys()) if isinstance(cols, dict) else list(cols)
        lines.append(f"{t}({', '.join(names)})")
    return "\n".join(lines)


# Gold SQL carries its entities in three shapes: WHERE vocabulary_id/concept_code pairs,
# a `seeds` CTE of ('VOCAB'::text, 'CODE'::text) rows, and demographic lookups by concept_name.
_ENTITY_RES = [
    re.compile(r"vocabulary_id\s*=\s*'([^']+)'\s*AND\s*(?:\w+\.)?concept_code\s*=\s*'([^']+)'", re.I),
    re.compile(
        r"concept_code\s*=\s*'([^']+)'\s*AND\s*(?:\w+\.)?vocabulary_id\s*=\s*'([^']+)'", re.I
    ),  # reversed order → swapped groups, fixed below
    re.compile(r"'([^']+)'::text\s+AS\s+vocabulary_id\s*,\s*'([^']+)'::text\s+AS\s+concept_code", re.I),
    re.compile(r"SELECT\s+'([^']+)'::text\s*,\s*'([^']+)'::text", re.I),
]
_NAME_RE = re.compile(r"concept_name\)?\s*=\s*(?:lower\()?'([^']+)'", re.I)


def entities_for(gold_sql: str, cur) -> list[dict]:
    out, seen = [], set()
    pairs = []
    for i, rx in enumerate(_ENTITY_RES):
        for m in rx.findall(gold_sql):
            pairs.append((m[1], m[0]) if i == 1 else m)  # the code-first regex yields (code, vocab)
    for vocab, code in pairs:
        if (vocab, code) in seen:
            continue
        seen.add((vocab, code))
        cur.execute(
            "select concept_id, concept_name, domain_id, standard_concept from concept "
            "where vocabulary_id=%s and concept_code=%s",
            (vocab, code),
        )
        row = cur.fetchone()
        if row:
            out.append(
                {
                    "vocabulary_id": vocab,
                    "concept_code": code,
                    "concept_id": row[0],
                    "concept_name": row[1],
                    "domain_id": row[2],
                    "standard_concept": row[3],
                }
            )
    for name in dict.fromkeys(_NAME_RE.findall(gold_sql)):
        cur.execute(
            "select concept_id, concept_name, domain_id, standard_concept, vocabulary_id, concept_code from concept "
            "where lower(concept_name)=lower(%s) and domain_id in ('Gender','Race','Ethnicity') and standard_concept='S' limit 1",
            (name,),
        )
        row = cur.fetchone()
        if row and row[0] not in {e["concept_id"] for e in out}:
            out.append(
                {
                    "vocabulary_id": row[4],
                    "concept_code": row[5],
                    "concept_id": row[0],
                    "concept_name": row[1],
                    "domain_id": row[2],
                    "standard_concept": row[3],
                }
            )
    return out


def user_prompt(q: dict, ents: list[dict]) -> str:
    ent_txt = (
        "\n".join(
            f"- {e['concept_name']} — vocabulary {e['vocabulary_id']}, concept_code {e['concept_code']}, "
            f"concept_id {e['concept_id']}, domain {e['domain_id']}, standard_concept {e['standard_concept'] or 'NULL'}"
            for e in ents
        )
        or "- (none resolved)"
    )
    return f"Question: {q['user_query']}\n\nResolved clinical entities:\n{ent_txt}\n\nOMOP CDM v5.4 tables{' (name(columns))' if SCHEMA_MODE == 'full' else ''}:\n{schema_text()}"


def extract_sql(text: str) -> str:
    """SQL from the model's code block; a response with no SQL becomes an explicit failing statement so the
    execution channel reports "no SQL produced" instead of a psycopg EMPTY_QUERY artifact."""
    m = re.search(r"```sql\s*(.*?)```", text, re.S | re.I) or re.search(r"```\s*(.*?)```", text, re.S)
    body = (m.group(1) if m else text).strip().rstrip(";").strip()
    if not re.search(r"\b(select|with)\b", body, re.I):
        return "SELECT 1/0 AS no_sql_produced;"
    return body + ";"


def norm(rows) -> list[str]:
    return sorted(json.dumps([None if v is None else str(v) for v in row]) for row in rows)


class EndpointUnavailable(RuntimeError):
    """Database unreachable — never to be scored."""


class _DuckCursor:
    """psycopg-style cursor over a DuckDB connection: `%s` placeholders, so entity lookups run unchanged."""

    def __init__(self, con) -> None:
        self.con = con

    def execute(self, sql: str, params=None):
        self.con.execute(sql.replace("%s", "?") if params is not None else sql, params)
        return self

    def fetchone(self):
        return self.con.fetchone()

    def fetchall(self):
        return self.con.fetchall()


class DB:
    def __init__(self) -> None:
        self.local = threading.local()
        self.duck = None
        self.duck_lock = threading.Lock()

    def _duck_cursor(self):
        # One read-only database instance per process; each thread gets its own connection to it.
        import duckdb

        with self.duck_lock:
            if self.duck is None:
                self.duck = duckdb.connect(EP["path"], read_only=True)
                # Concurrent runs on one host share its RAM, so the cap is set per run.
                self.duck.execute(f"SET memory_limit = '{os.environ.get('FASTSSV_S2_DUCKDB_MEMORY', '12GB')}'")
        con = getattr(self.local, "duck", None)
        if con is None:
            con = self.local.duck = self.duck.cursor()
            con.execute(f"SET search_path = '{EP['search_path']}'")
        return con

    def cur(self, inst: tuple):
        """One connection per (database, search_path) per thread; `inst` is an endpoint instance triple."""
        if EP.get("engine") == "duckdb":
            return _DuckCursor(self._duck_cursor())
        _, db, search_path = inst
        conns = getattr(self.local, "conns", None)
        if conns is None:
            conns = self.local.conns = {}
        key = (db, search_path)
        if key not in conns:
            conns[key] = psycopg.connect(EP["dsn"].format(db=db), autocommit=True)
            conns[key].execute(f"set statement_timeout = {EP['timeout_ms']}")
            conns[key].execute("set default_transaction_read_only = on")
            if search_path:
                conns[key].execute(f"set search_path to {search_path}")
        return conns[key].cursor()

    def run(self, inst: tuple, sql: str) -> tuple[list | None, str | None]:
        """Execute read-only. SQL errors are data (fed back to the model); connection-level failures are NOT —
        they raise EndpointUnavailable so an outage aborts the run instead of being scored as a failing query."""
        if EP.get("engine") == "duckdb":
            return self._run_duck(sql)
        try:
            c = self.cur(inst)
            c.execute(sql)
            return c.fetchall(), None
        except psycopg.errors.QueryCanceled as e:
            return None, f"statement timeout ({EP['timeout_ms'] // 1000} s): {str(e).splitlines()[0][:200]}"
        except psycopg.OperationalError as e:
            conns = getattr(self.local, "conns", {})
            conns.pop((inst[1], inst[2]), None)
            raise EndpointUnavailable(f"{inst[0]}: {str(e).splitlines()[0][:200]}") from e
        except Exception as e:  # noqa: BLE001
            return None, str(e).splitlines()[0][:300]

    def _run_duck(self, sql: str) -> tuple[list | None, str | None]:
        import duckdb

        con = self._duck_cursor()
        # DuckDB has no statement_timeout: interrupt the connection from a timer instead.
        timer = threading.Timer(EP["timeout_ms"] / 1000, con.interrupt)
        timer.start()
        try:
            con.execute(sql)
            return con.fetchall(), None
        except duckdb.InterruptException as e:
            return None, f"statement timeout ({EP['timeout_ms'] // 1000} s): {str(e).splitlines()[0][:200]}"
        except Exception as e:  # noqa: BLE001
            return None, str(e).splitlines()[0][:300]
        finally:
            timer.cancel()


def score(db: DB, sql: str, q: dict) -> dict:
    """Execute on the base and, only if that succeeds, on every instance: a query that fails on the base cannot be
    correct_all, and re-running a timing-out query five more times would cost minutes for no information.
    base_error is kept so the feedback channels reuse this execution instead of running the query again."""
    base = EP["base"]
    rows, base_err = db.run(base, sql)
    per = {base[0]: None if base_err else (norm(rows) == q["gold_rows"][base[0]])}
    for inst in INSTANCES:
        if base_err:
            per[inst[0]] = None
        else:
            rows, err = db.run(inst, sql)
            per[inst[0]] = None if err else (norm(rows) == q["gold_rows"][inst[0]])
    return {
        "correct_base": bool(per[base[0]]),
        "correct_all": bool(per[base[0]]) and all(per[i[0]] for i in INSTANCES),
        "per_instance": per,
        "base_error": base_err,
    }


def fastssv_feedback(sql: str, errors_only: bool = False) -> tuple[str, bool]:
    """The validator's report as fed back: errors first, capped at MAX_REPORT_FINDINGS / MAX_REPORT_CHARS,
    with the number of omitted findings stated so the model knows the list is partial."""
    vs = sorted(
        validate_sql_structured(sql, dialect=EP.get("dialect", "postgres")),
        key=lambda v: 0 if v.severity == Severity.ERROR else 1,
    )
    if errors_only:
        vs = [v for v in vs if v.severity == Severity.ERROR]
    lines = [
        f"[{v.severity.value if hasattr(v.severity, 'value') else v.severity}] {v.rule_id}: {v.message}"
        + (f" Suggested fix: {v.suggested_fix}" if v.suggested_fix else "")
        for v in vs
    ]
    return cap_report(lines), any(v.severity == Severity.ERROR for v in vs)


def cap_report(lines: list[str]) -> str:
    kept, used = [], 0
    for line in lines[:MAX_REPORT_FINDINGS]:
        if used + len(line) > MAX_REPORT_CHARS:
            break
        kept.append(line)
        used += len(line) + 1
    if len(kept) < len(lines):
        kept.append(f"(… {len(lines) - len(kept)} further finding(s) omitted for length)")
    return "\n".join(kept)


CRITIC_PROMPT = ""  # built in main() only when A3L runs, so other arms never import the catalogue text


def critic_system_prompt() -> str:
    from fastssv.core.registry import get_all_rules

    catalogue = "\n".join(
        f"{r.rule_id} [{r.severity.value}]: {r.description} Fix: {r.suggested_fix}" for r in get_all_rules()
    )
    return (
        "You are a static validator for SQL written against the OMOP Common Data Model v5.4. Check the query "
        "against the rule catalogue below and report every rule it violates. You see only the SQL: not the "
        "question it answers, and no data.\n\n"
        f"Rule catalogue (rule_id [severity]: description Fix: suggested fix):\n{catalogue}\n\n"
        f"OMOP CDM v5.4 tables and columns:\n{full_schema_text()}\n\n"
        'Respond with a JSON object only: {"findings": [{"rule_id": "...", "severity": "error" or "warning", '
        '"message": "...", "suggested_fix": "..."}]}. Report only violations of rules in the catalogue, using '
        'their rule_id and severity. If the query violates none, return {"findings": []}.'
    )


def llm_critic(client, model_id: str, sql: str) -> tuple[str, dict]:
    """The critic's report rendered like fastssv_feedback's, plus a record of the raw critique."""
    text, usage = chat(
        client,
        model_id,
        [
            {"role": "system", "content": CRITIC_PROMPT},
            {"role": "user", "content": f"SQL to validate:\n```sql\n{sql}\n```"},
        ],
    )
    try:
        body = text[text.index("{") : text.rindex("}") + 1]
        findings = [f for f in json.loads(body).get("findings", []) if isinstance(f, dict)]
        parsed = True
    except (ValueError, AttributeError):
        findings, parsed = [], False  # counted as no findings, as pre-specified (R4)
    findings.sort(key=lambda f: 0 if str(f.get("severity", "")).lower() == "error" else 1)
    lines = [
        f"[{str(f.get('severity', 'warning')).lower()}] {f.get('rule_id', '?')}: {f.get('message', '')}"
        + (f" Suggested fix: {f['suggested_fix']}" if f.get("suggested_fix") else "")
        for f in findings
    ]
    return cap_report(lines), {"raw": text, "parsed": parsed, "n_findings": len(findings), "usage": usage}


OLLAMA_NUM_CTX = 16384
MAX_OUTPUT_TOKENS = 4096  # hard cap per generation (reasoning models can run away); a cut is recorded, never hidden
CONTEXT_BUDGET = OLLAMA_NUM_CTX - MAX_OUTPUT_TOKENS  # input tokens allowed before a further round is refused
MAX_REPORT_FINDINGS = 15  # FastSSV findings fed back per round (errors first); the rest are summarised
MAX_REPORT_CHARS = 4000  # ~1k tokens; the largest report in the agent corpus is ~1,050 tokens  # Ollama's OpenAI-compatible endpoint truncates silently at 4,096 and ignores options


class OllamaChat:
    """Native /api/chat client: honours num_ctx (the /v1 endpoint does not), reports token counts, and applies
    the per-model reasoning mode (`think`)."""

    def __init__(self, base_url: str, think=None) -> None:
        self.url = base_url.removesuffix("/v1") + "/api/chat"
        self.think = think

    def create(self, model: str, messages: list[dict]) -> tuple[str, int | None, int | None, bool]:
        import requests

        body = {
            "model": model,
            "messages": messages,
            "stream": False,
            "options": {
                "num_ctx": OLLAMA_NUM_CTX,
                "num_predict": MAX_OUTPUT_TOKENS,
                "temperature": 0,
                "seed": 20260901,
            },
        }
        if self.think is not None:
            body["think"] = self.think
        for attempt in range(1, 7):  # transport errors (server restarting): back off up to ~5 min, then raise
            try:
                j = requests.post(self.url, json=body, timeout=1800).json()
                break
            except requests.RequestException as e:  # noqa: PERF203
                if attempt == 6:
                    raise EndpointUnavailable(f"ollama transport: {e}") from e
                time.sleep(15 * attempt)
        if "error" in j:
            raise RuntimeError(j["error"])
        return (
            j["message"]["content"] or "",
            j.get("prompt_eval_count"),
            j.get("eval_count"),
            j.get("done_reason") == "length",
        )


def chat(client, model_id: str, messages: list[dict]) -> tuple[str, dict]:
    t0 = time.time()
    if isinstance(client, OllamaChat):
        text, p_tok, c_tok, cut = client.create(model_id, messages)
    else:
        r = client.chat.completions.create(
            model=model_id, messages=messages, temperature=0, seed=20260901, max_tokens=MAX_OUTPUT_TOKENS
        )
        u = r.usage
        text = r.choices[0].message.content or ""
        p_tok, c_tok = getattr(u, "prompt_tokens", None), getattr(u, "completion_tokens", None)
        cut = r.choices[0].finish_reason == "length"
    return text, {
        "prompt_tokens": p_tok,
        "completion_tokens": c_tok,
        "latency_s": round(time.time() - t0, 2),
        "output_truncated": bool(cut),
    }


def approx_tokens(messages: list[dict]) -> int:
    """Conservative token estimate (≈1 token per 3 characters) for the context-budget guard."""
    return sum(len(m["content"]) for m in messages) // 3 + 8 * len(messages)


def run_question(
    qid: str, q: dict, arms: list[str], client, model_id: str, db: DB, out_lock, out_path: Path, round0_cache: dict
) -> None:
    ents = entities_for(q["gold_sql"], db.cur(EP["base"]))
    base_msgs = [{"role": "system", "content": SYSTEM_PROMPT}, {"role": "user", "content": user_prompt(q, ents)}]
    if qid not in round0_cache:
        text, usage = chat(client, model_id, base_msgs)
        round0_cache[qid] = {"raw": text, "sql": extract_sql(text), "usage": usage}
    r0 = round0_cache[qid]
    if "score" not in r0:  # round 0 is shared: score it once so every arm starts from the same verdict
        r0["score"] = score(db, r0["sql"], q)

    for arm in arms:
        use_exec, use_ssv, trigger_mode, report_mode = ARMS[arm]
        msgs = [*base_msgs, {"role": "assistant", "content": r0["raw"]}]
        sql = r0["sql"]
        rounds = [{"round": 0, "sql": sql, "usage": r0["usage"], **r0["score"]}]
        for rnd in range(1, MAX_ROUNDS + 1):
            if arm == "A0":
                break
            fb_parts, trigger, channel = [], False, None
            if trigger_mode == "gate":
                report, has_err = fastssv_feedback(sql, errors_only=True)
                if has_err:
                    fb_parts.append(f"Static validation report (FastSSV, OMOP CDM v5.4):\n{report}")
                    trigger, channel = True, "ssv"
                else:
                    err = rounds[-1]["base_error"]  # the scoring execution of this very query
                    if err:
                        fb_parts.append(f"Database error when executing your query:\n{err}")
                        trigger, channel = True, "db"
            else:
                if use_exec:
                    err = rounds[-1]["base_error"]
                    if err:
                        fb_parts.append(f"Database error when executing your query:\n{err}")
                        trigger = True
                if trigger_mode == "critic":
                    report, critique = llm_critic(client, model_id, sql)
                    rounds[-1]["critic"] = critique  # the critique is of this round's SQL
                    if report:
                        fb_parts.append(f"Static validation report (OMOP CDM v5.4):\n{report}")
                    trigger = trigger or bool(report)
                if trigger_mode == "always":
                    fb_parts.append(NEUTRAL_RECHECK)
                    trigger = True
                if use_ssv:
                    report, has_err = fastssv_feedback(sql, errors_only=(report_mode == "errors"))
                    if report:
                        fb_parts.append(
                            NEUTRAL_RECHECK
                            if report_mode == "withheld"
                            else f"Static validation report (FastSSV, OMOP CDM v5.4):\n{report}"
                        )
                    trigger = trigger or (has_err if trigger_mode == "error" else bool(report))
            if not trigger:
                break
            msgs.append(
                {
                    "role": "user",
                    "content": "\n\n".join(fb_parts)
                    + "\n\nRevise the query if this feedback identifies a real problem; otherwise return it unchanged. "
                    "Respond with the SQL only, inside a single ```sql code block.",
                }
            )
            if approx_tokens(msgs) > CONTEXT_BUDGET:  # never let the window overflow silently
                rounds[-1]["stopped_reason"] = "context_budget"
                break
            text, usage = chat(client, model_id, msgs)
            new_sql = extract_sql(text)
            msgs.append({"role": "assistant", "content": text})
            rec = {
                "round": rnd,
                "sql": new_sql,
                "feedback": "\n\n".join(fb_parts),
                "usage": usage,
                **score(db, new_sql, q),
            }
            if channel:
                rec["channel"] = channel  # A4 gate metric: which channel produced this round's feedback
            rounds.append(rec)
            if new_sql.strip() == sql.strip():
                rec["unchanged"] = True
                break
            sql = new_sql
        final = rounds[-1]
        record = {
            "question_id": qid,
            "arm": arm,
            "model": model_id,
            "n_rounds": len(rounds) - 1,
            "final_correct_all": final["correct_all"],
            "final_correct_base": final["correct_base"],
            "final_executes": final["per_instance"][EP["base"][0]] is not None,
            "round0_correct_all": rounds[0]["correct_all"],
            "rounds": rounds,
            "entities": ents,
        }
        with out_lock:
            with open(out_path, "a") as f:
                f.write(json.dumps(record) + "\n")


def selftest(db: DB) -> None:
    qid, q = next(iter(GOLD.items()))
    assert score(db, q["gold_sql"], q)["correct_all"], "gold SQL must score correct"
    broken = "SELECT COUNT(*) FROM person;"
    s = score(db, broken, q)
    print(
        "selftest gold→correct; broken→",
        s["correct_all"],
        "| exec error demo:",
        db.run(EP["base"], "select nope from person")[1],
    )
    print(
        "fastssv feedback demo:",
        fastssv_feedback(
            "SELECT * FROM person p JOIN concept c ON p.person_id = c.concept_id WHERE c.concept_code = 'abc';"
        )[0][:300],
    )
    print("entities demo:", entities_for(q["gold_sql"], db.cur(EP["base"]))[:2])
    print("schema text lines:", len(schema_text().splitlines()))


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--model", required=False, default="gpt-oss-20b")
    ap.add_argument("--arms", nargs="*", default=list(ARMS))
    ap.add_argument("--limit", type=int, default=None)
    ap.add_argument("--workers", type=int, default=1)
    ap.add_argument("--selftest", action="store_true")
    ap.add_argument("--stratified", type=int, default=None, help="take every k-th question so all families are covered")
    ap.add_argument("--schema", choices=["tables", "full"], default="tables", help="schema grounding in the prompt")
    ap.add_argument("--endpoint", choices=list(ENDPOINTS), default="synthea")
    ap.add_argument("--out-dir", default=None, help="override results/<model> (rehearsals)")
    ap.add_argument(
        "--round0-from",
        default=None,
        help="seed round 0 from another run's records.jsonl (post-fix ablation: same round 0, new validator)",
    )
    args = ap.parse_args()
    global SCHEMA_MODE, EP, GOLD, INSTANCES, CRITIC_PROMPT, SYSTEM_PROMPT
    SCHEMA_MODE = args.schema
    if "A3L" in args.arms:
        CRITIC_PROMPT = critic_system_prompt()
    EP = ENDPOINTS[args.endpoint]
    SYSTEM_PROMPT = SYSTEM_PROMPT.replace(
        "writing PostgreSQL.", f"writing {DIALECT_NAMES[EP.get('dialect', 'postgres')]}."
    )
    GOLD = json.loads((HERE / EP["gold"]).read_text())["questions"]
    if "questions" in EP:
        with open(HERE / EP["questions"], newline="") as f:
            frozen = {row["question_id"] for row in csv.DictReader(f)}
        GOLD = {qid: q for qid, q in GOLD.items() if qid in frozen}
    INSTANCES = EP["instances"]
    db = DB()
    if args.selftest:
        selftest(db)
        return

    base_url, key_env, model_id = PROVIDERS[args.model]
    # PhysioNet DUA: MIMIC may only be queried through API models whose provider has the human-review opt-out
    # confirmed (PROTOCOL.md §2). Local Ollama models never send anything off the study's own hosts.
    if (
        args.endpoint.startswith("mimic")
        and key_env is not None
        and os.environ.get("FASTSSV_S2_MIMIC_API_OPTOUT_CONFIRMED") != "1"
    ):
        raise SystemExit(
            f"{args.model} is an API model: not allowed on the MIMIC endpoint unless the provider's human-review "
            "opt-out is confirmed (set FASTSSV_S2_MIMIC_API_OPTOUT_CONFIRMED=1 to assert it; recorded in run_meta)"
        )
    if base_url == "azure":
        from openai import AzureOpenAI

        # Keys are read from the environment only (.env via the shell); never stored in results.
        model_id = os.environ[model_id]  # the deployment name
        client = AzureOpenAI(
            api_key=os.environ[key_env],
            azure_endpoint=os.environ["AZURE_OPENAI_ENDPOINT"],
            api_version=os.environ.get("AZURE_OPENAI_API_VERSION", "2025-01-01-preview"),
            # A3L's ~16k-token critic prompt exceeds the deployment's tokens-per-minute quota; the client's
            # backoff honours Retry-After, so a throttled question waits instead of being skipped.
            max_retries=10,
        )
    elif key_env is None:  # Ollama (server or Mac): native API with a 16k context window
        client = OllamaChat(base_url, think=THINK.get(args.model))
    else:
        from openai import OpenAI

        client = OpenAI(base_url=base_url, api_key=os.environ[key_env])

    out_dir = Path(args.out_dir) if args.out_dir else HERE / "results" / args.endpoint / args.model
    out_dir.mkdir(parents=True, exist_ok=True)
    out_path = out_dir / "records.jsonl"
    done = set()
    round0_cache: dict = {}
    seed_paths = [Path(args.round0_from)] if args.round0_from else []
    if out_path.exists():
        seed_paths.append(out_path)
    for seed in seed_paths:
        with open(seed) as fh:
            for line in fh:
                r = json.loads(line)
                if seed == out_path:
                    done.add((r["question_id"], r["arm"]))
                round0_cache.setdefault(
                    r["question_id"],
                    {
                        "raw": f"```sql\n{r['rounds'][0]['sql']}\n```",
                        "sql": r["rounds"][0]["sql"],
                        "usage": r["rounds"][0]["usage"],
                    },
                )
    todo = [
        (qid, q)
        for qid, q in sorted(GOLD.items(), key=lambda kv: int(kv[0]))
        if any((qid, a) not in done for a in args.arms)
    ]
    if args.stratified:
        todo = todo[:: max(1, len(todo) // args.stratified)][: args.stratified]
    if args.limit:
        todo = todo[: args.limit]
    print(f"{args.model}: {len(todo)} questions to run ({len(done)} records already present)")

    ollama_info = None
    if key_env is None:  # tag -> digest + server version, so a re-pulled model cannot pass for the one measured
        import requests

        try:
            host = base_url.removesuffix("/v1")
            tags = requests.get(f"{host}/api/tags", timeout=10).json().get("models", [])
            digest = next((m.get("digest") for m in tags if m.get("name") == model_id), None)
            version = requests.get(f"{host}/api/version", timeout=10).json().get("version")
            ollama_info = {"host": host, "digest": digest, "version": version}
        except requests.RequestException as e:  # noqa: BLE001
            ollama_info = {"host": base_url, "error": str(e)[:200]}
        if not ollama_info.get("digest"):
            raise SystemExit(f"{model_id} is not served by {base_url}: {ollama_info}")
    meta = run_meta(
        [HERE / EP["gold"], HERE / EP["meta"]],
        {
            "study": "S2_feedback",
            "model": args.model,
            "model_id": model_id,
            "base_url": base_url,
            "arms": args.arms,
            "max_rounds": MAX_ROUNDS,
            "instances": [i[0] for i in INSTANCES],
            "endpoint": args.endpoint,
            "statement_timeout_ms": EP["timeout_ms"],
            "seed": 20260901,
            "system_prompt_sha256": hashlib.sha256(SYSTEM_PROMPT.encode()).hexdigest(),
            "critic_prompt_sha256": hashlib.sha256(CRITIC_PROMPT.encode()).hexdigest() if CRITIC_PROMPT else None,
            "ollama_num_ctx": OLLAMA_NUM_CTX if key_env is None else None,
            "ollama": ollama_info,
            "reasoning_mode": "default" if THINK.get(args.model) is None else THINK.get(args.model),
            "max_output_tokens": MAX_OUTPUT_TOKENS,
            "context_budget_tokens": CONTEXT_BUDGET,
            "report_cap": {"findings": MAX_REPORT_FINDINGS, "chars": MAX_REPORT_CHARS},
            "schema_mode": SCHEMA_MODE,
            "mimic_api_optout_asserted": os.environ.get("FASTSSV_S2_MIMIC_API_OPTOUT_CONFIRMED") == "1"
            if args.endpoint.startswith("mimic") and key_env is not None
            else None,
            "started": datetime.now().isoformat(timespec="seconds"),
        },
    )
    meta["harness_sha256"] = hashlib.sha256(Path(__file__).read_bytes()).hexdigest()
    prev = out_dir / "run_meta.json"
    if prev.exists():  # a resumed run keeps every launch's metadata; nothing is overwritten silently
        old = json.loads(prev.read_text())
        prev.rename(out_dir / f"run_meta_{old.get('started', 'previous').replace(':', '-')}.json")
    prev.write_text(json.dumps(meta, indent=2))

    lock = threading.Lock()
    t0 = time.time()

    failures = {"n": 0}

    def work(item):
        qid, q = item
        arms = [a for a in args.arms if (qid, a) not in done]
        try:
            run_question(qid, q, arms, client, model_id, db, lock, out_path, round0_cache)
            failures["n"] = 0
        except EndpointUnavailable as e:
            failures["n"] += 1
            print(f"  !! endpoint unavailable on {qid}: {e}", flush=True)
            if failures["n"] >= 3:
                raise SystemExit("endpoint unavailable 3× in a row — aborting; resume with the same command")
            time.sleep(30)
        except Exception as e:  # noqa: BLE001
            print(f"  !! {qid}: {e}", flush=True)

    with ThreadPoolExecutor(max_workers=args.workers) as ex:
        for i, _ in enumerate(ex.map(work, todo), 1):
            if i % 10 == 0 or i == len(todo):
                print(f"  {i}/{len(todo)} questions, {(time.time() - t0) / 60:.1f} min", flush=True)


if __name__ == "__main__":
    main()
