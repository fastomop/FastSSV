-- CohortCharacteristics runtime SQL (355 unique statements captured from a duckdb Eunomia CDM via capture_runtime_sql.R; duckdb dialect)

-- ---- statement 1 ----
SELECT *
FROM study_cohorts_set;

-- ---- statement 2 ----
SELECT *
FROM study_cohorts_attrition;

-- ---- statement 3 ----
SELECT COUNT(*) AS n
FROM (
  SELECT study_cohorts.*
  FROM study_cohorts
  LIMIT 1
) q01;

-- ---- statement 4 ----
SELECT cohort_start_date
FROM study_cohorts
LIMIT 1;

-- ---- statement 5 ----
SELECT table_name FROM information_schema.tables WHERE table_schema = 'main';

-- ---- statement 6 ----
CREATE TABLE main.og_065_1787232984 AS SELECT DISTINCT subject_id, cohort_start_date
FROM study_cohorts;

-- ---- statement 7 ----
SELECT * FROM og_065_1787232984 WHERE FALSE;

-- ---- statement 8 ----
SELECT *
FROM og_065_1787232984 q01
WHERE (0 = 1);

-- ---- statement 9 ----
CREATE TABLE main.wiulx_temp_table AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', start_date, cohort_start_date) AS INTEGER) AS variable_00003,
  TRY_CAST(DATEDIFF('day', cohort_start_date, end_date) AS INTEGER) AS variable_00004
FROM (
  SELECT
    og_065_1787232984.*,
    observation_period_start_date AS start_date,
    observation_period_end_date AS end_date
  FROM og_065_1787232984
  INNER JOIN observation_period
    ON (og_065_1787232984.subject_id = observation_period.person_id)
) q01
WHERE (start_date <= cohort_start_date AND end_date >= cohort_start_date);

-- ---- statement 10 ----
SELECT * FROM wiulx_temp_table WHERE FALSE;

-- ---- statement 11 ----
SELECT *
FROM wiulx_temp_table q01
WHERE (0 = 1);

-- ---- statement 12 ----
DROP TABLE og_065_1787232984;

-- ---- statement 13 ----
CREATE TABLE main.og_065_1787232984 AS SELECT *
FROM wiulx_temp_table;

-- ---- statement 14 ----
DROP TABLE wiulx_temp_table;

-- ---- statement 15 ----
CREATE TABLE main.tmp_007_og_064_1787232984 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  TRY_CAST(FLOOR(((((DATE_PART('year', cohort_start_date) * 10000.0) + DATE_PART('month', cohort_start_date) * 100.0) + DATE_PART('day', cohort_start_date)) - (((DATE_PART('year', id_zmg) * 10000.0) + DATE_PART('month', id_zmg) * 100.0) + DATE_PART('day', id_zmg))) / 10000.0) AS INTEGER) AS variable_00002,
  variable_00001,
  variable_00003,
  variable_00004
FROM (
  SELECT study_cohorts.*, variable_00003, variable_00004, variable_00001, id_zmg
  FROM study_cohorts
  LEFT JOIN og_065_1787232984
    ON (
      study_cohorts.subject_id = og_065_1787232984.subject_id AND
      study_cohorts.cohort_start_date = og_065_1787232984.cohort_start_date
    )
  LEFT JOIN (
    SELECT
      person_id AS subject_id,
      CASE
WHEN (gender_concept_id = 8507.0) THEN 'Male'
WHEN (gender_concept_id = 8532.0) THEN 'Female'
ELSE 'Unknown'
END AS variable_00001,
      CASE WHEN ((year_of_birth IS NULL)) THEN (TRY_CAST(NULL AS DATE)) WHEN NOT ((year_of_birth IS NULL)) THEN (TRY_CAST(CONCAT_WS('', TRY_CAST(TRY_CAST(year_of_birth AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((month_of_birth IS NULL)) THEN 1 WHEN NOT ((month_of_birth IS NULL)) THEN month_of_birth END AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((day_of_birth IS NULL)) THEN 1 WHEN NOT ((day_of_birth IS NULL)) THEN day_of_birth END AS INTEGER) AS TEXT)) AS DATE)) END AS id_zmg
    FROM person
  ) "...3"
    ON (study_cohorts.subject_id = "...3".subject_id)
) q01;

-- ---- statement 16 ----
SELECT * FROM tmp_007_og_064_1787232984 WHERE FALSE;

-- ---- statement 17 ----
SELECT *
FROM tmp_007_og_064_1787232984 q01
WHERE (0 = 1);

-- ---- statement 18 ----
CREATE TABLE main.tmp_007_og_066_1787232984 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  variable_00002,
  variable_00001,
  variable_00003,
  variable_00004,
  TRY_CAST(DATEDIFF('day', cohort_start_date, cohort_end_date) AS INTEGER) + 1 AS variable_00005,
  TRY_CAST(DATEDIFF('day', cohort_end_date, next_start) AS INTEGER) AS variable_00006
FROM (
  SELECT
    tmp_007_og_064_1787232984.*,
    LEAD(cohort_start_date, 1, NULL) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date) AS next_start
  FROM tmp_007_og_064_1787232984
) q01;

-- ---- statement 19 ----
SELECT * FROM tmp_007_og_066_1787232984 WHERE FALSE;

-- ---- statement 20 ----
SELECT *
FROM tmp_007_og_066_1787232984 q01
WHERE (0 = 1);

-- ---- statement 21 ----
SELECT tmp_007_og_066_1787232984.*
FROM tmp_007_og_066_1787232984
WHERE (cohort_definition_id = 1);

-- ---- statement 22 ----
SELECT *
FROM study_cohorts_codelist;

-- ---- statement 23 ----
SELECT tmp_007_og_066_1787232984.*
FROM tmp_007_og_066_1787232984
WHERE (cohort_definition_id = 2);

-- ---- statement 24 ----
SELECT tmp_007_og_066_1787232984.*
FROM tmp_007_og_066_1787232984
WHERE (cohort_definition_id = 3);

-- ---- statement 25 ----
SELECT tmp_007_og_066_1787232984.*
FROM tmp_007_og_066_1787232984
WHERE (cohort_definition_id = 4);

-- ---- statement 26 ----
DROP TABLE tmp_007_og_064_1787232984;

-- ---- statement 27 ----
DROP TABLE tmp_007_og_066_1787232984;

-- ---- statement 28 ----
CREATE TABLE main.tmp_008_og_067_1787232985 AS SELECT DISTINCT q01.*
FROM (
  SELECT cohort_name, subject_id
  FROM study_cohorts
  LEFT JOIN study_cohorts_set
    ON (study_cohorts.cohort_definition_id = study_cohorts_set.cohort_definition_id)
) q01;

-- ---- statement 29 ----
SELECT * FROM tmp_008_og_067_1787232985 WHERE FALSE;

-- ---- statement 30 ----
SELECT *
FROM tmp_008_og_067_1787232985 q01
WHERE (0 = 1);

-- ---- statement 31 ----
SELECT COUNT(*) AS n
FROM (
  SELECT tmp_008_og_067_1787232985.*
  FROM tmp_008_og_067_1787232985
  LIMIT 1
) q01;

-- ---- statement 32 ----
SELECT cohort_name, COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM tmp_008_og_067_1787232985
GROUP BY cohort_name;

-- ---- statement 33 ----
SELECT
  cohort_name_reference,
  cohort_name_comparator,
  COUNT(DISTINCT row(subject_id)) AS number_subjects_overlap
