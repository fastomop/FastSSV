-- CohortSurvival runtime SQL (483 unique statements captured from a duckdb Eunomia CDM via capture_runtime_sql.R; duckdb dialect)

-- ---- statement 1 ----
SELECT *
FROM study_cohorts_set;

-- ---- statement 2 ----
SELECT cohort_definition_id, COUNT(*) AS number_records
FROM study_cohorts
GROUP BY cohort_definition_id;

-- ---- statement 3 ----
SELECT cohort_definition_id
FROM study_cohorts
WHERE (cohort_definition_id = 2);

-- ---- statement 4 ----
SELECT cohort_start_date
FROM study_cohorts
WHERE (cohort_definition_id = 2)
LIMIT 1;

-- ---- statement 5 ----
SELECT table_name FROM information_schema.tables WHERE table_schema = 'main';

-- ---- statement 6 ----
CREATE TABLE main.og_068_1787232986 AS SELECT DISTINCT subject_id, cohort_start_date
FROM study_cohorts
WHERE (cohort_definition_id = 2);

-- ---- statement 7 ----
SELECT * FROM og_068_1787232986 WHERE FALSE;

-- ---- statement 8 ----
SELECT *
FROM og_068_1787232986 q01
WHERE (0 = 1);

-- ---- statement 9 ----
CREATE TABLE main.xmncb_temp_table AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, end_date) AS INTEGER) AS days_to_exit
FROM (
  SELECT
    og_068_1787232986.*,
    observation_period_start_date AS start_date,
    observation_period_end_date AS end_date
  FROM og_068_1787232986
  INNER JOIN observation_period
    ON (og_068_1787232986.subject_id = observation_period.person_id)
) q01
WHERE (start_date <= cohort_start_date AND end_date >= cohort_start_date);

-- ---- statement 10 ----
SELECT * FROM xmncb_temp_table WHERE FALSE;

-- ---- statement 11 ----
SELECT *
FROM xmncb_temp_table q01
WHERE (0 = 1);

-- ---- statement 12 ----
DROP TABLE og_068_1787232986;

-- ---- statement 13 ----
CREATE TABLE main.og_068_1787232986 AS SELECT *
FROM xmncb_temp_table;

-- ---- statement 14 ----
DROP TABLE xmncb_temp_table;

-- ---- statement 15 ----
SELECT * FROM og_069_1787232986 WHERE FALSE;

-- ---- statement 16 ----
CREATE TEMPORARY TABLE 
og_069_1787232986 AS
SELECT LHS.*, days_to_exit
FROM (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE (cohort_definition_id = 2)
) LHS
LEFT JOIN og_068_1787232986
  ON (
    LHS.subject_id = og_068_1787232986.subject_id AND
    LHS.cohort_start_date = og_068_1787232986.cohort_start_date
  );

-- ---- statement 17 ----
SELECT cohort_definition_id
FROM study_cohorts
LIMIT 1;

-- ---- statement 18 ----
SELECT * FROM tmp_010_og_071_1787232986 WHERE FALSE;

-- ---- statement 19 ----
CREATE  TABLE tmp_010_og_071_1787232986 AS SELECT #1,#2 FROM _duckdb_write_view_cscknnmyai;

-- ---- statement 20 ----
SELECT *
FROM tmp_010_og_071_1787232986 q01
WHERE (0 = 1);

-- ---- statement 21 ----
CREATE TABLE main.tmp_010_og_072_1787232986 AS SELECT
  LHS.*,
  observation_period_start_date AS id_ufw,
  observation_period_end_date AS id_eby
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM og_069_1787232986
) LHS
INNER JOIN observation_period
  ON (LHS.subject_id = observation_period.person_id);

-- ---- statement 22 ----
SELECT * FROM tmp_010_og_072_1787232986 WHERE FALSE;

-- ---- statement 23 ----
SELECT *
FROM tmp_010_og_072_1787232986 q01
WHERE (0 = 1);

-- ---- statement 24 ----
CREATE TABLE main.tmp_010_og_073_1787232986 AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_ufw) AS INTEGER) AS id_ufw,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_eby) AS INTEGER) AS id_eby
FROM tmp_010_og_072_1787232986
WHERE (cohort_start_date >= id_ufw AND cohort_start_date <= id_eby);

-- ---- statement 25 ----
SELECT * FROM tmp_010_og_073_1787232986 WHERE FALSE;

-- ---- statement 26 ----
SELECT *
FROM tmp_010_og_073_1787232986 q01
WHERE (0 = 1);

