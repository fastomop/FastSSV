-- CDMConnector runtime SQL (343 unique statements captured from a duckdb Eunomia CDM via capture_runtime_sql.R; duckdb dialect)

-- ---- statement 1 ----
SELECT keyword_name FROM duckdb_keywords();

-- ---- statement 2 ----
SELECT table_name FROM information_schema.tables WHERE table_schema = 'main';

-- ---- statement 3 ----
SELECT * FROM zvbgx_test_table WHERE FALSE;

-- ---- statement 4 ----
CREATE  TABLE zvbgx_test_table AS SELECT #1,#2 FROM _duckdb_write_view_zifuklapfd;

-- ---- statement 5 ----
SELECT *
FROM zvbgx_test_table q01
WHERE (0 = 1);

-- ---- statement 6 ----
SELECT *
FROM zvbgx_test_table;

-- ---- statement 7 ----
CREATE TABLE main.ycgtd_temp_table AS SELECT *
FROM zvbgx_test_table;

-- ---- statement 8 ----
SELECT * FROM ycgtd_temp_table WHERE FALSE;

-- ---- statement 9 ----
SELECT *
FROM ycgtd_temp_table q01
WHERE (0 = 1);

-- ---- statement 10 ----
DROP TABLE zvbgx_test_table;

-- ---- statement 11 ----
CREATE TABLE main.zvbgx_test_table AS SELECT *
FROM ycgtd_temp_table;

-- ---- statement 12 ----
DROP TABLE ycgtd_temp_table;

-- ---- statement 13 ----
SELECT * FROM person WHERE FALSE;

-- ---- statement 14 ----
SELECT *
FROM person q02
WHERE (0 = 1);

-- ---- statement 15 ----
SELECT * FROM observation_period WHERE FALSE;

-- ---- statement 16 ----
SELECT *
FROM observation_period q03
WHERE (0 = 1);

-- ---- statement 17 ----
SELECT * FROM visit_occurrence WHERE FALSE;

-- ---- statement 18 ----
SELECT *
FROM visit_occurrence q04
WHERE (0 = 1);

-- ---- statement 19 ----
SELECT * FROM visit_detail WHERE FALSE;

-- ---- statement 20 ----
SELECT *
FROM visit_detail q05
WHERE (0 = 1);

-- ---- statement 21 ----
SELECT * FROM condition_occurrence WHERE FALSE;

-- ---- statement 22 ----
SELECT *
FROM condition_occurrence q06
WHERE (0 = 1);

-- ---- statement 23 ----
SELECT * FROM drug_exposure WHERE FALSE;

-- ---- statement 24 ----
SELECT *
FROM drug_exposure q07
WHERE (0 = 1);

-- ---- statement 25 ----
SELECT * FROM procedure_occurrence WHERE FALSE;

-- ---- statement 26 ----
SELECT *
FROM procedure_occurrence q08
WHERE (0 = 1);

-- ---- statement 27 ----
SELECT * FROM device_exposure WHERE FALSE;

-- ---- statement 28 ----
SELECT *
FROM device_exposure q09
WHERE (0 = 1);

-- ---- statement 29 ----
SELECT * FROM measurement WHERE FALSE;

-- ---- statement 30 ----
SELECT *
FROM measurement q10
WHERE (0 = 1);

-- ---- statement 31 ----
SELECT * FROM observation WHERE FALSE;

-- ---- statement 32 ----
SELECT *
FROM observation q11
WHERE (0 = 1);

-- ---- statement 33 ----
SELECT * FROM death WHERE FALSE;

-- ---- statement 34 ----
SELECT *
FROM death q12
WHERE (0 = 1);

-- ---- statement 35 ----
SELECT * FROM note WHERE FALSE;

-- ---- statement 36 ----
SELECT *
FROM note q13
WHERE (0 = 1);

-- ---- statement 37 ----
SELECT * FROM note_nlp WHERE FALSE;

-- ---- statement 38 ----
SELECT *
FROM note_nlp q14
WHERE (0 = 1);

-- ---- statement 39 ----
SELECT * FROM specimen WHERE FALSE;

-- ---- statement 40 ----
SELECT *
FROM specimen q15
WHERE (0 = 1);

-- ---- statement 41 ----
SELECT * FROM fact_relationship WHERE FALSE;

-- ---- statement 42 ----
SELECT *
FROM fact_relationship q16
WHERE (0 = 1);

-- ---- statement 43 ----
SELECT * FROM "location" WHERE FALSE;

-- ---- statement 44 ----
SELECT *
FROM "location" q17
WHERE (0 = 1);

-- ---- statement 45 ----
SELECT * FROM care_site WHERE FALSE;

-- ---- statement 46 ----
SELECT *
FROM care_site q18
WHERE (0 = 1);

-- ---- statement 47 ----
SELECT * FROM provider WHERE FALSE;

-- ---- statement 48 ----
SELECT *
FROM provider q19
WHERE (0 = 1);

-- ---- statement 49 ----
SELECT * FROM payer_plan_period WHERE FALSE;

-- ---- statement 50 ----
SELECT *
FROM payer_plan_period q20
WHERE (0 = 1);

-- ---- statement 51 ----
SELECT * FROM "cost" WHERE FALSE;

-- ---- statement 52 ----
SELECT *
FROM "cost" q21
WHERE (0 = 1);

-- ---- statement 53 ----
SELECT * FROM drug_era WHERE FALSE;

-- ---- statement 54 ----
SELECT *
FROM drug_era q22
WHERE (0 = 1);

-- ---- statement 55 ----
SELECT * FROM dose_era WHERE FALSE;

-- ---- statement 56 ----
SELECT *
FROM dose_era q23
WHERE (0 = 1);

-- ---- statement 57 ----
SELECT * FROM condition_era WHERE FALSE;

-- ---- statement 58 ----
SELECT *
FROM condition_era q24
WHERE (0 = 1);

-- ---- statement 59 ----
SELECT * FROM metadata WHERE FALSE;

-- ---- statement 60 ----
SELECT *
FROM metadata q25
WHERE (0 = 1);

-- ---- statement 61 ----
SELECT * FROM cdm_source WHERE FALSE;

-- ---- statement 62 ----
SELECT *
FROM cdm_source q26
WHERE (0 = 1);

-- ---- statement 63 ----
SELECT * FROM concept WHERE FALSE;

-- ---- statement 64 ----
SELECT *
FROM concept q27
WHERE (0 = 1);

-- ---- statement 65 ----
SELECT * FROM vocabulary WHERE FALSE;

-- ---- statement 66 ----
SELECT *
FROM vocabulary q28
WHERE (0 = 1);

-- ---- statement 67 ----
SELECT * FROM "domain" WHERE FALSE;

-- ---- statement 68 ----
SELECT *
FROM "domain" q29
WHERE (0 = 1);

-- ---- statement 69 ----
SELECT * FROM concept_class WHERE FALSE;

-- ---- statement 70 ----
SELECT *
FROM concept_class q30
WHERE (0 = 1);

-- ---- statement 71 ----
SELECT * FROM concept_relationship WHERE FALSE;

-- ---- statement 72 ----
SELECT *
FROM concept_relationship q31
WHERE (0 = 1);

-- ---- statement 73 ----
SELECT * FROM relationship WHERE FALSE;

-- ---- statement 74 ----
SELECT *
FROM relationship q32
WHERE (0 = 1);

-- ---- statement 75 ----
SELECT * FROM concept_synonym WHERE FALSE;

-- ---- statement 76 ----
SELECT *
FROM concept_synonym q33
WHERE (0 = 1);

-- ---- statement 77 ----
SELECT * FROM concept_ancestor WHERE FALSE;

-- ---- statement 78 ----
SELECT *
FROM concept_ancestor q34
WHERE (0 = 1);

-- ---- statement 79 ----
SELECT * FROM source_to_concept_map WHERE FALSE;

-- ---- statement 80 ----
SELECT *
FROM source_to_concept_map q35
WHERE (0 = 1);

-- ---- statement 81 ----
SELECT * FROM drug_strength WHERE FALSE;

-- ---- statement 82 ----
SELECT *
FROM drug_strength q36
WHERE (0 = 1);

-- ---- statement 83 ----
SELECT cdm_version
FROM cdm_source;

-- ---- statement 84 ----
SELECT person.*
FROM person
LIMIT 1;

-- ---- statement 85 ----
SELECT observation_period.*
FROM observation_period
LIMIT 1;

-- ---- statement 86 ----
SELECT visit_occurrence.*
FROM visit_occurrence
LIMIT 1;

-- ---- statement 87 ----
SELECT visit_detail.*
FROM visit_detail
LIMIT 1;

-- ---- statement 88 ----
SELECT condition_occurrence.*
FROM condition_occurrence
LIMIT 1;

-- ---- statement 89 ----
SELECT drug_exposure.*
FROM drug_exposure
LIMIT 1;

-- ---- statement 90 ----
SELECT procedure_occurrence.*
FROM procedure_occurrence
LIMIT 1;

-- ---- statement 91 ----
SELECT device_exposure.*
FROM device_exposure
LIMIT 1;