FROM (
  SELECT
    LHS.subject_id AS subject_id,
    LHS.cohort_name AS cohort_name_reference,
    RHS.cohort_name AS cohort_name_comparator
  FROM (
    SELECT DISTINCT subject_id, cohort_name
    FROM tmp_008_og_067_1787232985
  ) LHS
  INNER JOIN (
    SELECT DISTINCT subject_id, cohort_name
    FROM tmp_008_og_067_1787232985
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
GROUP BY cohort_name_reference, cohort_name_comparator;

-- ---- statement 34 ----
DROP TABLE tmp_008_og_067_1787232985;

-- ---- statement 35 ----
SELECT study_cohorts.*
FROM study_cohorts
WHERE (cohort_definition_id = 1);

-- ---- statement 36 ----
SELECT study_cohorts.*
FROM study_cohorts
WHERE (cohort_definition_id = 2);

-- ---- statement 37 ----
SELECT study_cohorts.*
FROM study_cohorts
WHERE (cohort_definition_id = 3);

-- ---- statement 38 ----
SELECT study_cohorts.*
FROM study_cohorts
WHERE (cohort_definition_id = 4);

-- ---- statement 39 ----
CREATE TABLE main.og_214_1787233361 AS SELECT DISTINCT subject_id, cohort_start_date
FROM study_cohorts;

-- ---- statement 40 ----
SELECT * FROM og_214_1787233361 WHERE FALSE;

-- ---- statement 41 ----
SELECT *
FROM og_214_1787233361 q01
WHERE (0 = 1);

-- ---- statement 42 ----
CREATE TABLE main.wkhxe_temp_table AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', start_date, cohort_start_date) AS INTEGER) AS start_obs,
  TRY_CAST(DATEDIFF('day', cohort_start_date, end_date) AS INTEGER) AS end_obs
FROM (
  SELECT
    og_214_1787233361.*,
    observation_period_start_date AS start_date,
    observation_period_end_date AS end_date
  FROM og_214_1787233361
  INNER JOIN observation_period
    ON (og_214_1787233361.subject_id = observation_period.person_id)
) q01
WHERE (start_date <= cohort_start_date AND end_date >= cohort_start_date);

-- ---- statement 43 ----
SELECT COUNT(*) AS n
FROM (
  SELECT q01.*
  FROM (
    SELECT study_cohorts.*, cohort_name
    FROM study_cohorts
    LEFT JOIN study_cohorts_set
      ON (study_cohorts.cohort_definition_id = study_cohorts_set.cohort_definition_id)
  ) q01
  LIMIT 1
) q01;

-- ---- statement 44 ----
SELECT * FROM og_215_1787233361 WHERE FALSE;

-- ---- statement 45 ----
CREATE TEMPORARY TABLE 
og_215_1787233361 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  cohort_name
FROM (
  SELECT
    q01.*,
    MIN(cohort_start_date) OVER (PARTITION BY subject_id, cohort_definition_id) AS col01
  FROM (
    SELECT study_cohorts.*, cohort_name
    FROM study_cohorts
    LEFT JOIN study_cohorts_set
      ON (study_cohorts.cohort_definition_id = study_cohorts_set.cohort_definition_id)
  ) q01
) q01
WHERE (cohort_start_date = col01);

-- ---- statement 46 ----
SELECT
  cohort_name_reference,
  subject_id,
  cohort_name_comparator,
  TRY_CAST(DATEDIFF('day', cohort_start_date, cohort_start_date_comparator) AS INTEGER) AS days_between_cohort_entries
FROM (
  SELECT
    og_215_1787233361_LHS.cohort_name AS cohort_name_reference,
    og_215_1787233361_LHS.cohort_start_date AS cohort_start_date,
    og_215_1787233361_LHS.cohort_end_date AS cohort_end_date,
    og_215_1787233361_LHS.subject_id AS subject_id,
    og_215_1787233361_RHS.cohort_name AS cohort_name_comparator,
    og_215_1787233361_RHS.cohort_start_date AS cohort_start_date_comparator,
    og_215_1787233361_RHS.cohort_end_date AS cohort_end_date_comparator
  FROM og_215_1787233361 og_215_1787233361_LHS
  INNER JOIN og_215_1787233361 og_215_1787233361_RHS
    ON (og_215_1787233361_LHS.subject_id = og_215_1787233361_RHS.subject_id)
) q01
WHERE (cohort_name_reference != cohort_name_comparator);

-- ---- statement 47 ----
SELECT LHS.*, cohort_name
FROM (
  SELECT study_cohorts_codelist.*
  FROM study_cohorts_codelist
  WHERE (cohort_definition_id IN (1))
) LHS
LEFT JOIN study_cohorts_set
  ON (LHS.cohort_definition_id = study_cohorts_set.cohort_definition_id);

-- ---- statement 48 ----
SELECT LHS.*, cohort_name
FROM (
  SELECT study_cohorts_codelist.*
  FROM study_cohorts_codelist
  WHERE (cohort_definition_id IN (2))
) LHS
LEFT JOIN study_cohorts_set
  ON (LHS.cohort_definition_id = study_cohorts_set.cohort_definition_id);

-- ---- statement 49 ----
SELECT LHS.*, cohort_name
FROM (
  SELECT study_cohorts_codelist.*
  FROM study_cohorts_codelist
  WHERE (cohort_definition_id IN (3))
) LHS
LEFT JOIN study_cohorts_set
  ON (LHS.cohort_definition_id = study_cohorts_set.cohort_definition_id);

-- ---- statement 50 ----
SELECT LHS.*, cohort_name
FROM (
  SELECT study_cohorts_codelist.*
  FROM study_cohorts_codelist
  WHERE (cohort_definition_id IN (4))
) LHS
LEFT JOIN study_cohorts_set
  ON (LHS.cohort_definition_id = study_cohorts_set.cohort_definition_id);

-- ---- statement 51 ----
SELECT * FROM og_216_1787233361 WHERE FALSE;

-- ---- statement 52 ----
CREATE  TABLE og_216_1787233361 AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_myiwbhkrmn;

-- ---- statement 53 ----
SELECT *
FROM og_216_1787233361 q01
WHERE (0 = 1);

-- ---- statement 54 ----
SELECT og_216_1787233361.*, concept_name
FROM og_216_1787233361
LEFT JOIN concept
  ON (og_216_1787233361.concept_id = concept.concept_id);

-- ---- statement 55 ----
CREATE TABLE main.og_116_1787233474 AS SELECT DISTINCT subject_id, cohort_start_date
FROM study_cohorts;

-- ---- statement 56 ----
SELECT * FROM og_116_1787233474 WHERE FALSE;

-- ---- statement 57 ----
SELECT *
FROM og_116_1787233474 q01
WHERE (0 = 1);

-- ---- statement 58 ----
CREATE TABLE main.jkdae_temp_table AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', start_date, cohort_start_date) AS INTEGER) AS start_obs,
  TRY_CAST(DATEDIFF('day', cohort_start_date, end_date) AS INTEGER) AS end_obs
FROM (
  SELECT
    og_116_1787233474.*,
    observation_period_start_date AS start_date,
    observation_period_end_date AS end_date
  FROM og_116_1787233474
  INNER JOIN observation_period
    ON (og_116_1787233474.subject_id = observation_period.person_id)
) q01
WHERE (start_date <= cohort_start_date AND end_date >= cohort_start_date);

-- ---- statement 59 ----
SELECT * FROM jkdae_temp_table WHERE FALSE;

-- ---- statement 60 ----
SELECT *
FROM jkdae_temp_table q01
WHERE (0 = 1);

-- ---- statement 61 ----
DROP TABLE og_116_1787233474;

-- ---- statement 62 ----
CREATE TABLE main.og_116_1787233474 AS SELECT *
FROM jkdae_temp_table;

-- ---- statement 63 ----
DROP TABLE jkdae_temp_table;

-- ---- statement 64 ----
SELECT * FROM og_117_1787233474 WHERE FALSE;

-- ---- statement 65 ----
CREATE TEMPORARY TABLE 
og_117_1787233474 AS
SELECT study_cohorts.*, start_obs, end_obs
FROM study_cohorts
LEFT JOIN og_116_1787233474
  ON (
    study_cohorts.subject_id = og_116_1787233474.subject_id AND
    study_cohorts.cohort_start_date = og_116_1787233474.cohort_start_date
  );

-- ---- statement 66 ----
CREATE TABLE main.tmp_017_individuals AS SELECT
  q01.*,
  TRY_CAST(DATE_ADD(cohort_start_date, INTERVAL (start_obs) day) AS DATE) AS window_start,
  TRY_CAST(DATE_ADD(cohort_start_date, INTERVAL (end_obs) day) AS DATE) AS window_end
FROM (
  SELECT
    q01.*,
    ROW_NUMBER() OVER (ORDER BY subject_id, cohort_start_date) AS obs_id
  FROM (
    SELECT DISTINCT
      subject_id,
      cohort_start_date,
      -start_obs AS start_obs,
      end_obs
    FROM og_117_1787233474
  ) q01
) q01;

-- ---- statement 67 ----
SELECT * FROM tmp_017_individuals WHERE FALSE;

-- ---- statement 68 ----
SELECT *
FROM tmp_017_individuals q01
WHERE (0 = 1);

-- ---- statement 69 ----
CREATE TABLE main.tmp_017_table AS SELECT
  person_id AS subject_id,
  cohort_start_date,
  start_obs,
  end_obs,
  obs_id,
  start_diff,
  end_diff,
  condition_concept_id AS standard
FROM (
  SELECT
    q01.*,
    TRY_CAST(DATEDIFF('day', cohort_start_date, condition_start_date) AS INTEGER) AS start_diff,
    TRY_CAST(DATEDIFF('day', cohort_start_date, condition_start_date) AS INTEGER) AS end_diff
  FROM (
    SELECT
      person_id,
      condition_start_date,
      condition_concept_id,
      cohort_start_date,
      start_obs,
      end_obs,
      obs_id,
      window_start,
      window_end
    FROM condition_occurrence
    INNER JOIN tmp_017_individuals
      ON (condition_occurrence.person_id = tmp_017_individuals.subject_id)
  ) q01
) q01
WHERE
  (condition_start_date >= window_start AND condition_start_date <= window_end) AND
  (end_diff >= TRY_CAST(-365.0 AS INTEGER)) AND
  (start_diff <= TRY_CAST(0.0 AS INTEGER));

-- ---- statement 70 ----
SELECT * FROM tmp_017_table WHERE FALSE;

-- ---- statement 71 ----
SELECT *
FROM tmp_017_table q01
WHERE (0 = 1);

-- ---- statement 72 ----
CREATE TABLE main.tmp_017_table_window AS SELECT DISTINCT subject_id, cohort_start_date, obs_id, standard AS concept
FROM tmp_017_table
WHERE (start_diff >= -365.0 AND start_diff <= -1.0);

-- ---- statement 73 ----
SELECT * FROM tmp_017_table_window WHERE FALSE;

-- ---- statement 74 ----
SELECT *
FROM tmp_017_table_window q01
WHERE (0 = 1);

-- ---- statement 75 ----
CREATE TABLE main.tmp_017_table_window_cohort AS SELECT obs_id, concept
FROM tmp_017_table_window
INNER JOIN (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE (cohort_definition_id = 1)
) RHS
  ON (
    tmp_017_table_window.subject_id = RHS.subject_id AND
    tmp_017_table_window.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 76 ----
SELECT * FROM tmp_017_table_window_cohort WHERE FALSE;

-- ---- statement 77 ----
SELECT *
FROM tmp_017_table_window_cohort q01
WHERE (0 = 1);

-- ---- statement 78 ----
SELECT concept, TRY_CAST(COUNT(*) AS DOUBLE) AS count
FROM tmp_017_table_window_cohort
GROUP BY concept;

-- ---- statement 79 ----
DROP TABLE tmp_017_table_window_cohort;

-- ---- statement 80 ----
CREATE TABLE main.tmp_017_table_window_cohort AS SELECT obs_id, concept
FROM tmp_017_table_window
INNER JOIN (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE (cohort_definition_id = 2)
) RHS
  ON (
    tmp_017_table_window.subject_id = RHS.subject_id AND
    tmp_017_table_window.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 81 ----
CREATE TABLE main.tmp_017_table_window_cohort AS SELECT obs_id, concept
FROM tmp_017_table_window
INNER JOIN (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE (cohort_definition_id = 3)
) RHS
  ON (
    tmp_017_table_window.subject_id = RHS.subject_id AND
    tmp_017_table_window.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 82 ----
CREATE TABLE main.tmp_017_table_window_cohort AS SELECT obs_id, concept
FROM tmp_017_table_window
INNER JOIN (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE (cohort_definition_id = 4)
) RHS
  ON (
    tmp_017_table_window.subject_id = RHS.subject_id AND
    tmp_017_table_window.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 83 ----
DROP TABLE tmp_017_table_window;

-- ---- statement 84 ----
CREATE TABLE main.tmp_017_table_window AS SELECT DISTINCT subject_id, cohort_start_date, obs_id, standard AS concept
FROM tmp_017_table
WHERE (start_diff >= 0.0 AND start_diff <= 0.0);

-- ---- statement 85 ----
CREATE TABLE main.tmp_017_table_window AS SELECT DISTINCT subject_id, cohort_start_date, obs_id, 'denominator' AS concept
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    start_obs AS start_diff,
    end_obs AS end_diff,
    obs_id,
    window_start,
    window_end
  FROM tmp_017_individuals
) q01
WHERE (end_diff >= -365.0 AND start_diff <= -1.0);

-- ---- statement 86 ----
CREATE TABLE main.tmp_017_table_window AS SELECT DISTINCT subject_id, cohort_start_date, obs_id, 'denominator' AS concept
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    start_obs AS start_diff,
    end_obs AS end_diff,
    obs_id,
    window_start,
    window_end
  FROM tmp_017_individuals
) q01
WHERE (end_diff >= 0.0 AND start_diff <= 0.0);

-- ---- statement 87 ----
SELECT * FROM tmp_018_og_118_1787233475 WHERE FALSE;

-- ---- statement 88 ----
CREATE  TABLE tmp_018_og_118_1787233475 AS SELECT #1 FROM _duckdb_write_view_boxpilxung;

-- ---- statement 89 ----
SELECT *
FROM tmp_018_og_118_1787233475 q01
WHERE (0 = 1);

-- ---- statement 90 ----
SELECT concept.concept_id AS concept_id, concept_name
FROM concept
INNER JOIN tmp_018_og_118_1787233475
  ON (concept.concept_id = tmp_018_og_118_1787233475.concept_id);

-- ---- statement 91 ----
DROP TABLE tmp_018_og_118_1787233475;

-- ---- statement 92 ----
DROP TABLE tmp_017_individuals;

-- ---- statement 93 ----
DROP TABLE tmp_017_table;

-- ---- statement 94 ----
SELECT COUNT(*) AS n
FROM person;

-- ---- statement 95 ----
CREATE TABLE main.og_192_1787233501 AS SELECT DISTINCT subject_id, cohort_start_date
FROM study_cohorts;

-- ---- statement 96 ----
SELECT * FROM og_192_1787233501 WHERE FALSE;

-- ---- statement 97 ----
SELECT *
FROM og_192_1787233501 q01
WHERE (0 = 1);

-- ---- statement 98 ----
CREATE TABLE main.ukvnr_temp_table AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', start_date, cohort_start_date) AS INTEGER) AS variable_00003,
  TRY_CAST(DATEDIFF('day', cohort_start_date, end_date) AS INTEGER) AS variable_00004
FROM (
  SELECT
    og_192_1787233501.*,
    observation_period_start_date AS start_date,
    observation_period_end_date AS end_date
  FROM og_192_1787233501
  INNER JOIN observation_period
    ON (og_192_1787233501.subject_id = observation_period.person_id)
) q01
WHERE (start_date <= cohort_start_date AND end_date >= cohort_start_date);

-- ---- statement 99 ----
SELECT * FROM ukvnr_temp_table WHERE FALSE;

-- ---- statement 100 ----
SELECT *
FROM ukvnr_temp_table q01
WHERE (0 = 1);

-- ---- statement 101 ----
DROP TABLE og_192_1787233501;

-- ---- statement 102 ----
CREATE TABLE main.og_192_1787233501 AS SELECT *
FROM ukvnr_temp_table;

-- ---- statement 103 ----
DROP TABLE ukvnr_temp_table;

-- ---- statement 104 ----
CREATE TABLE main.tmp_026_og_191_1787233501 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  TRY_CAST(FLOOR(((((DATE_PART('year', cohort_start_date) * 10000.0) + DATE_PART('month', cohort_start_date) * 100.0) + DATE_PART('day', cohort_start_date)) - (((DATE_PART('year', id_ool) * 10000.0) + DATE_PART('month', id_ool) * 100.0) + DATE_PART('day', id_ool))) / 10000.0) AS INTEGER) AS variable_00002,
  variable_00001,
  variable_00003,
  variable_00004
FROM (
  SELECT study_cohorts.*, variable_00003, variable_00004, variable_00001, id_ool
  FROM study_cohorts
  LEFT JOIN og_192_1787233501
    ON (
      study_cohorts.subject_id = og_192_1787233501.subject_id AND
      study_cohorts.cohort_start_date = og_192_1787233501.cohort_start_date
    )
  LEFT JOIN (
    SELECT
      person_id AS subject_id,
      CASE
WHEN (gender_concept_id = 8507.0) THEN 'Male'
WHEN (gender_concept_id = 8532.0) THEN 'Female'
ELSE 'Unknown'
END AS variable_00001,
      CASE WHEN ((year_of_birth IS NULL)) THEN (TRY_CAST(NULL AS DATE)) WHEN NOT ((year_of_birth IS NULL)) THEN (TRY_CAST(CONCAT_WS('', TRY_CAST(TRY_CAST(year_of_birth AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((month_of_birth IS NULL)) THEN 1 WHEN NOT ((month_of_birth IS NULL)) THEN month_of_birth END AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((day_of_birth IS NULL)) THEN 1 WHEN NOT ((day_of_birth IS NULL)) THEN day_of_birth END AS INTEGER) AS TEXT)) AS DATE)) END AS id_ool
    FROM person
  ) "...3"
    ON (study_cohorts.subject_id = "...3".subject_id)
) q01;

-- ---- statement 105 ----
SELECT * FROM tmp_026_og_191_1787233501 WHERE FALSE;

-- ---- statement 106 ----
SELECT *
FROM tmp_026_og_191_1787233501 q01
WHERE (0 = 1);

-- ---- statement 107 ----
CREATE TABLE main.tmp_026_og_193_1787233501 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  variable_00002,
  variable_00001,
  variable_00003,
  variable_00004,
  TRY_CAST(DATEDIFF('day', cohort_start_date, cohort_end_date) AS INTEGER) + 1 AS variable_00005,
  TRY_CAST(DATEDIFF('day', cohort_end_date, next_start) AS INTEGER) AS variable_00006
FROM (
  SELECT
    tmp_026_og_191_1787233501.*,
    LEAD(cohort_start_date, 1, NULL) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date) AS next_start
  FROM tmp_026_og_191_1787233501
) q01;

-- ---- statement 108 ----
SELECT * FROM tmp_026_og_193_1787233501 WHERE FALSE;

-- ---- statement 109 ----
SELECT *
FROM tmp_026_og_193_1787233501 q01
WHERE (0 = 1);

-- ---- statement 110 ----
SELECT tmp_026_og_193_1787233501.*
FROM tmp_026_og_193_1787233501
WHERE (cohort_definition_id = 1);

-- ---- statement 111 ----
SELECT tmp_026_og_193_1787233501.*
FROM tmp_026_og_193_1787233501
WHERE (cohort_definition_id = 2);

-- ---- statement 112 ----
SELECT tmp_026_og_193_1787233501.*
FROM tmp_026_og_193_1787233501
WHERE (cohort_definition_id = 3);

-- ---- statement 113 ----
SELECT tmp_026_og_193_1787233501.*
FROM tmp_026_og_193_1787233501
WHERE (cohort_definition_id = 4);

-- ---- statement 114 ----
DROP TABLE tmp_026_og_191_1787233501;

-- ---- statement 115 ----
DROP TABLE tmp_026_og_193_1787233501;

-- ---- statement 116 ----
CREATE TABLE main.tmp_028_og_195_1787233502 AS SELECT
  LHS.*,
  observation_period_start_date AS id_lus,
  observation_period_end_date AS id_yid
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM study_cohorts
) LHS
INNER JOIN observation_period
  ON (LHS.subject_id = observation_period.person_id);

-- ---- statement 117 ----
SELECT * FROM tmp_028_og_195_1787233502 WHERE FALSE;

-- ---- statement 118 ----
SELECT *
FROM tmp_028_og_195_1787233502 q01
WHERE (0 = 1);

-- ---- statement 119 ----
CREATE TABLE main.tmp_028_og_196_1787233502 AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_lus) AS INTEGER) AS id_lus,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_yid) AS INTEGER) AS id_yid
FROM tmp_028_og_195_1787233502
WHERE (cohort_start_date >= id_lus AND cohort_start_date <= id_yid);