-- ---- statement 27 ----
CREATE TABLE main.tmp_010_og_074_1787232986 AS SELECT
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
        FROM og_069_1787232986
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
      INNER JOIN tmp_010_og_071_1787232986
        ON (study_cohorts.cohort_definition_id = tmp_010_og_071_1787232986.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 28 ----
SELECT * FROM tmp_010_og_074_1787232986 WHERE FALSE;

-- ---- statement 29 ----
SELECT *
FROM tmp_010_og_074_1787232986 q01
WHERE (0 = 1);

-- ---- statement 30 ----
CREATE TABLE main.tmp_010_og_075_1787232986 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_010_og_074_1787232986
WHERE ("start" <= -1.0);

-- ---- statement 31 ----
SELECT * FROM tmp_010_og_075_1787232986 WHERE FALSE;

-- ---- statement 32 ----
SELECT *
FROM tmp_010_og_075_1787232986 q01
WHERE (0 = 1);

-- ---- statement 33 ----
CREATE TABLE main.tmp_010_og_076_1787232986 AS SELECT q01.*, 'minf_to_m1' AS window_name
FROM (
  SELECT q01.*, 1.0 AS flag
  FROM (
    SELECT DISTINCT subject_id, index_date, id_name
    FROM tmp_010_og_075_1787232986
  ) q01
) q01;

-- ---- statement 34 ----
SELECT * FROM tmp_010_og_076_1787232986 WHERE FALSE;

-- ---- statement 35 ----
SELECT *
FROM tmp_010_og_076_1787232986 q01
WHERE (0 = 1);

-- ---- statement 36 ----
SELECT DISTINCT id_name, window_name
FROM tmp_010_og_076_1787232986;

-- ---- statement 37 ----
CREATE TABLE main.tmp_010_og_077_1787232986 AS SELECT
  subject_id,
  index_date AS cohort_start_date,
  MAX(CASE WHEN (id_name = 'gibleed' AND window_name = 'minf_to_m1') THEN flag WHEN NOT (id_name = 'gibleed' AND window_name = 'minf_to_m1') THEN 0.0 END) AS event_in_washout
FROM tmp_010_og_076_1787232986
GROUP BY subject_id, index_date;

-- ---- statement 38 ----
SELECT * FROM tmp_010_og_077_1787232986 WHERE FALSE;

-- ---- statement 39 ----
SELECT *
FROM tmp_010_og_077_1787232986 q01
WHERE (0 = 1);

-- ---- statement 40 ----
CREATE TABLE main.tmp_010_og_078_1787232986 AS SELECT og_069_1787232986.*, event_in_washout
FROM og_069_1787232986
LEFT JOIN tmp_010_og_077_1787232986
  ON (
    og_069_1787232986.subject_id = tmp_010_og_077_1787232986.subject_id AND
    og_069_1787232986.cohort_start_date = tmp_010_og_077_1787232986.cohort_start_date
  );

-- ---- statement 41 ----
SELECT * FROM tmp_010_og_078_1787232986 WHERE FALSE;

-- ---- statement 42 ----
SELECT *
FROM tmp_010_og_078_1787232986 q01
WHERE (0 = 1);

-- ---- statement 43 ----
CREATE TABLE main.tmp_010_og_079_1787232986 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  days_to_exit,
  CASE WHEN ((event_in_washout IS NULL)) THEN 0.0 WHEN NOT ((event_in_washout IS NULL)) THEN event_in_washout END AS event_in_washout
FROM tmp_010_og_078_1787232986;

-- ---- statement 44 ----
SELECT * FROM tmp_010_og_079_1787232986 WHERE FALSE;

-- ---- statement 45 ----
SELECT *
FROM tmp_010_og_079_1787232986 q01
WHERE (0 = 1);

-- ---- statement 46 ----
SELECT * FROM og_070_1787232986 WHERE FALSE;

-- ---- statement 47 ----
CREATE TEMPORARY TABLE 
og_070_1787232986 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  days_to_exit,
  CASE WHEN (id_ufw <= -1.0) THEN event_in_washout WHEN NOT (id_ufw <= -1.0) THEN NULL END AS event_in_washout
FROM (
  SELECT tmp_010_og_079_1787232986.*, id_ufw, id_eby
  FROM tmp_010_og_079_1787232986
  LEFT JOIN tmp_010_og_073_1787232986
    ON (
      tmp_010_og_079_1787232986.subject_id = tmp_010_og_073_1787232986.subject_id AND
      tmp_010_og_079_1787232986.cohort_start_date = tmp_010_og_073_1787232986.cohort_start_date
    )
) q01;

-- ---- statement 48 ----
DROP TABLE tmp_010_og_071_1787232986;

-- ---- statement 49 ----
DROP TABLE tmp_010_og_072_1787232986;

-- ---- statement 50 ----
DROP TABLE tmp_010_og_073_1787232986;

-- ---- statement 51 ----
DROP TABLE tmp_010_og_074_1787232986;

-- ---- statement 52 ----
DROP TABLE tmp_010_og_075_1787232986;

-- ---- statement 53 ----
DROP TABLE tmp_010_og_076_1787232986;

-- ---- statement 54 ----
DROP TABLE tmp_010_og_077_1787232986;

-- ---- statement 55 ----
DROP TABLE tmp_010_og_078_1787232986;

-- ---- statement 56 ----
DROP TABLE tmp_010_og_079_1787232986;

-- ---- statement 57 ----
SELECT * FROM tmp_011_og_081_1787232986 WHERE FALSE;

-- ---- statement 58 ----
CREATE  TABLE tmp_011_og_081_1787232986 AS SELECT #1,#2 FROM _duckdb_write_view_ozgafzzhtq;

-- ---- statement 59 ----
SELECT *
FROM tmp_011_og_081_1787232986 q01
WHERE (0 = 1);

-- ---- statement 60 ----
CREATE TABLE main.tmp_011_og_082_1787232986 AS SELECT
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
        FROM og_070_1787232986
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
      INNER JOIN tmp_011_og_081_1787232986
        ON (study_cohorts.cohort_definition_id = tmp_011_og_081_1787232986.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 61 ----
SELECT * FROM tmp_011_og_082_1787232986 WHERE FALSE;

-- ---- statement 62 ----
SELECT *
FROM tmp_011_og_082_1787232986 q01
WHERE (0 = 1);

-- ---- statement 63 ----
CREATE TABLE main.tmp_011_og_083_1787232986 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_011_og_082_1787232986
WHERE ("end" >= 0.0);

-- ---- statement 64 ----
SELECT * FROM tmp_011_og_083_1787232986 WHERE FALSE;

-- ---- statement 65 ----
SELECT *
FROM tmp_011_og_083_1787232986 q01
WHERE (0 = 1);

-- ---- statement 66 ----
CREATE TABLE main.tmp_011_og_084_1787232987 AS SELECT q01.*, '0_to_inf' AS window_name
FROM (
  SELECT subject_id, index_date, id_name, MIN("start") AS "days"
  FROM tmp_011_og_083_1787232986
  GROUP BY subject_id, index_date, id_name
) q01;

-- ---- statement 67 ----
SELECT * FROM tmp_011_og_084_1787232987 WHERE FALSE;

-- ---- statement 68 ----
SELECT *
FROM tmp_011_og_084_1787232987 q01
WHERE (0 = 1);

-- ---- statement 69 ----
SELECT DISTINCT id_name, window_name
FROM tmp_011_og_084_1787232987;

-- ---- statement 70 ----
CREATE TABLE main.tmp_011_og_085_1787232987 AS SELECT og_070_1787232986.*, days_to_event
FROM og_070_1787232986
LEFT JOIN (
  SELECT
    subject_id,
    index_date AS cohort_start_date,
    MAX(CASE WHEN (id_name = 'gibleed' AND window_name = '0_to_inf') THEN "days" END) AS days_to_event
  FROM (
    SELECT subject_id, index_date, "days", id_name, window_name
    FROM tmp_011_og_084_1787232987
  ) q01
  GROUP BY subject_id, index_date
) RHS
  ON (
    og_070_1787232986.subject_id = RHS.subject_id AND
    og_070_1787232986.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 71 ----
SELECT * FROM tmp_011_og_085_1787232987 WHERE FALSE;

-- ---- statement 72 ----
SELECT *
FROM tmp_011_og_085_1787232987 q01
WHERE (0 = 1);

-- ---- statement 73 ----
SELECT * FROM og_080_1787232986 WHERE FALSE;

-- ---- statement 74 ----
CREATE TEMPORARY TABLE 
og_080_1787232986 AS
SELECT *
FROM tmp_011_og_085_1787232987;

-- ---- statement 75 ----
DROP TABLE tmp_011_og_081_1787232986;

-- ---- statement 76 ----
DROP TABLE tmp_011_og_082_1787232986;

-- ---- statement 77 ----
DROP TABLE tmp_011_og_083_1787232986;

-- ---- statement 78 ----
DROP TABLE tmp_011_og_084_1787232987;

-- ---- statement 79 ----
DROP TABLE tmp_011_og_085_1787232987;

-- ---- statement 80 ----
SELECT * FROM og_086_1787232987 WHERE FALSE;

-- ---- statement 81 ----
CREATE TEMPORARY TABLE 
og_086_1787232987 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  days_to_exit,
  CASE WHEN (NOT((event_in_washout IS NULL)) AND event_in_washout = 1.0) THEN NULL WHEN NOT (NOT((event_in_washout IS NULL)) AND event_in_washout = 1.0) THEN status END AS status,
  CASE WHEN (NOT((event_in_washout IS NULL)) AND event_in_washout = 1.0) THEN NULL WHEN NOT (NOT((event_in_washout IS NULL)) AND event_in_washout = 1.0) THEN "time" END AS "time"
FROM (
  SELECT
    q01.*,
    CASE WHEN (status = 1.0) THEN days_to_event WHEN NOT (status = 1.0) THEN days_to_exit END AS "time"
  FROM (
    SELECT
      q01.*,
      CASE WHEN (NOT((days_to_event IS NULL))) THEN 1.0 WHEN NOT (NOT((days_to_event IS NULL))) THEN 0.0 END AS status
    FROM (
      SELECT
        cohort_definition_id,
        subject_id,
        cohort_start_date,
        cohort_end_date,
        days_to_exit,
        event_in_washout,
        TRY_CAST(days_to_event AS DOUBLE) AS days_to_event
      FROM og_080_1787232986
    ) q01
  ) q01
) q01;

-- ---- statement 82 ----
CREATE TABLE main.og_087_1787232987 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  days_to_exit,
  status AS outcome_status,
  "time" AS outcome_time
FROM og_086_1787232987;

-- ---- statement 83 ----
SELECT * FROM og_087_1787232987 WHERE FALSE;

-- ---- statement 84 ----
SELECT *
FROM og_087_1787232987 q01
WHERE (0 = 1);

-- ---- statement 85 ----
CREATE TABLE main.og_088_1787232987 AS SELECT og_087_1787232987.*
FROM og_087_1787232987
WHERE (NOT((outcome_time IS NULL)) AND NOT((outcome_status IS NULL)));

-- ---- statement 86 ----
SELECT * FROM og_088_1787232987 WHERE FALSE;

-- ---- statement 87 ----
SELECT *
FROM og_088_1787232987 q01
WHERE (0 = 1);

-- ---- statement 88 ----
SELECT *
FROM study_cohorts_attrition;

-- ---- statement 89 ----
SELECT
  cohort_definition_id,
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT og_088_1787232987.*
  FROM og_088_1787232987
  WHERE (cohort_definition_id IN (1, 2, 3, 4))
) q01
GROUP BY cohort_definition_id;

-- ---- statement 90 ----
SELECT cohort_name
FROM study_cohorts_set;

-- ---- statement 91 ----
SELECT study_cohorts_set.*
FROM study_cohorts_set
LIMIT 1;

-- ---- statement 92 ----
CREATE TABLE main.og_089_1787232987 AS SELECT *
FROM study_cohorts_set;

-- ---- statement 93 ----
SELECT * FROM og_089_1787232987 WHERE FALSE;

-- ---- statement 94 ----
SELECT *
FROM og_089_1787232987 q01
WHERE (0 = 1);

-- ---- statement 95 ----
CREATE TABLE main.og_088_1787232987_set AS SELECT *
FROM og_089_1787232987;

-- ---- statement 96 ----
SELECT * FROM og_088_1787232987_set WHERE FALSE;

-- ---- statement 97 ----
SELECT *
FROM og_088_1787232987_set q01
WHERE (0 = 1);

-- ---- statement 98 ----
DROP TABLE og_089_1787232987;

-- ---- statement 99 ----
SELECT * FROM og_088_1787232987_attrition WHERE FALSE;

-- ---- statement 100 ----
CREATE  TABLE og_088_1787232987_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9,#10,#11,#12 FROM _duckdb_write_view_fdjvsnbhrt;

-- ---- statement 101 ----
SELECT *
FROM og_088_1787232987_attrition q02
WHERE (0 = 1);

-- ---- statement 102 ----
SELECT study_cohorts_codelist.*
FROM study_cohorts_codelist
LIMIT 1;

-- ---- statement 103 ----
CREATE TABLE main.og_090_1787232987 AS SELECT *
FROM study_cohorts_codelist;

-- ---- statement 104 ----
SELECT * FROM og_090_1787232987 WHERE FALSE;

-- ---- statement 105 ----
SELECT *
FROM og_090_1787232987 q01
WHERE (0 = 1);

-- ---- statement 106 ----
CREATE TABLE main.og_088_1787232987_codelist AS SELECT *
FROM og_090_1787232987;

-- ---- statement 107 ----
SELECT * FROM og_088_1787232987_codelist WHERE FALSE;

-- ---- statement 108 ----
SELECT *
FROM og_088_1787232987_codelist q01
WHERE (0 = 1);

-- ---- statement 109 ----
DROP TABLE og_090_1787232987;

-- ---- statement 110 ----
SELECT og_088_1787232987.*
FROM og_088_1787232987
LIMIT 1;

-- ---- statement 111 ----
SELECT *
FROM og_088_1787232987_set;

-- ---- statement 112 ----
SELECT *
FROM og_088_1787232987_attrition;

-- ---- statement 113 ----
SELECT *
FROM og_088_1787232987_codelist;

-- ---- statement 114 ----
SELECT codelist_type
FROM og_088_1787232987_codelist;

-- ---- statement 115 ----
SELECT DISTINCT cohort_definition_id
FROM og_088_1787232987;

-- ---- statement 116 ----
SELECT DISTINCT cohort_definition_id
FROM og_088_1787232987_set;

-- ---- statement 117 ----
SELECT DISTINCT cohort_definition_id
FROM og_088_1787232987_attrition;

-- ---- statement 118 ----
SELECT DISTINCT cohort_definition_id
FROM og_088_1787232987_codelist;

-- ---- statement 119 ----
SELECT
  cohort_definition_id,
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT og_088_1787232987.*
  FROM og_088_1787232987
  WHERE (outcome_time >= 1.0) AND (cohort_definition_id IN (1, 2, 3, 4))
) q01
GROUP BY cohort_definition_id;

-- ---- statement 120 ----
SELECT cohort_name
FROM og_088_1787232987_set;

-- ---- statement 121 ----
SELECT og_088_1787232987_set.*
FROM og_088_1787232987_set
LIMIT 1;

-- ---- statement 122 ----
CREATE TABLE main.og_091_1787232987 AS SELECT *
FROM og_088_1787232987_set;

-- ---- statement 123 ----
SELECT * FROM og_091_1787232987 WHERE FALSE;

-- ---- statement 124 ----
SELECT *
FROM og_091_1787232987 q01
WHERE (0 = 1);

-- ---- statement 125 ----
DROP TABLE og_088_1787232987_set;

-- ---- statement 126 ----
CREATE TABLE main.og_088_1787232987_set AS SELECT *
FROM og_091_1787232987;

-- ---- statement 127 ----
DROP TABLE og_091_1787232987;

-- ---- statement 128 ----
DROP TABLE og_088_1787232987_attrition;

-- ---- statement 129 ----
CREATE  TABLE og_088_1787232987_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9,#10,#11,#12 FROM _duckdb_write_view_jbqerimwpr;

-- ---- statement 130 ----
SELECT og_088_1787232987_codelist.*
FROM og_088_1787232987_codelist
LIMIT 1;

-- ---- statement 131 ----
CREATE TABLE main.og_092_1787232987 AS SELECT *
FROM og_088_1787232987_codelist;

-- ---- statement 132 ----
SELECT * FROM og_092_1787232987 WHERE FALSE;

-- ---- statement 133 ----
SELECT *
FROM og_092_1787232987 q01
WHERE (0 = 1);

-- ---- statement 134 ----
DROP TABLE og_088_1787232987_codelist;

-- ---- statement 135 ----
CREATE TABLE main.og_088_1787232987_codelist AS SELECT *
FROM og_092_1787232987;

-- ---- statement 136 ----
DROP TABLE og_092_1787232987;

-- ---- statement 137 ----
SELECT og_088_1787232987.*
FROM og_088_1787232987
WHERE (outcome_time >= 1.0)
LIMIT 1;

-- ---- statement 138 ----
SELECT DISTINCT cohort_definition_id
FROM og_088_1787232987
WHERE (outcome_time >= 1.0);

-- ---- statement 139 ----
SELECT og_088_1787232987.*
FROM og_088_1787232987
WHERE (outcome_time >= 1.0);

-- ---- statement 140 ----
SELECT
  og_088_1787232987_attrition.*,
  'sinusitis' AS target_cohort,
  'gibleed' AS outcome
FROM og_088_1787232987_attrition;

-- ---- statement 141 ----
CREATE TABLE main.og_217_1787233362 AS SELECT DISTINCT subject_id, cohort_start_date
FROM study_cohorts
WHERE (cohort_definition_id = 2);

-- ---- statement 142 ----
SELECT * FROM og_217_1787233362 WHERE FALSE;

-- ---- statement 143 ----
SELECT *
FROM og_217_1787233362 q01
WHERE (0 = 1);

-- ---- statement 144 ----
CREATE TABLE main.fksdi_temp_table AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, end_date) AS INTEGER) AS days_to_exit
FROM (
  SELECT
    og_217_1787233362.*,
    observation_period_start_date AS start_date,
    observation_period_end_date AS end_date
  FROM og_217_1787233362
  INNER JOIN observation_period
    ON (og_217_1787233362.subject_id = observation_period.person_id)
) q01
WHERE (start_date <= cohort_start_date AND end_date >= cohort_start_date);

