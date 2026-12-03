-- PatientProfiles runtime SQL (1089 unique statements captured from a duckdb Eunomia CDM via capture_runtime_sql.R; duckdb dialect)

-- ---- statement 1 ----
SELECT condition_start_date
FROM condition_occurrence
LIMIT 1;

-- ---- statement 2 ----
SELECT table_name FROM information_schema.tables WHERE table_schema = 'main';

-- ---- statement 3 ----
CREATE TABLE main.og_001_1787232976 AS SELECT DISTINCT person_id, condition_start_date
FROM condition_occurrence;

-- ---- statement 4 ----
SELECT * FROM og_001_1787232976 WHERE FALSE;

-- ---- statement 5 ----
SELECT *
FROM og_001_1787232976 q01
WHERE (0 = 1);

-- ---- statement 6 ----
CREATE TABLE main.nymgw_temp_table AS SELECT
  person_id,
  condition_start_date,
  TRY_CAST(DATEDIFF('day', start_date, condition_start_date) AS INTEGER) AS prior_observation,
  TRY_CAST(DATEDIFF('day', condition_start_date, end_date) AS INTEGER) AS future_observation
FROM (
  SELECT
    og_001_1787232976.*,
    observation_period_start_date AS start_date,
    observation_period_end_date AS end_date
  FROM og_001_1787232976
  INNER JOIN observation_period
    ON (og_001_1787232976.person_id = observation_period.person_id)
) q01
WHERE (start_date <= condition_start_date AND end_date >= condition_start_date);

-- ---- statement 7 ----
SELECT * FROM nymgw_temp_table WHERE FALSE;

-- ---- statement 8 ----
SELECT *
FROM nymgw_temp_table q01
WHERE (0 = 1);

-- ---- statement 9 ----
DROP TABLE og_001_1787232976;

-- ---- statement 10 ----
CREATE TABLE main.og_001_1787232976 AS SELECT *
FROM nymgw_temp_table;

-- ---- statement 11 ----
DROP TABLE nymgw_temp_table;

-- ---- statement 12 ----
SELECT * FROM og_002_1787232976 WHERE FALSE;

-- ---- statement 13 ----
CREATE TEMPORARY TABLE 
og_002_1787232976 AS
SELECT
  condition_occurrence_id,
  person_id,
  condition_concept_id,
  condition_start_date,
  condition_start_datetime,
  condition_end_date,
  condition_end_datetime,
  condition_type_concept_id,
  condition_status_concept_id,
  stop_reason,
  provider_id,
  visit_occurrence_id,
  visit_detail_id,
  condition_source_value,
  condition_source_concept_id,
  condition_status_source_value,
  TRY_CAST(FLOOR(((((DATE_PART('year', condition_start_date) * 10000.0) + DATE_PART('month', condition_start_date) * 100.0) + DATE_PART('day', condition_start_date)) - (((DATE_PART('year', id_thm) * 10000.0) + DATE_PART('month', id_thm) * 100.0) + DATE_PART('day', id_thm))) / 10000.0) AS INTEGER) AS age,
  sex,
  prior_observation,
  future_observation
FROM (
  SELECT
    condition_occurrence.*,
    prior_observation,
    future_observation,
    sex,
    id_thm
  FROM condition_occurrence
  LEFT JOIN og_001_1787232976
    ON (
      condition_occurrence.person_id = og_001_1787232976.person_id AND
      condition_occurrence.condition_start_date = og_001_1787232976.condition_start_date
    )
  LEFT JOIN (
    SELECT
      person_id,
      CASE
WHEN (gender_concept_id = 8507.0) THEN 'Male'
WHEN (gender_concept_id = 8532.0) THEN 'Female'
ELSE 'None'
END AS sex,
      CASE WHEN ((year_of_birth IS NULL)) THEN (TRY_CAST(NULL AS DATE)) WHEN NOT ((year_of_birth IS NULL)) THEN (TRY_CAST(CONCAT_WS('', TRY_CAST(TRY_CAST(year_of_birth AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((month_of_birth IS NULL)) THEN 1 WHEN NOT ((month_of_birth IS NULL)) THEN month_of_birth END AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((day_of_birth IS NULL)) THEN 1 WHEN NOT ((day_of_birth IS NULL)) THEN day_of_birth END AS INTEGER) AS TEXT)) AS DATE)) END AS id_thm
    FROM person
  ) "...3"
    ON (condition_occurrence.person_id = "...3".person_id)
) q01;

-- ---- statement 14 ----
SELECT og_002_1787232976.*
FROM og_002_1787232976
LIMIT 10;

-- ---- statement 15 ----
SELECT drug_exposure_start_date
FROM drug_exposure
LIMIT 1;

-- ---- statement 16 ----
SELECT * FROM og_003_1787232976 WHERE FALSE;

-- ---- statement 17 ----
CREATE TEMPORARY TABLE 
og_003_1787232976 AS
SELECT
  drug_exposure_id,
  person_id,
  drug_concept_id,
  drug_exposure_start_date,
  drug_exposure_start_datetime,
  drug_exposure_end_date,
  drug_exposure_end_datetime,
  verbatim_end_date,
  drug_type_concept_id,
  stop_reason,
  refills,
  quantity,
  days_supply,
  sig,
  route_concept_id,
  lot_number,
  provider_id,
  visit_occurrence_id,
  visit_detail_id,
  drug_source_value,
  drug_source_concept_id,
  route_source_value,
  dose_unit_source_value,
  TRY_CAST(FLOOR(((((DATE_PART('year', drug_exposure_start_date) * 10000.0) + DATE_PART('month', drug_exposure_start_date) * 100.0) + DATE_PART('day', drug_exposure_start_date)) - (((DATE_PART('year', id_mmq) * 10000.0) + DATE_PART('month', id_mmq) * 100.0) + DATE_PART('day', id_mmq))) / 10000.0) AS INTEGER) AS age
FROM (
  SELECT drug_exposure.*, id_mmq
  FROM drug_exposure
  LEFT JOIN (
    SELECT
      person_id,
      CASE WHEN ((year_of_birth IS NULL)) THEN (TRY_CAST(NULL AS DATE)) WHEN NOT ((year_of_birth IS NULL)) THEN (TRY_CAST(CONCAT_WS('', TRY_CAST(TRY_CAST(year_of_birth AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((month_of_birth IS NULL)) THEN 1 WHEN NOT ((month_of_birth IS NULL)) THEN month_of_birth END AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((day_of_birth IS NULL)) THEN 1 WHEN NOT ((day_of_birth IS NULL)) THEN day_of_birth END AS INTEGER) AS TEXT)) AS DATE)) END AS id_mmq
    FROM person
  ) RHS
    ON (drug_exposure.person_id = RHS.person_id)
) q01;

-- ---- statement 18 ----
SELECT * FROM og_004_1787232976 WHERE FALSE;

-- ---- statement 19 ----
CREATE TEMPORARY TABLE 
og_004_1787232976 AS
SELECT og_003_1787232976.*, sex
FROM og_003_1787232976
LEFT JOIN (
  SELECT
    person_id,
    CASE
WHEN (gender_concept_id = 8507.0) THEN 'Male'
WHEN (gender_concept_id = 8532.0) THEN 'Female'
ELSE 'None'
END AS sex
  FROM person
) RHS
  ON (og_003_1787232976.person_id = RHS.person_id);

-- ---- statement 20 ----
SELECT drug_exposure_start_date
FROM og_004_1787232976
LIMIT 1;

-- ---- statement 21 ----
CREATE TABLE main.og_005_1787232976 AS SELECT DISTINCT person_id, drug_exposure_start_date
FROM og_004_1787232976;

-- ---- statement 22 ----
SELECT * FROM og_005_1787232976 WHERE FALSE;

-- ---- statement 23 ----
SELECT *
FROM og_005_1787232976 q01
WHERE (0 = 1);

-- ---- statement 24 ----
CREATE TABLE main.pmusb_temp_table AS SELECT
  person_id,
  drug_exposure_start_date,
  TRY_CAST(DATEDIFF('day', start_date, drug_exposure_start_date) AS INTEGER) AS prior_observation
FROM (
  SELECT
    og_005_1787232976.*,
    observation_period_start_date AS start_date,
    observation_period_end_date AS end_date
  FROM og_005_1787232976
  INNER JOIN observation_period
    ON (og_005_1787232976.person_id = observation_period.person_id)
) q01
WHERE (start_date <= drug_exposure_start_date AND end_date >= drug_exposure_start_date);

-- ---- statement 25 ----
SELECT * FROM pmusb_temp_table WHERE FALSE;

-- ---- statement 26 ----
SELECT *
FROM pmusb_temp_table q01
WHERE (0 = 1);

-- ---- statement 27 ----
DROP TABLE og_005_1787232976;

-- ---- statement 28 ----
CREATE TABLE main.og_005_1787232976 AS SELECT *
FROM pmusb_temp_table;

-- ---- statement 29 ----
DROP TABLE pmusb_temp_table;

-- ---- statement 30 ----
SELECT * FROM og_006_1787232976 WHERE FALSE;

-- ---- statement 31 ----
CREATE TEMPORARY TABLE 
og_006_1787232976 AS
SELECT og_004_1787232976.*, prior_observation
FROM og_004_1787232976
LEFT JOIN og_005_1787232976
  ON (
    og_004_1787232976.person_id = og_005_1787232976.person_id AND
    og_004_1787232976.drug_exposure_start_date = og_005_1787232976.drug_exposure_start_date
  );

-- ---- statement 32 ----
SELECT og_006_1787232976.*
FROM og_006_1787232976
LIMIT 10;

-- ---- statement 33 ----
SELECT measurement_date
FROM measurement
LIMIT 1;

-- ---- statement 34 ----
CREATE TABLE main.og_007_1787232976 AS SELECT
  q01.*,
  DATEDIFF('day', measurement_date, id_zh) AS id_rc,
  DATEDIFF('day', measurement_date, id_dj) AS id_be
FROM (
  SELECT
    LHS.*,
    observation_period_start_date AS id_zh,
    observation_period_end_date AS id_dj
  FROM (
    SELECT DISTINCT person_id, measurement_date
    FROM measurement
  ) LHS
  INNER JOIN observation_period
    ON (LHS.person_id = observation_period.person_id)
) q01
WHERE (measurement_date <= id_dj AND measurement_date >= id_zh);

-- ---- statement 35 ----
SELECT * FROM og_007_1787232976 WHERE FALSE;

-- ---- statement 36 ----
SELECT *
FROM og_007_1787232976 q01
WHERE (0 = 1);

-- ---- statement 37 ----
SELECT * FROM og_008_1787232976 WHERE FALSE;

-- ---- statement 38 ----
CREATE TEMPORARY TABLE 
og_008_1787232976 AS
SELECT
  measurement_id,
  person_id,
  measurement_concept_id,
  measurement_date,
  measurement_datetime,
  measurement_time,
  measurement_type_concept_id,
  operator_concept_id,
  value_as_number,
  value_as_concept_id,
  unit_concept_id,
  range_low,
  range_high,
  provider_id,
  visit_occurrence_id,
  visit_detail_id,
  measurement_source_value,
  measurement_source_concept_id,
  unit_source_value,
  value_source_value,
  COALESCE(TRY_CAST(in_observation AS INTEGER), 0) AS in_observation
FROM (
  SELECT measurement.*, in_observation
  FROM measurement
  LEFT JOIN (
    SELECT person_id, measurement_date, 1.0 AS in_observation
    FROM og_007_1787232976
  ) RHS
    ON (
      measurement.person_id = RHS.person_id AND
      measurement.measurement_date = RHS.measurement_date
    )
) q01;

-- ---- statement 39 ----
DROP TABLE og_007_1787232976;

-- ---- statement 40 ----
SELECT og_008_1787232976.*
FROM og_008_1787232976
LIMIT 10;

-- ---- statement 41 ----
SELECT *
FROM study_cohorts_set;

-- ---- statement 42 ----
SELECT cohort_definition_id
FROM study_cohorts
LIMIT 1;

-- ---- statement 43 ----
SELECT * FROM tmp_001_og_010_1787232976 WHERE FALSE;

-- ---- statement 44 ----
CREATE  TABLE tmp_001_og_010_1787232976 AS SELECT #1,#2 FROM _duckdb_write_view_tyinoffeyj;

-- ---- statement 45 ----
SELECT *
FROM tmp_001_og_010_1787232976 q01
WHERE (0 = 1);

-- ---- statement 46 ----
CREATE TABLE main.tmp_001_og_011_1787232976 AS SELECT
  LHS.*,
  observation_period_start_date AS id_tul,
  observation_period_end_date AS id_ity
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM study_cohorts
) LHS
INNER JOIN observation_period
  ON (LHS.subject_id = observation_period.person_id);

-- ---- statement 47 ----
SELECT * FROM tmp_001_og_011_1787232976 WHERE FALSE;

-- ---- statement 48 ----
SELECT *
FROM tmp_001_og_011_1787232976 q01
WHERE (0 = 1);

-- ---- statement 49 ----
CREATE TABLE main.tmp_001_og_012_1787232976 AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_tul) AS INTEGER) AS id_tul,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_ity) AS INTEGER) AS id_ity
FROM tmp_001_og_011_1787232976
WHERE (cohort_start_date >= id_tul AND cohort_start_date <= id_ity);

-- ---- statement 50 ----
SELECT * FROM tmp_001_og_012_1787232976 WHERE FALSE;

-- ---- statement 51 ----
SELECT *
FROM tmp_001_og_012_1787232976 q01
WHERE (0 = 1);

-- ---- statement 52 ----
CREATE TABLE main.tmp_001_og_013_1787232977 AS SELECT
  subject_id,
  index_date,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date AS index_date
        FROM study_cohorts
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      subject_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      id_name
    FROM (
      SELECT
        subject_id,
        cohort_start_date AS start_date,
        cohort_end_date AS end_date,
        id_name
      FROM study_cohorts
      INNER JOIN tmp_001_og_010_1787232976
        ON (study_cohorts.cohort_definition_id = tmp_001_og_010_1787232976.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 53 ----
SELECT * FROM tmp_001_og_013_1787232977 WHERE FALSE;

-- ---- statement 54 ----
SELECT *
FROM tmp_001_og_013_1787232977 q01
WHERE (0 = 1);

-- ---- statement 55 ----
CREATE TABLE main.tmp_001_og_014_1787232977 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_001_og_013_1787232977
WHERE ("end" >= -365.0 AND "start" <= 365.0);

-- ---- statement 56 ----
SELECT * FROM tmp_001_og_014_1787232977 WHERE FALSE;

-- ---- statement 57 ----
SELECT *
FROM tmp_001_og_014_1787232977 q01
WHERE (0 = 1);

-- ---- statement 58 ----
CREATE TABLE main.tmp_001_og_015_1787232977 AS SELECT q01.*, 'm365_to_365' AS window_name
FROM (
  SELECT q01.*, 1.0 AS flag
  FROM (
    SELECT DISTINCT subject_id, index_date, id_name
    FROM tmp_001_og_014_1787232977
  ) q01
) q01;

-- ---- statement 59 ----
SELECT * FROM tmp_001_og_015_1787232977 WHERE FALSE;

-- ---- statement 60 ----
SELECT *
FROM tmp_001_og_015_1787232977 q01
WHERE (0 = 1);

-- ---- statement 61 ----
SELECT DISTINCT id_name, window_name
FROM tmp_001_og_015_1787232977;

-- ---- statement 62 ----
CREATE TABLE main.tmp_001_og_016_1787232977 AS SELECT
  subject_id,
  index_date AS cohort_start_date,
  MAX(CASE WHEN (id_name = 'amoxicillin' AND window_name = 'm365_to_365') THEN flag WHEN NOT (id_name = 'amoxicillin' AND window_name = 'm365_to_365') THEN 0.0 END) AS amoxicillin_m365_to_365,
  MAX(CASE WHEN (id_name = 'gibleed' AND window_name = 'm365_to_365') THEN flag WHEN NOT (id_name = 'gibleed' AND window_name = 'm365_to_365') THEN 0.0 END) AS gibleed_m365_to_365,
  MAX(CASE WHEN (id_name = 'acetaminophen' AND window_name = 'm365_to_365') THEN flag WHEN NOT (id_name = 'acetaminophen' AND window_name = 'm365_to_365') THEN 0.0 END) AS acetaminophen_m365_to_365,
  MAX(CASE WHEN (id_name = 'sinusitis' AND window_name = 'm365_to_365') THEN flag WHEN NOT (id_name = 'sinusitis' AND window_name = 'm365_to_365') THEN 0.0 END) AS sinusitis_m365_to_365
FROM tmp_001_og_015_1787232977
GROUP BY subject_id, index_date;

-- ---- statement 63 ----
SELECT * FROM tmp_001_og_016_1787232977 WHERE FALSE;

-- ---- statement 64 ----
SELECT *
FROM tmp_001_og_016_1787232977 q01
WHERE (0 = 1);

-- ---- statement 65 ----
CREATE TABLE main.tmp_001_og_017_1787232977 AS SELECT
  study_cohorts.*,
  amoxicillin_m365_to_365,
  gibleed_m365_to_365,
  acetaminophen_m365_to_365,
  sinusitis_m365_to_365
FROM study_cohorts
LEFT JOIN tmp_001_og_016_1787232977
  ON (
    study_cohorts.subject_id = tmp_001_og_016_1787232977.subject_id AND
    study_cohorts.cohort_start_date = tmp_001_og_016_1787232977.cohort_start_date
  );

-- ---- statement 66 ----
SELECT * FROM tmp_001_og_017_1787232977 WHERE FALSE;

-- ---- statement 67 ----
SELECT *
FROM tmp_001_og_017_1787232977 q01
WHERE (0 = 1);

-- ---- statement 68 ----
CREATE TABLE main.tmp_001_og_018_1787232977 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE WHEN ((amoxicillin_m365_to_365 IS NULL)) THEN 0.0 WHEN NOT ((amoxicillin_m365_to_365 IS NULL)) THEN amoxicillin_m365_to_365 END AS amoxicillin_m365_to_365,
  CASE WHEN ((gibleed_m365_to_365 IS NULL)) THEN 0.0 WHEN NOT ((gibleed_m365_to_365 IS NULL)) THEN gibleed_m365_to_365 END AS gibleed_m365_to_365,
  CASE WHEN ((acetaminophen_m365_to_365 IS NULL)) THEN 0.0 WHEN NOT ((acetaminophen_m365_to_365 IS NULL)) THEN acetaminophen_m365_to_365 END AS acetaminophen_m365_to_365,
  CASE WHEN ((sinusitis_m365_to_365 IS NULL)) THEN 0.0 WHEN NOT ((sinusitis_m365_to_365 IS NULL)) THEN sinusitis_m365_to_365 END AS sinusitis_m365_to_365
FROM tmp_001_og_017_1787232977;

-- ---- statement 69 ----
SELECT * FROM tmp_001_og_018_1787232977 WHERE FALSE;

-- ---- statement 70 ----
SELECT *
FROM tmp_001_og_018_1787232977 q01
WHERE (0 = 1);

-- ---- statement 71 ----
SELECT * FROM og_009_1787232976 WHERE FALSE;

-- ---- statement 72 ----
CREATE TEMPORARY TABLE 
og_009_1787232976 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE WHEN (id_tul <= 365.0 AND id_ity >= -365.0) THEN amoxicillin_m365_to_365 WHEN NOT (id_tul <= 365.0 AND id_ity >= -365.0) THEN NULL END AS amoxicillin_m365_to_365,
  CASE WHEN (id_tul <= 365.0 AND id_ity >= -365.0) THEN gibleed_m365_to_365 WHEN NOT (id_tul <= 365.0 AND id_ity >= -365.0) THEN NULL END AS gibleed_m365_to_365,
  CASE WHEN (id_tul <= 365.0 AND id_ity >= -365.0) THEN acetaminophen_m365_to_365 WHEN NOT (id_tul <= 365.0 AND id_ity >= -365.0) THEN NULL END AS acetaminophen_m365_to_365,
  CASE WHEN (id_tul <= 365.0 AND id_ity >= -365.0) THEN sinusitis_m365_to_365 WHEN NOT (id_tul <= 365.0 AND id_ity >= -365.0) THEN NULL END AS sinusitis_m365_to_365
FROM (
  SELECT tmp_001_og_018_1787232977.*, id_tul, id_ity
  FROM tmp_001_og_018_1787232977
  LEFT JOIN tmp_001_og_012_1787232976
    ON (
      tmp_001_og_018_1787232977.subject_id = tmp_001_og_012_1787232976.subject_id AND
      tmp_001_og_018_1787232977.cohort_start_date = tmp_001_og_012_1787232976.cohort_start_date
    )
) q01;

-- ---- statement 73 ----
DROP TABLE tmp_001_og_010_1787232976;

-- ---- statement 74 ----
DROP TABLE tmp_001_og_011_1787232976;

-- ---- statement 75 ----
DROP TABLE tmp_001_og_012_1787232976;

-- ---- statement 76 ----
DROP TABLE tmp_001_og_013_1787232977;

-- ---- statement 77 ----
DROP TABLE tmp_001_og_014_1787232977;

-- ---- statement 78 ----
DROP TABLE tmp_001_og_015_1787232977;

-- ---- statement 79 ----
DROP TABLE tmp_001_og_016_1787232977;

-- ---- statement 80 ----
DROP TABLE tmp_001_og_017_1787232977;

-- ---- statement 81 ----
DROP TABLE tmp_001_og_018_1787232977;

-- ---- statement 82 ----
SELECT og_009_1787232976.*
FROM og_009_1787232976
LIMIT 10;

-- ---- statement 83 ----
SELECT *
FROM study_cohorts_attrition;

-- ---- statement 84 ----
SELECT *
FROM study_cohorts_codelist;

-- ---- statement 85 ----
CREATE TABLE main.tmp_002_og_020_1787232977 AS SELECT
  LHS.*,
  observation_period_start_date AS id_vdz,
  observation_period_end_date AS id_rwr
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM study_cohorts
) LHS
INNER JOIN observation_period
  ON (LHS.subject_id = observation_period.person_id);

-- ---- statement 86 ----
SELECT * FROM tmp_002_og_020_1787232977 WHERE FALSE;

-- ---- statement 87 ----
SELECT *
FROM tmp_002_og_020_1787232977 q01
WHERE (0 = 1);

-- ---- statement 88 ----
CREATE TABLE main.tmp_002_og_021_1787232977 AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_vdz) AS INTEGER) AS id_vdz,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_rwr) AS INTEGER) AS id_rwr
FROM tmp_002_og_020_1787232977
WHERE (cohort_start_date >= id_vdz AND cohort_start_date <= id_rwr);

-- ---- statement 89 ----
SELECT * FROM tmp_002_og_021_1787232977 WHERE FALSE;

-- ---- statement 90 ----
SELECT *
FROM tmp_002_og_021_1787232977 q01
WHERE (0 = 1);