-- ---- statement 92 ----
SELECT measurement.*
FROM measurement
LIMIT 1;

-- ---- statement 93 ----
SELECT observation.*
FROM observation
LIMIT 1;

-- ---- statement 94 ----
SELECT death.*
FROM death
LIMIT 1;

-- ---- statement 95 ----
SELECT note.*
FROM note
LIMIT 1;

-- ---- statement 96 ----
SELECT note_nlp.*
FROM note_nlp
LIMIT 1;

-- ---- statement 97 ----
SELECT specimen.*
FROM specimen
LIMIT 1;

-- ---- statement 98 ----
SELECT fact_relationship.*
FROM fact_relationship
LIMIT 1;

-- ---- statement 99 ----
SELECT "location".*
FROM "location"
LIMIT 1;

-- ---- statement 100 ----
SELECT care_site.*
FROM care_site
LIMIT 1;

-- ---- statement 101 ----
SELECT provider.*
FROM provider
LIMIT 1;

-- ---- statement 102 ----
SELECT payer_plan_period.*
FROM payer_plan_period
LIMIT 1;

-- ---- statement 103 ----
SELECT "cost".*
FROM "cost"
LIMIT 1;

-- ---- statement 104 ----
SELECT drug_era.*
FROM drug_era
LIMIT 1;

-- ---- statement 105 ----
SELECT dose_era.*
FROM dose_era
LIMIT 1;

-- ---- statement 106 ----
SELECT condition_era.*
FROM condition_era
LIMIT 1;

-- ---- statement 107 ----
SELECT metadata.*
FROM metadata
LIMIT 1;

-- ---- statement 108 ----
SELECT cdm_source.*
FROM cdm_source
LIMIT 1;

-- ---- statement 109 ----
SELECT concept.*
FROM concept
LIMIT 1;

-- ---- statement 110 ----
SELECT vocabulary.*
FROM vocabulary
LIMIT 1;

-- ---- statement 111 ----
SELECT "domain".*
FROM "domain"
LIMIT 1;

-- ---- statement 112 ----
SELECT concept_class.*
FROM concept_class
LIMIT 1;

-- ---- statement 113 ----
SELECT concept_relationship.*
FROM concept_relationship
LIMIT 1;

-- ---- statement 114 ----
SELECT relationship.*
FROM relationship
LIMIT 1;

-- ---- statement 115 ----
SELECT concept_synonym.*
FROM concept_synonym
LIMIT 1;

-- ---- statement 116 ----
SELECT concept_ancestor.*
FROM concept_ancestor
LIMIT 1;

-- ---- statement 117 ----
SELECT source_to_concept_map.*
FROM source_to_concept_map
LIMIT 1;

-- ---- statement 118 ----
SELECT drug_strength.*
FROM drug_strength
LIMIT 1;

-- ---- statement 119 ----
SELECT concept_name
FROM concept
WHERE (concept_id IN (79833, 4039817, 4245360, 4347058, 4041231, 19004935));

-- ---- statement 120 ----
SELECT concept_name
FROM concept
LIMIT 10;

-- ---- statement 121 ----
SELECT q01.*
FROM (
  SELECT
    person_id,
    CASE WHEN (NOT((next_observation_period_start_date IS NULL)) AND observation_period_end_date >= next_observation_period_start_date) THEN 1 WHEN NOT (NOT((next_observation_period_start_date IS NULL)) AND observation_period_end_date >= next_observation_period_start_date) THEN 0 END AS overlap
  FROM (
    SELECT
      observation_period.*,
      LEAD(observation_period_start_date, 1, NULL) OVER (PARTITION BY person_id ORDER BY observation_period_start_date) AS next_observation_period_start_date
    FROM observation_period
  ) q01
) q01
WHERE (overlap = 1);

-- ---- statement 122 ----
SELECT q01.*
FROM (
  SELECT
    person_id,
    CASE WHEN (observation_period_start_date > observation_period_end_date) THEN 1 WHEN NOT (observation_period_start_date > observation_period_end_date) THEN 0 END AS start_end
  FROM observation_period
) q01
WHERE (start_end = 1);

-- ---- statement 123 ----
SELECT
  MIN(observation_period_start_date) AS min_obs_start,
  MAX(observation_period_end_date) AS max_obs_end
FROM observation_period;

-- ---- statement 124 ----
SELECT * FROM tmp1787232975_ WHERE FALSE;

-- ---- statement 125 ----
CREATE  TABLE tmp1787232975_ AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9 FROM _duckdb_write_view_vdvlqvzuos;

-- ---- statement 126 ----
SELECT *
FROM tmp1787232975_ q01
WHERE (0 = 1);

-- ---- statement 127 ----
CREATE TEMPORARY TABLE 
dbplyr_t3Ocwo1v3V AS
SELECT DISTINCT q01.*
FROM (
  SELECT
    cohort_definition_id,
    cohort_name,
    LHS.concept_id AS concept_id,
    domain_id,
    "limit",
    prior_observation,
    future_observation,
    "end"
  FROM (
    SELECT tmp1787232975_.*
    FROM tmp1787232975_
    WHERE (is_excluded = FALSE)
  ) LHS
  INNER JOIN concept
    ON (LHS.concept_id = concept.concept_id)
) q01;

-- ---- statement 128 ----
SELECT DISTINCT domain_id
FROM dbplyr_t3Ocwo1v3V;

-- ---- statement 129 ----
CREATE TABLE main.study_cohorts AS SELECT
  cohort_definition_id,
  subject_id,
  TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
  TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
FROM (
  SELECT
    cohort_definition_id,
    subject_id,
    MIN(cohort_start_date) AS cohort_start_date,
    MAX(cohort_end_date) AS cohort_end_date
  FROM (
    SELECT
      q01.*,
      SUM(new_group) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date, cohort_end_date ROWS UNBOUNDED PRECEDING) AS "groups"
    FROM (
      SELECT
        q01.*,
        CASE WHEN ((prev_end IS NULL)) THEN 0 WHEN NOT ((prev_end IS NULL)) THEN (CASE WHEN (cohort_start_date <= prev_end) THEN 0 WHEN NOT (cohort_start_date <= prev_end) THEN 1 END) END AS new_group
      FROM (
        SELECT
          q01.*,
          LAG(running_end, 1, NULL) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date, dur, cohort_end_date) AS prev_end
        FROM (
          SELECT
            q01.*,
            MAX(cohort_end_date) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date, cohort_end_date ROWS UNBOUNDED PRECEDING) AS running_end
          FROM (
            SELECT
              cohort_definition_id,
              subject_id,
              TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
              TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date,
              (CAST(datediff('day', cohort_start_date, cohort_end_date) AS INTEGER)) AS dur
            FROM (
              SELECT DISTINCT
                cohort_definition_id,
                subject_id,
                cohort_start_date,
                cohort_end_date
              FROM (
                SELECT
                  q01.*,
                  RANK() OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date) AS col01
                FROM (
                  SELECT
                    cohort_definition_id,
                    subject_id,
                    cohort_start_date,
                    CASE
WHEN (cohort_end_date > observation_period_end_date) THEN observation_period_end_date
ELSE cohort_end_date
END AS cohort_end_date
                  FROM (
                    SELECT
                      cohort_definition_id,
                      subject_id,
                      cohort_start_date,
                      observation_period_end_date AS cohort_end_date,
                      observation_period_start_date,
                      observation_period_end_date
                    FROM (
                      SELECT
                        LHS.*,
                        observation_period_start_date,
                        observation_period_end_date
                      FROM (
                        SELECT q01.*
                        FROM (
                          SELECT
                            cohort_definition_id,
                            person_id AS subject_id,
                            drug_exposure_start_date AS cohort_start_date,
                            COALESCE(drug_exposure_end_date, (drug_exposure_start_date + 1*INTERVAL'1 day')) AS cohort_end_date
                          FROM (
                            SELECT
                              drug_exposure.*,
                              cohort_definition_id,
                              cohort_name,
                              domain_id,
                              "limit",
                              prior_observation,
                              future_observation,
                              "end"
                            FROM drug_exposure
                            INNER JOIN dbplyr_t3Ocwo1v3V
                              ON (drug_exposure.drug_concept_id = dbplyr_t3Ocwo1v3V.concept_id)
                          ) q01
                        ) q01
                        WHERE (cohort_start_date <= cohort_end_date)

                        UNION ALL

                        SELECT q01.*
                        FROM (
                          SELECT
                            cohort_definition_id,
                            person_id AS subject_id,
                            condition_start_date AS cohort_start_date,
                            COALESCE(condition_end_date, (condition_start_date + 1*INTERVAL'1 day')) AS cohort_end_date
                          FROM (
                            SELECT
                              condition_occurrence.*,
                              cohort_definition_id,
                              cohort_name,
                              domain_id,
                              "limit",
                              prior_observation,
                              future_observation,
                              "end"
                            FROM condition_occurrence
                            INNER JOIN dbplyr_t3Ocwo1v3V
                              ON (condition_occurrence.condition_concept_id = dbplyr_t3Ocwo1v3V.concept_id)
                          ) q01
                        ) q01
                        WHERE (cohort_start_date <= cohort_end_date)
                      ) LHS
                      INNER JOIN observation_period
                        ON (LHS.subject_id = observation_period.person_id)
                    ) q01
                    WHERE (observation_period_start_date <= cohort_start_date AND cohort_start_date <= observation_period_end_date)
                  ) q01
                ) q01
              ) q01
              WHERE (col01 <= 1)
            ) q01
          ) q01
        ) q01
      ) q01
    ) q01
  ) q01
  GROUP BY cohort_definition_id, subject_id, "groups"
) q01;