-- ---- statement 145 ----
SELECT cohort_definition_id
FROM study_cohorts;

-- ---- statement 146 ----
CREATE TABLE main.og_119_1787233475 AS SELECT DISTINCT subject_id, cohort_start_date
FROM study_cohorts
WHERE (cohort_definition_id = 2);

-- ---- statement 147 ----
SELECT * FROM og_119_1787233475 WHERE FALSE;

-- ---- statement 148 ----
SELECT *
FROM og_119_1787233475 q01
WHERE (0 = 1);

-- ---- statement 149 ----
CREATE TABLE main.jyuns_temp_table AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, end_date) AS INTEGER) AS days_to_exit
FROM (
  SELECT
    og_119_1787233475.*,
    observation_period_start_date AS start_date,
    observation_period_end_date AS end_date
  FROM og_119_1787233475
  INNER JOIN observation_period
    ON (og_119_1787233475.subject_id = observation_period.person_id)
) q01
WHERE (start_date <= cohort_start_date AND end_date >= cohort_start_date);

-- ---- statement 150 ----
SELECT * FROM jyuns_temp_table WHERE FALSE;

-- ---- statement 151 ----
SELECT *
FROM jyuns_temp_table q01
WHERE (0 = 1);

-- ---- statement 152 ----
DROP TABLE og_119_1787233475;

-- ---- statement 153 ----
CREATE TABLE main.og_119_1787233475 AS SELECT *
FROM jyuns_temp_table;

-- ---- statement 154 ----
DROP TABLE jyuns_temp_table;

-- ---- statement 155 ----
SELECT * FROM og_120_1787233475 WHERE FALSE;

-- ---- statement 156 ----
CREATE TEMPORARY TABLE 
og_120_1787233475 AS
SELECT LHS.*, days_to_exit
FROM (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE (cohort_definition_id = 2)
) LHS
LEFT JOIN og_119_1787233475
  ON (
    LHS.subject_id = og_119_1787233475.subject_id AND
    LHS.cohort_start_date = og_119_1787233475.cohort_start_date
  );

-- ---- statement 157 ----
SELECT * FROM tmp_019_og_122_1787233475 WHERE FALSE;

-- ---- statement 158 ----
CREATE  TABLE tmp_019_og_122_1787233475 AS SELECT #1,#2 FROM _duckdb_write_view_yxcxzcyxci;

-- ---- statement 159 ----
SELECT *
FROM tmp_019_og_122_1787233475 q01
WHERE (0 = 1);

-- ---- statement 160 ----
CREATE TABLE main.tmp_019_og_123_1787233475 AS SELECT
  LHS.*,
  observation_period_start_date AS id_lyd,
  observation_period_end_date AS id_rto
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM og_120_1787233475
) LHS
INNER JOIN observation_period
  ON (LHS.subject_id = observation_period.person_id);

-- ---- statement 161 ----
SELECT * FROM tmp_019_og_123_1787233475 WHERE FALSE;

-- ---- statement 162 ----
SELECT *
FROM tmp_019_og_123_1787233475 q01
WHERE (0 = 1);

-- ---- statement 163 ----
CREATE TABLE main.tmp_019_og_124_1787233475 AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_lyd) AS INTEGER) AS id_lyd,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_rto) AS INTEGER) AS id_rto
FROM tmp_019_og_123_1787233475
WHERE (cohort_start_date >= id_lyd AND cohort_start_date <= id_rto);

-- ---- statement 164 ----
SELECT * FROM tmp_019_og_124_1787233475 WHERE FALSE;

-- ---- statement 165 ----
SELECT *
FROM tmp_019_og_124_1787233475 q01
WHERE (0 = 1);

