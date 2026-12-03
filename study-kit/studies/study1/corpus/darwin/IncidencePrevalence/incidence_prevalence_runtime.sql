-- IncidencePrevalence runtime SQL (473 unique statements captured from a duckdb Eunomia CDM via capture_runtime_sql.R; duckdb dialect)

-- ---- statement 1 ----
SELECT
  TRY_CAST(MIN(observation_period_start_date) AS DATE) AS min_start,
  TRY_CAST(MAX(observation_period_end_date) AS DATE) AS max_end
FROM observation_period;

-- ---- statement 2 ----
SELECT COUNT(*) AS n
FROM (
  SELECT
    person.person_id AS person_id,
    gender_concept_id,
    year_of_birth,
    month_of_birth,
    day_of_birth,
    observation_period_id,
    observation_period_start_date,
    observation_period_end_date
  FROM person
  LEFT JOIN observation_period
    ON (person.person_id = observation_period.person_id)
) q01;

-- ---- statement 3 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT q01.*
  FROM (
    SELECT person.person_id AS person_id
    FROM person
    LEFT JOIN observation_period
      ON (person.person_id = observation_period.person_id)
  ) q01
) q01;

-- ---- statement 4 ----
SELECT COUNT(*) AS n
FROM (
  SELECT q01.*
  FROM (
    SELECT
      person.person_id AS person_id,
      gender_concept_id,
      year_of_birth,
      month_of_birth,
      day_of_birth,
      observation_period_id,
      observation_period_start_date,
      observation_period_end_date
    FROM person
    LEFT JOIN observation_period
      ON (person.person_id = observation_period.person_id)
  ) q01
  WHERE (NOT((year_of_birth IS NULL)))
) q01;

-- ---- statement 5 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM (
    SELECT
      person.person_id AS person_id,
      gender_concept_id,
      year_of_birth,
      month_of_birth,
      day_of_birth,
      observation_period_id,
      observation_period_start_date,
      observation_period_end_date
    FROM person
    LEFT JOIN observation_period
      ON (person.person_id = observation_period.person_id)
  ) q01
  WHERE (NOT((year_of_birth IS NULL)))
) q01;

-- ---- statement 6 ----
SELECT table_name FROM information_schema.tables WHERE table_schema = 'main';

-- ---- statement 7 ----
CREATE TABLE main.incprssjm1_gdc__i_1 AS SELECT q01.*
FROM (
  SELECT
    q01.*,
    CASE WHEN (gender_concept_id = '8507') THEN 'Male' WHEN NOT (gender_concept_id = '8507') THEN (CASE WHEN (gender_concept_id = '8532') THEN 'Female' WHEN NOT (gender_concept_id = '8532') THEN NULL END) END AS sex
  FROM (
    SELECT
      person.person_id AS person_id,
      gender_concept_id,
      year_of_birth,
      month_of_birth,
      day_of_birth,
      observation_period_id,
      observation_period_start_date,
      observation_period_end_date
    FROM person
    LEFT JOIN observation_period
      ON (person.person_id = observation_period.person_id)
  ) q01
  WHERE (NOT((year_of_birth IS NULL)))
) q01
WHERE (NOT((sex IS NULL)));

-- ---- statement 8 ----
SELECT * FROM incprssjm1_gdc__i_1 WHERE FALSE;

-- ---- statement 9 ----
SELECT *
FROM incprssjm1_gdc__i_1 q01
WHERE (0 = 1);

-- ---- statement 10 ----
SELECT COUNT(*) AS n
FROM incprssjm1_gdc__i_1;

-- ---- statement 11 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incprssjm1_gdc__i_1
) q01;

-- ---- statement 12 ----
CREATE TABLE main.incprssjm1_gdc__i_2 AS SELECT
  person_id,
  gender_concept_id,
  year_of_birth,
  month_of_birth,
  day_of_birth,
  observation_period_id,
  observation_period_start_date,
  observation_period_end_date,
  sex,
  dob,
  start_date,
  end_date
FROM (
  SELECT
    q01.*,
    (dob + 0*INTERVAL'1 year') AS lower_age_check,
    (dob + 151*INTERVAL'1 year') AS upper_age_check,
    TRY_CAST('1908-09-22' AS DATE) AS start_date,
    TRY_CAST('2019-07-03' AS DATE) AS end_date
  FROM (
    SELECT incprssjm1_gdc__i_1.*, dob
    FROM incprssjm1_gdc__i_1
    LEFT JOIN (
      SELECT
        person_id,
        CASE WHEN ((year_of_birth IS NULL)) THEN (TRY_CAST(NULL AS DATE)) WHEN NOT ((year_of_birth IS NULL)) THEN (TRY_CAST(CONCAT_WS('', TRY_CAST(TRY_CAST(year_of_birth AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((month_of_birth IS NULL)) THEN 1 WHEN NOT ((month_of_birth IS NULL)) THEN month_of_birth END AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((day_of_birth IS NULL)) THEN 1 WHEN NOT ((day_of_birth IS NULL)) THEN day_of_birth END AS INTEGER) AS TEXT)) AS DATE)) END AS dob
      FROM person
    ) RHS
      ON (incprssjm1_gdc__i_1.person_id = RHS.person_id)
  ) q01
) q01
WHERE (upper_age_check >= start_date) AND (lower_age_check <= end_date);

-- ---- statement 13 ----
SELECT * FROM incprssjm1_gdc__i_2 WHERE FALSE;

-- ---- statement 14 ----
SELECT *
FROM incprssjm1_gdc__i_2 q01
WHERE (0 = 1);

-- ---- statement 15 ----
SELECT COUNT(*) AS n
FROM incprssjm1_gdc__i_2;

-- ---- statement 16 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incprssjm1_gdc__i_2
) q01;

-- ---- statement 17 ----
CREATE TABLE main.incprssjm1_gdc__i_3 AS SELECT incprssjm1_gdc__i_2.*
FROM incprssjm1_gdc__i_2
WHERE (observation_period_start_date <= end_date AND observation_period_end_date >= start_date);

-- ---- statement 18 ----
SELECT * FROM incprssjm1_gdc__i_3 WHERE FALSE;

-- ---- statement 19 ----
SELECT *
FROM incprssjm1_gdc__i_3 q01
WHERE (0 = 1);

-- ---- statement 20 ----
SELECT COUNT(*) AS n
FROM incprssjm1_gdc__i_3;

-- ---- statement 21 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incprssjm1_gdc__i_3
) q01;

-- ---- statement 22 ----
CREATE TABLE main.incprssjm1_gdc__i_4 AS SELECT
  q01.*,
  TRY_CAST(DATE_ADD(date_max_age_65, INTERVAL (-1) day) AS DATE) AS date_max_age_64,
  TRY_CAST(DATE_ADD(date_max_age_151, INTERVAL (-1) day) AS DATE) AS date_max_age_150
FROM (
  SELECT
    incprssjm1_gdc__i_3.*,
    TRY_CAST(DATE_ADD(dob, INTERVAL (0) year) AS DATE) AS date_min_age_0,
    TRY_CAST(DATE_ADD(dob, INTERVAL (65) year) AS DATE) AS date_min_age_65,
    TRY_CAST(DATE_ADD(dob, INTERVAL (65) year) AS DATE) AS date_max_age_65,
    TRY_CAST(DATE_ADD(dob, INTERVAL (151) year) AS DATE) AS date_max_age_151,
    TRY_CAST(DATE_ADD(observation_period_start_date, INTERVAL (180) day) AS DATE) AS date_with_prior_history_180
  FROM incprssjm1_gdc__i_3
) q01;

-- ---- statement 23 ----
SELECT * FROM incprssjm1_gdc__i_4 WHERE FALSE;

-- ---- statement 24 ----
SELECT *
FROM incprssjm1_gdc__i_4 q01
WHERE (0 = 1);

-- ---- statement 25 ----
SELECT COUNT(*) AS n
FROM (
  SELECT incprssjm1_gdc__i_4.*
  FROM incprssjm1_gdc__i_4
  WHERE (date_min_age_0 <= end_date AND date_max_age_150 >= start_date)
) q01;

-- ---- statement 26 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incprssjm1_gdc__i_4
  WHERE (date_min_age_0 <= end_date AND date_max_age_150 >= start_date)
) q01;

-- ---- statement 27 ----
CREATE TABLE main.incprssjm1_gdc__i_5 AS SELECT incprssjm1_gdc__i_4.*
FROM incprssjm1_gdc__i_4
WHERE
  (date_min_age_0 <= end_date AND date_max_age_150 >= start_date) AND
  (date_with_prior_history_180 <= end_date) AND
  (date_with_prior_history_180 <= observation_period_end_date);

-- ---- statement 28 ----
SELECT * FROM incprssjm1_gdc__i_5 WHERE FALSE;

-- ---- statement 29 ----
SELECT *
FROM incprssjm1_gdc__i_5 q01
WHERE (0 = 1);

-- ---- statement 30 ----
SELECT COUNT(*) AS n
FROM incprssjm1_gdc__i_5;

-- ---- statement 31 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incprssjm1_gdc__i_5
) q01;

-- ---- statement 32 ----
CREATE TABLE main.incprssjm1_gdc__i_6 AS SELECT
  q01.*,
  CASE WHEN (last_of_min_age_0_prior_history_180 < start_date) THEN start_date WHEN NOT (last_of_min_age_0_prior_history_180 < start_date) THEN last_of_min_age_0_prior_history_180 END AS date_min_age_0_prior_history_180,
  CASE WHEN (last_of_min_age_65_prior_history_180 < start_date) THEN start_date WHEN NOT (last_of_min_age_65_prior_history_180 < start_date) THEN last_of_min_age_65_prior_history_180 END AS date_min_age_65_prior_history_180
FROM (
  SELECT
    incprssjm1_gdc__i_5.*,
    TRY_CAST(CASE WHEN (date_min_age_0 < date_with_prior_history_180) THEN date_with_prior_history_180 WHEN NOT (date_min_age_0 < date_with_prior_history_180) THEN date_min_age_0 END AS DATE) AS last_of_min_age_0_prior_history_180,
    TRY_CAST(CASE WHEN (date_min_age_65 < date_with_prior_history_180) THEN date_with_prior_history_180 WHEN NOT (date_min_age_65 < date_with_prior_history_180) THEN date_min_age_65 END AS DATE) AS last_of_min_age_65_prior_history_180
  FROM incprssjm1_gdc__i_5
) q01;

-- ---- statement 33 ----
SELECT * FROM incprssjm1_gdc__i_6 WHERE FALSE;

-- ---- statement 34 ----
SELECT *
FROM incprssjm1_gdc__i_6 q01
WHERE (0 = 1);

-- ---- statement 35 ----
CREATE TABLE main.incprssjm1_gdc_cohorts AS SELECT
  person_id,
  gender_concept_id,
  year_of_birth,
  month_of_birth,
  day_of_birth,
  observation_period_id,
  observation_period_start_date,
  observation_period_end_date,
  sex,
  dob,
  start_date,
  end_date,
  date_min_age_0,
  date_min_age_65,
  date_max_age_65,
  date_max_age_151,
  date_with_prior_history_180,
  CASE WHEN (first_of_max_age_64_obs_period < end_date) THEN first_of_max_age_64_obs_period WHEN NOT (first_of_max_age_64_obs_period < end_date) THEN end_date END AS date_max_age_64,
  CASE WHEN (first_of_max_age_150_obs_period < end_date) THEN first_of_max_age_150_obs_period WHEN NOT (first_of_max_age_150_obs_period < end_date) THEN end_date END AS date_max_age_150,
  last_of_min_age_0_prior_history_180,
  last_of_min_age_65_prior_history_180,
  date_min_age_0_prior_history_180,
  date_min_age_65_prior_history_180,
  first_of_max_age_64_obs_period,
  first_of_max_age_150_obs_period
FROM (
  SELECT
    incprssjm1_gdc__i_6.*,
    CASE WHEN (date_max_age_64 < observation_period_end_date) THEN date_max_age_64 WHEN NOT (date_max_age_64 < observation_period_end_date) THEN observation_period_end_date END AS first_of_max_age_64_obs_period,
    CASE WHEN (date_max_age_150 < observation_period_end_date) THEN date_max_age_150 WHEN NOT (date_max_age_150 < observation_period_end_date) THEN observation_period_end_date END AS first_of_max_age_150_obs_period
  FROM incprssjm1_gdc__i_6
) q01;

-- ---- statement 36 ----
SELECT * FROM incprssjm1_gdc_cohorts WHERE FALSE;

-- ---- statement 37 ----
SELECT *
FROM incprssjm1_gdc_cohorts q01
WHERE (0 = 1);

-- ---- statement 38 ----
CREATE TABLE main.incprssjm1_gdc_ AS SELECT *
FROM incprssjm1_gdc_cohorts;

-- ---- statement 39 ----
SELECT * FROM incprssjm1_gdc_ WHERE FALSE;

-- ---- statement 40 ----
SELECT *
FROM incprssjm1_gdc_ q01
WHERE (0 = 1);

-- ---- statement 41 ----
DROP TABLE incprssjm1_gdc__i_1;

-- ---- statement 42 ----
DROP TABLE incprssjm1_gdc__i_2;

-- ---- statement 43 ----
DROP TABLE incprssjm1_gdc__i_3;

-- ---- statement 44 ----
DROP TABLE incprssjm1_gdc__i_4;

-- ---- statement 45 ----
DROP TABLE incprssjm1_gdc__i_5;

-- ---- statement 46 ----
DROP TABLE incprssjm1_gdc__i_6;

-- ---- statement 47 ----
SELECT COUNT(*) AS n
FROM incprssjm1_gdc_;

-- ---- statement 48 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incprssjm1_gdc_
  WHERE (sex = 'Female')
) q01;

-- ---- statement 49 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incprssjm1_gdc_
  WHERE (sex = 'Male')
) q01;

-- ---- statement 50 ----
SELECT COUNT(*) AS n
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_0_prior_history_180 AS cohort_start_date,
        date_max_age_64 AS cohort_end_date
      FROM incprssjm1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 51 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT subject_id
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_0_prior_history_180 AS cohort_start_date,
        date_max_age_64 AS cohort_end_date
      FROM incprssjm1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 52 ----
SELECT
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_0_prior_history_180 AS cohort_start_date,
        date_max_age_64 AS cohort_end_date
      FROM incprssjm1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 53 ----
SELECT COUNT(*) AS n
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_65_prior_history_180 AS cohort_start_date,
        date_max_age_150 AS cohort_end_date
      FROM incprssjm1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 54 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT subject_id
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_65_prior_history_180 AS cohort_start_date,
        date_max_age_150 AS cohort_end_date
      FROM incprssjm1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 55 ----
SELECT
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_65_prior_history_180 AS cohort_start_date,
        date_max_age_150 AS cohort_end_date
      FROM incprssjm1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 56 ----