-- ---- statement 130 ----
SELECT * FROM study_cohorts WHERE FALSE;

-- ---- statement 131 ----
SELECT *
FROM study_cohorts q01
WHERE (0 = 1);

-- ---- statement 132 ----
SELECT
  cohort_definition_id,
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM study_cohorts
GROUP BY cohort_definition_id;

-- ---- statement 133 ----
SELECT * FROM study_cohorts_set WHERE FALSE;

-- ---- statement 134 ----
CREATE  TABLE study_cohorts_set AS SELECT #1,#2,#3,#4,#5,#6 FROM _duckdb_write_view_opebuxxlbx;

-- ---- statement 135 ----
SELECT *
FROM study_cohorts_set q01
WHERE (0 = 1);

-- ---- statement 136 ----
SELECT * FROM study_cohorts_attrition WHERE FALSE;

-- ---- statement 137 ----
CREATE  TABLE study_cohorts_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9,#10,#11,#12 FROM _duckdb_write_view_lfnkxfhkcd;

-- ---- statement 138 ----
SELECT *
FROM study_cohorts_attrition q02
WHERE (0 = 1);

-- ---- statement 139 ----
SELECT * FROM study_cohorts_codelist WHERE FALSE;

-- ---- statement 140 ----
CREATE  TABLE study_cohorts_codelist AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_tilgranaox;

-- ---- statement 141 ----
SELECT *
FROM study_cohorts_codelist q03
WHERE (0 = 1);

-- ---- statement 142 ----
SELECT study_cohorts.*
FROM study_cohorts
LIMIT 1;

-- ---- statement 143 ----
SELECT *
FROM study_cohorts_set;

-- ---- statement 144 ----
SELECT *
FROM study_cohorts_attrition;

-- ---- statement 145 ----
SELECT *
FROM study_cohorts_codelist;

-- ---- statement 146 ----
SELECT codelist_type
FROM study_cohorts_codelist;

-- ---- statement 147 ----
SELECT DISTINCT cohort_definition_id
FROM study_cohorts;

-- ---- statement 148 ----
SELECT DISTINCT cohort_definition_id
FROM study_cohorts_set;

-- ---- statement 149 ----
SELECT DISTINCT cohort_definition_id
FROM study_cohorts_attrition;

-- ---- statement 150 ----
SELECT DISTINCT cohort_definition_id
FROM study_cohorts_codelist;

-- ---- statement 151 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN (cohort_end_date < cohort_start_date) THEN 1 WHEN NOT (cohort_end_date < cohort_start_date) THEN 0 END AS end_before_start
  FROM study_cohorts
) q01
WHERE (end_before_start = 1);

-- ---- statement 152 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN (cohort_end_date >= next_cohort_start_date) THEN 1 WHEN NOT (cohort_end_date >= next_cohort_start_date) THEN 0 END AS overlap
  FROM (
    SELECT
      study_cohorts.*,
      LEAD(cohort_start_date, 1, NULL) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date) AS next_cohort_start_date
    FROM study_cohorts
  ) q01
) q01
WHERE (overlap = 1);

-- ---- statement 153 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN ((cohort_definition_id IS NULL) OR (subject_id IS NULL) OR (cohort_start_date IS NULL) OR (cohort_end_date IS NULL)) THEN 1 WHEN NOT ((cohort_definition_id IS NULL) OR (subject_id IS NULL) OR (cohort_start_date IS NULL) OR (cohort_end_date IS NULL)) THEN 0 END AS missing
  FROM study_cohorts
) q01
WHERE (missing = 1);

-- ---- statement 154 ----
SELECT COUNT(*) AS n
FROM (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE NOT EXISTS (
    SELECT 1 FROM (
    SELECT
      study_cohorts.*,
      observation_period_start_date,
      observation_period_end_date
    FROM study_cohorts
    INNER JOIN observation_period
      ON (study_cohorts.subject_id = observation_period.person_id)
) RHS
    WHERE
      (study_cohorts.cohort_definition_id = RHS.cohort_definition_id) AND
      (study_cohorts.subject_id = RHS.subject_id) AND
      (study_cohorts.cohort_start_date = RHS.cohort_start_date) AND
      (study_cohorts.cohort_end_date = RHS.cohort_end_date) AND
      (RHS.cohort_start_date >= RHS.observation_period_start_date AND RHS.cohort_start_date <= RHS.observation_period_end_date AND RHS.cohort_end_date >= RHS.observation_period_start_date AND RHS.cohort_end_date <= RHS.observation_period_end_date)
  )
) q01;

-- ---- statement 155 ----
DROP TABLE tmp1787232975_;

-- ---- statement 156 ----
SELECT * FROM foyyq_test_table WHERE FALSE;

-- ---- statement 157 ----
CREATE  TABLE foyyq_test_table AS SELECT #1,#2 FROM _duckdb_write_view_wekkkeeuda;

-- ---- statement 158 ----
SELECT *
FROM foyyq_test_table q01
WHERE (0 = 1);

-- ---- statement 159 ----
SELECT *
FROM foyyq_test_table;

-- ---- statement 160 ----
CREATE TABLE main.rvoxq_temp_table AS SELECT *
FROM foyyq_test_table;

-- ---- statement 161 ----
SELECT * FROM rvoxq_temp_table WHERE FALSE;

-- ---- statement 162 ----
SELECT *
FROM rvoxq_temp_table q01
WHERE (0 = 1);

-- ---- statement 163 ----
DROP TABLE foyyq_test_table;

-- ---- statement 164 ----
CREATE TABLE main.foyyq_test_table AS SELECT *
FROM rvoxq_temp_table;

-- ---- statement 165 ----
DROP TABLE rvoxq_temp_table;

-- ---- statement 166 ----
SELECT * FROM tmp1787233320_ WHERE FALSE;

-- ---- statement 167 ----
CREATE  TABLE tmp1787233320_ AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9 FROM _duckdb_write_view_zsvzwzuedi;

-- ---- statement 168 ----
SELECT *
FROM tmp1787233320_ q01
WHERE (0 = 1);

-- ---- statement 169 ----
CREATE TEMPORARY TABLE 
dbplyr_D5VuPhjPw4 AS
SELECT DISTINCT q01.*
FROM (
  SELECT
    cohort_definition_id,
    cohort_name,
    LHS.concept_id AS concept_id,
    domain_id,
    "limit",
    prior_observation,
    future_observation,
    "end"
  FROM (
    SELECT tmp1787233320_.*
    FROM tmp1787233320_
    WHERE (is_excluded = FALSE)
  ) LHS
  INNER JOIN concept
    ON (LHS.concept_id = concept.concept_id)
) q01;

-- ---- statement 170 ----
SELECT DISTINCT domain_id
FROM dbplyr_D5VuPhjPw4;

-- ---- statement 171 ----
CREATE TABLE main.study_cohorts AS SELECT
  cohort_definition_id,
  subject_id,
  TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
  TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
