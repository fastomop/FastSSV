-- MeasurementDiagnostics runtime SQL (272 unique statements captured from a duckdb Eunomia CDM via capture_runtime_sql.R; duckdb dialect)

-- ---- statement 1 ----
SELECT table_name FROM information_schema.tables WHERE table_schema = 'main';

-- ---- statement 2 ----
SELECT * FROM tmp_012_og_093_1787232989 WHERE FALSE;

-- ---- statement 3 ----
CREATE  TABLE tmp_012_og_093_1787232989 AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_bjswzafwrj;

-- ---- statement 4 ----
SELECT *
FROM tmp_012_og_093_1787232989 q01
WHERE (0 = 1);

-- ---- statement 5 ----
SELECT COUNT(*) AS n
FROM (
  SELECT tmp_012_og_093_1787232989.*, concept_name, domain_id
  FROM tmp_012_og_093_1787232989
  LEFT JOIN concept
    ON (tmp_012_og_093_1787232989.concept_id = concept.concept_id)
) q01;

-- ---- statement 6 ----
CREATE TABLE main.qngsw_temp_table AS SELECT q01.*
FROM (
  SELECT tmp_012_og_093_1787232989.*, concept_name, domain_id
  FROM tmp_012_og_093_1787232989
  LEFT JOIN concept
    ON (tmp_012_og_093_1787232989.concept_id = concept.concept_id)
) q01
WHERE (LOWER(domain_id) IN ('measurement', 'observation'));

-- ---- statement 7 ----
SELECT * FROM qngsw_temp_table WHERE FALSE;

-- ---- statement 8 ----
SELECT *
FROM qngsw_temp_table q01
WHERE (0 = 1);

-- ---- statement 9 ----
DROP TABLE tmp_012_og_093_1787232989;

-- ---- statement 10 ----
CREATE TABLE main.tmp_012_og_093_1787232989 AS SELECT *
FROM qngsw_temp_table;

-- ---- statement 11 ----
DROP TABLE qngsw_temp_table;

-- ---- statement 12 ----
SELECT COUNT(*) AS n
FROM tmp_012_og_093_1787232989;

-- ---- statement 13 ----
SELECT domain_id
FROM tmp_012_og_093_1787232989;

-- ---- statement 14 ----
SELECT COUNT(*) AS n
FROM (
  SELECT tmp_012_og_093_1787232989.*
  FROM tmp_012_og_093_1787232989
  WHERE (LOWER(domain_id) = 'measurement')
) q01;

-- ---- statement 15 ----
CREATE TABLE main.tmp_012_measurement AS SELECT measurement.*
FROM measurement
INNER JOIN (
  SELECT person_id
  FROM (
    SELECT person.*, ROW_NUMBER() OVER (ORDER BY RANDOM()) AS col01
    FROM person
  ) q01
  WHERE (col01 <= 20000)
) RHS
  ON (measurement.person_id = RHS.person_id);

-- ---- statement 16 ----
SELECT * FROM tmp_012_measurement WHERE FALSE;

-- ---- statement 17 ----
SELECT *
FROM tmp_012_measurement q01
WHERE (0 = 1);

-- ---- statement 18 ----
CREATE TABLE main.dxiqu_temp_table AS SELECT
  cohort_definition_id,
  person_id,
  record_date,
  record_id,
  codelist_name,
  concept_id,
  TRY_CAST(unit_concept_id AS INTEGER) AS unit_concept_id,
  value_as_number,
  TRY_CAST(value_as_concept_id AS INTEGER) AS value_as_concept_id,
  source_concept_id
FROM (
  SELECT
    cohort_definition_id,
    person_id,
    measurement_date AS record_date,
    measurement_id AS record_id,
    codelist_name,
    measurement_concept_id AS concept_id,
    unit_concept_id,
    value_as_number,
    value_as_concept_id,
    measurement_source_concept_id AS source_concept_id
  FROM tmp_012_measurement
  INNER JOIN tmp_012_og_093_1787232989
    ON (tmp_012_measurement.measurement_concept_id = tmp_012_og_093_1787232989.concept_id)
) q01;

-- ---- statement 19 ----
SELECT * FROM dxiqu_temp_table WHERE FALSE;

-- ---- statement 20 ----
SELECT *
FROM dxiqu_temp_table q01
WHERE (0 = 1);

-- ---- statement 21 ----
DROP TABLE tmp_012_measurement;

-- ---- statement 22 ----
CREATE TABLE main.tmp_012_measurement AS SELECT *
FROM dxiqu_temp_table;

-- ---- statement 23 ----
DROP TABLE dxiqu_temp_table;

-- ---- statement 24 ----
CREATE TABLE main.tmp_012_og_094_1787232989 AS SELECT *
FROM tmp_012_measurement;

-- ---- statement 25 ----
SELECT * FROM tmp_012_og_094_1787232989 WHERE FALSE;

-- ---- statement 26 ----
SELECT *
FROM tmp_012_og_094_1787232989 q01
WHERE (0 = 1);

-- ---- statement 27 ----
CREATE TABLE main.pcqdo_temp_table AS SELECT *
FROM tmp_012_og_094_1787232989;

-- ---- statement 28 ----
SELECT * FROM pcqdo_temp_table WHERE FALSE;

-- ---- statement 29 ----
SELECT *
FROM pcqdo_temp_table q01
WHERE (0 = 1);

-- ---- statement 30 ----
DROP TABLE tmp_012_og_094_1787232989;

-- ---- statement 31 ----
CREATE TABLE main.tmp_012_og_094_1787232989 AS SELECT *
FROM pcqdo_temp_table;

-- ---- statement 32 ----
DROP TABLE pcqdo_temp_table;

-- ---- statement 33 ----
CREATE TABLE main.pbgok_temp_table AS SELECT
  cohort_definition_id,
  person_id AS subject_id,
  record_date AS cohort_start_date,
  record_id,
  codelist_name,
  concept_id,
  unit_concept_id,
  value_as_number,
  value_as_concept_id,
  source_concept_id,
  record_date AS cohort_end_date
FROM tmp_012_og_094_1787232989;

-- ---- statement 34 ----
SELECT * FROM pbgok_temp_table WHERE FALSE;

-- ---- statement 35 ----
SELECT *
FROM pbgok_temp_table q01
WHERE (0 = 1);