-- ---- statement 166 ----
CREATE TABLE main.tmp_019_og_125_1787233475 AS SELECT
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
        FROM og_120_1787233475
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
      INNER JOIN tmp_019_og_122_1787233475
        ON (study_cohorts.cohort_definition_id = tmp_019_og_122_1787233475.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 167 ----
SELECT * FROM tmp_019_og_125_1787233475 WHERE FALSE;

-- ---- statement 168 ----
SELECT *
FROM tmp_019_og_125_1787233475 q01
WHERE (0 = 1);

-- ---- statement 169 ----
CREATE TABLE main.tmp_019_og_126_1787233475 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_019_og_125_1787233475
WHERE ("start" <= -1.0);

-- ---- statement 170 ----
SELECT * FROM tmp_019_og_126_1787233475 WHERE FALSE;

-- ---- statement 171 ----
SELECT *
FROM tmp_019_og_126_1787233475 q01
WHERE (0 = 1);

-- ---- statement 172 ----
CREATE TABLE main.tmp_019_og_127_1787233475 AS SELECT q01.*, 'minf_to_m1' AS window_name
FROM (
  SELECT q01.*, 1.0 AS flag
  FROM (
    SELECT DISTINCT subject_id, index_date, id_name
    FROM tmp_019_og_126_1787233475
  ) q01
) q01;

-- ---- statement 173 ----
SELECT * FROM tmp_019_og_127_1787233475 WHERE FALSE;

-- ---- statement 174 ----
SELECT *
FROM tmp_019_og_127_1787233475 q01
WHERE (0 = 1);

-- ---- statement 175 ----
SELECT DISTINCT id_name, window_name
FROM tmp_019_og_127_1787233475;

-- ---- statement 176 ----
CREATE TABLE main.tmp_019_og_128_1787233475 AS SELECT
  subject_id,
  index_date AS cohort_start_date,
  MAX(CASE WHEN (id_name = 'gibleed' AND window_name = 'minf_to_m1') THEN flag WHEN NOT (id_name = 'gibleed' AND window_name = 'minf_to_m1') THEN 0.0 END) AS event_in_washout
FROM tmp_019_og_127_1787233475
GROUP BY subject_id, index_date;

-- ---- statement 177 ----
SELECT * FROM tmp_019_og_128_1787233475 WHERE FALSE;

-- ---- statement 178 ----
SELECT *
FROM tmp_019_og_128_1787233475 q01
WHERE (0 = 1);

-- ---- statement 179 ----
CREATE TABLE main.tmp_019_og_129_1787233475 AS SELECT og_120_1787233475.*, event_in_washout
FROM og_120_1787233475
LEFT JOIN tmp_019_og_128_1787233475
  ON (
    og_120_1787233475.subject_id = tmp_019_og_128_1787233475.subject_id AND
    og_120_1787233475.cohort_start_date = tmp_019_og_128_1787233475.cohort_start_date
  );

-- ---- statement 180 ----
SELECT * FROM tmp_019_og_129_1787233475 WHERE FALSE;

-- ---- statement 181 ----
SELECT *
FROM tmp_019_og_129_1787233475 q01
WHERE (0 = 1);

-- ---- statement 182 ----
CREATE TABLE main.tmp_019_og_130_1787233475 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  days_to_exit,
  CASE WHEN ((event_in_washout IS NULL)) THEN 0.0 WHEN NOT ((event_in_washout IS NULL)) THEN event_in_washout END AS event_in_washout
FROM tmp_019_og_129_1787233475;

-- ---- statement 183 ----
SELECT * FROM tmp_019_og_130_1787233475 WHERE FALSE;

-- ---- statement 184 ----
SELECT *
FROM tmp_019_og_130_1787233475 q01
WHERE (0 = 1);

-- ---- statement 185 ----
SELECT * FROM og_121_1787233475 WHERE FALSE;

-- ---- statement 186 ----
CREATE TEMPORARY TABLE 
og_121_1787233475 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  days_to_exit,
  CASE WHEN (id_lyd <= -1.0) THEN event_in_washout WHEN NOT (id_lyd <= -1.0) THEN NULL END AS event_in_washout
FROM (
  SELECT tmp_019_og_130_1787233475.*, id_lyd, id_rto
  FROM tmp_019_og_130_1787233475
  LEFT JOIN tmp_019_og_124_1787233475
    ON (
      tmp_019_og_130_1787233475.subject_id = tmp_019_og_124_1787233475.subject_id AND
      tmp_019_og_130_1787233475.cohort_start_date = tmp_019_og_124_1787233475.cohort_start_date
    )
) q01;

-- ---- statement 187 ----
DROP TABLE tmp_019_og_122_1787233475;

-- ---- statement 188 ----
DROP TABLE tmp_019_og_123_1787233475;

-- ---- statement 189 ----
DROP TABLE tmp_019_og_124_1787233475;

-- ---- statement 190 ----
DROP TABLE tmp_019_og_125_1787233475;

-- ---- statement 191 ----
DROP TABLE tmp_019_og_126_1787233475;

-- ---- statement 192 ----
DROP TABLE tmp_019_og_127_1787233475;

-- ---- statement 193 ----
DROP TABLE tmp_019_og_128_1787233475;

-- ---- statement 194 ----
DROP TABLE tmp_019_og_129_1787233475;

-- ---- statement 195 ----
DROP TABLE tmp_019_og_130_1787233475;

-- ---- statement 196 ----
SELECT * FROM tmp_020_og_132_1787233475 WHERE FALSE;

-- ---- statement 197 ----
CREATE  TABLE tmp_020_og_132_1787233475 AS SELECT #1,#2 FROM _duckdb_write_view_luyynqgdsa;

-- ---- statement 198 ----
SELECT *
FROM tmp_020_og_132_1787233475 q01
WHERE (0 = 1);

-- ---- statement 199 ----
CREATE TABLE main.tmp_020_og_133_1787233475 AS SELECT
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
        FROM og_121_1787233475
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
      INNER JOIN tmp_020_og_132_1787233475
        ON (study_cohorts.cohort_definition_id = tmp_020_og_132_1787233475.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 200 ----
SELECT * FROM tmp_020_og_133_1787233475 WHERE FALSE;

-- ---- statement 201 ----
SELECT *
FROM tmp_020_og_133_1787233475 q01
WHERE (0 = 1);

-- ---- statement 202 ----
CREATE TABLE main.tmp_020_og_134_1787233476 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_020_og_133_1787233475
WHERE ("end" >= 0.0);

-- ---- statement 203 ----
SELECT * FROM tmp_020_og_134_1787233476 WHERE FALSE;

-- ---- statement 204 ----
SELECT *
FROM tmp_020_og_134_1787233476 q01
WHERE (0 = 1);

-- ---- statement 205 ----
CREATE TABLE main.tmp_020_og_135_1787233476 AS SELECT q01.*, '0_to_inf' AS window_name
FROM (
  SELECT subject_id, index_date, id_name, MIN("start") AS "days"
  FROM tmp_020_og_134_1787233476
  GROUP BY subject_id, index_date, id_name
) q01;

-- ---- statement 206 ----
SELECT * FROM tmp_020_og_135_1787233476 WHERE FALSE;

-- ---- statement 207 ----
SELECT *
FROM tmp_020_og_135_1787233476 q01
WHERE (0 = 1);

-- ---- statement 208 ----
SELECT DISTINCT id_name, window_name
FROM tmp_020_og_135_1787233476;

-- ---- statement 209 ----
CREATE TABLE main.tmp_020_og_136_1787233476 AS SELECT og_121_1787233475.*, days_to_event
FROM og_121_1787233475
LEFT JOIN (
  SELECT
    subject_id,
    index_date AS cohort_start_date,
    MAX(CASE WHEN (id_name = 'gibleed' AND window_name = '0_to_inf') THEN "days" END) AS days_to_event
  FROM (
    SELECT subject_id, index_date, "days", id_name, window_name
    FROM tmp_020_og_135_1787233476
  ) q01
  GROUP BY subject_id, index_date
) RHS
  ON (
    og_121_1787233475.subject_id = RHS.subject_id AND
    og_121_1787233475.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 210 ----
SELECT * FROM tmp_020_og_136_1787233476 WHERE FALSE;

-- ---- statement 211 ----
SELECT *
FROM tmp_020_og_136_1787233476 q01
WHERE (0 = 1);

-- ---- statement 212 ----
SELECT * FROM og_131_1787233475 WHERE FALSE;

-- ---- statement 213 ----
CREATE TEMPORARY TABLE 
og_131_1787233475 AS
SELECT *
FROM tmp_020_og_136_1787233476;

-- ---- statement 214 ----
DROP TABLE tmp_020_og_132_1787233475;

-- ---- statement 215 ----
DROP TABLE tmp_020_og_133_1787233475;

-- ---- statement 216 ----
DROP TABLE tmp_020_og_134_1787233476;

-- ---- statement 217 ----
DROP TABLE tmp_020_og_135_1787233476;

-- ---- statement 218 ----
DROP TABLE tmp_020_og_136_1787233476;

-- ---- statement 219 ----
SELECT * FROM og_137_1787233476 WHERE FALSE;

-- ---- statement 220 ----
CREATE TEMPORARY TABLE 
og_137_1787233476 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  days_to_exit,
  CASE WHEN (NOT((event_in_washout IS NULL)) AND event_in_washout = 1.0) THEN NULL WHEN NOT (NOT((event_in_washout IS NULL)) AND event_in_washout = 1.0) THEN status END AS status,
  CASE WHEN (NOT((event_in_washout IS NULL)) AND event_in_washout = 1.0) THEN NULL WHEN NOT (NOT((event_in_washout IS NULL)) AND event_in_washout = 1.0) THEN "time" END AS "time"
FROM (
  SELECT
    q01.*,
    CASE WHEN (status = 1.0) THEN days_to_event WHEN NOT (status = 1.0) THEN days_to_exit END AS "time"
  FROM (
    SELECT
      q01.*,
      CASE WHEN (NOT((days_to_event IS NULL))) THEN 1.0 WHEN NOT (NOT((days_to_event IS NULL))) THEN 0.0 END AS status
    FROM (
      SELECT
        cohort_definition_id,
        subject_id,
        cohort_start_date,
        cohort_end_date,
        days_to_exit,
        event_in_washout,
        TRY_CAST(days_to_event AS DOUBLE) AS days_to_event
      FROM og_131_1787233475
    ) q01
  ) q01
) q01;

-- ---- statement 221 ----
CREATE TABLE main.og_138_1787233476 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  days_to_exit,
  status AS outcome_status,
  "time" AS outcome_time
FROM og_137_1787233476;

-- ---- statement 222 ----
SELECT * FROM og_138_1787233476 WHERE FALSE;

-- ---- statement 223 ----
SELECT *
FROM og_138_1787233476 q01
WHERE (0 = 1);

-- ---- statement 224 ----
SELECT cohort_definition_id
FROM og_138_1787233476;

-- ---- statement 225 ----
SELECT cohort_start_date
FROM og_138_1787233476
LIMIT 1;

-- ---- statement 226 ----
CREATE TABLE main.og_139_1787233476 AS SELECT DISTINCT subject_id, cohort_start_date
FROM og_138_1787233476;

-- ---- statement 227 ----
SELECT * FROM og_139_1787233476 WHERE FALSE;

-- ---- statement 228 ----
SELECT *
FROM og_139_1787233476 q01
WHERE (0 = 1);

-- ---- statement 229 ----
CREATE TABLE main.osevw_temp_table AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, end_date) AS INTEGER) AS days_to_exit
FROM (
  SELECT
    og_139_1787233476.*,
    observation_period_start_date AS start_date,
    observation_period_end_date AS end_date
  FROM og_139_1787233476
  INNER JOIN observation_period
    ON (og_139_1787233476.subject_id = observation_period.person_id)
) q01
WHERE (start_date <= cohort_start_date AND end_date >= cohort_start_date);

-- ---- statement 230 ----
SELECT * FROM osevw_temp_table WHERE FALSE;

-- ---- statement 231 ----
SELECT *
FROM osevw_temp_table q01
WHERE (0 = 1);

-- ---- statement 232 ----
DROP TABLE og_139_1787233476;

-- ---- statement 233 ----
CREATE TABLE main.og_139_1787233476 AS SELECT *
FROM osevw_temp_table;

-- ---- statement 234 ----
DROP TABLE osevw_temp_table;

-- ---- statement 235 ----
SELECT * FROM og_140_1787233476 WHERE FALSE;

-- ---- statement 236 ----
CREATE TEMPORARY TABLE 
og_140_1787233476 AS
SELECT
  cohort_definition_id,
  og_138_1787233476.subject_id AS subject_id,
  og_138_1787233476.cohort_start_date AS cohort_start_date,
  cohort_end_date,
  outcome_status,
  outcome_time,
  og_139_1787233476.days_to_exit AS days_to_exit
FROM og_138_1787233476
LEFT JOIN og_139_1787233476
  ON (
    og_138_1787233476.subject_id = og_139_1787233476.subject_id AND
    og_138_1787233476.cohort_start_date = og_139_1787233476.cohort_start_date
  );

-- ---- statement 237 ----
SELECT * FROM tmp_021_og_142_1787233476 WHERE FALSE;

-- ---- statement 238 ----
CREATE  TABLE tmp_021_og_142_1787233476 AS SELECT #1,#2 FROM _duckdb_write_view_uthwdllssu;

-- ---- statement 239 ----
SELECT *
FROM tmp_021_og_142_1787233476 q01
WHERE (0 = 1);

-- ---- statement 240 ----
CREATE TABLE main.tmp_021_og_143_1787233476 AS SELECT
  LHS.*,
  observation_period_start_date AS id_srd,
  observation_period_end_date AS id_tdu
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM og_140_1787233476
) LHS
INNER JOIN observation_period
  ON (LHS.subject_id = observation_period.person_id);