-- ---- statement 120 ----
SELECT * FROM tmp_028_og_196_1787233502 WHERE FALSE;

-- ---- statement 121 ----
SELECT *
FROM tmp_028_og_196_1787233502 q01
WHERE (0 = 1);

-- ---- statement 122 ----
CREATE TABLE main.tmp_028_og_197_1787233502 AS SELECT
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

-- ---- statement 123 ----
SELECT * FROM tmp_028_og_197_1787233502 WHERE FALSE;

-- ---- statement 124 ----
SELECT *
FROM tmp_028_og_197_1787233502 q01
WHERE (0 = 1);

-- ---- statement 125 ----
CREATE TABLE main.tmp_028_og_198_1787233502 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_028_og_197_1787233502
WHERE ("start" <= 0.0);

-- ---- statement 126 ----
SELECT * FROM tmp_028_og_198_1787233502 WHERE FALSE;

-- ---- statement 127 ----
SELECT *
FROM tmp_028_og_198_1787233502 q01
WHERE (0 = 1);

-- ---- statement 128 ----
CREATE TABLE main.tmp_028_og_199_1787233502 AS SELECT q01.*, 'inf_to_0' AS window_name
FROM (
  SELECT subject_id, index_date, id_name, TRY_CAST(COUNT(*) AS DOUBLE) AS count
  FROM tmp_028_og_198_1787233502
  GROUP BY subject_id, index_date, id_name
) q01;

-- ---- statement 129 ----
SELECT * FROM tmp_028_og_199_1787233502 WHERE FALSE;

-- ---- statement 130 ----
SELECT *
FROM tmp_028_og_199_1787233502 q01
WHERE (0 = 1);

-- ---- statement 131 ----
SELECT DISTINCT id_name, window_name
FROM tmp_028_og_199_1787233502;