CREATE TABLE main.denominator AS SELECT 1 AS cohort_definition_id, q01.*
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM (
    SELECT
      person_id AS subject_id,
      date_min_age_0_prior_history_180 AS cohort_start_date,
      date_max_age_64 AS cohort_end_date
    FROM incprssjm1_gdc_
  ) q01
) q01
WHERE (cohort_start_date <= cohort_end_date)

UNION ALL

SELECT 2 AS cohort_definition_id, q01.*
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM (
    SELECT
      person_id AS subject_id,
      date_min_age_65_prior_history_180 AS cohort_start_date,
      date_max_age_150 AS cohort_end_date
    FROM incprssjm1_gdc_
  ) q01
) q01
WHERE (cohort_start_date <= cohort_end_date);

-- ---- statement 57 ----
SELECT * FROM denominator WHERE FALSE;

-- ---- statement 58 ----
SELECT *
FROM denominator q01
WHERE (0 = 1);

-- ---- statement 59 ----
DROP TABLE incprssjm1_gdc_;

-- ---- statement 60 ----
DROP TABLE incprssjm1_gdc_cohorts;

-- ---- statement 61 ----
SELECT * FROM denominator_set WHERE FALSE;

-- ---- statement 62 ----
CREATE  TABLE denominator_set AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9,#10,#11 FROM _duckdb_write_view_sfaslrmauq;

-- ---- statement 63 ----
SELECT *
FROM denominator_set q02
WHERE (0 = 1);

-- ---- statement 64 ----
SELECT * FROM denominator_attrition WHERE FALSE;

-- ---- statement 65 ----
CREATE  TABLE denominator_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_lreutogbeb;

-- ---- statement 66 ----
SELECT *
FROM denominator_attrition q03
WHERE (0 = 1);

-- ---- statement 67 ----
SELECT * FROM denominator_codelist WHERE FALSE;

-- ---- statement 68 ----
CREATE  TABLE denominator_codelist AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_znipkeuikl;

-- ---- statement 69 ----
SELECT *
FROM denominator_codelist q04
WHERE (0 = 1);

-- ---- statement 70 ----
SELECT denominator.*
FROM denominator
LIMIT 1;

-- ---- statement 71 ----
SELECT *
FROM denominator_set;

-- ---- statement 72 ----
SELECT *
FROM denominator_attrition;

-- ---- statement 73 ----
SELECT *
FROM denominator_codelist;

-- ---- statement 74 ----
SELECT codelist_type
FROM denominator_codelist;

-- ---- statement 75 ----
SELECT DISTINCT cohort_definition_id
FROM denominator;

-- ---- statement 76 ----
SELECT DISTINCT cohort_definition_id
FROM denominator_set;

-- ---- statement 77 ----
SELECT DISTINCT cohort_definition_id
FROM denominator_attrition;

-- ---- statement 78 ----
SELECT DISTINCT cohort_definition_id
FROM denominator_codelist;

-- ---- statement 79 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN (cohort_end_date < cohort_start_date) THEN 1 WHEN NOT (cohort_end_date < cohort_start_date) THEN 0 END AS end_before_start
  FROM denominator
) q01
WHERE (end_before_start = 1);

-- ---- statement 80 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN (cohort_end_date >= next_cohort_start_date) THEN 1 WHEN NOT (cohort_end_date >= next_cohort_start_date) THEN 0 END AS overlap
  FROM (
    SELECT
      denominator.*,
      LEAD(cohort_start_date, 1, NULL) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date) AS next_cohort_start_date
    FROM denominator
  ) q01
) q01
WHERE (overlap = 1);

-- ---- statement 81 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN ((cohort_definition_id IS NULL) OR (subject_id IS NULL) OR (cohort_start_date IS NULL) OR (cohort_end_date IS NULL)) THEN 1 WHEN NOT ((cohort_definition_id IS NULL) OR (subject_id IS NULL) OR (cohort_start_date IS NULL) OR (cohort_end_date IS NULL)) THEN 0 END AS missing
  FROM denominator
) q01
WHERE (missing = 1);

-- ---- statement 82 ----
SELECT COUNT(*) AS n
FROM (
  SELECT denominator.*
  FROM denominator
  WHERE NOT EXISTS (
    SELECT 1 FROM (
    SELECT
      denominator.*,
      observation_period_start_date,
      observation_period_end_date
    FROM denominator
    INNER JOIN observation_period
      ON (denominator.subject_id = observation_period.person_id)
) RHS
    WHERE
      (denominator.cohort_definition_id = RHS.cohort_definition_id) AND
      (denominator.subject_id = RHS.subject_id) AND
      (denominator.cohort_start_date = RHS.cohort_start_date) AND
      (denominator.cohort_end_date = RHS.cohort_end_date) AND
      (RHS.cohort_start_date >= RHS.observation_period_start_date AND RHS.cohort_start_date <= RHS.observation_period_end_date AND RHS.cohort_end_date >= RHS.observation_period_start_date AND RHS.cohort_end_date <= RHS.observation_period_end_date)
  )
) q01;

-- ---- statement 83 ----
SELECT *
FROM study_cohorts_set;

-- ---- statement 84 ----
SELECT COUNT(*) AS n
FROM (
  SELECT denominator.*
  FROM denominator
  WHERE (cohort_definition_id IN (1, 2))
  LIMIT 1
) q01;

-- ---- statement 85 ----
CREATE TABLE main.mhijr_inc_inc_1 AS SELECT LHS.*, cohort_start_date, cohort_end_date
FROM (
  SELECT
    cohort_definition_id AS outcome_cohort_id,
    subject_id,
    cohort_start_date AS outcome_start_date,
    cohort_end_date AS outcome_end_date
  FROM study_cohorts
  WHERE (cohort_definition_id IN (1))
) LHS
INNER JOIN (
  SELECT DISTINCT subject_id, cohort_start_date, cohort_end_date
  FROM denominator
  WHERE (cohort_definition_id IN (1, 2))
) RHS
  ON (LHS.subject_id = RHS.subject_id);

-- ---- statement 86 ----
SELECT * FROM mhijr_inc_inc_1 WHERE FALSE;

-- ---- statement 87 ----
SELECT *
FROM mhijr_inc_inc_1 q01
WHERE (0 = 1);

-- ---- statement 88 ----
CREATE TABLE main.mhijr_inc_inc_2 AS SELECT mhijr_inc_inc_1.*
FROM mhijr_inc_inc_1
WHERE (outcome_start_date < cohort_start_date);

-- ---- statement 89 ----
SELECT * FROM mhijr_inc_inc_2 WHERE FALSE;

-- ---- statement 90 ----
SELECT *
FROM mhijr_inc_inc_2 q01
WHERE (0 = 1);

-- ---- statement 91 ----
SELECT mhijr_inc_inc_2.*
FROM mhijr_inc_inc_2
LIMIT 1;

-- ---- statement 92 ----
CREATE TABLE main.nuwrh_temp_table AS SELECT
  outcome_cohort_id,
  subject_id,
  outcome_start_date,
  outcome_end_date,
  cohort_start_date,
  cohort_end_date
FROM (
  SELECT
    mhijr_inc_inc_2.*,
    MAX(outcome_start_date) OVER (PARTITION BY subject_id, cohort_start_date, outcome_cohort_id) AS col01
  FROM mhijr_inc_inc_2
) q01
WHERE (outcome_start_date = col01);

-- ---- statement 93 ----
SELECT * FROM nuwrh_temp_table WHERE FALSE;

-- ---- statement 94 ----
SELECT *
FROM nuwrh_temp_table q01
WHERE (0 = 1);

-- ---- statement 95 ----
DROP TABLE mhijr_inc_inc_2;

-- ---- statement 96 ----
CREATE TABLE main.mhijr_inc_inc_2 AS SELECT *
FROM nuwrh_temp_table;

-- ---- statement 97 ----
DROP TABLE nuwrh_temp_table;

-- ---- statement 98 ----
CREATE TABLE main.riqbc_temp_table AS SELECT *
FROM mhijr_inc_inc_2

UNION ALL

SELECT mhijr_inc_inc_1.*
FROM mhijr_inc_inc_1
WHERE
  (outcome_start_date >= cohort_start_date) AND
  (outcome_start_date <= cohort_end_date);

-- ---- statement 99 ----
SELECT * FROM riqbc_temp_table WHERE FALSE;

-- ---- statement 100 ----
SELECT *
FROM riqbc_temp_table q01
WHERE (0 = 1);

-- ---- statement 101 ----
CREATE TABLE main.mhijr_inc_inc_2 AS SELECT *
FROM riqbc_temp_table;

-- ---- statement 102 ----
DROP TABLE riqbc_temp_table;

-- ---- statement 103 ----
CREATE TABLE main.mhijr_inc_inc_3 AS SELECT
  mhijr_inc_inc_2.*,
  ROW_NUMBER() OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, outcome_cohort_id ORDER BY outcome_start_date) AS "index"
FROM mhijr_inc_inc_2;

-- ---- statement 104 ----
SELECT * FROM mhijr_inc_inc_3 WHERE FALSE;

-- ---- statement 105 ----
SELECT *
FROM mhijr_inc_inc_3 q01
WHERE (0 = 1);

-- ---- statement 106 ----
CREATE TABLE main.mhijr_inc_inc_4 AS SELECT
  COALESCE(mhijr_inc_inc_3.outcome_cohort_id, RHS.outcome_cohort_id) AS outcome_cohort_id,
  COALESCE(mhijr_inc_inc_3.subject_id, RHS.subject_id) AS subject_id,
  outcome_start_date,
  COALESCE(mhijr_inc_inc_3.cohort_start_date, RHS.cohort_start_date) AS cohort_start_date,
  COALESCE(mhijr_inc_inc_3.cohort_end_date, RHS.cohort_end_date) AS cohort_end_date,
  outcome_prev_end_date
FROM mhijr_inc_inc_3
FULL JOIN (
  SELECT
    outcome_cohort_id,
    subject_id,
    outcome_end_date AS outcome_prev_end_date,
    cohort_start_date,
    cohort_end_date,
    "index" + 1.0 AS "index"
  FROM mhijr_inc_inc_3
) RHS
  ON (
    mhijr_inc_inc_3.subject_id = RHS.subject_id AND
    mhijr_inc_inc_3.cohort_start_date = RHS.cohort_start_date AND
    mhijr_inc_inc_3.cohort_end_date = RHS.cohort_end_date AND
    mhijr_inc_inc_3.outcome_cohort_id = RHS.outcome_cohort_id AND
    mhijr_inc_inc_3."index" = RHS."index"
  );

-- ---- statement 107 ----
SELECT * FROM mhijr_inc_inc_4 WHERE FALSE;

-- ---- statement 108 ----
SELECT *
FROM mhijr_inc_inc_4 q01
WHERE (0 = 1);

-- ---- statement 109 ----
CREATE TABLE main.mhijr_inc_inc_5a AS SELECT subject_id, cohort_start_date, cohort_end_date
FROM denominator
WHERE (cohort_definition_id = 1);

-- ---- statement 110 ----
SELECT * FROM mhijr_inc_inc_5a WHERE FALSE;

-- ---- statement 111 ----
SELECT *
FROM mhijr_inc_inc_5a q01
WHERE (0 = 1);

-- ---- statement 112 ----
SELECT COUNT(*) AS n
FROM mhijr_inc_inc_5a;

-- ---- statement 113 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT subject_id
  FROM mhijr_inc_inc_5a
) q01;

-- ---- statement 114 ----
CREATE TABLE main.mhijr_inc_inc_5b AS SELECT mhijr_inc_inc_5a.*, outcome_start_date, outcome_prev_end_date
FROM mhijr_inc_inc_5a
LEFT JOIN (
  SELECT
    subject_id,
    outcome_start_date,
    cohort_start_date,
    cohort_end_date,
    outcome_prev_end_date
  FROM mhijr_inc_inc_4
  WHERE (outcome_cohort_id = 1)
) RHS
  ON (
    mhijr_inc_inc_5a.subject_id = RHS.subject_id AND
    mhijr_inc_inc_5a.cohort_start_date = RHS.cohort_start_date AND
    mhijr_inc_inc_5a.cohort_end_date = RHS.cohort_end_date
  );

-- ---- statement 115 ----
SELECT * FROM mhijr_inc_inc_5b WHERE FALSE;

-- ---- statement 116 ----
SELECT *
FROM mhijr_inc_inc_5b q01
WHERE (0 = 1);

-- ---- statement 117 ----
SELECT COUNT(*) AS n
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    COALESCE(outcome_start_date, cohort_end_date) AS cohort_end_date,
    outcome_start_date,
    outcome_prev_end_date
  FROM mhijr_inc_inc_5b
  WHERE (NOT((outcome_start_date IS NULL)) OR NOT((outcome_prev_end_date IS NULL)))
  LIMIT 10
) q01;

-- ---- statement 118 ----
SELECT mhijr_inc_inc_5b.*
FROM mhijr_inc_inc_5b
WHERE ((outcome_start_date IS NULL) AND (outcome_prev_end_date IS NULL))

UNION ALL

SELECT
  subject_id,
  cohort_start_date,
  CASE WHEN (NOT((outcome_start_date IS NULL))) THEN outcome_start_date WHEN NOT (NOT((outcome_start_date IS NULL))) THEN cohort_end_date END AS cohort_end_date,
  outcome_start_date,
  outcome_prev_end_date
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    COALESCE(outcome_start_date, cohort_end_date) AS cohort_end_date,
    outcome_start_date,
    outcome_prev_end_date
  FROM mhijr_inc_inc_5b
  WHERE (NOT((outcome_start_date IS NULL)) OR NOT((outcome_prev_end_date IS NULL)))
) q01
WHERE ((outcome_prev_end_date IS NULL) AND cohort_start_date <= cohort_end_date);

-- ---- statement 119 ----
DROP TABLE mhijr_inc_inc_5a;

-- ---- statement 120 ----
CREATE TABLE main.mhijr_inc_inc_5a AS SELECT subject_id, cohort_start_date, cohort_end_date
FROM denominator
WHERE (cohort_definition_id = 2);

-- ---- statement 121 ----
DROP TABLE mhijr_inc_inc_5b;

-- ---- statement 122 ----
DROP TABLE mhijr_inc_inc_1;

-- ---- statement 123 ----
DROP TABLE mhijr_inc_inc_3;

-- ---- statement 124 ----
DROP TABLE mhijr_inc_inc_4;

-- ---- statement 125 ----
SELECT LHS.*, outcome_start_date, outcome_end_date
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM denominator
  WHERE (cohort_definition_id = 1)
) LHS
LEFT JOIN (
  SELECT
    subject_id,
    cohort_start_date AS outcome_start_date,
    cohort_end_date AS outcome_end_date
  FROM study_cohorts
  WHERE (cohort_definition_id = 1)
) RHS
  ON (LHS.subject_id = RHS.subject_id);