-- ---- statement 241 ----
SELECT * FROM tmp_021_og_143_1787233476 WHERE FALSE;

-- ---- statement 242 ----
SELECT *
FROM tmp_021_og_143_1787233476 q01
WHERE (0 = 1);

-- ---- statement 243 ----
CREATE TABLE main.tmp_021_og_144_1787233476 AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_srd) AS INTEGER) AS id_srd,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_tdu) AS INTEGER) AS id_tdu
FROM tmp_021_og_143_1787233476
WHERE (cohort_start_date >= id_srd AND cohort_start_date <= id_tdu);

-- ---- statement 244 ----
SELECT * FROM tmp_021_og_144_1787233476 WHERE FALSE;

-- ---- statement 245 ----
SELECT *
FROM tmp_021_og_144_1787233476 q01
WHERE (0 = 1);

-- ---- statement 246 ----
CREATE TABLE main.tmp_021_og_145_1787233476 AS SELECT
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
        FROM og_140_1787233476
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
      INNER JOIN tmp_021_og_142_1787233476
        ON (study_cohorts.cohort_definition_id = tmp_021_og_142_1787233476.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 247 ----
SELECT * FROM tmp_021_og_145_1787233476 WHERE FALSE;

-- ---- statement 248 ----
SELECT *
FROM tmp_021_og_145_1787233476 q01
WHERE (0 = 1);

-- ---- statement 249 ----
CREATE TABLE main.tmp_021_og_146_1787233476 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_021_og_145_1787233476
WHERE ("start" <= -1.0);

-- ---- statement 250 ----
SELECT * FROM tmp_021_og_146_1787233476 WHERE FALSE;

-- ---- statement 251 ----
SELECT *
FROM tmp_021_og_146_1787233476 q01
WHERE (0 = 1);

-- ---- statement 252 ----
CREATE TABLE main.tmp_021_og_147_1787233476 AS SELECT q01.*, 'minf_to_m1' AS window_name
FROM (
  SELECT q01.*, 1.0 AS flag
  FROM (
    SELECT DISTINCT subject_id, index_date, id_name
    FROM tmp_021_og_146_1787233476
  ) q01
) q01;

-- ---- statement 253 ----
SELECT * FROM tmp_021_og_147_1787233476 WHERE FALSE;

-- ---- statement 254 ----
SELECT *
FROM tmp_021_og_147_1787233476 q01
WHERE (0 = 1);

-- ---- statement 255 ----
SELECT DISTINCT id_name, window_name
FROM tmp_021_og_147_1787233476;

-- ---- statement 256 ----
CREATE TABLE main.tmp_021_og_148_1787233476 AS SELECT
  subject_id,
  index_date AS cohort_start_date,
  MAX(CASE WHEN (id_name = 'amoxicillin' AND window_name = 'minf_to_m1') THEN flag WHEN NOT (id_name = 'amoxicillin' AND window_name = 'minf_to_m1') THEN 0.0 END) AS event_in_washout
FROM tmp_021_og_147_1787233476
GROUP BY subject_id, index_date;

-- ---- statement 257 ----
SELECT * FROM tmp_021_og_148_1787233476 WHERE FALSE;

-- ---- statement 258 ----
SELECT *
FROM tmp_021_og_148_1787233476 q01
WHERE (0 = 1);

-- ---- statement 259 ----
CREATE TABLE main.tmp_021_og_149_1787233476 AS SELECT og_140_1787233476.*, event_in_washout
FROM og_140_1787233476
LEFT JOIN tmp_021_og_148_1787233476
  ON (
    og_140_1787233476.subject_id = tmp_021_og_148_1787233476.subject_id AND
    og_140_1787233476.cohort_start_date = tmp_021_og_148_1787233476.cohort_start_date
  );

-- ---- statement 260 ----
SELECT * FROM tmp_021_og_149_1787233476 WHERE FALSE;

-- ---- statement 261 ----
SELECT *
FROM tmp_021_og_149_1787233476 q01
WHERE (0 = 1);

-- ---- statement 262 ----
CREATE TABLE main.tmp_021_og_150_1787233476 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  outcome_status,
  outcome_time,
  days_to_exit,
  CASE WHEN ((event_in_washout IS NULL)) THEN 0.0 WHEN NOT ((event_in_washout IS NULL)) THEN event_in_washout END AS event_in_washout
FROM tmp_021_og_149_1787233476;

-- ---- statement 263 ----
SELECT * FROM tmp_021_og_150_1787233476 WHERE FALSE;

-- ---- statement 264 ----
SELECT *
FROM tmp_021_og_150_1787233476 q01
WHERE (0 = 1);

-- ---- statement 265 ----
SELECT * FROM og_141_1787233476 WHERE FALSE;

-- ---- statement 266 ----
CREATE TEMPORARY TABLE 
og_141_1787233476 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  outcome_status,
  outcome_time,
  days_to_exit,
  CASE WHEN (id_srd <= -1.0) THEN event_in_washout WHEN NOT (id_srd <= -1.0) THEN NULL END AS event_in_washout
FROM (
  SELECT tmp_021_og_150_1787233476.*, id_srd, id_tdu
  FROM tmp_021_og_150_1787233476
  LEFT JOIN tmp_021_og_144_1787233476
    ON (
      tmp_021_og_150_1787233476.subject_id = tmp_021_og_144_1787233476.subject_id AND
      tmp_021_og_150_1787233476.cohort_start_date = tmp_021_og_144_1787233476.cohort_start_date
    )
) q01;

-- ---- statement 267 ----
DROP TABLE tmp_021_og_142_1787233476;

-- ---- statement 268 ----
DROP TABLE tmp_021_og_143_1787233476;

-- ---- statement 269 ----
DROP TABLE tmp_021_og_144_1787233476;

-- ---- statement 270 ----
DROP TABLE tmp_021_og_145_1787233476;

-- ---- statement 271 ----
DROP TABLE tmp_021_og_146_1787233476;

-- ---- statement 272 ----
DROP TABLE tmp_021_og_147_1787233476;

-- ---- statement 273 ----
DROP TABLE tmp_021_og_148_1787233476;

-- ---- statement 274 ----
DROP TABLE tmp_021_og_149_1787233476;

-- ---- statement 275 ----
DROP TABLE tmp_021_og_150_1787233476;

-- ---- statement 276 ----
SELECT * FROM tmp_022_og_152_1787233476 WHERE FALSE;

-- ---- statement 277 ----
CREATE  TABLE tmp_022_og_152_1787233476 AS SELECT #1,#2 FROM _duckdb_write_view_nebibpkpdu;

-- ---- statement 278 ----
SELECT *
FROM tmp_022_og_152_1787233476 q01
WHERE (0 = 1);

-- ---- statement 279 ----
CREATE TABLE main.tmp_022_og_153_1787233476 AS SELECT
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
        FROM og_141_1787233476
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
      INNER JOIN tmp_022_og_152_1787233476
        ON (study_cohorts.cohort_definition_id = tmp_022_og_152_1787233476.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 280 ----
SELECT * FROM tmp_022_og_153_1787233476 WHERE FALSE;

-- ---- statement 281 ----
SELECT *
FROM tmp_022_og_153_1787233476 q01
WHERE (0 = 1);

-- ---- statement 282 ----
CREATE TABLE main.tmp_022_og_154_1787233476 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_022_og_153_1787233476
WHERE ("end" >= 0.0);

-- ---- statement 283 ----
SELECT * FROM tmp_022_og_154_1787233476 WHERE FALSE;

-- ---- statement 284 ----
SELECT *
FROM tmp_022_og_154_1787233476 q01
WHERE (0 = 1);

-- ---- statement 285 ----
CREATE TABLE main.tmp_022_og_155_1787233476 AS SELECT q01.*, '0_to_inf' AS window_name
FROM (
  SELECT subject_id, index_date, id_name, MIN("start") AS "days"
  FROM tmp_022_og_154_1787233476
  GROUP BY subject_id, index_date, id_name
) q01;

-- ---- statement 286 ----
SELECT * FROM tmp_022_og_155_1787233476 WHERE FALSE;

-- ---- statement 287 ----
SELECT *
FROM tmp_022_og_155_1787233476 q01
WHERE (0 = 1);

-- ---- statement 288 ----
SELECT DISTINCT id_name, window_name
FROM tmp_022_og_155_1787233476;

-- ---- statement 289 ----
CREATE TABLE main.tmp_022_og_156_1787233476 AS SELECT og_141_1787233476.*, days_to_event
FROM og_141_1787233476
LEFT JOIN (
  SELECT
    subject_id,
    index_date AS cohort_start_date,
    MAX(CASE WHEN (id_name = 'amoxicillin' AND window_name = '0_to_inf') THEN "days" END) AS days_to_event
  FROM (
    SELECT subject_id, index_date, "days", id_name, window_name
    FROM tmp_022_og_155_1787233476
  ) q01
  GROUP BY subject_id, index_date
) RHS
  ON (
    og_141_1787233476.subject_id = RHS.subject_id AND
    og_141_1787233476.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 290 ----
SELECT * FROM tmp_022_og_156_1787233476 WHERE FALSE;

-- ---- statement 291 ----
SELECT *
FROM tmp_022_og_156_1787233476 q01
WHERE (0 = 1);

-- ---- statement 292 ----
SELECT * FROM og_151_1787233476 WHERE FALSE;

-- ---- statement 293 ----
CREATE TEMPORARY TABLE 
og_151_1787233476 AS
SELECT *
FROM tmp_022_og_156_1787233476;

-- ---- statement 294 ----
DROP TABLE tmp_022_og_152_1787233476;

-- ---- statement 295 ----
DROP TABLE tmp_022_og_153_1787233476;

-- ---- statement 296 ----
DROP TABLE tmp_022_og_154_1787233476;

-- ---- statement 297 ----
DROP TABLE tmp_022_og_155_1787233476;

-- ---- statement 298 ----
DROP TABLE tmp_022_og_156_1787233476;

-- ---- statement 299 ----
SELECT * FROM og_157_1787233477 WHERE FALSE;

-- ---- statement 300 ----
CREATE TEMPORARY TABLE 
og_157_1787233477 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  outcome_status,
  outcome_time,
  days_to_exit,
  CASE WHEN (NOT((event_in_washout IS NULL)) AND event_in_washout = 1.0) THEN NULL WHEN NOT (NOT((event_in_washout IS NULL)) AND event_in_washout = 1.0) THEN status END AS status,
  CASE WHEN (NOT((event_in_washout IS NULL)) AND event_in_washout = 1.0) THEN NULL WHEN NOT (NOT((event_in_washout IS NULL)) AND event_in_washout = 1.0) THEN "time" END AS "time"
FROM (
  SELECT
    q01.*,
    CASE WHEN (status = 1.0) THEN days_to_event WHEN NOT (status = 1.0) THEN days_to_exit END AS "time"
  FROM (
    SELECT
      q01.*,
      CASE WHEN (NOT((days_to_event IS NULL))) THEN 1.0 WHEN NOT (NOT((days_to_event IS NULL))) THEN 0.0 END AS status
    FROM (
      SELECT
        cohort_definition_id,
        subject_id,
        cohort_start_date,
        cohort_end_date,
        outcome_status,
        outcome_time,
        days_to_exit,
        event_in_washout,
        TRY_CAST(days_to_event AS DOUBLE) AS days_to_event
      FROM og_151_1787233476
    ) q01
  ) q01
) q01;

-- ---- statement 301 ----
CREATE TABLE main.og_158_1787233477 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  outcome_status,
  outcome_time,
  days_to_exit,
  status AS competing_risk_status,
  "time" AS competing_risk_time
FROM og_157_1787233477;

-- ---- statement 302 ----
SELECT * FROM og_158_1787233477 WHERE FALSE;

-- ---- statement 303 ----
SELECT *
FROM og_158_1787233477 q01
WHERE (0 = 1);

-- ---- statement 304 ----
CREATE TABLE main.og_159_1787233477 AS SELECT og_158_1787233477.*
FROM og_158_1787233477
WHERE (NOT((outcome_time IS NULL)) AND NOT((outcome_status IS NULL)));

-- ---- statement 305 ----
SELECT * FROM og_159_1787233477 WHERE FALSE;

-- ---- statement 306 ----
SELECT *
FROM og_159_1787233477 q01
WHERE (0 = 1);

-- ---- statement 307 ----
SELECT
  cohort_definition_id,
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT og_159_1787233477.*
  FROM og_159_1787233477
  WHERE (cohort_definition_id IN (1, 2, 3, 4))
) q01
GROUP BY cohort_definition_id;

-- ---- statement 308 ----
CREATE TABLE main.og_160_1787233477 AS SELECT *
FROM study_cohorts_set;

-- ---- statement 309 ----
SELECT * FROM og_160_1787233477 WHERE FALSE;

-- ---- statement 310 ----
SELECT *
FROM og_160_1787233477 q01
WHERE (0 = 1);

-- ---- statement 311 ----
CREATE TABLE main.og_159_1787233477_set AS SELECT *
FROM og_160_1787233477;

-- ---- statement 312 ----
SELECT * FROM og_159_1787233477_set WHERE FALSE;

-- ---- statement 313 ----
SELECT *
FROM og_159_1787233477_set q01
WHERE (0 = 1);

-- ---- statement 314 ----
DROP TABLE og_160_1787233477;

-- ---- statement 315 ----
SELECT * FROM og_159_1787233477_attrition WHERE FALSE;

-- ---- statement 316 ----
CREATE  TABLE og_159_1787233477_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9,#10,#11,#12 FROM _duckdb_write_view_hdxdiatqxq;

-- ---- statement 317 ----
SELECT *
FROM og_159_1787233477_attrition q02
WHERE (0 = 1);

-- ---- statement 318 ----
CREATE TABLE main.og_161_1787233477 AS SELECT *
FROM study_cohorts_codelist;

-- ---- statement 319 ----
SELECT * FROM og_161_1787233477 WHERE FALSE;

-- ---- statement 320 ----
SELECT *
FROM og_161_1787233477 q01
WHERE (0 = 1);

-- ---- statement 321 ----
CREATE TABLE main.og_159_1787233477_codelist AS SELECT *
FROM og_161_1787233477;

-- ---- statement 322 ----
SELECT * FROM og_159_1787233477_codelist WHERE FALSE;

-- ---- statement 323 ----
SELECT *
FROM og_159_1787233477_codelist q01
WHERE (0 = 1);

-- ---- statement 324 ----
DROP TABLE og_161_1787233477;

-- ---- statement 325 ----
SELECT og_159_1787233477.*
FROM og_159_1787233477
LIMIT 1;

-- ---- statement 326 ----
SELECT *
FROM og_159_1787233477_set;

-- ---- statement 327 ----
SELECT *
FROM og_159_1787233477_attrition;

-- ---- statement 328 ----
SELECT *
FROM og_159_1787233477_codelist;

-- ---- statement 329 ----
SELECT codelist_type
FROM og_159_1787233477_codelist;

-- ---- statement 330 ----
SELECT DISTINCT cohort_definition_id
FROM og_159_1787233477;

-- ---- statement 331 ----
SELECT DISTINCT cohort_definition_id
FROM og_159_1787233477_set;

-- ---- statement 332 ----
SELECT DISTINCT cohort_definition_id
FROM og_159_1787233477_attrition;

-- ---- statement 333 ----
SELECT DISTINCT cohort_definition_id
FROM og_159_1787233477_codelist;

-- ---- statement 334 ----
CREATE TABLE main.og_162_1787233477 AS SELECT og_159_1787233477.*
FROM og_159_1787233477
WHERE (NOT((competing_risk_time IS NULL)) AND NOT((competing_risk_status IS NULL)));

-- ---- statement 335 ----
SELECT * FROM og_162_1787233477 WHERE FALSE;

-- ---- statement 336 ----
SELECT *
FROM og_162_1787233477 q01
WHERE (0 = 1);

-- ---- statement 337 ----
SELECT
  cohort_definition_id,
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT og_162_1787233477.*
  FROM og_162_1787233477
  WHERE (cohort_definition_id IN (1, 2, 3, 4))
) q01
GROUP BY cohort_definition_id;

-- ---- statement 338 ----
SELECT cohort_name
FROM og_159_1787233477_set;

-- ---- statement 339 ----
SELECT og_159_1787233477_set.*
FROM og_159_1787233477_set
LIMIT 1;

-- ---- statement 340 ----
CREATE TABLE main.og_163_1787233477 AS SELECT *
FROM og_159_1787233477_set;

-- ---- statement 341 ----
SELECT * FROM og_163_1787233477 WHERE FALSE;

-- ---- statement 342 ----
SELECT *
FROM og_163_1787233477 q01
WHERE (0 = 1);

-- ---- statement 343 ----
CREATE TABLE main.og_162_1787233477_set AS SELECT *
FROM og_163_1787233477;

-- ---- statement 344 ----
SELECT * FROM og_162_1787233477_set WHERE FALSE;

-- ---- statement 345 ----
SELECT *
FROM og_162_1787233477_set q01
WHERE (0 = 1);

-- ---- statement 346 ----
DROP TABLE og_163_1787233477;

-- ---- statement 347 ----
SELECT * FROM og_162_1787233477_attrition WHERE FALSE;

-- ---- statement 348 ----
CREATE  TABLE og_162_1787233477_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9,#10,#11,#12 FROM _duckdb_write_view_noqvcydcvu;

-- ---- statement 349 ----
SELECT *
FROM og_162_1787233477_attrition q02
WHERE (0 = 1);

-- ---- statement 350 ----
SELECT og_159_1787233477_codelist.*
FROM og_159_1787233477_codelist
LIMIT 1;

-- ---- statement 351 ----
CREATE TABLE main.og_164_1787233477 AS SELECT *
FROM og_159_1787233477_codelist;

-- ---- statement 352 ----
SELECT * FROM og_164_1787233477 WHERE FALSE;

-- ---- statement 353 ----
SELECT *
FROM og_164_1787233477 q01
WHERE (0 = 1);

-- ---- statement 354 ----
CREATE TABLE main.og_162_1787233477_codelist AS SELECT *
FROM og_164_1787233477;

-- ---- statement 355 ----
SELECT * FROM og_162_1787233477_codelist WHERE FALSE;

-- ---- statement 356 ----
SELECT *
FROM og_162_1787233477_codelist q01
WHERE (0 = 1);

-- ---- statement 357 ----
DROP TABLE og_164_1787233477;

-- ---- statement 358 ----
SELECT og_162_1787233477.*
FROM og_162_1787233477
LIMIT 1;

-- ---- statement 359 ----
SELECT *
FROM og_162_1787233477_set;

-- ---- statement 360 ----
SELECT *
FROM og_162_1787233477_attrition;

-- ---- statement 361 ----
SELECT *
FROM og_162_1787233477_codelist;

-- ---- statement 362 ----
SELECT codelist_type
FROM og_162_1787233477_codelist;

-- ---- statement 363 ----
SELECT DISTINCT cohort_definition_id
FROM og_162_1787233477;

-- ---- statement 364 ----
SELECT DISTINCT cohort_definition_id
FROM og_162_1787233477_set;

-- ---- statement 365 ----
SELECT DISTINCT cohort_definition_id
FROM og_162_1787233477_attrition;

-- ---- statement 366 ----
SELECT DISTINCT cohort_definition_id
FROM og_162_1787233477_codelist;

-- ---- statement 367 ----
SELECT
  cohort_definition_id,
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT og_162_1787233477.*
  FROM og_162_1787233477
  WHERE (outcome_time >= 1.0) AND (cohort_definition_id IN (1, 2, 3, 4))
) q01
GROUP BY cohort_definition_id;

