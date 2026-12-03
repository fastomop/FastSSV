# Study 2 — Does FastSSV feedback help an LLM write correct OMOP SQL?

Self-contained reproduction kit for the feedback study: frozen question sets, the
reference templates they descend from, the generate → feedback → revise harness,
the endpoint builders and the pre-specified analysis. Nothing outside this folder
is needed except the `fastssv` package, the two Postgres endpoints (§Endpoints)
and the model endpoints (Ollama / Azure OpenAI); the churn analysis additionally
reads Study 1's adjudicated agent census (`../study1/adjudication/`).

**Read [PROTOCOL.md](PROTOCOL.md) first** — it is the pre-specified design and
analysis plan with its amendment log; every number produced here is defined
there. [dataset/README.md](dataset/README.md) documents the questions.

## The question

Does static FastSSV feedback improve the correctness of LLM-generated OMOP CDM
SQL beyond (a) no feedback and (b) the database's own execution-error message,
and does the effect hold across model capability tiers? Correctness is
agreement with the reference query's result on a fixed CDM — never the
validator's own verdict — so the endpoint is independent of the tool under test.

| Arm | What the model sees after each round |
|---|---|
| A0 | nothing (single shot) |
| A1 | the database error, if the query fails |
| A2 | the full FastSSV report (errors + warnings), as the deployed tool returns it |
| A3 | both |
| A2e | the full report, revision requested only on an error-severity finding |
| A2E | the error tier only (the MCP tool's default) |
| A4 | gate: FastSSV first; the query is executed only when the error tier is clean |

Round 0 is generated once per (model, question) at temperature 0 and shared by
every arm; arms then branch for up to three revisions. The model never sees
result rows, gold SQL or the scoring instances. **A2 − A1 and A3 − A1 are the
confirmatory contrasts**; everything else is exploratory (PROTOCOL §5).

## Layout

| Path | Content |
|---|---|
| `PROTOCOL.md` | frozen design + amendment log (binding) |
| `corpus/rl_dataset.json` | the 1,628 production-agent traces over 562 benchmark questions — the source of every question and reference query |
| `corpus/templates/F0001–F0056.sql` | the 56 foem reference templates the questions were rendered from (cluster unit) |
| `dataset/` | frozen question sets: `questions_mimic.csv` (285), `questions_synthea.csv` (544), `questions_all.csv` (562 with exclusion reasons), `manifest.json`, `template_audit.md` |
| `gold_results_*.json`, `endpoint_meta_*.json` | reference results re-derived on each endpoint, with endpoint provenance (`build_endpoint.py`, `build_synthea_remote.py`) |
| `run_study2.py` | the harness |
| `analyze_study2.py` | the pre-specified analysis (arm table, contrasts, round-0 detection) |
| `churn_analysis.py` | why a FastSSV-triggered revision helped or hurt, by rule class |
| `analysis_lib.py` | `run_meta` provenance stamp (commit, dirty diff hash, rule count, input checksums) |
| `results/<endpoint>/<model>/` | `records.jsonl` (one line per question × arm, every round), `run_meta.json`, `analysis_meta.json` |

Every confirmatory run starts from scratch: a fresh round 0 and all seven arms
per model, written to `results/<endpoint>/<model>/`. Pre-freeze rehearsals,
smoke tests and the pre-revision pilot are not part of this kit and were never pooled with confirmatory data.

## Re-creating the study

```sh
uv sync --frozen --extra dev                                   # from the repository root

# 1. endpoints (once; needs the Postgres servers in run_study2.py:ENDPOINTS)
uv run --frozen --no-sync --with 'psycopg[binary]' python studies/study2/build_synthea_remote.py
uv run --frozen --no-sync --with 'psycopg[binary]' python studies/study2/build_endpoint.py --endpoint mimic

# 2. frozen question sets (deterministic from corpus/ + gold_results_*.json)
uv run --frozen --no-sync python studies/study2/build_dataset.py

# 3. one model on one endpoint, all seven arms (resumable; ~11 h for gpt-oss:20b on MIMIC)
uv run --frozen --no-sync --with 'psycopg[binary]' --with openai --with requests \
    python studies/study2/run_study2.py --model gpt-oss-20b --endpoint mimic
uv run --frozen --no-sync --with 'psycopg[binary]' --with openai --with requests \
    python studies/study2/run_study2.py --selftest --endpoint mimic          # gold scores correct, broken SQL does not

# 4. analysis (any records.jsonl; the endpoint is read from run_meta.json next to it)
uv run --frozen --no-sync python studies/study2/analyze_study2.py studies/study2/results/mimic/*/records.jsonl
uv run --frozen --no-sync python studies/study2/churn_analysis.py studies/study2/results/mimic/*/records.jsonl
```

Model endpoints and keys: Ollama hosts are in `run_study2.py:PROVIDERS`; Azure
OpenAI reads `AZURE_OPENAI_API_KEY`, `AZURE_OPENAI_ENDPOINT`,
`AZURE_OPENAI_DEPLOYMENT` from the environment and nothing is stored in results.
The harness refuses an API model on `--endpoint mimic` unless
`FASTSSV_S2_MIMIC_API_OPTOUT_CONFIRMED=1` asserts the provider's PhysioNet
human-review opt-out (the assertion is recorded in `run_meta.json`); gpt-4.1
therefore runs on Synthea only.

## What the analysis reports

1. **Arm table** — final-round correctness on all K instances (primary),
   single-instance correctness, execution rate, silent-wrong rate (executes but
   disagrees with gold), revision rounds, completion tokens; and the artifact
   counts a reader needs to interpret a drop: statement timeouts, truncated
   generations, context-budget stops, `public.`-prefixed queries (which resolve
   to the base tables instead of the scoring instance on Synthea).
2. **Contrasts** — paired risk differences with 95% cluster-bootstrap CIs
   (cluster = reference template, B = 2,000, seed 20260901), exact McNemar p on
   discordant pairs, and the minimum detectable difference at the observed
   discordance. Confirmatory: A2 − A1, A3 − A1. Exploratory: the rest.
3. **Round-0 detection** — on the shared round-0 query, the validator's verdict
   (error tier / any finding) cross-tabulated with what happened against gold
   (crash / silent-wrong / correct): sensitivity for gold-wrong queries, with
   silent-wrong reported separately from crashes, and specificity on correct
   ones. The validator is re-run at analysis time and its identity recorded in
   `analysis_meta.json`; the verdicts are cross-checked against the run's own
   A2E/A4 triggers so validator drift since the run cannot pass unnoticed.

`churn_analysis.py` explains the A2/A3 transitions: which rules triggered the
revisions that went correct → wrong, classified as validator false positive /
convention conflict / misapplied advice (PROTOCOL §4), and which crash classes
the database repaired that the validator did not name.

## Endpoints

- **MIMIC-IV** (primary): OMOP CDM 5.3.1, 364,627 persons, remote, read-only,
  60 s statement timeout. Single instance; chance agreement on the usable
  question set is 0.006. Under the PhysioNet DUA no row ever leaves the
  database: the model sees only its own SQL, table names and Postgres error
  text, and API models run on it only with the human-review opt-out confirmed.
- **Synthea** (replication): the agent's 27-person production CDM with the full
  vocabulary, plus five instance schemas with a seeded 30 % person subsample
  removed; a query is correct only if it matches gold on all six. Chance
  agreement falls from 0.27 on one instance to ≈ 0.001.

## Provenance

Every run and every analysis writes a `run_meta.json` / `analysis_meta.json`:
commit, dirty flag and `src/` diff checksum, `fastssv` version, rule count,
sqlglot and Python versions, command line, input checksums, and (for runs) the
system-prompt hash, model tag, reasoning mode, context window and caps. A
records file can therefore always be traced to the validator, prompt and data
that produced it. The protocol's own freeze is recorded in its amendment log.
