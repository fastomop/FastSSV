# Study-1 corpora

Three corpora, all shipped in this folder so the study can be re-created without
network access. Nothing here contains patient data: the expert corpus is
open-source analytics code, the agent corpus is model-generated SQL text, and the
mutation corpus is derived from the expert corpus at run time by `run_e3.py`.

## 1. Expert corpus — `hades/`, `darwin/`, `query_library/`

50,963 SQL statements from 35 open-source OHDSI packages. Each package is one
combined `.sql` file: every `.sql` file in the package's source tree (and, for
the dbplyr-runtime packages, the SQL their R code emits at runtime) concatenated
in path order, statements separated by `;`. The combining step is provenance
only — it neither rewrites nor filters SQL — so a re-extraction from the upstream
repositories reproduces the same statements up to file ordering.

Sources: [OHDSI HADES](https://ohdsi.github.io/Hades/) (`hades/`),
[DARWIN EU](https://github.com/darwin-eu) (`darwin/`), and the
[OHDSI QueryLibrary](https://github.com/OHDSI/QueryLibrary) (`query_library/`,
extracted from the upstream markdown by `query_library/script.py`: SQL fenced
blocks lifted out, schema parameters `@cdm`/`@vocab` → `cdm` and `@results` →
`results`). Upstream licences are the packages' own. As declared upstream on 2026-12-03,
34 of the 35 packages are under an Apache licence (2.0 wherever a version is
given); `AnalysisLibrary` (darwin-eu-dev, 50 statements) declares none.

Strata are frozen in `analysis_lib.py::EXPERT_STRATA` and drive the dialect used
for validation (`tsql` for QueryLibrary, `postgres` elsewhere) and the
per-stratum analysis in PROTOCOL.md §2.1.

| Package | Stratum | Statements | Path |
|---|---|---|---|
| `PhenotypeLibrary` | circe_generated | 42,288 | `corpus/hades/PhenotypeLibrary/` |
| `CDMConnector_cohorts` | circe_generated | 524 | `corpus/darwin/CDMConnector_cohorts/` |
| `CdmOnboarding` | darwin_hand_written | 62 | `corpus/darwin/CdmOnboarding/` |
| `DashboardExport` | darwin_hand_written | 57 | `corpus/darwin/DashboardExport/` |
| `AnalysisLibrary` | darwin_hand_written | 50 | `corpus/darwin/AnalysisLibrary/` |
| `DrugUtilisation` | dbplyr_runtime | 1,166 | `corpus/darwin/DrugUtilisation/` |
| `PatientProfiles` | dbplyr_runtime | 1,089 | `corpus/darwin/PatientProfiles/` |
| `CohortSurvival` | dbplyr_runtime | 483 | `corpus/darwin/CohortSurvival/` |
| `IncidencePrevalence` | dbplyr_runtime | 473 | `corpus/darwin/IncidencePrevalence/` |
| `CohortCharacteristics` | dbplyr_runtime | 355 | `corpus/darwin/CohortCharacteristics/` |
| `CDMConnector` | dbplyr_runtime | 343 | `corpus/darwin/CDMConnector/` |
| `MeasurementDiagnostics` | dbplyr_runtime | 272 | `corpus/darwin/MeasurementDiagnostics/` |
| `CodelistGenerator` | dbplyr_runtime | 242 | `corpus/darwin/CodelistGenerator/` |
| `TreatmentPatterns` | dbplyr_runtime | 217 | `corpus/darwin/TreatmentPatterns/` |
| `PregnancyIdentifier` | dbplyr_runtime | 170 | `corpus/darwin/PregnancyIdentifier/` |
| `DrugExposureDiagnostics` | dbplyr_runtime | 38 | `corpus/darwin/DrugExposureDiagnostics/` |
| `omopgenerics` | dbplyr_runtime | 5 | `corpus/darwin/omopgenerics/` |
| `Achilles` | hades_hand_written | 675 | `corpus/hades/Achilles/` |
| `FeatureExtraction` | hades_hand_written | 422 | `corpus/hades/FeatureExtraction/` |
| `CohortDiagnostics` | hades_hand_written | 350 | `corpus/hades/CohortDiagnostics/` |
| `Characterization` | hades_hand_written | 290 | `corpus/hades/Characterization/` |
| `MethodEvaluation` | hades_hand_written | 234 | `corpus/hades/MethodEvaluation/` |
| `OhdsiReportGenerator` | hades_hand_written | 217 | `corpus/hades/OhdsiReportGenerator/` |
| `CohortMethod` | hades_hand_written | 134 | `corpus/hades/CohortMethod/` |
| `PheValuator` | hades_hand_written | 117 | `corpus/hades/PheValuator/` |
| `SelfControlledCaseSeries` | hades_hand_written | 75 | `corpus/hades/SelfControlledCaseSeries/` |
| `Eunomia` | hades_hand_written | 71 | `corpus/hades/Eunomia/` |
| `CohortGenerator` | hades_hand_written | 70 | `corpus/hades/CohortGenerator/` |
| `Keeper` | hades_hand_written | 60 | `corpus/hades/Keeper/` |
| `CohortIncidence` | hades_hand_written | 52 | `corpus/hades/CohortIncidence/` |
| `PatientLevelPrediction` | hades_hand_written | 49 | `corpus/hades/PatientLevelPrediction/` |
| `SelfControlledCohort` | hades_hand_written | 45 | `corpus/hades/SelfControlledCohort/` |
| `ROhdsiWebApi` | hades_hand_written | 35 | `corpus/hades/ROhdsiWebApi/` |
| `DataQualityDashboard` | hades_hand_written | 32 | `corpus/hades/DataQualityDashboard/` |
| `QueryLibrary` | ohdsi_query_library | 201 | `corpus/query_library/QueryLibrary/` |

`PhenotypeLibrary` (42,288 statements, 1,105 Circe-generated cohorts) dominates
by count and is validated in full; its redundancy is handled by template-level
analysis (PROTOCOL.md §4), never by subsampling.

## 2. Agent corpus — `agent/run_omop_query_dataset.json`

11,654 entries (`id`, `sql_query`) logged from a Langfuse-instrumented
multi-agent system writing OMOP SQL. One entry = one generated query (possibly
several statements) and is the unit of analysis; ids are preserved end to end so
every finding traces back to an entry. Model mix, date range and dedup policy
are described in `../agent_corpus_characterization.md`.

## 3. Mutation corpus — built at run time

Not shipped: `run_e3.py` constructs it from the expert corpus each run. Base
population is the set of templates whose every instance validates clean; each
mutator injects exactly one known violation into eligible templates. Generator
and eligibility rules are in `run_e3.py`; the corpus lands in
`results/E3_mutation_benchmark/raw/mutations.jsonl`.