-- ---- statement 368 ----
SELECT cohort_name
FROM og_162_1787233477_set;

-- ---- statement 369 ----
SELECT og_162_1787233477_set.*
FROM og_162_1787233477_set
LIMIT 1;

-- ---- statement 370 ----
CREATE TABLE main.og_165_1787233477 AS SELECT *
FROM og_162_1787233477_set;

-- ---- statement 371 ----
SELECT * FROM og_165_1787233477 WHERE FALSE;

-- ---- statement 372 ----
SELECT *
FROM og_165_1787233477 q01
WHERE (0 = 1);

-- ---- statement 373 ----
DROP TABLE og_162_1787233477_set;

-- ---- statement 374 ----
CREATE TABLE main.og_162_1787233477_set AS SELECT *
FROM og_165_1787233477;

-- ---- statement 375 ----
DROP TABLE og_165_1787233477;

-- ---- statement 376 ----
DROP TABLE og_162_1787233477_attrition;

-- ---- statement 377 ----
CREATE  TABLE og_162_1787233477_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9,#10,#11,#12 FROM _duckdb_write_view_lpxjsuxsak;

-- ---- statement 378 ----
SELECT og_162_1787233477_codelist.*
FROM og_162_1787233477_codelist
LIMIT 1;

-- ---- statement 379 ----
CREATE TABLE main.og_166_1787233477 AS SELECT *
FROM og_162_1787233477_codelist;

