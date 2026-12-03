# FastSSV study kit

Materials behind the paper *FastSSV: Deterministic Semantic Validation of Agent-Generated OMOP SQL*.

Two tags of this repository are the versions studied:

| Tag | Rules | Used for |
|---|---|---|
| `study1` | 157 (77 error, 80 warning) | every result except the revised rule set |
| `study-r4` | 85 (34 error, 51 warning) | the revised rule set (results in `results_r4/` folders) |

## Start here

| If you want to… | Open |
|---|---|
| see the numbers behind Study 1 | [`studies/study1/RESULTS.md`](studies/study1/RESULTS.md), then [`adjudication/METRICS.md`](studies/study1/adjudication/METRICS.md) and [`adjudication/MISS_RATES.md`](studies/study1/adjudication/MISS_RATES.md) |
| see the numbers behind Study 2 | [`studies/study2/RESULTS.md`](studies/study2/RESULTS.md); for the revised rule set, [`results_r4/ANALYSIS.md`](studies/study2/results_r4/ANALYSIS.md) |
| check how an analysis was defined, and when | [`studies/study1/PROTOCOL.md`](studies/study1/PROTOCOL.md), [`studies/study2/PROTOCOL.md`](studies/study2/PROTOCOL.md), [`adjudication/ANNOTATION_PROTOCOL.md`](studies/study1/adjudication/ANNOTATION_PROTOCOL.md) (each ends with its dated amendments) |
| check a verdict on a finding | the four `*_census.csv` sheets in [`studies/study1/adjudication/`](studies/study1/adjudication/), both raters' labels in `second_rater/labels/`, and the resolution log in `second_rater/resolution/` |
| label findings yourself | `studies/study1/adjudication/second_rater/annotate_app.py` (its docstring gives the one command to run it) |
| re-run a study | the README in each study folder |

## Layout

| Path | Contents |
|---|---|
| `studies/study1/` | corpora (`corpus/`), runners `run_e1.py`–`run_e5.py` and `run_all.sh`, the seeded-defect re-scoring (`e3_new_findings.py`), result tables for both versions (`results/`, `results_r4/`) |
| `studies/study1/adjudication/` | census sheets, labels, the annotation and resolution tools, the blinded sample with its key and scorer |
| `studies/study2/` | question sets (`dataset/`), the generate–revise harness (`run_study2.py`), endpoint builders and checksums, analysis scripts, per-run records and metadata for both versions (`results/`, `results_r4/`), and the check of the revised rule set on first-round SQL (`heldout_validator_r4/`) |
| `rule_derivation/` | the candidate rules proposed by language models and the prompt that produced them |
| `paper_figures/` | scripts for the paper's forest plot and graphical abstract |

`MANIFEST.sha256` lists a checksum for every file.

## Reproducing

The scripts expect a `studies/` folder at the root of a checkout at the matching tag. The kit lives on `main`, so
copy it out before switching:

```sh
git clone https://github.com/fastomop/fastSSV && cd fastSSV
cp -R study-kit/studies ../studies-kit-copy
git checkout study1            # or study-r4 for the revised rule set
cp -R ../studies-kit-copy studies
gunzip studies/study1/adjudication/raw/expert_warning_instances.jsonl.gz
uv sync --frozen --extra dev
bash studies/study1/run_all.sh
```

For the revised rule set, point the Study 1 scripts at its results with
`FASTSSV_RESULTS_ROOT=studies/study1/results_r4`.

## What is not here

- **Per-statement validator output of Study 1** (`results*/…/raw/`, about 180 MB). The runners write it again.
- **MIMIC-IV-derived rows.** Study 2 ran generated SQL against MIMIC-IV under the PhysioNet credentialed data-use
  agreement. The gold result sets and endpoint probes for that endpoint are withheld; its per-run records hold
  only the generated SQL, scores and database error text. Re-running that arm needs credentialed access and a
  local OMOP conversion.
- **Working notes and intermediate runs.** The protocols are kept exactly as frozen, so a few of their pointers
  lead outside the kit: `EXPERIMENTAL_SETUP.md` is the earlier name of `studies/study1/PROTOCOL.md`, and
  `DESIGN_DRAFT.md` and `heldout_validator_r2/` are a pre-freeze design log and an intermediate rule-set run
  that no reported number depends on.
- Database hosts, logins and local paths. In scripts and run metadata they are replaced by `DB_HOST`,
  `MODEL_HOST`, `USER:PASSWORD`, `<repo>` and `~`; set your own before running.

## Licence

The kit's own code and documents are under the repository's Apache License 2.0. Third-party material keeps its
own licence:

- SQL in `studies/study1/corpus/` extracted from OHDSI HADES, DARWIN EU and the OHDSI QueryLibrary: an Apache
  licence for 34 of the 35 packages; `AnalysisLibrary` declares none
  (see [`CORPUS.md`](studies/study1/corpus/CORPUS.md)).
- The 56 question–SQL templates in `studies/study2/corpus/templates/`, and the questions and reference queries
  rendered from them: Amazon Science `nl2sql-omop-cdm`, CC BY-NC 4.0 (non-commercial use, with attribution),
  obtained through OHDSI Nostos.