FROM (
  SELECT
    cohort_definition_id,
    subject_id,
    MIN(cohort_start_date) AS cohort_start_date,
    MAX(cohort_end_date) AS cohort_end_date
  FROM (
    SELECT
      q01.*,
      SUM(new_group) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date, cohort_end_date ROWS UNBOUNDED PRECEDING) AS "groups"
    FROM (
      SELECT
        q01.*,
        CASE WHEN ((prev_end IS NULL)) THEN 0 WHEN NOT ((prev_end IS NULL)) THEN (CASE WHEN (cohort_start_date <= prev_end) THEN 0 WHEN NOT (cohort_start_date <= prev_end) THEN 1 END) END AS new_group
      FROM (
        SELECT
          q01.*,
          LAG(running_end, 1, NULL) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date, dur, cohort_end_date) AS prev_end
        FROM (
          SELECT
            q01.*,
            MAX(cohort_end_date) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date, cohort_end_date ROWS UNBOUNDED PRECEDING) AS running_end
          FROM (
            SELECT
              cohort_definition_id,
              subject_id,
              TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
              TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date,
              (CAST(datediff('day', cohort_start_date, cohort_end_date) AS INTEGER)) AS dur
            FROM (
              SELECT DISTINCT
                cohort_definition_id,
                subject_id,
                cohort_start_date,
                cohort_end_date
              FROM (
                SELECT
                  q01.*,
                  RANK() OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date) AS col01
                FROM (
                  SELECT
                    cohort_definition_id,
                    subject_id,
                    cohort_start_date,
                    CASE
WHEN (cohort_end_date > observation_period_end_date) THEN observation_period_end_date
ELSE cohort_end_date
END AS cohort_end_date
                  FROM (
                    SELECT
                      cohort_definition_id,
                      subject_id,
                      cohort_start_date,
                      observation_period_end_date AS cohort_end_date,
                      observation_period_start_date,
                      observation_period_end_date
                    FROM (
                      SELECT
                        LHS.*,
                        observation_period_start_date,
                        observation_period_end_date
                      FROM (
                        SELECT q01.*
                        FROM (
                          SELECT
                            cohort_definition_id,
                            person_id AS subject_id,
                            drug_exposure_start_date AS cohort_start_date,
                            COALESCE(drug_exposure_end_date, (drug_exposure_start_date + 1*INTERVAL'1 day')) AS cohort_end_date
                          FROM (
                            SELECT
                              drug_exposure.*,
                              cohort_definition_id,
                              cohort_name,
                              domain_id,
                              "limit",
                              prior_observation,
                              future_observation,
                              "end"
                            FROM drug_exposure
                            INNER JOIN dbplyr_D5VuPhjPw4
                              ON (drug_exposure.drug_concept_id = dbplyr_D5VuPhjPw4.concept_id)
                          ) q01
                        ) q01
                        WHERE (cohort_start_date <= cohort_end_date)

                        UNION ALL

                        SELECT q01.*
                        FROM (
                          SELECT
                            cohort_definition_id,
                            person_id AS subject_id,
                            condition_start_date AS cohort_start_date,
                            COALESCE(condition_end_date, (condition_start_date + 1*INTERVAL'1 day')) AS cohort_end_date
                          FROM (
                            SELECT
                              condition_occurrence.*,
                              cohort_definition_id,
                              cohort_name,
                              domain_id,
                              "limit",
                              prior_observation,
                              future_observation,
                              "end"
                            FROM condition_occurrence
                            INNER JOIN dbplyr_D5VuPhjPw4
                              ON (condition_occurrence.condition_concept_id = dbplyr_D5VuPhjPw4.concept_id)
                          ) q01
                        ) q01
                        WHERE (cohort_start_date <= cohort_end_date)
                      ) LHS
                      INNER JOIN observation_period
                        ON (LHS.subject_id = observation_period.person_id)
                    ) q01
                    WHERE (observation_period_start_date <= cohort_start_date AND cohort_start_date <= observation_period_end_date)
                  ) q01
                ) q01
              ) q01
              WHERE (col01 <= 1)
            ) q01
          ) q01
        ) q01
      ) q01
    ) q01
  ) q01
  GROUP BY cohort_definition_id, subject_id, "groups"
) q01;

-- ---- statement 172 ----
CREATE  TABLE study_cohorts_set AS SELECT #1,#2,#3,#4,#5,#6 FROM _duckdb_write_view_qtjqitqjuj;

-- ---- statement 173 ----
CREATE  TABLE study_cohorts_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9,#10,#11,#12 FROM _duckdb_write_view_kvwdfsxepp;

-- ---- statement 174 ----
CREATE  TABLE study_cohorts_codelist AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_alpzjwqrfz;

-- ---- statement 175 ----
DROP TABLE tmp1787233320_;

-- ---- statement 176 ----
SELECT
  MIN(CASE WHEN (accumulated >= (0.1 * total)) THEN value_as_number WHEN NOT (accumulated >= (0.1 * total)) THEN NULL END) AS p10_value,
  MIN(CASE WHEN (accumulated >= (0.25 * total)) THEN value_as_number WHEN NOT (accumulated >= (0.25 * total)) THEN NULL END) AS p25_value,
  MIN(CASE WHEN (accumulated >= (0.5 * total)) THEN value_as_number WHEN NOT (accumulated >= (0.5 * total)) THEN NULL END) AS p50_value,
  MIN(CASE WHEN (accumulated >= (0.75 * total)) THEN value_as_number WHEN NOT (accumulated >= (0.75 * total)) THEN NULL END) AS p75_value,
  MIN(CASE WHEN (accumulated >= (0.9 * total)) THEN value_as_number WHEN NOT (accumulated >= (0.9 * total)) THEN NULL END) AS p90_value
FROM (
  SELECT
    q01.*,
    SUM("..n") OVER (ORDER BY value_as_number ROWS UNBOUNDED PRECEDING) AS accumulated,
    SUM("..n") OVER () AS total
  FROM (
    SELECT value_as_number, COUNT(*) AS "..n"
    FROM measurement
    GROUP BY value_as_number
  ) q01
) q01;

-- ---- statement 177 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT concept_relationship.*
  FROM concept_relationship
) q01;

-- ---- statement 178 ----
SELECT relationship_id, COUNT(*) AS n
FROM concept_relationship
GROUP BY relationship_id;

-- ---- statement 179 ----
SELECT * FROM og_001_1787233321 WHERE FALSE;

-- ---- statement 180 ----
CREATE TEMPORARY TABLE 
og_001_1787233321 AS
SELECT
  concept_id,
  concept_name,
  domain_id,
  vocabulary_id,
  concept.concept_class_id AS concept_class_id_x,
  standard_concept,
  concept_code,
  valid_start_date,
  valid_end_date,
  invalid_reason,
  concept_class.concept_class_id AS concept_class_id_y,
  concept_class_name
FROM concept
LEFT JOIN concept_class
  ON (concept.concept_id = concept_class.concept_class_concept_id);

-- ---- statement 181 ----
SELECT *
FROM concept;

-- ---- statement 182 ----
SELECT
  person.*,
  observation_period_id,
  observation_period_start_date,
  observation_period_end_date,
  period_type_concept_id
FROM person
INNER JOIN observation_period
  ON (person.person_id = observation_period.person_id);

-- ---- statement 183 ----
SELECT
  gender_concept_id,
  MAX(observation_period_end_date) AS max,
  MIN(observation_period_start_date) AS min
FROM (
  SELECT
    person.*,
    observation_period_id,
    observation_period_start_date,
    observation_period_end_date,
    period_type_concept_id
  FROM person
  INNER JOIN observation_period
    ON (person.person_id = observation_period.person_id)
) q01
GROUP BY gender_concept_id;

-- ---- statement 184 ----
SELECT COUNT(*) AS n
FROM person;

-- ---- statement 185 ----
SELECT * FROM rtoxz_test_table WHERE FALSE;

-- ---- statement 186 ----
CREATE  TABLE rtoxz_test_table AS SELECT #1,#2 FROM _duckdb_write_view_ifaacasgcg;

-- ---- statement 187 ----
SELECT *
FROM rtoxz_test_table q01
WHERE (0 = 1);

-- ---- statement 188 ----
SELECT *
FROM rtoxz_test_table;

-- ---- statement 189 ----
CREATE TABLE main.aftok_temp_table AS SELECT *
FROM rtoxz_test_table;

-- ---- statement 190 ----
SELECT * FROM aftok_temp_table WHERE FALSE;

-- ---- statement 191 ----
SELECT *
FROM aftok_temp_table q01
WHERE (0 = 1);

-- ---- statement 192 ----
DROP TABLE rtoxz_test_table;

-- ---- statement 193 ----
CREATE TABLE main.rtoxz_test_table AS SELECT *
FROM aftok_temp_table;

-- ---- statement 194 ----
DROP TABLE aftok_temp_table;

-- ---- statement 195 ----
SELECT * FROM tmp1787233458_ WHERE FALSE;

-- ---- statement 196 ----
CREATE  TABLE tmp1787233458_ AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9 FROM _duckdb_write_view_dxfybdpzwh;

-- ---- statement 197 ----
SELECT *
FROM tmp1787233458_ q01
WHERE (0 = 1);

-- ---- statement 198 ----
CREATE TEMPORARY TABLE 
dbplyr_3rDqJsJd0H AS
SELECT DISTINCT q01.*
FROM (
  SELECT
    cohort_definition_id,
    cohort_name,
    LHS.concept_id AS concept_id,
    domain_id,
    "limit",
    prior_observation,
    future_observation,
    "end"
  FROM (
    SELECT tmp1787233458_.*
    FROM tmp1787233458_
    WHERE (is_excluded = FALSE)
  ) LHS
  INNER JOIN concept
    ON (LHS.concept_id = concept.concept_id)
) q01;

-- ---- statement 199 ----
SELECT DISTINCT domain_id
FROM dbplyr_3rDqJsJd0H;

-- ---- statement 200 ----
CREATE TABLE main.study_cohorts AS SELECT
  cohort_definition_id,
  subject_id,
  TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
  TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