-- ---- statement 380 ----
SELECT * FROM og_166_1787233477 WHERE FALSE;

-- ---- statement 381 ----
SELECT *
FROM og_166_1787233477 q01
WHERE (0 = 1);

-- ---- statement 382 ----
DROP TABLE og_162_1787233477_codelist;

-- ---- statement 383 ----
CREATE TABLE main.og_162_1787233477_codelist AS SELECT *
FROM og_166_1787233477;

-- ---- statement 384 ----
DROP TABLE og_166_1787233477;

-- ---- statement 385 ----
SELECT og_162_1787233477.*
FROM og_162_1787233477
WHERE (outcome_time >= 1.0)
LIMIT 1;

-- ---- statement 386 ----
SELECT DISTINCT cohort_definition_id
FROM og_162_1787233477
WHERE (outcome_time >= 1.0);

-- ---- statement 387 ----
SELECT
  cohort_definition_id,
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT og_162_1787233477.*
  FROM og_162_1787233477
  WHERE
    (outcome_time >= 1.0) AND
    (competing_risk_time >= 1.0) AND
    (cohort_definition_id IN (1, 2, 3, 4))
) q01
GROUP BY cohort_definition_id;

-- ---- statement 388 ----
CREATE TABLE main.og_167_1787233477 AS SELECT *
FROM og_162_1787233477_set;

-- ---- statement 389 ----
SELECT * FROM og_167_1787233477 WHERE FALSE;

-- ---- statement 390 ----
SELECT *
FROM og_167_1787233477 q01
WHERE (0 = 1);

-- ---- statement 391 ----
CREATE TABLE main.og_162_1787233477_set AS SELECT *
FROM og_167_1787233477;

-- ---- statement 392 ----
DROP TABLE og_167_1787233477;

-- ---- statement 393 ----
CREATE  TABLE og_162_1787233477_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9,#10,#11,#12 FROM _duckdb_write_view_ebeewekfkr;

-- ---- statement 394 ----
CREATE TABLE main.og_168_1787233477 AS SELECT *
FROM og_162_1787233477_codelist;

-- ---- statement 395 ----
SELECT * FROM og_168_1787233477 WHERE FALSE;

-- ---- statement 396 ----
SELECT *
FROM og_168_1787233477 q01
WHERE (0 = 1);

-- ---- statement 397 ----
CREATE TABLE main.og_162_1787233477_codelist AS SELECT *
FROM og_168_1787233477;

-- ---- statement 398 ----
DROP TABLE og_168_1787233477;

-- ---- statement 399 ----
SELECT og_162_1787233477.*
FROM og_162_1787233477
WHERE (outcome_time >= 1.0) AND (competing_risk_time >= 1.0)
LIMIT 1;

-- ---- statement 400 ----
SELECT DISTINCT cohort_definition_id
FROM og_162_1787233477
WHERE (outcome_time >= 1.0) AND (competing_risk_time >= 1.0);

-- ---- statement 401 ----
SELECT og_162_1787233477.*
FROM og_162_1787233477
WHERE (outcome_time >= 1.0) AND (competing_risk_time >= 1.0);

-- ---- statement 402 ----
SELECT
  og_162_1787233477_attrition.*,
  'sinusitis' AS target_cohort,
  'gibleed' AS outcome,
  'amoxicillin' AS competing_outcome,
  FALSE AS fallback_to_single_event
FROM og_162_1787233477_attrition;

-- ---- statement 403 ----
SELECT cohort_definition_id
FROM single_cohort;

-- ---- statement 404 ----
SELECT cohort_start_date
FROM single_cohort
LIMIT 1;

-- ---- statement 405 ----
CREATE TABLE main.og_169_1787233481 AS SELECT DISTINCT subject_id, cohort_start_date
FROM single_cohort;

-- ---- statement 406 ----
SELECT * FROM og_169_1787233481 WHERE FALSE;

-- ---- statement 407 ----
SELECT *
FROM og_169_1787233481 q01
WHERE (0 = 1);

-- ---- statement 408 ----
CREATE TABLE main.bditx_temp_table AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, end_date) AS INTEGER) AS days_to_exit
FROM (
  SELECT
    og_169_1787233481.*,
    observation_period_start_date AS start_date,
    observation_period_end_date AS end_date
  FROM og_169_1787233481
  INNER JOIN observation_period
    ON (og_169_1787233481.subject_id = observation_period.person_id)
) q01
WHERE (start_date <= cohort_start_date AND end_date >= cohort_start_date);

-- ---- statement 409 ----
SELECT * FROM bditx_temp_table WHERE FALSE;

-- ---- statement 410 ----
SELECT *
FROM bditx_temp_table q01
WHERE (0 = 1);

-- ---- statement 411 ----
DROP TABLE og_169_1787233481;

-- ---- statement 412 ----
CREATE TABLE main.og_169_1787233481 AS SELECT *
FROM bditx_temp_table;

-- ---- statement 413 ----
DROP TABLE bditx_temp_table;

-- ---- statement 414 ----
SELECT * FROM og_170_1787233481 WHERE FALSE;

-- ---- statement 415 ----
CREATE TEMPORARY TABLE 
og_170_1787233481 AS
SELECT single_cohort.*, days_to_exit
FROM single_cohort
LEFT JOIN og_169_1787233481
  ON (
    single_cohort.subject_id = og_169_1787233481.subject_id AND
    single_cohort.cohort_start_date = og_169_1787233481.cohort_start_date
  );

-- ---- statement 416 ----
SELECT * FROM tmp_023_og_172_1787233481 WHERE FALSE;

-- ---- statement 417 ----
CREATE  TABLE tmp_023_og_172_1787233481 AS SELECT #1,#2 FROM _duckdb_write_view_vlzfwdlvat;

-- ---- statement 418 ----
SELECT *
FROM tmp_023_og_172_1787233481 q01
WHERE (0 = 1);

-- ---- statement 419 ----
CREATE TABLE main.tmp_023_og_173_1787233481 AS SELECT
  LHS.*,
  observation_period_start_date AS id_cyl,
  observation_period_end_date AS id_vgk
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM og_170_1787233481
) LHS
INNER JOIN observation_period
  ON (LHS.subject_id = observation_period.person_id);

-- ---- statement 420 ----
SELECT * FROM tmp_023_og_173_1787233481 WHERE FALSE;

-- ---- statement 421 ----
SELECT *
FROM tmp_023_og_173_1787233481 q01
WHERE (0 = 1);

-- ---- statement 422 ----
CREATE TABLE main.tmp_023_og_174_1787233481 AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_cyl) AS INTEGER) AS id_cyl,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_vgk) AS INTEGER) AS id_vgk
FROM tmp_023_og_173_1787233481
WHERE (cohort_start_date >= id_cyl AND cohort_start_date <= id_vgk);

-- ---- statement 423 ----
SELECT * FROM tmp_023_og_174_1787233481 WHERE FALSE;

-- ---- statement 424 ----
SELECT *
FROM tmp_023_og_174_1787233481 q01
WHERE (0 = 1);

