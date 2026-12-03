-- CodelistGenerator runtime SQL (242 unique statements captured from a duckdb Eunomia CDM via capture_runtime_sql.R; duckdb dialect)

-- ---- statement 1 ----
SELECT DISTINCT domain_id
FROM (
  SELECT
    concept_id,
    concept_name,
    domain_id,
    vocabulary_id,
    concept_class_id,
    CASE
WHEN ((standard_concept IS NULL)) THEN 'non-standard'
WHEN (standard_concept = 'C') THEN 'classification'
WHEN (standard_concept = 'S') THEN 'standard'
END AS standard_concept,
    concept_code,
    valid_start_date,
    valid_end_date,
    invalid_reason
  FROM concept
) q01
WHERE (standard_concept IN ('standard'));

-- ---- statement 2 ----
SELECT * FROM og_028_1787232977 WHERE FALSE;

-- ---- statement 3 ----
CREATE TEMPORARY TABLE 
og_028_1787232977 AS
SELECT q01.*
FROM (
  SELECT
    concept_id,
    concept_name,
    LOWER(domain_id) AS domain_id,
    vocabulary_id,
    concept_class_id,
    CASE
WHEN ((standard_concept IS NULL)) THEN 'non-standard'
WHEN (standard_concept = 'C') THEN 'classification'
WHEN (standard_concept = 'S') THEN 'standard'
ELSE TRY_CAST(standard_concept AS TEXT)
END AS standard_concept,
    concept_code,
    valid_start_date,
    valid_end_date,
    invalid_reason
  FROM concept
) q01
WHERE (standard_concept IN ('standard')) AND (domain_id IN ('condition'));

-- ---- statement 4 ----
SELECT * FROM og_029_1787232977 WHERE FALSE;

-- ---- statement 5 ----
CREATE TEMPORARY TABLE 
og_029_1787232977 AS
SELECT q01.*
FROM (
  SELECT
    concept_id,
    LOWER(concept_name) AS concept_name,
    domain_id,
    vocabulary_id,
    concept_class_id,
    standard_concept,
    concept_code,
    valid_start_date,
    valid_end_date,
    invalid_reason
  FROM og_028_1787232977
  WHERE (domain_id IN ('condition'))
) q01
WHERE (concept_name LIKE '%sinusitis%');

-- ---- statement 6 ----
SELECT * FROM og_030_1787232977 WHERE FALSE;

-- ---- statement 7 ----
CREATE TEMPORARY TABLE 
og_030_1787232977 AS
SELECT q01.*, 'From initial search' AS found_from, 1 AS found_id
FROM (
  SELECT DISTINCT og_029_1787232977.*
  FROM og_029_1787232977
) q01;

-- ---- statement 8 ----
SELECT COUNT(*) AS n
FROM (
  SELECT og_030_1787232977.*
  FROM og_030_1787232977
  LIMIT 10
) q01;

-- ---- statement 9 ----
SELECT * FROM og_031_1787232977 WHERE FALSE;

-- ---- statement 10 ----
CREATE TEMPORARY TABLE 
og_031_1787232977 AS
SELECT DISTINCT q01.*
FROM (
  SELECT descendant_concept_id AS concept_id
  FROM og_030_1787232977
  LEFT JOIN concept_ancestor
    ON (og_030_1787232977.concept_id = concept_ancestor.ancestor_concept_id)
) q01;

-- ---- statement 11 ----
SELECT * FROM og_032_1787232977 WHERE FALSE;

-- ---- statement 12 ----
CREATE TEMPORARY TABLE 
og_032_1787232977 AS
SELECT
  og_031_1787232977.concept_id AS concept_id,
  concept_name,
  domain_id,
  vocabulary_id,
  concept_class_id,
  standard_concept,
  concept_code,
  valid_start_date,
  valid_end_date,
  invalid_reason
FROM og_031_1787232977
LEFT JOIN og_028_1787232977
  ON (og_031_1787232977.concept_id = og_028_1787232977.concept_id);

-- ---- statement 13 ----
SELECT * FROM og_033_1787232977 WHERE FALSE;

-- ---- statement 14 ----
CREATE TEMPORARY TABLE 
og_033_1787232977 AS
SELECT *
FROM og_030_1787232977

UNION ALL

SELECT LHS.*
FROM (
  SELECT og_032_1787232977.*, 'From descendants' AS found_from, 3 AS found_id
  FROM og_032_1787232977
) LHS
WHERE NOT EXISTS (
  SELECT 1 FROM og_030_1787232977
  WHERE (LHS.concept_id = og_030_1787232977.concept_id)
);

-- ---- statement 15 ----
SELECT DISTINCT q01.*
FROM (
  SELECT
    og_033_1787232977.concept_id AS concept_id,
    found_from,
    found_id,
    concept.concept_name AS concept_name,
    concept.domain_id AS domain_id,
    concept.vocabulary_id AS vocabulary_id,
    concept.standard_concept AS standard_concept
  FROM og_033_1787232977
  INNER JOIN concept
    ON (og_033_1787232977.concept_id = concept.concept_id)
) q01;

-- ---- statement 16 ----
SELECT table_name FROM information_schema.tables WHERE table_schema = 'main';

-- ---- statement 17 ----
SELECT vocabulary_version
FROM vocabulary
WHERE (vocabulary_id = 'None');

-- ---- statement 18 ----
SELECT concept_id, concept_name, concept_code
FROM concept
WHERE (standard_concept = 'S') AND (concept_class_id = 'Ingredient');

-- ---- statement 19 ----
SELECT * FROM og_034_1787232978 WHERE FALSE;

-- ---- statement 20 ----
CREATE  TABLE og_034_1787232978 AS SELECT #1 FROM _duckdb_write_view_serwyphocq;

-- ---- statement 21 ----
SELECT *
FROM og_034_1787232978 q01
WHERE (0 = 1);

-- ---- statement 22 ----
SELECT * FROM og_035_1787232978 WHERE FALSE;

-- ---- statement 23 ----
CREATE TEMPORARY TABLE 
og_035_1787232978 AS
SELECT
  concept_ancestor.ancestor_concept_id AS ancestor_concept_id,
  descendant_concept_id AS concept_id,
  min_levels_of_separation,
  max_levels_of_separation,
  concept_name,
  domain_id,
  vocabulary_id,
  concept_class_id,
  standard_concept,
  concept_code,
  valid_start_date,
  valid_end_date,
  invalid_reason
FROM concept_ancestor
INNER JOIN og_034_1787232978
  ON (concept_ancestor.ancestor_concept_id = og_034_1787232978.ancestor_concept_id)
LEFT JOIN concept
  ON (concept_ancestor.descendant_concept_id = concept.concept_id);

-- ---- statement 24 ----
SELECT *
FROM og_035_1787232978;

-- ---- statement 25 ----
DROP TABLE og_034_1787232978;

-- ---- statement 26 ----
SELECT * FROM og_036_1787232978id_cay WHERE FALSE;

-- ---- statement 27 ----
CREATE  TABLE og_036_1787232978id_cay AS SELECT #1 FROM _duckdb_write_view_yceosltjwx;

-- ---- statement 28 ----
SELECT *
FROM og_036_1787232978id_cay q01
WHERE (0 = 1);

-- ---- statement 29 ----
SELECT * FROM og_037_1787232978id_odn WHERE FALSE;

-- ---- statement 30 ----
CREATE  TABLE og_037_1787232978id_odn AS SELECT #1,#2,#3,#4,#5,#6,#7,#8 FROM _duckdb_write_view_iatqpthvwh;

-- ---- statement 31 ----
SELECT *
FROM og_037_1787232978id_odn q02
WHERE (0 = 1);