FROM (
  SELECT
    cohort_definition_id,
    subject_id,
    MIN(cohort_start_date) AS cohort_start_date,
    MAX(cohort_end_date) AS cohort_end_date
  FROM (
    SELECT
      q01.*,
      SUM(new_group) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date, cohort_end_date ROWS UNBOUNDED PRECEDING) AS "groups"
    FROM (
      SELECT
        q01.*,
        CASE WHEN ((prev_end IS NULL)) THEN 0 WHEN NOT ((prev_end IS NULL)) THEN (CASE WHEN (cohort_start_date <= prev_end) THEN 0 WHEN NOT (cohort_start_date <= prev_end) THEN 1 END) END AS new_group
      FROM (
        SELECT
          q01.*,
          LAG(running_end, 1, NULL) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date, dur, cohort_end_date) AS prev_end
        FROM (
          SELECT
            q01.*,
            MAX(cohort_end_date) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date, cohort_end_date ROWS UNBOUNDED PRECEDING) AS running_end
          FROM (
            SELECT
              cohort_definition_id,
              subject_id,
              TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
              TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date,
              (CAST(datediff('day', cohort_start_date, cohort_end_date) AS INTEGER)) AS dur
            FROM (
              SELECT DISTINCT
                cohort_definition_id,
                subject_id,
                cohort_start_date,
                cohort_end_date
              FROM (
                SELECT
                  q01.*,
                  RANK() OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date) AS col01
                FROM (
                  SELECT
                    cohort_definition_id,
                    subject_id,
                    cohort_start_date,
                    CASE
WHEN (cohort_end_date > observation_period_end_date) THEN observation_period_end_date
ELSE cohort_end_date
END AS cohort_end_date
                  FROM (
                    SELECT
                      cohort_definition_id,
                      subject_id,
                      cohort_start_date,
                      observation_period_end_date AS cohort_end_date,
                      observation_period_start_date,
                      observation_period_end_date
                    FROM (
                      SELECT
                        LHS.*,
                        observation_period_start_date,
                        observation_period_end_date
                      FROM (
                        SELECT q01.*
                        FROM (
                          SELECT
                            cohort_definition_id,
                            person_id AS subject_id,
                            condition_start_date AS cohort_start_date,
                            COALESCE(condition_end_date, (condition_start_date + 1*INTERVAL'1 day')) AS cohort_end_date
                          FROM (
                            SELECT
                              condition_occurrence.*,
                              cohort_definition_id,
                              cohort_name,
                              domain_id,
                              "limit",
                              prior_observation,
                              future_observation,
                              "end"
                            FROM condition_occurrence
                            INNER JOIN dbplyr_3rDqJsJd0H
                              ON (condition_occurrence.condition_concept_id = dbplyr_3rDqJsJd0H.concept_id)
                          ) q01
                        ) q01
                        WHERE (cohort_start_date <= cohort_end_date)

                        UNION ALL

                        SELECT q01.*
                        FROM (
                          SELECT
                            cohort_definition_id,
                            person_id AS subject_id,
                            drug_exposure_start_date AS cohort_start_date,
                            COALESCE(drug_exposure_end_date, (drug_exposure_start_date + 1*INTERVAL'1 day')) AS cohort_end_date
                          FROM (
                            SELECT
                              drug_exposure.*,
                              cohort_definition_id,
                              cohort_name,
                              domain_id,
                              "limit",
                              prior_observation,
                              future_observation,
                              "end"
                            FROM drug_exposure
                            INNER JOIN dbplyr_3rDqJsJd0H
                              ON (drug_exposure.drug_concept_id = dbplyr_3rDqJsJd0H.concept_id)
                          ) q01
                        ) q01
                        WHERE (cohort_start_date <= cohort_end_date)
                      ) LHS
                      INNER JOIN observation_period
                        ON (LHS.subject_id = observation_period.person_id)
                    ) q01
                    WHERE (observation_period_start_date <= cohort_start_date AND cohort_start_date <= observation_period_end_date)
                  ) q01
                ) q01
              ) q01
              WHERE (col01 <= 1)
            ) q01
          ) q01
        ) q01
      ) q01
    ) q01
  ) q01
  GROUP BY cohort_definition_id, subject_id, "groups"
) q01;

-- ---- statement 201 ----
CREATE  TABLE study_cohorts_set AS SELECT #1,#2,#3,#4,#5,#6 FROM _duckdb_write_view_udwtswfbio;

-- ---- statement 202 ----
CREATE  TABLE study_cohorts_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9,#10,#11,#12 FROM _duckdb_write_view_uuecznnnzw;

-- ---- statement 203 ----
CREATE  TABLE study_cohorts_codelist AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_hxkscltuma;

-- ---- statement 204 ----
DROP TABLE tmp1787233458_;

-- ---- statement 205 ----
CREATE TABLE circe_cohorts (
  cohort_definition_id INT,
  subject_id BIGINT,
  cohort_start_date DATE,
  cohort_end_date DATE
);

-- ---- statement 206 ----
CREATE TABLE circe_cohorts_inclusion (
  cohort_definition_id INT,
  rule_sequence INT,
  "name" VARCHAR(255),
  description VARCHAR(1000)
);

-- ---- statement 207 ----
CREATE TABLE circe_cohorts_inclusion_result (
  cohort_definition_id INT,
  inclusion_rule_mask INT,
  person_count INT,
  mode_id INT
);

-- ---- statement 208 ----
CREATE TABLE circe_cohorts_inclusion_stats (
  cohort_definition_id INT,
  rule_sequence INT,
  person_count INT,
  gain_count INT,
  person_total INT,
  mode_id INT
);

-- ---- statement 209 ----
CREATE TABLE circe_cohorts_summary_stats (
  cohort_definition_id INT,
  base_count INT,
  final_count INT,
  mode_id INT
);

-- ---- statement 210 ----
CREATE TABLE circe_cohorts_censor_stats (
  cohort_definition_id INT,
  lost_count INT
);

-- ---- statement 211 ----
DROP TABLE IF EXISTS strategy_ends;

-- ---- statement 212 ----
DROP TABLE IF EXISTS cohort_rows;

-- ---- statement 213 ----
DROP TABLE IF EXISTS final_cohort;

-- ---- statement 214 ----
DROP TABLE IF EXISTS inclusion_events;

-- ---- statement 215 ----
DROP TABLE IF EXISTS qualified_events;

-- ---- statement 216 ----
DROP TABLE IF EXISTS included_events;

-- ---- statement 217 ----
DROP TABLE IF EXISTS Codesets;

-- ---- statement 218 ----
CREATE TEMP TABLE Codesets (codeset_id int NOT NULL, concept_id bigint NOT NULL );

-- ---- statement 219 ----
INSERT INTO Codesets (codeset_id, concept_id) SELECT 0 as codeset_id, c.concept_id FROM (select distinct I.concept_id FROM ( select concept_id from main.CONCEPT where (concept_id in (192671)) ) I ) C;

-- ---- statement 220 ----
CREATE TEMP TABLE qualified_events AS SELECT event_id, person_id, start_date, end_date, op_start_date, op_end_date, visit_occurrence_id FROM ( select pe.event_id, pe.person_id, pe.start_date, pe.end_date, pe.op_start_date, pe.op_end_date, row_number() over (partition by pe.person_id order by pe.start_date ASC) as ordinal, cast(pe.visit_occurrence_id as bigint) as visit_occurrence_id FROM ( select P.ordinal as event_id, P.person_id, P.start_date, P.end_date, op_start_date, op_end_date, cast(P.visit_occurrence_id as bigint) as visit_occurrence_id FROM ( select E.person_id, E.start_date, E.end_date, row_number() OVER (PARTITION BY E.person_id ORDER BY E.sort_date ASC, E.event_id) ordinal, OP.observation_period_start_date as op_start_date, OP.observation_period_end_date as op_end_date, cast(E.visit_occurrence_id as bigint) as visit_occurrence_id FROM ( SELECT C.person_id, C.condition_occurrence_id as event_id, C.start_date, C.end_date, C.visit_occurrence_id, C.start_date as sort_date FROM ( SELECT co.person_id,co.condition_occurrence_id,co.condition_concept_id,co.visit_occurrence_id,co.condition_start_date as start_date, COALESCE(co.condition_end_date, (co.condition_start_date + TO_DAYS(CAST(1 AS INTEGER)))) as end_date FROM main.CONDITION_OCCURRENCE co JOIN Codesets cs on (co.condition_concept_id = cs.concept_id and cs.codeset_id = 0) ) C ) E JOIN main.observation_period OP on E.person_id = OP.person_id and E.start_date >= OP.observation_period_start_date and E.start_date <= op.observation_period_end_date WHERE (OP.OBSERVATION_PERIOD_START_DATE + TO_DAYS(CAST(0 AS INTEGER))) <= E.START_DATE AND (E.START_DATE + TO_DAYS(CAST(0 AS INTEGER))) <= OP.OBSERVATION_PERIOD_END_DATE ) P ) pe ) QE;

-- ---- statement 221 ----
CREATE TEMP TABLE inclusion_events (inclusion_rule_id bigint, person_id bigint, event_id bigint );

-- ---- statement 222 ----
CREATE TEMP TABLE included_events AS SELECT event_id, person_id, start_date, end_date, op_start_date, op_end_date FROM ( SELECT event_id, person_id, start_date, end_date, op_start_date, op_end_date, row_number() over (partition by person_id order by start_date ASC) as ordinal from ( select Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date, SUM(coalesce(POWER(cast(2 as bigint), I.inclusion_rule_id), 0)) as inclusion_rule_mask from qualified_events Q LEFT JOIN inclusion_events I on I.person_id = Q.person_id and I.event_id = Q.event_id GROUP BY Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date ) MG ) Results;