-- ---- statement 126 ----
SELECT LHS.*, outcome_start_date, outcome_end_date
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM denominator
  WHERE (cohort_definition_id = 2)
) LHS
LEFT JOIN (
  SELECT
    subject_id,
    cohort_start_date AS outcome_start_date,
    cohort_end_date AS outcome_end_date
  FROM study_cohorts
  WHERE (cohort_definition_id = 1)
) RHS
  ON (LHS.subject_id = RHS.subject_id);

-- ---- statement 127 ----
CREATE TABLE main.incprueqb1_gdc__i_1 AS SELECT q01.*
FROM (
  SELECT
    q01.*,
    CASE WHEN (gender_concept_id = '8507') THEN 'Male' WHEN NOT (gender_concept_id = '8507') THEN (CASE WHEN (gender_concept_id = '8532') THEN 'Female' WHEN NOT (gender_concept_id = '8532') THEN NULL END) END AS sex
  FROM (
    SELECT
      person.person_id AS person_id,
      gender_concept_id,
      year_of_birth,
      month_of_birth,
      day_of_birth,
      observation_period_id,
      observation_period_start_date,
      observation_period_end_date
    FROM person
    LEFT JOIN observation_period
      ON (person.person_id = observation_period.person_id)
  ) q01
  WHERE (NOT((year_of_birth IS NULL)))
) q01
WHERE (NOT((sex IS NULL)));

-- ---- statement 128 ----
SELECT * FROM incprueqb1_gdc__i_1 WHERE FALSE;

-- ---- statement 129 ----
SELECT *
FROM incprueqb1_gdc__i_1 q01
WHERE (0 = 1);

-- ---- statement 130 ----
SELECT COUNT(*) AS n
FROM incprueqb1_gdc__i_1;

-- ---- statement 131 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incprueqb1_gdc__i_1
) q01;

-- ---- statement 132 ----
CREATE TABLE main.incprueqb1_gdc__i_2 AS SELECT
  person_id,
  gender_concept_id,
  year_of_birth,
  month_of_birth,
  day_of_birth,
  observation_period_id,
  observation_period_start_date,
  observation_period_end_date,
  sex,
  dob,
  start_date,
  end_date
FROM (
  SELECT
    q01.*,
    (dob + 0*INTERVAL'1 year') AS lower_age_check,
    (dob + 151*INTERVAL'1 year') AS upper_age_check,
    TRY_CAST('1908-09-22' AS DATE) AS start_date,
    TRY_CAST('2019-07-03' AS DATE) AS end_date
  FROM (
    SELECT incprueqb1_gdc__i_1.*, dob
    FROM incprueqb1_gdc__i_1
    LEFT JOIN (
      SELECT
        person_id,
        CASE WHEN ((year_of_birth IS NULL)) THEN (TRY_CAST(NULL AS DATE)) WHEN NOT ((year_of_birth IS NULL)) THEN (TRY_CAST(CONCAT_WS('', TRY_CAST(TRY_CAST(year_of_birth AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((month_of_birth IS NULL)) THEN 1 WHEN NOT ((month_of_birth IS NULL)) THEN month_of_birth END AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((day_of_birth IS NULL)) THEN 1 WHEN NOT ((day_of_birth IS NULL)) THEN day_of_birth END AS INTEGER) AS TEXT)) AS DATE)) END AS dob
      FROM person
    ) RHS
      ON (incprueqb1_gdc__i_1.person_id = RHS.person_id)
  ) q01
) q01
WHERE (upper_age_check >= start_date) AND (lower_age_check <= end_date);

-- ---- statement 133 ----
SELECT * FROM incprueqb1_gdc__i_2 WHERE FALSE;

-- ---- statement 134 ----
SELECT *
FROM incprueqb1_gdc__i_2 q01
WHERE (0 = 1);

-- ---- statement 135 ----
SELECT COUNT(*) AS n
FROM incprueqb1_gdc__i_2;

-- ---- statement 136 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incprueqb1_gdc__i_2
) q01;

-- ---- statement 137 ----
CREATE TABLE main.incprueqb1_gdc__i_3 AS SELECT incprueqb1_gdc__i_2.*
FROM incprueqb1_gdc__i_2
WHERE (observation_period_start_date <= end_date AND observation_period_end_date >= start_date);

-- ---- statement 138 ----
SELECT * FROM incprueqb1_gdc__i_3 WHERE FALSE;

-- ---- statement 139 ----
SELECT *
FROM incprueqb1_gdc__i_3 q01
WHERE (0 = 1);

-- ---- statement 140 ----
SELECT COUNT(*) AS n
FROM incprueqb1_gdc__i_3;

-- ---- statement 141 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incprueqb1_gdc__i_3
) q01;

-- ---- statement 142 ----
CREATE TABLE main.incprueqb1_gdc__i_4 AS SELECT
  q01.*,
  TRY_CAST(DATE_ADD(date_max_age_65, INTERVAL (-1) day) AS DATE) AS date_max_age_64,
  TRY_CAST(DATE_ADD(date_max_age_151, INTERVAL (-1) day) AS DATE) AS date_max_age_150
FROM (
  SELECT
    incprueqb1_gdc__i_3.*,
    TRY_CAST(DATE_ADD(dob, INTERVAL (0) year) AS DATE) AS date_min_age_0,
    TRY_CAST(DATE_ADD(dob, INTERVAL (65) year) AS DATE) AS date_min_age_65,
    TRY_CAST(DATE_ADD(dob, INTERVAL (65) year) AS DATE) AS date_max_age_65,
    TRY_CAST(DATE_ADD(dob, INTERVAL (151) year) AS DATE) AS date_max_age_151,
    TRY_CAST(DATE_ADD(observation_period_start_date, INTERVAL (180) day) AS DATE) AS date_with_prior_history_180
  FROM incprueqb1_gdc__i_3
) q01;

-- ---- statement 143 ----
SELECT * FROM incprueqb1_gdc__i_4 WHERE FALSE;

-- ---- statement 144 ----
SELECT *
FROM incprueqb1_gdc__i_4 q01
WHERE (0 = 1);

-- ---- statement 145 ----
SELECT COUNT(*) AS n
FROM (
  SELECT incprueqb1_gdc__i_4.*
  FROM incprueqb1_gdc__i_4
  WHERE (date_min_age_0 <= end_date AND date_max_age_150 >= start_date)
) q01;

-- ---- statement 146 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incprueqb1_gdc__i_4
  WHERE (date_min_age_0 <= end_date AND date_max_age_150 >= start_date)
) q01;

-- ---- statement 147 ----
CREATE TABLE main.incprueqb1_gdc__i_5 AS SELECT incprueqb1_gdc__i_4.*
FROM incprueqb1_gdc__i_4
WHERE
  (date_min_age_0 <= end_date AND date_max_age_150 >= start_date) AND
  (date_with_prior_history_180 <= end_date) AND
  (date_with_prior_history_180 <= observation_period_end_date);

-- ---- statement 148 ----
SELECT * FROM incprueqb1_gdc__i_5 WHERE FALSE;

-- ---- statement 149 ----
SELECT *
FROM incprueqb1_gdc__i_5 q01
WHERE (0 = 1);

-- ---- statement 150 ----
SELECT COUNT(*) AS n
FROM incprueqb1_gdc__i_5;

-- ---- statement 151 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incprueqb1_gdc__i_5
) q01;

-- ---- statement 152 ----
CREATE TABLE main.incprueqb1_gdc__i_6 AS SELECT
  q01.*,
  CASE WHEN (last_of_min_age_0_prior_history_180 < start_date) THEN start_date WHEN NOT (last_of_min_age_0_prior_history_180 < start_date) THEN last_of_min_age_0_prior_history_180 END AS date_min_age_0_prior_history_180,
  CASE WHEN (last_of_min_age_65_prior_history_180 < start_date) THEN start_date WHEN NOT (last_of_min_age_65_prior_history_180 < start_date) THEN last_of_min_age_65_prior_history_180 END AS date_min_age_65_prior_history_180
FROM (
  SELECT
    incprueqb1_gdc__i_5.*,
    TRY_CAST(CASE WHEN (date_min_age_0 < date_with_prior_history_180) THEN date_with_prior_history_180 WHEN NOT (date_min_age_0 < date_with_prior_history_180) THEN date_min_age_0 END AS DATE) AS last_of_min_age_0_prior_history_180,
    TRY_CAST(CASE WHEN (date_min_age_65 < date_with_prior_history_180) THEN date_with_prior_history_180 WHEN NOT (date_min_age_65 < date_with_prior_history_180) THEN date_min_age_65 END AS DATE) AS last_of_min_age_65_prior_history_180
  FROM incprueqb1_gdc__i_5
) q01;

-- ---- statement 153 ----
SELECT * FROM incprueqb1_gdc__i_6 WHERE FALSE;

-- ---- statement 154 ----
SELECT *
FROM incprueqb1_gdc__i_6 q01
WHERE (0 = 1);

-- ---- statement 155 ----
CREATE TABLE main.incprueqb1_gdc_cohorts AS SELECT
  person_id,
  gender_concept_id,
  year_of_birth,
  month_of_birth,
  day_of_birth,
  observation_period_id,
  observation_period_start_date,
  observation_period_end_date,
  sex,
  dob,
  start_date,
  end_date,
  date_min_age_0,
  date_min_age_65,
  date_max_age_65,
  date_max_age_151,
  date_with_prior_history_180,
  CASE WHEN (first_of_max_age_64_obs_period < end_date) THEN first_of_max_age_64_obs_period WHEN NOT (first_of_max_age_64_obs_period < end_date) THEN end_date END AS date_max_age_64,
  CASE WHEN (first_of_max_age_150_obs_period < end_date) THEN first_of_max_age_150_obs_period WHEN NOT (first_of_max_age_150_obs_period < end_date) THEN end_date END AS date_max_age_150,
  last_of_min_age_0_prior_history_180,
  last_of_min_age_65_prior_history_180,
  date_min_age_0_prior_history_180,
  date_min_age_65_prior_history_180,
  first_of_max_age_64_obs_period,
  first_of_max_age_150_obs_period
FROM (
  SELECT
    incprueqb1_gdc__i_6.*,
    CASE WHEN (date_max_age_64 < observation_period_end_date) THEN date_max_age_64 WHEN NOT (date_max_age_64 < observation_period_end_date) THEN observation_period_end_date END AS first_of_max_age_64_obs_period,
    CASE WHEN (date_max_age_150 < observation_period_end_date) THEN date_max_age_150 WHEN NOT (date_max_age_150 < observation_period_end_date) THEN observation_period_end_date END AS first_of_max_age_150_obs_period
  FROM incprueqb1_gdc__i_6
) q01;

-- ---- statement 156 ----
SELECT * FROM incprueqb1_gdc_cohorts WHERE FALSE;

-- ---- statement 157 ----
SELECT *
FROM incprueqb1_gdc_cohorts q01
WHERE (0 = 1);

-- ---- statement 158 ----
CREATE TABLE main.incprueqb1_gdc_ AS SELECT *
FROM incprueqb1_gdc_cohorts;

-- ---- statement 159 ----
SELECT * FROM incprueqb1_gdc_ WHERE FALSE;

-- ---- statement 160 ----
SELECT *
FROM incprueqb1_gdc_ q01
WHERE (0 = 1);

-- ---- statement 161 ----
DROP TABLE incprueqb1_gdc__i_1;

-- ---- statement 162 ----
DROP TABLE incprueqb1_gdc__i_2;

-- ---- statement 163 ----
DROP TABLE incprueqb1_gdc__i_3;

-- ---- statement 164 ----
DROP TABLE incprueqb1_gdc__i_4;

-- ---- statement 165 ----
DROP TABLE incprueqb1_gdc__i_5;

-- ---- statement 166 ----
DROP TABLE incprueqb1_gdc__i_6;

-- ---- statement 167 ----
SELECT COUNT(*) AS n
FROM incprueqb1_gdc_;

-- ---- statement 168 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incprueqb1_gdc_
  WHERE (sex = 'Female')
) q01;

-- ---- statement 169 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incprueqb1_gdc_
  WHERE (sex = 'Male')
) q01;

-- ---- statement 170 ----
SELECT COUNT(*) AS n
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_0_prior_history_180 AS cohort_start_date,
        date_max_age_64 AS cohort_end_date
      FROM incprueqb1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 171 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT subject_id
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_0_prior_history_180 AS cohort_start_date,
        date_max_age_64 AS cohort_end_date
      FROM incprueqb1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 172 ----
SELECT
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_0_prior_history_180 AS cohort_start_date,
        date_max_age_64 AS cohort_end_date
      FROM incprueqb1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 173 ----
SELECT COUNT(*) AS n
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_65_prior_history_180 AS cohort_start_date,
        date_max_age_150 AS cohort_end_date
      FROM incprueqb1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 174 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT subject_id
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_65_prior_history_180 AS cohort_start_date,
        date_max_age_150 AS cohort_end_date
      FROM incprueqb1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 175 ----
SELECT
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_65_prior_history_180 AS cohort_start_date,
        date_max_age_150 AS cohort_end_date
      FROM incprueqb1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 176 ----
CREATE TABLE main.denominator AS SELECT 1 AS cohort_definition_id, q01.*
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM (
    SELECT
      person_id AS subject_id,
      date_min_age_0_prior_history_180 AS cohort_start_date,
      date_max_age_64 AS cohort_end_date
    FROM incprueqb1_gdc_
  ) q01
) q01
WHERE (cohort_start_date <= cohort_end_date)

UNION ALL

SELECT 2 AS cohort_definition_id, q01.*
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM (
    SELECT
      person_id AS subject_id,
      date_min_age_65_prior_history_180 AS cohort_start_date,
      date_max_age_150 AS cohort_end_date
    FROM incprueqb1_gdc_
  ) q01
) q01
WHERE (cohort_start_date <= cohort_end_date);

-- ---- statement 177 ----
DROP TABLE incprueqb1_gdc_;

-- ---- statement 178 ----
DROP TABLE incprueqb1_gdc_cohorts;

-- ---- statement 179 ----
CREATE  TABLE denominator_set AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9,#10,#11 FROM _duckdb_write_view_xtdilpkhgm;

-- ---- statement 180 ----
CREATE  TABLE denominator_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_hxtndfsnvt;

-- ---- statement 181 ----
CREATE  TABLE denominator_codelist AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_kujesjohpw;

-- ---- statement 182 ----
CREATE TABLE main.incprswot1_gdc__working_person AS SELECT
  person.person_id AS person_id,
  gender_concept_id,
  year_of_birth,
  month_of_birth,
  day_of_birth
FROM person
INNER JOIN (
  SELECT DISTINCT subject_id AS person_id
  FROM study_cohorts
  WHERE (cohort_definition_id = 2)
) RHS
  ON (person.person_id = RHS.person_id);

-- ---- statement 183 ----
SELECT * FROM incprswot1_gdc__working_person WHERE FALSE;

-- ---- statement 184 ----
SELECT *
FROM incprswot1_gdc__working_person q01
WHERE (0 = 1);