-- ---- statement 32 ----
CREATE TABLE main.ogbct_temp_table AS SELECT
  LHS.*,
  "table",
  standard_concept,
  source_concept,
  source_concept_value,
  type_concept,
  start_date_name,
  end_date_name
FROM (
  SELECT concept_id, LOWER(domain_id) AS domain_id
  FROM (
    SELECT og_036_1787232978id_cay.concept_id AS concept_id, domain_id
    FROM og_036_1787232978id_cay
    LEFT JOIN concept
      ON (og_036_1787232978id_cay.concept_id = concept.concept_id)
  ) q01
) LHS
LEFT JOIN og_037_1787232978id_odn
  ON (LHS.domain_id = og_037_1787232978id_odn.domain_id);

-- ---- statement 33 ----
SELECT * FROM ogbct_temp_table WHERE FALSE;

-- ---- statement 34 ----
SELECT *
FROM ogbct_temp_table q01
WHERE (0 = 1);

-- ---- statement 35 ----
DROP TABLE og_036_1787232978id_cay;

-- ---- statement 36 ----
CREATE TABLE main.og_036_1787232978id_cay AS SELECT *
FROM ogbct_temp_table;

-- ---- statement 37 ----
DROP TABLE ogbct_temp_table;

-- ---- statement 38 ----
DROP TABLE og_037_1787232978id_odn;

-- ---- statement 39 ----
SELECT *
FROM og_036_1787232978id_cay;

-- ---- statement 40 ----
SELECT * FROM og_041_1787232978id_ztn WHERE FALSE;

-- ---- statement 41 ----
CREATE  TABLE og_041_1787232978id_ztn AS SELECT #1,#2 FROM _duckdb_write_view_fkgqkezgce;

-- ---- statement 42 ----
SELECT *
FROM og_041_1787232978id_ztn q01
WHERE (0 = 1);

-- ---- statement 43 ----
CREATE TABLE main.og_038_1787232978id_tob_grr AS SELECT LHS.*, domain_id
FROM (
  SELECT
    person_id,
    condition_concept_id AS standard_concept_id,
    condition_source_concept_id AS source_concept_id,
    condition_source_value AS source_concept_value,
    condition_type_concept_id AS type_concept_id,
    'condition_occurrence' AS "table",
    condition_start_date AS start_date
  FROM condition_occurrence
) LHS
INNER JOIN og_041_1787232978id_ztn
  ON (LHS.standard_concept_id = og_041_1787232978id_ztn.concept_id);

-- ---- statement 44 ----
SELECT * FROM og_038_1787232978id_tob_grr WHERE FALSE;

-- ---- statement 45 ----
SELECT *
FROM og_038_1787232978id_tob_grr q01
WHERE (0 = 1);

-- ---- statement 46 ----
DROP TABLE og_041_1787232978id_ztn;

-- ---- statement 47 ----
SELECT COUNT(*) AS n
FROM (
  SELECT og_038_1787232978id_tob_grr.*
  FROM og_038_1787232978id_tob_grr
  LIMIT 1
) q01;

-- ---- statement 48 ----
CREATE TABLE main.og_038_1787232978id_tob_grr_cr AS SELECT
  person_id,
  standard_concept_id,
  source_concept_id,
  source_concept_value,
  type_concept_id,
  "table",
  start_date,
  domain_id,
  CASE WHEN ((standard_concept_name IS NULL)) THEN 'NA' WHEN NOT ((standard_concept_name IS NULL)) THEN standard_concept_name END AS standard_concept_name,
  CASE WHEN ((source_concept_name IS NULL)) THEN 'NA' WHEN NOT ((source_concept_name IS NULL)) THEN source_concept_name END AS source_concept_name,
  CASE WHEN ((type_concept_name IS NULL)) THEN 'NA' WHEN NOT ((type_concept_name IS NULL)) THEN type_concept_name END AS type_concept_name
FROM (
  SELECT
    og_038_1787232978id_tob_grr.*,
    "concept...2".concept_name AS standard_concept_name,
    "concept...3".concept_name AS source_concept_name,
    "concept...4".concept_name AS type_concept_name
  FROM og_038_1787232978id_tob_grr
  LEFT JOIN concept "concept...2"
    ON (og_038_1787232978id_tob_grr.standard_concept_id = "concept...2".concept_id)
  LEFT JOIN concept "concept...3"
    ON (og_038_1787232978id_tob_grr.source_concept_id = "concept...3".concept_id)
  LEFT JOIN concept "concept...4"
    ON (og_038_1787232978id_tob_grr.type_concept_id = "concept...4".concept_id)
) q01;

-- ---- statement 49 ----
SELECT * FROM og_038_1787232978id_tob_grr_cr WHERE FALSE;

-- ---- statement 50 ----
SELECT *
FROM og_038_1787232978id_tob_grr_cr q01
WHERE (0 = 1);

-- ---- statement 51 ----
SELECT COUNT(*) AS n
FROM (
  SELECT og_038_1787232978id_tob_grr_cr.*
  FROM og_038_1787232978id_tob_grr_cr
  LIMIT 1
) q01;

-- ---- statement 52 ----
SELECT COUNT(*) AS estimate_value
FROM og_038_1787232978id_tob_grr_cr;

-- ---- statement 53 ----
SELECT
  standard_concept_id,
  standard_concept_name,
  source_concept_id,
  source_concept_name,
  source_concept_value,
  type_concept_id,
  type_concept_name,
  domain_id,
  "table",
  COUNT(*) AS estimate_value
FROM og_038_1787232978id_tob_grr_cr
GROUP BY
  standard_concept_id,
  standard_concept_name,
  source_concept_id,
  source_concept_name,
  source_concept_value,
  type_concept_id,
  type_concept_name,
  domain_id,
  "table";

-- ---- statement 54 ----
SELECT COUNT(*) AS estimate_value
FROM (
  SELECT DISTINCT person_id
  FROM og_038_1787232978id_tob_grr_cr
) q01;

-- ---- statement 55 ----
SELECT
  standard_concept_id,
  standard_concept_name,
  source_concept_id,
  source_concept_name,
  type_concept_name,
  source_concept_value,
  type_concept_id,
  domain_id,
  "table",
  COUNT(*) AS estimate_value
FROM (
  SELECT DISTINCT
    person_id,
    standard_concept_id,
    standard_concept_name,
    source_concept_id,
    source_concept_name,
    source_concept_value,
    type_concept_id,
    type_concept_name,
    domain_id,
    "table"
  FROM og_038_1787232978id_tob_grr_cr
) q01
GROUP BY
  standard_concept_id,
  standard_concept_name,
  source_concept_id,
  source_concept_name,
  type_concept_name,
  source_concept_value,
  type_concept_id,
  domain_id,
  "table";

-- ---- statement 56 ----
DROP TABLE og_038_1787232978id_tob_grr;

-- ---- statement 57 ----
DROP TABLE og_038_1787232978id_tob_grr_cr;

-- ---- statement 58 ----
SELECT concept_id, concept_name, concept_code
FROM concept
WHERE (vocabulary_id = 'ATC') AND (concept_class_id IN ('ATC 1st'));

-- ---- statement 59 ----
SELECT
  LHS.concept_id AS concept_id,
  concept_name,
  domain_id,
  vocabulary_id,
  concept_class_id,
  standard_concept,
  concept_code,
  valid_start_date,
  valid_end_date,
  invalid_reason
FROM (
  SELECT DISTINCT descendant_concept_id AS concept_id
  FROM concept_ancestor
  WHERE (ancestor_concept_id IN (192671))
) LHS
LEFT JOIN concept
  ON (LHS.concept_id = concept.concept_id);