-- ---- statement 223 ----
CREATE TEMP TABLE strategy_ends AS SELECT event_id, person_id, case when (start_date + TO_DAYS(CAST(10 AS INTEGER))) > op_end_date then op_end_date else (start_date + TO_DAYS(CAST(10 AS INTEGER))) end as end_date FROM included_events;

-- ---- statement 224 ----
CREATE TEMP TABLE cohort_rows AS SELECT person_id, start_date, end_date FROM ( select F.person_id, F.start_date, F.end_date FROM ( select I.event_id, I.person_id, I.start_date, CE.end_date, row_number() over (partition by I.person_id, I.event_id order by CE.end_date) as ordinal from included_events I join ( SELECT event_id, person_id, end_date from strategy_ends ) CE on I.event_id = CE.event_id and I.person_id = CE.person_id and CE.end_date >= I.start_date ) F WHERE F.ordinal = 1 ) FE;

-- ---- statement 225 ----
CREATE TEMP TABLE final_cohort AS SELECT person_id, min(start_date) as start_date, (max(end_date) + TO_DAYS(CAST(-1 * 0 AS INTEGER))) as end_date FROM ( select person_id, start_date, end_date, sum(is_start) over (partition by person_id order by start_date, is_start desc rows unbounded preceding) group_idx from ( select person_id, start_date, end_date, case when max(end_date) over (partition by person_id order by start_date rows between unbounded preceding and 1 preceding) >= start_date then 0 else 1 end is_start from ( select person_id, start_date, (end_date + TO_DAYS(CAST(0 AS INTEGER))) as end_date from cohort_rows ) CR ) ST ) GR group by person_id, group_idx;

-- ---- statement 226 ----
DELETE FROM main.circe_cohorts where cohort_definition_id = 1;

-- ---- statement 227 ----
INSERT INTO main.circe_cohorts (cohort_definition_id, subject_id, cohort_start_date, cohort_end_date) select 1 as cohort_definition_id, person_id, start_date, end_date FROM final_cohort CO;

-- ---- statement 228 ----
delete from main.circe_cohorts_censor_stats where cohort_definition_id = 1;

-- ---- statement 229 ----
DELETE FROM strategy_ends;

-- ---- statement 230 ----
DROP TABLE strategy_ends;

-- ---- statement 231 ----
DELETE FROM cohort_rows;

-- ---- statement 232 ----
DROP TABLE cohort_rows;

-- ---- statement 233 ----
DELETE FROM final_cohort;

-- ---- statement 234 ----
DROP TABLE final_cohort;

-- ---- statement 235 ----
DELETE FROM inclusion_events;

-- ---- statement 236 ----
DROP TABLE inclusion_events;

-- ---- statement 237 ----
DELETE FROM qualified_events;

-- ---- statement 238 ----
DROP TABLE qualified_events;

-- ---- statement 239 ----
DELETE FROM included_events;

-- ---- statement 240 ----
DROP TABLE included_events;

-- ---- statement 241 ----
DELETE FROM Codesets;

-- ---- statement 242 ----
DROP TABLE Codesets;

-- ---- statement 243 ----
CREATE TEMP TABLE cohort_rows AS SELECT person_id, start_date, end_date FROM ( select F.person_id, F.start_date, F.end_date FROM ( select I.event_id, I.person_id, I.start_date, CE.end_date, row_number() over (partition by I.person_id, I.event_id order by CE.end_date) as ordinal from included_events I join ( select event_id, person_id, op_end_date as end_date from included_events ) CE on I.event_id = CE.event_id and I.person_id = CE.person_id and CE.end_date >= I.start_date ) F WHERE F.ordinal = 1 ) FE;

-- ---- statement 244 ----
DELETE FROM main.circe_cohorts where cohort_definition_id = 2;

-- ---- statement 245 ----
INSERT INTO main.circe_cohorts (cohort_definition_id, subject_id, cohort_start_date, cohort_end_date) select 2 as cohort_definition_id, person_id, start_date, end_date FROM final_cohort CO;

-- ---- statement 246 ----
delete from main.circe_cohorts_censor_stats where cohort_definition_id = 2;

-- ---- statement 247 ----
INSERT INTO Codesets (codeset_id, concept_id) SELECT 0 as codeset_id, c.concept_id FROM (select distinct I.concept_id FROM ( select concept_id from main.CONCEPT where (concept_id in (192671)) UNION select c.concept_id from main.CONCEPT c join main.CONCEPT_ANCESTOR ca on c.concept_id = ca.descendant_concept_id WHERE c.invalid_reason is null and (ca.ancestor_concept_id in (192671)) ) I ) C;

-- ---- statement 248 ----
CREATE TEMP TABLE qualified_events AS SELECT event_id, person_id, start_date, end_date, op_start_date, op_end_date, visit_occurrence_id FROM ( select pe.event_id, pe.person_id, pe.start_date, pe.end_date, pe.op_start_date, pe.op_end_date, row_number() over (partition by pe.person_id order by pe.start_date ASC) as ordinal, cast(pe.visit_occurrence_id as bigint) as visit_occurrence_id FROM ( select P.ordinal as event_id, P.person_id, P.start_date, P.end_date, op_start_date, op_end_date, cast(P.visit_occurrence_id as bigint) as visit_occurrence_id FROM ( select E.person_id, E.start_date, E.end_date, row_number() OVER (PARTITION BY E.person_id ORDER BY E.sort_date ASC, E.event_id) ordinal, OP.observation_period_start_date as op_start_date, OP.observation_period_end_date as op_end_date, cast(E.visit_occurrence_id as bigint) as visit_occurrence_id FROM ( SELECT C.person_id, C.condition_occurrence_id as event_id, C.start_date, C.end_date, C.visit_occurrence_id, C.start_date as sort_date FROM ( SELECT co.person_id,co.condition_occurrence_id,co.condition_concept_id,co.visit_occurrence_id,co.condition_start_date as start_date, COALESCE(co.condition_end_date, (co.condition_start_date + TO_DAYS(CAST(1 AS INTEGER)))) as end_date FROM main.CONDITION_OCCURRENCE co JOIN Codesets cs on (co.condition_concept_id = cs.concept_id and cs.codeset_id = 0) ) C ) E JOIN main.observation_period OP on E.person_id = OP.person_id and E.start_date >= OP.observation_period_start_date and E.start_date <= op.observation_period_end_date WHERE (OP.OBSERVATION_PERIOD_START_DATE + TO_DAYS(CAST(0 AS INTEGER))) <= E.START_DATE AND (E.START_DATE + TO_DAYS(CAST(0 AS INTEGER))) <= OP.OBSERVATION_PERIOD_END_DATE ) P WHERE P.ordinal = 1 ) pe ) QE;

-- ---- statement 249 ----
CREATE TEMP TABLE included_events AS SELECT event_id, person_id, start_date, end_date, op_start_date, op_end_date FROM ( SELECT event_id, person_id, start_date, end_date, op_start_date, op_end_date, row_number() over (partition by person_id order by start_date ASC) as ordinal from ( select Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date, SUM(coalesce(POWER(cast(2 as bigint), I.inclusion_rule_id), 0)) as inclusion_rule_mask from qualified_events Q LEFT JOIN inclusion_events I on I.person_id = Q.person_id and I.event_id = Q.event_id GROUP BY Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date ) MG ) Results WHERE Results.ordinal = 1;

-- ---- statement 250 ----
DELETE FROM main.circe_cohorts where cohort_definition_id = 3;

-- ---- statement 251 ----
INSERT INTO main.circe_cohorts (cohort_definition_id, subject_id, cohort_start_date, cohort_end_date) select 3 as cohort_definition_id, person_id, start_date, end_date FROM final_cohort CO;

-- ---- statement 252 ----
delete from main.circe_cohorts_censor_stats where cohort_definition_id = 3;

-- ---- statement 253 ----
DELETE FROM main.circe_cohorts where cohort_definition_id = 4;

-- ---- statement 254 ----
INSERT INTO main.circe_cohorts (cohort_definition_id, subject_id, cohort_start_date, cohort_end_date) select 4 as cohort_definition_id, person_id, start_date, end_date FROM final_cohort CO;

-- ---- statement 255 ----
delete from main.circe_cohorts_censor_stats where cohort_definition_id = 4;

-- ---- statement 256 ----
DELETE FROM main.circe_cohorts where cohort_definition_id = 5;

-- ---- statement 257 ----
INSERT INTO main.circe_cohorts (cohort_definition_id, subject_id, cohort_start_date, cohort_end_date) select 5 as cohort_definition_id, person_id, start_date, end_date FROM final_cohort CO;

-- ---- statement 258 ----
delete from main.circe_cohorts_censor_stats where cohort_definition_id = 5;

-- ---- statement 259 ----
SELECT * FROM circe_cohorts WHERE FALSE;

-- ---- statement 260 ----
SELECT *
FROM circe_cohorts q01
WHERE (0 = 1);

-- ---- statement 261 ----
SELECT * FROM circe_cohorts_inclusion_result WHERE FALSE;