-- ---- statement 185 ----
CREATE TABLE main.incprswot1_gdc__working_obs_period AS SELECT *
FROM incprswot1_gdc__working_person;

-- ---- statement 186 ----
SELECT * FROM incprswot1_gdc__working_obs_period WHERE FALSE;

-- ---- statement 187 ----
SELECT *
FROM incprswot1_gdc__working_obs_period q01
WHERE (0 = 1);

-- ---- statement 188 ----
CREATE TABLE main.incprswot1_gdc__i_0 AS SELECT
  person_id,
  observation_period_id,
  observation_period_start_date,
  CASE WHEN (observation_period_end_date >= cohort_end_date) THEN cohort_end_date WHEN NOT (observation_period_end_date >= cohort_end_date) THEN observation_period_end_date END AS observation_period_end_date,
  cohort_start_date AS target_cohort_start_date
FROM (
  SELECT
    observation_period.person_id AS person_id,
    observation_period_id,
    observation_period_start_date,
    observation_period_end_date,
    cohort_start_date,
    cohort_end_date
  FROM observation_period
  INNER JOIN (
    SELECT DISTINCT subject_id AS person_id
    FROM study_cohorts
    WHERE (cohort_definition_id = 2)
  ) "...2"
    ON (observation_period.person_id = "...2".person_id)
  INNER JOIN (
    SELECT subject_id AS person_id, cohort_start_date, cohort_end_date
    FROM study_cohorts
    WHERE (cohort_definition_id = 2)
  ) "...3"
    ON (observation_period.person_id = "...3".person_id)
) q01
WHERE (observation_period_start_date <= cohort_start_date AND observation_period_end_date >= cohort_start_date);

-- ---- statement 189 ----
SELECT * FROM incprswot1_gdc__i_0 WHERE FALSE;

-- ---- statement 190 ----
SELECT *
FROM incprswot1_gdc__i_0 q01
WHERE (0 = 1);

-- ---- statement 191 ----
SELECT COUNT(*) AS n
FROM (
  SELECT
    incprswot1_gdc__working_obs_period.*,
    observation_period_id,
    observation_period_start_date,
    observation_period_end_date,
    target_cohort_start_date
  FROM incprswot1_gdc__working_obs_period
  LEFT JOIN incprswot1_gdc__i_0
    ON (incprswot1_gdc__working_obs_period.person_id = incprswot1_gdc__i_0.person_id)
) q01;

-- ---- statement 192 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT q01.*
  FROM (
    SELECT incprswot1_gdc__working_obs_period.person_id AS person_id
    FROM incprswot1_gdc__working_obs_period
    LEFT JOIN incprswot1_gdc__i_0
      ON (incprswot1_gdc__working_obs_period.person_id = incprswot1_gdc__i_0.person_id)
  ) q01
) q01;

-- ---- statement 193 ----
SELECT COUNT(*) AS n
FROM (
  SELECT q01.*
  FROM (
    SELECT
      incprswot1_gdc__working_obs_period.*,
      observation_period_id,
      observation_period_start_date,
      observation_period_end_date,
      target_cohort_start_date
    FROM incprswot1_gdc__working_obs_period
    LEFT JOIN incprswot1_gdc__i_0
      ON (incprswot1_gdc__working_obs_period.person_id = incprswot1_gdc__i_0.person_id)
  ) q01
  WHERE (NOT((year_of_birth IS NULL)))
) q01;

-- ---- statement 194 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM (
    SELECT
      incprswot1_gdc__working_obs_period.*,
      observation_period_id,
      observation_period_start_date,
      observation_period_end_date,
      target_cohort_start_date
    FROM incprswot1_gdc__working_obs_period
    LEFT JOIN incprswot1_gdc__i_0
      ON (incprswot1_gdc__working_obs_period.person_id = incprswot1_gdc__i_0.person_id)
  ) q01
  WHERE (NOT((year_of_birth IS NULL)))
) q01;

-- ---- statement 195 ----
CREATE TABLE main.incprswot1_gdc__i_1 AS SELECT q01.*
FROM (
  SELECT
    q01.*,
    CASE WHEN (gender_concept_id = '8507') THEN 'Male' WHEN NOT (gender_concept_id = '8507') THEN (CASE WHEN (gender_concept_id = '8532') THEN 'Female' WHEN NOT (gender_concept_id = '8532') THEN NULL END) END AS sex
  FROM (
    SELECT
      incprswot1_gdc__working_obs_period.*,
      observation_period_id,
      observation_period_start_date,
      observation_period_end_date,
      target_cohort_start_date
    FROM incprswot1_gdc__working_obs_period
    LEFT JOIN incprswot1_gdc__i_0
      ON (incprswot1_gdc__working_obs_period.person_id = incprswot1_gdc__i_0.person_id)
  ) q01
  WHERE (NOT((year_of_birth IS NULL)))
) q01
WHERE (NOT((sex IS NULL)));

-- ---- statement 196 ----
SELECT * FROM incprswot1_gdc__i_1 WHERE FALSE;

-- ---- statement 197 ----
SELECT *
FROM incprswot1_gdc__i_1 q01
WHERE (0 = 1);

-- ---- statement 198 ----
SELECT COUNT(*) AS n
FROM incprswot1_gdc__i_1;

-- ---- statement 199 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incprswot1_gdc__i_1
) q01;

-- ---- statement 200 ----
CREATE TABLE main.incprswot1_gdc__i_2 AS SELECT
  person_id,
  gender_concept_id,
  year_of_birth,
  month_of_birth,
  day_of_birth,
  observation_period_id,
  observation_period_start_date,
  observation_period_end_date,
  target_cohort_start_date,
  sex,
  dob,
  start_date,
  end_date
FROM (
  SELECT
    q01.*,
    (dob + 0*INTERVAL'1 year') AS lower_age_check,
    (dob + 151*INTERVAL'1 year') AS upper_age_check,
    TRY_CAST('1908-09-22' AS DATE) AS start_date,
    TRY_CAST('2019-07-03' AS DATE) AS end_date
  FROM (
    SELECT incprswot1_gdc__i_1.*, dob
    FROM incprswot1_gdc__i_1
    LEFT JOIN (
      SELECT
        person_id,
        CASE WHEN ((year_of_birth IS NULL)) THEN (TRY_CAST(NULL AS DATE)) WHEN NOT ((year_of_birth IS NULL)) THEN (TRY_CAST(CONCAT_WS('', TRY_CAST(TRY_CAST(year_of_birth AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((month_of_birth IS NULL)) THEN 1 WHEN NOT ((month_of_birth IS NULL)) THEN month_of_birth END AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((day_of_birth IS NULL)) THEN 1 WHEN NOT ((day_of_birth IS NULL)) THEN day_of_birth END AS INTEGER) AS TEXT)) AS DATE)) END AS dob
      FROM person
    ) RHS
      ON (incprswot1_gdc__i_1.person_id = RHS.person_id)
  ) q01
) q01
WHERE (upper_age_check >= start_date) AND (lower_age_check <= end_date);

-- ---- statement 201 ----
SELECT * FROM incprswot1_gdc__i_2 WHERE FALSE;

-- ---- statement 202 ----
SELECT *
FROM incprswot1_gdc__i_2 q01
WHERE (0 = 1);

-- ---- statement 203 ----
SELECT COUNT(*) AS n
FROM incprswot1_gdc__i_2;

-- ---- statement 204 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incprswot1_gdc__i_2
) q01;

-- ---- statement 205 ----
CREATE TABLE main.incprswot1_gdc__i_3 AS SELECT incprswot1_gdc__i_2.*
FROM incprswot1_gdc__i_2
WHERE (observation_period_start_date <= end_date AND observation_period_end_date >= start_date);

-- ---- statement 206 ----
SELECT * FROM incprswot1_gdc__i_3 WHERE FALSE;

-- ---- statement 207 ----
SELECT *
FROM incprswot1_gdc__i_3 q01
WHERE (0 = 1);

-- ---- statement 208 ----
SELECT COUNT(*) AS n
FROM incprswot1_gdc__i_3;

-- ---- statement 209 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incprswot1_gdc__i_3
) q01;

-- ---- statement 210 ----
CREATE TABLE main.incprswot1_gdc__i_4 AS SELECT
  q01.*,
  TRY_CAST(DATE_ADD(date_max_age_151, INTERVAL (-1) day) AS DATE) AS date_max_age_150
FROM (
  SELECT
    incprswot1_gdc__i_3.*,
    TRY_CAST(DATE_ADD(dob, INTERVAL (0) year) AS DATE) AS date_min_age_0,
    TRY_CAST(DATE_ADD(dob, INTERVAL (151) year) AS DATE) AS date_max_age_151,
    TRY_CAST(DATE_ADD(observation_period_start_date, INTERVAL (0) day) AS DATE) AS date_with_prior_history_0
  FROM incprswot1_gdc__i_3
) q01;

-- ---- statement 211 ----
SELECT * FROM incprswot1_gdc__i_4 WHERE FALSE;

-- ---- statement 212 ----
SELECT *
FROM incprswot1_gdc__i_4 q01
WHERE (0 = 1);

-- ---- statement 213 ----
SELECT COUNT(*) AS n
FROM (
  SELECT incprswot1_gdc__i_4.*
  FROM incprswot1_gdc__i_4
  WHERE (date_min_age_0 <= end_date AND date_max_age_150 >= start_date)
) q01;

-- ---- statement 214 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incprswot1_gdc__i_4
  WHERE (date_min_age_0 <= end_date AND date_max_age_150 >= start_date)
) q01;

-- ---- statement 215 ----
CREATE TABLE main.incprswot1_gdc__i_5 AS SELECT q01.*
FROM (
  SELECT
    person_id,
    gender_concept_id,
    year_of_birth,
    month_of_birth,
    day_of_birth,
    observation_period_id,
    observation_period_start_date,
    observation_period_end_date,
    target_cohort_start_date,
    sex,
    dob,
    start_date,
    end_date,
    date_min_age_0,
    date_max_age_151,
    TRY_CAST(CASE WHEN (target_cohort_start_date >= date_with_prior_history_0) THEN target_cohort_start_date WHEN NOT (target_cohort_start_date >= date_with_prior_history_0) THEN date_with_prior_history_0 END AS DATE) AS date_with_prior_history_0,
    date_max_age_150
  FROM incprswot1_gdc__i_4
  WHERE (date_min_age_0 <= end_date AND date_max_age_150 >= start_date)
) q01
WHERE
  (date_with_prior_history_0 <= end_date) AND
  (date_with_prior_history_0 <= observation_period_end_date);

-- ---- statement 216 ----
SELECT * FROM incprswot1_gdc__i_5 WHERE FALSE;

-- ---- statement 217 ----
SELECT *
FROM incprswot1_gdc__i_5 q01
WHERE (0 = 1);

-- ---- statement 218 ----
SELECT COUNT(*) AS n
FROM incprswot1_gdc__i_5;

-- ---- statement 219 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incprswot1_gdc__i_5
) q01;

-- ---- statement 220 ----
CREATE TABLE main.incprswot1_gdc__i_6 AS SELECT
  q01.*,
  CASE WHEN (last_of_min_age_0_prior_history_0 < start_date) THEN start_date WHEN NOT (last_of_min_age_0_prior_history_0 < start_date) THEN last_of_min_age_0_prior_history_0 END AS date_min_age_0_prior_history_0
FROM (
  SELECT
    incprswot1_gdc__i_5.*,
    TRY_CAST(CASE WHEN (date_min_age_0 < date_with_prior_history_0) THEN date_with_prior_history_0 WHEN NOT (date_min_age_0 < date_with_prior_history_0) THEN date_min_age_0 END AS DATE) AS last_of_min_age_0_prior_history_0
  FROM incprswot1_gdc__i_5
) q01;

-- ---- statement 221 ----
SELECT * FROM incprswot1_gdc__i_6 WHERE FALSE;

-- ---- statement 222 ----
SELECT *
FROM incprswot1_gdc__i_6 q01
WHERE (0 = 1);

-- ---- statement 223 ----
CREATE TABLE main.incprswot1_gdc_cohorts AS SELECT
  person_id,
  gender_concept_id,
  year_of_birth,
  month_of_birth,
  day_of_birth,
  observation_period_id,
  observation_period_start_date,
  observation_period_end_date,
  target_cohort_start_date,
  sex,
  dob,
  start_date,
  end_date,
  date_min_age_0,
  date_max_age_151,
  date_with_prior_history_0,
  CASE WHEN (first_of_max_age_150_obs_period < end_date) THEN first_of_max_age_150_obs_period WHEN NOT (first_of_max_age_150_obs_period < end_date) THEN end_date END AS date_max_age_150,
  last_of_min_age_0_prior_history_0,
  date_min_age_0_prior_history_0,
  first_of_max_age_150_obs_period
FROM (
  SELECT
    incprswot1_gdc__i_6.*,
    CASE WHEN (date_max_age_150 < observation_period_end_date) THEN date_max_age_150 WHEN NOT (date_max_age_150 < observation_period_end_date) THEN observation_period_end_date END AS first_of_max_age_150_obs_period
  FROM incprswot1_gdc__i_6
) q01;

-- ---- statement 224 ----
SELECT * FROM incprswot1_gdc_cohorts WHERE FALSE;

-- ---- statement 225 ----
SELECT *
FROM incprswot1_gdc_cohorts q01
WHERE (0 = 1);

-- ---- statement 226 ----
CREATE TABLE main.incprswot1_gdc_ AS SELECT *
FROM incprswot1_gdc_cohorts;

-- ---- statement 227 ----
SELECT * FROM incprswot1_gdc_ WHERE FALSE;

-- ---- statement 228 ----
SELECT *
FROM incprswot1_gdc_ q01
WHERE (0 = 1);

-- ---- statement 229 ----
DROP TABLE incprswot1_gdc__i_0;

-- ---- statement 230 ----
DROP TABLE incprswot1_gdc__i_1;

-- ---- statement 231 ----
DROP TABLE incprswot1_gdc__i_2;

-- ---- statement 232 ----
DROP TABLE incprswot1_gdc__i_3;

-- ---- statement 233 ----
DROP TABLE incprswot1_gdc__i_4;

-- ---- statement 234 ----
DROP TABLE incprswot1_gdc__i_5;

-- ---- statement 235 ----
DROP TABLE incprswot1_gdc__i_6;

-- ---- statement 236 ----
DROP TABLE incprswot1_gdc__working_obs_period;

-- ---- statement 237 ----
DROP TABLE incprswot1_gdc__working_person;

-- ---- statement 238 ----
SELECT COUNT(*) AS n
FROM incprswot1_gdc_;

-- ---- statement 239 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incprswot1_gdc_
  WHERE (sex = 'Female')
) q01;

-- ---- statement 240 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incprswot1_gdc_
  WHERE (sex = 'Male')
) q01;