-- ---- statement 60 ----
SELECT * FROM og_200_1787233360 WHERE FALSE;

-- ---- statement 61 ----
CREATE TEMPORARY TABLE 
og_200_1787233360 AS
SELECT q01.*
FROM (
  SELECT
    concept_id,
    concept_name,
    LOWER(domain_id) AS domain_id,
    vocabulary_id,
    concept_class_id,
    CASE
WHEN ((standard_concept IS NULL)) THEN 'non-standard'
WHEN (standard_concept = 'C') THEN 'classification'
WHEN (standard_concept = 'S') THEN 'standard'
ELSE TRY_CAST(standard_concept AS TEXT)
END AS standard_concept,
    concept_code,
    valid_start_date,
    valid_end_date,
    invalid_reason
  FROM concept
) q01
WHERE (standard_concept IN ('standard')) AND (domain_id IN ('condition'));

-- ---- statement 62 ----
SELECT * FROM og_201_1787233360 WHERE FALSE;

-- ---- statement 63 ----
CREATE TEMPORARY TABLE 
og_201_1787233360 AS
SELECT q01.*
FROM (
  SELECT
    concept_id,
    LOWER(concept_name) AS concept_name,
    domain_id,
    vocabulary_id,
    concept_class_id,
    standard_concept,
    concept_code,
    valid_start_date,
    valid_end_date,
    invalid_reason
  FROM og_200_1787233360
  WHERE (domain_id IN ('condition'))
) q01
WHERE
  (concept_name LIKE '%gastrointestinal%') AND
  (concept_name LIKE '%hemorrhage%');

-- ---- statement 64 ----
SELECT * FROM og_202_1787233360 WHERE FALSE;

-- ---- statement 65 ----
CREATE TEMPORARY TABLE 
og_202_1787233360 AS
SELECT q01.*, 'From initial search' AS found_from, 1 AS found_id
FROM (
  SELECT DISTINCT og_201_1787233360.*
  FROM og_201_1787233360
) q01;

-- ---- statement 66 ----
SELECT COUNT(*) AS n
FROM (
  SELECT og_202_1787233360.*
  FROM og_202_1787233360
  LIMIT 10
) q01;

-- ---- statement 67 ----
SELECT * FROM og_203_1787233360 WHERE FALSE;

-- ---- statement 68 ----
CREATE TEMPORARY TABLE 
og_203_1787233360 AS
SELECT DISTINCT q01.*
FROM (
  SELECT descendant_concept_id AS concept_id
  FROM og_202_1787233360
  LEFT JOIN concept_ancestor
    ON (og_202_1787233360.concept_id = concept_ancestor.ancestor_concept_id)
) q01;

-- ---- statement 69 ----
SELECT * FROM og_204_1787233360 WHERE FALSE;

-- ---- statement 70 ----
CREATE TEMPORARY TABLE 
og_204_1787233360 AS
SELECT
  og_203_1787233360.concept_id AS concept_id,
  concept_name,
  domain_id,
  vocabulary_id,
  concept_class_id,
  standard_concept,
  concept_code,
  valid_start_date,
  valid_end_date,
  invalid_reason
FROM og_203_1787233360
LEFT JOIN og_200_1787233360
  ON (og_203_1787233360.concept_id = og_200_1787233360.concept_id);

-- ---- statement 71 ----
SELECT * FROM og_205_1787233360 WHERE FALSE;

-- ---- statement 72 ----
CREATE TEMPORARY TABLE 
og_205_1787233360 AS
SELECT *
FROM og_202_1787233360

UNION ALL

SELECT LHS.*
FROM (
  SELECT og_204_1787233360.*, 'From descendants' AS found_from, 3 AS found_id
  FROM og_204_1787233360
) LHS
WHERE NOT EXISTS (
  SELECT 1 FROM og_202_1787233360
  WHERE (LHS.concept_id = og_202_1787233360.concept_id)
);

-- ---- statement 73 ----
SELECT DISTINCT q01.*
FROM (
  SELECT
    og_205_1787233360.concept_id AS concept_id,
    found_from,
    found_id,
    concept.concept_name AS concept_name,
    concept.domain_id AS domain_id,
    concept.vocabulary_id AS vocabulary_id,
    concept.standard_concept AS standard_concept
  FROM og_205_1787233360
  INNER JOIN concept
    ON (og_205_1787233360.concept_id = concept.concept_id)
) q01;

-- ---- statement 74 ----
SELECT DISTINCT UPPER(vocabulary_id) AS vocabulary_id
FROM concept;

-- ---- statement 75 ----
SELECT *
FROM study_cohorts_set;

-- ---- statement 76 ----
SELECT * FROM og_003_1787233461 WHERE FALSE;

-- ---- statement 77 ----
CREATE TEMPORARY TABLE 
og_003_1787233461 AS
SELECT q01.*
FROM (
  SELECT
    concept_id,
    concept_name,
    LOWER(domain_id) AS domain_id,
    vocabulary_id,
    concept_class_id,
    CASE
WHEN ((standard_concept IS NULL)) THEN 'non-standard'
WHEN (standard_concept = 'C') THEN 'classification'
WHEN (standard_concept = 'S') THEN 'standard'
ELSE TRY_CAST(standard_concept AS TEXT)
END AS standard_concept,
    concept_code,
    valid_start_date,
    valid_end_date,
    invalid_reason
  FROM concept
) q01
WHERE (standard_concept IN ('standard')) AND (domain_id IN ('condition'));

-- ---- statement 78 ----
SELECT * FROM og_004_1787233461 WHERE FALSE;

-- ---- statement 79 ----
CREATE TEMPORARY TABLE 
og_004_1787233461 AS
SELECT q01.*
FROM (
  SELECT
    concept_id,
    LOWER(concept_name) AS concept_name,
    domain_id,
    vocabulary_id,
    concept_class_id,
    standard_concept,
    concept_code,
    valid_start_date,
    valid_end_date,
    invalid_reason
  FROM og_003_1787233461
  WHERE (domain_id IN ('condition'))
) q01
WHERE
  (concept_name LIKE '%gastrointestinal%') AND
  (concept_name LIKE '%hemorrhage%');

-- ---- statement 80 ----
SELECT * FROM og_005_1787233461 WHERE FALSE;

-- ---- statement 81 ----
CREATE TEMPORARY TABLE 
og_005_1787233461 AS
SELECT q01.*, 'From initial search' AS found_from, 1 AS found_id
FROM (
  SELECT DISTINCT og_004_1787233461.*
  FROM og_004_1787233461
) q01;

-- ---- statement 82 ----
SELECT COUNT(*) AS n
FROM (
  SELECT og_005_1787233461.*
  FROM og_005_1787233461
  LIMIT 10
) q01;

-- ---- statement 83 ----
SELECT * FROM og_006_1787233461 WHERE FALSE;

-- ---- statement 84 ----
CREATE TEMPORARY TABLE 
og_006_1787233461 AS
SELECT DISTINCT q01.*
FROM (
  SELECT descendant_concept_id AS concept_id
  FROM og_005_1787233461
  LEFT JOIN concept_ancestor
    ON (og_005_1787233461.concept_id = concept_ancestor.ancestor_concept_id)
) q01;

-- ---- statement 85 ----
SELECT * FROM og_007_1787233461 WHERE FALSE;

-- ---- statement 86 ----
CREATE TEMPORARY TABLE 
og_007_1787233461 AS
SELECT
  og_006_1787233461.concept_id AS concept_id,
  concept_name,
  domain_id,
  vocabulary_id,
  concept_class_id,
  standard_concept,
  concept_code,
  valid_start_date,
  valid_end_date,
  invalid_reason