-- ---- statement 36 ----
CREATE TABLE main.tmp_012_og_094_1787232989 AS SELECT *
FROM pbgok_temp_table;

-- ---- statement 37 ----
DROP TABLE pbgok_temp_table;

-- ---- statement 38 ----
SELECT * FROM tmp_012_og_094_1787232989_set WHERE FALSE;

-- ---- statement 39 ----
CREATE  TABLE tmp_012_og_094_1787232989_set AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_unzuoahpys;

-- ---- statement 40 ----
SELECT *
FROM tmp_012_og_094_1787232989_set q02
WHERE (0 = 1);

-- ---- statement 41 ----
SELECT
  cohort_definition_id,
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM tmp_012_og_094_1787232989
GROUP BY cohort_definition_id;

-- ---- statement 42 ----
SELECT cohort_definition_id
FROM tmp_012_og_094_1787232989_set;

-- ---- statement 43 ----
SELECT * FROM tmp_012_og_094_1787232989_attrition WHERE FALSE;

-- ---- statement 44 ----
CREATE  TABLE tmp_012_og_094_1787232989_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_ewpfujghve;

-- ---- statement 45 ----
SELECT *
FROM tmp_012_og_094_1787232989_attrition q01
WHERE (0 = 1);

-- ---- statement 46 ----
SELECT * FROM tmp_012_og_094_1787232989_codelist WHERE FALSE;

-- ---- statement 47 ----
CREATE  TABLE tmp_012_og_094_1787232989_codelist AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_zixhuamblf;

-- ---- statement 48 ----
SELECT *
FROM tmp_012_og_094_1787232989_codelist q02
WHERE (0 = 1);

-- ---- statement 49 ----
SELECT tmp_012_og_094_1787232989.*
FROM tmp_012_og_094_1787232989
LIMIT 1;

-- ---- statement 50 ----
SELECT *
FROM tmp_012_og_094_1787232989_set;

-- ---- statement 51 ----
SELECT *
FROM tmp_012_og_094_1787232989_attrition;

-- ---- statement 52 ----
SELECT *
FROM tmp_012_og_094_1787232989_codelist;

-- ---- statement 53 ----
SELECT codelist_type
FROM tmp_012_og_094_1787232989_codelist;

-- ---- statement 54 ----
SELECT DISTINCT cohort_definition_id
FROM tmp_012_og_094_1787232989;

-- ---- statement 55 ----
SELECT DISTINCT cohort_definition_id
FROM tmp_012_og_094_1787232989_set;

-- ---- statement 56 ----
SELECT DISTINCT cohort_definition_id
FROM tmp_012_og_094_1787232989_attrition;

-- ---- statement 57 ----
SELECT DISTINCT cohort_definition_id
FROM tmp_012_og_094_1787232989_codelist;

-- ---- statement 58 ----
SELECT COUNT(*) AS n
FROM tmp_012_og_094_1787232989;

-- ---- statement 59 ----
CREATE TABLE main.fcgsh_temp_table AS SELECT tmp_012_og_094_1787232989.*, concept_name AS unit_concept_name
FROM tmp_012_og_094_1787232989
LEFT JOIN concept
  ON (tmp_012_og_094_1787232989.unit_concept_id = concept.concept_id);

-- ---- statement 60 ----
SELECT * FROM fcgsh_temp_table WHERE FALSE;

-- ---- statement 61 ----
SELECT *
FROM fcgsh_temp_table q01
WHERE (0 = 1);

-- ---- statement 62 ----
CREATE TABLE main.tmp_012_og_094_1787232989 AS SELECT *
FROM fcgsh_temp_table;

-- ---- statement 63 ----
DROP TABLE fcgsh_temp_table;

-- ---- statement 64 ----
CREATE TABLE main.owdvb_temp_table AS SELECT tmp_012_og_094_1787232989.*, concept_name AS source_concept_name
FROM tmp_012_og_094_1787232989
LEFT JOIN concept
  ON (tmp_012_og_094_1787232989.source_concept_id = concept.concept_id);

-- ---- statement 65 ----
SELECT * FROM owdvb_temp_table WHERE FALSE;

-- ---- statement 66 ----
SELECT *
FROM owdvb_temp_table q01
WHERE (0 = 1);

-- ---- statement 67 ----
CREATE TABLE main.tmp_012_og_094_1787232989 AS SELECT *
FROM owdvb_temp_table;

-- ---- statement 68 ----
DROP TABLE owdvb_temp_table;

-- ---- statement 69 ----
CREATE TABLE main.rohzj_temp_table AS SELECT tmp_012_og_094_1787232989.*, concept_name AS value_as_concept_name
FROM tmp_012_og_094_1787232989
LEFT JOIN concept
  ON (tmp_012_og_094_1787232989.value_as_concept_id = concept.concept_id);

-- ---- statement 70 ----
SELECT * FROM rohzj_temp_table WHERE FALSE;

-- ---- statement 71 ----
SELECT *
FROM rohzj_temp_table q01
WHERE (0 = 1);

-- ---- statement 72 ----
CREATE TABLE main.tmp_012_og_094_1787232989 AS SELECT *
FROM rohzj_temp_table;

-- ---- statement 73 ----
DROP TABLE rohzj_temp_table;

-- ---- statement 74 ----
CREATE TABLE main.axduw_temp_table AS SELECT
  q01.*,
  TRY_CAST(DATEDIFF('day', previous_measurement, cohort_start_date) AS INTEGER) AS days_between_measurements
FROM (
  SELECT
    tmp_012_og_094_1787232989.*,
    LAG(cohort_start_date, 1, NULL) OVER (PARTITION BY codelist_name, subject_id ORDER BY cohort_start_date) AS previous_measurement
  FROM tmp_012_og_094_1787232989
) q01;

-- ---- statement 75 ----
SELECT * FROM axduw_temp_table WHERE FALSE;

-- ---- statement 76 ----
SELECT *
FROM axduw_temp_table q01
WHERE (0 = 1);

-- ---- statement 77 ----
CREATE TABLE main.tmp_012_og_094_1787232989 AS SELECT *
FROM axduw_temp_table;

-- ---- statement 78 ----
DROP TABLE axduw_temp_table;