-- ---- statement 241 ----
SELECT COUNT(*) AS n
FROM (
  SELECT
    subject_id,
    target_cohort_start_date AS cohort_start_date,
    cohort_end_date,
    target_cohort_start_date
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date,
      TRY_CAST(target_cohort_start_date AS DATE) AS target_cohort_start_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_0_prior_history_0 AS cohort_start_date,
        date_max_age_150 AS cohort_end_date,
        target_cohort_start_date
      FROM incprswot1_gdc_
    ) q01
  ) q01
  WHERE
    (cohort_start_date <= target_cohort_start_date) AND
    (target_cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 242 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT subject_id
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date,
      TRY_CAST(target_cohort_start_date AS DATE) AS target_cohort_start_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_0_prior_history_0 AS cohort_start_date,
        date_max_age_150 AS cohort_end_date,
        target_cohort_start_date
      FROM incprswot1_gdc_
    ) q01
  ) q01
  WHERE
    (cohort_start_date <= target_cohort_start_date) AND
    (target_cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 243 ----
SELECT
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT
    subject_id,
    target_cohort_start_date AS cohort_start_date,
    cohort_end_date,
    target_cohort_start_date
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date,
      TRY_CAST(target_cohort_start_date AS DATE) AS target_cohort_start_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_0_prior_history_0 AS cohort_start_date,
        date_max_age_150 AS cohort_end_date,
        target_cohort_start_date
      FROM incprswot1_gdc_
    ) q01
  ) q01
  WHERE
    (cohort_start_date <= target_cohort_start_date) AND
    (target_cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 244 ----
SELECT cohort_name
FROM study_cohorts_set
WHERE (cohort_definition_id = 2);

-- ---- statement 245 ----
CREATE TABLE main.target_denom AS SELECT 1 AS cohort_definition_id, q01.*
FROM (
  SELECT
    subject_id,
    target_cohort_start_date AS cohort_start_date,
    cohort_end_date,
    target_cohort_start_date
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date,
      TRY_CAST(target_cohort_start_date AS DATE) AS target_cohort_start_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_0_prior_history_0 AS cohort_start_date,
        date_max_age_150 AS cohort_end_date,
        target_cohort_start_date
      FROM incprswot1_gdc_
    ) q01
  ) q01
  WHERE
    (cohort_start_date <= target_cohort_start_date) AND
    (target_cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 246 ----
SELECT * FROM target_denom WHERE FALSE;

-- ---- statement 247 ----
SELECT *
FROM target_denom q01
WHERE (0 = 1);

-- ---- statement 248 ----
DROP TABLE incprswot1_gdc_;

-- ---- statement 249 ----
DROP TABLE incprswot1_gdc_cohorts;

-- ---- statement 250 ----
SELECT * FROM target_denom_set WHERE FALSE;

-- ---- statement 251 ----
CREATE  TABLE target_denom_set AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9,#10,#11 FROM _duckdb_write_view_joampspmlt;

-- ---- statement 252 ----
SELECT *
FROM target_denom_set q02
WHERE (0 = 1);

-- ---- statement 253 ----
SELECT * FROM target_denom_attrition WHERE FALSE;

-- ---- statement 254 ----
CREATE  TABLE target_denom_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_cdeywtiscn;

-- ---- statement 255 ----
SELECT *
FROM target_denom_attrition q03
WHERE (0 = 1);

-- ---- statement 256 ----
SELECT * FROM target_denom_codelist WHERE FALSE;

-- ---- statement 257 ----
CREATE  TABLE target_denom_codelist AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_tjzqslsvpc;

-- ---- statement 258 ----
SELECT *
FROM target_denom_codelist q04
WHERE (0 = 1);

-- ---- statement 259 ----
SELECT target_denom.*
FROM target_denom
LIMIT 1;

-- ---- statement 260 ----
SELECT *
FROM target_denom_set;

-- ---- statement 261 ----
SELECT *
FROM target_denom_attrition;

-- ---- statement 262 ----
SELECT *
FROM target_denom_codelist;

-- ---- statement 263 ----
SELECT codelist_type
FROM target_denom_codelist;

-- ---- statement 264 ----
SELECT DISTINCT cohort_definition_id
FROM target_denom;

-- ---- statement 265 ----
SELECT DISTINCT cohort_definition_id
FROM target_denom_set;

-- ---- statement 266 ----
SELECT DISTINCT cohort_definition_id
FROM target_denom_attrition;

-- ---- statement 267 ----
SELECT DISTINCT cohort_definition_id
FROM target_denom_codelist;

-- ---- statement 268 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN (cohort_end_date < cohort_start_date) THEN 1 WHEN NOT (cohort_end_date < cohort_start_date) THEN 0 END AS end_before_start
  FROM target_denom
) q01
WHERE (end_before_start = 1);

-- ---- statement 269 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN (cohort_end_date >= next_cohort_start_date) THEN 1 WHEN NOT (cohort_end_date >= next_cohort_start_date) THEN 0 END AS overlap
  FROM (
    SELECT
      target_denom.*,
      LEAD(cohort_start_date, 1, NULL) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date) AS next_cohort_start_date
    FROM target_denom
  ) q01
) q01
WHERE (overlap = 1);

-- ---- statement 270 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN ((cohort_definition_id IS NULL) OR (subject_id IS NULL) OR (cohort_start_date IS NULL) OR (cohort_end_date IS NULL)) THEN 1 WHEN NOT ((cohort_definition_id IS NULL) OR (subject_id IS NULL) OR (cohort_start_date IS NULL) OR (cohort_end_date IS NULL)) THEN 0 END AS missing
  FROM target_denom
) q01
WHERE (missing = 1);

-- ---- statement 271 ----
SELECT COUNT(*) AS n
FROM (
  SELECT target_denom.*
  FROM target_denom
  WHERE NOT EXISTS (
    SELECT 1 FROM (
    SELECT
      cohort_definition_id,
      subject_id,
      cohort_start_date,
      cohort_end_date,
      observation_period_start_date,
      observation_period_end_date
    FROM target_denom
    INNER JOIN observation_period
      ON (target_denom.subject_id = observation_period.person_id)
) RHS
    WHERE
      (target_denom.cohort_definition_id = RHS.cohort_definition_id) AND
      (target_denom.subject_id = RHS.subject_id) AND
      (target_denom.cohort_start_date = RHS.cohort_start_date) AND
      (target_denom.cohort_end_date = RHS.cohort_end_date) AND
      (RHS.cohort_start_date >= RHS.observation_period_start_date AND RHS.cohort_start_date <= RHS.observation_period_end_date AND RHS.cohort_end_date >= RHS.observation_period_start_date AND RHS.cohort_end_date <= RHS.observation_period_end_date)
  )
) q01;

-- ---- statement 272 ----
CREATE TABLE main.incpresgl1_gdc__i_1 AS SELECT q01.*
FROM (
  SELECT
    q01.*,
    CASE WHEN (gender_concept_id = '8507') THEN 'Male' WHEN NOT (gender_concept_id = '8507') THEN (CASE WHEN (gender_concept_id = '8532') THEN 'Female' WHEN NOT (gender_concept_id = '8532') THEN NULL END) END AS sex
  FROM (
    SELECT
      person.person_id AS person_id,
      gender_concept_id,
      year_of_birth,
      month_of_birth,
      day_of_birth,
      observation_period_id,
      observation_period_start_date,
      observation_period_end_date
    FROM person
    LEFT JOIN observation_period
      ON (person.person_id = observation_period.person_id)
  ) q01
  WHERE (NOT((year_of_birth IS NULL)))
) q01
WHERE (NOT((sex IS NULL)));

-- ---- statement 273 ----
SELECT * FROM incpresgl1_gdc__i_1 WHERE FALSE;

-- ---- statement 274 ----
SELECT *
FROM incpresgl1_gdc__i_1 q01
WHERE (0 = 1);

-- ---- statement 275 ----
SELECT COUNT(*) AS n
FROM incpresgl1_gdc__i_1;

-- ---- statement 276 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incpresgl1_gdc__i_1
) q01;

-- ---- statement 277 ----
CREATE TABLE main.incpresgl1_gdc__i_2 AS SELECT
  person_id,
  gender_concept_id,
  year_of_birth,
  month_of_birth,
  day_of_birth,
  observation_period_id,
  observation_period_start_date,
  observation_period_end_date,
  sex,
  dob,
  start_date,
  end_date
FROM (
  SELECT
    q01.*,
    (dob + 0*INTERVAL'1 year') AS lower_age_check,
    (dob + 151*INTERVAL'1 year') AS upper_age_check,
    TRY_CAST('1908-09-22' AS DATE) AS start_date,
    TRY_CAST('2019-07-03' AS DATE) AS end_date
  FROM (
    SELECT incpresgl1_gdc__i_1.*, dob
    FROM incpresgl1_gdc__i_1
    LEFT JOIN (
      SELECT
        person_id,
        CASE WHEN ((year_of_birth IS NULL)) THEN (TRY_CAST(NULL AS DATE)) WHEN NOT ((year_of_birth IS NULL)) THEN (TRY_CAST(CONCAT_WS('', TRY_CAST(TRY_CAST(year_of_birth AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((month_of_birth IS NULL)) THEN 1 WHEN NOT ((month_of_birth IS NULL)) THEN month_of_birth END AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((day_of_birth IS NULL)) THEN 1 WHEN NOT ((day_of_birth IS NULL)) THEN day_of_birth END AS INTEGER) AS TEXT)) AS DATE)) END AS dob
      FROM person
    ) RHS
      ON (incpresgl1_gdc__i_1.person_id = RHS.person_id)
  ) q01
) q01
WHERE (upper_age_check >= start_date) AND (lower_age_check <= end_date);

-- ---- statement 278 ----
SELECT * FROM incpresgl1_gdc__i_2 WHERE FALSE;

-- ---- statement 279 ----
SELECT *
FROM incpresgl1_gdc__i_2 q01
WHERE (0 = 1);

-- ---- statement 280 ----
SELECT COUNT(*) AS n
FROM incpresgl1_gdc__i_2;

-- ---- statement 281 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incpresgl1_gdc__i_2
) q01;

-- ---- statement 282 ----
CREATE TABLE main.incpresgl1_gdc__i_3 AS SELECT incpresgl1_gdc__i_2.*
FROM incpresgl1_gdc__i_2
WHERE (observation_period_start_date <= end_date AND observation_period_end_date >= start_date);

-- ---- statement 283 ----
SELECT * FROM incpresgl1_gdc__i_3 WHERE FALSE;

-- ---- statement 284 ----
SELECT *
FROM incpresgl1_gdc__i_3 q01
WHERE (0 = 1);

-- ---- statement 285 ----
SELECT COUNT(*) AS n
FROM incpresgl1_gdc__i_3;

-- ---- statement 286 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incpresgl1_gdc__i_3
) q01;

-- ---- statement 287 ----
CREATE TABLE main.incpresgl1_gdc__i_4 AS SELECT
  q01.*,
  TRY_CAST(DATE_ADD(date_max_age_151, INTERVAL (-1) day) AS DATE) AS date_max_age_150,
  TRY_CAST(DATE_ADD(date_max_age_71, INTERVAL (-1) day) AS DATE) AS date_max_age_70
FROM (
  SELECT
    incpresgl1_gdc__i_3.*,
    TRY_CAST(DATE_ADD(dob, INTERVAL (0) year) AS DATE) AS date_min_age_0,
    TRY_CAST(DATE_ADD(dob, INTERVAL (10) year) AS DATE) AS date_min_age_10,
    TRY_CAST(DATE_ADD(dob, INTERVAL (151) year) AS DATE) AS date_max_age_151,
    TRY_CAST(DATE_ADD(dob, INTERVAL (71) year) AS DATE) AS date_max_age_71,
    TRY_CAST(DATE_ADD(observation_period_start_date, INTERVAL (0) day) AS DATE) AS date_with_prior_history_0,
    TRY_CAST(DATE_ADD(observation_period_start_date, INTERVAL (180) day) AS DATE) AS date_with_prior_history_180
  FROM incpresgl1_gdc__i_3
) q01;

-- ---- statement 288 ----
SELECT * FROM incpresgl1_gdc__i_4 WHERE FALSE;

-- ---- statement 289 ----
SELECT *
FROM incpresgl1_gdc__i_4 q01
WHERE (0 = 1);

-- ---- statement 290 ----
SELECT COUNT(*) AS n
FROM (
  SELECT incpresgl1_gdc__i_4.*
  FROM incpresgl1_gdc__i_4
  WHERE (date_min_age_0 <= end_date AND date_max_age_150 >= start_date)
) q01;

-- ---- statement 291 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incpresgl1_gdc__i_4
  WHERE (date_min_age_0 <= end_date AND date_max_age_150 >= start_date)
) q01;

-- ---- statement 292 ----
CREATE TABLE main.incpresgl1_gdc__i_5 AS SELECT incpresgl1_gdc__i_4.*
FROM incpresgl1_gdc__i_4
WHERE
  (date_min_age_0 <= end_date AND date_max_age_150 >= start_date) AND
  (date_with_prior_history_0 <= end_date) AND
  (date_with_prior_history_0 <= observation_period_end_date);

-- ---- statement 293 ----
SELECT * FROM incpresgl1_gdc__i_5 WHERE FALSE;

-- ---- statement 294 ----
SELECT *
FROM incpresgl1_gdc__i_5 q01
WHERE (0 = 1);

-- ---- statement 295 ----
SELECT COUNT(*) AS n
FROM incpresgl1_gdc__i_5;

-- ---- statement 296 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incpresgl1_gdc__i_5
) q01;

-- ---- statement 297 ----
CREATE TABLE main.incpresgl1_gdc__i_6 AS SELECT
  q01.*,
  CASE WHEN (last_of_min_age_0_prior_history_0 < start_date) THEN start_date WHEN NOT (last_of_min_age_0_prior_history_0 < start_date) THEN last_of_min_age_0_prior_history_0 END AS date_min_age_0_prior_history_0,
  CASE WHEN (last_of_min_age_10_prior_history_0 < start_date) THEN start_date WHEN NOT (last_of_min_age_10_prior_history_0 < start_date) THEN last_of_min_age_10_prior_history_0 END AS date_min_age_10_prior_history_0,
  CASE WHEN (last_of_min_age_0_prior_history_180 < start_date) THEN start_date WHEN NOT (last_of_min_age_0_prior_history_180 < start_date) THEN last_of_min_age_0_prior_history_180 END AS date_min_age_0_prior_history_180,
  CASE WHEN (last_of_min_age_10_prior_history_180 < start_date) THEN start_date WHEN NOT (last_of_min_age_10_prior_history_180 < start_date) THEN last_of_min_age_10_prior_history_180 END AS date_min_age_10_prior_history_180