FROM og_006_1787233461
LEFT JOIN og_003_1787233461
  ON (og_006_1787233461.concept_id = og_003_1787233461.concept_id);

-- ---- statement 87 ----
SELECT * FROM og_008_1787233461 WHERE FALSE;

-- ---- statement 88 ----
CREATE TEMPORARY TABLE 
og_008_1787233461 AS
SELECT *
FROM og_005_1787233461

UNION ALL

SELECT LHS.*
FROM (
  SELECT og_007_1787233461.*, 'From descendants' AS found_from, 3 AS found_id
  FROM og_007_1787233461
) LHS
WHERE NOT EXISTS (
  SELECT 1 FROM og_005_1787233461
  WHERE (LHS.concept_id = og_005_1787233461.concept_id)
);

-- ---- statement 89 ----
SELECT DISTINCT q01.*
FROM (
  SELECT
    og_008_1787233461.concept_id AS concept_id,
    found_from,
    found_id,
    concept.concept_name AS concept_name,
    concept.domain_id AS domain_id,
    concept.vocabulary_id AS vocabulary_id,
    concept.standard_concept AS standard_concept
  FROM og_008_1787233461
  INNER JOIN concept
    ON (og_008_1787233461.concept_id = concept.concept_id)
) q01;

-- ---- statement 90 ----
SELECT DISTINCT q01.*
FROM (
  SELECT LHS.*, concept_id_1
  FROM (
    SELECT
      concept_id,
      concept_name,
      domain_id,
      UPPER(vocabulary_id) AS vocabulary_id,
      concept_class_id,
      standard_concept,
      concept_code,
      valid_start_date,
      valid_end_date,
      invalid_reason
    FROM concept
  ) LHS
  INNER JOIN (
    SELECT concept_id_1, concept_id_2 AS concept_id
    FROM concept_relationship
    WHERE (relationship_id = 'Mapped from') AND (concept_id_1 IN (192671))
  ) RHS
    ON (LHS.concept_id = RHS.concept_id)
) q01
WHERE (vocabulary_id IN ('ICD10CM'));

-- ---- statement 91 ----
SELECT
  concept_id,
  concept_name,
  domain_id,
  UPPER(vocabulary_id) AS vocabulary_id,
  concept_class_id,
  standard_concept,
  concept_code,
  valid_start_date,
  valid_end_date,
  invalid_reason
FROM concept
WHERE (concept_id IN (192671));

-- ---- statement 92 ----
SELECT * FROM og_009_1787233461id_zgb WHERE FALSE;

-- ---- statement 93 ----
CREATE  TABLE og_009_1787233461id_zgb AS SELECT #1 FROM _duckdb_write_view_eydfgwanxp;

-- ---- statement 94 ----
SELECT *
FROM og_009_1787233461id_zgb q01
WHERE (0 = 1);

-- ---- statement 95 ----
SELECT * FROM og_010_1787233461id_fkg WHERE FALSE;

-- ---- statement 96 ----
CREATE  TABLE og_010_1787233461id_fkg AS SELECT #1,#2,#3,#4,#5,#6,#7,#8 FROM _duckdb_write_view_wgdteoeaac;

-- ---- statement 97 ----
SELECT *
FROM og_010_1787233461id_fkg q02
WHERE (0 = 1);

-- ---- statement 98 ----
CREATE TABLE main.xktvc_temp_table AS SELECT
  LHS.*,
  "table",
  standard_concept,
  source_concept,
  source_concept_value,
  type_concept,
  start_date_name,
  end_date_name
FROM (
  SELECT concept_id, LOWER(domain_id) AS domain_id
  FROM (
    SELECT og_009_1787233461id_zgb.concept_id AS concept_id, domain_id
    FROM og_009_1787233461id_zgb
    LEFT JOIN concept
      ON (og_009_1787233461id_zgb.concept_id = concept.concept_id)
  ) q01
) LHS
LEFT JOIN og_010_1787233461id_fkg
  ON (LHS.domain_id = og_010_1787233461id_fkg.domain_id);

-- ---- statement 99 ----
SELECT * FROM xktvc_temp_table WHERE FALSE;

-- ---- statement 100 ----
SELECT *
FROM xktvc_temp_table q01
WHERE (0 = 1);

-- ---- statement 101 ----
DROP TABLE og_009_1787233461id_zgb;

-- ---- statement 102 ----
CREATE TABLE main.og_009_1787233461id_zgb AS SELECT *
FROM xktvc_temp_table;

-- ---- statement 103 ----
DROP TABLE xktvc_temp_table;

-- ---- statement 104 ----
DROP TABLE og_010_1787233461id_fkg;

-- ---- statement 105 ----
SELECT *
FROM og_009_1787233461id_zgb;

-- ---- statement 106 ----
CREATE TABLE main.og_012_1787233461 AS SELECT
  condition_occurrence.person_id AS person_id,
  condition_start_date,
  condition_end_date,
  condition_concept_id,
  condition_source_concept_id,
  condition_source_value,
  condition_type_concept_id
FROM condition_occurrence
INNER JOIN (
  SELECT DISTINCT subject_id AS person_id
  FROM study_cohorts
  WHERE (cohort_definition_id IN (3))
) RHS
  ON (condition_occurrence.person_id = RHS.person_id);

-- ---- statement 107 ----
SELECT * FROM og_012_1787233461 WHERE FALSE;

-- ---- statement 108 ----
SELECT *
FROM og_012_1787233461 q01
WHERE (0 = 1);

-- ---- statement 109 ----
SELECT * FROM og_014_1787233462id_ttn WHERE FALSE;

-- ---- statement 110 ----
CREATE  TABLE og_014_1787233462id_ttn AS SELECT #1,#2 FROM _duckdb_write_view_srjrjtnrzs;

-- ---- statement 111 ----
SELECT *
FROM og_014_1787233462id_ttn q02
WHERE (0 = 1);

-- ---- statement 112 ----
CREATE TABLE main.og_011_1787233461id_wts_grr AS SELECT LHS.*, domain_id
FROM (
  SELECT
    person_id,
    condition_concept_id AS standard_concept_id,
    condition_source_concept_id AS source_concept_id,
    condition_source_value AS source_concept_value,
    condition_type_concept_id AS type_concept_id,
    'condition_occurrence' AS "table",
    condition_start_date AS start_date
  FROM og_012_1787233461
) LHS
INNER JOIN og_014_1787233462id_ttn
  ON (LHS.standard_concept_id = og_014_1787233462id_ttn.concept_id);

-- ---- statement 113 ----
SELECT * FROM og_011_1787233461id_wts_grr WHERE FALSE;

-- ---- statement 114 ----
SELECT *
FROM og_011_1787233461id_wts_grr q01
WHERE (0 = 1);

-- ---- statement 115 ----
DROP TABLE og_014_1787233462id_ttn;

-- ---- statement 116 ----
SELECT COUNT(*) AS n
FROM (
  SELECT og_011_1787233461id_wts_grr.*
  FROM og_011_1787233461id_wts_grr
  LIMIT 1
) q01;

-- ---- statement 117 ----
CREATE TABLE main.og_011_1787233461id_wts_grr_cr AS SELECT
  person_id,
  standard_concept_id,
  source_concept_id,
  source_concept_value,
  type_concept_id,
  "table",
  start_date,
  domain_id,
  CASE WHEN ((standard_concept_name IS NULL)) THEN 'NA' WHEN NOT ((standard_concept_name IS NULL)) THEN standard_concept_name END AS standard_concept_name,
  CASE WHEN ((source_concept_name IS NULL)) THEN 'NA' WHEN NOT ((source_concept_name IS NULL)) THEN source_concept_name END AS source_concept_name,
  CASE WHEN ((type_concept_name IS NULL)) THEN 'NA' WHEN NOT ((type_concept_name IS NULL)) THEN type_concept_name END AS type_concept_name