-- ---- statement 91 ----
CREATE TABLE main.tmp_002_og_022_1787232977 AS SELECT
  subject_id,
  index_date,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date AS index_date
        FROM study_cohorts
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      subject_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      id_name
    FROM (
      SELECT
        person_id AS subject_id,
        visit_start_date AS start_date,
        visit_end_date AS end_date,
        'all' AS id_name
      FROM visit_occurrence
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 92 ----
SELECT * FROM tmp_002_og_022_1787232977 WHERE FALSE;

-- ---- statement 93 ----
SELECT *
FROM tmp_002_og_022_1787232977 q01
WHERE (0 = 1);

-- ---- statement 94 ----
CREATE TABLE main.tmp_002_og_023_1787232977 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_002_og_022_1787232977
WHERE ("end" >= -365.0 AND "start" <= 0.0);

-- ---- statement 95 ----
SELECT * FROM tmp_002_og_023_1787232977 WHERE FALSE;

-- ---- statement 96 ----
SELECT *
FROM tmp_002_og_023_1787232977 q01
WHERE (0 = 1);

-- ---- statement 97 ----
CREATE TABLE main.tmp_002_og_024_1787232977 AS SELECT q01.*, 'm365_to_0' AS window_name
FROM (
  SELECT subject_id, index_date, id_name, TRY_CAST(COUNT(*) AS DOUBLE) AS count
  FROM tmp_002_og_023_1787232977
  GROUP BY subject_id, index_date, id_name
) q01;

-- ---- statement 98 ----
SELECT * FROM tmp_002_og_024_1787232977 WHERE FALSE;

-- ---- statement 99 ----
SELECT *
FROM tmp_002_og_024_1787232977 q01
WHERE (0 = 1);

-- ---- statement 100 ----
SELECT DISTINCT id_name, window_name
FROM tmp_002_og_024_1787232977;

-- ---- statement 101 ----
CREATE TABLE main.tmp_002_og_025_1787232977 AS SELECT
  subject_id,
  index_date AS cohort_start_date,
  MAX(CASE WHEN (id_name = 'all' AND window_name = 'm365_to_0') THEN count WHEN NOT (id_name = 'all' AND window_name = 'm365_to_0') THEN 0.0 END) AS visit_occurrence_m365_to_0
FROM tmp_002_og_024_1787232977
GROUP BY subject_id, index_date;

-- ---- statement 102 ----
SELECT * FROM tmp_002_og_025_1787232977 WHERE FALSE;

-- ---- statement 103 ----
SELECT *
FROM tmp_002_og_025_1787232977 q01
WHERE (0 = 1);

-- ---- statement 104 ----
CREATE TABLE main.tmp_002_og_026_1787232977 AS SELECT study_cohorts.*, visit_occurrence_m365_to_0
FROM study_cohorts
LEFT JOIN tmp_002_og_025_1787232977
  ON (
    study_cohorts.subject_id = tmp_002_og_025_1787232977.subject_id AND
    study_cohorts.cohort_start_date = tmp_002_og_025_1787232977.cohort_start_date
  );

-- ---- statement 105 ----
SELECT * FROM tmp_002_og_026_1787232977 WHERE FALSE;

-- ---- statement 106 ----
SELECT *
FROM tmp_002_og_026_1787232977 q01
WHERE (0 = 1);

-- ---- statement 107 ----
CREATE TABLE main.tmp_002_og_027_1787232977 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE WHEN ((visit_occurrence_m365_to_0 IS NULL)) THEN 0.0 WHEN NOT ((visit_occurrence_m365_to_0 IS NULL)) THEN visit_occurrence_m365_to_0 END AS visit_occurrence_m365_to_0
FROM tmp_002_og_026_1787232977;

-- ---- statement 108 ----
SELECT * FROM tmp_002_og_027_1787232977 WHERE FALSE;

-- ---- statement 109 ----
SELECT *
FROM tmp_002_og_027_1787232977 q01
WHERE (0 = 1);

-- ---- statement 110 ----
SELECT * FROM og_019_1787232977 WHERE FALSE;

-- ---- statement 111 ----
CREATE TEMPORARY TABLE 
og_019_1787232977 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE WHEN (id_vdz <= 0.0 AND id_rwr >= -365.0) THEN visit_occurrence_m365_to_0 WHEN NOT (id_vdz <= 0.0 AND id_rwr >= -365.0) THEN NULL END AS visit_occurrence_m365_to_0
FROM (
  SELECT tmp_002_og_027_1787232977.*, id_vdz, id_rwr
  FROM tmp_002_og_027_1787232977
  LEFT JOIN tmp_002_og_021_1787232977
    ON (
      tmp_002_og_027_1787232977.subject_id = tmp_002_og_021_1787232977.subject_id AND
      tmp_002_og_027_1787232977.cohort_start_date = tmp_002_og_021_1787232977.cohort_start_date
    )
) q01;

-- ---- statement 112 ----
DROP TABLE tmp_002_og_020_1787232977;

-- ---- statement 113 ----
DROP TABLE tmp_002_og_021_1787232977;

-- ---- statement 114 ----
DROP TABLE tmp_002_og_022_1787232977;

-- ---- statement 115 ----
DROP TABLE tmp_002_og_023_1787232977;

-- ---- statement 116 ----
DROP TABLE tmp_002_og_024_1787232977;

-- ---- statement 117 ----
DROP TABLE tmp_002_og_025_1787232977;

-- ---- statement 118 ----
DROP TABLE tmp_002_og_026_1787232977;

-- ---- statement 119 ----
DROP TABLE tmp_002_og_027_1787232977;

-- ---- statement 120 ----
SELECT og_019_1787232977.*
FROM og_019_1787232977
LIMIT 10;

-- ---- statement 121 ----
SELECT DISTINCT concept_id
FROM concept
WHERE (concept_id IN (192671));

-- ---- statement 122 ----
SELECT * FROM tmp_001_og_002_1787233321 WHERE FALSE;

-- ---- statement 123 ----
CREATE  TABLE tmp_001_og_002_1787233321 AS SELECT #1,#2 FROM _duckdb_write_view_wrigvaiish;

-- ---- statement 124 ----
SELECT *
FROM tmp_001_og_002_1787233321 q01
WHERE (0 = 1);

-- ---- statement 125 ----
SELECT * FROM og_003_1787233321 WHERE FALSE;

-- ---- statement 126 ----
CREATE TEMPORARY TABLE 
og_003_1787233321 AS
SELECT tmp_001_og_002_1787233321.*, domain_id
FROM tmp_001_og_002_1787233321
LEFT JOIN (
  SELECT concept_id, LOWER(domain_id) AS domain_id
  FROM concept
) RHS
  ON (tmp_001_og_002_1787233321.concept_id = RHS.concept_id);

-- ---- statement 127 ----
SELECT domain_id, COUNT(*) AS n
FROM og_003_1787233321
GROUP BY domain_id;

-- ---- statement 128 ----
SELECT DISTINCT domain_id
FROM og_003_1787233321
WHERE (domain_id IN ('device', 'specimen', 'measurement', 'drug', 'condition', 'observation', 'procedure', 'episode', 'visit'));

-- ---- statement 129 ----
SELECT * FROM og_004_1787233321 WHERE FALSE;

-- ---- statement 130 ----
CREATE TEMPORARY TABLE 
og_004_1787233321 AS
SELECT og_003_1787233321.*
FROM og_003_1787233321
WHERE
  (domain_id IN ('device', 'specimen', 'measurement', 'drug', 'condition', 'observation', 'procedure', 'episode', 'visit')) AND
  (domain_id IN ('condition'));

-- ---- statement 131 ----
SELECT DISTINCT domain_id
FROM og_004_1787233321;

-- ---- statement 132 ----
DROP TABLE tmp_001_og_002_1787233321;

-- ---- statement 133 ----
CREATE TABLE main.tmp_001_og_002_1787233321 AS SELECT
  condition_start_date AS event_start_date,
  condition_end_date AS event_end_date,
  condition_concept_id AS concept_id,
  person_id,
  concept_set_id
FROM condition_occurrence
INNER JOIN og_004_1787233321
  ON (condition_occurrence.condition_concept_id = og_004_1787233321.concept_id);

-- ---- statement 134 ----
SELECT concept_set_id
FROM tmp_001_og_002_1787233321
LIMIT 1;

-- ---- statement 135 ----
SELECT * FROM tmp_002_og_006_1787233321 WHERE FALSE;

-- ---- statement 136 ----
CREATE  TABLE tmp_002_og_006_1787233321 AS SELECT #1,#2 FROM _duckdb_write_view_dzcciijdjn;

-- ---- statement 137 ----
SELECT *
FROM tmp_002_og_006_1787233321 q01
WHERE (0 = 1);

-- ---- statement 138 ----
CREATE TABLE main.tmp_002_og_007_1787233321 AS SELECT
  LHS.*,
  observation_period_start_date AS id_kss,
  observation_period_end_date AS id_ign
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM study_cohorts
) LHS
INNER JOIN observation_period
  ON (LHS.subject_id = observation_period.person_id);

-- ---- statement 139 ----
SELECT * FROM tmp_002_og_007_1787233321 WHERE FALSE;

-- ---- statement 140 ----
SELECT *
FROM tmp_002_og_007_1787233321 q01
WHERE (0 = 1);

-- ---- statement 141 ----
CREATE TABLE main.tmp_002_og_008_1787233321 AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_kss) AS INTEGER) AS id_kss,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_ign) AS INTEGER) AS id_ign
FROM tmp_002_og_007_1787233321
WHERE (cohort_start_date >= id_kss AND cohort_start_date <= id_ign);

-- ---- statement 142 ----
SELECT * FROM tmp_002_og_008_1787233321 WHERE FALSE;

-- ---- statement 143 ----
SELECT *
FROM tmp_002_og_008_1787233321 q01
WHERE (0 = 1);

-- ---- statement 144 ----
CREATE TABLE main.tmp_002_og_009_1787233321 AS SELECT
  subject_id,
  index_date,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date AS index_date
        FROM study_cohorts
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      subject_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      id_name
    FROM (
      SELECT
        person_id AS subject_id,
        event_start_date AS start_date,
        event_end_date AS end_date,
        id_name
      FROM tmp_001_og_002_1787233321
      INNER JOIN tmp_002_og_006_1787233321
        ON (tmp_001_og_002_1787233321.concept_set_id = tmp_002_og_006_1787233321.concept_set_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 145 ----
SELECT * FROM tmp_002_og_009_1787233321 WHERE FALSE;

-- ---- statement 146 ----
SELECT *
FROM tmp_002_og_009_1787233321 q01
WHERE (0 = 1);

-- ---- statement 147 ----
CREATE TABLE main.tmp_002_og_010_1787233321 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_002_og_009_1787233321
WHERE ("end" >= -365.0 AND "start" <= 365.0);

-- ---- statement 148 ----
SELECT * FROM tmp_002_og_010_1787233321 WHERE FALSE;

-- ---- statement 149 ----
SELECT *
FROM tmp_002_og_010_1787233321 q01
WHERE (0 = 1);

-- ---- statement 150 ----
CREATE TABLE main.tmp_002_og_011_1787233321 AS SELECT q01.*, 'm365_to_365' AS window_name
FROM (
  SELECT q01.*, 1.0 AS flag
  FROM (
    SELECT DISTINCT subject_id, index_date, id_name
    FROM tmp_002_og_010_1787233321
  ) q01
) q01;

-- ---- statement 151 ----
SELECT * FROM tmp_002_og_011_1787233321 WHERE FALSE;

-- ---- statement 152 ----
SELECT *
FROM tmp_002_og_011_1787233321 q01
WHERE (0 = 1);

-- ---- statement 153 ----
SELECT DISTINCT id_name, window_name
FROM tmp_002_og_011_1787233321;

-- ---- statement 154 ----
CREATE TABLE main.tmp_002_og_012_1787233321 AS SELECT
  subject_id,
  index_date AS cohort_start_date,
  MAX(CASE WHEN (id_name = 'gibleed' AND window_name = 'm365_to_365') THEN flag WHEN NOT (id_name = 'gibleed' AND window_name = 'm365_to_365') THEN 0.0 END) AS gibleed_m365_to_365
FROM tmp_002_og_011_1787233321
GROUP BY subject_id, index_date;

-- ---- statement 155 ----
SELECT * FROM tmp_002_og_012_1787233321 WHERE FALSE;

-- ---- statement 156 ----
SELECT *
FROM tmp_002_og_012_1787233321 q01
WHERE (0 = 1);

-- ---- statement 157 ----
CREATE TABLE main.tmp_002_og_013_1787233321 AS SELECT study_cohorts.*, gibleed_m365_to_365
FROM study_cohorts
LEFT JOIN tmp_002_og_012_1787233321
  ON (
    study_cohorts.subject_id = tmp_002_og_012_1787233321.subject_id AND
    study_cohorts.cohort_start_date = tmp_002_og_012_1787233321.cohort_start_date
  );

-- ---- statement 158 ----
SELECT * FROM tmp_002_og_013_1787233321 WHERE FALSE;

-- ---- statement 159 ----
SELECT *
FROM tmp_002_og_013_1787233321 q01
WHERE (0 = 1);

-- ---- statement 160 ----
CREATE TABLE main.tmp_002_og_014_1787233321 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE WHEN ((gibleed_m365_to_365 IS NULL)) THEN 0.0 WHEN NOT ((gibleed_m365_to_365 IS NULL)) THEN gibleed_m365_to_365 END AS gibleed_m365_to_365
FROM tmp_002_og_013_1787233321;

-- ---- statement 161 ----
SELECT * FROM tmp_002_og_014_1787233321 WHERE FALSE;

-- ---- statement 162 ----
SELECT *
FROM tmp_002_og_014_1787233321 q01
WHERE (0 = 1);

-- ---- statement 163 ----
SELECT * FROM og_005_1787233321 WHERE FALSE;

-- ---- statement 164 ----
CREATE TEMPORARY TABLE 
og_005_1787233321 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE WHEN (id_kss <= 365.0 AND id_ign >= -365.0) THEN gibleed_m365_to_365 WHEN NOT (id_kss <= 365.0 AND id_ign >= -365.0) THEN NULL END AS gibleed_m365_to_365
FROM (
  SELECT tmp_002_og_014_1787233321.*, id_kss, id_ign
  FROM tmp_002_og_014_1787233321
  LEFT JOIN tmp_002_og_008_1787233321
    ON (
      tmp_002_og_014_1787233321.subject_id = tmp_002_og_008_1787233321.subject_id AND
      tmp_002_og_014_1787233321.cohort_start_date = tmp_002_og_008_1787233321.cohort_start_date
    )
) q01;

-- ---- statement 165 ----
DROP TABLE tmp_002_og_006_1787233321;

-- ---- statement 166 ----
DROP TABLE tmp_002_og_007_1787233321;

-- ---- statement 167 ----
DROP TABLE tmp_002_og_008_1787233321;

-- ---- statement 168 ----
DROP TABLE tmp_002_og_009_1787233321;

-- ---- statement 169 ----
DROP TABLE tmp_002_og_010_1787233321;

-- ---- statement 170 ----
DROP TABLE tmp_002_og_011_1787233321;

-- ---- statement 171 ----
DROP TABLE tmp_002_og_012_1787233321;

-- ---- statement 172 ----
DROP TABLE tmp_002_og_013_1787233321;

-- ---- statement 173 ----
DROP TABLE tmp_002_og_014_1787233321;

-- ---- statement 174 ----
SELECT * FROM tmp_003_og_015_1787233322 WHERE FALSE;

-- ---- statement 175 ----
CREATE  TABLE tmp_003_og_015_1787233322 AS SELECT #1,#2 FROM _duckdb_write_view_tvvlaqffdd;

-- ---- statement 176 ----
SELECT *
FROM tmp_003_og_015_1787233322 q01
WHERE (0 = 1);

-- ---- statement 177 ----
SELECT * FROM og_016_1787233322 WHERE FALSE;

-- ---- statement 178 ----
CREATE TEMPORARY TABLE 
og_016_1787233322 AS
SELECT tmp_003_og_015_1787233322.*, domain_id
FROM tmp_003_og_015_1787233322
LEFT JOIN (
  SELECT concept_id, LOWER(domain_id) AS domain_id
  FROM concept
) RHS
  ON (tmp_003_og_015_1787233322.concept_id = RHS.concept_id);

-- ---- statement 179 ----
SELECT domain_id, COUNT(*) AS n
FROM og_016_1787233322
GROUP BY domain_id;

-- ---- statement 180 ----
SELECT DISTINCT domain_id
FROM og_016_1787233322
WHERE (domain_id IN ('device', 'specimen', 'measurement', 'drug', 'condition', 'observation', 'procedure', 'episode', 'visit'));

-- ---- statement 181 ----
SELECT * FROM og_017_1787233322 WHERE FALSE;

-- ---- statement 182 ----
CREATE TEMPORARY TABLE 
og_017_1787233322 AS
SELECT og_016_1787233322.*
FROM og_016_1787233322
WHERE
  (domain_id IN ('device', 'specimen', 'measurement', 'drug', 'condition', 'observation', 'procedure', 'episode', 'visit')) AND
  (domain_id IN ('condition'));

-- ---- statement 183 ----
SELECT DISTINCT domain_id
FROM og_017_1787233322;

-- ---- statement 184 ----
DROP TABLE tmp_003_og_015_1787233322;

-- ---- statement 185 ----
CREATE TABLE main.tmp_003_og_015_1787233322 AS SELECT
  condition_start_date AS event_start_date,
  condition_end_date AS event_end_date,
  condition_concept_id AS concept_id,
  person_id,
  concept_set_id
FROM condition_occurrence
INNER JOIN og_017_1787233322
  ON (condition_occurrence.condition_concept_id = og_017_1787233322.concept_id);

-- ---- statement 186 ----
SELECT concept_set_id
FROM tmp_003_og_015_1787233322
LIMIT 1;

-- ---- statement 187 ----
SELECT * FROM tmp_004_og_019_1787233322 WHERE FALSE;

-- ---- statement 188 ----
CREATE  TABLE tmp_004_og_019_1787233322 AS SELECT #1,#2 FROM _duckdb_write_view_ivrncpbolx;

-- ---- statement 189 ----
SELECT *
FROM tmp_004_og_019_1787233322 q01
WHERE (0 = 1);

-- ---- statement 190 ----
CREATE TABLE main.tmp_004_og_020_1787233322 AS SELECT
  LHS.*,
  observation_period_start_date AS id_srq,
  observation_period_end_date AS id_dzu
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM og_005_1787233321
) LHS
INNER JOIN observation_period
  ON (LHS.subject_id = observation_period.person_id);

-- ---- statement 191 ----
SELECT * FROM tmp_004_og_020_1787233322 WHERE FALSE;

-- ---- statement 192 ----
SELECT *
FROM tmp_004_og_020_1787233322 q01
WHERE (0 = 1);

-- ---- statement 193 ----
CREATE TABLE main.tmp_004_og_021_1787233322 AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_srq) AS INTEGER) AS id_srq,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_dzu) AS INTEGER) AS id_dzu
FROM tmp_004_og_020_1787233322
WHERE (cohort_start_date >= id_srq AND cohort_start_date <= id_dzu);

-- ---- statement 194 ----
SELECT * FROM tmp_004_og_021_1787233322 WHERE FALSE;

-- ---- statement 195 ----
SELECT *
FROM tmp_004_og_021_1787233322 q01
WHERE (0 = 1);