FROM (
  SELECT
    incpresgl1_gdc__i_5.*,
    TRY_CAST(CASE WHEN (date_min_age_0 < date_with_prior_history_0) THEN date_with_prior_history_0 WHEN NOT (date_min_age_0 < date_with_prior_history_0) THEN date_min_age_0 END AS DATE) AS last_of_min_age_0_prior_history_0,
    TRY_CAST(CASE WHEN (date_min_age_10 < date_with_prior_history_0) THEN date_with_prior_history_0 WHEN NOT (date_min_age_10 < date_with_prior_history_0) THEN date_min_age_10 END AS DATE) AS last_of_min_age_10_prior_history_0,
    TRY_CAST(CASE WHEN (date_min_age_0 < date_with_prior_history_180) THEN date_with_prior_history_180 WHEN NOT (date_min_age_0 < date_with_prior_history_180) THEN date_min_age_0 END AS DATE) AS last_of_min_age_0_prior_history_180,
    TRY_CAST(CASE WHEN (date_min_age_10 < date_with_prior_history_180) THEN date_with_prior_history_180 WHEN NOT (date_min_age_10 < date_with_prior_history_180) THEN date_min_age_10 END AS DATE) AS last_of_min_age_10_prior_history_180
  FROM incpresgl1_gdc__i_5
) q01;

-- ---- statement 298 ----
SELECT * FROM incpresgl1_gdc__i_6 WHERE FALSE;

-- ---- statement 299 ----
SELECT *
FROM incpresgl1_gdc__i_6 q01
WHERE (0 = 1);

-- ---- statement 300 ----
CREATE TABLE main.incpresgl1_gdc_cohorts AS SELECT
  person_id,
  gender_concept_id,
  year_of_birth,
  month_of_birth,
  day_of_birth,
  observation_period_id,
  observation_period_start_date,
  observation_period_end_date,
  sex,
  dob,
  start_date,
  end_date,
  date_min_age_0,
  date_min_age_10,
  date_max_age_151,
  date_max_age_71,
  date_with_prior_history_0,
  date_with_prior_history_180,
  CASE WHEN (first_of_max_age_150_obs_period < end_date) THEN first_of_max_age_150_obs_period WHEN NOT (first_of_max_age_150_obs_period < end_date) THEN end_date END AS date_max_age_150,
  CASE WHEN (first_of_max_age_70_obs_period < end_date) THEN first_of_max_age_70_obs_period WHEN NOT (first_of_max_age_70_obs_period < end_date) THEN end_date END AS date_max_age_70,
  last_of_min_age_0_prior_history_0,
  last_of_min_age_10_prior_history_0,
  last_of_min_age_0_prior_history_180,
  last_of_min_age_10_prior_history_180,
  date_min_age_0_prior_history_0,
  date_min_age_10_prior_history_0,
  date_min_age_0_prior_history_180,
  date_min_age_10_prior_history_180,
  first_of_max_age_150_obs_period,
  first_of_max_age_70_obs_period
FROM (
  SELECT
    incpresgl1_gdc__i_6.*,
    CASE WHEN (date_max_age_150 < observation_period_end_date) THEN date_max_age_150 WHEN NOT (date_max_age_150 < observation_period_end_date) THEN observation_period_end_date END AS first_of_max_age_150_obs_period,
    CASE WHEN (date_max_age_70 < observation_period_end_date) THEN date_max_age_70 WHEN NOT (date_max_age_70 < observation_period_end_date) THEN observation_period_end_date END AS first_of_max_age_70_obs_period
  FROM incpresgl1_gdc__i_6
) q01;

-- ---- statement 301 ----
SELECT * FROM incpresgl1_gdc_cohorts WHERE FALSE;

-- ---- statement 302 ----
SELECT *
FROM incpresgl1_gdc_cohorts q01
WHERE (0 = 1);

-- ---- statement 303 ----
CREATE TABLE main.incpresgl1_gdc_ AS SELECT *
FROM incpresgl1_gdc_cohorts;

-- ---- statement 304 ----
SELECT * FROM incpresgl1_gdc_ WHERE FALSE;

-- ---- statement 305 ----
SELECT *
FROM incpresgl1_gdc_ q01
WHERE (0 = 1);

-- ---- statement 306 ----
DROP TABLE incpresgl1_gdc__i_1;

-- ---- statement 307 ----
DROP TABLE incpresgl1_gdc__i_2;

-- ---- statement 308 ----
DROP TABLE incpresgl1_gdc__i_3;

-- ---- statement 309 ----
DROP TABLE incpresgl1_gdc__i_4;

-- ---- statement 310 ----
DROP TABLE incpresgl1_gdc__i_5;

-- ---- statement 311 ----
DROP TABLE incpresgl1_gdc__i_6;

-- ---- statement 312 ----
SELECT COUNT(*) AS n
FROM incpresgl1_gdc_;

-- ---- statement 313 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incpresgl1_gdc_
  WHERE (sex = 'Female')
) q01;

-- ---- statement 314 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT person_id
  FROM incpresgl1_gdc_
  WHERE (sex = 'Male')
) q01;

-- ---- statement 315 ----
SELECT COUNT(*) AS n
FROM (
  SELECT incpresgl1_gdc_.*
  FROM incpresgl1_gdc_
  WHERE (sex = 'Female')
) q01;

-- ---- statement 316 ----
SELECT COUNT(*) AS n
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_0_prior_history_0 AS cohort_start_date,
        date_max_age_150 AS cohort_end_date
      FROM incpresgl1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 317 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT subject_id
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_0_prior_history_0 AS cohort_start_date,
        date_max_age_150 AS cohort_end_date
      FROM incpresgl1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 318 ----
SELECT
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_0_prior_history_0 AS cohort_start_date,
        date_max_age_150 AS cohort_end_date
      FROM incpresgl1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 319 ----
SELECT COUNT(*) AS n
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_0_prior_history_180 AS cohort_start_date,
        date_max_age_150 AS cohort_end_date
      FROM incpresgl1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 320 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT subject_id
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_0_prior_history_180 AS cohort_start_date,
        date_max_age_150 AS cohort_end_date
      FROM incpresgl1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 321 ----
SELECT
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_0_prior_history_180 AS cohort_start_date,
        date_max_age_150 AS cohort_end_date
      FROM incpresgl1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 322 ----
SELECT COUNT(*) AS n
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_0_prior_history_0 AS cohort_start_date,
        date_max_age_150 AS cohort_end_date
      FROM incpresgl1_gdc_
      WHERE (sex = 'Female')
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 323 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT subject_id
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_0_prior_history_0 AS cohort_start_date,
        date_max_age_150 AS cohort_end_date
      FROM incpresgl1_gdc_
      WHERE (sex = 'Female')
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 324 ----
SELECT
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_0_prior_history_0 AS cohort_start_date,
        date_max_age_150 AS cohort_end_date
      FROM incpresgl1_gdc_
      WHERE (sex = 'Female')
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 325 ----
SELECT COUNT(*) AS n
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_0_prior_history_180 AS cohort_start_date,
        date_max_age_150 AS cohort_end_date
      FROM incpresgl1_gdc_
      WHERE (sex = 'Female')
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 326 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT subject_id
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_0_prior_history_180 AS cohort_start_date,
        date_max_age_150 AS cohort_end_date
      FROM incpresgl1_gdc_
      WHERE (sex = 'Female')
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 327 ----
SELECT
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_0_prior_history_180 AS cohort_start_date,
        date_max_age_150 AS cohort_end_date
      FROM incpresgl1_gdc_
      WHERE (sex = 'Female')
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 328 ----
SELECT COUNT(*) AS n
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_10_prior_history_0 AS cohort_start_date,
        date_max_age_70 AS cohort_end_date
      FROM incpresgl1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 329 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT subject_id
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_10_prior_history_0 AS cohort_start_date,
        date_max_age_70 AS cohort_end_date
      FROM incpresgl1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 330 ----
SELECT
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_10_prior_history_0 AS cohort_start_date,
        date_max_age_70 AS cohort_end_date
      FROM incpresgl1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 331 ----
SELECT COUNT(*) AS n
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_10_prior_history_180 AS cohort_start_date,
        date_max_age_70 AS cohort_end_date
      FROM incpresgl1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 332 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT subject_id
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_10_prior_history_180 AS cohort_start_date,
        date_max_age_70 AS cohort_end_date
      FROM incpresgl1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 333 ----
SELECT
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_10_prior_history_180 AS cohort_start_date,
        date_max_age_70 AS cohort_end_date
      FROM incpresgl1_gdc_
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 334 ----
SELECT COUNT(*) AS n
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_10_prior_history_0 AS cohort_start_date,
        date_max_age_70 AS cohort_end_date
      FROM incpresgl1_gdc_
      WHERE (sex = 'Female')
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 335 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT subject_id
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_10_prior_history_0 AS cohort_start_date,
        date_max_age_70 AS cohort_end_date
      FROM incpresgl1_gdc_
      WHERE (sex = 'Female')
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 336 ----
SELECT
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_10_prior_history_0 AS cohort_start_date,
        date_max_age_70 AS cohort_end_date
      FROM incpresgl1_gdc_
      WHERE (sex = 'Female')
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 337 ----
SELECT COUNT(*) AS n
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_10_prior_history_180 AS cohort_start_date,
        date_max_age_70 AS cohort_end_date
      FROM incpresgl1_gdc_
      WHERE (sex = 'Female')
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 338 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT subject_id
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_10_prior_history_180 AS cohort_start_date,
        date_max_age_70 AS cohort_end_date
      FROM incpresgl1_gdc_
      WHERE (sex = 'Female')
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 339 ----
SELECT
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT q01.*
  FROM (
    SELECT
      subject_id,
      TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
      TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
    FROM (
      SELECT
        person_id AS subject_id,
        date_min_age_10_prior_history_180 AS cohort_start_date,
        date_max_age_70 AS cohort_end_date
      FROM incpresgl1_gdc_
      WHERE (sex = 'Female')
    ) q01
  ) q01
  WHERE (cohort_start_date <= cohort_end_date)
) q01;

-- ---- statement 340 ----
CREATE TABLE main.denominator_typical AS SELECT 1 AS cohort_definition_id, q01.*
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM (
    SELECT
      person_id AS subject_id,
      date_min_age_0_prior_history_0 AS cohort_start_date,
      date_max_age_150 AS cohort_end_date
    FROM incpresgl1_gdc_
  ) q01
) q01
WHERE (cohort_start_date <= cohort_end_date)

UNION ALL

SELECT 2 AS cohort_definition_id, q01.*
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM (
    SELECT
      person_id AS subject_id,
      date_min_age_0_prior_history_180 AS cohort_start_date,
      date_max_age_150 AS cohort_end_date
    FROM incpresgl1_gdc_
  ) q01
) q01
WHERE (cohort_start_date <= cohort_end_date)

UNION ALL

SELECT 3 AS cohort_definition_id, q01.*
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM (
    SELECT
      person_id AS subject_id,
      date_min_age_0_prior_history_0 AS cohort_start_date,
      date_max_age_150 AS cohort_end_date
    FROM incpresgl1_gdc_
    WHERE (sex = 'Female')
  ) q01
) q01
WHERE (cohort_start_date <= cohort_end_date)

UNION ALL

SELECT 4 AS cohort_definition_id, q01.*
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM (
    SELECT
      person_id AS subject_id,
      date_min_age_0_prior_history_180 AS cohort_start_date,
      date_max_age_150 AS cohort_end_date
    FROM incpresgl1_gdc_
    WHERE (sex = 'Female')
  ) q01
) q01
WHERE (cohort_start_date <= cohort_end_date)

UNION ALL

SELECT 5 AS cohort_definition_id, q01.*
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM (
    SELECT
      person_id AS subject_id,
      date_min_age_10_prior_history_0 AS cohort_start_date,
      date_max_age_70 AS cohort_end_date
    FROM incpresgl1_gdc_
  ) q01
) q01
WHERE (cohort_start_date <= cohort_end_date)

UNION ALL

SELECT 6 AS cohort_definition_id, q01.*
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM (
    SELECT
      person_id AS subject_id,
      date_min_age_10_prior_history_180 AS cohort_start_date,
      date_max_age_70 AS cohort_end_date
    FROM incpresgl1_gdc_
  ) q01
) q01
WHERE (cohort_start_date <= cohort_end_date)

UNION ALL

SELECT 7 AS cohort_definition_id, q01.*
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM (
    SELECT
      person_id AS subject_id,
      date_min_age_10_prior_history_0 AS cohort_start_date,
      date_max_age_70 AS cohort_end_date
    FROM incpresgl1_gdc_
    WHERE (sex = 'Female')
  ) q01
) q01
WHERE (cohort_start_date <= cohort_end_date)

UNION ALL

SELECT 8 AS cohort_definition_id, q01.*
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM (
    SELECT
      person_id AS subject_id,
      date_min_age_10_prior_history_180 AS cohort_start_date,
      date_max_age_70 AS cohort_end_date
    FROM incpresgl1_gdc_
    WHERE (sex = 'Female')
  ) q01
) q01
WHERE (cohort_start_date <= cohort_end_date);

-- ---- statement 341 ----
SELECT * FROM denominator_typical WHERE FALSE;

-- ---- statement 342 ----
SELECT *
FROM denominator_typical q01
WHERE (0 = 1);

-- ---- statement 343 ----
DROP TABLE incpresgl1_gdc_;

-- ---- statement 344 ----
DROP TABLE incpresgl1_gdc_cohorts;

-- ---- statement 345 ----
SELECT * FROM denominator_typical_set WHERE FALSE;

-- ---- statement 346 ----
CREATE  TABLE denominator_typical_set AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9,#10,#11 FROM _duckdb_write_view_ajugfzwjql;

-- ---- statement 347 ----
SELECT *
FROM denominator_typical_set q02
WHERE (0 = 1);

-- ---- statement 348 ----
SELECT * FROM denominator_typical_attrition WHERE FALSE;

-- ---- statement 349 ----
CREATE  TABLE denominator_typical_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_bruqybuspb;

-- ---- statement 350 ----
SELECT *
FROM denominator_typical_attrition q03
WHERE (0 = 1);

-- ---- statement 351 ----
SELECT * FROM denominator_typical_codelist WHERE FALSE;

-- ---- statement 352 ----
CREATE  TABLE denominator_typical_codelist AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_zuqkupdxez;

-- ---- statement 353 ----
SELECT *
FROM denominator_typical_codelist q04
WHERE (0 = 1);

-- ---- statement 354 ----
SELECT denominator_typical.*
FROM denominator_typical
LIMIT 1;

-- ---- statement 355 ----
SELECT *
FROM denominator_typical_set;

-- ---- statement 356 ----
SELECT *
FROM denominator_typical_attrition;

-- ---- statement 357 ----
SELECT *
FROM denominator_typical_codelist;

-- ---- statement 358 ----
SELECT codelist_type
FROM denominator_typical_codelist;

-- ---- statement 359 ----
SELECT DISTINCT cohort_definition_id
FROM denominator_typical;

-- ---- statement 360 ----
SELECT DISTINCT cohort_definition_id
FROM denominator_typical_set;