FROM (
  SELECT
    og_011_1787233461id_wts_grr.*,
    "concept...2".concept_name AS standard_concept_name,
    "concept...3".concept_name AS source_concept_name,
    "concept...4".concept_name AS type_concept_name
  FROM og_011_1787233461id_wts_grr
  LEFT JOIN concept "concept...2"
    ON (og_011_1787233461id_wts_grr.standard_concept_id = "concept...2".concept_id)
  LEFT JOIN concept "concept...3"
    ON (og_011_1787233461id_wts_grr.source_concept_id = "concept...3".concept_id)
  LEFT JOIN concept "concept...4"
    ON (og_011_1787233461id_wts_grr.type_concept_id = "concept...4".concept_id)
) q01;

-- ---- statement 118 ----
SELECT * FROM og_011_1787233461id_wts_grr_cr WHERE FALSE;

-- ---- statement 119 ----
SELECT *
FROM og_011_1787233461id_wts_grr_cr q01
WHERE (0 = 1);

-- ---- statement 120 ----
DROP TABLE og_012_1787233461;

-- ---- statement 121 ----
SELECT COUNT(*) AS n
FROM (
  SELECT og_011_1787233461id_wts_grr_cr.*
  FROM og_011_1787233461id_wts_grr_cr
  LIMIT 1
) q01;

-- ---- statement 122 ----
SELECT COUNT(*) AS estimate_value
FROM og_011_1787233461id_wts_grr_cr;

-- ---- statement 123 ----
SELECT
  standard_concept_id,
  standard_concept_name,
  source_concept_id,
  source_concept_name,
  source_concept_value,
  type_concept_id,
  type_concept_name,
  domain_id,
  "table",
  COUNT(*) AS estimate_value
FROM og_011_1787233461id_wts_grr_cr
GROUP BY
  standard_concept_id,
  standard_concept_name,
  source_concept_id,
  source_concept_name,
  source_concept_value,
  type_concept_id,
  type_concept_name,
  domain_id,
  "table";

-- ---- statement 124 ----
SELECT COUNT(*) AS estimate_value
FROM (
  SELECT DISTINCT person_id
  FROM og_011_1787233461id_wts_grr_cr
) q01;

-- ---- statement 125 ----
SELECT
  standard_concept_id,
  standard_concept_name,
  source_concept_id,
  source_concept_name,
  type_concept_name,
  source_concept_value,
  type_concept_id,
  domain_id,
  "table",
  COUNT(*) AS estimate_value
FROM (
  SELECT DISTINCT
    person_id,
    standard_concept_id,
    standard_concept_name,
    source_concept_id,
    source_concept_name,
    source_concept_value,
    type_concept_id,
    type_concept_name,
    domain_id,
    "table"
  FROM og_011_1787233461id_wts_grr_cr
) q01
GROUP BY
  standard_concept_id,
  standard_concept_name,
  source_concept_id,
  source_concept_name,
  type_concept_name,
  source_concept_value,
  type_concept_id,
  domain_id,
  "table";

-- ---- statement 126 ----
DROP TABLE og_011_1787233461id_wts_grr;

-- ---- statement 127 ----
DROP TABLE og_011_1787233461id_wts_grr_cr;

-- ---- statement 128 ----
SELECT * FROM og_015_1787233462id_uki WHERE FALSE;

-- ---- statement 129 ----
CREATE  TABLE og_015_1787233462id_uki AS SELECT #1 FROM _duckdb_write_view_fnriafptbi;

-- ---- statement 130 ----
SELECT *
FROM og_015_1787233462id_uki q01
WHERE (0 = 1);

-- ---- statement 131 ----
SELECT * FROM og_016_1787233462id_jjt WHERE FALSE;

-- ---- statement 132 ----
CREATE  TABLE og_016_1787233462id_jjt AS SELECT #1,#2,#3,#4,#5,#6,#7,#8 FROM _duckdb_write_view_tahpifokbb;

-- ---- statement 133 ----
SELECT *
FROM og_016_1787233462id_jjt q02
WHERE (0 = 1);

-- ---- statement 134 ----
CREATE TABLE main.hszar_temp_table AS SELECT
  LHS.*,
  "table",
  standard_concept,
  source_concept,
  source_concept_value,
  type_concept,
  start_date_name,
  end_date_name
FROM (
  SELECT concept_id, LOWER(domain_id) AS domain_id
  FROM (
    SELECT og_015_1787233462id_uki.concept_id AS concept_id, domain_id
    FROM og_015_1787233462id_uki
    LEFT JOIN concept
      ON (og_015_1787233462id_uki.concept_id = concept.concept_id)
  ) q01
) LHS
LEFT JOIN og_016_1787233462id_jjt
  ON (LHS.domain_id = og_016_1787233462id_jjt.domain_id);

-- ---- statement 135 ----
SELECT * FROM hszar_temp_table WHERE FALSE;

-- ---- statement 136 ----
SELECT *
FROM hszar_temp_table q01
WHERE (0 = 1);

-- ---- statement 137 ----
DROP TABLE og_015_1787233462id_uki;

-- ---- statement 138 ----
CREATE TABLE main.og_015_1787233462id_uki AS SELECT *
FROM hszar_temp_table;

-- ---- statement 139 ----
DROP TABLE hszar_temp_table;

-- ---- statement 140 ----
DROP TABLE og_016_1787233462id_jjt;

-- ---- statement 141 ----
SELECT *
FROM og_015_1787233462id_uki;

-- ---- statement 142 ----
CREATE TABLE main.og_018_1787233462 AS SELECT
  condition_occurrence.person_id AS person_id,
  condition_start_date,
  condition_end_date,
  condition_concept_id,
  condition_source_concept_id,
  condition_source_value,
  condition_type_concept_id
FROM condition_occurrence
INNER JOIN (
  SELECT DISTINCT subject_id AS person_id
  FROM study_cohorts
  WHERE (cohort_definition_id IN (4))
) RHS
  ON (condition_occurrence.person_id = RHS.person_id);

-- ---- statement 143 ----
SELECT * FROM og_018_1787233462 WHERE FALSE;

-- ---- statement 144 ----
SELECT *
FROM og_018_1787233462 q01
WHERE (0 = 1);

-- ---- statement 145 ----
SELECT * FROM og_020_1787233462id_wxy WHERE FALSE;

-- ---- statement 146 ----
CREATE  TABLE og_020_1787233462id_wxy AS SELECT #1,#2 FROM _duckdb_write_view_qezbuytrib;

-- ---- statement 147 ----
SELECT *
FROM og_020_1787233462id_wxy q02
WHERE (0 = 1);

-- ---- statement 148 ----
CREATE TABLE main.og_017_1787233462id_wob_grr AS SELECT LHS.*, domain_id
FROM (
  SELECT
    person_id,
    condition_concept_id AS standard_concept_id,
    condition_source_concept_id AS source_concept_id,
    condition_source_value AS source_concept_value,
    condition_type_concept_id AS type_concept_id,
    'condition_occurrence' AS "table",
    condition_start_date AS start_date
  FROM og_018_1787233462
) LHS
INNER JOIN og_020_1787233462id_wxy
  ON (LHS.standard_concept_id = og_020_1787233462id_wxy.concept_id);

-- ---- statement 149 ----
SELECT * FROM og_017_1787233462id_wob_grr WHERE FALSE;

-- ---- statement 150 ----
SELECT *
FROM og_017_1787233462id_wob_grr q01
WHERE (0 = 1);