-- ---- statement 132 ----
CREATE TABLE main.tmp_028_og_200_1787233502 AS SELECT
  subject_id,
  index_date AS cohort_start_date,
  MAX(CASE WHEN (id_name = 'all' AND window_name = 'inf_to_0') THEN count WHEN NOT (id_name = 'all' AND window_name = 'inf_to_0') THEN 0.0 END) AS variable_00007
FROM tmp_028_og_199_1787233502
GROUP BY subject_id, index_date;

-- ---- statement 133 ----
SELECT * FROM tmp_028_og_200_1787233502 WHERE FALSE;

-- ---- statement 134 ----
SELECT *
FROM tmp_028_og_200_1787233502 q01
WHERE (0 = 1);

-- ---- statement 135 ----
CREATE TABLE main.tmp_028_og_201_1787233502 AS SELECT study_cohorts.*, variable_00007
FROM study_cohorts
LEFT JOIN tmp_028_og_200_1787233502
  ON (
    study_cohorts.subject_id = tmp_028_og_200_1787233502.subject_id AND
    study_cohorts.cohort_start_date = tmp_028_og_200_1787233502.cohort_start_date
  );

-- ---- statement 136 ----
SELECT * FROM tmp_028_og_201_1787233502 WHERE FALSE;

-- ---- statement 137 ----
SELECT *
FROM tmp_028_og_201_1787233502 q01
WHERE (0 = 1);

-- ---- statement 138 ----
CREATE TABLE main.tmp_028_og_202_1787233502 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE WHEN ((variable_00007 IS NULL)) THEN 0.0 WHEN NOT ((variable_00007 IS NULL)) THEN variable_00007 END AS variable_00007
FROM tmp_028_og_201_1787233502;

-- ---- statement 139 ----
SELECT * FROM tmp_028_og_202_1787233502 WHERE FALSE;

-- ---- statement 140 ----
SELECT *
FROM tmp_028_og_202_1787233502 q01
WHERE (0 = 1);

-- ---- statement 141 ----
CREATE TABLE main.tmp_027_og_194_1787233502 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE WHEN (id_lus <= 0.0) THEN variable_00007 WHEN NOT (id_lus <= 0.0) THEN NULL END AS variable_00007
FROM (
  SELECT tmp_028_og_202_1787233502.*, id_lus, id_yid
  FROM tmp_028_og_202_1787233502
  LEFT JOIN tmp_028_og_196_1787233502
    ON (
      tmp_028_og_202_1787233502.subject_id = tmp_028_og_196_1787233502.subject_id AND
      tmp_028_og_202_1787233502.cohort_start_date = tmp_028_og_196_1787233502.cohort_start_date
    )
) q01;

-- ---- statement 142 ----
SELECT * FROM tmp_027_og_194_1787233502 WHERE FALSE;

-- ---- statement 143 ----
SELECT *
FROM tmp_027_og_194_1787233502 q01
WHERE (0 = 1);

-- ---- statement 144 ----
DROP TABLE tmp_028_og_195_1787233502;

-- ---- statement 145 ----
DROP TABLE tmp_028_og_196_1787233502;

-- ---- statement 146 ----
DROP TABLE tmp_028_og_197_1787233502;

-- ---- statement 147 ----
DROP TABLE tmp_028_og_198_1787233502;

-- ---- statement 148 ----
DROP TABLE tmp_028_og_199_1787233502;

-- ---- statement 149 ----
DROP TABLE tmp_028_og_200_1787233502;

-- ---- statement 150 ----
DROP TABLE tmp_028_og_201_1787233502;

-- ---- statement 151 ----
DROP TABLE tmp_028_og_202_1787233502;

-- ---- statement 152 ----
SELECT tmp_027_og_194_1787233502.*
FROM tmp_027_og_194_1787233502
WHERE (cohort_definition_id = 1);

-- ---- statement 153 ----
SELECT tmp_027_og_194_1787233502.*
FROM tmp_027_og_194_1787233502
WHERE (cohort_definition_id = 2);

-- ---- statement 154 ----
SELECT tmp_027_og_194_1787233502.*
FROM tmp_027_og_194_1787233502
WHERE (cohort_definition_id = 3);

-- ---- statement 155 ----
SELECT tmp_027_og_194_1787233502.*
FROM tmp_027_og_194_1787233502
WHERE (cohort_definition_id = 4);

-- ---- statement 156 ----
DROP TABLE tmp_027_og_194_1787233502;

-- ---- statement 157 ----
SELECT cohort_definition_id
FROM study_cohorts
LIMIT 1;

-- ---- statement 158 ----
SELECT * FROM tmp_030_og_204_1787233503 WHERE FALSE;

-- ---- statement 159 ----
CREATE  TABLE tmp_030_og_204_1787233503 AS SELECT #1,#2 FROM _duckdb_write_view_lbgwvqlgih;

-- ---- statement 160 ----
SELECT *
FROM tmp_030_og_204_1787233503 q01
WHERE (0 = 1);

-- ---- statement 161 ----
CREATE TABLE main.tmp_030_og_205_1787233503 AS SELECT
  LHS.*,
  observation_period_start_date AS id_eqt,
  observation_period_end_date AS id_spn
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM study_cohorts
) LHS
INNER JOIN observation_period
  ON (LHS.subject_id = observation_period.person_id);

-- ---- statement 162 ----
SELECT * FROM tmp_030_og_205_1787233503 WHERE FALSE;

-- ---- statement 163 ----
SELECT *
FROM tmp_030_og_205_1787233503 q01
WHERE (0 = 1);

-- ---- statement 164 ----
CREATE TABLE main.tmp_030_og_206_1787233503 AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_eqt) AS INTEGER) AS id_eqt,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_spn) AS INTEGER) AS id_spn
FROM tmp_030_og_205_1787233503
WHERE (cohort_start_date >= id_eqt AND cohort_start_date <= id_spn);

-- ---- statement 165 ----
SELECT * FROM tmp_030_og_206_1787233503 WHERE FALSE;

-- ---- statement 166 ----
SELECT *
FROM tmp_030_og_206_1787233503 q01
WHERE (0 = 1);