-- ---- statement 361 ----
SELECT DISTINCT cohort_definition_id
FROM denominator_typical_attrition;

-- ---- statement 362 ----
SELECT DISTINCT cohort_definition_id
FROM denominator_typical_codelist;

-- ---- statement 363 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN (cohort_end_date < cohort_start_date) THEN 1 WHEN NOT (cohort_end_date < cohort_start_date) THEN 0 END AS end_before_start
  FROM denominator_typical
) q01
WHERE (end_before_start = 1);

-- ---- statement 364 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN (cohort_end_date >= next_cohort_start_date) THEN 1 WHEN NOT (cohort_end_date >= next_cohort_start_date) THEN 0 END AS overlap
  FROM (
    SELECT
      denominator_typical.*,
      LEAD(cohort_start_date, 1, NULL) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date) AS next_cohort_start_date
    FROM denominator_typical
  ) q01
) q01
WHERE (overlap = 1);

-- ---- statement 365 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN ((cohort_definition_id IS NULL) OR (subject_id IS NULL) OR (cohort_start_date IS NULL) OR (cohort_end_date IS NULL)) THEN 1 WHEN NOT ((cohort_definition_id IS NULL) OR (subject_id IS NULL) OR (cohort_start_date IS NULL) OR (cohort_end_date IS NULL)) THEN 0 END AS missing
  FROM denominator_typical
) q01
WHERE (missing = 1);

-- ---- statement 366 ----
SELECT COUNT(*) AS n
FROM (
  SELECT denominator_typical.*
  FROM denominator_typical
  WHERE NOT EXISTS (
    SELECT 1 FROM (
    SELECT
      denominator_typical.*,
      observation_period_start_date,
      observation_period_end_date
    FROM denominator_typical
    INNER JOIN observation_period
      ON (denominator_typical.subject_id = observation_period.person_id)
) RHS
    WHERE
      (denominator_typical.cohort_definition_id = RHS.cohort_definition_id) AND
      (denominator_typical.subject_id = RHS.subject_id) AND
      (denominator_typical.cohort_start_date = RHS.cohort_start_date) AND
      (denominator_typical.cohort_end_date = RHS.cohort_end_date) AND
      (RHS.cohort_start_date >= RHS.observation_period_start_date AND RHS.cohort_start_date <= RHS.observation_period_end_date AND RHS.cohort_end_date >= RHS.observation_period_start_date AND RHS.cohort_end_date <= RHS.observation_period_end_date)
  )
) q01;

-- ---- statement 367 ----
SELECT COUNT(*) AS n
FROM denominator_typical;

-- ---- statement 368 ----
CREATE TABLE main.bench_outcome AS SELECT
  person_id AS subject_id,
  cohort_definition_id,
  observation_period_start_date AS cohort_start_date,
  observation_period_end_date AS cohort_end_date
FROM (
  SELECT q01.*, 1 AS cohort_definition_id
  FROM (
    SELECT
      LHS.person_id AS person_id,
      observation_period_id,
      observation_period_start_date,
      observation_period_end_date,
      period_type_concept_id
    FROM (
      SELECT person_id
      FROM (
        SELECT q01.*, ROW_NUMBER() OVER (ORDER BY RANDOM()) AS col01
        FROM (
          SELECT DISTINCT person_id
          FROM person
        ) q01
      ) q01
      WHERE (col01 <= 1627)
    ) LHS
    LEFT JOIN observation_period
      ON (LHS.person_id = observation_period.person_id)
  ) q01

  UNION ALL

  SELECT q01.*, 2 AS cohort_definition_id
  FROM (
    SELECT
      LHS.person_id AS person_id,
      observation_period_id,
      observation_period_start_date,
      observation_period_end_date,
      period_type_concept_id
    FROM (
      SELECT person_id
      FROM (
        SELECT q01.*, ROW_NUMBER() OVER (ORDER BY RANDOM()) AS col02
        FROM (
          SELECT DISTINCT person_id
          FROM person
        ) q01
      ) q01
      WHERE (col02 <= 1627)
    ) LHS
    LEFT JOIN observation_period
      ON (LHS.person_id = observation_period.person_id)
  ) q01
) q01
WHERE (NOT((observation_period_start_date IS NULL)) AND NOT((observation_period_end_date IS NULL)));

-- ---- statement 369 ----
SELECT * FROM bench_outcome WHERE FALSE;

-- ---- statement 370 ----
SELECT *
FROM bench_outcome q01
WHERE (0 = 1);

-- ---- statement 371 ----
CREATE TABLE main.og_190_1787233484 AS SELECT
  q01.*,
  CONCAT_WS('', 'cohort_', TRY_CAST(cohort_definition_id AS TEXT)) AS cohort_name
FROM (
  SELECT TRY_CAST(cohort_definition_id AS INTEGER) AS cohort_definition_id
  FROM (
    SELECT DISTINCT cohort_definition_id
    FROM bench_outcome
  ) q01
) q01;

-- ---- statement 372 ----
SELECT * FROM og_190_1787233484 WHERE FALSE;

-- ---- statement 373 ----
SELECT *
FROM og_190_1787233484 q01
WHERE (0 = 1);

-- ---- statement 374 ----
CREATE TABLE main.bench_outcome_set AS SELECT *
FROM og_190_1787233484;

-- ---- statement 375 ----
SELECT * FROM bench_outcome_set WHERE FALSE;

-- ---- statement 376 ----
SELECT *
FROM bench_outcome_set q01
WHERE (0 = 1);

-- ---- statement 377 ----
DROP TABLE og_190_1787233484;

-- ---- statement 378 ----
SELECT
  cohort_definition_id,
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM bench_outcome
GROUP BY cohort_definition_id;

-- ---- statement 379 ----
SELECT cohort_definition_id
FROM bench_outcome_set;

-- ---- statement 380 ----
SELECT * FROM bench_outcome_attrition WHERE FALSE;

-- ---- statement 381 ----
CREATE  TABLE bench_outcome_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_cqpehrfkdx;

-- ---- statement 382 ----
SELECT *
FROM bench_outcome_attrition q01
WHERE (0 = 1);

-- ---- statement 383 ----
SELECT * FROM bench_outcome_codelist WHERE FALSE;

-- ---- statement 384 ----
CREATE  TABLE bench_outcome_codelist AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_ocnuafoueq;

-- ---- statement 385 ----
SELECT *
FROM bench_outcome_codelist q02
WHERE (0 = 1);

-- ---- statement 386 ----
SELECT bench_outcome.*
FROM bench_outcome
LIMIT 1;

-- ---- statement 387 ----
SELECT *
FROM bench_outcome_set;

-- ---- statement 388 ----
SELECT *
FROM bench_outcome_attrition;

-- ---- statement 389 ----
SELECT *
FROM bench_outcome_codelist;

-- ---- statement 390 ----
SELECT codelist_type
FROM bench_outcome_codelist;

-- ---- statement 391 ----
SELECT DISTINCT cohort_definition_id
FROM bench_outcome;

-- ---- statement 392 ----
SELECT DISTINCT cohort_definition_id
FROM bench_outcome_set;

-- ---- statement 393 ----
SELECT DISTINCT cohort_definition_id
FROM bench_outcome_attrition;

-- ---- statement 394 ----
SELECT DISTINCT cohort_definition_id
FROM bench_outcome_codelist;

-- ---- statement 395 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN (cohort_end_date < cohort_start_date) THEN 1 WHEN NOT (cohort_end_date < cohort_start_date) THEN 0 END AS end_before_start
  FROM bench_outcome
) q01
WHERE (end_before_start = 1);

-- ---- statement 396 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN (cohort_end_date >= next_cohort_start_date) THEN 1 WHEN NOT (cohort_end_date >= next_cohort_start_date) THEN 0 END AS overlap
  FROM (
    SELECT
      bench_outcome.*,
      LEAD(cohort_start_date, 1, NULL) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date) AS next_cohort_start_date
    FROM bench_outcome
  ) q01
) q01
WHERE (overlap = 1);

-- ---- statement 397 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN ((cohort_definition_id IS NULL) OR (subject_id IS NULL) OR (cohort_start_date IS NULL) OR (cohort_end_date IS NULL)) THEN 1 WHEN NOT ((cohort_definition_id IS NULL) OR (subject_id IS NULL) OR (cohort_start_date IS NULL) OR (cohort_end_date IS NULL)) THEN 0 END AS missing
  FROM bench_outcome
) q01
WHERE (missing = 1);

-- ---- statement 398 ----
SELECT COUNT(*) AS n
FROM (
  SELECT bench_outcome.*
  FROM bench_outcome
  WHERE NOT EXISTS (
    SELECT 1 FROM (
    SELECT
      cohort_definition_id,
      subject_id,
      cohort_start_date,
      cohort_end_date,
      observation_period_start_date,
      observation_period_end_date
    FROM bench_outcome
    INNER JOIN observation_period
      ON (bench_outcome.subject_id = observation_period.person_id)
) RHS
    WHERE
      (bench_outcome.cohort_definition_id = RHS.cohort_definition_id) AND
      (bench_outcome.subject_id = RHS.subject_id) AND
      (bench_outcome.cohort_start_date = RHS.cohort_start_date) AND
      (bench_outcome.cohort_end_date = RHS.cohort_end_date) AND
      (RHS.cohort_start_date >= RHS.observation_period_start_date AND RHS.cohort_start_date <= RHS.observation_period_end_date AND RHS.cohort_end_date >= RHS.observation_period_start_date AND RHS.cohort_end_date <= RHS.observation_period_end_date)
  )
) q01;

-- ---- statement 399 ----
SELECT COUNT(*) AS n
FROM (
  SELECT denominator_typical.*
  FROM denominator_typical
  WHERE (cohort_definition_id IN (1, 2, 3, 4, 5, 6, 7, 8))
  LIMIT 1
) q01;

-- ---- statement 400 ----
SELECT LHS.*, outcome_start_date, outcome_end_date
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM denominator_typical
  WHERE (cohort_definition_id = 1)
) LHS
LEFT JOIN (
  SELECT
    subject_id,
    cohort_start_date AS outcome_start_date,
    cohort_end_date AS outcome_end_date
  FROM bench_outcome
  WHERE (cohort_definition_id = 1)
) RHS
  ON (LHS.subject_id = RHS.subject_id);

-- ---- statement 401 ----
SELECT LHS.*, outcome_start_date, outcome_end_date
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM denominator_typical
  WHERE (cohort_definition_id = 2)
) LHS
LEFT JOIN (
  SELECT
    subject_id,
    cohort_start_date AS outcome_start_date,
    cohort_end_date AS outcome_end_date
  FROM bench_outcome
  WHERE (cohort_definition_id = 2)
) RHS
  ON (LHS.subject_id = RHS.subject_id);

-- ---- statement 402 ----
SELECT LHS.*, outcome_start_date, outcome_end_date
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM denominator_typical
  WHERE (cohort_definition_id = 3)
) LHS
LEFT JOIN (
  SELECT
    subject_id,
    cohort_start_date AS outcome_start_date,
    cohort_end_date AS outcome_end_date
  FROM bench_outcome
  WHERE (cohort_definition_id = 2)
) RHS
  ON (LHS.subject_id = RHS.subject_id);

-- ---- statement 403 ----
SELECT LHS.*, outcome_start_date, outcome_end_date
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM denominator_typical
  WHERE (cohort_definition_id = 4)
) LHS
LEFT JOIN (
  SELECT
    subject_id,
    cohort_start_date AS outcome_start_date,
    cohort_end_date AS outcome_end_date
  FROM bench_outcome
  WHERE (cohort_definition_id = 2)
) RHS
  ON (LHS.subject_id = RHS.subject_id);

-- ---- statement 404 ----
SELECT LHS.*, outcome_start_date, outcome_end_date
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM denominator_typical
  WHERE (cohort_definition_id = 5)
) LHS
LEFT JOIN (
  SELECT
    subject_id,
    cohort_start_date AS outcome_start_date,
    cohort_end_date AS outcome_end_date
  FROM bench_outcome
  WHERE (cohort_definition_id = 2)
) RHS
  ON (LHS.subject_id = RHS.subject_id);

-- ---- statement 405 ----
SELECT LHS.*, outcome_start_date, outcome_end_date
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM denominator_typical
  WHERE (cohort_definition_id = 6)
) LHS
LEFT JOIN (
  SELECT
    subject_id,
    cohort_start_date AS outcome_start_date,
    cohort_end_date AS outcome_end_date
  FROM bench_outcome
  WHERE (cohort_definition_id = 2)
) RHS
  ON (LHS.subject_id = RHS.subject_id);

-- ---- statement 406 ----
SELECT LHS.*, outcome_start_date, outcome_end_date
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM denominator_typical
  WHERE (cohort_definition_id = 7)
) LHS
LEFT JOIN (
  SELECT
    subject_id,
    cohort_start_date AS outcome_start_date,
    cohort_end_date AS outcome_end_date
  FROM bench_outcome
  WHERE (cohort_definition_id = 2)
) RHS
  ON (LHS.subject_id = RHS.subject_id);

-- ---- statement 407 ----
SELECT LHS.*, outcome_start_date, outcome_end_date
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM denominator_typical
  WHERE (cohort_definition_id = 8)
) LHS
LEFT JOIN (
  SELECT
    subject_id,
    cohort_start_date AS outcome_start_date,
    cohort_end_date AS outcome_end_date
  FROM bench_outcome
  WHERE (cohort_definition_id = 2)
) RHS
  ON (LHS.subject_id = RHS.subject_id);

-- ---- statement 408 ----
SELECT LHS.*, outcome_start_date, outcome_end_date
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM denominator_typical
  WHERE (cohort_definition_id = 2)
) LHS
LEFT JOIN (
  SELECT
    subject_id,
    cohort_start_date AS outcome_start_date,
    cohort_end_date AS outcome_end_date
  FROM bench_outcome
  WHERE (cohort_definition_id = 1)
) RHS
  ON (LHS.subject_id = RHS.subject_id);

-- ---- statement 409 ----
SELECT LHS.*, outcome_start_date, outcome_end_date
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM denominator_typical
  WHERE (cohort_definition_id = 3)
) LHS
LEFT JOIN (
  SELECT
    subject_id,
    cohort_start_date AS outcome_start_date,
    cohort_end_date AS outcome_end_date
  FROM bench_outcome
  WHERE (cohort_definition_id = 1)
) RHS
  ON (LHS.subject_id = RHS.subject_id);

-- ---- statement 410 ----
SELECT LHS.*, outcome_start_date, outcome_end_date
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM denominator_typical
  WHERE (cohort_definition_id = 4)
) LHS
LEFT JOIN (
  SELECT
    subject_id,
    cohort_start_date AS outcome_start_date,
    cohort_end_date AS outcome_end_date
  FROM bench_outcome
  WHERE (cohort_definition_id = 1)
) RHS
  ON (LHS.subject_id = RHS.subject_id);