-- ---- statement 151 ----
DROP TABLE og_020_1787233462id_wxy;

-- ---- statement 152 ----
SELECT COUNT(*) AS n
FROM (
  SELECT og_017_1787233462id_wob_grr.*
  FROM og_017_1787233462id_wob_grr
  LIMIT 1
) q01;

-- ---- statement 153 ----
CREATE TABLE main.og_017_1787233462id_wob_grr_cr AS SELECT
  person_id,
  standard_concept_id,
  source_concept_id,
  source_concept_value,
  type_concept_id,
  "table",
  start_date,
  domain_id,
  CASE WHEN ((standard_concept_name IS NULL)) THEN 'NA' WHEN NOT ((standard_concept_name IS NULL)) THEN standard_concept_name END AS standard_concept_name,
  CASE WHEN ((source_concept_name IS NULL)) THEN 'NA' WHEN NOT ((source_concept_name IS NULL)) THEN source_concept_name END AS source_concept_name,
  CASE WHEN ((type_concept_name IS NULL)) THEN 'NA' WHEN NOT ((type_concept_name IS NULL)) THEN type_concept_name END AS type_concept_name
FROM (
  SELECT
    og_017_1787233462id_wob_grr.*,
    "concept...2".concept_name AS standard_concept_name,
    "concept...3".concept_name AS source_concept_name,
    "concept...4".concept_name AS type_concept_name
  FROM og_017_1787233462id_wob_grr
  LEFT JOIN concept "concept...2"
    ON (og_017_1787233462id_wob_grr.standard_concept_id = "concept...2".concept_id)
  LEFT JOIN concept "concept...3"
    ON (og_017_1787233462id_wob_grr.source_concept_id = "concept...3".concept_id)
  LEFT JOIN concept "concept...4"
    ON (og_017_1787233462id_wob_grr.type_concept_id = "concept...4".concept_id)
) q01;

-- ---- statement 154 ----
SELECT * FROM og_017_1787233462id_wob_grr_cr WHERE FALSE;

-- ---- statement 155 ----
SELECT *
FROM og_017_1787233462id_wob_grr_cr q01
WHERE (0 = 1);

-- ---- statement 156 ----
DROP TABLE og_018_1787233462;

-- ---- statement 157 ----
SELECT COUNT(*) AS n
FROM (
  SELECT og_017_1787233462id_wob_grr_cr.*
  FROM og_017_1787233462id_wob_grr_cr
  LIMIT 1
) q01;

-- ---- statement 158 ----
SELECT COUNT(*) AS estimate_value
FROM og_017_1787233462id_wob_grr_cr;

-- ---- statement 159 ----
SELECT
  standard_concept_id,
  standard_concept_name,
  source_concept_id,
  source_concept_name,
  source_concept_value,
  type_concept_id,
  type_concept_name,
  domain_id,
  "table",
  COUNT(*) AS estimate_value
FROM og_017_1787233462id_wob_grr_cr
GROUP BY
  standard_concept_id,
  standard_concept_name,
  source_concept_id,
  source_concept_name,
  source_concept_value,
  type_concept_id,
  type_concept_name,
  domain_id,
  "table";

-- ---- statement 160 ----
SELECT COUNT(*) AS estimate_value
FROM (
  SELECT DISTINCT person_id
  FROM og_017_1787233462id_wob_grr_cr
) q01;

-- ---- statement 161 ----
SELECT
  standard_concept_id,
  standard_concept_name,
  source_concept_id,
  source_concept_name,
  type_concept_name,
  source_concept_value,
  type_concept_id,
  domain_id,
  "table",
  COUNT(*) AS estimate_value
FROM (
  SELECT DISTINCT
    person_id,
    standard_concept_id,
    standard_concept_name,
    source_concept_id,
    source_concept_name,
    source_concept_value,
    type_concept_id,
    type_concept_name,
    domain_id,
    "table"
  FROM og_017_1787233462id_wob_grr_cr
) q01
GROUP BY
  standard_concept_id,
  standard_concept_name,
  source_concept_id,
  source_concept_name,
  type_concept_name,
  source_concept_value,
  type_concept_id,
  domain_id,
  "table";

-- ---- statement 162 ----
DROP TABLE og_017_1787233462id_wob_grr;

-- ---- statement 163 ----
DROP TABLE og_017_1787233462id_wob_grr_cr;

-- ---- statement 164 ----
SELECT * FROM og_021_1787233462id_eaf WHERE FALSE;

-- ---- statement 165 ----
CREATE  TABLE og_021_1787233462id_eaf AS SELECT #1 FROM _duckdb_write_view_bgmjptzplk;

-- ---- statement 166 ----
SELECT *
FROM og_021_1787233462id_eaf q01
WHERE (0 = 1);

-- ---- statement 167 ----
SELECT * FROM og_022_1787233462id_uif WHERE FALSE;

-- ---- statement 168 ----
CREATE  TABLE og_022_1787233462id_uif AS SELECT #1,#2,#3,#4,#5,#6,#7,#8 FROM _duckdb_write_view_cedchtqrot;

-- ---- statement 169 ----
SELECT *
FROM og_022_1787233462id_uif q02
WHERE (0 = 1);

-- ---- statement 170 ----
CREATE TABLE main.stlvh_temp_table AS SELECT
  LHS.*,
  "table",
  standard_concept,
  source_concept,
  source_concept_value,
  type_concept,
  start_date_name,
  end_date_name
FROM (
  SELECT concept_id, LOWER(domain_id) AS domain_id
  FROM (
    SELECT og_021_1787233462id_eaf.concept_id AS concept_id, domain_id
    FROM og_021_1787233462id_eaf
    LEFT JOIN concept
      ON (og_021_1787233462id_eaf.concept_id = concept.concept_id)
  ) q01
) LHS
LEFT JOIN og_022_1787233462id_uif
  ON (LHS.domain_id = og_022_1787233462id_uif.domain_id);

-- ---- statement 171 ----
SELECT * FROM stlvh_temp_table WHERE FALSE;

-- ---- statement 172 ----
SELECT *
FROM stlvh_temp_table q01
WHERE (0 = 1);

-- ---- statement 173 ----
DROP TABLE og_021_1787233462id_eaf;

-- ---- statement 174 ----
CREATE TABLE main.og_021_1787233462id_eaf AS SELECT *
FROM stlvh_temp_table;

-- ---- statement 175 ----
DROP TABLE stlvh_temp_table;

-- ---- statement 176 ----
DROP TABLE og_022_1787233462id_uif;

-- ---- statement 177 ----
SELECT *
FROM og_021_1787233462id_eaf;

-- ---- statement 178 ----
CREATE TABLE main.og_024_1787233462 AS SELECT
  condition_occurrence.person_id AS person_id,
  condition_start_date,
  condition_end_date,
  condition_concept_id,
  condition_source_concept_id,
  condition_source_value,
  condition_type_concept_id
FROM condition_occurrence
INNER JOIN (
  SELECT DISTINCT subject_id AS person_id
  FROM study_cohorts
  WHERE (cohort_definition_id IN (1))
) RHS
  ON (condition_occurrence.person_id = RHS.person_id);

-- ---- statement 179 ----
SELECT * FROM og_024_1787233462 WHERE FALSE;

-- ---- statement 180 ----
SELECT *
FROM og_024_1787233462 q01
WHERE (0 = 1);

-- ---- statement 181 ----
SELECT * FROM og_026_1787233462id_joh WHERE FALSE;

-- ---- statement 182 ----
CREATE  TABLE og_026_1787233462id_joh AS SELECT #1,#2 FROM _duckdb_write_view_wbehiwpmry;