-- ---- statement 196 ----
CREATE TABLE main.tmp_004_og_022_1787233322 AS SELECT
  subject_id,
  index_date,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date AS index_date
        FROM og_005_1787233321
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      subject_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      id_name
    FROM (
      SELECT
        person_id AS subject_id,
        event_start_date AS start_date,
        event_end_date AS end_date,
        id_name
      FROM tmp_003_og_015_1787233322
      INNER JOIN tmp_004_og_019_1787233322
        ON (tmp_003_og_015_1787233322.concept_set_id = tmp_004_og_019_1787233322.concept_set_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 197 ----
SELECT * FROM tmp_004_og_022_1787233322 WHERE FALSE;

-- ---- statement 198 ----
SELECT *
FROM tmp_004_og_022_1787233322 q01
WHERE (0 = 1);

-- ---- statement 199 ----
CREATE TABLE main.tmp_004_og_023_1787233322 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_004_og_022_1787233322
WHERE ("end" >= -365.0 AND "start" <= 365.0);

-- ---- statement 200 ----
SELECT * FROM tmp_004_og_023_1787233322 WHERE FALSE;

-- ---- statement 201 ----
SELECT *
FROM tmp_004_og_023_1787233322 q01
WHERE (0 = 1);

-- ---- statement 202 ----
CREATE TABLE main.tmp_004_og_024_1787233322 AS SELECT q01.*, 'm365_to_365' AS window_name
FROM (
  SELECT subject_id, index_date, id_name, TRY_CAST(COUNT(*) AS DOUBLE) AS count
  FROM tmp_004_og_023_1787233322
  GROUP BY subject_id, index_date, id_name
) q01;

-- ---- statement 203 ----
SELECT * FROM tmp_004_og_024_1787233322 WHERE FALSE;

-- ---- statement 204 ----
SELECT *
FROM tmp_004_og_024_1787233322 q01
WHERE (0 = 1);

-- ---- statement 205 ----
SELECT DISTINCT id_name, window_name
FROM tmp_004_og_024_1787233322;

-- ---- statement 206 ----
CREATE TABLE main.tmp_004_og_025_1787233322 AS SELECT
  subject_id,
  index_date AS cohort_start_date,
  MAX(CASE WHEN (id_name = 'gibleed' AND window_name = 'm365_to_365') THEN count WHEN NOT (id_name = 'gibleed' AND window_name = 'm365_to_365') THEN 0.0 END) AS gibleed_m365_to_365
FROM tmp_004_og_024_1787233322
GROUP BY subject_id, index_date;

-- ---- statement 207 ----
SELECT * FROM tmp_004_og_025_1787233322 WHERE FALSE;

-- ---- statement 208 ----
SELECT *
FROM tmp_004_og_025_1787233322 q01
WHERE (0 = 1);

-- ---- statement 209 ----
CREATE TABLE main.tmp_004_og_026_1787233322 AS SELECT
  cohort_definition_id,
  og_005_1787233321.subject_id AS subject_id,
  og_005_1787233321.cohort_start_date AS cohort_start_date,
  cohort_end_date,
  tmp_004_og_025_1787233322.gibleed_m365_to_365 AS gibleed_m365_to_365
FROM og_005_1787233321
LEFT JOIN tmp_004_og_025_1787233322
  ON (
    og_005_1787233321.subject_id = tmp_004_og_025_1787233322.subject_id AND
    og_005_1787233321.cohort_start_date = tmp_004_og_025_1787233322.cohort_start_date
  );

-- ---- statement 210 ----
SELECT * FROM tmp_004_og_026_1787233322 WHERE FALSE;

-- ---- statement 211 ----
SELECT *
FROM tmp_004_og_026_1787233322 q01
WHERE (0 = 1);

-- ---- statement 212 ----
CREATE TABLE main.tmp_004_og_027_1787233322 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE WHEN ((gibleed_m365_to_365 IS NULL)) THEN 0.0 WHEN NOT ((gibleed_m365_to_365 IS NULL)) THEN gibleed_m365_to_365 END AS gibleed_m365_to_365
FROM tmp_004_og_026_1787233322;

-- ---- statement 213 ----
SELECT * FROM tmp_004_og_027_1787233322 WHERE FALSE;

-- ---- statement 214 ----
SELECT *
FROM tmp_004_og_027_1787233322 q01
WHERE (0 = 1);

-- ---- statement 215 ----
SELECT * FROM og_018_1787233322 WHERE FALSE;

-- ---- statement 216 ----
CREATE TEMPORARY TABLE 
og_018_1787233322 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE WHEN (id_srq <= 365.0 AND id_dzu >= -365.0) THEN gibleed_m365_to_365 WHEN NOT (id_srq <= 365.0 AND id_dzu >= -365.0) THEN NULL END AS gibleed_m365_to_365
FROM (
  SELECT tmp_004_og_027_1787233322.*, id_srq, id_dzu
  FROM tmp_004_og_027_1787233322
  LEFT JOIN tmp_004_og_021_1787233322
    ON (
      tmp_004_og_027_1787233322.subject_id = tmp_004_og_021_1787233322.subject_id AND
      tmp_004_og_027_1787233322.cohort_start_date = tmp_004_og_021_1787233322.cohort_start_date
    )
) q01;

-- ---- statement 217 ----
DROP TABLE tmp_004_og_019_1787233322;

-- ---- statement 218 ----
DROP TABLE tmp_004_og_020_1787233322;

-- ---- statement 219 ----
DROP TABLE tmp_004_og_021_1787233322;

-- ---- statement 220 ----
DROP TABLE tmp_004_og_022_1787233322;

-- ---- statement 221 ----
DROP TABLE tmp_004_og_023_1787233322;

-- ---- statement 222 ----
DROP TABLE tmp_004_og_024_1787233322;

-- ---- statement 223 ----
DROP TABLE tmp_004_og_025_1787233322;

-- ---- statement 224 ----
DROP TABLE tmp_004_og_026_1787233322;

-- ---- statement 225 ----
DROP TABLE tmp_004_og_027_1787233322;

-- ---- statement 226 ----
SELECT * FROM tmp_005_og_028_1787233322 WHERE FALSE;

-- ---- statement 227 ----
CREATE  TABLE tmp_005_og_028_1787233322 AS SELECT #1,#2 FROM _duckdb_write_view_jnttduojtg;

-- ---- statement 228 ----
SELECT *
FROM tmp_005_og_028_1787233322 q01
WHERE (0 = 1);

-- ---- statement 229 ----
SELECT * FROM og_029_1787233322 WHERE FALSE;

-- ---- statement 230 ----
CREATE TEMPORARY TABLE 
og_029_1787233322 AS
SELECT tmp_005_og_028_1787233322.*, domain_id
FROM tmp_005_og_028_1787233322
LEFT JOIN (
  SELECT concept_id, LOWER(domain_id) AS domain_id
  FROM concept
) RHS
  ON (tmp_005_og_028_1787233322.concept_id = RHS.concept_id);

-- ---- statement 231 ----
SELECT domain_id, COUNT(*) AS n
FROM og_029_1787233322
GROUP BY domain_id;

-- ---- statement 232 ----
SELECT DISTINCT domain_id
FROM og_029_1787233322
WHERE (domain_id IN ('device', 'specimen', 'measurement', 'drug', 'condition', 'observation', 'procedure', 'episode', 'visit'));

-- ---- statement 233 ----
SELECT * FROM og_030_1787233322 WHERE FALSE;

-- ---- statement 234 ----
CREATE TEMPORARY TABLE 
og_030_1787233322 AS
SELECT og_029_1787233322.*
FROM og_029_1787233322
WHERE
  (domain_id IN ('device', 'specimen', 'measurement', 'drug', 'condition', 'observation', 'procedure', 'episode', 'visit')) AND
  (domain_id IN ('condition'));

-- ---- statement 235 ----
SELECT DISTINCT domain_id
FROM og_030_1787233322;

-- ---- statement 236 ----
DROP TABLE tmp_005_og_028_1787233322;

-- ---- statement 237 ----
CREATE TABLE main.tmp_005_og_028_1787233322 AS SELECT
  condition_start_date AS event_start_date,
  condition_end_date AS event_end_date,
  condition_concept_id AS concept_id,
  person_id,
  concept_set_id
FROM condition_occurrence
INNER JOIN og_030_1787233322
  ON (condition_occurrence.condition_concept_id = og_030_1787233322.concept_id);

-- ---- statement 238 ----
SELECT concept_set_id
FROM tmp_005_og_028_1787233322
LIMIT 1;

-- ---- statement 239 ----
SELECT * FROM tmp_006_og_032_1787233322 WHERE FALSE;

-- ---- statement 240 ----
CREATE  TABLE tmp_006_og_032_1787233322 AS SELECT #1,#2 FROM _duckdb_write_view_tdoupdgkum;

-- ---- statement 241 ----
SELECT *
FROM tmp_006_og_032_1787233322 q01
WHERE (0 = 1);

-- ---- statement 242 ----
CREATE TABLE main.tmp_006_og_033_1787233322 AS SELECT
  subject_id,
  index_date,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date AS index_date
        FROM og_018_1787233322
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      subject_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      id_name
    FROM (
      SELECT
        person_id AS subject_id,
        event_start_date AS start_date,
        event_start_date AS end_date,
        id_name
      FROM tmp_005_og_028_1787233322
      INNER JOIN tmp_006_og_032_1787233322
        ON (tmp_005_og_028_1787233322.concept_set_id = tmp_006_og_032_1787233322.concept_set_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 243 ----
SELECT * FROM tmp_006_og_033_1787233322 WHERE FALSE;

-- ---- statement 244 ----
SELECT *
FROM tmp_006_og_033_1787233322 q01
WHERE (0 = 1);

-- ---- statement 245 ----
CREATE TABLE main.tmp_006_og_034_1787233322 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_006_og_033_1787233322;

-- ---- statement 246 ----
SELECT * FROM tmp_006_og_034_1787233322 WHERE FALSE;

-- ---- statement 247 ----
SELECT *
FROM tmp_006_og_034_1787233322 q01
WHERE (0 = 1);

-- ---- statement 248 ----
CREATE TABLE main.tmp_006_og_035_1787233322 AS SELECT subject_id, index_date, id_name, date, 'minf_to_inf' AS window_name
FROM (
  SELECT
    q01.*,
    TRY_CAST(DATE_ADD(index_date, INTERVAL ("days") day) AS DATE) AS date
  FROM (
    SELECT subject_id, index_date, id_name, MIN("start") AS "days"
    FROM tmp_006_og_034_1787233322
    GROUP BY subject_id, index_date, id_name
  ) q01
) q01;

-- ---- statement 249 ----
SELECT * FROM tmp_006_og_035_1787233322 WHERE FALSE;

-- ---- statement 250 ----
SELECT *
FROM tmp_006_og_035_1787233322 q01
WHERE (0 = 1);

-- ---- statement 251 ----
SELECT DISTINCT id_name, window_name
FROM tmp_006_og_035_1787233322;

-- ---- statement 252 ----
CREATE TABLE main.tmp_006_og_036_1787233322 AS SELECT og_018_1787233322.*, gibleed_minf_to_inf
FROM og_018_1787233322
LEFT JOIN (
  SELECT
    subject_id,
    index_date AS cohort_start_date,
    MAX(CASE WHEN (id_name = 'gibleed' AND window_name = 'minf_to_inf') THEN date END) AS gibleed_minf_to_inf
  FROM (
    SELECT subject_id, index_date, date, id_name, window_name
    FROM tmp_006_og_035_1787233322
  ) q01
  GROUP BY subject_id, index_date
) RHS
  ON (
    og_018_1787233322.subject_id = RHS.subject_id AND
    og_018_1787233322.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 253 ----
SELECT * FROM tmp_006_og_036_1787233322 WHERE FALSE;

-- ---- statement 254 ----
SELECT *
FROM tmp_006_og_036_1787233322 q01
WHERE (0 = 1);

-- ---- statement 255 ----
SELECT * FROM og_031_1787233322 WHERE FALSE;

-- ---- statement 256 ----
CREATE TEMPORARY TABLE 
og_031_1787233322 AS
SELECT *
FROM tmp_006_og_036_1787233322;

-- ---- statement 257 ----
DROP TABLE tmp_006_og_032_1787233322;

-- ---- statement 258 ----
DROP TABLE tmp_006_og_033_1787233322;

-- ---- statement 259 ----
DROP TABLE tmp_006_og_034_1787233322;

-- ---- statement 260 ----
DROP TABLE tmp_006_og_035_1787233322;

-- ---- statement 261 ----
DROP TABLE tmp_006_og_036_1787233322;

-- ---- statement 262 ----
SELECT * FROM tmp_007_og_037_1787233322 WHERE FALSE;

-- ---- statement 263 ----
CREATE  TABLE tmp_007_og_037_1787233322 AS SELECT #1,#2 FROM _duckdb_write_view_bbxddiefyd;

-- ---- statement 264 ----
SELECT *
FROM tmp_007_og_037_1787233322 q01
WHERE (0 = 1);

-- ---- statement 265 ----
SELECT * FROM og_038_1787233322 WHERE FALSE;

-- ---- statement 266 ----
CREATE TEMPORARY TABLE 
og_038_1787233322 AS
SELECT tmp_007_og_037_1787233322.*, domain_id
FROM tmp_007_og_037_1787233322
LEFT JOIN (
  SELECT concept_id, LOWER(domain_id) AS domain_id
  FROM concept
) RHS
  ON (tmp_007_og_037_1787233322.concept_id = RHS.concept_id);

-- ---- statement 267 ----
SELECT domain_id, COUNT(*) AS n
FROM og_038_1787233322
GROUP BY domain_id;

-- ---- statement 268 ----
SELECT DISTINCT domain_id
FROM og_038_1787233322
WHERE (domain_id IN ('device', 'specimen', 'measurement', 'drug', 'condition', 'observation', 'procedure', 'episode', 'visit'));

-- ---- statement 269 ----
SELECT * FROM og_039_1787233323 WHERE FALSE;

-- ---- statement 270 ----
CREATE TEMPORARY TABLE 
og_039_1787233323 AS
SELECT og_038_1787233322.*
FROM og_038_1787233322
WHERE
  (domain_id IN ('device', 'specimen', 'measurement', 'drug', 'condition', 'observation', 'procedure', 'episode', 'visit')) AND
  (domain_id IN ('condition'));

-- ---- statement 271 ----
SELECT DISTINCT domain_id
FROM og_039_1787233323;

-- ---- statement 272 ----
DROP TABLE tmp_007_og_037_1787233322;

-- ---- statement 273 ----
CREATE TABLE main.tmp_007_og_037_1787233322 AS SELECT
  condition_start_date AS event_start_date,
  condition_end_date AS event_end_date,
  condition_concept_id AS concept_id,
  person_id,
  concept_set_id
FROM condition_occurrence
INNER JOIN og_039_1787233323
  ON (condition_occurrence.condition_concept_id = og_039_1787233323.concept_id);

-- ---- statement 274 ----
SELECT concept_set_id
FROM tmp_007_og_037_1787233322
LIMIT 1;

-- ---- statement 275 ----
SELECT * FROM tmp_008_og_041_1787233323 WHERE FALSE;

-- ---- statement 276 ----
CREATE  TABLE tmp_008_og_041_1787233323 AS SELECT #1,#2 FROM _duckdb_write_view_zaiylwhvyd;

-- ---- statement 277 ----
SELECT *
FROM tmp_008_og_041_1787233323 q01
WHERE (0 = 1);

-- ---- statement 278 ----
CREATE TABLE main.tmp_008_og_042_1787233323 AS SELECT
  subject_id,
  index_date,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date AS index_date
        FROM og_031_1787233322
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      subject_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      id_name
    FROM (
      SELECT
        person_id AS subject_id,
        event_start_date AS start_date,
        event_start_date AS end_date,
        id_name
      FROM tmp_007_og_037_1787233322
      INNER JOIN tmp_008_og_041_1787233323
        ON (tmp_007_og_037_1787233322.concept_set_id = tmp_008_og_041_1787233323.concept_set_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 279 ----
SELECT * FROM tmp_008_og_042_1787233323 WHERE FALSE;

-- ---- statement 280 ----
SELECT *
FROM tmp_008_og_042_1787233323 q01
WHERE (0 = 1);

-- ---- statement 281 ----
CREATE TABLE main.tmp_008_og_043_1787233323 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_008_og_042_1787233323;

-- ---- statement 282 ----
SELECT * FROM tmp_008_og_043_1787233323 WHERE FALSE;

-- ---- statement 283 ----
SELECT *
FROM tmp_008_og_043_1787233323 q01
WHERE (0 = 1);

-- ---- statement 284 ----
CREATE TABLE main.tmp_008_og_044_1787233323 AS SELECT q01.*, 'minf_to_inf' AS window_name
FROM (
  SELECT subject_id, index_date, id_name, MIN("start") AS "days"
  FROM tmp_008_og_043_1787233323
  GROUP BY subject_id, index_date, id_name
) q01;

-- ---- statement 285 ----
SELECT * FROM tmp_008_og_044_1787233323 WHERE FALSE;

-- ---- statement 286 ----
SELECT *
FROM tmp_008_og_044_1787233323 q01
WHERE (0 = 1);

-- ---- statement 287 ----
SELECT DISTINCT id_name, window_name
FROM tmp_008_og_044_1787233323;

-- ---- statement 288 ----
CREATE TABLE main.tmp_008_og_045_1787233323 AS SELECT
  cohort_definition_id,
  og_031_1787233322.subject_id AS subject_id,
  og_031_1787233322.cohort_start_date AS cohort_start_date,
  cohort_end_date,
  gibleed_m365_to_365,
  RHS.gibleed_minf_to_inf AS gibleed_minf_to_inf
FROM og_031_1787233322
LEFT JOIN (
  SELECT
    subject_id,
    index_date AS cohort_start_date,
    MAX(CASE WHEN (id_name = 'gibleed' AND window_name = 'minf_to_inf') THEN "days" END) AS gibleed_minf_to_inf
  FROM (
    SELECT subject_id, index_date, "days", id_name, window_name
    FROM tmp_008_og_044_1787233323
  ) q01
  GROUP BY subject_id, index_date
) RHS
  ON (
    og_031_1787233322.subject_id = RHS.subject_id AND
    og_031_1787233322.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 289 ----
SELECT * FROM tmp_008_og_045_1787233323 WHERE FALSE;

-- ---- statement 290 ----
SELECT *
FROM tmp_008_og_045_1787233323 q01
WHERE (0 = 1);

-- ---- statement 291 ----
SELECT * FROM og_040_1787233323 WHERE FALSE;

-- ---- statement 292 ----
CREATE TEMPORARY TABLE 
og_040_1787233323 AS
SELECT *
FROM tmp_008_og_045_1787233323;

-- ---- statement 293 ----
DROP TABLE tmp_008_og_041_1787233323;

-- ---- statement 294 ----
DROP TABLE tmp_008_og_042_1787233323;

-- ---- statement 295 ----
DROP TABLE tmp_008_og_043_1787233323;

-- ---- statement 296 ----
DROP TABLE tmp_008_og_044_1787233323;

-- ---- statement 297 ----
DROP TABLE tmp_008_og_045_1787233323;

-- ---- statement 298 ----
SELECT og_040_1787233323.*
FROM og_040_1787233323
LIMIT 10;

-- ---- statement 299 ----
SELECT * FROM tmp_009_og_047_1787233323 WHERE FALSE;

-- ---- statement 300 ----
CREATE  TABLE tmp_009_og_047_1787233323 AS SELECT #1,#2 FROM _duckdb_write_view_ztyuoowfdp;

-- ---- statement 301 ----
SELECT *
FROM tmp_009_og_047_1787233323 q01
WHERE (0 = 1);

-- ---- statement 302 ----
CREATE TABLE main.tmp_009_og_048_1787233323 AS SELECT
  LHS.*,
  observation_period_start_date AS id_iok,
  observation_period_end_date AS id_zic
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM study_cohorts
) LHS
INNER JOIN observation_period
  ON (LHS.subject_id = observation_period.person_id);

-- ---- statement 303 ----
SELECT * FROM tmp_009_og_048_1787233323 WHERE FALSE;

-- ---- statement 304 ----
SELECT *
FROM tmp_009_og_048_1787233323 q01
WHERE (0 = 1);

-- ---- statement 305 ----
CREATE TABLE main.tmp_009_og_049_1787233323 AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_iok) AS INTEGER) AS id_iok,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_zic) AS INTEGER) AS id_zic
FROM tmp_009_og_048_1787233323
WHERE (cohort_start_date >= id_iok AND cohort_start_date <= id_zic);

-- ---- statement 306 ----
SELECT * FROM tmp_009_og_049_1787233323 WHERE FALSE;

-- ---- statement 307 ----
SELECT *
FROM tmp_009_og_049_1787233323 q01
WHERE (0 = 1);

-- ---- statement 308 ----
CREATE TABLE main.tmp_009_og_050_1787233323 AS SELECT
  subject_id,
  index_date,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date AS index_date
        FROM study_cohorts
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      subject_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      id_name
    FROM (
      SELECT
        subject_id,
        cohort_start_date AS start_date,
        cohort_end_date AS end_date,
        id_name
      FROM study_cohorts
      INNER JOIN tmp_009_og_047_1787233323
        ON (study_cohorts.cohort_definition_id = tmp_009_og_047_1787233323.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 309 ----
SELECT * FROM tmp_009_og_050_1787233323 WHERE FALSE;

-- ---- statement 310 ----
SELECT *
FROM tmp_009_og_050_1787233323 q01
WHERE (0 = 1);

-- ---- statement 311 ----
CREATE TABLE main.tmp_009_og_051_1787233323 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_009_og_050_1787233323
WHERE ("end" >= -365.0 AND "start" <= 365.0);

-- ---- statement 312 ----
SELECT * FROM tmp_009_og_051_1787233323 WHERE FALSE;

-- ---- statement 313 ----
SELECT *
FROM tmp_009_og_051_1787233323 q01
WHERE (0 = 1);

-- ---- statement 314 ----
CREATE TABLE main.tmp_009_og_052_1787233323 AS SELECT q01.*, 'm365_to_365' AS window_name
FROM (
  SELECT subject_id, index_date, id_name, TRY_CAST(COUNT(*) AS DOUBLE) AS count
  FROM tmp_009_og_051_1787233323
  GROUP BY subject_id, index_date, id_name
) q01;

-- ---- statement 315 ----
SELECT * FROM tmp_009_og_052_1787233323 WHERE FALSE;

-- ---- statement 316 ----
SELECT *
FROM tmp_009_og_052_1787233323 q01
WHERE (0 = 1);

-- ---- statement 317 ----
SELECT DISTINCT id_name, window_name
FROM tmp_009_og_052_1787233323;

-- ---- statement 318 ----
CREATE TABLE main.tmp_009_og_053_1787233323 AS SELECT
  subject_id,
  index_date AS cohort_start_date,
  MAX(CASE WHEN (id_name = 'acetaminophen' AND window_name = 'm365_to_365') THEN count WHEN NOT (id_name = 'acetaminophen' AND window_name = 'm365_to_365') THEN 0.0 END) AS acetaminophen_m365_to_365,
  MAX(CASE WHEN (id_name = 'sinusitis' AND window_name = 'm365_to_365') THEN count WHEN NOT (id_name = 'sinusitis' AND window_name = 'm365_to_365') THEN 0.0 END) AS sinusitis_m365_to_365,
  MAX(CASE WHEN (id_name = 'amoxicillin' AND window_name = 'm365_to_365') THEN count WHEN NOT (id_name = 'amoxicillin' AND window_name = 'm365_to_365') THEN 0.0 END) AS amoxicillin_m365_to_365,
  MAX(CASE WHEN (id_name = 'gibleed' AND window_name = 'm365_to_365') THEN count WHEN NOT (id_name = 'gibleed' AND window_name = 'm365_to_365') THEN 0.0 END) AS gibleed_m365_to_365
FROM tmp_009_og_052_1787233323
GROUP BY subject_id, index_date;

-- ---- statement 319 ----
SELECT * FROM tmp_009_og_053_1787233323 WHERE FALSE;

-- ---- statement 320 ----
SELECT *
FROM tmp_009_og_053_1787233323 q01
WHERE (0 = 1);

-- ---- statement 321 ----
CREATE TABLE main.tmp_009_og_054_1787233323 AS SELECT
  study_cohorts.*,
  acetaminophen_m365_to_365,
  sinusitis_m365_to_365,
  amoxicillin_m365_to_365,
  gibleed_m365_to_365
FROM study_cohorts
LEFT JOIN tmp_009_og_053_1787233323
  ON (
    study_cohorts.subject_id = tmp_009_og_053_1787233323.subject_id AND
    study_cohorts.cohort_start_date = tmp_009_og_053_1787233323.cohort_start_date
  );

-- ---- statement 322 ----
SELECT * FROM tmp_009_og_054_1787233323 WHERE FALSE;

-- ---- statement 323 ----
SELECT *
FROM tmp_009_og_054_1787233323 q01
WHERE (0 = 1);

-- ---- statement 324 ----
CREATE TABLE main.tmp_009_og_055_1787233323 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE WHEN ((acetaminophen_m365_to_365 IS NULL)) THEN 0.0 WHEN NOT ((acetaminophen_m365_to_365 IS NULL)) THEN acetaminophen_m365_to_365 END AS acetaminophen_m365_to_365,
  CASE WHEN ((sinusitis_m365_to_365 IS NULL)) THEN 0.0 WHEN NOT ((sinusitis_m365_to_365 IS NULL)) THEN sinusitis_m365_to_365 END AS sinusitis_m365_to_365,
  CASE WHEN ((amoxicillin_m365_to_365 IS NULL)) THEN 0.0 WHEN NOT ((amoxicillin_m365_to_365 IS NULL)) THEN amoxicillin_m365_to_365 END AS amoxicillin_m365_to_365,
  CASE WHEN ((gibleed_m365_to_365 IS NULL)) THEN 0.0 WHEN NOT ((gibleed_m365_to_365 IS NULL)) THEN gibleed_m365_to_365 END AS gibleed_m365_to_365
FROM tmp_009_og_054_1787233323;

-- ---- statement 325 ----
SELECT * FROM tmp_009_og_055_1787233323 WHERE FALSE;

-- ---- statement 326 ----
SELECT *
FROM tmp_009_og_055_1787233323 q01
WHERE (0 = 1);

-- ---- statement 327 ----
SELECT * FROM og_046_1787233323 WHERE FALSE;

-- ---- statement 328 ----
CREATE TEMPORARY TABLE 
og_046_1787233323 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE WHEN (id_iok <= 365.0 AND id_zic >= -365.0) THEN acetaminophen_m365_to_365 WHEN NOT (id_iok <= 365.0 AND id_zic >= -365.0) THEN NULL END AS acetaminophen_m365_to_365,
  CASE WHEN (id_iok <= 365.0 AND id_zic >= -365.0) THEN sinusitis_m365_to_365 WHEN NOT (id_iok <= 365.0 AND id_zic >= -365.0) THEN NULL END AS sinusitis_m365_to_365,
  CASE WHEN (id_iok <= 365.0 AND id_zic >= -365.0) THEN amoxicillin_m365_to_365 WHEN NOT (id_iok <= 365.0 AND id_zic >= -365.0) THEN NULL END AS amoxicillin_m365_to_365,
  CASE WHEN (id_iok <= 365.0 AND id_zic >= -365.0) THEN gibleed_m365_to_365 WHEN NOT (id_iok <= 365.0 AND id_zic >= -365.0) THEN NULL END AS gibleed_m365_to_365
FROM (
  SELECT tmp_009_og_055_1787233323.*, id_iok, id_zic
  FROM tmp_009_og_055_1787233323
  LEFT JOIN tmp_009_og_049_1787233323
    ON (
      tmp_009_og_055_1787233323.subject_id = tmp_009_og_049_1787233323.subject_id AND
      tmp_009_og_055_1787233323.cohort_start_date = tmp_009_og_049_1787233323.cohort_start_date
    )
) q01;

-- ---- statement 329 ----
DROP TABLE tmp_009_og_047_1787233323;

-- ---- statement 330 ----
DROP TABLE tmp_009_og_048_1787233323;

-- ---- statement 331 ----
DROP TABLE tmp_009_og_049_1787233323;

-- ---- statement 332 ----
DROP TABLE tmp_009_og_050_1787233323;

-- ---- statement 333 ----
DROP TABLE tmp_009_og_051_1787233323;

-- ---- statement 334 ----
DROP TABLE tmp_009_og_052_1787233323;

-- ---- statement 335 ----
DROP TABLE tmp_009_og_053_1787233323;

-- ---- statement 336 ----
DROP TABLE tmp_009_og_054_1787233323;

-- ---- statement 337 ----
DROP TABLE tmp_009_og_055_1787233323;

-- ---- statement 338 ----
SELECT * FROM tmp_010_og_057_1787233323 WHERE FALSE;

-- ---- statement 339 ----
CREATE  TABLE tmp_010_og_057_1787233323 AS SELECT #1,#2 FROM _duckdb_write_view_opmrqpufue;

-- ---- statement 340 ----
SELECT *
FROM tmp_010_og_057_1787233323 q01
WHERE (0 = 1);

-- ---- statement 341 ----
CREATE TABLE main.tmp_010_og_058_1787233323 AS SELECT
  subject_id,
  index_date,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date AS index_date
        FROM og_046_1787233323
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      subject_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      id_name
    FROM (
      SELECT
        subject_id,
        cohort_start_date AS start_date,
        cohort_start_date AS end_date,
        id_name
      FROM study_cohorts
      INNER JOIN tmp_010_og_057_1787233323
        ON (study_cohorts.cohort_definition_id = tmp_010_og_057_1787233323.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 342 ----
SELECT * FROM tmp_010_og_058_1787233323 WHERE FALSE;

-- ---- statement 343 ----
SELECT *
FROM tmp_010_og_058_1787233323 q01
WHERE (0 = 1);

-- ---- statement 344 ----
CREATE TABLE main.tmp_010_og_059_1787233323 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_010_og_058_1787233323;

-- ---- statement 345 ----
SELECT * FROM tmp_010_og_059_1787233323 WHERE FALSE;

-- ---- statement 346 ----
SELECT *
FROM tmp_010_og_059_1787233323 q01
WHERE (0 = 1);

-- ---- statement 347 ----
CREATE TABLE main.tmp_010_og_060_1787233323 AS SELECT subject_id, index_date, id_name, date, 'minf_to_inf' AS window_name
FROM (
  SELECT
    q01.*,
    TRY_CAST(DATE_ADD(index_date, INTERVAL ("days") day) AS DATE) AS date
  FROM (
    SELECT subject_id, index_date, id_name, MIN("start") AS "days"
    FROM tmp_010_og_059_1787233323
    GROUP BY subject_id, index_date, id_name
  ) q01
) q01;

-- ---- statement 348 ----
SELECT * FROM tmp_010_og_060_1787233323 WHERE FALSE;

-- ---- statement 349 ----
SELECT *
FROM tmp_010_og_060_1787233323 q01
WHERE (0 = 1);

-- ---- statement 350 ----
SELECT DISTINCT id_name, window_name
FROM tmp_010_og_060_1787233323;

-- ---- statement 351 ----
CREATE TABLE main.tmp_010_og_061_1787233323 AS SELECT
  og_046_1787233323.*,
  acetaminophen_minf_to_inf,
  gibleed_minf_to_inf,
  amoxicillin_minf_to_inf,
  sinusitis_minf_to_inf
FROM og_046_1787233323
LEFT JOIN (
  SELECT
    subject_id,
    index_date AS cohort_start_date,
    MAX(CASE WHEN (id_name = 'acetaminophen' AND window_name = 'minf_to_inf') THEN date END) AS acetaminophen_minf_to_inf,
    MAX(CASE WHEN (id_name = 'gibleed' AND window_name = 'minf_to_inf') THEN date END) AS gibleed_minf_to_inf,
    MAX(CASE WHEN (id_name = 'amoxicillin' AND window_name = 'minf_to_inf') THEN date END) AS amoxicillin_minf_to_inf,
    MAX(CASE WHEN (id_name = 'sinusitis' AND window_name = 'minf_to_inf') THEN date END) AS sinusitis_minf_to_inf
  FROM (
    SELECT subject_id, index_date, date, id_name, window_name
    FROM tmp_010_og_060_1787233323
  ) q01
  GROUP BY subject_id, index_date
) RHS
  ON (
    og_046_1787233323.subject_id = RHS.subject_id AND
    og_046_1787233323.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 352 ----
SELECT * FROM tmp_010_og_061_1787233323 WHERE FALSE;

-- ---- statement 353 ----
SELECT *
FROM tmp_010_og_061_1787233323 q01
WHERE (0 = 1);

-- ---- statement 354 ----
SELECT * FROM og_056_1787233323 WHERE FALSE;

-- ---- statement 355 ----
CREATE TEMPORARY TABLE 
og_056_1787233323 AS
SELECT *
FROM tmp_010_og_061_1787233323;

-- ---- statement 356 ----
DROP TABLE tmp_010_og_057_1787233323;

-- ---- statement 357 ----
DROP TABLE tmp_010_og_058_1787233323;

-- ---- statement 358 ----
DROP TABLE tmp_010_og_059_1787233323;

-- ---- statement 359 ----
DROP TABLE tmp_010_og_060_1787233323;

-- ---- statement 360 ----
DROP TABLE tmp_010_og_061_1787233323;

-- ---- statement 361 ----
SELECT * FROM tmp_011_og_063_1787233324 WHERE FALSE;

-- ---- statement 362 ----
CREATE  TABLE tmp_011_og_063_1787233324 AS SELECT #1,#2 FROM _duckdb_write_view_djvcurljlx;

-- ---- statement 363 ----
SELECT *
FROM tmp_011_og_063_1787233324 q01
WHERE (0 = 1);

-- ---- statement 364 ----
CREATE TABLE main.tmp_011_og_064_1787233324 AS SELECT
  subject_id,
  index_date,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date AS index_date
        FROM og_056_1787233323
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      subject_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      id_name
    FROM (
      SELECT
        subject_id,
        cohort_start_date AS start_date,
        cohort_start_date AS end_date,
        id_name
      FROM study_cohorts
      INNER JOIN tmp_011_og_063_1787233324
        ON (study_cohorts.cohort_definition_id = tmp_011_og_063_1787233324.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 365 ----
SELECT * FROM tmp_011_og_064_1787233324 WHERE FALSE;

-- ---- statement 366 ----
SELECT *
FROM tmp_011_og_064_1787233324 q01
WHERE (0 = 1);

-- ---- statement 367 ----
CREATE TABLE main.tmp_011_og_065_1787233324 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_011_og_064_1787233324;

-- ---- statement 368 ----
SELECT * FROM tmp_011_og_065_1787233324 WHERE FALSE;

-- ---- statement 369 ----
SELECT *
FROM tmp_011_og_065_1787233324 q01
WHERE (0 = 1);

-- ---- statement 370 ----
CREATE TABLE main.tmp_011_og_066_1787233324 AS SELECT q01.*, 'minf_to_inf' AS window_name
FROM (
  SELECT subject_id, index_date, id_name, MIN("start") AS "days"
  FROM tmp_011_og_065_1787233324
  GROUP BY subject_id, index_date, id_name
) q01;

-- ---- statement 371 ----
SELECT * FROM tmp_011_og_066_1787233324 WHERE FALSE;

-- ---- statement 372 ----
SELECT *
FROM tmp_011_og_066_1787233324 q01
WHERE (0 = 1);

-- ---- statement 373 ----
SELECT DISTINCT id_name, window_name
FROM tmp_011_og_066_1787233324;

-- ---- statement 374 ----
CREATE TABLE main.tmp_011_og_067_1787233324 AS SELECT
  cohort_definition_id,
  og_056_1787233323.subject_id AS subject_id,
  og_056_1787233323.cohort_start_date AS cohort_start_date,
  cohort_end_date,
  acetaminophen_m365_to_365,
  sinusitis_m365_to_365,
  amoxicillin_m365_to_365,
  gibleed_m365_to_365,
  RHS.sinusitis_minf_to_inf AS sinusitis_minf_to_inf,
  RHS.acetaminophen_minf_to_inf AS acetaminophen_minf_to_inf,
  RHS.amoxicillin_minf_to_inf AS amoxicillin_minf_to_inf,
  RHS.gibleed_minf_to_inf AS gibleed_minf_to_inf
FROM og_056_1787233323
LEFT JOIN (
  SELECT
    subject_id,
    index_date AS cohort_start_date,
    MAX(CASE WHEN (id_name = 'sinusitis' AND window_name = 'minf_to_inf') THEN "days" END) AS sinusitis_minf_to_inf,
    MAX(CASE WHEN (id_name = 'acetaminophen' AND window_name = 'minf_to_inf') THEN "days" END) AS acetaminophen_minf_to_inf,
    MAX(CASE WHEN (id_name = 'amoxicillin' AND window_name = 'minf_to_inf') THEN "days" END) AS amoxicillin_minf_to_inf,
    MAX(CASE WHEN (id_name = 'gibleed' AND window_name = 'minf_to_inf') THEN "days" END) AS gibleed_minf_to_inf
  FROM (
    SELECT subject_id, index_date, "days", id_name, window_name
    FROM tmp_011_og_066_1787233324
  ) q01
  GROUP BY subject_id, index_date
) RHS
  ON (
    og_056_1787233323.subject_id = RHS.subject_id AND
    og_056_1787233323.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 375 ----
SELECT * FROM tmp_011_og_067_1787233324 WHERE FALSE;

-- ---- statement 376 ----
SELECT *
FROM tmp_011_og_067_1787233324 q01
WHERE (0 = 1);

-- ---- statement 377 ----
SELECT * FROM og_062_1787233324 WHERE FALSE;

-- ---- statement 378 ----
CREATE TEMPORARY TABLE 
og_062_1787233324 AS
SELECT *
FROM tmp_011_og_067_1787233324;

-- ---- statement 379 ----
DROP TABLE tmp_011_og_063_1787233324;

-- ---- statement 380 ----
DROP TABLE tmp_011_og_064_1787233324;

-- ---- statement 381 ----
DROP TABLE tmp_011_og_065_1787233324;

-- ---- statement 382 ----
DROP TABLE tmp_011_og_066_1787233324;

-- ---- statement 383 ----
DROP TABLE tmp_011_og_067_1787233324;

-- ---- statement 384 ----
SELECT og_062_1787233324.*
FROM og_062_1787233324
LIMIT 10;

-- ---- statement 385 ----
CREATE TABLE main.tmp_012_og_069_1787233324 AS SELECT
  LHS.*,
  observation_period_start_date AS id_jap,
  observation_period_end_date AS id_xwr
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM study_cohorts
) LHS
INNER JOIN observation_period
  ON (LHS.subject_id = observation_period.person_id);

-- ---- statement 386 ----
SELECT * FROM tmp_012_og_069_1787233324 WHERE FALSE;

-- ---- statement 387 ----
SELECT *
FROM tmp_012_og_069_1787233324 q01
WHERE (0 = 1);

-- ---- statement 388 ----
CREATE TABLE main.tmp_012_og_070_1787233324 AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_jap) AS INTEGER) AS id_jap,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_xwr) AS INTEGER) AS id_xwr
FROM tmp_012_og_069_1787233324
WHERE (cohort_start_date >= id_jap AND cohort_start_date <= id_xwr);

-- ---- statement 389 ----
SELECT * FROM tmp_012_og_070_1787233324 WHERE FALSE;

-- ---- statement 390 ----
SELECT *
FROM tmp_012_og_070_1787233324 q01
WHERE (0 = 1);

-- ---- statement 391 ----
CREATE TABLE main.tmp_012_og_071_1787233324 AS SELECT
  subject_id,
  index_date,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date AS index_date
        FROM study_cohorts
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      subject_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      id_name
    FROM (
      SELECT
        person_id AS subject_id,
        death_date AS start_date,
        death_date AS end_date,
        'all' AS id_name
      FROM death
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 392 ----
SELECT * FROM tmp_012_og_071_1787233324 WHERE FALSE;

-- ---- statement 393 ----
SELECT *
FROM tmp_012_og_071_1787233324 q01
WHERE (0 = 1);

-- ---- statement 394 ----
CREATE TABLE main.tmp_012_og_072_1787233324 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_012_og_071_1787233324
WHERE ("end" >= 0.0);

-- ---- statement 395 ----
SELECT * FROM tmp_012_og_072_1787233324 WHERE FALSE;

-- ---- statement 396 ----
SELECT *
FROM tmp_012_og_072_1787233324 q01
WHERE (0 = 1);

-- ---- statement 397 ----
CREATE TABLE main.tmp_012_og_073_1787233324 AS SELECT q01.*, '0_to_inf' AS window_name
FROM (
  SELECT q01.*, 1.0 AS flag
  FROM (
    SELECT DISTINCT subject_id, index_date, id_name
    FROM tmp_012_og_072_1787233324
  ) q01
) q01;

-- ---- statement 398 ----
SELECT * FROM tmp_012_og_073_1787233324 WHERE FALSE;

-- ---- statement 399 ----
SELECT *
FROM tmp_012_og_073_1787233324 q01
WHERE (0 = 1);

-- ---- statement 400 ----
SELECT DISTINCT id_name, window_name
FROM tmp_012_og_073_1787233324;

-- ---- statement 401 ----
CREATE TABLE main.tmp_012_og_074_1787233324 AS SELECT subject_id, index_date AS cohort_start_date
FROM tmp_012_og_073_1787233324
GROUP BY subject_id, index_date;

-- ---- statement 402 ----
SELECT * FROM tmp_012_og_074_1787233324 WHERE FALSE;

-- ---- statement 403 ----
SELECT *
FROM tmp_012_og_074_1787233324 q01
WHERE (0 = 1);

-- ---- statement 404 ----
CREATE TABLE main.tmp_012_og_075_1787233324 AS SELECT study_cohorts.*
FROM study_cohorts
LEFT JOIN tmp_012_og_074_1787233324
  ON (
    study_cohorts.subject_id = tmp_012_og_074_1787233324.subject_id AND
    study_cohorts.cohort_start_date = tmp_012_og_074_1787233324.cohort_start_date
  );

-- ---- statement 405 ----
SELECT * FROM tmp_012_og_075_1787233324 WHERE FALSE;

-- ---- statement 406 ----
SELECT *
FROM tmp_012_og_075_1787233324 q01
WHERE (0 = 1);

-- ---- statement 407 ----
CREATE TABLE main.tmp_012_og_076_1787233324 AS SELECT *
FROM tmp_012_og_075_1787233324;

-- ---- statement 408 ----
SELECT * FROM tmp_012_og_076_1787233324 WHERE FALSE;

-- ---- statement 409 ----
SELECT *
FROM tmp_012_og_076_1787233324 q01
WHERE (0 = 1);

-- ---- statement 410 ----
CREATE TABLE main.tmp_012_og_077_1787233324 AS SELECT tmp_012_og_076_1787233324.*, 0.0 AS death
FROM tmp_012_og_076_1787233324;

-- ---- statement 411 ----
SELECT * FROM tmp_012_og_077_1787233324 WHERE FALSE;

-- ---- statement 412 ----
SELECT *
FROM tmp_012_og_077_1787233324 q01
WHERE (0 = 1);

-- ---- statement 413 ----
SELECT * FROM og_068_1787233324 WHERE FALSE;

-- ---- statement 414 ----
CREATE TEMPORARY TABLE 
og_068_1787233324 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE WHEN (id_xwr >= 0.0) THEN death WHEN NOT (id_xwr >= 0.0) THEN NULL END AS death
FROM (
  SELECT tmp_012_og_077_1787233324.*, id_jap, id_xwr
  FROM tmp_012_og_077_1787233324
  LEFT JOIN tmp_012_og_070_1787233324
    ON (
      tmp_012_og_077_1787233324.subject_id = tmp_012_og_070_1787233324.subject_id AND
      tmp_012_og_077_1787233324.cohort_start_date = tmp_012_og_070_1787233324.cohort_start_date
    )
) q01;

-- ---- statement 415 ----
DROP TABLE tmp_012_og_069_1787233324;

-- ---- statement 416 ----
DROP TABLE tmp_012_og_070_1787233324;

-- ---- statement 417 ----
DROP TABLE tmp_012_og_071_1787233324;

-- ---- statement 418 ----
DROP TABLE tmp_012_og_072_1787233324;

-- ---- statement 419 ----
DROP TABLE tmp_012_og_073_1787233324;

-- ---- statement 420 ----
DROP TABLE tmp_012_og_074_1787233324;

-- ---- statement 421 ----
DROP TABLE tmp_012_og_075_1787233324;

-- ---- statement 422 ----
DROP TABLE tmp_012_og_076_1787233324;

-- ---- statement 423 ----
DROP TABLE tmp_012_og_077_1787233324;

-- ---- statement 424 ----
CREATE TABLE main.tmp_013_og_079_1787233324 AS SELECT
  subject_id,
  index_date,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date AS index_date
        FROM og_068_1787233324
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      subject_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      id_name
    FROM (
      SELECT
        person_id AS subject_id,
        death_date AS start_date,
        death_date AS end_date,
        'all' AS id_name
      FROM death
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 425 ----
SELECT * FROM tmp_013_og_079_1787233324 WHERE FALSE;

-- ---- statement 426 ----
SELECT *
FROM tmp_013_og_079_1787233324 q01
WHERE (0 = 1);

-- ---- statement 427 ----
CREATE TABLE main.tmp_013_og_080_1787233324 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_013_og_079_1787233324
WHERE ("end" >= 0.0);

-- ---- statement 428 ----
SELECT * FROM tmp_013_og_080_1787233324 WHERE FALSE;

-- ---- statement 429 ----
SELECT *
FROM tmp_013_og_080_1787233324 q01
WHERE (0 = 1);

-- ---- statement 430 ----
CREATE TABLE main.tmp_013_og_081_1787233324 AS SELECT subject_id, index_date, id_name, date, '0_to_inf' AS window_name
FROM (
  SELECT
    q01.*,
    TRY_CAST(DATE_ADD(index_date, INTERVAL ("days") day) AS DATE) AS date
  FROM (
    SELECT subject_id, index_date, id_name, MIN("start") AS "days"
    FROM tmp_013_og_080_1787233324
    GROUP BY subject_id, index_date, id_name
  ) q01
) q01;

-- ---- statement 431 ----
SELECT * FROM tmp_013_og_081_1787233324 WHERE FALSE;

-- ---- statement 432 ----
SELECT *
FROM tmp_013_og_081_1787233324 q01
WHERE (0 = 1);

-- ---- statement 433 ----
SELECT DISTINCT id_name, window_name
FROM tmp_013_og_081_1787233324;

-- ---- statement 434 ----
CREATE TABLE main.tmp_013_og_082_1787233324 AS SELECT og_068_1787233324.*
FROM og_068_1787233324
LEFT JOIN (
  SELECT subject_id, index_date AS cohort_start_date
  FROM (
    SELECT subject_id, index_date, date, id_name, window_name
    FROM tmp_013_og_081_1787233324
  ) q01
  GROUP BY subject_id, index_date
) RHS
  ON (
    og_068_1787233324.subject_id = RHS.subject_id AND
    og_068_1787233324.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 435 ----
SELECT * FROM tmp_013_og_082_1787233324 WHERE FALSE;

-- ---- statement 436 ----
SELECT *
FROM tmp_013_og_082_1787233324 q01
WHERE (0 = 1);

-- ---- statement 437 ----
CREATE TABLE main.tmp_013_og_083_1787233324 AS SELECT tmp_013_og_082_1787233324.*, TRY_CAST(NULL AS DATE) AS date_of_death
FROM tmp_013_og_082_1787233324;

-- ---- statement 438 ----
SELECT * FROM tmp_013_og_083_1787233324 WHERE FALSE;

-- ---- statement 439 ----
SELECT *
FROM tmp_013_og_083_1787233324 q01
WHERE (0 = 1);

-- ---- statement 440 ----
SELECT * FROM og_078_1787233324 WHERE FALSE;

-- ---- statement 441 ----
CREATE TEMPORARY TABLE 
og_078_1787233324 AS
SELECT *
FROM tmp_013_og_083_1787233324;

-- ---- statement 442 ----
DROP TABLE tmp_013_og_079_1787233324;

-- ---- statement 443 ----
DROP TABLE tmp_013_og_080_1787233324;

-- ---- statement 444 ----
DROP TABLE tmp_013_og_081_1787233324;

-- ---- statement 445 ----
DROP TABLE tmp_013_og_082_1787233324;

-- ---- statement 446 ----
DROP TABLE tmp_013_og_083_1787233324;

-- ---- statement 447 ----
CREATE TABLE main.tmp_014_og_085_1787233324 AS SELECT
  subject_id,
  index_date,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date AS index_date
        FROM og_078_1787233324
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      subject_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      id_name
    FROM (
      SELECT
        person_id AS subject_id,
        death_date AS start_date,
        death_date AS end_date,
        'all' AS id_name
      FROM death
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 448 ----
SELECT * FROM tmp_014_og_085_1787233324 WHERE FALSE;

-- ---- statement 449 ----
SELECT *
FROM tmp_014_og_085_1787233324 q01
WHERE (0 = 1);

-- ---- statement 450 ----
CREATE TABLE main.tmp_014_og_086_1787233325 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_014_og_085_1787233324
WHERE ("end" >= 0.0);

-- ---- statement 451 ----
SELECT * FROM tmp_014_og_086_1787233325 WHERE FALSE;

-- ---- statement 452 ----
SELECT *
FROM tmp_014_og_086_1787233325 q01
WHERE (0 = 1);

-- ---- statement 453 ----
CREATE TABLE main.tmp_014_og_087_1787233325 AS SELECT q01.*, '0_to_inf' AS window_name
FROM (
  SELECT subject_id, index_date, id_name, MIN("start") AS "days"
  FROM tmp_014_og_086_1787233325
  GROUP BY subject_id, index_date, id_name
) q01;

-- ---- statement 454 ----
SELECT * FROM tmp_014_og_087_1787233325 WHERE FALSE;

-- ---- statement 455 ----
SELECT *
FROM tmp_014_og_087_1787233325 q01
WHERE (0 = 1);

-- ---- statement 456 ----
SELECT DISTINCT id_name, window_name
FROM tmp_014_og_087_1787233325;

-- ---- statement 457 ----
CREATE TABLE main.tmp_014_og_088_1787233325 AS SELECT og_078_1787233324.*
FROM og_078_1787233324
LEFT JOIN (
  SELECT subject_id, index_date AS cohort_start_date
  FROM (
    SELECT subject_id, index_date, "days", id_name, window_name
    FROM tmp_014_og_087_1787233325
  ) q01
  GROUP BY subject_id, index_date
) RHS
  ON (
    og_078_1787233324.subject_id = RHS.subject_id AND
    og_078_1787233324.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 458 ----
SELECT * FROM tmp_014_og_088_1787233325 WHERE FALSE;

-- ---- statement 459 ----
SELECT *
FROM tmp_014_og_088_1787233325 q01
WHERE (0 = 1);

-- ---- statement 460 ----
CREATE TABLE main.tmp_014_og_089_1787233325 AS SELECT tmp_014_og_088_1787233325.*, TRY_CAST(NULL AS DOUBLE) AS days_to_death
FROM tmp_014_og_088_1787233325;

-- ---- statement 461 ----
SELECT * FROM tmp_014_og_089_1787233325 WHERE FALSE;

-- ---- statement 462 ----
SELECT *
FROM tmp_014_og_089_1787233325 q01
WHERE (0 = 1);

-- ---- statement 463 ----
SELECT * FROM og_084_1787233324 WHERE FALSE;

-- ---- statement 464 ----
CREATE TEMPORARY TABLE 
og_084_1787233324 AS
SELECT *
FROM tmp_014_og_089_1787233325;

-- ---- statement 465 ----
DROP TABLE tmp_014_og_085_1787233324;

-- ---- statement 466 ----
DROP TABLE tmp_014_og_086_1787233325;

-- ---- statement 467 ----
DROP TABLE tmp_014_og_087_1787233325;

-- ---- statement 468 ----
DROP TABLE tmp_014_og_088_1787233325;

-- ---- statement 469 ----
DROP TABLE tmp_014_og_089_1787233325;

-- ---- statement 470 ----
SELECT * FROM og_090_1787233325 WHERE FALSE;

-- ---- statement 471 ----
CREATE TEMPORARY TABLE 
og_090_1787233325 AS
SELECT og_084_1787233324.*, date_of_birth
FROM og_084_1787233324
LEFT JOIN (
  SELECT
    person_id AS subject_id,
    CASE WHEN ((year_of_birth IS NULL)) THEN (TRY_CAST(NULL AS DATE)) WHEN NOT ((year_of_birth IS NULL)) THEN (TRY_CAST(CONCAT_WS('', TRY_CAST(TRY_CAST(year_of_birth AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((month_of_birth IS NULL)) THEN 1 WHEN NOT ((month_of_birth IS NULL)) THEN month_of_birth END AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((day_of_birth IS NULL)) THEN 1 WHEN NOT ((day_of_birth IS NULL)) THEN day_of_birth END AS INTEGER) AS TEXT)) AS DATE)) END AS date_of_birth
  FROM person
) RHS
  ON (og_084_1787233324.subject_id = RHS.subject_id);

-- ---- statement 472 ----
SELECT cohort_start_date
FROM og_090_1787233325
LIMIT 1;

-- ---- statement 473 ----
SELECT COUNT(*) AS n
FROM (
  SELECT og_090_1787233325.*
  FROM og_090_1787233325
  LIMIT 1
) q01;

-- ---- statement 474 ----
SELECT * FROM og_091_1787233325 WHERE FALSE;

-- ---- statement 475 ----
CREATE TEMPORARY TABLE 
og_091_1787233325 AS
SELECT og_090_1787233325.*, observation_period_id
FROM og_090_1787233325
LEFT JOIN (
  SELECT subject_id, cohort_start_date, observation_period_id
  FROM (
    SELECT
      q01.*,
      TRY_CAST(ROW_NUMBER() OVER (PARTITION BY subject_id, cohort_start_date ORDER BY id_yrl) AS INTEGER) AS observation_period_id
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS id_yrl,
        observation_period_end_date AS id_ehh
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date
        FROM og_090_1787233325
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
  ) q01
  WHERE (cohort_start_date <= id_ehh AND cohort_start_date >= id_yrl)
) RHS
  ON (
    og_090_1787233325.subject_id = RHS.subject_id AND
    og_090_1787233325.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 476 ----
SELECT og_091_1787233325.*
FROM og_091_1787233325
LIMIT 10;

-- ---- statement 477 ----
DROP TABLE person;

-- ---- statement 478 ----
SELECT * FROM person WHERE FALSE;

-- ---- statement 479 ----
CREATE  TABLE person AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9,#10,#11,#12,#13,#14,#15,#16,#17,#18 FROM _duckdb_write_view_fvfvtbcmhk;

-- ---- statement 480 ----
SELECT *
FROM person q01
WHERE (0 = 1);

-- ---- statement 481 ----
DROP TABLE observation_period;

-- ---- statement 482 ----
SELECT * FROM observation_period WHERE FALSE;

-- ---- statement 483 ----
CREATE  TABLE observation_period AS SELECT #1,#2,#3,#4,#5 FROM _duckdb_write_view_fmjhaupnob;

-- ---- statement 484 ----
SELECT *
FROM observation_period q02
WHERE (0 = 1);

-- ---- statement 485 ----
SELECT * FROM cohort1 WHERE FALSE;

-- ---- statement 486 ----
CREATE  TABLE cohort1 AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_obrdyncazl;

-- ---- statement 487 ----
SELECT *
FROM cohort1 q03
WHERE (0 = 1);

-- ---- statement 488 ----
SELECT * FROM cohort1_set WHERE FALSE;

-- ---- statement 489 ----
CREATE  TABLE cohort1_set AS SELECT #1,#2 FROM _duckdb_write_view_eqoqoeuzne;

-- ---- statement 490 ----
SELECT *
FROM cohort1_set q04
WHERE (0 = 1);

-- ---- statement 491 ----
SELECT * FROM cohort1_attrition WHERE FALSE;

-- ---- statement 492 ----
CREATE  TABLE cohort1_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_gwfkwgnzmp;

-- ---- statement 493 ----
SELECT *
FROM cohort1_attrition q05
WHERE (0 = 1);

-- ---- statement 494 ----
SELECT * FROM cohort1_codelist WHERE FALSE;

-- ---- statement 495 ----
CREATE  TABLE cohort1_codelist AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_acqotstidx;

-- ---- statement 496 ----
SELECT *
FROM cohort1_codelist q06
WHERE (0 = 1);

-- ---- statement 497 ----
SELECT * FROM cohort2 WHERE FALSE;

-- ---- statement 498 ----
CREATE  TABLE cohort2 AS SELECT #1,#2,#3,#4,#5 FROM _duckdb_write_view_ntuczmifbr;

-- ---- statement 499 ----
SELECT *
FROM cohort2 q07
WHERE (0 = 1);

-- ---- statement 500 ----
SELECT * FROM cohort2_set WHERE FALSE;

-- ---- statement 501 ----
CREATE  TABLE cohort2_set AS SELECT #1,#2 FROM _duckdb_write_view_iwzqikpzhz;

-- ---- statement 502 ----
SELECT *
FROM cohort2_set q08
WHERE (0 = 1);

-- ---- statement 503 ----
SELECT * FROM cohort2_attrition WHERE FALSE;

-- ---- statement 504 ----
CREATE  TABLE cohort2_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_iabztogikd;

-- ---- statement 505 ----
SELECT *
FROM cohort2_attrition q09
WHERE (0 = 1);

-- ---- statement 506 ----
SELECT * FROM cohort2_codelist WHERE FALSE;

-- ---- statement 507 ----
CREATE  TABLE cohort2_codelist AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_tkhbbzxtjz;

-- ---- statement 508 ----
SELECT *
FROM cohort2_codelist q10
WHERE (0 = 1);

-- ---- statement 509 ----
SELECT * FROM jeuff_test_table WHERE FALSE;

-- ---- statement 510 ----
CREATE  TABLE jeuff_test_table AS SELECT #1,#2 FROM _duckdb_write_view_bwfdqnclth;

-- ---- statement 511 ----
SELECT *
FROM jeuff_test_table q11
WHERE (0 = 1);

-- ---- statement 512 ----
SELECT *
FROM jeuff_test_table;

-- ---- statement 513 ----
CREATE TABLE main.enxst_temp_table AS SELECT *
FROM jeuff_test_table;

-- ---- statement 514 ----
SELECT * FROM enxst_temp_table WHERE FALSE;

-- ---- statement 515 ----
SELECT *
FROM enxst_temp_table q01
WHERE (0 = 1);

-- ---- statement 516 ----
DROP TABLE jeuff_test_table;

-- ---- statement 517 ----
CREATE TABLE main.jeuff_test_table AS SELECT *
FROM enxst_temp_table;

-- ---- statement 518 ----
SELECT *
FROM jeuff_test_table q01
WHERE (0 = 1);

-- ---- statement 519 ----
DROP TABLE enxst_temp_table;

-- ---- statement 520 ----
SELECT *
FROM person q02
WHERE (0 = 1);

-- ---- statement 521 ----
SELECT *
FROM observation_period q03
WHERE (0 = 1);

-- ---- statement 522 ----
SELECT * FROM visit_occurrence WHERE FALSE;

-- ---- statement 523 ----
SELECT *
FROM visit_occurrence q04
WHERE (0 = 1);

-- ---- statement 524 ----
SELECT * FROM visit_detail WHERE FALSE;

-- ---- statement 525 ----
SELECT *
FROM visit_detail q05
WHERE (0 = 1);

-- ---- statement 526 ----
SELECT * FROM condition_occurrence WHERE FALSE;

-- ---- statement 527 ----
SELECT *
FROM condition_occurrence q06
WHERE (0 = 1);

-- ---- statement 528 ----
SELECT * FROM drug_exposure WHERE FALSE;

-- ---- statement 529 ----
SELECT *
FROM drug_exposure q07
WHERE (0 = 1);

-- ---- statement 530 ----
SELECT * FROM procedure_occurrence WHERE FALSE;

-- ---- statement 531 ----
SELECT *
FROM procedure_occurrence q08
WHERE (0 = 1);

-- ---- statement 532 ----
SELECT * FROM device_exposure WHERE FALSE;

-- ---- statement 533 ----
SELECT *
FROM device_exposure q09
WHERE (0 = 1);

-- ---- statement 534 ----
SELECT * FROM measurement WHERE FALSE;

-- ---- statement 535 ----
SELECT *
FROM measurement q10
WHERE (0 = 1);

-- ---- statement 536 ----
SELECT * FROM observation WHERE FALSE;

-- ---- statement 537 ----
SELECT *
FROM observation q11
WHERE (0 = 1);

-- ---- statement 538 ----
SELECT * FROM death WHERE FALSE;

-- ---- statement 539 ----
SELECT *
FROM death q12
WHERE (0 = 1);

-- ---- statement 540 ----
SELECT * FROM note WHERE FALSE;

-- ---- statement 541 ----
SELECT *
FROM note q13
WHERE (0 = 1);

-- ---- statement 542 ----
SELECT * FROM note_nlp WHERE FALSE;

-- ---- statement 543 ----
SELECT *
FROM note_nlp q14
WHERE (0 = 1);

-- ---- statement 544 ----
SELECT * FROM specimen WHERE FALSE;

-- ---- statement 545 ----
SELECT *
FROM specimen q15
WHERE (0 = 1);

-- ---- statement 546 ----
SELECT * FROM fact_relationship WHERE FALSE;

-- ---- statement 547 ----
SELECT *
FROM fact_relationship q16
WHERE (0 = 1);

-- ---- statement 548 ----
SELECT * FROM "location" WHERE FALSE;

-- ---- statement 549 ----
SELECT *
FROM "location" q17
WHERE (0 = 1);

-- ---- statement 550 ----
SELECT * FROM care_site WHERE FALSE;

-- ---- statement 551 ----
SELECT *
FROM care_site q18
WHERE (0 = 1);

-- ---- statement 552 ----
SELECT * FROM provider WHERE FALSE;

-- ---- statement 553 ----
SELECT *
FROM provider q19
WHERE (0 = 1);

-- ---- statement 554 ----
SELECT * FROM payer_plan_period WHERE FALSE;

-- ---- statement 555 ----
SELECT *
FROM payer_plan_period q20
WHERE (0 = 1);

-- ---- statement 556 ----
SELECT * FROM "cost" WHERE FALSE;

-- ---- statement 557 ----
SELECT *
FROM "cost" q21
WHERE (0 = 1);

-- ---- statement 558 ----
SELECT * FROM drug_era WHERE FALSE;

-- ---- statement 559 ----
SELECT *
FROM drug_era q22
WHERE (0 = 1);

-- ---- statement 560 ----
SELECT * FROM dose_era WHERE FALSE;

-- ---- statement 561 ----
SELECT *
FROM dose_era q23
WHERE (0 = 1);

-- ---- statement 562 ----
SELECT * FROM condition_era WHERE FALSE;

-- ---- statement 563 ----
SELECT *
FROM condition_era q24
WHERE (0 = 1);

-- ---- statement 564 ----
SELECT * FROM metadata WHERE FALSE;

-- ---- statement 565 ----
SELECT *
FROM metadata q25
WHERE (0 = 1);

-- ---- statement 566 ----
SELECT * FROM cdm_source WHERE FALSE;

-- ---- statement 567 ----
SELECT *
FROM cdm_source q26
WHERE (0 = 1);

-- ---- statement 568 ----
SELECT * FROM concept WHERE FALSE;

-- ---- statement 569 ----
SELECT *
FROM concept q27
WHERE (0 = 1);

-- ---- statement 570 ----
SELECT * FROM vocabulary WHERE FALSE;

-- ---- statement 571 ----
SELECT *
FROM vocabulary q28
WHERE (0 = 1);

-- ---- statement 572 ----
SELECT * FROM "domain" WHERE FALSE;

-- ---- statement 573 ----
SELECT *
FROM "domain" q29
WHERE (0 = 1);

-- ---- statement 574 ----
SELECT * FROM concept_class WHERE FALSE;

-- ---- statement 575 ----
SELECT *
FROM concept_class q30
WHERE (0 = 1);

-- ---- statement 576 ----
SELECT * FROM concept_relationship WHERE FALSE;

-- ---- statement 577 ----
SELECT *
FROM concept_relationship q31
WHERE (0 = 1);

-- ---- statement 578 ----
SELECT * FROM relationship WHERE FALSE;

-- ---- statement 579 ----
SELECT *
FROM relationship q32
WHERE (0 = 1);

-- ---- statement 580 ----
SELECT * FROM concept_synonym WHERE FALSE;

-- ---- statement 581 ----
SELECT *
FROM concept_synonym q33
WHERE (0 = 1);

-- ---- statement 582 ----
SELECT * FROM concept_ancestor WHERE FALSE;

-- ---- statement 583 ----
SELECT *
FROM concept_ancestor q34
WHERE (0 = 1);

-- ---- statement 584 ----
SELECT * FROM source_to_concept_map WHERE FALSE;

-- ---- statement 585 ----
SELECT *
FROM source_to_concept_map q35
WHERE (0 = 1);

-- ---- statement 586 ----
SELECT * FROM drug_strength WHERE FALSE;

-- ---- statement 587 ----
SELECT *
FROM drug_strength q36
WHERE (0 = 1);

-- ---- statement 588 ----
SELECT concept_name
FROM concept
WHERE (concept_id IN (79833, 4039817, 4245360, 4347058, 4041231, 19004935));

-- ---- statement 589 ----
SELECT concept_name
FROM concept
LIMIT 10;

-- ---- statement 590 ----
SELECT *
FROM cohort1 q01
WHERE (0 = 1);

-- ---- statement 591 ----
SELECT *
FROM cohort1_set q02
WHERE (0 = 1);

-- ---- statement 592 ----
SELECT *
FROM cohort1_attrition q03
WHERE (0 = 1);

-- ---- statement 593 ----
SELECT *
FROM cohort1_codelist q04
WHERE (0 = 1);

-- ---- statement 594 ----
SELECT cohort_name
FROM cohort1_set;

-- ---- statement 595 ----
SELECT cohort1_set.*
FROM cohort1_set
LIMIT 1;

-- ---- statement 596 ----
CREATE TABLE main.og_092_1787233353 AS SELECT *
FROM cohort1_set;

-- ---- statement 597 ----
SELECT * FROM og_092_1787233353 WHERE FALSE;

-- ---- statement 598 ----
SELECT *
FROM og_092_1787233353 q01
WHERE (0 = 1);

-- ---- statement 599 ----
DROP TABLE cohort1_set;

-- ---- statement 600 ----
CREATE TABLE main.cohort1_set AS SELECT *
FROM og_092_1787233353;

-- ---- statement 601 ----
SELECT *
FROM cohort1_set q01
WHERE (0 = 1);

-- ---- statement 602 ----
DROP TABLE og_092_1787233353;

-- ---- statement 603 ----
SELECT cohort1_attrition.*
FROM cohort1_attrition
LIMIT 1;

-- ---- statement 604 ----
CREATE TABLE main.og_093_1787233353 AS SELECT *
FROM cohort1_attrition;

-- ---- statement 605 ----
SELECT * FROM og_093_1787233353 WHERE FALSE;

-- ---- statement 606 ----
SELECT *
FROM og_093_1787233353 q01
WHERE (0 = 1);

-- ---- statement 607 ----
DROP TABLE cohort1_attrition;

-- ---- statement 608 ----
CREATE TABLE main.cohort1_attrition AS SELECT *
FROM og_093_1787233353;

-- ---- statement 609 ----
SELECT *
FROM cohort1_attrition q01
WHERE (0 = 1);

-- ---- statement 610 ----
DROP TABLE og_093_1787233353;

-- ---- statement 611 ----
SELECT cohort1_codelist.*
FROM cohort1_codelist
LIMIT 1;

-- ---- statement 612 ----
CREATE TABLE main.og_094_1787233353 AS SELECT *
FROM cohort1_codelist;

-- ---- statement 613 ----
SELECT * FROM og_094_1787233353 WHERE FALSE;

-- ---- statement 614 ----
SELECT *
FROM og_094_1787233353 q01
WHERE (0 = 1);

-- ---- statement 615 ----
DROP TABLE cohort1_codelist;

-- ---- statement 616 ----
CREATE TABLE main.cohort1_codelist AS SELECT *
FROM og_094_1787233353;

-- ---- statement 617 ----
SELECT *
FROM cohort1_codelist q01
WHERE (0 = 1);

-- ---- statement 618 ----
DROP TABLE og_094_1787233353;

-- ---- statement 619 ----
SELECT cohort1.*
FROM cohort1
LIMIT 1;

-- ---- statement 620 ----
SELECT *
FROM cohort1_set;

-- ---- statement 621 ----
SELECT *
FROM cohort1_attrition;

-- ---- statement 622 ----
SELECT *
FROM cohort1_codelist;

-- ---- statement 623 ----
SELECT codelist_type
FROM cohort1_codelist;

-- ---- statement 624 ----
SELECT DISTINCT cohort_definition_id
FROM cohort1;

-- ---- statement 625 ----
SELECT DISTINCT cohort_definition_id
FROM cohort1_set;

-- ---- statement 626 ----
SELECT DISTINCT cohort_definition_id
FROM cohort1_attrition;

-- ---- statement 627 ----
SELECT DISTINCT cohort_definition_id
FROM cohort1_codelist;

-- ---- statement 628 ----
SELECT *
FROM cohort2 q01
WHERE (0 = 1);

-- ---- statement 629 ----
SELECT *
FROM cohort2_set q02
WHERE (0 = 1);

-- ---- statement 630 ----
SELECT *
FROM cohort2_attrition q03
WHERE (0 = 1);

-- ---- statement 631 ----
SELECT *
FROM cohort2_codelist q04
WHERE (0 = 1);

-- ---- statement 632 ----
SELECT cohort_name
FROM cohort2_set;

-- ---- statement 633 ----
SELECT cohort2_set.*
FROM cohort2_set
LIMIT 1;

-- ---- statement 634 ----
CREATE TABLE main.og_095_1787233353 AS SELECT *
FROM cohort2_set;

-- ---- statement 635 ----
SELECT * FROM og_095_1787233353 WHERE FALSE;

-- ---- statement 636 ----
SELECT *
FROM og_095_1787233353 q01
WHERE (0 = 1);

-- ---- statement 637 ----
DROP TABLE cohort2_set;

-- ---- statement 638 ----
CREATE TABLE main.cohort2_set AS SELECT *
FROM og_095_1787233353;

-- ---- statement 639 ----
SELECT *
FROM cohort2_set q01
WHERE (0 = 1);

-- ---- statement 640 ----
DROP TABLE og_095_1787233353;

-- ---- statement 641 ----
SELECT cohort2_attrition.*
FROM cohort2_attrition
LIMIT 1;

-- ---- statement 642 ----
CREATE TABLE main.og_096_1787233353 AS SELECT *
FROM cohort2_attrition;

-- ---- statement 643 ----
SELECT * FROM og_096_1787233353 WHERE FALSE;

-- ---- statement 644 ----
SELECT *
FROM og_096_1787233353 q01
WHERE (0 = 1);

-- ---- statement 645 ----
DROP TABLE cohort2_attrition;

-- ---- statement 646 ----
CREATE TABLE main.cohort2_attrition AS SELECT *
FROM og_096_1787233353;

-- ---- statement 647 ----
SELECT *
FROM cohort2_attrition q01
WHERE (0 = 1);

-- ---- statement 648 ----
DROP TABLE og_096_1787233353;

-- ---- statement 649 ----
SELECT cohort2_codelist.*
FROM cohort2_codelist
LIMIT 1;

-- ---- statement 650 ----
CREATE TABLE main.og_097_1787233353 AS SELECT *
FROM cohort2_codelist;

-- ---- statement 651 ----
SELECT * FROM og_097_1787233353 WHERE FALSE;

-- ---- statement 652 ----
SELECT *
FROM og_097_1787233353 q01
WHERE (0 = 1);

-- ---- statement 653 ----
DROP TABLE cohort2_codelist;

-- ---- statement 654 ----
CREATE TABLE main.cohort2_codelist AS SELECT *
FROM og_097_1787233353;

-- ---- statement 655 ----
SELECT *
FROM cohort2_codelist q01
WHERE (0 = 1);

-- ---- statement 656 ----
DROP TABLE og_097_1787233353;

-- ---- statement 657 ----
SELECT cohort2.*
FROM cohort2
LIMIT 1;

-- ---- statement 658 ----
SELECT *
FROM cohort2_set;

-- ---- statement 659 ----
SELECT *
FROM cohort2_attrition;

-- ---- statement 660 ----
SELECT *
FROM cohort2_codelist;

-- ---- statement 661 ----
SELECT codelist_type
FROM cohort2_codelist;

-- ---- statement 662 ----
SELECT DISTINCT cohort_definition_id
FROM cohort2;

-- ---- statement 663 ----
SELECT DISTINCT cohort_definition_id
FROM cohort2_set;

-- ---- statement 664 ----
SELECT DISTINCT cohort_definition_id
FROM cohort2_attrition;

-- ---- statement 665 ----
SELECT DISTINCT cohort_definition_id
FROM cohort2_codelist;

-- ---- statement 666 ----
SELECT cohort_definition_id
FROM cohort2
LIMIT 1;

-- ---- statement 667 ----
SELECT * FROM tmp_016_og_099_1787233353 WHERE FALSE;

-- ---- statement 668 ----
CREATE  TABLE tmp_016_og_099_1787233353 AS SELECT #1,#2 FROM _duckdb_write_view_tefjbkjtqj;

-- ---- statement 669 ----
SELECT *
FROM tmp_016_og_099_1787233353 q01
WHERE (0 = 1);

-- ---- statement 670 ----
CREATE TABLE main.tmp_016_og_100_1787233353 AS SELECT
  LHS.*,
  observation_period_start_date AS id_fno,
  observation_period_end_date AS id_njy
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM cohort1
) LHS
INNER JOIN observation_period
  ON (LHS.subject_id = observation_period.person_id);

-- ---- statement 671 ----
SELECT * FROM tmp_016_og_100_1787233353 WHERE FALSE;

-- ---- statement 672 ----
SELECT *
FROM tmp_016_og_100_1787233353 q01
WHERE (0 = 1);

-- ---- statement 673 ----
CREATE TABLE main.tmp_016_og_101_1787233353 AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_fno) AS INTEGER) AS id_fno,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_njy) AS INTEGER) AS id_njy
FROM tmp_016_og_100_1787233353
WHERE (cohort_start_date >= id_fno AND cohort_start_date <= id_njy);

-- ---- statement 674 ----
SELECT * FROM tmp_016_og_101_1787233353 WHERE FALSE;

-- ---- statement 675 ----
SELECT *
FROM tmp_016_og_101_1787233353 q01
WHERE (0 = 1);

-- ---- statement 676 ----
CREATE TABLE main.tmp_016_og_102_1787233353 AS SELECT
  subject_id,
  index_date,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date AS index_date
        FROM cohort1
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      subject_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      id_name
    FROM (
      SELECT
        subject_id,
        cohort_start_date AS start_date,
        cohort_end_date AS end_date,
        id_name
      FROM cohort2
      INNER JOIN tmp_016_og_099_1787233353
        ON (cohort2.cohort_definition_id = tmp_016_og_099_1787233353.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 677 ----
SELECT * FROM tmp_016_og_102_1787233353 WHERE FALSE;

-- ---- statement 678 ----
SELECT *
FROM tmp_016_og_102_1787233353 q01
WHERE (0 = 1);

-- ---- statement 679 ----
CREATE TABLE main.tmp_016_og_103_1787233353 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_016_og_102_1787233353
WHERE ("end" >= 0.0 AND "start" <= 365.0);

-- ---- statement 680 ----
SELECT * FROM tmp_016_og_103_1787233353 WHERE FALSE;

-- ---- statement 681 ----
SELECT *
FROM tmp_016_og_103_1787233353 q01
WHERE (0 = 1);

-- ---- statement 682 ----
CREATE TABLE main.tmp_016_og_104_1787233353 AS SELECT q01.*, '0_to_365' AS window_name
FROM (
  SELECT subject_id, index_date, id_name, TRY_CAST(COUNT(*) AS DOUBLE) AS count
  FROM tmp_016_og_103_1787233353
  GROUP BY subject_id, index_date, id_name
) q01;

-- ---- statement 683 ----
SELECT * FROM tmp_016_og_104_1787233353 WHERE FALSE;

-- ---- statement 684 ----
SELECT *
FROM tmp_016_og_104_1787233353 q01
WHERE (0 = 1);

-- ---- statement 685 ----
SELECT DISTINCT id_name, window_name
FROM tmp_016_og_104_1787233353;

-- ---- statement 686 ----
CREATE TABLE main.tmp_016_og_105_1787233353 AS SELECT
  subject_id,
  index_date AS cohort_start_date,
  MAX(CASE WHEN (id_name = 'var_1' AND window_name = '0_to_365') THEN count WHEN NOT (id_name = 'var_1' AND window_name = '0_to_365') THEN 0.0 END) AS var_1_0_to_365,
  MAX(CASE WHEN (id_name = 'var_2' AND window_name = '0_to_365') THEN count WHEN NOT (id_name = 'var_2' AND window_name = '0_to_365') THEN 0.0 END) AS var_2_0_to_365
FROM tmp_016_og_104_1787233353
GROUP BY subject_id, index_date;

-- ---- statement 687 ----
SELECT * FROM tmp_016_og_105_1787233353 WHERE FALSE;

-- ---- statement 688 ----
SELECT *
FROM tmp_016_og_105_1787233353 q01
WHERE (0 = 1);

-- ---- statement 689 ----
CREATE TABLE main.tmp_016_og_106_1787233353 AS SELECT cohort1.*, var_1_0_to_365, var_2_0_to_365
FROM cohort1
LEFT JOIN tmp_016_og_105_1787233353
  ON (
    cohort1.subject_id = tmp_016_og_105_1787233353.subject_id AND
    cohort1.cohort_start_date = tmp_016_og_105_1787233353.cohort_start_date
  );

-- ---- statement 690 ----
SELECT * FROM tmp_016_og_106_1787233353 WHERE FALSE;

-- ---- statement 691 ----
SELECT *
FROM tmp_016_og_106_1787233353 q01
WHERE (0 = 1);

-- ---- statement 692 ----
CREATE TABLE main.tmp_016_og_107_1787233353 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE WHEN ((var_1_0_to_365 IS NULL)) THEN 0.0 WHEN NOT ((var_1_0_to_365 IS NULL)) THEN var_1_0_to_365 END AS var_1_0_to_365,
  CASE WHEN ((var_2_0_to_365 IS NULL)) THEN 0.0 WHEN NOT ((var_2_0_to_365 IS NULL)) THEN var_2_0_to_365 END AS var_2_0_to_365
FROM tmp_016_og_106_1787233353;

-- ---- statement 693 ----
SELECT * FROM tmp_016_og_107_1787233353 WHERE FALSE;

-- ---- statement 694 ----
SELECT *
FROM tmp_016_og_107_1787233353 q01
WHERE (0 = 1);

-- ---- statement 695 ----
CREATE TABLE main.tmp_015_og_098_1787233353 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE WHEN (id_fno <= 365.0 AND id_njy >= 0.0) THEN var_1_0_to_365 WHEN NOT (id_fno <= 365.0 AND id_njy >= 0.0) THEN NULL END AS var_1_0_to_365,
  CASE WHEN (id_fno <= 365.0 AND id_njy >= 0.0) THEN var_2_0_to_365 WHEN NOT (id_fno <= 365.0 AND id_njy >= 0.0) THEN NULL END AS var_2_0_to_365
FROM (
  SELECT tmp_016_og_107_1787233353.*, id_fno, id_njy
  FROM tmp_016_og_107_1787233353
  LEFT JOIN tmp_016_og_101_1787233353
    ON (
      tmp_016_og_107_1787233353.subject_id = tmp_016_og_101_1787233353.subject_id AND
      tmp_016_og_107_1787233353.cohort_start_date = tmp_016_og_101_1787233353.cohort_start_date
    )
) q01;

-- ---- statement 696 ----
SELECT * FROM tmp_015_og_098_1787233353 WHERE FALSE;

-- ---- statement 697 ----
SELECT *
FROM tmp_015_og_098_1787233353 q01
WHERE (0 = 1);

-- ---- statement 698 ----
DROP TABLE tmp_016_og_099_1787233353;

-- ---- statement 699 ----
DROP TABLE tmp_016_og_100_1787233353;

-- ---- statement 700 ----
DROP TABLE tmp_016_og_101_1787233353;

-- ---- statement 701 ----
DROP TABLE tmp_016_og_102_1787233353;

-- ---- statement 702 ----
DROP TABLE tmp_016_og_103_1787233353;

-- ---- statement 703 ----
DROP TABLE tmp_016_og_104_1787233353;

-- ---- statement 704 ----
DROP TABLE tmp_016_og_105_1787233353;

-- ---- statement 705 ----
DROP TABLE tmp_016_og_106_1787233353;

-- ---- statement 706 ----
DROP TABLE tmp_016_og_107_1787233353;

-- ---- statement 707 ----
SELECT * FROM tmp_017_og_109_1787233353 WHERE FALSE;

-- ---- statement 708 ----
CREATE  TABLE tmp_017_og_109_1787233353 AS SELECT #1,#2 FROM _duckdb_write_view_tmwbfnoadu;

-- ---- statement 709 ----
SELECT *
FROM tmp_017_og_109_1787233353 q01
WHERE (0 = 1);

-- ---- statement 710 ----
CREATE TABLE main.tmp_017_og_110_1787233353 AS SELECT
  LHS.*,
  observation_period_start_date AS id_hbv,
  observation_period_end_date AS id_zwc
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM cohort1
) LHS
INNER JOIN observation_period
  ON (LHS.subject_id = observation_period.person_id);

-- ---- statement 711 ----
SELECT * FROM tmp_017_og_110_1787233353 WHERE FALSE;

-- ---- statement 712 ----
SELECT *
FROM tmp_017_og_110_1787233353 q01
WHERE (0 = 1);

-- ---- statement 713 ----
CREATE TABLE main.tmp_017_og_111_1787233353 AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_hbv) AS INTEGER) AS id_hbv,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_zwc) AS INTEGER) AS id_zwc
FROM tmp_017_og_110_1787233353
WHERE (cohort_start_date >= id_hbv AND cohort_start_date <= id_zwc);

-- ---- statement 714 ----
SELECT * FROM tmp_017_og_111_1787233353 WHERE FALSE;

-- ---- statement 715 ----
SELECT *
FROM tmp_017_og_111_1787233353 q01
WHERE (0 = 1);

-- ---- statement 716 ----
CREATE TABLE main.tmp_017_og_112_1787233353 AS SELECT
  subject_id,
  index_date,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date AS index_date
        FROM cohort1
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      subject_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      id_name
    FROM (
      SELECT
        subject_id,
        cohort_start_date AS start_date,
        cohort_end_date AS end_date,
        id_name
      FROM cohort2
      INNER JOIN tmp_017_og_109_1787233353
        ON (cohort2.cohort_definition_id = tmp_017_og_109_1787233353.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 717 ----
SELECT * FROM tmp_017_og_112_1787233353 WHERE FALSE;

-- ---- statement 718 ----
SELECT *
FROM tmp_017_og_112_1787233353 q01
WHERE (0 = 1);

-- ---- statement 719 ----
CREATE TABLE main.tmp_017_og_113_1787233353 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_017_og_112_1787233353
WHERE ("end" >= 0.0 AND "start" <= 365.0);

-- ---- statement 720 ----
SELECT * FROM tmp_017_og_113_1787233353 WHERE FALSE;

-- ---- statement 721 ----
SELECT *
FROM tmp_017_og_113_1787233353 q01
WHERE (0 = 1);

-- ---- statement 722 ----
CREATE TABLE main.tmp_017_og_114_1787233354 AS SELECT q01.*, '0_to_365' AS window_name
FROM (
  SELECT q01.*, 1.0 AS flag
  FROM (
    SELECT DISTINCT subject_id, index_date, id_name
    FROM tmp_017_og_113_1787233353
  ) q01
) q01;

-- ---- statement 723 ----
SELECT * FROM tmp_017_og_114_1787233354 WHERE FALSE;

-- ---- statement 724 ----
SELECT *
FROM tmp_017_og_114_1787233354 q01
WHERE (0 = 1);

-- ---- statement 725 ----
SELECT DISTINCT id_name, window_name
FROM tmp_017_og_114_1787233354;

-- ---- statement 726 ----
CREATE TABLE main.tmp_017_og_115_1787233354 AS SELECT
  subject_id,
  index_date AS cohort_start_date,
  MAX(CASE WHEN (id_name = 'var_1' AND window_name = '0_to_365') THEN flag WHEN NOT (id_name = 'var_1' AND window_name = '0_to_365') THEN 0.0 END) AS var_1_0_to_365,
  MAX(CASE WHEN (id_name = 'var_2' AND window_name = '0_to_365') THEN flag WHEN NOT (id_name = 'var_2' AND window_name = '0_to_365') THEN 0.0 END) AS var_2_0_to_365
FROM tmp_017_og_114_1787233354
GROUP BY subject_id, index_date;

-- ---- statement 727 ----
SELECT * FROM tmp_017_og_115_1787233354 WHERE FALSE;

-- ---- statement 728 ----
SELECT *
FROM tmp_017_og_115_1787233354 q01
WHERE (0 = 1);

-- ---- statement 729 ----
CREATE TABLE main.tmp_017_og_116_1787233354 AS SELECT cohort1.*, var_1_0_to_365, var_2_0_to_365
FROM cohort1
LEFT JOIN tmp_017_og_115_1787233354
  ON (
    cohort1.subject_id = tmp_017_og_115_1787233354.subject_id AND
    cohort1.cohort_start_date = tmp_017_og_115_1787233354.cohort_start_date
  );

-- ---- statement 730 ----
SELECT * FROM tmp_017_og_116_1787233354 WHERE FALSE;

-- ---- statement 731 ----
SELECT *
FROM tmp_017_og_116_1787233354 q01
WHERE (0 = 1);

-- ---- statement 732 ----
CREATE TABLE main.tmp_017_og_117_1787233354 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE WHEN ((var_1_0_to_365 IS NULL)) THEN 0.0 WHEN NOT ((var_1_0_to_365 IS NULL)) THEN var_1_0_to_365 END AS var_1_0_to_365,
  CASE WHEN ((var_2_0_to_365 IS NULL)) THEN 0.0 WHEN NOT ((var_2_0_to_365 IS NULL)) THEN var_2_0_to_365 END AS var_2_0_to_365
FROM tmp_017_og_116_1787233354;

-- ---- statement 733 ----
SELECT * FROM tmp_017_og_117_1787233354 WHERE FALSE;

-- ---- statement 734 ----
SELECT *
FROM tmp_017_og_117_1787233354 q01
WHERE (0 = 1);

-- ---- statement 735 ----
CREATE TABLE main.tmp_015_og_108_1787233353 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE WHEN (id_hbv <= 365.0 AND id_zwc >= 0.0) THEN var_1_0_to_365 WHEN NOT (id_hbv <= 365.0 AND id_zwc >= 0.0) THEN NULL END AS var_1_0_to_365,
  CASE WHEN (id_hbv <= 365.0 AND id_zwc >= 0.0) THEN var_2_0_to_365 WHEN NOT (id_hbv <= 365.0 AND id_zwc >= 0.0) THEN NULL END AS var_2_0_to_365
FROM (
  SELECT tmp_017_og_117_1787233354.*, id_hbv, id_zwc
  FROM tmp_017_og_117_1787233354
  LEFT JOIN tmp_017_og_111_1787233353
    ON (
      tmp_017_og_117_1787233354.subject_id = tmp_017_og_111_1787233353.subject_id AND
      tmp_017_og_117_1787233354.cohort_start_date = tmp_017_og_111_1787233353.cohort_start_date
    )
) q01;

-- ---- statement 736 ----
SELECT * FROM tmp_015_og_108_1787233353 WHERE FALSE;

-- ---- statement 737 ----
SELECT *
FROM tmp_015_og_108_1787233353 q01
WHERE (0 = 1);

-- ---- statement 738 ----
DROP TABLE tmp_017_og_109_1787233353;

-- ---- statement 739 ----
DROP TABLE tmp_017_og_110_1787233353;

-- ---- statement 740 ----
DROP TABLE tmp_017_og_111_1787233353;

-- ---- statement 741 ----
DROP TABLE tmp_017_og_112_1787233353;

-- ---- statement 742 ----
DROP TABLE tmp_017_og_113_1787233353;

-- ---- statement 743 ----
DROP TABLE tmp_017_og_114_1787233354;

-- ---- statement 744 ----
DROP TABLE tmp_017_og_115_1787233354;

-- ---- statement 745 ----
DROP TABLE tmp_017_og_116_1787233354;

-- ---- statement 746 ----
DROP TABLE tmp_017_og_117_1787233354;

-- ---- statement 747 ----
SELECT * FROM tmp_018_og_119_1787233354 WHERE FALSE;

-- ---- statement 748 ----
CREATE  TABLE tmp_018_og_119_1787233354 AS SELECT #1,#2 FROM _duckdb_write_view_vqtjlhtifx;

-- ---- statement 749 ----
SELECT *
FROM tmp_018_og_119_1787233354 q01
WHERE (0 = 1);

-- ---- statement 750 ----
CREATE TABLE main.tmp_018_og_120_1787233354 AS SELECT
  subject_id,
  index_date,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date AS index_date
        FROM cohort1
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      subject_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      id_name
    FROM (
      SELECT
        subject_id,
        cohort_start_date AS start_date,
        cohort_end_date AS end_date,
        id_name
      FROM cohort2
      INNER JOIN tmp_018_og_119_1787233354
        ON (cohort2.cohort_definition_id = tmp_018_og_119_1787233354.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 751 ----
SELECT * FROM tmp_018_og_120_1787233354 WHERE FALSE;

-- ---- statement 752 ----
SELECT *
FROM tmp_018_og_120_1787233354 q01
WHERE (0 = 1);

-- ---- statement 753 ----
CREATE TABLE main.tmp_018_og_121_1787233354 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_018_og_120_1787233354
WHERE ("end" >= 0.0 AND "start" <= 365.0);

-- ---- statement 754 ----
SELECT * FROM tmp_018_og_121_1787233354 WHERE FALSE;

-- ---- statement 755 ----
SELECT *
FROM tmp_018_og_121_1787233354 q01
WHERE (0 = 1);

-- ---- statement 756 ----
CREATE TABLE main.tmp_018_og_122_1787233354 AS SELECT subject_id, index_date, id_name, date, '0_to_365' AS window_name
FROM (
  SELECT
    q01.*,
    TRY_CAST(DATE_ADD(index_date, INTERVAL ("days") day) AS DATE) AS date
  FROM (
    SELECT subject_id, index_date, id_name, MIN("start") AS "days"
    FROM tmp_018_og_121_1787233354
    GROUP BY subject_id, index_date, id_name
  ) q01
) q01;

-- ---- statement 757 ----
SELECT * FROM tmp_018_og_122_1787233354 WHERE FALSE;

-- ---- statement 758 ----
SELECT *
FROM tmp_018_og_122_1787233354 q01
WHERE (0 = 1);

-- ---- statement 759 ----
SELECT DISTINCT id_name, window_name
FROM tmp_018_og_122_1787233354;

-- ---- statement 760 ----
CREATE TABLE main.tmp_018_og_123_1787233354 AS SELECT cohort1.*, var_2_0_to_365, var_1_0_to_365
FROM cohort1
LEFT JOIN (
  SELECT
    subject_id,
    index_date AS cohort_start_date,
    MAX(CASE WHEN (id_name = 'var_2' AND window_name = '0_to_365') THEN date END) AS var_2_0_to_365,
    MAX(CASE WHEN (id_name = 'var_1' AND window_name = '0_to_365') THEN date END) AS var_1_0_to_365
  FROM (
    SELECT subject_id, index_date, date, id_name, window_name
    FROM tmp_018_og_122_1787233354
  ) q01
  GROUP BY subject_id, index_date
) RHS
  ON (
    cohort1.subject_id = RHS.subject_id AND
    cohort1.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 761 ----
SELECT * FROM tmp_018_og_123_1787233354 WHERE FALSE;

-- ---- statement 762 ----
SELECT *
FROM tmp_018_og_123_1787233354 q01
WHERE (0 = 1);

-- ---- statement 763 ----
CREATE TABLE main.tmp_015_og_118_1787233354 AS SELECT *
FROM tmp_018_og_123_1787233354;

-- ---- statement 764 ----
SELECT * FROM tmp_015_og_118_1787233354 WHERE FALSE;

-- ---- statement 765 ----
SELECT *
FROM tmp_015_og_118_1787233354 q01
WHERE (0 = 1);

-- ---- statement 766 ----
DROP TABLE tmp_018_og_119_1787233354;

-- ---- statement 767 ----
DROP TABLE tmp_018_og_120_1787233354;

-- ---- statement 768 ----
DROP TABLE tmp_018_og_121_1787233354;

-- ---- statement 769 ----
DROP TABLE tmp_018_og_122_1787233354;

-- ---- statement 770 ----
DROP TABLE tmp_018_og_123_1787233354;

-- ---- statement 771 ----
SELECT * FROM tmp_019_og_125_1787233354 WHERE FALSE;

-- ---- statement 772 ----
CREATE  TABLE tmp_019_og_125_1787233354 AS SELECT #1,#2 FROM _duckdb_write_view_duozjmodaw;

-- ---- statement 773 ----
SELECT *
FROM tmp_019_og_125_1787233354 q01
WHERE (0 = 1);

-- ---- statement 774 ----
CREATE TABLE main.tmp_019_og_126_1787233354 AS SELECT
  subject_id,
  index_date,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date AS index_date
        FROM cohort1
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      subject_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      id_name
    FROM (
      SELECT
        subject_id,
        cohort_start_date AS start_date,
        cohort_end_date AS end_date,
        id_name
      FROM cohort2
      INNER JOIN tmp_019_og_125_1787233354
        ON (cohort2.cohort_definition_id = tmp_019_og_125_1787233354.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 775 ----
SELECT * FROM tmp_019_og_126_1787233354 WHERE FALSE;

-- ---- statement 776 ----
SELECT *
FROM tmp_019_og_126_1787233354 q01
WHERE (0 = 1);

-- ---- statement 777 ----
CREATE TABLE main.tmp_019_og_127_1787233354 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_019_og_126_1787233354
WHERE ("end" >= 0.0 AND "start" <= 365.0);

-- ---- statement 778 ----
SELECT * FROM tmp_019_og_127_1787233354 WHERE FALSE;

-- ---- statement 779 ----
SELECT *
FROM tmp_019_og_127_1787233354 q01
WHERE (0 = 1);

-- ---- statement 780 ----
CREATE TABLE main.tmp_019_og_128_1787233354 AS SELECT q01.*, '0_to_365' AS window_name
FROM (
  SELECT subject_id, index_date, id_name, MIN("start") AS "days"
  FROM tmp_019_og_127_1787233354
  GROUP BY subject_id, index_date, id_name
) q01;

-- ---- statement 781 ----
SELECT * FROM tmp_019_og_128_1787233354 WHERE FALSE;

-- ---- statement 782 ----
SELECT *
FROM tmp_019_og_128_1787233354 q01
WHERE (0 = 1);

-- ---- statement 783 ----
SELECT DISTINCT id_name, window_name
FROM tmp_019_og_128_1787233354;

-- ---- statement 784 ----
CREATE TABLE main.tmp_019_og_129_1787233354 AS SELECT cohort1.*, var_1_0_to_365, var_2_0_to_365
FROM cohort1
LEFT JOIN (
  SELECT
    subject_id,
    index_date AS cohort_start_date,
    MAX(CASE WHEN (id_name = 'var_1' AND window_name = '0_to_365') THEN "days" END) AS var_1_0_to_365,
    MAX(CASE WHEN (id_name = 'var_2' AND window_name = '0_to_365') THEN "days" END) AS var_2_0_to_365
  FROM (
    SELECT subject_id, index_date, "days", id_name, window_name
    FROM tmp_019_og_128_1787233354
  ) q01
  GROUP BY subject_id, index_date
) RHS
  ON (
    cohort1.subject_id = RHS.subject_id AND
    cohort1.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 785 ----
SELECT * FROM tmp_019_og_129_1787233354 WHERE FALSE;

-- ---- statement 786 ----
SELECT *
FROM tmp_019_og_129_1787233354 q01
WHERE (0 = 1);

-- ---- statement 787 ----
CREATE TABLE main.tmp_015_og_124_1787233354 AS SELECT *
FROM tmp_019_og_129_1787233354;

-- ---- statement 788 ----
SELECT * FROM tmp_015_og_124_1787233354 WHERE FALSE;

-- ---- statement 789 ----
SELECT *
FROM tmp_015_og_124_1787233354 q01
WHERE (0 = 1);

-- ---- statement 790 ----
DROP TABLE tmp_019_og_125_1787233354;

-- ---- statement 791 ----
DROP TABLE tmp_019_og_126_1787233354;

-- ---- statement 792 ----
DROP TABLE tmp_019_og_127_1787233354;

-- ---- statement 793 ----
DROP TABLE tmp_019_og_128_1787233354;

-- ---- statement 794 ----
DROP TABLE tmp_019_og_129_1787233354;

-- ---- statement 795 ----
SELECT * FROM tmp_020_og_131_1787233354 WHERE FALSE;

-- ---- statement 796 ----
CREATE  TABLE tmp_020_og_131_1787233354 AS SELECT #1,#2 FROM _duckdb_write_view_dllsfrnlmg;

-- ---- statement 797 ----
SELECT *
FROM tmp_020_og_131_1787233354 q01
WHERE (0 = 1);

-- ---- statement 798 ----
CREATE TABLE main.tmp_020_og_132_1787233354 AS SELECT
  subject_id,
  index_date,
  test_result,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, test_result, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date AS index_date
        FROM cohort1
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      subject_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      test_result,
      id_name
    FROM (
      SELECT
        subject_id,
        cohort_start_date AS start_date,
        cohort_end_date AS end_date,
        test_result,
        id_name
      FROM cohort2
      INNER JOIN tmp_020_og_131_1787233354
        ON (cohort2.cohort_definition_id = tmp_020_og_131_1787233354.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 799 ----
SELECT * FROM tmp_020_og_132_1787233354 WHERE FALSE;

-- ---- statement 800 ----
SELECT *
FROM tmp_020_og_132_1787233354 q01
WHERE (0 = 1);

-- ---- statement 801 ----
CREATE TABLE main.tmp_020_og_133_1787233355 AS SELECT subject_id, index_date, test_result, id_name, "start"
FROM tmp_020_og_132_1787233354
WHERE ("end" >= 0.0 AND "start" <= 365.0);

-- ---- statement 802 ----
SELECT * FROM tmp_020_og_133_1787233355 WHERE FALSE;

-- ---- statement 803 ----
SELECT *
FROM tmp_020_og_133_1787233355 q01
WHERE (0 = 1);

-- ---- statement 804 ----
CREATE TABLE main.tmp_020_og_134_1787233355 AS SELECT subject_id, index_date, id_name, test_result, '0_to_365' AS window_name
FROM (
  SELECT
    q01.*,
    MIN("days") OVER (PARTITION BY subject_id, index_date, id_name) AS col01
  FROM (
    SELECT subject_id, index_date, id_name, test_result, "start" AS "days"
    FROM tmp_020_og_133_1787233355
  ) q01
) q01
WHERE ("days" = col01);

-- ---- statement 805 ----
SELECT * FROM tmp_020_og_134_1787233355 WHERE FALSE;

-- ---- statement 806 ----
SELECT *
FROM tmp_020_og_134_1787233355 q01
WHERE (0 = 1);

-- ---- statement 807 ----
SELECT COUNT(*) AS n
FROM (
  SELECT subject_id, index_date, test_result, id_name, window_name
  FROM (
    SELECT
      subject_id,
      index_date,
      test_result,
      id_name,
      window_name,
      COUNT(*) OVER (PARTITION BY subject_id, index_date, id_name, window_name) AS col01
    FROM tmp_020_og_134_1787233355
  ) q01
  WHERE (col01 > 1.0)
) q01;

-- ---- statement 808 ----
SELECT DISTINCT id_name, window_name
FROM tmp_020_og_134_1787233355;

-- ---- statement 809 ----
CREATE TABLE main.tmp_020_og_135_1787233355 AS SELECT cohort1.*, var_2_0_to_365, var_1_0_to_365
FROM cohort1
LEFT JOIN (
  SELECT
    subject_id,
    index_date AS cohort_start_date,
    MAX(CASE WHEN (id_name = 'var_2' AND window_name = '0_to_365') THEN test_result END) AS var_2_0_to_365,
    MAX(CASE WHEN (id_name = 'var_1' AND window_name = '0_to_365') THEN test_result END) AS var_1_0_to_365
  FROM (
    SELECT subject_id, index_date, test_result, id_name, window_name
    FROM tmp_020_og_134_1787233355
  ) q01
  GROUP BY subject_id, index_date
) RHS
  ON (
    cohort1.subject_id = RHS.subject_id AND
    cohort1.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 810 ----
SELECT * FROM tmp_020_og_135_1787233355 WHERE FALSE;

-- ---- statement 811 ----
SELECT *
FROM tmp_020_og_135_1787233355 q01
WHERE (0 = 1);

-- ---- statement 812 ----
CREATE TABLE main.tmp_015_og_130_1787233354 AS SELECT *
FROM tmp_020_og_135_1787233355;

-- ---- statement 813 ----
SELECT * FROM tmp_015_og_130_1787233354 WHERE FALSE;

-- ---- statement 814 ----
SELECT *
FROM tmp_015_og_130_1787233354 q01
WHERE (0 = 1);

-- ---- statement 815 ----
DROP TABLE tmp_020_og_131_1787233354;

-- ---- statement 816 ----
DROP TABLE tmp_020_og_132_1787233354;

-- ---- statement 817 ----
DROP TABLE tmp_020_og_133_1787233355;

-- ---- statement 818 ----
DROP TABLE tmp_020_og_134_1787233355;

-- ---- statement 819 ----
DROP TABLE tmp_020_og_135_1787233355;

-- ---- statement 820 ----
SELECT * FROM tmp_021_og_137_1787233355 WHERE FALSE;

-- ---- statement 821 ----
CREATE  TABLE tmp_021_og_137_1787233355 AS SELECT #1,#2 FROM _duckdb_write_view_ynzlpeprjt;

-- ---- statement 822 ----
SELECT *
FROM tmp_021_og_137_1787233355 q01
WHERE (0 = 1);

-- ---- statement 823 ----
CREATE TABLE main.tmp_021_og_138_1787233355 AS SELECT
  LHS.*,
  observation_period_start_date AS id_gpe,
  observation_period_end_date AS id_dgz
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM cohort1
) LHS
INNER JOIN observation_period
  ON (LHS.subject_id = observation_period.person_id);

-- ---- statement 824 ----
SELECT * FROM tmp_021_og_138_1787233355 WHERE FALSE;

-- ---- statement 825 ----
SELECT *
FROM tmp_021_og_138_1787233355 q01
WHERE (0 = 1);

-- ---- statement 826 ----
CREATE TABLE main.tmp_021_og_139_1787233355 AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_gpe) AS INTEGER) AS id_gpe,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_dgz) AS INTEGER) AS id_dgz
FROM tmp_021_og_138_1787233355
WHERE (cohort_start_date >= id_gpe AND cohort_start_date <= id_dgz);

-- ---- statement 827 ----
SELECT * FROM tmp_021_og_139_1787233355 WHERE FALSE;

-- ---- statement 828 ----
SELECT *
FROM tmp_021_og_139_1787233355 q01
WHERE (0 = 1);

-- ---- statement 829 ----
CREATE TABLE main.tmp_021_og_140_1787233355 AS SELECT
  subject_id,
  index_date,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date AS index_date
        FROM cohort1
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      subject_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      id_name
    FROM (
      SELECT
        subject_id,
        cohort_start_date AS start_date,
        cohort_end_date AS end_date,
        id_name
      FROM cohort2
      INNER JOIN tmp_021_og_137_1787233355
        ON (cohort2.cohort_definition_id = tmp_021_og_137_1787233355.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 830 ----
SELECT * FROM tmp_021_og_140_1787233355 WHERE FALSE;

-- ---- statement 831 ----
SELECT *
FROM tmp_021_og_140_1787233355 q01
WHERE (0 = 1);

-- ---- statement 832 ----
CREATE TABLE main.tmp_021_og_141_1787233355 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_021_og_140_1787233355
WHERE ("end" >= -365.0 AND "start" <= -1.0);

-- ---- statement 833 ----
SELECT * FROM tmp_021_og_141_1787233355 WHERE FALSE;

-- ---- statement 834 ----
SELECT *
FROM tmp_021_og_141_1787233355 q01
WHERE (0 = 1);

-- ---- statement 835 ----
CREATE TABLE main.tmp_021_og_142_1787233355 AS SELECT q01.*, 'm365_to_m1' AS window_name
FROM (
  SELECT subject_id, index_date, id_name, TRY_CAST(COUNT(*) AS DOUBLE) AS count
  FROM tmp_021_og_141_1787233355
  GROUP BY subject_id, index_date, id_name
) q01;

-- ---- statement 836 ----
SELECT * FROM tmp_021_og_142_1787233355 WHERE FALSE;

-- ---- statement 837 ----
SELECT *
FROM tmp_021_og_142_1787233355 q01
WHERE (0 = 1);

-- ---- statement 838 ----
CREATE TABLE main.tmp_021_og_143_1787233355 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_021_og_140_1787233355
WHERE ("end" >= 0.0 AND "start" <= 0.0);

-- ---- statement 839 ----
SELECT * FROM tmp_021_og_143_1787233355 WHERE FALSE;

-- ---- statement 840 ----
SELECT *
FROM tmp_021_og_143_1787233355 q01
WHERE (0 = 1);

-- ---- statement 841 ----
CREATE TABLE main.tmp_021_og_144_1787233355 AS SELECT *
FROM tmp_021_og_142_1787233355

UNION ALL

SELECT q01.*, '0_to_0' AS window_name
FROM (
  SELECT subject_id, index_date, id_name, TRY_CAST(COUNT(*) AS DOUBLE) AS count
  FROM tmp_021_og_143_1787233355
  GROUP BY subject_id, index_date, id_name
) q01;

-- ---- statement 842 ----
SELECT * FROM tmp_021_og_144_1787233355 WHERE FALSE;

-- ---- statement 843 ----
SELECT *
FROM tmp_021_og_144_1787233355 q01
WHERE (0 = 1);

-- ---- statement 844 ----
CREATE TABLE main.tmp_021_og_145_1787233355 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_021_og_140_1787233355
WHERE ("end" >= 1.0 AND "start" <= 365.0);

-- ---- statement 845 ----
SELECT * FROM tmp_021_og_145_1787233355 WHERE FALSE;

-- ---- statement 846 ----
SELECT *
FROM tmp_021_og_145_1787233355 q01
WHERE (0 = 1);

-- ---- statement 847 ----
CREATE TABLE main.tmp_021_og_146_1787233355 AS SELECT *
FROM tmp_021_og_144_1787233355

UNION ALL

SELECT q01.*, '1_to_365' AS window_name
FROM (
  SELECT subject_id, index_date, id_name, TRY_CAST(COUNT(*) AS DOUBLE) AS count
  FROM tmp_021_og_145_1787233355
  GROUP BY subject_id, index_date, id_name
) q01;

-- ---- statement 848 ----
SELECT * FROM tmp_021_og_146_1787233355 WHERE FALSE;

-- ---- statement 849 ----
SELECT *
FROM tmp_021_og_146_1787233355 q01
WHERE (0 = 1);

-- ---- statement 850 ----
SELECT DISTINCT id_name, window_name
FROM tmp_021_og_146_1787233355;

-- ---- statement 851 ----
CREATE TABLE main.tmp_021_og_147_1787233355 AS SELECT
  subject_id,
  index_date AS cohort_start_date,
  MAX(CASE WHEN (id_name = 'var_2' AND window_name = '1_to_365') THEN count WHEN NOT (id_name = 'var_2' AND window_name = '1_to_365') THEN 0.0 END) AS var_2_1_to_365,
  MAX(CASE WHEN (id_name = 'var_1' AND window_name = '0_to_0') THEN count WHEN NOT (id_name = 'var_1' AND window_name = '0_to_0') THEN 0.0 END) AS var_1_0_to_0,
  MAX(CASE WHEN (id_name = 'var_1' AND window_name = '1_to_365') THEN count WHEN NOT (id_name = 'var_1' AND window_name = '1_to_365') THEN 0.0 END) AS var_1_1_to_365,
  MAX(CASE WHEN (id_name = 'var_1' AND window_name = 'm365_to_m1') THEN count WHEN NOT (id_name = 'var_1' AND window_name = 'm365_to_m1') THEN 0.0 END) AS var_1_m365_to_m1,
  MAX(CASE WHEN (id_name = 'var_2' AND window_name = 'm365_to_m1') THEN count WHEN NOT (id_name = 'var_2' AND window_name = 'm365_to_m1') THEN 0.0 END) AS var_2_m365_to_m1,
  MAX(CASE WHEN (id_name = 'var_2' AND window_name = '0_to_0') THEN count WHEN NOT (id_name = 'var_2' AND window_name = '0_to_0') THEN 0.0 END) AS var_2_0_to_0
FROM tmp_021_og_146_1787233355
GROUP BY subject_id, index_date;

-- ---- statement 852 ----
SELECT * FROM tmp_021_og_147_1787233355 WHERE FALSE;

-- ---- statement 853 ----
SELECT *
FROM tmp_021_og_147_1787233355 q01
WHERE (0 = 1);

-- ---- statement 854 ----
CREATE TABLE main.tmp_021_og_148_1787233356 AS SELECT
  cohort1.*,
  var_2_1_to_365,
  var_1_0_to_0,
  var_1_1_to_365,
  var_1_m365_to_m1,
  var_2_m365_to_m1,
  var_2_0_to_0
FROM cohort1
LEFT JOIN tmp_021_og_147_1787233355
  ON (
    cohort1.subject_id = tmp_021_og_147_1787233355.subject_id AND
    cohort1.cohort_start_date = tmp_021_og_147_1787233355.cohort_start_date
  );

-- ---- statement 855 ----
SELECT * FROM tmp_021_og_148_1787233356 WHERE FALSE;

-- ---- statement 856 ----
SELECT *
FROM tmp_021_og_148_1787233356 q01
WHERE (0 = 1);

-- ---- statement 857 ----
CREATE TABLE main.tmp_021_og_149_1787233356 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE WHEN ((var_2_1_to_365 IS NULL)) THEN 0.0 WHEN NOT ((var_2_1_to_365 IS NULL)) THEN var_2_1_to_365 END AS var_2_1_to_365,
  CASE WHEN ((var_1_0_to_0 IS NULL)) THEN 0.0 WHEN NOT ((var_1_0_to_0 IS NULL)) THEN var_1_0_to_0 END AS var_1_0_to_0,
  CASE WHEN ((var_1_1_to_365 IS NULL)) THEN 0.0 WHEN NOT ((var_1_1_to_365 IS NULL)) THEN var_1_1_to_365 END AS var_1_1_to_365,
  CASE WHEN ((var_1_m365_to_m1 IS NULL)) THEN 0.0 WHEN NOT ((var_1_m365_to_m1 IS NULL)) THEN var_1_m365_to_m1 END AS var_1_m365_to_m1,
  CASE WHEN ((var_2_m365_to_m1 IS NULL)) THEN 0.0 WHEN NOT ((var_2_m365_to_m1 IS NULL)) THEN var_2_m365_to_m1 END AS var_2_m365_to_m1,
  CASE WHEN ((var_2_0_to_0 IS NULL)) THEN 0.0 WHEN NOT ((var_2_0_to_0 IS NULL)) THEN var_2_0_to_0 END AS var_2_0_to_0
FROM tmp_021_og_148_1787233356;

-- ---- statement 858 ----
SELECT * FROM tmp_021_og_149_1787233356 WHERE FALSE;

-- ---- statement 859 ----
SELECT *
FROM tmp_021_og_149_1787233356 q01
WHERE (0 = 1);

-- ---- statement 860 ----
CREATE TABLE main.tmp_015_og_136_1787233355 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE WHEN (id_gpe <= 365.0 AND id_dgz >= 1.0) THEN var_2_1_to_365 WHEN NOT (id_gpe <= 365.0 AND id_dgz >= 1.0) THEN NULL END AS var_2_1_to_365,
  CASE WHEN (id_gpe <= 0.0 AND id_dgz >= 0.0) THEN var_1_0_to_0 WHEN NOT (id_gpe <= 0.0 AND id_dgz >= 0.0) THEN NULL END AS var_1_0_to_0,
  CASE WHEN (id_gpe <= 365.0 AND id_dgz >= 1.0) THEN var_1_1_to_365 WHEN NOT (id_gpe <= 365.0 AND id_dgz >= 1.0) THEN NULL END AS var_1_1_to_365,
  CASE WHEN (id_gpe <= -1.0 AND id_dgz >= -365.0) THEN var_1_m365_to_m1 WHEN NOT (id_gpe <= -1.0 AND id_dgz >= -365.0) THEN NULL END AS var_1_m365_to_m1,
  CASE WHEN (id_gpe <= -1.0 AND id_dgz >= -365.0) THEN var_2_m365_to_m1 WHEN NOT (id_gpe <= -1.0 AND id_dgz >= -365.0) THEN NULL END AS var_2_m365_to_m1,
  CASE WHEN (id_gpe <= 0.0 AND id_dgz >= 0.0) THEN var_2_0_to_0 WHEN NOT (id_gpe <= 0.0 AND id_dgz >= 0.0) THEN NULL END AS var_2_0_to_0
FROM (
  SELECT tmp_021_og_149_1787233356.*, id_gpe, id_dgz
  FROM tmp_021_og_149_1787233356
  LEFT JOIN tmp_021_og_139_1787233355
    ON (
      tmp_021_og_149_1787233356.subject_id = tmp_021_og_139_1787233355.subject_id AND
      tmp_021_og_149_1787233356.cohort_start_date = tmp_021_og_139_1787233355.cohort_start_date
    )
) q01;

-- ---- statement 861 ----
SELECT * FROM tmp_015_og_136_1787233355 WHERE FALSE;

-- ---- statement 862 ----
SELECT *
FROM tmp_015_og_136_1787233355 q01
WHERE (0 = 1);

-- ---- statement 863 ----
DROP TABLE tmp_021_og_137_1787233355;

-- ---- statement 864 ----
DROP TABLE tmp_021_og_138_1787233355;

-- ---- statement 865 ----
DROP TABLE tmp_021_og_139_1787233355;

-- ---- statement 866 ----
DROP TABLE tmp_021_og_140_1787233355;

-- ---- statement 867 ----
DROP TABLE tmp_021_og_141_1787233355;

-- ---- statement 868 ----
DROP TABLE tmp_021_og_142_1787233355;

-- ---- statement 869 ----
DROP TABLE tmp_021_og_143_1787233355;

-- ---- statement 870 ----
DROP TABLE tmp_021_og_144_1787233355;

-- ---- statement 871 ----
DROP TABLE tmp_021_og_145_1787233355;

-- ---- statement 872 ----
DROP TABLE tmp_021_og_146_1787233355;

-- ---- statement 873 ----
DROP TABLE tmp_021_og_147_1787233355;

-- ---- statement 874 ----
DROP TABLE tmp_021_og_148_1787233356;

-- ---- statement 875 ----
DROP TABLE tmp_021_og_149_1787233356;

-- ---- statement 876 ----
SELECT * FROM tmp_022_og_151_1787233356 WHERE FALSE;

-- ---- statement 877 ----
CREATE  TABLE tmp_022_og_151_1787233356 AS SELECT #1,#2 FROM _duckdb_write_view_yhuiccqipw;

-- ---- statement 878 ----
SELECT *
FROM tmp_022_og_151_1787233356 q01
WHERE (0 = 1);

-- ---- statement 879 ----
CREATE TABLE main.tmp_022_og_152_1787233356 AS SELECT
  LHS.*,
  observation_period_start_date AS id_ygv,
  observation_period_end_date AS id_njt
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM cohort1
) LHS
INNER JOIN observation_period
  ON (LHS.subject_id = observation_period.person_id);

-- ---- statement 880 ----
SELECT * FROM tmp_022_og_152_1787233356 WHERE FALSE;

-- ---- statement 881 ----
SELECT *
FROM tmp_022_og_152_1787233356 q01
WHERE (0 = 1);

-- ---- statement 882 ----
CREATE TABLE main.tmp_022_og_153_1787233356 AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_ygv) AS INTEGER) AS id_ygv,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_njt) AS INTEGER) AS id_njt
FROM tmp_022_og_152_1787233356
WHERE (cohort_start_date >= id_ygv AND cohort_start_date <= id_njt);

-- ---- statement 883 ----
SELECT * FROM tmp_022_og_153_1787233356 WHERE FALSE;

-- ---- statement 884 ----
SELECT *
FROM tmp_022_og_153_1787233356 q01
WHERE (0 = 1);

-- ---- statement 885 ----
CREATE TABLE main.tmp_022_og_154_1787233356 AS SELECT
  subject_id,
  index_date,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date AS index_date
        FROM cohort1
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      subject_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      id_name
    FROM (
      SELECT
        subject_id,
        cohort_start_date AS start_date,
        cohort_end_date AS end_date,
        id_name
      FROM cohort2
      INNER JOIN tmp_022_og_151_1787233356
        ON (cohort2.cohort_definition_id = tmp_022_og_151_1787233356.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 886 ----
SELECT * FROM tmp_022_og_154_1787233356 WHERE FALSE;

-- ---- statement 887 ----
SELECT *
FROM tmp_022_og_154_1787233356 q01
WHERE (0 = 1);

-- ---- statement 888 ----
CREATE TABLE main.tmp_022_og_155_1787233356 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_022_og_154_1787233356
WHERE ("end" >= -365.0 AND "start" <= -1.0);

-- ---- statement 889 ----
SELECT * FROM tmp_022_og_155_1787233356 WHERE FALSE;

-- ---- statement 890 ----
SELECT *
FROM tmp_022_og_155_1787233356 q01
WHERE (0 = 1);

-- ---- statement 891 ----
CREATE TABLE main.tmp_022_og_156_1787233356 AS SELECT q01.*, 'm365_to_m1' AS window_name
FROM (
  SELECT q01.*, 1.0 AS flag
  FROM (
    SELECT DISTINCT subject_id, index_date, id_name
    FROM tmp_022_og_155_1787233356
  ) q01
) q01;

-- ---- statement 892 ----
SELECT * FROM tmp_022_og_156_1787233356 WHERE FALSE;

-- ---- statement 893 ----
SELECT *
FROM tmp_022_og_156_1787233356 q01
WHERE (0 = 1);

-- ---- statement 894 ----
CREATE TABLE main.tmp_022_og_157_1787233356 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_022_og_154_1787233356
WHERE ("end" >= 0.0 AND "start" <= 0.0);

-- ---- statement 895 ----
SELECT * FROM tmp_022_og_157_1787233356 WHERE FALSE;

-- ---- statement 896 ----
SELECT *
FROM tmp_022_og_157_1787233356 q01
WHERE (0 = 1);

-- ---- statement 897 ----
CREATE TABLE main.tmp_022_og_158_1787233356 AS SELECT *
FROM tmp_022_og_156_1787233356

UNION ALL

SELECT q01.*, '0_to_0' AS window_name
FROM (
  SELECT q01.*, 1.0 AS flag
  FROM (
    SELECT DISTINCT subject_id, index_date, id_name
    FROM tmp_022_og_157_1787233356
  ) q01
) q01;

-- ---- statement 898 ----
SELECT * FROM tmp_022_og_158_1787233356 WHERE FALSE;

-- ---- statement 899 ----
SELECT *
FROM tmp_022_og_158_1787233356 q01
WHERE (0 = 1);

-- ---- statement 900 ----
CREATE TABLE main.tmp_022_og_159_1787233356 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_022_og_154_1787233356
WHERE ("end" >= 1.0 AND "start" <= 365.0);

-- ---- statement 901 ----
SELECT * FROM tmp_022_og_159_1787233356 WHERE FALSE;

-- ---- statement 902 ----
SELECT *
FROM tmp_022_og_159_1787233356 q01
WHERE (0 = 1);

-- ---- statement 903 ----
CREATE TABLE main.tmp_022_og_160_1787233356 AS SELECT *
FROM tmp_022_og_158_1787233356

UNION ALL

SELECT q01.*, '1_to_365' AS window_name
FROM (
  SELECT q01.*, 1.0 AS flag
  FROM (
    SELECT DISTINCT subject_id, index_date, id_name
    FROM tmp_022_og_159_1787233356
  ) q01
) q01;

-- ---- statement 904 ----
SELECT * FROM tmp_022_og_160_1787233356 WHERE FALSE;

-- ---- statement 905 ----
SELECT *
FROM tmp_022_og_160_1787233356 q01
WHERE (0 = 1);

-- ---- statement 906 ----
SELECT DISTINCT id_name, window_name
FROM tmp_022_og_160_1787233356;

-- ---- statement 907 ----
CREATE TABLE main.tmp_022_og_161_1787233356 AS SELECT
  subject_id,
  index_date AS cohort_start_date,
  MAX(CASE WHEN (id_name = 'var_1' AND window_name = '0_to_0') THEN flag WHEN NOT (id_name = 'var_1' AND window_name = '0_to_0') THEN 0.0 END) AS var_1_0_to_0,
  MAX(CASE WHEN (id_name = 'var_2' AND window_name = 'm365_to_m1') THEN flag WHEN NOT (id_name = 'var_2' AND window_name = 'm365_to_m1') THEN 0.0 END) AS var_2_m365_to_m1,
  MAX(CASE WHEN (id_name = 'var_1' AND window_name = 'm365_to_m1') THEN flag WHEN NOT (id_name = 'var_1' AND window_name = 'm365_to_m1') THEN 0.0 END) AS var_1_m365_to_m1,
  MAX(CASE WHEN (id_name = 'var_2' AND window_name = '1_to_365') THEN flag WHEN NOT (id_name = 'var_2' AND window_name = '1_to_365') THEN 0.0 END) AS var_2_1_to_365,
  MAX(CASE WHEN (id_name = 'var_1' AND window_name = '1_to_365') THEN flag WHEN NOT (id_name = 'var_1' AND window_name = '1_to_365') THEN 0.0 END) AS var_1_1_to_365,
  MAX(CASE WHEN (id_name = 'var_2' AND window_name = '0_to_0') THEN flag WHEN NOT (id_name = 'var_2' AND window_name = '0_to_0') THEN 0.0 END) AS var_2_0_to_0
FROM tmp_022_og_160_1787233356
GROUP BY subject_id, index_date;

-- ---- statement 908 ----
SELECT * FROM tmp_022_og_161_1787233356 WHERE FALSE;

-- ---- statement 909 ----
SELECT *
FROM tmp_022_og_161_1787233356 q01
WHERE (0 = 1);

-- ---- statement 910 ----
CREATE TABLE main.tmp_022_og_162_1787233356 AS SELECT
  cohort1.*,
  var_1_0_to_0,
  var_2_m365_to_m1,
  var_1_m365_to_m1,
  var_2_1_to_365,
  var_1_1_to_365,
  var_2_0_to_0
FROM cohort1
LEFT JOIN tmp_022_og_161_1787233356
  ON (
    cohort1.subject_id = tmp_022_og_161_1787233356.subject_id AND
    cohort1.cohort_start_date = tmp_022_og_161_1787233356.cohort_start_date
  );

-- ---- statement 911 ----
SELECT * FROM tmp_022_og_162_1787233356 WHERE FALSE;

-- ---- statement 912 ----
SELECT *
FROM tmp_022_og_162_1787233356 q01
WHERE (0 = 1);

-- ---- statement 913 ----
CREATE TABLE main.tmp_022_og_163_1787233356 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE WHEN ((var_1_0_to_0 IS NULL)) THEN 0.0 WHEN NOT ((var_1_0_to_0 IS NULL)) THEN var_1_0_to_0 END AS var_1_0_to_0,
  CASE WHEN ((var_2_m365_to_m1 IS NULL)) THEN 0.0 WHEN NOT ((var_2_m365_to_m1 IS NULL)) THEN var_2_m365_to_m1 END AS var_2_m365_to_m1,
  CASE WHEN ((var_1_m365_to_m1 IS NULL)) THEN 0.0 WHEN NOT ((var_1_m365_to_m1 IS NULL)) THEN var_1_m365_to_m1 END AS var_1_m365_to_m1,
  CASE WHEN ((var_2_1_to_365 IS NULL)) THEN 0.0 WHEN NOT ((var_2_1_to_365 IS NULL)) THEN var_2_1_to_365 END AS var_2_1_to_365,
  CASE WHEN ((var_1_1_to_365 IS NULL)) THEN 0.0 WHEN NOT ((var_1_1_to_365 IS NULL)) THEN var_1_1_to_365 END AS var_1_1_to_365,
  CASE WHEN ((var_2_0_to_0 IS NULL)) THEN 0.0 WHEN NOT ((var_2_0_to_0 IS NULL)) THEN var_2_0_to_0 END AS var_2_0_to_0
FROM tmp_022_og_162_1787233356;

-- ---- statement 914 ----
SELECT * FROM tmp_022_og_163_1787233356 WHERE FALSE;

-- ---- statement 915 ----
SELECT *
FROM tmp_022_og_163_1787233356 q01
WHERE (0 = 1);

-- ---- statement 916 ----
CREATE TABLE main.tmp_015_og_150_1787233356 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE WHEN (id_ygv <= 0.0 AND id_njt >= 0.0) THEN var_1_0_to_0 WHEN NOT (id_ygv <= 0.0 AND id_njt >= 0.0) THEN NULL END AS var_1_0_to_0,
  CASE WHEN (id_ygv <= -1.0 AND id_njt >= -365.0) THEN var_2_m365_to_m1 WHEN NOT (id_ygv <= -1.0 AND id_njt >= -365.0) THEN NULL END AS var_2_m365_to_m1,
  CASE WHEN (id_ygv <= -1.0 AND id_njt >= -365.0) THEN var_1_m365_to_m1 WHEN NOT (id_ygv <= -1.0 AND id_njt >= -365.0) THEN NULL END AS var_1_m365_to_m1,
  CASE WHEN (id_ygv <= 365.0 AND id_njt >= 1.0) THEN var_2_1_to_365 WHEN NOT (id_ygv <= 365.0 AND id_njt >= 1.0) THEN NULL END AS var_2_1_to_365,
  CASE WHEN (id_ygv <= 365.0 AND id_njt >= 1.0) THEN var_1_1_to_365 WHEN NOT (id_ygv <= 365.0 AND id_njt >= 1.0) THEN NULL END AS var_1_1_to_365,
  CASE WHEN (id_ygv <= 0.0 AND id_njt >= 0.0) THEN var_2_0_to_0 WHEN NOT (id_ygv <= 0.0 AND id_njt >= 0.0) THEN NULL END AS var_2_0_to_0
FROM (
  SELECT tmp_022_og_163_1787233356.*, id_ygv, id_njt
  FROM tmp_022_og_163_1787233356
  LEFT JOIN tmp_022_og_153_1787233356
    ON (
      tmp_022_og_163_1787233356.subject_id = tmp_022_og_153_1787233356.subject_id AND
      tmp_022_og_163_1787233356.cohort_start_date = tmp_022_og_153_1787233356.cohort_start_date
    )
) q01;

-- ---- statement 917 ----
SELECT * FROM tmp_015_og_150_1787233356 WHERE FALSE;

-- ---- statement 918 ----
SELECT *
FROM tmp_015_og_150_1787233356 q01
WHERE (0 = 1);

-- ---- statement 919 ----
DROP TABLE tmp_022_og_151_1787233356;

-- ---- statement 920 ----
DROP TABLE tmp_022_og_152_1787233356;

-- ---- statement 921 ----
DROP TABLE tmp_022_og_153_1787233356;

-- ---- statement 922 ----
DROP TABLE tmp_022_og_154_1787233356;

-- ---- statement 923 ----
DROP TABLE tmp_022_og_155_1787233356;

-- ---- statement 924 ----
DROP TABLE tmp_022_og_156_1787233356;

-- ---- statement 925 ----
DROP TABLE tmp_022_og_157_1787233356;

-- ---- statement 926 ----
DROP TABLE tmp_022_og_158_1787233356;

-- ---- statement 927 ----
DROP TABLE tmp_022_og_159_1787233356;

-- ---- statement 928 ----
DROP TABLE tmp_022_og_160_1787233356;

-- ---- statement 929 ----
DROP TABLE tmp_022_og_161_1787233356;

-- ---- statement 930 ----
DROP TABLE tmp_022_og_162_1787233356;

-- ---- statement 931 ----
DROP TABLE tmp_022_og_163_1787233356;

-- ---- statement 932 ----
SELECT * FROM tmp_023_og_165_1787233357 WHERE FALSE;

-- ---- statement 933 ----
CREATE  TABLE tmp_023_og_165_1787233357 AS SELECT #1,#2 FROM _duckdb_write_view_egfvrpdhcn;

-- ---- statement 934 ----
SELECT *
FROM tmp_023_og_165_1787233357 q01
WHERE (0 = 1);

-- ---- statement 935 ----
CREATE TABLE main.tmp_023_og_166_1787233357 AS SELECT
  subject_id,
  index_date,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date AS index_date
        FROM cohort1
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      subject_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      id_name
    FROM (
      SELECT
        subject_id,
        cohort_start_date AS start_date,
        cohort_end_date AS end_date,
        id_name
      FROM cohort2
      INNER JOIN tmp_023_og_165_1787233357
        ON (cohort2.cohort_definition_id = tmp_023_og_165_1787233357.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 936 ----
SELECT * FROM tmp_023_og_166_1787233357 WHERE FALSE;

-- ---- statement 937 ----
SELECT *
FROM tmp_023_og_166_1787233357 q01
WHERE (0 = 1);

-- ---- statement 938 ----
CREATE TABLE main.tmp_023_og_167_1787233357 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_023_og_166_1787233357
WHERE ("end" >= -365.0 AND "start" <= -1.0);

-- ---- statement 939 ----
SELECT * FROM tmp_023_og_167_1787233357 WHERE FALSE;

-- ---- statement 940 ----
SELECT *
FROM tmp_023_og_167_1787233357 q01
WHERE (0 = 1);

-- ---- statement 941 ----
CREATE TABLE main.tmp_023_og_168_1787233357 AS SELECT subject_id, index_date, id_name, date, 'm365_to_m1' AS window_name
FROM (
  SELECT
    q01.*,
    TRY_CAST(DATE_ADD(index_date, INTERVAL ("days") day) AS DATE) AS date
  FROM (
    SELECT subject_id, index_date, id_name, MIN("start") AS "days"
    FROM tmp_023_og_167_1787233357
    GROUP BY subject_id, index_date, id_name
  ) q01
) q01;

-- ---- statement 942 ----
SELECT * FROM tmp_023_og_168_1787233357 WHERE FALSE;

-- ---- statement 943 ----
SELECT *
FROM tmp_023_og_168_1787233357 q01
WHERE (0 = 1);

-- ---- statement 944 ----
CREATE TABLE main.tmp_023_og_169_1787233357 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_023_og_166_1787233357
WHERE ("end" >= 0.0 AND "start" <= 0.0);

-- ---- statement 945 ----
SELECT * FROM tmp_023_og_169_1787233357 WHERE FALSE;

-- ---- statement 946 ----
SELECT *
FROM tmp_023_og_169_1787233357 q01
WHERE (0 = 1);

-- ---- statement 947 ----
CREATE TABLE main.tmp_023_og_170_1787233357 AS SELECT *
FROM tmp_023_og_168_1787233357

UNION ALL

SELECT subject_id, index_date, id_name, date, '0_to_0' AS window_name
FROM (
  SELECT
    q01.*,
    TRY_CAST(DATE_ADD(index_date, INTERVAL ("days") day) AS DATE) AS date
  FROM (
    SELECT subject_id, index_date, id_name, MIN("start") AS "days"
    FROM tmp_023_og_169_1787233357
    GROUP BY subject_id, index_date, id_name
  ) q01
) q01;

-- ---- statement 948 ----
SELECT * FROM tmp_023_og_170_1787233357 WHERE FALSE;

-- ---- statement 949 ----
SELECT *
FROM tmp_023_og_170_1787233357 q01
WHERE (0 = 1);

-- ---- statement 950 ----
CREATE TABLE main.tmp_023_og_171_1787233357 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_023_og_166_1787233357
WHERE ("end" >= 1.0 AND "start" <= 365.0);

-- ---- statement 951 ----
SELECT * FROM tmp_023_og_171_1787233357 WHERE FALSE;

-- ---- statement 952 ----
SELECT *
FROM tmp_023_og_171_1787233357 q01
WHERE (0 = 1);

-- ---- statement 953 ----
CREATE TABLE main.tmp_023_og_172_1787233357 AS SELECT *
FROM tmp_023_og_170_1787233357

UNION ALL

SELECT subject_id, index_date, id_name, date, '1_to_365' AS window_name
FROM (
  SELECT
    q01.*,
    TRY_CAST(DATE_ADD(index_date, INTERVAL ("days") day) AS DATE) AS date
  FROM (
    SELECT subject_id, index_date, id_name, MIN("start") AS "days"
    FROM tmp_023_og_171_1787233357
    GROUP BY subject_id, index_date, id_name
  ) q01
) q01;

-- ---- statement 954 ----
SELECT * FROM tmp_023_og_172_1787233357 WHERE FALSE;

-- ---- statement 955 ----
SELECT *
FROM tmp_023_og_172_1787233357 q01
WHERE (0 = 1);

-- ---- statement 956 ----
SELECT DISTINCT id_name, window_name
FROM tmp_023_og_172_1787233357;

-- ---- statement 957 ----
CREATE TABLE main.tmp_023_og_173_1787233357 AS SELECT
  cohort1.*,
  var_1_1_to_365,
  var_1_m365_to_m1,
  var_1_0_to_0,
  var_2_1_to_365,
  var_2_m365_to_m1,
  var_2_0_to_0
FROM cohort1
LEFT JOIN (
  SELECT
    subject_id,
    index_date AS cohort_start_date,
    MAX(CASE WHEN (id_name = 'var_1' AND window_name = '1_to_365') THEN date END) AS var_1_1_to_365,
    MAX(CASE WHEN (id_name = 'var_1' AND window_name = 'm365_to_m1') THEN date END) AS var_1_m365_to_m1,
    MAX(CASE WHEN (id_name = 'var_1' AND window_name = '0_to_0') THEN date END) AS var_1_0_to_0,
    MAX(CASE WHEN (id_name = 'var_2' AND window_name = '1_to_365') THEN date END) AS var_2_1_to_365,
    MAX(CASE WHEN (id_name = 'var_2' AND window_name = 'm365_to_m1') THEN date END) AS var_2_m365_to_m1,
    MAX(CASE WHEN (id_name = 'var_2' AND window_name = '0_to_0') THEN date END) AS var_2_0_to_0
  FROM (
    SELECT subject_id, index_date, date, id_name, window_name
    FROM tmp_023_og_172_1787233357
  ) q01
  GROUP BY subject_id, index_date
) RHS
  ON (
    cohort1.subject_id = RHS.subject_id AND
    cohort1.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 958 ----
SELECT * FROM tmp_023_og_173_1787233357 WHERE FALSE;

-- ---- statement 959 ----
SELECT *
FROM tmp_023_og_173_1787233357 q01
WHERE (0 = 1);

-- ---- statement 960 ----
CREATE TABLE main.tmp_015_og_164_1787233357 AS SELECT *
FROM tmp_023_og_173_1787233357;

-- ---- statement 961 ----
SELECT * FROM tmp_015_og_164_1787233357 WHERE FALSE;

-- ---- statement 962 ----
SELECT *
FROM tmp_015_og_164_1787233357 q01
WHERE (0 = 1);

-- ---- statement 963 ----
DROP TABLE tmp_023_og_165_1787233357;

-- ---- statement 964 ----
DROP TABLE tmp_023_og_166_1787233357;

-- ---- statement 965 ----
DROP TABLE tmp_023_og_167_1787233357;

-- ---- statement 966 ----
DROP TABLE tmp_023_og_168_1787233357;

-- ---- statement 967 ----
DROP TABLE tmp_023_og_169_1787233357;

-- ---- statement 968 ----
DROP TABLE tmp_023_og_170_1787233357;

-- ---- statement 969 ----
DROP TABLE tmp_023_og_171_1787233357;

-- ---- statement 970 ----
DROP TABLE tmp_023_og_172_1787233357;

-- ---- statement 971 ----
DROP TABLE tmp_023_og_173_1787233357;

-- ---- statement 972 ----
SELECT * FROM tmp_024_og_175_1787233357 WHERE FALSE;

-- ---- statement 973 ----
CREATE  TABLE tmp_024_og_175_1787233357 AS SELECT #1,#2 FROM _duckdb_write_view_svvshyoibc;

-- ---- statement 974 ----
SELECT *
FROM tmp_024_og_175_1787233357 q01
WHERE (0 = 1);

-- ---- statement 975 ----
CREATE TABLE main.tmp_024_og_176_1787233357 AS SELECT
  subject_id,
  index_date,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date AS index_date
        FROM cohort1
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      subject_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      id_name
    FROM (
      SELECT
        subject_id,
        cohort_start_date AS start_date,
        cohort_end_date AS end_date,
        id_name
      FROM cohort2
      INNER JOIN tmp_024_og_175_1787233357
        ON (cohort2.cohort_definition_id = tmp_024_og_175_1787233357.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 976 ----
SELECT * FROM tmp_024_og_176_1787233357 WHERE FALSE;

-- ---- statement 977 ----
SELECT *
FROM tmp_024_og_176_1787233357 q01
WHERE (0 = 1);

-- ---- statement 978 ----
CREATE TABLE main.tmp_024_og_177_1787233357 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_024_og_176_1787233357
WHERE ("end" >= -365.0 AND "start" <= -1.0);

-- ---- statement 979 ----
SELECT * FROM tmp_024_og_177_1787233357 WHERE FALSE;

-- ---- statement 980 ----
SELECT *
FROM tmp_024_og_177_1787233357 q01
WHERE (0 = 1);

-- ---- statement 981 ----
CREATE TABLE main.tmp_024_og_178_1787233357 AS SELECT q01.*, 'm365_to_m1' AS window_name
FROM (
  SELECT subject_id, index_date, id_name, MIN("start") AS "days"
  FROM tmp_024_og_177_1787233357
  GROUP BY subject_id, index_date, id_name
) q01;

-- ---- statement 982 ----
SELECT * FROM tmp_024_og_178_1787233357 WHERE FALSE;

-- ---- statement 983 ----
SELECT *
FROM tmp_024_og_178_1787233357 q01
WHERE (0 = 1);

-- ---- statement 984 ----
CREATE TABLE main.tmp_024_og_179_1787233358 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_024_og_176_1787233357
WHERE ("end" >= 0.0 AND "start" <= 0.0);

-- ---- statement 985 ----
SELECT * FROM tmp_024_og_179_1787233358 WHERE FALSE;

-- ---- statement 986 ----
SELECT *
FROM tmp_024_og_179_1787233358 q01
WHERE (0 = 1);

-- ---- statement 987 ----
CREATE TABLE main.tmp_024_og_180_1787233358 AS SELECT *
FROM tmp_024_og_178_1787233357

UNION ALL

SELECT q01.*, '0_to_0' AS window_name
FROM (
  SELECT subject_id, index_date, id_name, MIN("start") AS "days"
  FROM tmp_024_og_179_1787233358
  GROUP BY subject_id, index_date, id_name
) q01;

-- ---- statement 988 ----
SELECT * FROM tmp_024_og_180_1787233358 WHERE FALSE;

-- ---- statement 989 ----
SELECT *
FROM tmp_024_og_180_1787233358 q01
WHERE (0 = 1);

-- ---- statement 990 ----
CREATE TABLE main.tmp_024_og_181_1787233358 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_024_og_176_1787233357
WHERE ("end" >= 1.0 AND "start" <= 365.0);

-- ---- statement 991 ----
SELECT * FROM tmp_024_og_181_1787233358 WHERE FALSE;

-- ---- statement 992 ----
SELECT *
FROM tmp_024_og_181_1787233358 q01
WHERE (0 = 1);

-- ---- statement 993 ----
CREATE TABLE main.tmp_024_og_182_1787233358 AS SELECT *
FROM tmp_024_og_180_1787233358

UNION ALL

SELECT q01.*, '1_to_365' AS window_name
FROM (
  SELECT subject_id, index_date, id_name, MIN("start") AS "days"
  FROM tmp_024_og_181_1787233358
  GROUP BY subject_id, index_date, id_name
) q01;

-- ---- statement 994 ----
SELECT * FROM tmp_024_og_182_1787233358 WHERE FALSE;

-- ---- statement 995 ----
SELECT *
FROM tmp_024_og_182_1787233358 q01
WHERE (0 = 1);

-- ---- statement 996 ----
SELECT DISTINCT id_name, window_name
FROM tmp_024_og_182_1787233358;

-- ---- statement 997 ----
CREATE TABLE main.tmp_024_og_183_1787233358 AS SELECT
  cohort1.*,
  var_2_0_to_0,
  var_2_1_to_365,
  var_1_m365_to_m1,
  var_1_0_to_0,
  var_1_1_to_365,
  var_2_m365_to_m1
FROM cohort1
LEFT JOIN (
  SELECT
    subject_id,
    index_date AS cohort_start_date,
    MAX(CASE WHEN (id_name = 'var_2' AND window_name = '0_to_0') THEN "days" END) AS var_2_0_to_0,
    MAX(CASE WHEN (id_name = 'var_2' AND window_name = '1_to_365') THEN "days" END) AS var_2_1_to_365,
    MAX(CASE WHEN (id_name = 'var_1' AND window_name = 'm365_to_m1') THEN "days" END) AS var_1_m365_to_m1,
    MAX(CASE WHEN (id_name = 'var_1' AND window_name = '0_to_0') THEN "days" END) AS var_1_0_to_0,
    MAX(CASE WHEN (id_name = 'var_1' AND window_name = '1_to_365') THEN "days" END) AS var_1_1_to_365,
    MAX(CASE WHEN (id_name = 'var_2' AND window_name = 'm365_to_m1') THEN "days" END) AS var_2_m365_to_m1
  FROM (
    SELECT subject_id, index_date, "days", id_name, window_name
    FROM tmp_024_og_182_1787233358
  ) q01
  GROUP BY subject_id, index_date
) RHS
  ON (
    cohort1.subject_id = RHS.subject_id AND
    cohort1.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 998 ----
SELECT * FROM tmp_024_og_183_1787233358 WHERE FALSE;

-- ---- statement 999 ----
SELECT *
FROM tmp_024_og_183_1787233358 q01
WHERE (0 = 1);

-- ---- statement 1000 ----
CREATE TABLE main.tmp_015_og_174_1787233357 AS SELECT *
FROM tmp_024_og_183_1787233358;

-- ---- statement 1001 ----
SELECT * FROM tmp_015_og_174_1787233357 WHERE FALSE;

-- ---- statement 1002 ----
SELECT *
FROM tmp_015_og_174_1787233357 q01
WHERE (0 = 1);

-- ---- statement 1003 ----
DROP TABLE tmp_024_og_175_1787233357;

-- ---- statement 1004 ----
DROP TABLE tmp_024_og_176_1787233357;

-- ---- statement 1005 ----
DROP TABLE tmp_024_og_177_1787233357;

-- ---- statement 1006 ----
DROP TABLE tmp_024_og_178_1787233357;

-- ---- statement 1007 ----
DROP TABLE tmp_024_og_179_1787233358;

-- ---- statement 1008 ----
DROP TABLE tmp_024_og_180_1787233358;

-- ---- statement 1009 ----
DROP TABLE tmp_024_og_181_1787233358;

-- ---- statement 1010 ----
DROP TABLE tmp_024_og_182_1787233358;

-- ---- statement 1011 ----
DROP TABLE tmp_024_og_183_1787233358;

-- ---- statement 1012 ----
SELECT * FROM tmp_025_og_185_1787233358 WHERE FALSE;

-- ---- statement 1013 ----
CREATE  TABLE tmp_025_og_185_1787233358 AS SELECT #1,#2 FROM _duckdb_write_view_nqfgumlpyd;

-- ---- statement 1014 ----
SELECT *
FROM tmp_025_og_185_1787233358 q01
WHERE (0 = 1);

-- ---- statement 1015 ----
CREATE TABLE main.tmp_025_og_186_1787233358 AS SELECT
  subject_id,
  index_date,
  test_result,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, test_result, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date AS index_date
        FROM cohort1
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      subject_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      test_result,
      id_name
    FROM (
      SELECT
        subject_id,
        cohort_start_date AS start_date,
        cohort_end_date AS end_date,
        test_result,
        id_name
      FROM cohort2
      INNER JOIN tmp_025_og_185_1787233358
        ON (cohort2.cohort_definition_id = tmp_025_og_185_1787233358.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 1016 ----
SELECT * FROM tmp_025_og_186_1787233358 WHERE FALSE;

-- ---- statement 1017 ----
SELECT *
FROM tmp_025_og_186_1787233358 q01
WHERE (0 = 1);

-- ---- statement 1018 ----
CREATE TABLE main.tmp_025_og_187_1787233358 AS SELECT subject_id, index_date, test_result, id_name, "start"
FROM tmp_025_og_186_1787233358
WHERE ("end" >= -365.0 AND "start" <= -1.0);

-- ---- statement 1019 ----
SELECT * FROM tmp_025_og_187_1787233358 WHERE FALSE;

-- ---- statement 1020 ----
SELECT *
FROM tmp_025_og_187_1787233358 q01
WHERE (0 = 1);

-- ---- statement 1021 ----
CREATE TABLE main.tmp_025_og_188_1787233358 AS SELECT subject_id, index_date, id_name, test_result, 'm365_to_m1' AS window_name
FROM (
  SELECT
    q01.*,
    MIN("days") OVER (PARTITION BY subject_id, index_date, id_name) AS col01
  FROM (
    SELECT subject_id, index_date, id_name, test_result, "start" AS "days"
    FROM tmp_025_og_187_1787233358
  ) q01
) q01
WHERE ("days" = col01);

-- ---- statement 1022 ----
SELECT * FROM tmp_025_og_188_1787233358 WHERE FALSE;

-- ---- statement 1023 ----
SELECT *
FROM tmp_025_og_188_1787233358 q01
WHERE (0 = 1);

-- ---- statement 1024 ----
CREATE TABLE main.tmp_025_og_189_1787233358 AS SELECT subject_id, index_date, test_result, id_name, "start"
FROM tmp_025_og_186_1787233358
WHERE ("end" >= 0.0 AND "start" <= 0.0);

-- ---- statement 1025 ----
SELECT * FROM tmp_025_og_189_1787233358 WHERE FALSE;

-- ---- statement 1026 ----
SELECT *
FROM tmp_025_og_189_1787233358 q01
WHERE (0 = 1);

-- ---- statement 1027 ----
CREATE TABLE main.tmp_025_og_190_1787233358 AS SELECT *
FROM tmp_025_og_188_1787233358

UNION ALL

SELECT subject_id, index_date, id_name, test_result, '0_to_0' AS window_name
FROM (
  SELECT
    q01.*,
    MIN("days") OVER (PARTITION BY subject_id, index_date, id_name) AS col01
  FROM (
    SELECT subject_id, index_date, id_name, test_result, "start" AS "days"
    FROM tmp_025_og_189_1787233358
  ) q01
) q01
WHERE ("days" = col01);

-- ---- statement 1028 ----
SELECT * FROM tmp_025_og_190_1787233358 WHERE FALSE;

-- ---- statement 1029 ----
SELECT *
FROM tmp_025_og_190_1787233358 q01
WHERE (0 = 1);

-- ---- statement 1030 ----
CREATE TABLE main.tmp_025_og_191_1787233358 AS SELECT subject_id, index_date, test_result, id_name, "start"
FROM tmp_025_og_186_1787233358
WHERE ("end" >= 1.0 AND "start" <= 365.0);

-- ---- statement 1031 ----
SELECT * FROM tmp_025_og_191_1787233358 WHERE FALSE;

-- ---- statement 1032 ----
SELECT *
FROM tmp_025_og_191_1787233358 q01
WHERE (0 = 1);

-- ---- statement 1033 ----
CREATE TABLE main.tmp_025_og_192_1787233358 AS SELECT *
FROM tmp_025_og_190_1787233358

UNION ALL

SELECT subject_id, index_date, id_name, test_result, '1_to_365' AS window_name
FROM (
  SELECT
    q01.*,
    MIN("days") OVER (PARTITION BY subject_id, index_date, id_name) AS col01
  FROM (
    SELECT subject_id, index_date, id_name, test_result, "start" AS "days"
    FROM tmp_025_og_191_1787233358
  ) q01
) q01
WHERE ("days" = col01);

-- ---- statement 1034 ----
SELECT * FROM tmp_025_og_192_1787233358 WHERE FALSE;

-- ---- statement 1035 ----
SELECT *
FROM tmp_025_og_192_1787233358 q01
WHERE (0 = 1);

-- ---- statement 1036 ----
SELECT COUNT(*) AS n
FROM (
  SELECT subject_id, index_date, test_result, id_name, window_name
  FROM (
    SELECT
      subject_id,
      index_date,
      test_result,
      id_name,
      window_name,
      COUNT(*) OVER (PARTITION BY subject_id, index_date, id_name, window_name) AS col01
    FROM tmp_025_og_192_1787233358
  ) q01
  WHERE (col01 > 1.0)
) q01;

-- ---- statement 1037 ----
SELECT DISTINCT id_name, window_name
FROM tmp_025_og_192_1787233358;

-- ---- statement 1038 ----
CREATE TABLE main.tmp_025_og_193_1787233359 AS SELECT
  cohort1.*,
  var_2_1_to_365,
  var_2_0_to_0,
  var_1_0_to_0,
  var_1_m365_to_m1,
  var_1_1_to_365,
  var_2_m365_to_m1
FROM cohort1
LEFT JOIN (
  SELECT
    subject_id,
    index_date AS cohort_start_date,
    MAX(CASE WHEN (id_name = 'var_2' AND window_name = '1_to_365') THEN test_result END) AS var_2_1_to_365,
    MAX(CASE WHEN (id_name = 'var_2' AND window_name = '0_to_0') THEN test_result END) AS var_2_0_to_0,
    MAX(CASE WHEN (id_name = 'var_1' AND window_name = '0_to_0') THEN test_result END) AS var_1_0_to_0,
    MAX(CASE WHEN (id_name = 'var_1' AND window_name = 'm365_to_m1') THEN test_result END) AS var_1_m365_to_m1,
    MAX(CASE WHEN (id_name = 'var_1' AND window_name = '1_to_365') THEN test_result END) AS var_1_1_to_365,
    MAX(CASE WHEN (id_name = 'var_2' AND window_name = 'm365_to_m1') THEN test_result END) AS var_2_m365_to_m1
  FROM (
    SELECT subject_id, index_date, test_result, id_name, window_name
    FROM tmp_025_og_192_1787233358
  ) q01
  GROUP BY subject_id, index_date
) RHS
  ON (
    cohort1.subject_id = RHS.subject_id AND
    cohort1.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 1039 ----
SELECT * FROM tmp_025_og_193_1787233359 WHERE FALSE;

-- ---- statement 1040 ----
SELECT *
FROM tmp_025_og_193_1787233359 q01
WHERE (0 = 1);

-- ---- statement 1041 ----
CREATE TABLE main.tmp_015_og_184_1787233358 AS SELECT *
FROM tmp_025_og_193_1787233359;

-- ---- statement 1042 ----
SELECT * FROM tmp_015_og_184_1787233358 WHERE FALSE;

-- ---- statement 1043 ----
SELECT *
FROM tmp_015_og_184_1787233358 q01
WHERE (0 = 1);

-- ---- statement 1044 ----
DROP TABLE tmp_025_og_185_1787233358;

-- ---- statement 1045 ----
DROP TABLE tmp_025_og_186_1787233358;

-- ---- statement 1046 ----
DROP TABLE tmp_025_og_187_1787233358;

-- ---- statement 1047 ----
DROP TABLE tmp_025_og_188_1787233358;

-- ---- statement 1048 ----
DROP TABLE tmp_025_og_189_1787233358;

-- ---- statement 1049 ----
DROP TABLE tmp_025_og_190_1787233358;

-- ---- statement 1050 ----
DROP TABLE tmp_025_og_191_1787233358;

-- ---- statement 1051 ----
DROP TABLE tmp_025_og_192_1787233358;

-- ---- statement 1052 ----
DROP TABLE tmp_025_og_193_1787233359;

-- ---- statement 1053 ----
SELECT cohort_start_date
FROM cohort1
LIMIT 1;

-- ---- statement 1054 ----
CREATE TABLE main.tmp_015_og_194_1787233359 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  TRY_CAST(FLOOR(((((DATE_PART('year', cohort_start_date) * 10000.0) + DATE_PART('month', cohort_start_date) * 100.0) + DATE_PART('day', cohort_start_date)) - (((DATE_PART('year', id_olv) * 10000.0) + DATE_PART('month', id_olv) * 100.0) + DATE_PART('day', id_olv))) / 10000.0) AS INTEGER) AS age
FROM (
  SELECT cohort1.*, id_olv
  FROM cohort1
  LEFT JOIN (
    SELECT
      person_id AS subject_id,
      CASE WHEN ((year_of_birth IS NULL)) THEN (TRY_CAST(NULL AS DATE)) WHEN NOT ((year_of_birth IS NULL)) THEN (TRY_CAST(CONCAT_WS('', TRY_CAST(TRY_CAST(year_of_birth AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((month_of_birth IS NULL)) THEN 1 WHEN NOT ((month_of_birth IS NULL)) THEN month_of_birth END AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((day_of_birth IS NULL)) THEN 1 WHEN NOT ((day_of_birth IS NULL)) THEN day_of_birth END AS INTEGER) AS TEXT)) AS DATE)) END AS id_olv
    FROM person
  ) RHS
    ON (cohort1.subject_id = RHS.subject_id)
) q01;

-- ---- statement 1055 ----
SELECT * FROM tmp_015_og_194_1787233359 WHERE FALSE;

-- ---- statement 1056 ----
SELECT *
FROM tmp_015_og_194_1787233359 q01
WHERE (0 = 1);

-- ---- statement 1057 ----
CREATE TABLE main.tmp_015_og_195_1787233359 AS SELECT cohort1.*, sex
FROM cohort1
LEFT JOIN (
  SELECT
    person_id AS subject_id,
    CASE
WHEN (gender_concept_id = 8507.0) THEN 'Male'
WHEN (gender_concept_id = 8532.0) THEN 'Female'
ELSE 'none'
END AS sex
  FROM person
) RHS
  ON (cohort1.subject_id = RHS.subject_id);

-- ---- statement 1058 ----
SELECT * FROM tmp_015_og_195_1787233359 WHERE FALSE;

-- ---- statement 1059 ----
SELECT *
FROM tmp_015_og_195_1787233359 q01
WHERE (0 = 1);

-- ---- statement 1060 ----
CREATE TABLE main.tmp_015_og_196_1787233359 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE
WHEN (id_hak >= 0 AND id_hak <= 19) THEN '0 to 19'
WHEN (id_hak >= 20 AND id_hak <= 39) THEN '20 to 39'
WHEN (id_hak >= 40 AND id_hak <= 59) THEN '40 to 59'
WHEN (id_hak >= 60 AND id_hak <= 79) THEN '60 to 79'
WHEN (id_hak >= 80) THEN '80 or above'
ELSE 'none'
END AS age_group
FROM (
  SELECT
    q01.*,
    TRY_CAST(FLOOR(((((DATE_PART('year', cohort_start_date) * 10000.0) + DATE_PART('month', cohort_start_date) * 100.0) + DATE_PART('day', cohort_start_date)) - (((DATE_PART('year', id_ekb) * 10000.0) + DATE_PART('month', id_ekb) * 100.0) + DATE_PART('day', id_ekb))) / 10000.0) AS INTEGER) AS id_hak
  FROM (
    SELECT cohort1.*, id_ekb
    FROM cohort1
    LEFT JOIN (
      SELECT
        person_id AS subject_id,
        CASE WHEN ((year_of_birth IS NULL)) THEN (TRY_CAST(NULL AS DATE)) WHEN NOT ((year_of_birth IS NULL)) THEN (TRY_CAST(CONCAT_WS('', TRY_CAST(TRY_CAST(year_of_birth AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((month_of_birth IS NULL)) THEN 1 WHEN NOT ((month_of_birth IS NULL)) THEN month_of_birth END AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((day_of_birth IS NULL)) THEN 1 WHEN NOT ((day_of_birth IS NULL)) THEN day_of_birth END AS INTEGER) AS TEXT)) AS DATE)) END AS id_ekb
      FROM person
    ) RHS
      ON (cohort1.subject_id = RHS.subject_id)
  ) q01
) q01;

-- ---- statement 1061 ----
SELECT * FROM tmp_015_og_196_1787233359 WHERE FALSE;

-- ---- statement 1062 ----
SELECT *
FROM tmp_015_og_196_1787233359 q01
WHERE (0 = 1);

-- ---- statement 1063 ----
CREATE TABLE main.tmp_015_og_197_1787233359 AS SELECT cohort1.*, prior_obs
FROM cohort1
LEFT JOIN (
  SELECT subject_id, cohort_start_date, start_date AS prior_obs
  FROM (
    SELECT
      LHS.*,
      observation_period_start_date AS start_date,
      observation_period_end_date AS end_date
    FROM (
      SELECT DISTINCT subject_id, cohort_start_date
      FROM cohort1
    ) LHS
    INNER JOIN observation_period
      ON (LHS.subject_id = observation_period.person_id)
  ) q01
  WHERE (start_date <= cohort_start_date AND end_date >= cohort_start_date)
) RHS
  ON (
    cohort1.subject_id = RHS.subject_id AND
    cohort1.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 1064 ----
SELECT * FROM tmp_015_og_197_1787233359 WHERE FALSE;

-- ---- statement 1065 ----
SELECT *
FROM tmp_015_og_197_1787233359 q01
WHERE (0 = 1);

-- ---- statement 1066 ----
CREATE TABLE main.tmp_015_og_198_1787233359 AS SELECT cohort1.*, future_obs
FROM cohort1
LEFT JOIN (
  SELECT
    subject_id,
    cohort_start_date,
    TRY_CAST(DATEDIFF('day', cohort_start_date, end_date) AS INTEGER) AS future_obs
  FROM (
    SELECT
      LHS.*,
      observation_period_start_date AS start_date,
      observation_period_end_date AS end_date
    FROM (
      SELECT DISTINCT subject_id, cohort_start_date
      FROM cohort1
    ) LHS
    INNER JOIN observation_period
      ON (LHS.subject_id = observation_period.person_id)
  ) q01
  WHERE (start_date <= cohort_start_date AND end_date >= cohort_start_date)
) RHS
  ON (
    cohort1.subject_id = RHS.subject_id AND
    cohort1.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 1067 ----
SELECT * FROM tmp_015_og_198_1787233359 WHERE FALSE;

-- ---- statement 1068 ----
SELECT *
FROM tmp_015_og_198_1787233359 q01
WHERE (0 = 1);

-- ---- statement 1069 ----
CREATE TABLE main.tmp_015_og_199_1787233359 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  age,
  CASE
WHEN (age >= 0 AND age <= 19) THEN '0 to 19'
WHEN (age >= 20 AND age <= 39) THEN '20 to 39'
WHEN (age >= 40 AND age <= 59) THEN '40 to 59'
WHEN (age >= 60 AND age <= 79) THEN '60 to 79'
WHEN (age >= 80) THEN '80 or above'
ELSE 'none'
END AS age_group,
  sex,
  prior_obs,
  future_obs
FROM (
  SELECT
    q01.*,
    TRY_CAST(FLOOR(((((DATE_PART('year', cohort_start_date) * 10000.0) + DATE_PART('month', cohort_start_date) * 100.0) + DATE_PART('day', cohort_start_date)) - (((DATE_PART('year', id_xrh) * 10000.0) + DATE_PART('month', id_xrh) * 100.0) + DATE_PART('day', id_xrh))) / 10000.0) AS INTEGER) AS age
  FROM (
    SELECT cohort1.*, prior_obs, future_obs, sex, id_xrh
    FROM cohort1
    LEFT JOIN (
      SELECT
        subject_id,
        cohort_start_date,
        start_date AS prior_obs,
        TRY_CAST(DATEDIFF('day', cohort_start_date, end_date) AS INTEGER) AS future_obs
      FROM (
        SELECT
          LHS.*,
          observation_period_start_date AS start_date,
          observation_period_end_date AS end_date
        FROM (
          SELECT DISTINCT subject_id, cohort_start_date
          FROM cohort1
        ) LHS
        INNER JOIN observation_period
          ON (LHS.subject_id = observation_period.person_id)
      ) q01
      WHERE (start_date <= cohort_start_date AND end_date >= cohort_start_date)
    ) "...2"
      ON (
        cohort1.subject_id = "...2".subject_id AND
        cohort1.cohort_start_date = "...2".cohort_start_date
      )
    LEFT JOIN (
      SELECT
        person_id AS subject_id,
        CASE
WHEN (gender_concept_id = 8507.0) THEN 'Male'
WHEN (gender_concept_id = 8532.0) THEN 'Female'
ELSE 'none'
END AS sex,
        CASE WHEN ((year_of_birth IS NULL)) THEN (TRY_CAST(NULL AS DATE)) WHEN NOT ((year_of_birth IS NULL)) THEN (TRY_CAST(CONCAT_WS('', TRY_CAST(TRY_CAST(year_of_birth AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((month_of_birth IS NULL)) THEN 1 WHEN NOT ((month_of_birth IS NULL)) THEN month_of_birth END AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((day_of_birth IS NULL)) THEN 1 WHEN NOT ((day_of_birth IS NULL)) THEN day_of_birth END AS INTEGER) AS TEXT)) AS DATE)) END AS id_xrh
      FROM person
    ) "...3"
      ON (cohort1.subject_id = "...3".subject_id)
  ) q01
) q01;

-- ---- statement 1070 ----
SELECT * FROM tmp_015_og_199_1787233359 WHERE FALSE;

-- ---- statement 1071 ----
SELECT *
FROM tmp_015_og_199_1787233359 q01
WHERE (0 = 1);

-- ---- statement 1072 ----
DROP TABLE tmp_015_og_098_1787233353;

-- ---- statement 1073 ----
DROP TABLE tmp_015_og_108_1787233353;

-- ---- statement 1074 ----
DROP TABLE tmp_015_og_118_1787233354;

-- ---- statement 1075 ----
DROP TABLE tmp_015_og_124_1787233354;

-- ---- statement 1076 ----
DROP TABLE tmp_015_og_130_1787233354;

-- ---- statement 1077 ----
DROP TABLE tmp_015_og_136_1787233355;

-- ---- statement 1078 ----
DROP TABLE tmp_015_og_150_1787233356;

-- ---- statement 1079 ----
DROP TABLE tmp_015_og_164_1787233357;

-- ---- statement 1080 ----
DROP TABLE tmp_015_og_174_1787233357;

-- ---- statement 1081 ----
DROP TABLE tmp_015_og_184_1787233358;

-- ---- statement 1082 ----
DROP TABLE tmp_015_og_194_1787233359;

-- ---- statement 1083 ----
DROP TABLE tmp_015_og_195_1787233359;

-- ---- statement 1084 ----
DROP TABLE tmp_015_og_196_1787233359;

-- ---- statement 1085 ----
DROP TABLE tmp_015_og_197_1787233359;

-- ---- statement 1086 ----
DROP TABLE tmp_015_og_198_1787233359;

-- ---- statement 1087 ----
DROP TABLE tmp_015_og_199_1787233359;

-- ---- statement 1088 ----
DROP TABLE cohort1;

-- ---- statement 1089 ----
DROP TABLE cohort2;