-- ---- statement 262 ----
SELECT *
FROM circe_cohorts_inclusion_result q02
WHERE (0 = 1);

-- ---- statement 263 ----
SELECT *
FROM circe_cohorts_inclusion_result;

-- ---- statement 264 ----
SELECT COUNT(*) AS n
FROM (
  SELECT circe_cohorts.*
  FROM circe_cohorts
  WHERE (cohort_definition_id = 1)
) q01;

-- ---- statement 265 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT subject_id
  FROM circe_cohorts
  WHERE (cohort_definition_id = 1)
) q01;

-- ---- statement 266 ----
SELECT COUNT(*) AS n
FROM (
  SELECT circe_cohorts.*
  FROM circe_cohorts
  WHERE (cohort_definition_id = 2)
) q01;

-- ---- statement 267 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT subject_id
  FROM circe_cohorts
  WHERE (cohort_definition_id = 2)
) q01;

-- ---- statement 268 ----
SELECT COUNT(*) AS n
FROM (
  SELECT circe_cohorts.*
  FROM circe_cohorts
  WHERE (cohort_definition_id = 3)
) q01;

-- ---- statement 269 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT subject_id
  FROM circe_cohorts
  WHERE (cohort_definition_id = 3)
) q01;

-- ---- statement 270 ----
SELECT COUNT(*) AS n
FROM (
  SELECT circe_cohorts.*
  FROM circe_cohorts
  WHERE (cohort_definition_id = 4)
) q01;

-- ---- statement 271 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT subject_id
  FROM circe_cohorts
  WHERE (cohort_definition_id = 4)
) q01;

-- ---- statement 272 ----
SELECT COUNT(*) AS n
FROM (
  SELECT circe_cohorts.*
  FROM circe_cohorts
  WHERE (cohort_definition_id = 5)
) q01;

-- ---- statement 273 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT subject_id
  FROM circe_cohorts
  WHERE (cohort_definition_id = 5)
) q01;

-- ---- statement 274 ----
SELECT
  cohort_definition_id,
  COUNT(*) AS n_records,
  COUNT(DISTINCT row(subject_id)) AS n_subjects
FROM circe_cohorts
GROUP BY cohort_definition_id;

-- ---- statement 275 ----
SELECT * FROM circe_cohorts_attrition WHERE FALSE;

-- ---- statement 276 ----
CREATE  TABLE circe_cohorts_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_kjrtzgqvmw;

-- ---- statement 277 ----
SELECT *
FROM circe_cohorts_attrition q01
WHERE (0 = 1);

-- ---- statement 278 ----
SELECT *
FROM circe_cohorts_attrition;

-- ---- statement 279 ----
SELECT * FROM og_001_1787233460 WHERE FALSE;

-- ---- statement 280 ----
CREATE  TABLE og_001_1787233460 AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_ittnoloqsc;

-- ---- statement 281 ----
SELECT *
FROM og_001_1787233460 q01
WHERE (0 = 1);

-- ---- statement 282 ----
CREATE TABLE main.codeset_og_001_1787233460 AS SELECT DISTINCT q01.*
FROM (
  SELECT
    cohort_definition_id,
    codelist_name,
    codelist_type,
    LHS.concept_id AS concept_id
  FROM (
    SELECT DISTINCT q01.*
    FROM (
      SELECT
        cohort_definition_id,
        codelist_id,
        codelist_name,
        codelist_type,
        descendant_concept_id AS concept_id,
        is_excluded
      FROM (
        SELECT og_001_1787233460.*
        FROM og_001_1787233460
        WHERE (include_descendants = TRUE)
      ) LHS
      INNER JOIN concept_ancestor
        ON (LHS.concept_id = concept_ancestor.ancestor_concept_id)

      UNION ALL

      SELECT
        cohort_definition_id,
        codelist_id,
        codelist_name,
        codelist_type,
        concept_id,
        is_excluded
      FROM og_001_1787233460
    ) q01
    WHERE (is_excluded = FALSE)
  ) LHS
  INNER JOIN concept
    ON (LHS.concept_id = concept.concept_id)
) q01;

-- ---- statement 283 ----
SELECT * FROM codeset_og_001_1787233460 WHERE FALSE;

-- ---- statement 284 ----
SELECT *
FROM codeset_og_001_1787233460 q01
WHERE (0 = 1);

-- ---- statement 285 ----
DROP TABLE og_001_1787233460;

-- ---- statement 286 ----
SELECT * FROM circe_cohorts_set WHERE FALSE;

-- ---- statement 287 ----
CREATE  TABLE circe_cohorts_set AS SELECT #1,#2 FROM _duckdb_write_view_nocjzlurqd;

-- ---- statement 288 ----
SELECT *
FROM circe_cohorts_set q02
WHERE (0 = 1);

-- ---- statement 289 ----
DROP TABLE circe_cohorts_attrition;

-- ---- statement 290 ----
CREATE  TABLE circe_cohorts_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_bevdwuctek;

-- ---- statement 291 ----
SELECT *
FROM circe_cohorts_attrition q03
WHERE (0 = 1);

-- ---- statement 292 ----
SELECT cohort_definition_id, codelist_name, concept_id, codelist_type
FROM codeset_og_001_1787233460
LIMIT 1;

-- ---- statement 293 ----
CREATE TABLE main.og_002_1787233460 AS SELECT cohort_definition_id, codelist_name, concept_id, codelist_type
FROM codeset_og_001_1787233460;

-- ---- statement 294 ----
SELECT * FROM og_002_1787233460 WHERE FALSE;

-- ---- statement 295 ----
SELECT *
FROM og_002_1787233460 q01
WHERE (0 = 1);

-- ---- statement 296 ----
CREATE TABLE main.circe_cohorts_codelist AS SELECT *
FROM og_002_1787233460;

-- ---- statement 297 ----
SELECT * FROM circe_cohorts_codelist WHERE FALSE;

-- ---- statement 298 ----
SELECT *
FROM circe_cohorts_codelist q01
WHERE (0 = 1);

-- ---- statement 299 ----
DROP TABLE og_002_1787233460;

-- ---- statement 300 ----
SELECT circe_cohorts.*
FROM circe_cohorts
LIMIT 1;

-- ---- statement 301 ----
SELECT *
FROM circe_cohorts_set;

-- ---- statement 302 ----
SELECT *
FROM circe_cohorts_codelist;

-- ---- statement 303 ----
SELECT codelist_type
FROM circe_cohorts_codelist;

-- ---- statement 304 ----
SELECT DISTINCT cohort_definition_id
FROM circe_cohorts;

-- ---- statement 305 ----
SELECT DISTINCT cohort_definition_id
FROM circe_cohorts_set;

-- ---- statement 306 ----
SELECT DISTINCT cohort_definition_id
FROM circe_cohorts_attrition;

-- ---- statement 307 ----
SELECT DISTINCT cohort_definition_id
FROM circe_cohorts_codelist;

-- ---- statement 308 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN (cohort_end_date < cohort_start_date) THEN 1 WHEN NOT (cohort_end_date < cohort_start_date) THEN 0 END AS end_before_start
  FROM circe_cohorts
) q01
WHERE (end_before_start = 1);

-- ---- statement 309 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN (cohort_end_date >= next_cohort_start_date) THEN 1 WHEN NOT (cohort_end_date >= next_cohort_start_date) THEN 0 END AS overlap
  FROM (
    SELECT
      circe_cohorts.*,
      LEAD(cohort_start_date, 1, NULL) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date) AS next_cohort_start_date
    FROM circe_cohorts
  ) q01
) q01
WHERE (overlap = 1);

-- ---- statement 310 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN ((cohort_definition_id IS NULL) OR (subject_id IS NULL) OR (cohort_start_date IS NULL) OR (cohort_end_date IS NULL)) THEN 1 WHEN NOT ((cohort_definition_id IS NULL) OR (subject_id IS NULL) OR (cohort_start_date IS NULL) OR (cohort_end_date IS NULL)) THEN 0 END AS missing
  FROM circe_cohorts
) q01
WHERE (missing = 1);

-- ---- statement 311 ----
SELECT COUNT(*) AS n
FROM (
  SELECT circe_cohorts.*
  FROM circe_cohorts
  WHERE NOT EXISTS (
    SELECT 1 FROM (
    SELECT
      circe_cohorts.*,
      observation_period_start_date,
      observation_period_end_date
    FROM circe_cohorts
    INNER JOIN observation_period
      ON (circe_cohorts.subject_id = observation_period.person_id)
) RHS
    WHERE
      (circe_cohorts.cohort_definition_id = RHS.cohort_definition_id) AND
      (circe_cohorts.subject_id = RHS.subject_id) AND
      (circe_cohorts.cohort_start_date = RHS.cohort_start_date) AND
      (circe_cohorts.cohort_end_date = RHS.cohort_end_date) AND
      (RHS.cohort_start_date >= RHS.observation_period_start_date AND RHS.cohort_start_date <= RHS.observation_period_end_date AND RHS.cohort_end_date >= RHS.observation_period_start_date AND RHS.cohort_end_date <= RHS.observation_period_end_date)
  )
) q01;