-- ---- statement 183 ----
SELECT *
FROM og_026_1787233462id_joh q02
WHERE (0 = 1);

-- ---- statement 184 ----
CREATE TABLE main.og_023_1787233462id_lci_grr AS SELECT LHS.*, domain_id
FROM (
  SELECT
    person_id,
    condition_concept_id AS standard_concept_id,
    condition_source_concept_id AS source_concept_id,
    condition_source_value AS source_concept_value,
    condition_type_concept_id AS type_concept_id,
    'condition_occurrence' AS "table",
    condition_start_date AS start_date
  FROM og_024_1787233462
) LHS
INNER JOIN og_026_1787233462id_joh
  ON (LHS.standard_concept_id = og_026_1787233462id_joh.concept_id);

-- ---- statement 185 ----
SELECT * FROM og_023_1787233462id_lci_grr WHERE FALSE;

-- ---- statement 186 ----
SELECT *
FROM og_023_1787233462id_lci_grr q01
WHERE (0 = 1);

-- ---- statement 187 ----
DROP TABLE og_026_1787233462id_joh;

-- ---- statement 188 ----
SELECT COUNT(*) AS n
FROM (
  SELECT og_023_1787233462id_lci_grr.*
  FROM og_023_1787233462id_lci_grr
  LIMIT 1
) q01;

-- ---- statement 189 ----
CREATE TABLE main.og_023_1787233462id_lci_grr_cr AS SELECT
  person_id,
  standard_concept_id,
  source_concept_id,
  source_concept_value,
  type_concept_id,
  "table",
  start_date,
  domain_id,
  CASE WHEN ((standard_concept_name IS NULL)) THEN 'NA' WHEN NOT ((standard_concept_name IS NULL)) THEN standard_concept_name END AS standard_concept_name,
  CASE WHEN ((source_concept_name IS NULL)) THEN 'NA' WHEN NOT ((source_concept_name IS NULL)) THEN source_concept_name END AS source_concept_name,
  CASE WHEN ((type_concept_name IS NULL)) THEN 'NA' WHEN NOT ((type_concept_name IS NULL)) THEN type_concept_name END AS type_concept_name
FROM (
  SELECT
    og_023_1787233462id_lci_grr.*,
    "concept...2".concept_name AS standard_concept_name,
    "concept...3".concept_name AS source_concept_name,
    "concept...4".concept_name AS type_concept_name
  FROM og_023_1787233462id_lci_grr
  LEFT JOIN concept "concept...2"
    ON (og_023_1787233462id_lci_grr.standard_concept_id = "concept...2".concept_id)
  LEFT JOIN concept "concept...3"
    ON (og_023_1787233462id_lci_grr.source_concept_id = "concept...3".concept_id)
  LEFT JOIN concept "concept...4"
    ON (og_023_1787233462id_lci_grr.type_concept_id = "concept...4".concept_id)
) q01;

-- ---- statement 190 ----
SELECT * FROM og_023_1787233462id_lci_grr_cr WHERE FALSE;

-- ---- statement 191 ----
SELECT *
FROM og_023_1787233462id_lci_grr_cr q01
WHERE (0 = 1);

-- ---- statement 192 ----
DROP TABLE og_024_1787233462;

-- ---- statement 193 ----
SELECT COUNT(*) AS n
FROM (
  SELECT og_023_1787233462id_lci_grr_cr.*
  FROM og_023_1787233462id_lci_grr_cr
  LIMIT 1
) q01;

-- ---- statement 194 ----
SELECT COUNT(*) AS estimate_value
FROM og_023_1787233462id_lci_grr_cr;

-- ---- statement 195 ----
SELECT
  standard_concept_id,
  standard_concept_name,
  source_concept_id,
  source_concept_name,
  source_concept_value,
  type_concept_id,
  type_concept_name,
  domain_id,
  "table",
  COUNT(*) AS estimate_value
FROM og_023_1787233462id_lci_grr_cr
GROUP BY
  standard_concept_id,
  standard_concept_name,
  source_concept_id,
  source_concept_name,
  source_concept_value,
  type_concept_id,
  type_concept_name,
  domain_id,
  "table";

-- ---- statement 196 ----
SELECT COUNT(*) AS estimate_value
FROM (
  SELECT DISTINCT person_id
  FROM og_023_1787233462id_lci_grr_cr
) q01;

-- ---- statement 197 ----
SELECT
  standard_concept_id,
  standard_concept_name,
  source_concept_id,
  source_concept_name,
  type_concept_name,
  source_concept_value,
  type_concept_id,
  domain_id,
  "table",
  COUNT(*) AS estimate_value
FROM (
  SELECT DISTINCT
    person_id,
    standard_concept_id,
    standard_concept_name,
    source_concept_id,
    source_concept_name,
    source_concept_value,
    type_concept_id,
    type_concept_name,
    domain_id,
    "table"
  FROM og_023_1787233462id_lci_grr_cr
) q01
GROUP BY
  standard_concept_id,
  standard_concept_name,
  source_concept_id,
  source_concept_name,
  type_concept_name,
  source_concept_value,
  type_concept_id,
  domain_id,
  "table";

-- ---- statement 198 ----
DROP TABLE og_023_1787233462id_lci_grr;

-- ---- statement 199 ----
DROP TABLE og_023_1787233462id_lci_grr_cr;

-- ---- statement 200 ----
SELECT * FROM og_027_1787233463id_vxp WHERE FALSE;

-- ---- statement 201 ----
CREATE  TABLE og_027_1787233463id_vxp AS SELECT #1 FROM _duckdb_write_view_uxujspcemy;

-- ---- statement 202 ----
SELECT *
FROM og_027_1787233463id_vxp q01
WHERE (0 = 1);

-- ---- statement 203 ----
SELECT * FROM og_028_1787233463id_exh WHERE FALSE;

-- ---- statement 204 ----
CREATE  TABLE og_028_1787233463id_exh AS SELECT #1,#2,#3,#4,#5,#6,#7,#8 FROM _duckdb_write_view_lpimhytkgl;

-- ---- statement 205 ----
SELECT *
FROM og_028_1787233463id_exh q02
WHERE (0 = 1);

-- ---- statement 206 ----
CREATE TABLE main.xigep_temp_table AS SELECT
  LHS.*,
  "table",
  standard_concept,
  source_concept,
  source_concept_value,
  type_concept,
  start_date_name,
  end_date_name
FROM (
  SELECT concept_id, LOWER(domain_id) AS domain_id
  FROM (
    SELECT og_027_1787233463id_vxp.concept_id AS concept_id, domain_id
    FROM og_027_1787233463id_vxp
    LEFT JOIN concept
      ON (og_027_1787233463id_vxp.concept_id = concept.concept_id)
  ) q01
) LHS
LEFT JOIN og_028_1787233463id_exh
  ON (LHS.domain_id = og_028_1787233463id_exh.domain_id);

-- ---- statement 207 ----
SELECT * FROM xigep_temp_table WHERE FALSE;

-- ---- statement 208 ----
SELECT *
FROM xigep_temp_table q01
WHERE (0 = 1);

-- ---- statement 209 ----
DROP TABLE og_027_1787233463id_vxp;

-- ---- statement 210 ----
CREATE TABLE main.og_027_1787233463id_vxp AS SELECT *
FROM xigep_temp_table;

-- ---- statement 211 ----
DROP TABLE xigep_temp_table;

-- ---- statement 212 ----
DROP TABLE og_028_1787233463id_exh;

-- ---- statement 213 ----
SELECT *
FROM og_027_1787233463id_vxp;