-- ---- statement 79 ----
SELECT COUNT(*) AS n
FROM (
  SELECT q01.*
  FROM (
    SELECT tmp_012_og_094_1787232989.*
    FROM tmp_012_og_094_1787232989
    INNER JOIN (
      SELECT DISTINCT codelist_name
      FROM tmp_012_og_093_1787232989
      WHERE (codelist_name = 'hemoglobin')
    ) RHS
      ON (tmp_012_og_094_1787232989.codelist_name = RHS.codelist_name)
  ) q01
  LIMIT 1
) q01;

-- ---- statement 80 ----
SELECT q01.*
FROM (
  SELECT cohort_definition_id
  FROM tmp_012_og_094_1787232989
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_012_og_094_1787232989.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 81 ----
SELECT q01.*
FROM (
  SELECT subject_id
  FROM tmp_012_og_094_1787232989
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_012_og_094_1787232989.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 82 ----
SELECT q01.*
FROM (
  SELECT cohort_start_date
  FROM tmp_012_og_094_1787232989
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_012_og_094_1787232989.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 83 ----
SELECT q01.*
FROM (
  SELECT record_id
  FROM tmp_012_og_094_1787232989
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_012_og_094_1787232989.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 84 ----
SELECT q01.*
FROM (
  SELECT tmp_012_og_094_1787232989.codelist_name AS codelist_name
  FROM tmp_012_og_094_1787232989
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_012_og_094_1787232989.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 85 ----
SELECT q01.*
FROM (
  SELECT concept_id
  FROM tmp_012_og_094_1787232989
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_012_og_094_1787232989.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 86 ----
SELECT q01.*
FROM (
  SELECT unit_concept_id
  FROM tmp_012_og_094_1787232989
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_012_og_094_1787232989.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 87 ----
SELECT q01.*
FROM (
  SELECT value_as_number
  FROM tmp_012_og_094_1787232989
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_012_og_094_1787232989.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 88 ----
SELECT q01.*
FROM (
  SELECT value_as_concept_id
  FROM tmp_012_og_094_1787232989
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_012_og_094_1787232989.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 89 ----
SELECT q01.*
FROM (
  SELECT source_concept_id
  FROM tmp_012_og_094_1787232989
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_012_og_094_1787232989.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 90 ----
SELECT q01.*
FROM (
  SELECT cohort_end_date
  FROM tmp_012_og_094_1787232989
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_012_og_094_1787232989.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 91 ----
SELECT q01.*
FROM (
  SELECT unit_concept_name
  FROM tmp_012_og_094_1787232989
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_012_og_094_1787232989.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 92 ----
SELECT q01.*
FROM (
  SELECT source_concept_name
  FROM tmp_012_og_094_1787232989
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_012_og_094_1787232989.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 93 ----
SELECT q01.*
FROM (
  SELECT value_as_concept_name
  FROM tmp_012_og_094_1787232989
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_012_og_094_1787232989.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 94 ----
SELECT q01.*
FROM (
  SELECT previous_measurement
  FROM tmp_012_og_094_1787232989
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_012_og_094_1787232989.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 95 ----
SELECT q01.*
FROM (
  SELECT days_between_measurements
  FROM tmp_012_og_094_1787232989
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_012_og_094_1787232989.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 96 ----
SELECT
  tmp_012_og_094_1787232989.codelist_name AS codelist_name,
  days_between_measurements,
  subject_id
FROM tmp_012_og_094_1787232989
INNER JOIN (
  SELECT DISTINCT codelist_name
  FROM tmp_012_og_093_1787232989
  WHERE (codelist_name = 'hemoglobin')
) RHS
  ON (tmp_012_og_094_1787232989.codelist_name = RHS.codelist_name);

-- ---- statement 97 ----
CREATE TABLE main.tmp_012_og_095_1787232990 AS SELECT codelist_name, overall, subject_id, COUNT(*) AS measurements_per_subject
FROM (
  SELECT tmp_012_og_094_1787232989.*, 'overall' AS overall
  FROM tmp_012_og_094_1787232989
) q01
GROUP BY codelist_name, overall, subject_id;

-- ---- statement 98 ----
SELECT * FROM tmp_012_og_095_1787232990 WHERE FALSE;

-- ---- statement 99 ----
SELECT *
FROM tmp_012_og_095_1787232990 q01
WHERE (0 = 1);

-- ---- statement 100 ----
SELECT COUNT(*) AS n
FROM (
  SELECT tmp_012_og_095_1787232990.*
  FROM tmp_012_og_095_1787232990
  LIMIT 1
) q01;

-- ---- statement 101 ----
SELECT codelist_name
FROM tmp_012_og_095_1787232990
LIMIT 1;

-- ---- statement 102 ----
SELECT overall
FROM tmp_012_og_095_1787232990
LIMIT 1;

-- ---- statement 103 ----
SELECT subject_id
FROM tmp_012_og_095_1787232990
LIMIT 1;

-- ---- statement 104 ----
SELECT measurements_per_subject
FROM tmp_012_og_095_1787232990
LIMIT 1;

-- ---- statement 105 ----
SELECT overall, codelist_name, measurements_per_subject, subject_id
FROM tmp_012_og_095_1787232990;

-- ---- statement 106 ----
SELECT COUNT(*) AS n
FROM person;

-- ---- statement 107 ----
SELECT *
FROM tmp_012_og_093_1787232989;

-- ---- statement 108 ----
SELECT COUNT(*) AS n
FROM (
  SELECT q01.*
  FROM (
    SELECT
      cohort_definition_id,
      subject_id,
      cohort_start_date,
      record_id,
      LHS.codelist_name AS codelist_name,
      concept_id,
      unit_concept_id,
      value_as_number,
      source_concept_id,
      cohort_end_date,
      unit_concept_name,
      source_concept_name,
      previous_measurement,
      days_between_measurements,
      overall
    FROM (
      SELECT tmp_012_og_094_1787232989.*, 'overall' AS overall
      FROM tmp_012_og_094_1787232989
    ) LHS
    INNER JOIN (
      SELECT DISTINCT codelist_name
      FROM tmp_012_og_093_1787232989
      WHERE (codelist_name = 'hemoglobin')
    ) RHS
      ON (LHS.codelist_name = RHS.codelist_name)
  ) q01
  LIMIT 1
) q01;

-- ---- statement 109 ----
SELECT q01.*
FROM (
  SELECT cohort_definition_id
  FROM (
    SELECT tmp_012_og_094_1787232989.*, 'overall' AS overall
    FROM tmp_012_og_094_1787232989
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 110 ----
SELECT q01.*
FROM (
  SELECT subject_id
  FROM (
    SELECT tmp_012_og_094_1787232989.*, 'overall' AS overall
    FROM tmp_012_og_094_1787232989
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 111 ----
SELECT q01.*
FROM (
  SELECT cohort_start_date
  FROM (
    SELECT tmp_012_og_094_1787232989.*, 'overall' AS overall
    FROM tmp_012_og_094_1787232989
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 112 ----
SELECT q01.*
FROM (
  SELECT record_id
  FROM (
    SELECT tmp_012_og_094_1787232989.*, 'overall' AS overall
    FROM tmp_012_og_094_1787232989
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 113 ----
SELECT q01.*
FROM (
  SELECT LHS.codelist_name AS codelist_name
  FROM (
    SELECT tmp_012_og_094_1787232989.*, 'overall' AS overall
    FROM tmp_012_og_094_1787232989
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 114 ----
SELECT q01.*
FROM (
  SELECT concept_id
  FROM (
    SELECT tmp_012_og_094_1787232989.*, 'overall' AS overall
    FROM tmp_012_og_094_1787232989
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 115 ----
SELECT q01.*
FROM (
  SELECT unit_concept_id
  FROM (
    SELECT tmp_012_og_094_1787232989.*, 'overall' AS overall
    FROM tmp_012_og_094_1787232989
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 116 ----
SELECT q01.*
FROM (
  SELECT value_as_number
  FROM (
    SELECT tmp_012_og_094_1787232989.*, 'overall' AS overall
    FROM tmp_012_og_094_1787232989
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 117 ----
SELECT q01.*
FROM (
  SELECT source_concept_id
  FROM (
    SELECT tmp_012_og_094_1787232989.*, 'overall' AS overall
    FROM tmp_012_og_094_1787232989
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 118 ----
SELECT q01.*
FROM (
  SELECT cohort_end_date
  FROM (
    SELECT tmp_012_og_094_1787232989.*, 'overall' AS overall
    FROM tmp_012_og_094_1787232989
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 119 ----
SELECT q01.*
FROM (
  SELECT unit_concept_name
  FROM (
    SELECT tmp_012_og_094_1787232989.*, 'overall' AS overall
    FROM tmp_012_og_094_1787232989
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 120 ----
SELECT q01.*
FROM (
  SELECT source_concept_name
  FROM (
    SELECT tmp_012_og_094_1787232989.*, 'overall' AS overall
    FROM tmp_012_og_094_1787232989
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 121 ----
SELECT q01.*
FROM (
  SELECT previous_measurement
  FROM (
    SELECT tmp_012_og_094_1787232989.*, 'overall' AS overall
    FROM tmp_012_og_094_1787232989
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 122 ----
SELECT q01.*
FROM (
  SELECT days_between_measurements
  FROM (
    SELECT tmp_012_og_094_1787232989.*, 'overall' AS overall
    FROM tmp_012_og_094_1787232989
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 123 ----
SELECT q01.*
FROM (
  SELECT overall
  FROM (
    SELECT tmp_012_og_094_1787232989.*, 'overall' AS overall
    FROM tmp_012_og_094_1787232989
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_012_og_093_1787232989
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 124 ----
SELECT
  LHS.codelist_name AS codelist_name,
  unit_concept_id,
  unit_concept_name,
  concept_id,
  source_concept_id,
  source_concept_name,
  value_as_number,
  subject_id
FROM (
  SELECT tmp_012_og_094_1787232989.*, 'overall' AS overall
  FROM tmp_012_og_094_1787232989
) LHS
INNER JOIN (
  SELECT DISTINCT codelist_name
  FROM tmp_012_og_093_1787232989
  WHERE (codelist_name = 'hemoglobin')
) RHS
  ON (LHS.codelist_name = RHS.codelist_name);

-- ---- statement 125 ----
SELECT LHS.*
FROM (
  SELECT tmp_012_og_094_1787232989.*, 'overall' AS overall
  FROM tmp_012_og_094_1787232989
) LHS
INNER JOIN (
  SELECT DISTINCT codelist_name
  FROM tmp_012_og_093_1787232989
  WHERE (codelist_name = 'hemoglobin')
) RHS
  ON (LHS.codelist_name = RHS.codelist_name);

-- ---- statement 126 ----
DROP TABLE tmp_012_og_094_1787232989_attrition;

-- ---- statement 127 ----
DROP TABLE tmp_012_og_094_1787232989_codelist;

-- ---- statement 128 ----
DROP TABLE tmp_012_og_094_1787232989_set;

-- ---- statement 129 ----
DROP TABLE tmp_012_og_095_1787232990;

-- ---- statement 130 ----
SELECT * FROM tmp_030_og_218_1787233362 WHERE FALSE;

-- ---- statement 131 ----
CREATE  TABLE tmp_030_og_218_1787233362 AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_kminjrxxzm;

-- ---- statement 132 ----
SELECT *
FROM tmp_030_og_218_1787233362 q01
WHERE (0 = 1);

-- ---- statement 133 ----
SELECT COUNT(*) AS n
FROM (
  SELECT tmp_030_og_218_1787233362.*, concept_name, domain_id
  FROM tmp_030_og_218_1787233362
  LEFT JOIN concept
    ON (tmp_030_og_218_1787233362.concept_id = concept.concept_id)
) q01;

-- ---- statement 134 ----
CREATE TABLE main.aftzk_temp_table AS SELECT q01.*
FROM (
  SELECT tmp_030_og_218_1787233362.*, concept_name, domain_id
  FROM tmp_030_og_218_1787233362
  LEFT JOIN concept
    ON (tmp_030_og_218_1787233362.concept_id = concept.concept_id)
) q01
WHERE (LOWER(domain_id) IN ('measurement', 'observation'));

-- ---- statement 135 ----
SELECT * FROM aftzk_temp_table WHERE FALSE;

-- ---- statement 136 ----
SELECT *
FROM aftzk_temp_table q01
WHERE (0 = 1);

-- ---- statement 137 ----
DROP TABLE tmp_030_og_218_1787233362;

-- ---- statement 138 ----
CREATE TABLE main.tmp_030_og_218_1787233362 AS SELECT *
FROM aftzk_temp_table;

-- ---- statement 139 ----
DROP TABLE aftzk_temp_table;

-- ---- statement 140 ----
SELECT COUNT(*) AS n
FROM tmp_030_og_218_1787233362;

-- ---- statement 141 ----
SELECT domain_id
FROM tmp_030_og_218_1787233362;

-- ---- statement 142 ----
SELECT COUNT(*) AS n
FROM (
  SELECT tmp_030_og_218_1787233362.*
  FROM tmp_030_og_218_1787233362
  WHERE (LOWER(domain_id) = 'measurement')
) q01;

-- ---- statement 143 ----
CREATE TABLE main.tmp_030_measurement AS SELECT *
FROM measurement;

-- ---- statement 144 ----
SELECT * FROM tmp_030_measurement WHERE FALSE;

-- ---- statement 145 ----
SELECT *
FROM tmp_030_measurement q01
WHERE (0 = 1);

-- ---- statement 146 ----
CREATE TABLE main.tbcso_temp_table AS SELECT
  cohort_definition_id,
  person_id,
  record_date,
  record_id,
  codelist_name,
  concept_id,
  TRY_CAST(unit_concept_id AS INTEGER) AS unit_concept_id,
  value_as_number,
  TRY_CAST(value_as_concept_id AS INTEGER) AS value_as_concept_id,
  source_concept_id
FROM (
  SELECT
    cohort_definition_id,
    person_id,
    measurement_date AS record_date,
    measurement_id AS record_id,
    codelist_name,
    measurement_concept_id AS concept_id,
    unit_concept_id,
    value_as_number,
    value_as_concept_id,
    measurement_source_concept_id AS source_concept_id
  FROM tmp_030_measurement
  INNER JOIN tmp_030_og_218_1787233362
    ON (tmp_030_measurement.measurement_concept_id = tmp_030_og_218_1787233362.concept_id)
) q01;

-- ---- statement 147 ----
SELECT * FROM tbcso_temp_table WHERE FALSE;

-- ---- statement 148 ----
SELECT *
FROM tbcso_temp_table q01
WHERE (0 = 1);

-- ---- statement 149 ----
DROP TABLE tmp_030_measurement;

-- ---- statement 150 ----
CREATE TABLE main.tmp_030_measurement AS SELECT *
FROM tbcso_temp_table;

-- ---- statement 151 ----
DROP TABLE tbcso_temp_table;

-- ---- statement 152 ----
CREATE TABLE main.tmp_030_og_219_1787233362 AS SELECT *
FROM tmp_030_measurement;

-- ---- statement 153 ----
SELECT * FROM tmp_030_og_219_1787233362 WHERE FALSE;

-- ---- statement 154 ----
SELECT *
FROM tmp_030_og_219_1787233362 q01
WHERE (0 = 1);

-- ---- statement 155 ----
CREATE TABLE main.lagfv_temp_table AS SELECT
  cohort_definition_id,
  person_id,
  record_date,
  record_id,
  codelist_name,
  concept_id,
  unit_concept_id,
  value_as_number,
  value_as_concept_id,
  source_concept_id,
  cohort_name
FROM (
  SELECT
    tmp_030_og_219_1787233362.*,
    cohort_start_date,
    cohort_end_date,
    cohort_name
  FROM tmp_030_og_219_1787233362
  INNER JOIN (
    SELECT DISTINCT q01.*
    FROM (
      SELECT
        subject_id AS person_id,
        cohort_start_date,
        cohort_end_date,
        cohort_name
      FROM study_cohorts
      LEFT JOIN study_cohorts_set
        ON (study_cohorts.cohort_definition_id = study_cohorts_set.cohort_definition_id)
    ) q01
  ) RHS
    ON (tmp_030_og_219_1787233362.person_id = RHS.person_id)
) q01
WHERE (record_date >= cohort_start_date) AND (record_date <= cohort_end_date);

-- ---- statement 156 ----
SELECT * FROM lagfv_temp_table WHERE FALSE;

-- ---- statement 157 ----
SELECT *
FROM lagfv_temp_table q01
WHERE (0 = 1);

-- ---- statement 158 ----
DROP TABLE tmp_030_og_219_1787233362;

-- ---- statement 159 ----
CREATE TABLE main.tmp_030_og_219_1787233362 AS SELECT *
FROM lagfv_temp_table;

-- ---- statement 160 ----
DROP TABLE lagfv_temp_table;

-- ---- statement 161 ----
CREATE TABLE main.bnzwr_temp_table AS SELECT *
FROM tmp_030_og_219_1787233362;

-- ---- statement 162 ----
SELECT * FROM bnzwr_temp_table WHERE FALSE;

-- ---- statement 163 ----
SELECT *
FROM bnzwr_temp_table q01
WHERE (0 = 1);

-- ---- statement 164 ----
CREATE TABLE main.tmp_030_og_219_1787233362 AS SELECT *
FROM bnzwr_temp_table;

-- ---- statement 165 ----
DROP TABLE bnzwr_temp_table;

-- ---- statement 166 ----
CREATE TABLE main.hgdjs_temp_table AS SELECT
  cohort_definition_id,
  person_id AS subject_id,
  record_date AS cohort_start_date,
  record_id,
  codelist_name,
  concept_id,
  unit_concept_id,
  value_as_number,
  value_as_concept_id,
  source_concept_id,
  cohort_name,
  record_date AS cohort_end_date
FROM tmp_030_og_219_1787233362;

-- ---- statement 167 ----
SELECT * FROM hgdjs_temp_table WHERE FALSE;

-- ---- statement 168 ----
SELECT *
FROM hgdjs_temp_table q01
WHERE (0 = 1);

-- ---- statement 169 ----
CREATE TABLE main.tmp_030_og_219_1787233362 AS SELECT *
FROM hgdjs_temp_table;

-- ---- statement 170 ----
DROP TABLE hgdjs_temp_table;

-- ---- statement 171 ----
SELECT * FROM tmp_030_og_219_1787233362_set WHERE FALSE;

-- ---- statement 172 ----
CREATE  TABLE tmp_030_og_219_1787233362_set AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_kqeivetlye;

-- ---- statement 173 ----
SELECT *
FROM tmp_030_og_219_1787233362_set q02
WHERE (0 = 1);

-- ---- statement 174 ----
SELECT
  cohort_definition_id,
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM tmp_030_og_219_1787233362
GROUP BY cohort_definition_id;

-- ---- statement 175 ----
SELECT cohort_definition_id
FROM tmp_030_og_219_1787233362_set;

-- ---- statement 176 ----
SELECT * FROM tmp_030_og_219_1787233362_attrition WHERE FALSE;

-- ---- statement 177 ----
CREATE  TABLE tmp_030_og_219_1787233362_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_zigsbbygyo;

-- ---- statement 178 ----
SELECT *
FROM tmp_030_og_219_1787233362_attrition q01
WHERE (0 = 1);

-- ---- statement 179 ----
SELECT * FROM tmp_030_og_219_1787233362_codelist WHERE FALSE;

-- ---- statement 180 ----
CREATE  TABLE tmp_030_og_219_1787233362_codelist AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_oapzloftpn;

-- ---- statement 181 ----
SELECT *
FROM tmp_030_og_219_1787233362_codelist q02
WHERE (0 = 1);

-- ---- statement 182 ----
SELECT tmp_030_og_219_1787233362.*
FROM tmp_030_og_219_1787233362
LIMIT 1;

-- ---- statement 183 ----
SELECT *
FROM tmp_030_og_219_1787233362_set;

-- ---- statement 184 ----
SELECT *
FROM tmp_030_og_219_1787233362_attrition;

-- ---- statement 185 ----
SELECT *
FROM tmp_030_og_219_1787233362_codelist;

-- ---- statement 186 ----
SELECT codelist_type
FROM tmp_030_og_219_1787233362_codelist;

-- ---- statement 187 ----
SELECT DISTINCT cohort_definition_id
FROM tmp_030_og_219_1787233362;

-- ---- statement 188 ----
SELECT DISTINCT cohort_definition_id
FROM tmp_030_og_219_1787233362_set;

-- ---- statement 189 ----
SELECT DISTINCT cohort_definition_id
FROM tmp_030_og_219_1787233362_attrition;

-- ---- statement 190 ----
SELECT DISTINCT cohort_definition_id
FROM tmp_030_og_219_1787233362_codelist;

-- ---- statement 191 ----
SELECT COUNT(*) AS n
FROM tmp_030_og_219_1787233362;

-- ---- statement 192 ----
CREATE TABLE main.qsmkl_temp_table AS SELECT tmp_030_og_219_1787233362.*, concept_name AS unit_concept_name
FROM tmp_030_og_219_1787233362
LEFT JOIN concept
  ON (tmp_030_og_219_1787233362.unit_concept_id = concept.concept_id);

-- ---- statement 193 ----
SELECT * FROM qsmkl_temp_table WHERE FALSE;

-- ---- statement 194 ----
SELECT *
FROM qsmkl_temp_table q01
WHERE (0 = 1);

-- ---- statement 195 ----
CREATE TABLE main.tmp_030_og_219_1787233362 AS SELECT *
FROM qsmkl_temp_table;

-- ---- statement 196 ----
DROP TABLE qsmkl_temp_table;

-- ---- statement 197 ----
CREATE TABLE main.bogte_temp_table AS SELECT tmp_030_og_219_1787233362.*, concept_name AS source_concept_name
FROM tmp_030_og_219_1787233362
LEFT JOIN concept
  ON (tmp_030_og_219_1787233362.source_concept_id = concept.concept_id);

-- ---- statement 198 ----
SELECT * FROM bogte_temp_table WHERE FALSE;

-- ---- statement 199 ----
SELECT *
FROM bogte_temp_table q01
WHERE (0 = 1);

-- ---- statement 200 ----
CREATE TABLE main.tmp_030_og_219_1787233362 AS SELECT *
FROM bogte_temp_table;

-- ---- statement 201 ----
DROP TABLE bogte_temp_table;

-- ---- statement 202 ----
CREATE TABLE main.hmcyl_temp_table AS SELECT tmp_030_og_219_1787233362.*, concept_name AS value_as_concept_name
FROM tmp_030_og_219_1787233362
LEFT JOIN concept
  ON (tmp_030_og_219_1787233362.value_as_concept_id = concept.concept_id);

-- ---- statement 203 ----
SELECT * FROM hmcyl_temp_table WHERE FALSE;

-- ---- statement 204 ----
SELECT *
FROM hmcyl_temp_table q01
WHERE (0 = 1);

-- ---- statement 205 ----
CREATE TABLE main.tmp_030_og_219_1787233362 AS SELECT *
FROM hmcyl_temp_table;

-- ---- statement 206 ----
DROP TABLE hmcyl_temp_table;

-- ---- statement 207 ----
CREATE TABLE main.zlneo_temp_table AS SELECT
  q01.*,
  TRY_CAST(DATEDIFF('day', previous_measurement, cohort_start_date) AS INTEGER) AS days_between_measurements
FROM (
  SELECT
    tmp_030_og_219_1787233362.*,
    LAG(cohort_start_date, 1, NULL) OVER (PARTITION BY cohort_name, codelist_name, subject_id ORDER BY cohort_start_date) AS previous_measurement
  FROM tmp_030_og_219_1787233362
) q01;

-- ---- statement 208 ----
SELECT * FROM zlneo_temp_table WHERE FALSE;

-- ---- statement 209 ----
SELECT *
FROM zlneo_temp_table q01
WHERE (0 = 1);

-- ---- statement 210 ----
CREATE TABLE main.tmp_030_og_219_1787233362 AS SELECT *
FROM zlneo_temp_table;

-- ---- statement 211 ----
DROP TABLE zlneo_temp_table;

-- ---- statement 212 ----
SELECT COUNT(*) AS n
FROM (
  SELECT q01.*
  FROM (
    SELECT tmp_030_og_219_1787233362.*
    FROM tmp_030_og_219_1787233362
    INNER JOIN (
      SELECT DISTINCT codelist_name
      FROM tmp_030_og_218_1787233362
      WHERE (codelist_name = 'hemoglobin')
    ) RHS
      ON (tmp_030_og_219_1787233362.codelist_name = RHS.codelist_name)
  ) q01
  LIMIT 1
) q01;

-- ---- statement 213 ----
SELECT q01.*
FROM (
  SELECT cohort_definition_id
  FROM tmp_030_og_219_1787233362
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_030_og_219_1787233362.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 214 ----
SELECT q01.*
FROM (
  SELECT subject_id
  FROM tmp_030_og_219_1787233362
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_030_og_219_1787233362.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 215 ----
SELECT q01.*
FROM (
  SELECT cohort_start_date
  FROM tmp_030_og_219_1787233362
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_030_og_219_1787233362.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 216 ----
SELECT q01.*
FROM (
  SELECT record_id
  FROM tmp_030_og_219_1787233362
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_030_og_219_1787233362.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 217 ----
SELECT q01.*
FROM (
  SELECT tmp_030_og_219_1787233362.codelist_name AS codelist_name
  FROM tmp_030_og_219_1787233362
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_030_og_219_1787233362.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 218 ----
SELECT q01.*
FROM (
  SELECT concept_id
  FROM tmp_030_og_219_1787233362
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_030_og_219_1787233362.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 219 ----
SELECT q01.*
FROM (
  SELECT unit_concept_id
  FROM tmp_030_og_219_1787233362
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_030_og_219_1787233362.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 220 ----
SELECT q01.*
FROM (
  SELECT value_as_number
  FROM tmp_030_og_219_1787233362
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_030_og_219_1787233362.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 221 ----
SELECT q01.*
FROM (
  SELECT value_as_concept_id
  FROM tmp_030_og_219_1787233362
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_030_og_219_1787233362.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 222 ----
SELECT q01.*
FROM (
  SELECT source_concept_id
  FROM tmp_030_og_219_1787233362
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_030_og_219_1787233362.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 223 ----
SELECT q01.*
FROM (
  SELECT cohort_name
  FROM tmp_030_og_219_1787233362
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_030_og_219_1787233362.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 224 ----
SELECT q01.*
FROM (
  SELECT cohort_end_date
  FROM tmp_030_og_219_1787233362
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_030_og_219_1787233362.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 225 ----
SELECT q01.*
FROM (
  SELECT unit_concept_name
  FROM tmp_030_og_219_1787233362
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_030_og_219_1787233362.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 226 ----
SELECT q01.*
FROM (
  SELECT source_concept_name
  FROM tmp_030_og_219_1787233362
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_030_og_219_1787233362.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 227 ----
SELECT q01.*
FROM (
  SELECT value_as_concept_name
  FROM tmp_030_og_219_1787233362
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_030_og_219_1787233362.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 228 ----
SELECT q01.*
FROM (
  SELECT previous_measurement
  FROM tmp_030_og_219_1787233362
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_030_og_219_1787233362.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 229 ----
SELECT q01.*
FROM (
  SELECT days_between_measurements
  FROM tmp_030_og_219_1787233362
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (tmp_030_og_219_1787233362.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 230 ----
SELECT
  cohort_name,
  tmp_030_og_219_1787233362.codelist_name AS codelist_name,
  days_between_measurements,
  subject_id
FROM tmp_030_og_219_1787233362
INNER JOIN (
  SELECT DISTINCT codelist_name
  FROM tmp_030_og_218_1787233362
  WHERE (codelist_name = 'hemoglobin')
) RHS
  ON (tmp_030_og_219_1787233362.codelist_name = RHS.codelist_name);

-- ---- statement 231 ----
CREATE TABLE main.tmp_030_og_220_1787233363 AS SELECT
  cohort_name,
  codelist_name,
  overall,
  subject_id,
  COUNT(*) AS measurements_per_subject
FROM (
  SELECT tmp_030_og_219_1787233362.*, 'overall' AS overall
  FROM tmp_030_og_219_1787233362
) q01
GROUP BY cohort_name, codelist_name, overall, subject_id;

-- ---- statement 232 ----
SELECT * FROM tmp_030_og_220_1787233363 WHERE FALSE;

-- ---- statement 233 ----
SELECT *
FROM tmp_030_og_220_1787233363 q01
WHERE (0 = 1);

-- ---- statement 234 ----
SELECT COUNT(*) AS n
FROM (
  SELECT tmp_030_og_220_1787233363.*
  FROM tmp_030_og_220_1787233363
  LIMIT 1
) q01;

-- ---- statement 235 ----
SELECT cohort_name
FROM tmp_030_og_220_1787233363
LIMIT 1;

-- ---- statement 236 ----
SELECT codelist_name
FROM tmp_030_og_220_1787233363
LIMIT 1;

-- ---- statement 237 ----
SELECT overall
FROM tmp_030_og_220_1787233363
LIMIT 1;

-- ---- statement 238 ----
SELECT subject_id
FROM tmp_030_og_220_1787233363
LIMIT 1;

-- ---- statement 239 ----
SELECT measurements_per_subject
FROM tmp_030_og_220_1787233363
LIMIT 1;

-- ---- statement 240 ----
SELECT overall, cohort_name, codelist_name, measurements_per_subject, subject_id
FROM tmp_030_og_220_1787233363;

-- ---- statement 241 ----
SELECT *
FROM study_cohorts_set;

-- ---- statement 242 ----
SELECT *
FROM study_cohorts_attrition;

-- ---- statement 243 ----
SELECT COUNT(*) AS n
FROM (
  SELECT study_cohorts.*
  FROM study_cohorts
  LIMIT 1
) q01;

-- ---- statement 244 ----
SELECT study_cohorts.*
FROM study_cohorts
WHERE (cohort_definition_id = 1);

-- ---- statement 245 ----
SELECT *
FROM study_cohorts_codelist;

-- ---- statement 246 ----
SELECT study_cohorts.*
FROM study_cohorts
WHERE (cohort_definition_id = 2);

-- ---- statement 247 ----
SELECT study_cohorts.*
FROM study_cohorts
WHERE (cohort_definition_id = 3);

-- ---- statement 248 ----
SELECT study_cohorts.*
FROM study_cohorts
WHERE (cohort_definition_id = 4);

-- ---- statement 249 ----
SELECT *
FROM tmp_030_og_218_1787233362;

-- ---- statement 250 ----
SELECT COUNT(*) AS n
FROM (
  SELECT q01.*
  FROM (
    SELECT
      cohort_definition_id,
      subject_id,
      cohort_start_date,
      record_id,
      LHS.codelist_name AS codelist_name,
      concept_id,
      unit_concept_id,
      value_as_number,
      source_concept_id,
      cohort_name,
      cohort_end_date,
      unit_concept_name,
      source_concept_name,
      previous_measurement,
      days_between_measurements,
      overall
    FROM (
      SELECT tmp_030_og_219_1787233362.*, 'overall' AS overall
      FROM tmp_030_og_219_1787233362
    ) LHS
    INNER JOIN (
      SELECT DISTINCT codelist_name
      FROM tmp_030_og_218_1787233362
      WHERE (codelist_name = 'hemoglobin')
    ) RHS
      ON (LHS.codelist_name = RHS.codelist_name)
  ) q01
  LIMIT 1
) q01;

-- ---- statement 251 ----
SELECT q01.*
FROM (
  SELECT cohort_definition_id
  FROM (
    SELECT tmp_030_og_219_1787233362.*, 'overall' AS overall
    FROM tmp_030_og_219_1787233362
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 252 ----
SELECT q01.*
FROM (
  SELECT subject_id
  FROM (
    SELECT tmp_030_og_219_1787233362.*, 'overall' AS overall
    FROM tmp_030_og_219_1787233362
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 253 ----
SELECT q01.*
FROM (
  SELECT cohort_start_date
  FROM (
    SELECT tmp_030_og_219_1787233362.*, 'overall' AS overall
    FROM tmp_030_og_219_1787233362
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 254 ----
SELECT q01.*
FROM (
  SELECT record_id
  FROM (
    SELECT tmp_030_og_219_1787233362.*, 'overall' AS overall
    FROM tmp_030_og_219_1787233362
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 255 ----
SELECT q01.*
FROM (
  SELECT LHS.codelist_name AS codelist_name
  FROM (
    SELECT tmp_030_og_219_1787233362.*, 'overall' AS overall
    FROM tmp_030_og_219_1787233362
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 256 ----
SELECT q01.*
FROM (
  SELECT concept_id
  FROM (
    SELECT tmp_030_og_219_1787233362.*, 'overall' AS overall
    FROM tmp_030_og_219_1787233362
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 257 ----
SELECT q01.*
FROM (
  SELECT unit_concept_id
  FROM (
    SELECT tmp_030_og_219_1787233362.*, 'overall' AS overall
    FROM tmp_030_og_219_1787233362
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 258 ----
SELECT q01.*
FROM (
  SELECT value_as_number
  FROM (
    SELECT tmp_030_og_219_1787233362.*, 'overall' AS overall
    FROM tmp_030_og_219_1787233362
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 259 ----
SELECT q01.*
FROM (
  SELECT source_concept_id
  FROM (
    SELECT tmp_030_og_219_1787233362.*, 'overall' AS overall
    FROM tmp_030_og_219_1787233362
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 260 ----
SELECT q01.*
FROM (
  SELECT cohort_name
  FROM (
    SELECT tmp_030_og_219_1787233362.*, 'overall' AS overall
    FROM tmp_030_og_219_1787233362
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 261 ----
SELECT q01.*
FROM (
  SELECT cohort_end_date
  FROM (
    SELECT tmp_030_og_219_1787233362.*, 'overall' AS overall
    FROM tmp_030_og_219_1787233362
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 262 ----
SELECT q01.*
FROM (
  SELECT unit_concept_name
  FROM (
    SELECT tmp_030_og_219_1787233362.*, 'overall' AS overall
    FROM tmp_030_og_219_1787233362
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 263 ----
SELECT q01.*
FROM (
  SELECT source_concept_name
  FROM (
    SELECT tmp_030_og_219_1787233362.*, 'overall' AS overall
    FROM tmp_030_og_219_1787233362
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 264 ----
SELECT q01.*
FROM (
  SELECT previous_measurement
  FROM (
    SELECT tmp_030_og_219_1787233362.*, 'overall' AS overall
    FROM tmp_030_og_219_1787233362
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 265 ----
SELECT q01.*
FROM (
  SELECT days_between_measurements
  FROM (
    SELECT tmp_030_og_219_1787233362.*, 'overall' AS overall
    FROM tmp_030_og_219_1787233362
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 266 ----
SELECT q01.*
FROM (
  SELECT overall
  FROM (
    SELECT tmp_030_og_219_1787233362.*, 'overall' AS overall
    FROM tmp_030_og_219_1787233362
  ) LHS
  INNER JOIN (
    SELECT DISTINCT codelist_name
    FROM tmp_030_og_218_1787233362
    WHERE (codelist_name = 'hemoglobin')
  ) RHS
    ON (LHS.codelist_name = RHS.codelist_name)
) q01
LIMIT 1;

-- ---- statement 267 ----
SELECT
  cohort_name,
  LHS.codelist_name AS codelist_name,
  unit_concept_id,
  unit_concept_name,
  concept_id,
  source_concept_id,
  source_concept_name,
  value_as_number,
  subject_id
FROM (
  SELECT tmp_030_og_219_1787233362.*, 'overall' AS overall
  FROM tmp_030_og_219_1787233362
) LHS
INNER JOIN (
  SELECT DISTINCT codelist_name
  FROM tmp_030_og_218_1787233362
  WHERE (codelist_name = 'hemoglobin')
) RHS
  ON (LHS.codelist_name = RHS.codelist_name);

-- ---- statement 268 ----
SELECT LHS.*
FROM (
  SELECT tmp_030_og_219_1787233362.*, 'overall' AS overall
  FROM tmp_030_og_219_1787233362
) LHS
INNER JOIN (
  SELECT DISTINCT codelist_name
  FROM tmp_030_og_218_1787233362
  WHERE (codelist_name = 'hemoglobin')
) RHS
  ON (LHS.codelist_name = RHS.codelist_name);

-- ---- statement 269 ----
DROP TABLE tmp_030_og_219_1787233362_attrition;

-- ---- statement 270 ----
DROP TABLE tmp_030_og_219_1787233362_codelist;

-- ---- statement 271 ----
DROP TABLE tmp_030_og_219_1787233362_set;

-- ---- statement 272 ----
DROP TABLE tmp_030_og_220_1787233363;