-- ---- statement 312 ----
SELECT * FROM tmp1787233460_ WHERE FALSE;

-- ---- statement 313 ----
CREATE  TABLE tmp1787233460_ AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9 FROM _duckdb_write_view_ajzdoadndx;

-- ---- statement 314 ----
SELECT *
FROM tmp1787233460_ q01
WHERE (0 = 1);

-- ---- statement 315 ----
CREATE TEMPORARY TABLE 
dbplyr_pFTgpMnjbL AS
SELECT DISTINCT q01.*
FROM (
  SELECT
    cohort_definition_id,
    cohort_name,
    LHS.concept_id AS concept_id,
    domain_id,
    "limit",
    prior_observation,
    future_observation,
    "end"
  FROM (
    SELECT tmp1787233460_.*
    FROM tmp1787233460_
    WHERE (is_excluded = FALSE)
  ) LHS
  INNER JOIN concept
    ON (LHS.concept_id = concept.concept_id)
) q01;

-- ---- statement 316 ----
SELECT DISTINCT domain_id
FROM dbplyr_pFTgpMnjbL;

-- ---- statement 317 ----
CREATE TABLE main.single_cohort AS SELECT
  cohort_definition_id,
  subject_id,
  TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
  TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
FROM (
  SELECT
    cohort_definition_id,
    subject_id,
    MIN(cohort_start_date) AS cohort_start_date,
    MAX(cohort_end_date) AS cohort_end_date
  FROM (
    SELECT
      q01.*,
      SUM(new_group) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date, cohort_end_date ROWS UNBOUNDED PRECEDING) AS "groups"
    FROM (
      SELECT
        q01.*,
        CASE WHEN ((prev_end IS NULL)) THEN 0 WHEN NOT ((prev_end IS NULL)) THEN (CASE WHEN (cohort_start_date <= prev_end) THEN 0 WHEN NOT (cohort_start_date <= prev_end) THEN 1 END) END AS new_group
      FROM (
        SELECT
          q01.*,
          LAG(running_end, 1, NULL) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date, dur, cohort_end_date) AS prev_end
        FROM (
          SELECT
            q01.*,
            MAX(cohort_end_date) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date, cohort_end_date ROWS UNBOUNDED PRECEDING) AS running_end
          FROM (
            SELECT
              cohort_definition_id,
              subject_id,
              TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
              TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date,
              (CAST(datediff('day', cohort_start_date, cohort_end_date) AS INTEGER)) AS dur
            FROM (
              SELECT DISTINCT
                cohort_definition_id,
                subject_id,
                cohort_start_date,
                cohort_end_date
              FROM (
                SELECT
                  q01.*,
                  RANK() OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date) AS col01
                FROM (
                  SELECT
                    cohort_definition_id,
                    subject_id,
                    cohort_start_date,
                    CASE
WHEN (cohort_end_date > observation_period_end_date) THEN observation_period_end_date
ELSE cohort_end_date
END AS cohort_end_date
                  FROM (
                    SELECT
                      cohort_definition_id,
                      subject_id,
                      cohort_start_date,
                      observation_period_end_date AS cohort_end_date,
                      observation_period_start_date,
                      observation_period_end_date
                    FROM (
                      SELECT
                        LHS.*,
                        observation_period_start_date,
                        observation_period_end_date
                      FROM (
                        SELECT q01.*
                        FROM (
                          SELECT
                            cohort_definition_id,
                            person_id AS subject_id,
                            condition_start_date AS cohort_start_date,
                            COALESCE(condition_end_date, (condition_start_date + 1*INTERVAL'1 day')) AS cohort_end_date
                          FROM (
                            SELECT
                              condition_occurrence.*,
                              cohort_definition_id,
                              cohort_name,
                              domain_id,
                              "limit",
                              prior_observation,
                              future_observation,
                              "end"
                            FROM condition_occurrence
                            INNER JOIN dbplyr_pFTgpMnjbL
                              ON (condition_occurrence.condition_concept_id = dbplyr_pFTgpMnjbL.concept_id)
                          ) q01
                        ) q01
                        WHERE (cohort_start_date <= cohort_end_date)
                      ) LHS
                      INNER JOIN observation_period
                        ON (LHS.subject_id = observation_period.person_id)
                    ) q01
                    WHERE (observation_period_start_date <= cohort_start_date AND cohort_start_date <= observation_period_end_date)
                  ) q01
                ) q01
              ) q01
              WHERE (col01 <= 1)
            ) q01
          ) q01
        ) q01
      ) q01
    ) q01
  ) q01
  GROUP BY cohort_definition_id, subject_id, "groups"
) q01;

-- ---- statement 318 ----
SELECT * FROM single_cohort WHERE FALSE;

-- ---- statement 319 ----
SELECT *
FROM single_cohort q01
WHERE (0 = 1);

-- ---- statement 320 ----
SELECT
  cohort_definition_id,
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM single_cohort
GROUP BY cohort_definition_id;

-- ---- statement 321 ----
SELECT * FROM single_cohort_set WHERE FALSE;

-- ---- statement 322 ----
CREATE  TABLE single_cohort_set AS SELECT #1,#2,#3,#4,#5,#6 FROM _duckdb_write_view_mypevvxjfv;

-- ---- statement 323 ----
SELECT *
FROM single_cohort_set q01
WHERE (0 = 1);

-- ---- statement 324 ----
SELECT * FROM single_cohort_attrition WHERE FALSE;

-- ---- statement 325 ----
CREATE  TABLE single_cohort_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9,#10,#11,#12 FROM _duckdb_write_view_crizsiuqgh;

-- ---- statement 326 ----
SELECT *
FROM single_cohort_attrition q02
WHERE (0 = 1);

-- ---- statement 327 ----
SELECT * FROM single_cohort_codelist WHERE FALSE;

-- ---- statement 328 ----
CREATE  TABLE single_cohort_codelist AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_nkykhmnrsh;

-- ---- statement 329 ----
SELECT *
FROM single_cohort_codelist q03
WHERE (0 = 1);

-- ---- statement 330 ----
SELECT single_cohort.*
FROM single_cohort
LIMIT 1;

-- ---- statement 331 ----
SELECT *
FROM single_cohort_set;

-- ---- statement 332 ----
SELECT *
FROM single_cohort_attrition;

-- ---- statement 333 ----
SELECT *
FROM single_cohort_codelist;

-- ---- statement 334 ----
SELECT codelist_type
FROM single_cohort_codelist;

-- ---- statement 335 ----
SELECT DISTINCT cohort_definition_id
FROM single_cohort;

-- ---- statement 336 ----
SELECT DISTINCT cohort_definition_id
FROM single_cohort_set;

-- ---- statement 337 ----
SELECT DISTINCT cohort_definition_id
FROM single_cohort_attrition;

-- ---- statement 338 ----
SELECT DISTINCT cohort_definition_id
FROM single_cohort_codelist;

-- ---- statement 339 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN (cohort_end_date < cohort_start_date) THEN 1 WHEN NOT (cohort_end_date < cohort_start_date) THEN 0 END AS end_before_start
  FROM single_cohort
) q01
WHERE (end_before_start = 1);

-- ---- statement 340 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN (cohort_end_date >= next_cohort_start_date) THEN 1 WHEN NOT (cohort_end_date >= next_cohort_start_date) THEN 0 END AS overlap
  FROM (
    SELECT
      single_cohort.*,
      LEAD(cohort_start_date, 1, NULL) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date) AS next_cohort_start_date
    FROM single_cohort
  ) q01
) q01
WHERE (overlap = 1);

-- ---- statement 341 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN ((cohort_definition_id IS NULL) OR (subject_id IS NULL) OR (cohort_start_date IS NULL) OR (cohort_end_date IS NULL)) THEN 1 WHEN NOT ((cohort_definition_id IS NULL) OR (subject_id IS NULL) OR (cohort_start_date IS NULL) OR (cohort_end_date IS NULL)) THEN 0 END AS missing
  FROM single_cohort
) q01
WHERE (missing = 1);

-- ---- statement 342 ----
SELECT COUNT(*) AS n
FROM (
  SELECT single_cohort.*
  FROM single_cohort
  WHERE NOT EXISTS (
    SELECT 1 FROM (
    SELECT
      single_cohort.*,
      observation_period_start_date,
      observation_period_end_date
    FROM single_cohort
    INNER JOIN observation_period
      ON (single_cohort.subject_id = observation_period.person_id)
) RHS
    WHERE
      (single_cohort.cohort_definition_id = RHS.cohort_definition_id) AND
      (single_cohort.subject_id = RHS.subject_id) AND
      (single_cohort.cohort_start_date = RHS.cohort_start_date) AND
      (single_cohort.cohort_end_date = RHS.cohort_end_date) AND
      (RHS.cohort_start_date >= RHS.observation_period_start_date AND RHS.cohort_start_date <= RHS.observation_period_end_date AND RHS.cohort_end_date >= RHS.observation_period_start_date AND RHS.cohort_end_date <= RHS.observation_period_end_date)
  )
) q01;

-- ---- statement 343 ----
DROP TABLE tmp1787233460_;