-- ---- statement 214 ----
CREATE TABLE main.og_030_1787233463 AS SELECT
  condition_occurrence.person_id AS person_id,
  condition_start_date,
  condition_end_date,
  condition_concept_id,
  condition_source_concept_id,
  condition_source_value,
  condition_type_concept_id
FROM condition_occurrence
INNER JOIN (
  SELECT DISTINCT subject_id AS person_id
  FROM study_cohorts
  WHERE (cohort_definition_id IN (2))
) RHS
  ON (condition_occurrence.person_id = RHS.person_id);

-- ---- statement 215 ----
SELECT * FROM og_030_1787233463 WHERE FALSE;

-- ---- statement 216 ----
SELECT *
FROM og_030_1787233463 q01
WHERE (0 = 1);

-- ---- statement 217 ----
SELECT * FROM og_032_1787233463id_ugn WHERE FALSE;

-- ---- statement 218 ----
CREATE  TABLE og_032_1787233463id_ugn AS SELECT #1,#2 FROM _duckdb_write_view_ogaxxwrdjh;

-- ---- statement 219 ----
SELECT *
FROM og_032_1787233463id_ugn q02
WHERE (0 = 1);

-- ---- statement 220 ----
CREATE TABLE main.og_029_1787233463id_hvs_grr AS SELECT LHS.*, domain_id
FROM (
  SELECT
    person_id,
    condition_concept_id AS standard_concept_id,
    condition_source_concept_id AS source_concept_id,
    condition_source_value AS source_concept_value,
    condition_type_concept_id AS type_concept_id,
    'condition_occurrence' AS "table",
    condition_start_date AS start_date
  FROM og_030_1787233463
) LHS
INNER JOIN og_032_1787233463id_ugn
  ON (LHS.standard_concept_id = og_032_1787233463id_ugn.concept_id);

-- ---- statement 221 ----
SELECT * FROM og_029_1787233463id_hvs_grr WHERE FALSE;

-- ---- statement 222 ----
SELECT *
FROM og_029_1787233463id_hvs_grr q01
WHERE (0 = 1);

-- ---- statement 223 ----
DROP TABLE og_032_1787233463id_ugn;

-- ---- statement 224 ----
SELECT COUNT(*) AS n
FROM (
  SELECT og_029_1787233463id_hvs_grr.*
  FROM og_029_1787233463id_hvs_grr
  LIMIT 1
) q01;

-- ---- statement 225 ----
CREATE TABLE main.og_029_1787233463id_hvs_grr_cr AS SELECT
  person_id,
  standard_concept_id,
  source_concept_id,
  source_concept_value,
  type_concept_id,
  "table",
  start_date,
  domain_id,
  CASE WHEN ((standard_concept_name IS NULL)) THEN 'NA' WHEN NOT ((standard_concept_name IS NULL)) THEN standard_concept_name END AS standard_concept_name,
  CASE WHEN ((source_concept_name IS NULL)) THEN 'NA' WHEN NOT ((source_concept_name IS NULL)) THEN source_concept_name END AS source_concept_name,
  CASE WHEN ((type_concept_name IS NULL)) THEN 'NA' WHEN NOT ((type_concept_name IS NULL)) THEN type_concept_name END AS type_concept_name
FROM (
  SELECT
    og_029_1787233463id_hvs_grr.*,
    "concept...2".concept_name AS standard_concept_name,
    "concept...3".concept_name AS source_concept_name,
    "concept...4".concept_name AS type_concept_name
  FROM og_029_1787233463id_hvs_grr
  LEFT JOIN concept "concept...2"
    ON (og_029_1787233463id_hvs_grr.standard_concept_id = "concept...2".concept_id)
  LEFT JOIN concept "concept...3"
    ON (og_029_1787233463id_hvs_grr.source_concept_id = "concept...3".concept_id)
  LEFT JOIN concept "concept...4"
    ON (og_029_1787233463id_hvs_grr.type_concept_id = "concept...4".concept_id)
) q01;

-- ---- statement 226 ----
SELECT * FROM og_029_1787233463id_hvs_grr_cr WHERE FALSE;

-- ---- statement 227 ----
SELECT *
FROM og_029_1787233463id_hvs_grr_cr q01
WHERE (0 = 1);

-- ---- statement 228 ----
DROP TABLE og_030_1787233463;

-- ---- statement 229 ----
SELECT COUNT(*) AS n
FROM (
  SELECT og_029_1787233463id_hvs_grr_cr.*
  FROM og_029_1787233463id_hvs_grr_cr
  LIMIT 1
) q01;

-- ---- statement 230 ----
SELECT COUNT(*) AS estimate_value
FROM og_029_1787233463id_hvs_grr_cr;

-- ---- statement 231 ----
SELECT
  standard_concept_id,
  standard_concept_name,
  source_concept_id,
  source_concept_name,
  source_concept_value,
  type_concept_id,
  type_concept_name,
  domain_id,
  "table",
  COUNT(*) AS estimate_value
FROM og_029_1787233463id_hvs_grr_cr
GROUP BY
  standard_concept_id,
  standard_concept_name,
  source_concept_id,
  source_concept_name,
  source_concept_value,
  type_concept_id,
  type_concept_name,
  domain_id,
  "table";

-- ---- statement 232 ----
SELECT COUNT(*) AS estimate_value
FROM (
  SELECT DISTINCT person_id
  FROM og_029_1787233463id_hvs_grr_cr
) q01;

-- ---- statement 233 ----
SELECT
  standard_concept_id,
  standard_concept_name,
  source_concept_id,
  source_concept_name,
  type_concept_name,
  source_concept_value,
  type_concept_id,
  domain_id,
  "table",
  COUNT(*) AS estimate_value
FROM (
  SELECT DISTINCT
    person_id,
    standard_concept_id,
    standard_concept_name,
    source_concept_id,
    source_concept_name,
    source_concept_value,
    type_concept_id,
    type_concept_name,
    domain_id,
    "table"
  FROM og_029_1787233463id_hvs_grr_cr
) q01
GROUP BY
  standard_concept_id,
  standard_concept_name,
  source_concept_id,
  source_concept_name,
  type_concept_name,
  source_concept_value,
  type_concept_id,
  domain_id,
  "table";

-- ---- statement 234 ----
DROP TABLE og_029_1787233463id_hvs_grr;

-- ---- statement 235 ----
DROP TABLE og_029_1787233463id_hvs_grr_cr;

-- ---- statement 236 ----
SELECT * FROM og_188_1787233482 WHERE FALSE;

-- ---- statement 237 ----
CREATE  TABLE og_188_1787233482 AS SELECT #1 FROM _duckdb_write_view_pirxlvkgmg;

-- ---- statement 238 ----
SELECT *
FROM og_188_1787233482 q01
WHERE (0 = 1);

-- ---- statement 239 ----
SELECT * FROM og_189_1787233482 WHERE FALSE;

-- ---- statement 240 ----
CREATE TEMPORARY TABLE 
og_189_1787233482 AS
SELECT
  concept_ancestor.ancestor_concept_id AS ancestor_concept_id,
  descendant_concept_id AS concept_id,
  min_levels_of_separation,
  max_levels_of_separation,
  concept_name,
  domain_id,
  vocabulary_id,
  concept_class_id,
  standard_concept,
  concept_code,
  valid_start_date,
  valid_end_date,
  invalid_reason
FROM concept_ancestor
INNER JOIN og_188_1787233482
  ON (concept_ancestor.ancestor_concept_id = og_188_1787233482.ancestor_concept_id)
LEFT JOIN concept
  ON (concept_ancestor.descendant_concept_id = concept.concept_id);

-- ---- statement 241 ----
SELECT *
FROM og_189_1787233482;

-- ---- statement 242 ----
DROP TABLE og_188_1787233482;