-- ---- statement 411 ----
SELECT LHS.*, outcome_start_date, outcome_end_date
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM denominator_typical
  WHERE (cohort_definition_id = 5)
) LHS
LEFT JOIN (
  SELECT
    subject_id,
    cohort_start_date AS outcome_start_date,
    cohort_end_date AS outcome_end_date
  FROM bench_outcome
  WHERE (cohort_definition_id = 1)
) RHS
  ON (LHS.subject_id = RHS.subject_id);

-- ---- statement 412 ----
SELECT LHS.*, outcome_start_date, outcome_end_date
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM denominator_typical
  WHERE (cohort_definition_id = 6)
) LHS
LEFT JOIN (
  SELECT
    subject_id,
    cohort_start_date AS outcome_start_date,
    cohort_end_date AS outcome_end_date
  FROM bench_outcome
  WHERE (cohort_definition_id = 1)
) RHS
  ON (LHS.subject_id = RHS.subject_id);

-- ---- statement 413 ----
SELECT LHS.*, outcome_start_date, outcome_end_date
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM denominator_typical
  WHERE (cohort_definition_id = 7)
) LHS
LEFT JOIN (
  SELECT
    subject_id,
    cohort_start_date AS outcome_start_date,
    cohort_end_date AS outcome_end_date
  FROM bench_outcome
  WHERE (cohort_definition_id = 1)
) RHS
  ON (LHS.subject_id = RHS.subject_id);

-- ---- statement 414 ----
SELECT LHS.*, outcome_start_date, outcome_end_date
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM denominator_typical
  WHERE (cohort_definition_id = 8)
) LHS
LEFT JOIN (
  SELECT
    subject_id,
    cohort_start_date AS outcome_start_date,
    cohort_end_date AS outcome_end_date
  FROM bench_outcome
  WHERE (cohort_definition_id = 1)
) RHS
  ON (LHS.subject_id = RHS.subject_id);

-- ---- statement 415 ----
SELECT LHS.*, outcome_start_date, outcome_end_date
FROM (
  SELECT
    subject_id,
    TRY_CAST(cohort_start_date AS DATE) AS cohort_start_date,
    TRY_CAST(cohort_end_date AS DATE) AS cohort_end_date
  FROM denominator_typical
  WHERE (cohort_definition_id = 1)
) LHS
LEFT JOIN (
  SELECT
    subject_id,
    cohort_start_date AS outcome_start_date,
    cohort_end_date AS outcome_end_date
  FROM bench_outcome
  WHERE (cohort_definition_id = 2)
) RHS
  ON (LHS.subject_id = RHS.subject_id);

-- ---- statement 416 ----
CREATE TABLE main.pudkv_inc_inc_1 AS SELECT LHS.*, cohort_start_date, cohort_end_date
FROM (
  SELECT
    cohort_definition_id AS outcome_cohort_id,
    subject_id,
    cohort_start_date AS outcome_start_date,
    cohort_end_date AS outcome_end_date
  FROM bench_outcome
  WHERE (cohort_definition_id IN (1, 2))
) LHS
INNER JOIN (
  SELECT DISTINCT subject_id, cohort_start_date, cohort_end_date
  FROM denominator_typical
  WHERE (cohort_definition_id IN (1, 2, 3, 4, 5, 6, 7, 8))
) RHS
  ON (LHS.subject_id = RHS.subject_id);

-- ---- statement 417 ----
SELECT * FROM pudkv_inc_inc_1 WHERE FALSE;

-- ---- statement 418 ----
SELECT *
FROM pudkv_inc_inc_1 q01
WHERE (0 = 1);

-- ---- statement 419 ----
CREATE TABLE main.pudkv_inc_inc_2 AS SELECT pudkv_inc_inc_1.*
FROM pudkv_inc_inc_1
WHERE (outcome_start_date < cohort_start_date);

-- ---- statement 420 ----
SELECT * FROM pudkv_inc_inc_2 WHERE FALSE;

-- ---- statement 421 ----
SELECT *
FROM pudkv_inc_inc_2 q01
WHERE (0 = 1);

-- ---- statement 422 ----
SELECT pudkv_inc_inc_2.*
FROM pudkv_inc_inc_2
LIMIT 1;

-- ---- statement 423 ----
CREATE TABLE main.mwuqt_temp_table AS SELECT
  outcome_cohort_id,
  subject_id,
  outcome_start_date,
  outcome_end_date,
  cohort_start_date,
  cohort_end_date
FROM (
  SELECT
    pudkv_inc_inc_2.*,
    MAX(outcome_start_date) OVER (PARTITION BY subject_id, cohort_start_date, outcome_cohort_id) AS col01
  FROM pudkv_inc_inc_2
) q01
WHERE (outcome_start_date = col01);

-- ---- statement 424 ----
SELECT * FROM mwuqt_temp_table WHERE FALSE;

-- ---- statement 425 ----
SELECT *
FROM mwuqt_temp_table q01
WHERE (0 = 1);

-- ---- statement 426 ----
DROP TABLE pudkv_inc_inc_2;

-- ---- statement 427 ----
CREATE TABLE main.pudkv_inc_inc_2 AS SELECT *
FROM mwuqt_temp_table;

-- ---- statement 428 ----
DROP TABLE mwuqt_temp_table;

-- ---- statement 429 ----
CREATE TABLE main.jivny_temp_table AS SELECT *
FROM pudkv_inc_inc_2

UNION ALL

SELECT pudkv_inc_inc_1.*
FROM pudkv_inc_inc_1
WHERE
  (outcome_start_date >= cohort_start_date) AND
  (outcome_start_date <= cohort_end_date);

-- ---- statement 430 ----
SELECT * FROM jivny_temp_table WHERE FALSE;

-- ---- statement 431 ----
SELECT *
FROM jivny_temp_table q01
WHERE (0 = 1);

-- ---- statement 432 ----
CREATE TABLE main.pudkv_inc_inc_2 AS SELECT *
FROM jivny_temp_table;

-- ---- statement 433 ----
DROP TABLE jivny_temp_table;

-- ---- statement 434 ----
CREATE TABLE main.pudkv_inc_inc_3 AS SELECT
  pudkv_inc_inc_2.*,
  ROW_NUMBER() OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, outcome_cohort_id ORDER BY outcome_start_date) AS "index"
FROM pudkv_inc_inc_2;

-- ---- statement 435 ----
SELECT * FROM pudkv_inc_inc_3 WHERE FALSE;

-- ---- statement 436 ----
SELECT *
FROM pudkv_inc_inc_3 q01
WHERE (0 = 1);

-- ---- statement 437 ----
CREATE TABLE main.pudkv_inc_inc_4 AS SELECT
  COALESCE(pudkv_inc_inc_3.outcome_cohort_id, RHS.outcome_cohort_id) AS outcome_cohort_id,
  COALESCE(pudkv_inc_inc_3.subject_id, RHS.subject_id) AS subject_id,
  outcome_start_date,
  COALESCE(pudkv_inc_inc_3.cohort_start_date, RHS.cohort_start_date) AS cohort_start_date,
  COALESCE(pudkv_inc_inc_3.cohort_end_date, RHS.cohort_end_date) AS cohort_end_date,
  outcome_prev_end_date
FROM pudkv_inc_inc_3
FULL JOIN (
  SELECT
    outcome_cohort_id,
    subject_id,
    outcome_end_date AS outcome_prev_end_date,
    cohort_start_date,
    cohort_end_date,
    "index" + 1.0 AS "index"
  FROM pudkv_inc_inc_3
) RHS
  ON (
    pudkv_inc_inc_3.subject_id = RHS.subject_id AND
    pudkv_inc_inc_3.cohort_start_date = RHS.cohort_start_date AND
    pudkv_inc_inc_3.cohort_end_date = RHS.cohort_end_date AND
    pudkv_inc_inc_3.outcome_cohort_id = RHS.outcome_cohort_id AND
    pudkv_inc_inc_3."index" = RHS."index"
  );

-- ---- statement 438 ----
SELECT * FROM pudkv_inc_inc_4 WHERE FALSE;

-- ---- statement 439 ----
SELECT *
FROM pudkv_inc_inc_4 q01
WHERE (0 = 1);

-- ---- statement 440 ----
CREATE TABLE main.pudkv_inc_inc_5a AS SELECT subject_id, cohort_start_date, cohort_end_date
FROM denominator_typical
WHERE (cohort_definition_id = 1);

-- ---- statement 441 ----
SELECT * FROM pudkv_inc_inc_5a WHERE FALSE;

-- ---- statement 442 ----
SELECT *
FROM pudkv_inc_inc_5a q01
WHERE (0 = 1);

-- ---- statement 443 ----
SELECT COUNT(*) AS n
FROM pudkv_inc_inc_5a;

-- ---- statement 444 ----
SELECT COUNT(*) AS n
FROM (
  SELECT DISTINCT subject_id
  FROM pudkv_inc_inc_5a
) q01;

-- ---- statement 445 ----
CREATE TABLE main.pudkv_inc_inc_5b AS SELECT pudkv_inc_inc_5a.*, outcome_start_date, outcome_prev_end_date
FROM pudkv_inc_inc_5a
LEFT JOIN (
  SELECT
    subject_id,
    outcome_start_date,
    cohort_start_date,
    cohort_end_date,
    outcome_prev_end_date
  FROM pudkv_inc_inc_4
  WHERE (outcome_cohort_id = 1)
) RHS
  ON (
    pudkv_inc_inc_5a.subject_id = RHS.subject_id AND
    pudkv_inc_inc_5a.cohort_start_date = RHS.cohort_start_date AND
    pudkv_inc_inc_5a.cohort_end_date = RHS.cohort_end_date
  );

-- ---- statement 446 ----
SELECT * FROM pudkv_inc_inc_5b WHERE FALSE;

-- ---- statement 447 ----
SELECT *
FROM pudkv_inc_inc_5b q01
WHERE (0 = 1);

-- ---- statement 448 ----
SELECT COUNT(*) AS n
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    COALESCE(outcome_start_date, cohort_end_date) AS cohort_end_date,
    outcome_start_date,
    outcome_prev_end_date
  FROM pudkv_inc_inc_5b
  WHERE (NOT((outcome_start_date IS NULL)) OR NOT((outcome_prev_end_date IS NULL)))
  LIMIT 10
) q01;

-- ---- statement 449 ----
SELECT pudkv_inc_inc_5b.*
FROM pudkv_inc_inc_5b
WHERE ((outcome_start_date IS NULL) AND (outcome_prev_end_date IS NULL))

UNION ALL

SELECT
  subject_id,
  cohort_start_date,
  CASE WHEN (NOT((outcome_start_date IS NULL))) THEN outcome_start_date WHEN NOT (NOT((outcome_start_date IS NULL))) THEN cohort_end_date END AS cohort_end_date,
  outcome_start_date,
  outcome_prev_end_date
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    COALESCE(outcome_start_date, cohort_end_date) AS cohort_end_date,
    outcome_start_date,
    outcome_prev_end_date
  FROM pudkv_inc_inc_5b
  WHERE (NOT((outcome_start_date IS NULL)) OR NOT((outcome_prev_end_date IS NULL)))
) q01
WHERE ((outcome_prev_end_date IS NULL) AND cohort_start_date <= cohort_end_date);

-- ---- statement 450 ----
DROP TABLE pudkv_inc_inc_5a;

-- ---- statement 451 ----
CREATE TABLE main.pudkv_inc_inc_5a AS SELECT subject_id, cohort_start_date, cohort_end_date
FROM denominator_typical
WHERE (cohort_definition_id = 2);

-- ---- statement 452 ----
DROP TABLE pudkv_inc_inc_5b;

-- ---- statement 453 ----
CREATE TABLE main.pudkv_inc_inc_5b AS SELECT pudkv_inc_inc_5a.*, outcome_start_date, outcome_prev_end_date
FROM pudkv_inc_inc_5a
LEFT JOIN (
  SELECT
    subject_id,
    outcome_start_date,
    cohort_start_date,
    cohort_end_date,
    outcome_prev_end_date
  FROM pudkv_inc_inc_4
  WHERE (outcome_cohort_id = 2)
) RHS
  ON (
    pudkv_inc_inc_5a.subject_id = RHS.subject_id AND
    pudkv_inc_inc_5a.cohort_start_date = RHS.cohort_start_date AND
    pudkv_inc_inc_5a.cohort_end_date = RHS.cohort_end_date
  );

-- ---- statement 454 ----
CREATE TABLE main.pudkv_inc_inc_5a AS SELECT subject_id, cohort_start_date, cohort_end_date
FROM denominator_typical
WHERE (cohort_definition_id = 3);

-- ---- statement 455 ----
CREATE TABLE main.pudkv_inc_inc_5a AS SELECT subject_id, cohort_start_date, cohort_end_date
FROM denominator_typical
WHERE (cohort_definition_id = 4);

-- ---- statement 456 ----
CREATE TABLE main.pudkv_inc_inc_5a AS SELECT subject_id, cohort_start_date, cohort_end_date
FROM denominator_typical
WHERE (cohort_definition_id = 5);

-- ---- statement 457 ----
CREATE TABLE main.pudkv_inc_inc_5a AS SELECT subject_id, cohort_start_date, cohort_end_date
FROM denominator_typical
WHERE (cohort_definition_id = 6);

-- ---- statement 458 ----
CREATE TABLE main.pudkv_inc_inc_5a AS SELECT subject_id, cohort_start_date, cohort_end_date
FROM denominator_typical
WHERE (cohort_definition_id = 7);

-- ---- statement 459 ----
CREATE TABLE main.pudkv_inc_inc_5a AS SELECT subject_id, cohort_start_date, cohort_end_date
FROM denominator_typical
WHERE (cohort_definition_id = 8);

-- ---- statement 460 ----
DROP TABLE pudkv_inc_inc_1;

-- ---- statement 461 ----
DROP TABLE pudkv_inc_inc_3;

-- ---- statement 462 ----
DROP TABLE pudkv_inc_inc_4;

-- ---- statement 463 ----
SELECT COUNT(*) AS n
FROM person;

-- ---- statement 464 ----
SELECT MIN(observation_period_start_date) AS db_min_obs_start
FROM observation_period;

-- ---- statement 465 ----
SELECT MAX(observation_period_end_date) AS max_observation_end
FROM observation_period;

-- ---- statement 466 ----
DROP TABLE denominator_typical;

-- ---- statement 467 ----
DROP TABLE denominator_typical_attrition;

-- ---- statement 468 ----
DROP TABLE denominator_typical_codelist;

-- ---- statement 469 ----
DROP TABLE denominator_typical_set;

-- ---- statement 470 ----
DROP TABLE bench_outcome;

-- ---- statement 471 ----
DROP TABLE bench_outcome_attrition;

-- ---- statement 472 ----
DROP TABLE bench_outcome_codelist;

-- ---- statement 473 ----
DROP TABLE bench_outcome_set;