-- ---- statement 167 ----
CREATE TABLE main.tmp_030_og_207_1787233503 AS SELECT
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
      INNER JOIN tmp_030_og_204_1787233503
        ON (study_cohorts.cohort_definition_id = tmp_030_og_204_1787233503.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 168 ----
SELECT * FROM tmp_030_og_207_1787233503 WHERE FALSE;

-- ---- statement 169 ----
SELECT *
FROM tmp_030_og_207_1787233503 q01
WHERE (0 = 1);

-- ---- statement 170 ----
CREATE TABLE main.tmp_030_og_208_1787233503 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_030_og_207_1787233503
WHERE ("start" <= 0.0);

-- ---- statement 171 ----
SELECT * FROM tmp_030_og_208_1787233503 WHERE FALSE;

-- ---- statement 172 ----
SELECT *
FROM tmp_030_og_208_1787233503 q01
WHERE (0 = 1);

-- ---- statement 173 ----
CREATE TABLE main.tmp_030_og_209_1787233503 AS SELECT q01.*, 'inf_to_0' AS window_name
FROM (
  SELECT q01.*, 1.0 AS flag
  FROM (
    SELECT DISTINCT subject_id, index_date, id_name
    FROM tmp_030_og_208_1787233503
  ) q01
) q01;

-- ---- statement 174 ----
SELECT * FROM tmp_030_og_209_1787233503 WHERE FALSE;

-- ---- statement 175 ----
SELECT *
FROM tmp_030_og_209_1787233503 q01
WHERE (0 = 1);

-- ---- statement 176 ----
SELECT DISTINCT id_name, window_name
FROM tmp_030_og_209_1787233503;

-- ---- statement 177 ----
CREATE TABLE main.tmp_030_og_210_1787233503 AS SELECT
  subject_id,
  index_date AS cohort_start_date,
  MAX(CASE WHEN (id_name = 'variable_00010' AND window_name = 'inf_to_0') THEN flag WHEN NOT (id_name = 'variable_00010' AND window_name = 'inf_to_0') THEN 0.0 END) AS variable_00010,
  MAX(CASE WHEN (id_name = 'variable_00011' AND window_name = 'inf_to_0') THEN flag WHEN NOT (id_name = 'variable_00011' AND window_name = 'inf_to_0') THEN 0.0 END) AS variable_00011,
  MAX(CASE WHEN (id_name = 'variable_00009' AND window_name = 'inf_to_0') THEN flag WHEN NOT (id_name = 'variable_00009' AND window_name = 'inf_to_0') THEN 0.0 END) AS variable_00009,
  MAX(CASE WHEN (id_name = 'variable_00008' AND window_name = 'inf_to_0') THEN flag WHEN NOT (id_name = 'variable_00008' AND window_name = 'inf_to_0') THEN 0.0 END) AS variable_00008
FROM tmp_030_og_209_1787233503
GROUP BY subject_id, index_date;

-- ---- statement 178 ----
SELECT * FROM tmp_030_og_210_1787233503 WHERE FALSE;

-- ---- statement 179 ----
SELECT *
FROM tmp_030_og_210_1787233503 q01
WHERE (0 = 1);

-- ---- statement 180 ----
CREATE TABLE main.tmp_030_og_211_1787233503 AS SELECT
  study_cohorts.*,
  variable_00010,
  variable_00011,
  variable_00009,
  variable_00008
FROM study_cohorts
LEFT JOIN tmp_030_og_210_1787233503
  ON (
    study_cohorts.subject_id = tmp_030_og_210_1787233503.subject_id AND
    study_cohorts.cohort_start_date = tmp_030_og_210_1787233503.cohort_start_date
  );

-- ---- statement 181 ----
SELECT * FROM tmp_030_og_211_1787233503 WHERE FALSE;

-- ---- statement 182 ----
SELECT *
FROM tmp_030_og_211_1787233503 q01
WHERE (0 = 1);

-- ---- statement 183 ----
CREATE TABLE main.tmp_030_og_212_1787233503 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE WHEN ((variable_00010 IS NULL)) THEN 0.0 WHEN NOT ((variable_00010 IS NULL)) THEN variable_00010 END AS variable_00010,
  CASE WHEN ((variable_00011 IS NULL)) THEN 0.0 WHEN NOT ((variable_00011 IS NULL)) THEN variable_00011 END AS variable_00011,
  CASE WHEN ((variable_00009 IS NULL)) THEN 0.0 WHEN NOT ((variable_00009 IS NULL)) THEN variable_00009 END AS variable_00009,
  CASE WHEN ((variable_00008 IS NULL)) THEN 0.0 WHEN NOT ((variable_00008 IS NULL)) THEN variable_00008 END AS variable_00008
FROM tmp_030_og_211_1787233503;

-- ---- statement 184 ----
SELECT * FROM tmp_030_og_212_1787233503 WHERE FALSE;

-- ---- statement 185 ----
SELECT *
FROM tmp_030_og_212_1787233503 q01
WHERE (0 = 1);

-- ---- statement 186 ----
CREATE TABLE main.tmp_029_og_203_1787233503 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  CASE WHEN (id_eqt <= 0.0) THEN variable_00010 WHEN NOT (id_eqt <= 0.0) THEN NULL END AS variable_00010,
  CASE WHEN (id_eqt <= 0.0) THEN variable_00011 WHEN NOT (id_eqt <= 0.0) THEN NULL END AS variable_00011,
  CASE WHEN (id_eqt <= 0.0) THEN variable_00009 WHEN NOT (id_eqt <= 0.0) THEN NULL END AS variable_00009,
  CASE WHEN (id_eqt <= 0.0) THEN variable_00008 WHEN NOT (id_eqt <= 0.0) THEN NULL END AS variable_00008
FROM (
  SELECT tmp_030_og_212_1787233503.*, id_eqt, id_spn
  FROM tmp_030_og_212_1787233503
  LEFT JOIN tmp_030_og_206_1787233503
    ON (
      tmp_030_og_212_1787233503.subject_id = tmp_030_og_206_1787233503.subject_id AND
      tmp_030_og_212_1787233503.cohort_start_date = tmp_030_og_206_1787233503.cohort_start_date
    )
) q01;

-- ---- statement 187 ----
SELECT * FROM tmp_029_og_203_1787233503 WHERE FALSE;

-- ---- statement 188 ----
SELECT *
FROM tmp_029_og_203_1787233503 q01
WHERE (0 = 1);

-- ---- statement 189 ----
DROP TABLE tmp_030_og_204_1787233503;

-- ---- statement 190 ----
DROP TABLE tmp_030_og_205_1787233503;

-- ---- statement 191 ----
DROP TABLE tmp_030_og_206_1787233503;

-- ---- statement 192 ----
DROP TABLE tmp_030_og_207_1787233503;

-- ---- statement 193 ----
DROP TABLE tmp_030_og_208_1787233503;

-- ---- statement 194 ----
DROP TABLE tmp_030_og_209_1787233503;

-- ---- statement 195 ----
DROP TABLE tmp_030_og_210_1787233503;

-- ---- statement 196 ----
DROP TABLE tmp_030_og_211_1787233503;

-- ---- statement 197 ----
DROP TABLE tmp_030_og_212_1787233503;

-- ---- statement 198 ----
SELECT tmp_029_og_203_1787233503.*
FROM tmp_029_og_203_1787233503
WHERE (cohort_definition_id = 1);

-- ---- statement 199 ----
SELECT tmp_029_og_203_1787233503.*
FROM tmp_029_og_203_1787233503
WHERE (cohort_definition_id = 2);

-- ---- statement 200 ----
SELECT tmp_029_og_203_1787233503.*
FROM tmp_029_og_203_1787233503
WHERE (cohort_definition_id = 3);

-- ---- statement 201 ----
SELECT tmp_029_og_203_1787233503.*
FROM tmp_029_og_203_1787233503
WHERE (cohort_definition_id = 4);

-- ---- statement 202 ----
DROP TABLE tmp_029_og_203_1787233503;

-- ---- statement 203 ----
CREATE TABLE main.tmp_031_og_213_1787233504 AS SELECT DISTINCT q01.*
FROM (
  SELECT cohort_name, subject_id
  FROM study_cohorts
  LEFT JOIN study_cohorts_set
    ON (study_cohorts.cohort_definition_id = study_cohorts_set.cohort_definition_id)
) q01;

-- ---- statement 204 ----
SELECT * FROM tmp_031_og_213_1787233504 WHERE FALSE;

-- ---- statement 205 ----
SELECT *
FROM tmp_031_og_213_1787233504 q01
WHERE (0 = 1);

-- ---- statement 206 ----
SELECT COUNT(*) AS n
FROM (
  SELECT tmp_031_og_213_1787233504.*
  FROM tmp_031_og_213_1787233504
  LIMIT 1
) q01;

-- ---- statement 207 ----
SELECT cohort_name, COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM tmp_031_og_213_1787233504
GROUP BY cohort_name;

-- ---- statement 208 ----
SELECT
  cohort_name_reference,
  cohort_name_comparator,
  COUNT(DISTINCT row(subject_id)) AS number_subjects_overlap
FROM (
  SELECT
    LHS.subject_id AS subject_id,
    LHS.cohort_name AS cohort_name_reference,
    RHS.cohort_name AS cohort_name_comparator
  FROM (
    SELECT DISTINCT subject_id, cohort_name
    FROM tmp_031_og_213_1787233504
  ) LHS
  INNER JOIN (
    SELECT DISTINCT subject_id, cohort_name
    FROM tmp_031_og_213_1787233504
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
GROUP BY cohort_name_reference, cohort_name_comparator;

-- ---- statement 209 ----
DROP TABLE tmp_031_og_213_1787233504;

-- ---- statement 210 ----
CREATE TABLE main.tmp_032_og_214_1787233504 AS SELECT DISTINCT q01.*
FROM (
  SELECT cohort_name, subject_id, cohort_start_date
  FROM study_cohorts
  LEFT JOIN study_cohorts_set
    ON (study_cohorts.cohort_definition_id = study_cohorts_set.cohort_definition_id)
) q01;

-- ---- statement 211 ----
SELECT * FROM tmp_032_og_214_1787233504 WHERE FALSE;

-- ---- statement 212 ----
SELECT *
FROM tmp_032_og_214_1787233504 q01
WHERE (0 = 1);

-- ---- statement 213 ----
SELECT COUNT(*) AS n
FROM (
  SELECT tmp_032_og_214_1787233504.*
  FROM tmp_032_og_214_1787233504
  LIMIT 1
) q01;

-- ---- statement 214 ----
CREATE TABLE main.trqes_temp_table AS SELECT id_tpw, cohort_name
FROM tmp_032_og_214_1787233504
LEFT JOIN (
  SELECT
    q01.*,
    ROW_NUMBER() OVER (ORDER BY subject_id, cohort_start_date) AS id_tpw
  FROM (
    SELECT DISTINCT subject_id, cohort_start_date
    FROM tmp_032_og_214_1787233504
  ) q01
) RHS
  ON (
    tmp_032_og_214_1787233504.subject_id = RHS.subject_id AND
    tmp_032_og_214_1787233504.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 215 ----
SELECT * FROM trqes_temp_table WHERE FALSE;

-- ---- statement 216 ----
SELECT *
FROM trqes_temp_table q01
WHERE (0 = 1);

-- ---- statement 217 ----
DROP TABLE tmp_032_og_214_1787233504;

-- ---- statement 218 ----
CREATE TABLE main.tmp_032_og_214_1787233504 AS SELECT *
FROM trqes_temp_table;

-- ---- statement 219 ----
DROP TABLE trqes_temp_table;

-- ---- statement 220 ----
SELECT cohort_name, COUNT(DISTINCT row(id_tpw)) AS number_subjects
FROM tmp_032_og_214_1787233504
GROUP BY cohort_name;

-- ---- statement 221 ----
SELECT
  cohort_name_reference,
  cohort_name_comparator,
  COUNT(DISTINCT row(id_tpw)) AS number_subjects_overlap
FROM (
  SELECT
    LHS.id_tpw AS id_tpw,
    LHS.cohort_name AS cohort_name_reference,
    RHS.cohort_name AS cohort_name_comparator
  FROM (
    SELECT DISTINCT tmp_032_og_214_1787233504.*
    FROM tmp_032_og_214_1787233504
  ) LHS
  INNER JOIN (
    SELECT DISTINCT tmp_032_og_214_1787233504.*
    FROM tmp_032_og_214_1787233504
  ) RHS
    ON (LHS.id_tpw = RHS.id_tpw)
) q01
GROUP BY cohort_name_reference, cohort_name_comparator;

-- ---- statement 222 ----
SELECT * FROM og_215_1787233504 WHERE FALSE;

-- ---- statement 223 ----
CREATE TEMPORARY TABLE 
og_215_1787233504 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  cohort_name
FROM (
  SELECT
    q01.*,
    MIN(cohort_start_date) OVER (PARTITION BY subject_id, cohort_definition_id) AS col01
  FROM (
    SELECT study_cohorts.*, cohort_name
    FROM study_cohorts
    LEFT JOIN study_cohorts_set
      ON (study_cohorts.cohort_definition_id = study_cohorts_set.cohort_definition_id)
  ) q01
) q01
WHERE (cohort_start_date = col01);

-- ---- statement 224 ----
SELECT
  cohort_name_reference,
  subject_id,
  cohort_name_comparator,
  TRY_CAST(DATEDIFF('day', cohort_start_date, cohort_start_date_comparator) AS INTEGER) AS days_between_cohort_entries
FROM (
  SELECT
    og_215_1787233504_LHS.cohort_name AS cohort_name_reference,
    og_215_1787233504_LHS.cohort_start_date AS cohort_start_date,
    og_215_1787233504_LHS.cohort_end_date AS cohort_end_date,
    og_215_1787233504_LHS.subject_id AS subject_id,
    og_215_1787233504_RHS.cohort_name AS cohort_name_comparator,
    og_215_1787233504_RHS.cohort_start_date AS cohort_start_date_comparator,
    og_215_1787233504_RHS.cohort_end_date AS cohort_end_date_comparator
  FROM og_215_1787233504 og_215_1787233504_LHS
  INNER JOIN og_215_1787233504 og_215_1787233504_RHS
    ON (og_215_1787233504_LHS.subject_id = og_215_1787233504_RHS.subject_id)
) q01
WHERE (cohort_name_reference != cohort_name_comparator);

-- ---- statement 225 ----
SELECT * FROM og_216_1787233504 WHERE FALSE;

-- ---- statement 226 ----
CREATE TEMPORARY TABLE 
og_216_1787233504 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  cohort_name
FROM (
  SELECT
    q01.*,
    MIN(cohort_start_date) OVER (PARTITION BY subject_id, cohort_definition_id) AS col01
  FROM (
    SELECT study_cohorts.*, cohort_name
    FROM study_cohorts
    LEFT JOIN study_cohorts_set
      ON (study_cohorts.cohort_definition_id = study_cohorts_set.cohort_definition_id)
  ) q01
) q01
WHERE (cohort_start_date = col01);

-- ---- statement 227 ----
SELECT
  cohort_name_reference,
  subject_id,
  cohort_name_comparator,
  TRY_CAST(DATEDIFF('day', cohort_start_date, cohort_start_date_comparator) AS INTEGER) AS days_between_cohort_entries
FROM (
  SELECT
    og_216_1787233504_LHS.cohort_name AS cohort_name_reference,
    og_216_1787233504_LHS.cohort_start_date AS cohort_start_date,
    og_216_1787233504_LHS.cohort_end_date AS cohort_end_date,
    og_216_1787233504_LHS.subject_id AS subject_id,
    og_216_1787233504_RHS.cohort_name AS cohort_name_comparator,
    og_216_1787233504_RHS.cohort_start_date AS cohort_start_date_comparator,
    og_216_1787233504_RHS.cohort_end_date AS cohort_end_date_comparator
  FROM og_216_1787233504 og_216_1787233504_LHS
  INNER JOIN og_216_1787233504 og_216_1787233504_RHS
    ON (og_216_1787233504_LHS.subject_id = og_216_1787233504_RHS.subject_id)
) q01
WHERE (cohort_name_reference != cohort_name_comparator);

-- ---- statement 228 ----
CREATE TABLE main.og_217_1787233505 AS SELECT DISTINCT subject_id, cohort_start_date
FROM study_cohorts;

-- ---- statement 229 ----
SELECT * FROM og_217_1787233505 WHERE FALSE;

-- ---- statement 230 ----
SELECT *
FROM og_217_1787233505 q01
WHERE (0 = 1);

-- ---- statement 231 ----
CREATE TABLE main.fejys_temp_table AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', start_date, cohort_start_date) AS INTEGER) AS start_obs,
  TRY_CAST(DATEDIFF('day', cohort_start_date, end_date) AS INTEGER) AS end_obs
FROM (
  SELECT
    og_217_1787233505.*,
    observation_period_start_date AS start_date,
    observation_period_end_date AS end_date
  FROM og_217_1787233505
  INNER JOIN observation_period
    ON (og_217_1787233505.subject_id = observation_period.person_id)
) q01
WHERE (start_date <= cohort_start_date AND end_date >= cohort_start_date);

-- ---- statement 232 ----
SELECT * FROM fejys_temp_table WHERE FALSE;

-- ---- statement 233 ----
SELECT *
FROM fejys_temp_table q01
WHERE (0 = 1);

-- ---- statement 234 ----
DROP TABLE og_217_1787233505;

-- ---- statement 235 ----
CREATE TABLE main.og_217_1787233505 AS SELECT *
FROM fejys_temp_table;

-- ---- statement 236 ----
DROP TABLE fejys_temp_table;

-- ---- statement 237 ----
SELECT * FROM og_218_1787233505 WHERE FALSE;

-- ---- statement 238 ----
CREATE TEMPORARY TABLE 
og_218_1787233505 AS
SELECT study_cohorts.*, start_obs, end_obs
FROM study_cohorts
LEFT JOIN og_217_1787233505
  ON (
    study_cohorts.subject_id = og_217_1787233505.subject_id AND
    study_cohorts.cohort_start_date = og_217_1787233505.cohort_start_date
  );

-- ---- statement 239 ----
CREATE TABLE main.tmp_033_individuals AS SELECT
  q01.*,
  TRY_CAST(DATE_ADD(cohort_start_date, INTERVAL (start_obs) day) AS DATE) AS window_start,
  TRY_CAST(DATE_ADD(cohort_start_date, INTERVAL (end_obs) day) AS DATE) AS window_end
FROM (
  SELECT
    q01.*,
    ROW_NUMBER() OVER (ORDER BY subject_id, cohort_start_date) AS obs_id
  FROM (
    SELECT DISTINCT
      subject_id,
      cohort_start_date,
      -start_obs AS start_obs,
      end_obs
    FROM og_218_1787233505
  ) q01
) q01;

-- ---- statement 240 ----
SELECT * FROM tmp_033_individuals WHERE FALSE;

-- ---- statement 241 ----
SELECT *
FROM tmp_033_individuals q01
WHERE (0 = 1);

-- ---- statement 242 ----
CREATE TABLE main.tmp_033_table AS SELECT
  person_id AS subject_id,
  cohort_start_date,
  start_obs,
  end_obs,
  obs_id,
  TRY_CAST(DATEDIFF('day', cohort_start_date, condition_start_date) AS INTEGER) AS start_diff,
  TRY_CAST(DATEDIFF('day', cohort_start_date, condition_start_date) AS INTEGER) AS end_diff,
  condition_concept_id AS standard
FROM (
  SELECT
    person_id,
    condition_start_date,
    condition_concept_id,
    cohort_start_date,
    start_obs,
    end_obs,
    obs_id,
    window_start,
    window_end
  FROM condition_occurrence
  INNER JOIN tmp_033_individuals
    ON (condition_occurrence.person_id = tmp_033_individuals.subject_id)
) q01
WHERE (condition_start_date >= window_start AND condition_start_date <= window_end);

-- ---- statement 243 ----
SELECT * FROM tmp_033_table WHERE FALSE;

-- ---- statement 244 ----
SELECT *
FROM tmp_033_table q01
WHERE (0 = 1);

-- ---- statement 245 ----
CREATE TABLE main.tmp_033_table_window AS SELECT DISTINCT subject_id, cohort_start_date, obs_id, standard AS concept
FROM tmp_033_table
WHERE (start_diff <= -1.0);

-- ---- statement 246 ----
SELECT * FROM tmp_033_table_window WHERE FALSE;

-- ---- statement 247 ----
SELECT *
FROM tmp_033_table_window q01
WHERE (0 = 1);

-- ---- statement 248 ----
CREATE TABLE main.tmp_033_table_window_cohort AS SELECT obs_id, concept
FROM tmp_033_table_window
INNER JOIN (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE (cohort_definition_id = 1)
) RHS
  ON (
    tmp_033_table_window.subject_id = RHS.subject_id AND
    tmp_033_table_window.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 249 ----
SELECT * FROM tmp_033_table_window_cohort WHERE FALSE;

-- ---- statement 250 ----
SELECT *
FROM tmp_033_table_window_cohort q01
WHERE (0 = 1);

-- ---- statement 251 ----
SELECT concept, TRY_CAST(COUNT(*) AS DOUBLE) AS count
FROM tmp_033_table_window_cohort
GROUP BY concept;

-- ---- statement 252 ----
DROP TABLE tmp_033_table_window_cohort;

-- ---- statement 253 ----
CREATE TABLE main.tmp_033_table_window_cohort AS SELECT obs_id, concept
FROM tmp_033_table_window
INNER JOIN (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE (cohort_definition_id = 2)
) RHS
  ON (
    tmp_033_table_window.subject_id = RHS.subject_id AND
    tmp_033_table_window.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 254 ----
CREATE TABLE main.tmp_033_table_window_cohort AS SELECT obs_id, concept
FROM tmp_033_table_window
INNER JOIN (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE (cohort_definition_id = 3)
) RHS
  ON (
    tmp_033_table_window.subject_id = RHS.subject_id AND
    tmp_033_table_window.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 255 ----
CREATE TABLE main.tmp_033_table_window_cohort AS SELECT obs_id, concept
FROM tmp_033_table_window
INNER JOIN (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE (cohort_definition_id = 4)
) RHS
  ON (
    tmp_033_table_window.subject_id = RHS.subject_id AND
    tmp_033_table_window.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 256 ----
DROP TABLE tmp_033_table_window;

-- ---- statement 257 ----
CREATE TABLE main.tmp_033_table_window AS SELECT DISTINCT subject_id, cohort_start_date, obs_id, standard AS concept
FROM tmp_033_table
WHERE (start_diff >= 0.0 AND start_diff <= 0.0);

-- ---- statement 258 ----
CREATE TABLE main.tmp_033_table_window AS SELECT DISTINCT subject_id, cohort_start_date, obs_id, standard AS concept
FROM tmp_033_table
WHERE (start_diff >= 1.0);

-- ---- statement 259 ----
CREATE TABLE main.tmp_033_table_window AS SELECT DISTINCT subject_id, cohort_start_date, obs_id, 'denominator' AS concept
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    start_obs AS start_diff,
    end_obs AS end_diff,
    obs_id,
    window_start,
    window_end
  FROM tmp_033_individuals
) q01
WHERE (start_diff <= -1.0);

-- ---- statement 260 ----
CREATE TABLE main.tmp_033_table_window AS SELECT DISTINCT subject_id, cohort_start_date, obs_id, 'denominator' AS concept
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    start_obs AS start_diff,
    end_obs AS end_diff,
    obs_id,
    window_start,
    window_end
  FROM tmp_033_individuals
) q01
WHERE (end_diff >= 0.0 AND start_diff <= 0.0);

-- ---- statement 261 ----
CREATE TABLE main.tmp_033_table_window AS SELECT DISTINCT subject_id, cohort_start_date, obs_id, 'denominator' AS concept
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    start_obs AS start_diff,
    end_obs AS end_diff,
    obs_id,
    window_start,
    window_end
  FROM tmp_033_individuals
) q01
WHERE (end_diff >= 1.0);

-- ---- statement 262 ----
SELECT * FROM tmp_034_og_219_1787233506 WHERE FALSE;

-- ---- statement 263 ----
CREATE  TABLE tmp_034_og_219_1787233506 AS SELECT #1 FROM _duckdb_write_view_kseltbgfjb;

-- ---- statement 264 ----
SELECT *
FROM tmp_034_og_219_1787233506 q01
WHERE (0 = 1);

-- ---- statement 265 ----
SELECT concept.concept_id AS concept_id, concept_name
FROM concept
INNER JOIN tmp_034_og_219_1787233506
  ON (concept.concept_id = tmp_034_og_219_1787233506.concept_id);

-- ---- statement 266 ----
DROP TABLE tmp_034_og_219_1787233506;

-- ---- statement 267 ----
DROP TABLE tmp_033_individuals;

-- ---- statement 268 ----
DROP TABLE tmp_033_table;

-- ---- statement 269 ----
CREATE TABLE main.og_220_1787233507 AS SELECT DISTINCT subject_id, cohort_start_date
FROM study_cohorts;

-- ---- statement 270 ----
SELECT * FROM og_220_1787233507 WHERE FALSE;

-- ---- statement 271 ----
SELECT *
FROM og_220_1787233507 q01
WHERE (0 = 1);

-- ---- statement 272 ----
CREATE TABLE main.drxmc_temp_table AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', start_date, cohort_start_date) AS INTEGER) AS start_obs,
  TRY_CAST(DATEDIFF('day', cohort_start_date, end_date) AS INTEGER) AS end_obs
FROM (
  SELECT
    og_220_1787233507.*,
    observation_period_start_date AS start_date,
    observation_period_end_date AS end_date
  FROM og_220_1787233507
  INNER JOIN observation_period
    ON (og_220_1787233507.subject_id = observation_period.person_id)
) q01
WHERE (start_date <= cohort_start_date AND end_date >= cohort_start_date);

-- ---- statement 273 ----
SELECT * FROM drxmc_temp_table WHERE FALSE;

-- ---- statement 274 ----
SELECT *
FROM drxmc_temp_table q01
WHERE (0 = 1);

-- ---- statement 275 ----
DROP TABLE og_220_1787233507;

-- ---- statement 276 ----
CREATE TABLE main.og_220_1787233507 AS SELECT *
FROM drxmc_temp_table;

-- ---- statement 277 ----
DROP TABLE drxmc_temp_table;

-- ---- statement 278 ----
SELECT * FROM og_221_1787233507 WHERE FALSE;

-- ---- statement 279 ----
CREATE TEMPORARY TABLE 
og_221_1787233507 AS
SELECT study_cohorts.*, start_obs, end_obs
FROM study_cohorts
LEFT JOIN og_220_1787233507
  ON (
    study_cohorts.subject_id = og_220_1787233507.subject_id AND
    study_cohorts.cohort_start_date = og_220_1787233507.cohort_start_date
  );

-- ---- statement 280 ----
CREATE TABLE main.tmp_035_individuals AS SELECT
  q01.*,
  TRY_CAST(DATE_ADD(cohort_start_date, INTERVAL (start_obs) day) AS DATE) AS window_start,
  TRY_CAST(DATE_ADD(cohort_start_date, INTERVAL (end_obs) day) AS DATE) AS window_end
FROM (
  SELECT
    q01.*,
    ROW_NUMBER() OVER (ORDER BY subject_id, cohort_start_date) AS obs_id
  FROM (
    SELECT DISTINCT
      subject_id,
      cohort_start_date,
      -start_obs AS start_obs,
      end_obs
    FROM og_221_1787233507
  ) q01
) q01;

-- ---- statement 281 ----
SELECT * FROM tmp_035_individuals WHERE FALSE;

-- ---- statement 282 ----
SELECT *
FROM tmp_035_individuals q01
WHERE (0 = 1);

-- ---- statement 283 ----
CREATE TABLE main.tmp_035_table AS SELECT
  person_id AS subject_id,
  cohort_start_date,
  start_obs,
  end_obs,
  obs_id,
  TRY_CAST(DATEDIFF('day', cohort_start_date, drug_exposure_start_date) AS INTEGER) AS start_diff,
  TRY_CAST(DATEDIFF('day', cohort_start_date, coalesced_end) AS INTEGER) AS end_diff,
  drug_concept_id AS standard
FROM (
  SELECT
    q01.*,
    COALESCE(drug_exposure_end_date, drug_exposure_start_date) AS coalesced_end
  FROM (
    SELECT
      person_id,
      drug_exposure_start_date,
      drug_exposure_end_date,
      drug_concept_id,
      cohort_start_date,
      start_obs,
      end_obs,
      obs_id,
      window_start,
      window_end
    FROM drug_exposure
    INNER JOIN tmp_035_individuals
      ON (drug_exposure.person_id = tmp_035_individuals.subject_id)
  ) q01
) q01
WHERE (coalesced_end >= window_start AND drug_exposure_start_date <= window_end);

-- ---- statement 284 ----
SELECT * FROM tmp_035_table WHERE FALSE;

-- ---- statement 285 ----
SELECT *
FROM tmp_035_table q01
WHERE (0 = 1);

-- ---- statement 286 ----
CREATE TABLE main.tmp_035_table_window AS SELECT DISTINCT subject_id, cohort_start_date, obs_id, standard AS concept
FROM tmp_035_table
WHERE (start_diff <= -1.0);

-- ---- statement 287 ----
SELECT * FROM tmp_035_table_window WHERE FALSE;

-- ---- statement 288 ----
SELECT *
FROM tmp_035_table_window q01
WHERE (0 = 1);

-- ---- statement 289 ----
CREATE TABLE main.tmp_035_table_window_cohort AS SELECT obs_id, concept
FROM tmp_035_table_window
INNER JOIN (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE (cohort_definition_id = 1)
) RHS
  ON (
    tmp_035_table_window.subject_id = RHS.subject_id AND
    tmp_035_table_window.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 290 ----
SELECT * FROM tmp_035_table_window_cohort WHERE FALSE;

-- ---- statement 291 ----
SELECT *
FROM tmp_035_table_window_cohort q01
WHERE (0 = 1);

-- ---- statement 292 ----
SELECT concept, TRY_CAST(COUNT(*) AS DOUBLE) AS count
FROM tmp_035_table_window_cohort
GROUP BY concept;

-- ---- statement 293 ----
DROP TABLE tmp_035_table_window_cohort;

-- ---- statement 294 ----
CREATE TABLE main.tmp_035_table_window_cohort AS SELECT obs_id, concept
FROM tmp_035_table_window
INNER JOIN (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE (cohort_definition_id = 2)
) RHS
  ON (
    tmp_035_table_window.subject_id = RHS.subject_id AND
    tmp_035_table_window.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 295 ----
CREATE TABLE main.tmp_035_table_window_cohort AS SELECT obs_id, concept
FROM tmp_035_table_window
INNER JOIN (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE (cohort_definition_id = 3)
) RHS
  ON (
    tmp_035_table_window.subject_id = RHS.subject_id AND
    tmp_035_table_window.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 296 ----
CREATE TABLE main.tmp_035_table_window_cohort AS SELECT obs_id, concept
FROM tmp_035_table_window
INNER JOIN (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE (cohort_definition_id = 4)
) RHS
  ON (
    tmp_035_table_window.subject_id = RHS.subject_id AND
    tmp_035_table_window.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 297 ----
DROP TABLE tmp_035_table_window;

-- ---- statement 298 ----
CREATE TABLE main.tmp_035_table_window AS SELECT DISTINCT subject_id, cohort_start_date, obs_id, standard AS concept
FROM tmp_035_table
WHERE (end_diff >= 0.0 AND start_diff <= 0.0);

-- ---- statement 299 ----
CREATE TABLE main.tmp_035_table_window AS SELECT DISTINCT subject_id, cohort_start_date, obs_id, standard AS concept
FROM tmp_035_table
WHERE (end_diff >= 1.0);

-- ---- statement 300 ----
CREATE TABLE main.tmp_035_table_window AS SELECT DISTINCT subject_id, cohort_start_date, obs_id, 'denominator' AS concept
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    start_obs AS start_diff,
    end_obs AS end_diff,
    obs_id,
    window_start,
    window_end
  FROM tmp_035_individuals
) q01
WHERE (start_diff <= -1.0);

-- ---- statement 301 ----
CREATE TABLE main.tmp_035_table_window AS SELECT DISTINCT subject_id, cohort_start_date, obs_id, 'denominator' AS concept
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    start_obs AS start_diff,
    end_obs AS end_diff,
    obs_id,
    window_start,
    window_end
  FROM tmp_035_individuals
) q01
WHERE (end_diff >= 0.0 AND start_diff <= 0.0);

-- ---- statement 302 ----
CREATE TABLE main.tmp_035_table_window AS SELECT DISTINCT subject_id, cohort_start_date, obs_id, 'denominator' AS concept
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    start_obs AS start_diff,
    end_obs AS end_diff,
    obs_id,
    window_start,
    window_end
  FROM tmp_035_individuals
) q01
WHERE (end_diff >= 1.0);

-- ---- statement 303 ----
SELECT * FROM tmp_036_og_222_1787233508 WHERE FALSE;

-- ---- statement 304 ----
CREATE  TABLE tmp_036_og_222_1787233508 AS SELECT #1 FROM _duckdb_write_view_zsfonumjuk;

-- ---- statement 305 ----
SELECT *
FROM tmp_036_og_222_1787233508 q01
WHERE (0 = 1);

-- ---- statement 306 ----
SELECT concept.concept_id AS concept_id, concept_name
FROM concept
INNER JOIN tmp_036_og_222_1787233508
  ON (concept.concept_id = tmp_036_og_222_1787233508.concept_id);

-- ---- statement 307 ----
DROP TABLE tmp_036_og_222_1787233508;

-- ---- statement 308 ----
DROP TABLE tmp_035_individuals;

-- ---- statement 309 ----
DROP TABLE tmp_035_table;

-- ---- statement 310 ----
CREATE TABLE main.og_223_1787233508 AS SELECT DISTINCT subject_id, cohort_start_date
FROM study_cohorts;

-- ---- statement 311 ----
SELECT * FROM og_223_1787233508 WHERE FALSE;

-- ---- statement 312 ----
SELECT *
FROM og_223_1787233508 q01
WHERE (0 = 1);

-- ---- statement 313 ----
CREATE TABLE main.jxylg_temp_table AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', start_date, cohort_start_date) AS INTEGER) AS start_obs,
  TRY_CAST(DATEDIFF('day', cohort_start_date, end_date) AS INTEGER) AS end_obs
FROM (
  SELECT
    og_223_1787233508.*,
    observation_period_start_date AS start_date,
    observation_period_end_date AS end_date
  FROM og_223_1787233508
  INNER JOIN observation_period
    ON (og_223_1787233508.subject_id = observation_period.person_id)
) q01
WHERE (start_date <= cohort_start_date AND end_date >= cohort_start_date);

-- ---- statement 314 ----
SELECT * FROM jxylg_temp_table WHERE FALSE;

-- ---- statement 315 ----
SELECT *
FROM jxylg_temp_table q01
WHERE (0 = 1);

-- ---- statement 316 ----
DROP TABLE og_223_1787233508;

-- ---- statement 317 ----
CREATE TABLE main.og_223_1787233508 AS SELECT *
FROM jxylg_temp_table;

-- ---- statement 318 ----
DROP TABLE jxylg_temp_table;

-- ---- statement 319 ----
SELECT * FROM og_224_1787233508 WHERE FALSE;

-- ---- statement 320 ----
CREATE TEMPORARY TABLE 
og_224_1787233508 AS
SELECT study_cohorts.*, start_obs, end_obs
FROM study_cohorts
LEFT JOIN og_223_1787233508
  ON (
    study_cohorts.subject_id = og_223_1787233508.subject_id AND
    study_cohorts.cohort_start_date = og_223_1787233508.cohort_start_date
  );

-- ---- statement 321 ----
CREATE TABLE main.tmp_037_individuals AS SELECT
  q01.*,
  TRY_CAST(DATE_ADD(cohort_start_date, INTERVAL (start_obs) day) AS DATE) AS window_start,
  TRY_CAST(DATE_ADD(cohort_start_date, INTERVAL (end_obs) day) AS DATE) AS window_end
FROM (
  SELECT
    q01.*,
    ROW_NUMBER() OVER (ORDER BY subject_id, cohort_start_date) AS obs_id
  FROM (
    SELECT DISTINCT
      subject_id,
      cohort_start_date,
      -start_obs AS start_obs,
      end_obs
    FROM og_224_1787233508
  ) q01
) q01;

-- ---- statement 322 ----
SELECT * FROM tmp_037_individuals WHERE FALSE;

-- ---- statement 323 ----
SELECT *
FROM tmp_037_individuals q01
WHERE (0 = 1);

-- ---- statement 324 ----
CREATE TABLE main.tmp_037_table AS SELECT
  person_id AS subject_id,
  cohort_start_date,
  start_obs,
  end_obs,
  obs_id,
  TRY_CAST(DATEDIFF('day', cohort_start_date, measurement_date) AS INTEGER) AS start_diff,
  TRY_CAST(DATEDIFF('day', cohort_start_date, measurement_date) AS INTEGER) AS end_diff,
  measurement_concept_id AS standard,
  measurement_source_concept_id AS "source"
FROM (
  SELECT
    person_id,
    measurement_date,
    measurement_concept_id,
    measurement_source_concept_id,
    cohort_start_date,
    start_obs,
    end_obs,
    obs_id,
    window_start,
    window_end
  FROM measurement
  INNER JOIN tmp_037_individuals
    ON (measurement.person_id = tmp_037_individuals.subject_id)
) q01
WHERE (measurement_date >= window_start AND measurement_date <= window_end);

-- ---- statement 325 ----
SELECT * FROM tmp_037_table WHERE FALSE;

-- ---- statement 326 ----
SELECT *
FROM tmp_037_table q01
WHERE (0 = 1);

-- ---- statement 327 ----
CREATE TABLE main.tmp_037_table_window AS SELECT DISTINCT
  subject_id,
  cohort_start_date,
  obs_id,
  standard AS concept,
  "source"
FROM tmp_037_table
WHERE (start_diff <= -1.0);

-- ---- statement 328 ----
SELECT * FROM tmp_037_table_window WHERE FALSE;

-- ---- statement 329 ----
SELECT *
FROM tmp_037_table_window q01
WHERE (0 = 1);

-- ---- statement 330 ----
CREATE TABLE main.tmp_037_table_window_cohort AS SELECT obs_id, concept, "source"
FROM tmp_037_table_window
INNER JOIN (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE (cohort_definition_id = 1)
) RHS
  ON (
    tmp_037_table_window.subject_id = RHS.subject_id AND
    tmp_037_table_window.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 331 ----
SELECT * FROM tmp_037_table_window_cohort WHERE FALSE;

-- ---- statement 332 ----
SELECT *
FROM tmp_037_table_window_cohort q01
WHERE (0 = 1);

-- ---- statement 333 ----
SELECT concept, "source", TRY_CAST(COUNT(*) AS DOUBLE) AS count
FROM tmp_037_table_window_cohort
GROUP BY concept, "source";

-- ---- statement 334 ----
DROP TABLE tmp_037_table_window_cohort;

-- ---- statement 335 ----
CREATE TABLE main.tmp_037_table_window_cohort AS SELECT obs_id, concept, "source"
FROM tmp_037_table_window
INNER JOIN (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE (cohort_definition_id = 2)
) RHS
  ON (
    tmp_037_table_window.subject_id = RHS.subject_id AND
    tmp_037_table_window.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 336 ----
CREATE TABLE main.tmp_037_table_window_cohort AS SELECT obs_id, concept, "source"
FROM tmp_037_table_window
INNER JOIN (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE (cohort_definition_id = 3)
) RHS
  ON (
    tmp_037_table_window.subject_id = RHS.subject_id AND
    tmp_037_table_window.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 337 ----
CREATE TABLE main.tmp_037_table_window_cohort AS SELECT obs_id, concept, "source"
FROM tmp_037_table_window
INNER JOIN (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE (cohort_definition_id = 4)
) RHS
  ON (
    tmp_037_table_window.subject_id = RHS.subject_id AND
    tmp_037_table_window.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 338 ----
DROP TABLE tmp_037_table_window;

-- ---- statement 339 ----
CREATE TABLE main.tmp_037_table_window AS SELECT DISTINCT
  subject_id,
  cohort_start_date,
  obs_id,
  standard AS concept,
  "source"
FROM tmp_037_table
WHERE (start_diff >= 0.0 AND start_diff <= 0.0);

-- ---- statement 340 ----
CREATE TABLE main.tmp_037_table_window AS SELECT DISTINCT
  subject_id,
  cohort_start_date,
  obs_id,
  standard AS concept,
  "source"
FROM tmp_037_table
WHERE (start_diff >= 1.0);

-- ---- statement 341 ----
CREATE TABLE main.tmp_037_table_window AS SELECT DISTINCT subject_id, cohort_start_date, obs_id, 'denominator' AS concept
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    start_obs AS start_diff,
    end_obs AS end_diff,
    obs_id,
    window_start,
    window_end
  FROM tmp_037_individuals
) q01
WHERE (start_diff <= -1.0);

-- ---- statement 342 ----
CREATE TABLE main.tmp_037_table_window_cohort AS SELECT obs_id, concept
FROM tmp_037_table_window
INNER JOIN (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE (cohort_definition_id = 1)
) RHS
  ON (
    tmp_037_table_window.subject_id = RHS.subject_id AND
    tmp_037_table_window.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 343 ----
SELECT concept, TRY_CAST(COUNT(*) AS DOUBLE) AS count
FROM tmp_037_table_window_cohort
GROUP BY concept;

-- ---- statement 344 ----
CREATE TABLE main.tmp_037_table_window_cohort AS SELECT obs_id, concept
FROM tmp_037_table_window
INNER JOIN (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE (cohort_definition_id = 2)
) RHS
  ON (
    tmp_037_table_window.subject_id = RHS.subject_id AND
    tmp_037_table_window.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 345 ----
CREATE TABLE main.tmp_037_table_window_cohort AS SELECT obs_id, concept
FROM tmp_037_table_window
INNER JOIN (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE (cohort_definition_id = 3)
) RHS
  ON (
    tmp_037_table_window.subject_id = RHS.subject_id AND
    tmp_037_table_window.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 346 ----
CREATE TABLE main.tmp_037_table_window_cohort AS SELECT obs_id, concept
FROM tmp_037_table_window
INNER JOIN (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE (cohort_definition_id = 4)
) RHS
  ON (
    tmp_037_table_window.subject_id = RHS.subject_id AND
    tmp_037_table_window.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 347 ----
CREATE TABLE main.tmp_037_table_window AS SELECT DISTINCT subject_id, cohort_start_date, obs_id, 'denominator' AS concept
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    start_obs AS start_diff,
    end_obs AS end_diff,
    obs_id,
    window_start,
    window_end
  FROM tmp_037_individuals
) q01
WHERE (end_diff >= 0.0 AND start_diff <= 0.0);

-- ---- statement 348 ----
CREATE TABLE main.tmp_037_table_window AS SELECT DISTINCT subject_id, cohort_start_date, obs_id, 'denominator' AS concept
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    start_obs AS start_diff,
    end_obs AS end_diff,
    obs_id,
    window_start,
    window_end
  FROM tmp_037_individuals
) q01
WHERE (end_diff >= 1.0);

-- ---- statement 349 ----
SELECT * FROM tmp_038_og_225_1787233510 WHERE FALSE;

-- ---- statement 350 ----
CREATE  TABLE tmp_038_og_225_1787233510 AS SELECT #1 FROM _duckdb_write_view_gjwegomlbj;

-- ---- statement 351 ----
SELECT *
FROM tmp_038_og_225_1787233510 q01
WHERE (0 = 1);

-- ---- statement 352 ----
SELECT concept.concept_id AS concept_id, concept_name
FROM concept
INNER JOIN tmp_038_og_225_1787233510
  ON (concept.concept_id = tmp_038_og_225_1787233510.concept_id);

-- ---- statement 353 ----
DROP TABLE tmp_038_og_225_1787233510;

-- ---- statement 354 ----
DROP TABLE tmp_037_individuals;

-- ---- statement 355 ----
DROP TABLE tmp_037_table;