-- ---- statement 425 ----
CREATE TABLE main.tmp_023_og_175_1787233481 AS SELECT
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
        FROM og_170_1787233481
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
      INNER JOIN tmp_023_og_172_1787233481
        ON (study_cohorts.cohort_definition_id = tmp_023_og_172_1787233481.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 426 ----
SELECT * FROM tmp_023_og_175_1787233481 WHERE FALSE;

-- ---- statement 427 ----
SELECT *
FROM tmp_023_og_175_1787233481 q01
WHERE (0 = 1);

-- ---- statement 428 ----
CREATE TABLE main.tmp_023_og_176_1787233482 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_023_og_175_1787233481
WHERE ("start" <= -1.0);

-- ---- statement 429 ----
SELECT * FROM tmp_023_og_176_1787233482 WHERE FALSE;

-- ---- statement 430 ----
SELECT *
FROM tmp_023_og_176_1787233482 q01
WHERE (0 = 1);

-- ---- statement 431 ----
CREATE TABLE main.tmp_023_og_177_1787233482 AS SELECT q01.*, 'minf_to_m1' AS window_name
FROM (
  SELECT q01.*, 1.0 AS flag
  FROM (
    SELECT DISTINCT subject_id, index_date, id_name
    FROM tmp_023_og_176_1787233482
  ) q01
) q01;

-- ---- statement 432 ----
SELECT * FROM tmp_023_og_177_1787233482 WHERE FALSE;

-- ---- statement 433 ----
SELECT *
FROM tmp_023_og_177_1787233482 q01
WHERE (0 = 1);

-- ---- statement 434 ----
SELECT DISTINCT id_name, window_name
FROM tmp_023_og_177_1787233482;

-- ---- statement 435 ----
CREATE TABLE main.tmp_023_og_178_1787233482 AS SELECT
  subject_id,
  index_date AS cohort_start_date,
  MAX(CASE WHEN (id_name = 'sinusitis' AND window_name = 'minf_to_m1') THEN flag WHEN NOT (id_name = 'sinusitis' AND window_name = 'minf_to_m1') THEN 0.0 END) AS event_in_washout
FROM tmp_023_og_177_1787233482
GROUP BY subject_id, index_date;

-- ---- statement 436 ----
SELECT * FROM tmp_023_og_178_1787233482 WHERE FALSE;

-- ---- statement 437 ----
SELECT *
FROM tmp_023_og_178_1787233482 q01
WHERE (0 = 1);

-- ---- statement 438 ----
CREATE TABLE main.tmp_023_og_179_1787233482 AS SELECT og_170_1787233481.*, event_in_washout
FROM og_170_1787233481
LEFT JOIN tmp_023_og_178_1787233482
  ON (
    og_170_1787233481.subject_id = tmp_023_og_178_1787233482.subject_id AND
    og_170_1787233481.cohort_start_date = tmp_023_og_178_1787233482.cohort_start_date
  );

-- ---- statement 439 ----
SELECT * FROM tmp_023_og_179_1787233482 WHERE FALSE;

-- ---- statement 440 ----
SELECT *
FROM tmp_023_og_179_1787233482 q01
WHERE (0 = 1);

-- ---- statement 441 ----
CREATE TABLE main.tmp_023_og_180_1787233482 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  days_to_exit,
  CASE WHEN ((event_in_washout IS NULL)) THEN 0.0 WHEN NOT ((event_in_washout IS NULL)) THEN event_in_washout END AS event_in_washout
FROM tmp_023_og_179_1787233482;

-- ---- statement 442 ----
SELECT * FROM tmp_023_og_180_1787233482 WHERE FALSE;

-- ---- statement 443 ----
SELECT *
FROM tmp_023_og_180_1787233482 q01
WHERE (0 = 1);

-- ---- statement 444 ----
SELECT * FROM og_171_1787233481 WHERE FALSE;

-- ---- statement 445 ----
CREATE TEMPORARY TABLE 
og_171_1787233481 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  days_to_exit,
  CASE WHEN (id_cyl <= -1.0) THEN event_in_washout WHEN NOT (id_cyl <= -1.0) THEN NULL END AS event_in_washout
FROM (
  SELECT tmp_023_og_180_1787233482.*, id_cyl, id_vgk
  FROM tmp_023_og_180_1787233482
  LEFT JOIN tmp_023_og_174_1787233481
    ON (
      tmp_023_og_180_1787233482.subject_id = tmp_023_og_174_1787233481.subject_id AND
      tmp_023_og_180_1787233482.cohort_start_date = tmp_023_og_174_1787233481.cohort_start_date
    )
) q01;

-- ---- statement 446 ----
DROP TABLE tmp_023_og_172_1787233481;

-- ---- statement 447 ----
DROP TABLE tmp_023_og_173_1787233481;

-- ---- statement 448 ----
DROP TABLE tmp_023_og_174_1787233481;

-- ---- statement 449 ----
DROP TABLE tmp_023_og_175_1787233481;

-- ---- statement 450 ----
DROP TABLE tmp_023_og_176_1787233482;

-- ---- statement 451 ----
DROP TABLE tmp_023_og_177_1787233482;

-- ---- statement 452 ----
DROP TABLE tmp_023_og_178_1787233482;

-- ---- statement 453 ----
DROP TABLE tmp_023_og_179_1787233482;

-- ---- statement 454 ----
DROP TABLE tmp_023_og_180_1787233482;

-- ---- statement 455 ----
SELECT * FROM tmp_024_og_182_1787233482 WHERE FALSE;

-- ---- statement 456 ----
CREATE  TABLE tmp_024_og_182_1787233482 AS SELECT #1,#2 FROM _duckdb_write_view_qcrkonemrm;

-- ---- statement 457 ----
SELECT *
FROM tmp_024_og_182_1787233482 q01
WHERE (0 = 1);

-- ---- statement 458 ----
CREATE TABLE main.tmp_024_og_183_1787233482 AS SELECT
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
        FROM og_171_1787233481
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
      INNER JOIN tmp_024_og_182_1787233482
        ON (study_cohorts.cohort_definition_id = tmp_024_og_182_1787233482.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 459 ----
SELECT * FROM tmp_024_og_183_1787233482 WHERE FALSE;

-- ---- statement 460 ----
SELECT *
FROM tmp_024_og_183_1787233482 q01
WHERE (0 = 1);

-- ---- statement 461 ----
CREATE TABLE main.tmp_024_og_184_1787233482 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_024_og_183_1787233482
WHERE ("end" >= 0.0);

-- ---- statement 462 ----
SELECT * FROM tmp_024_og_184_1787233482 WHERE FALSE;

-- ---- statement 463 ----
SELECT *
FROM tmp_024_og_184_1787233482 q01
WHERE (0 = 1);

-- ---- statement 464 ----
CREATE TABLE main.tmp_024_og_185_1787233482 AS SELECT q01.*, '0_to_inf' AS window_name
FROM (
  SELECT subject_id, index_date, id_name, MIN("start") AS "days"
  FROM tmp_024_og_184_1787233482
  GROUP BY subject_id, index_date, id_name
) q01;

-- ---- statement 465 ----
SELECT * FROM tmp_024_og_185_1787233482 WHERE FALSE;

-- ---- statement 466 ----
SELECT *
FROM tmp_024_og_185_1787233482 q01
WHERE (0 = 1);

-- ---- statement 467 ----
SELECT DISTINCT id_name, window_name
FROM tmp_024_og_185_1787233482;

-- ---- statement 468 ----
CREATE TABLE main.tmp_024_og_186_1787233482 AS SELECT og_171_1787233481.*, days_to_event
FROM og_171_1787233481
LEFT JOIN (
  SELECT
    subject_id,
    index_date AS cohort_start_date,
    MAX(CASE WHEN (id_name = 'sinusitis' AND window_name = '0_to_inf') THEN "days" END) AS days_to_event
  FROM (
    SELECT subject_id, index_date, "days", id_name, window_name
    FROM tmp_024_og_185_1787233482
  ) q01
  GROUP BY subject_id, index_date
) RHS
  ON (
    og_171_1787233481.subject_id = RHS.subject_id AND
    og_171_1787233481.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 469 ----
SELECT * FROM tmp_024_og_186_1787233482 WHERE FALSE;

-- ---- statement 470 ----
SELECT *
FROM tmp_024_og_186_1787233482 q01
WHERE (0 = 1);

-- ---- statement 471 ----
SELECT * FROM og_181_1787233482 WHERE FALSE;

-- ---- statement 472 ----
CREATE TEMPORARY TABLE 
og_181_1787233482 AS
SELECT *
FROM tmp_024_og_186_1787233482;

-- ---- statement 473 ----
DROP TABLE tmp_024_og_182_1787233482;

-- ---- statement 474 ----
DROP TABLE tmp_024_og_183_1787233482;

-- ---- statement 475 ----
DROP TABLE tmp_024_og_184_1787233482;

-- ---- statement 476 ----
DROP TABLE tmp_024_og_185_1787233482;

-- ---- statement 477 ----
DROP TABLE tmp_024_og_186_1787233482;

-- ---- statement 478 ----
SELECT * FROM og_187_1787233482 WHERE FALSE;

-- ---- statement 479 ----
CREATE TEMPORARY TABLE 
og_187_1787233482 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  days_to_exit,
  CASE WHEN (NOT((event_in_washout IS NULL)) AND event_in_washout = 1.0) THEN NULL WHEN NOT (NOT((event_in_washout IS NULL)) AND event_in_washout = 1.0) THEN status END AS status,
  CASE WHEN (NOT((event_in_washout IS NULL)) AND event_in_washout = 1.0) THEN NULL WHEN NOT (NOT((event_in_washout IS NULL)) AND event_in_washout = 1.0) THEN "time" END AS "time"
FROM (
  SELECT
    q01.*,
    CASE WHEN (status = 1.0) THEN days_to_event WHEN NOT (status = 1.0) THEN days_to_exit END AS "time"
  FROM (
    SELECT
      q01.*,
      CASE WHEN (NOT((days_to_event IS NULL))) THEN 1.0 WHEN NOT (NOT((days_to_event IS NULL))) THEN 0.0 END AS status
    FROM (
      SELECT
        cohort_definition_id,
        subject_id,
        cohort_start_date,
        cohort_end_date,
        days_to_exit,
        event_in_washout,
        TRY_CAST(days_to_event AS DOUBLE) AS days_to_event
      FROM og_181_1787233482
    ) q01
  ) q01
) q01;

-- ---- statement 480 ----
SELECT og_187_1787233482.*
FROM og_187_1787233482
LIMIT 10;

-- ---- statement 481 ----
SELECT *
FROM single_cohort_set;

-- ---- statement 482 ----
SELECT *
FROM single_cohort_attrition;

-- ---- statement 483 ----
SELECT *
FROM single_cohort_codelist;
