-- DrugExposureDiagnostics runtime SQL (38 unique statements captured from a duckdb Eunomia CDM via capture_runtime_sql.R; duckdb dialect)

-- ---- statement 1 ----
SELECT concept_class_id
FROM concept
WHERE (concept_id = 1125315);

-- ---- statement 2 ----
SELECT COUNT(*) AS n
FROM (
  SELECT drug_strength.*
  FROM drug_strength
  WHERE (ingredient_concept_id = 1125315)
) q01;

-- ---- statement 3 ----
SELECT * FROM og_001_1787233086 WHERE FALSE;

-- ---- statement 4 ----
CREATE TEMPORARY TABLE 
og_001_1787233086 AS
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
  SELECT descendant_concept_id AS concept_id
  FROM concept_ancestor
  WHERE (ancestor_concept_id = 1125315)
) LHS
LEFT JOIN concept
  ON (LHS.concept_id = concept.concept_id);

-- ---- statement 5 ----
SELECT * FROM og_002_1787233086 WHERE FALSE;

-- ---- statement 6 ----
CREATE TEMPORARY TABLE 
og_002_1787233086 AS
SELECT
  og_001_1787233086.*,
  ingredient_concept_id,
  amount_value,
  amount_unit_concept_id,
  numerator_value,
  numerator_unit_concept_id,
  denominator_value,
  denominator_unit_concept_id,
  box_size
FROM og_001_1787233086
LEFT JOIN (
  SELECT
    drug_concept_id,
    ingredient_concept_id,
    amount_value,
    amount_unit_concept_id,
    numerator_value,
    numerator_unit_concept_id,
    denominator_value,
    denominator_unit_concept_id,
    box_size
  FROM drug_strength
  WHERE (ingredient_concept_id = 1125315)
) RHS
  ON (og_001_1787233086.concept_id = RHS.drug_concept_id);

-- ---- statement 7 ----
SELECT * FROM og_003_1787233086 WHERE FALSE;

-- ---- statement 8 ----
CREATE TEMPORARY TABLE 
og_003_1787233086 AS
SELECT DISTINCT q01.*
FROM (
  SELECT og_002_1787233086.*
  FROM og_002_1787233086
  INNER JOIN (
    SELECT DISTINCT drug_concept_id
    FROM drug_exposure
  ) RHS
    ON (og_002_1787233086.concept_id = RHS.drug_concept_id)
) q01;

-- ---- statement 9 ----
SELECT * FROM og_004_1787233086 WHERE FALSE;

-- ---- statement 10 ----
CREATE TEMPORARY TABLE 
og_004_1787233086 AS
SELECT
  COALESCE(LHS.concept_id, RHS.concept_id) AS concept_id,
  concept_name,
  domain_id,
  vocabulary_id,
  concept_class_id,
  standard_concept,
  concept_code,
  valid_start_date,
  valid_end_date,
  invalid_reason,
  ingredient_concept_id,
  amount_value,
  amount_unit_concept_id,
  numerator_value,
  numerator_unit_concept_id,
  denominator_value,
  denominator_unit_concept_id,
  box_size,
  ingredient,
  amount_unit,
  numerator_unit,
  denominator_unit
FROM (
  SELECT
    COALESCE(LHS.concept_id, RHS.concept_id) AS concept_id,
    concept_name,
    domain_id,
    vocabulary_id,
    concept_class_id,
    standard_concept,
    concept_code,
    valid_start_date,
    valid_end_date,
    invalid_reason,
    ingredient_concept_id,
    amount_value,
    amount_unit_concept_id,
    numerator_value,
    numerator_unit_concept_id,
    denominator_value,
    denominator_unit_concept_id,
    box_size,
    ingredient,
    amount_unit,
    numerator_unit
  FROM (
    SELECT
      COALESCE(LHS.concept_id, RHS.concept_id) AS concept_id,
      concept_name,
      domain_id,
      vocabulary_id,
      concept_class_id,
      standard_concept,
      concept_code,
      valid_start_date,
      valid_end_date,
      invalid_reason,
      ingredient_concept_id,
      amount_value,
      amount_unit_concept_id,
      numerator_value,
      numerator_unit_concept_id,
      denominator_value,
      denominator_unit_concept_id,
      box_size,
      ingredient,
      amount_unit
    FROM (
      SELECT
        COALESCE(og_003_1787233086.concept_id, RHS.concept_id) AS concept_id,
        concept_name,
        domain_id,
        vocabulary_id,
        concept_class_id,
        standard_concept,
        concept_code,
        valid_start_date,
        valid_end_date,
        invalid_reason,
        ingredient_concept_id,
        amount_value,
        amount_unit_concept_id,
        numerator_value,
        numerator_unit_concept_id,
        denominator_value,
        denominator_unit_concept_id,
        box_size,
        ingredient
      FROM og_003_1787233086
      FULL JOIN (
        SELECT
          og_003_1787233086.concept_id AS concept_id,
          concept.concept_name AS ingredient
        FROM og_003_1787233086
        LEFT JOIN concept
          ON (og_003_1787233086.ingredient_concept_id = concept.concept_id)
      ) RHS
        ON (og_003_1787233086.concept_id = RHS.concept_id)
    ) LHS
    FULL JOIN (
      SELECT
        og_003_1787233086.concept_id AS concept_id,
        concept.concept_name AS amount_unit
      FROM og_003_1787233086
      LEFT JOIN concept
        ON (og_003_1787233086.amount_unit_concept_id = concept.concept_id)
    ) RHS
      ON (LHS.concept_id = RHS.concept_id)
  ) LHS
  FULL JOIN (
    SELECT
      og_003_1787233086.concept_id AS concept_id,
      concept.concept_name AS numerator_unit
    FROM og_003_1787233086
    LEFT JOIN concept
      ON (og_003_1787233086.numerator_unit_concept_id = concept.concept_id)
  ) RHS
    ON (LHS.concept_id = RHS.concept_id)
) LHS
FULL JOIN (
  SELECT
    og_003_1787233086.concept_id AS concept_id,
    concept.concept_name AS denominator_unit
  FROM og_003_1787233086
  LEFT JOIN concept
    ON (og_003_1787233086.denominator_unit_concept_id = concept.concept_id)
) RHS
  ON (LHS.concept_id = RHS.concept_id);

-- ---- statement 11 ----
SELECT concept_id, RHS.concept_name AS dose_form
FROM og_004_1787233086
LEFT JOIN (
  SELECT DISTINCT q01.*
  FROM (
    SELECT concept_id_1, concept_id_2, concept_name
    FROM (
      SELECT concept_relationship.*
      FROM concept_relationship
      WHERE (relationship_id = 'RxNorm has dose form')
    ) LHS
    LEFT JOIN concept
      ON (LHS.concept_id_2 = concept.concept_id)
  ) q01
) RHS
  ON (og_004_1787233086.concept_id = RHS.concept_id_1);

-- ---- statement 12 ----
SELECT table_name FROM information_schema.tables WHERE table_schema = 'main';

-- ---- statement 13 ----
SELECT * FROM og_005_1787233086 WHERE FALSE;

-- ---- statement 14 ----
CREATE  TABLE og_005_1787233086 AS SELECT #1,#2 FROM _duckdb_write_view_hcnnmcpgor;

-- ---- statement 15 ----
SELECT *
FROM og_005_1787233086 q01
WHERE (0 = 1);

-- ---- statement 16 ----
SELECT * FROM og_006_1787233087 WHERE FALSE;

-- ---- statement 17 ----
CREATE TEMPORARY TABLE 
og_006_1787233087 AS
SELECT og_004_1787233086.*, dose_form
FROM og_004_1787233086
LEFT JOIN og_005_1787233086
  ON (og_004_1787233086.concept_id = og_005_1787233086.concept_id);

-- ---- statement 18 ----
CREATE TABLE main.ingredient_concepts AS SELECT *
FROM og_006_1787233087;

-- ---- statement 19 ----
SELECT * FROM ingredient_concepts WHERE FALSE;

-- ---- statement 20 ----
SELECT *
FROM ingredient_concepts q01
WHERE (0 = 1);

-- ---- statement 21 ----
SELECT * FROM og_007_1787233087 WHERE FALSE;

-- ---- statement 22 ----
CREATE TEMPORARY TABLE 
og_007_1787233087 AS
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
  concept_name AS drug,
  ingredient_concept_id,
  ingredient
FROM (
  SELECT drug_exposure.*, concept_name, ingredient_concept_id, ingredient
  FROM drug_exposure
  INNER JOIN ingredient_concepts
    ON (drug_exposure.drug_concept_id = ingredient_concepts.concept_id)
) q01
WHERE (ingredient_concept_id = 1125315);

-- ---- statement 23 ----
CREATE TABLE main.ingredient_drug_records AS SELECT *
FROM og_007_1787233087;

-- ---- statement 24 ----
SELECT * FROM ingredient_drug_records WHERE FALSE;

-- ---- statement 25 ----
SELECT *
FROM ingredient_drug_records q01
WHERE (0 = 1);

-- ---- statement 26 ----
SELECT
  drug_concept_id,
  concept_name AS drug,
  ingredient_concept_id,
  ingredient,
  n_records,
  n_patients,
  domain_id,
  vocabulary_id,
  concept_class_id,
  standard_concept,
  concept_code,
  valid_start_date,
  valid_end_date,
  invalid_reason,
  amount_value,
  amount_unit_concept_id,
  numerator_value,
  numerator_unit_concept_id,
  numerator_unit,
  denominator_value,
  denominator_unit_concept_id,
  denominator_unit,
  box_size,
  amount_unit,
  dose_form
FROM (
  SELECT
    drug_concept_id,
    TRY_CAST(COUNT(*) AS INTEGER) AS n_records,
    TRY_CAST(COUNT(DISTINCT row(person_id)) AS INTEGER) AS n_patients
  FROM ingredient_drug_records
  GROUP BY drug_concept_id
) LHS
INNER JOIN ingredient_concepts
  ON (LHS.drug_concept_id = ingredient_concepts.concept_id);

-- ---- statement 27 ----
SELECT COUNT(*) AS n
FROM (
  SELECT ingredient_drug_records.*
  FROM ingredient_drug_records
  WHERE (drug_exposure_start_date > '1900-01-01')
) q01;

-- ---- statement 28 ----
SELECT * FROM og_008_1787233087 WHERE FALSE;

-- ---- statement 29 ----
CREATE TEMPORARY TABLE 
og_008_1787233087 AS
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
  drug,
  ingredient_concept_id,
  ingredient
FROM (
  SELECT
    ingredient_drug_records.*,
    ROW_NUMBER() OVER (ORDER BY RANDOM()) AS col01
  FROM ingredient_drug_records
  WHERE (drug_exposure_start_date > '1900-01-01')
) q01
WHERE (col01 <= 10000);

-- ---- statement 30 ----
SELECT
  ingredient_concept_id,
  ingredient,
  TRY_CAST(COUNT(*) AS INTEGER) AS n_records,
  10000.0 AS n_sample,
  COUNT(DISTINCT row(person_id)) AS n_person,
  SUM(CASE WHEN (drug_exposure_id = 0.0) THEN 1.0 ELSE 0.0 END) AS n_missing_drug_exposure_id,
  SUM(CASE WHEN ((person_id IS NULL) OR person_id = 0.0) THEN 1.0 ELSE 0.0 END) AS n_missing_person_id,
  SUM(CASE
WHEN ((drug_concept_id IS NULL) OR drug_concept_id = 0.0) THEN 1.0
ELSE 0.0
END) AS n_missing_drug_concept_id,
  SUM(CASE WHEN ((drug_exposure_start_date IS NULL)) THEN 1.0 ELSE 0.0 END) AS n_missing_drug_exposure_start_date,
  SUM(CASE WHEN ((drug_exposure_end_date IS NULL)) THEN 1.0 ELSE 0.0 END) AS n_missing_drug_exposure_end_date,
  SUM(CASE WHEN ((verbatim_end_date IS NULL)) THEN 1.0 ELSE 0.0 END) AS n_missing_verbatim_end_date,
  SUM(CASE
WHEN ((drug_type_concept_id IS NULL) OR drug_type_concept_id = 0.0) THEN 1.0
ELSE 0.0
END) AS n_missing_drug_type_concept_id,
  SUM(CASE WHEN ((quantity IS NULL)) THEN 1.0 ELSE 0.0 END) AS n_missing_quantity,
  SUM(CASE WHEN ((days_supply IS NULL)) THEN 1.0 ELSE 0.0 END) AS n_missing_days_supply,
  SUM(CASE WHEN ((sig IS NULL)) THEN 1.0 ELSE 0.0 END) AS n_missing_sig,
  SUM(CASE
WHEN ((route_concept_id IS NULL) OR route_concept_id = 0.0) THEN 1.0
ELSE 0.0
END) AS n_missing_route_concept_id,
  SUM(CASE WHEN ((drug_source_value IS NULL)) THEN 1.0 ELSE 0.0 END) AS n_missing_drug_source_value,
  SUM(CASE WHEN ((drug_source_concept_id IS NULL)) THEN 1.0 ELSE 0.0 END) AS n_missing_drug_source_concept_id,
  SUM(CASE WHEN ((route_source_value IS NULL)) THEN 1.0 ELSE 0.0 END) AS n_missing_route_source_value,
  SUM(CASE WHEN ((dose_unit_source_value IS NULL)) THEN 1.0 ELSE 0.0 END) AS n_missing_dose_unit_source_value
FROM og_008_1787233087
GROUP BY ingredient_concept_id, ingredient;

-- ---- statement 31 ----
SELECT
  drug_concept_id,
  drug,
  ingredient_concept_id,
  ingredient,
  TRY_CAST(COUNT(*) AS INTEGER) AS n_records,
  10000.0 AS n_sample,
  COUNT(DISTINCT row(person_id)) AS n_person,
  SUM(CASE WHEN (drug_exposure_id = 0.0) THEN 1.0 ELSE 0.0 END) AS n_missing_drug_exposure_id,
  SUM(CASE WHEN ((person_id IS NULL) OR person_id = 0.0) THEN 1.0 ELSE 0.0 END) AS n_missing_person_id,
  SUM(CASE
WHEN ((drug_concept_id IS NULL) OR drug_concept_id = 0.0) THEN 1.0
ELSE 0.0
END) AS n_missing_drug_concept_id,
  SUM(CASE WHEN ((drug_exposure_start_date IS NULL)) THEN 1.0 ELSE 0.0 END) AS n_missing_drug_exposure_start_date,
  SUM(CASE WHEN ((drug_exposure_end_date IS NULL)) THEN 1.0 ELSE 0.0 END) AS n_missing_drug_exposure_end_date,
  SUM(CASE WHEN ((verbatim_end_date IS NULL)) THEN 1.0 ELSE 0.0 END) AS n_missing_verbatim_end_date,
  SUM(CASE
WHEN ((drug_type_concept_id IS NULL) OR drug_type_concept_id = 0.0) THEN 1.0
ELSE 0.0
END) AS n_missing_drug_type_concept_id,
  SUM(CASE WHEN ((quantity IS NULL)) THEN 1.0 ELSE 0.0 END) AS n_missing_quantity,
  SUM(CASE WHEN ((days_supply IS NULL)) THEN 1.0 ELSE 0.0 END) AS n_missing_days_supply,
  SUM(CASE WHEN ((sig IS NULL)) THEN 1.0 ELSE 0.0 END) AS n_missing_sig,
  SUM(CASE
WHEN ((route_concept_id IS NULL) OR route_concept_id = 0.0) THEN 1.0
ELSE 0.0
END) AS n_missing_route_concept_id,
  SUM(CASE WHEN ((drug_source_value IS NULL)) THEN 1.0 ELSE 0.0 END) AS n_missing_drug_source_value,
  SUM(CASE WHEN ((drug_source_concept_id IS NULL)) THEN 1.0 ELSE 0.0 END) AS n_missing_drug_source_concept_id,
  SUM(CASE WHEN ((route_source_value IS NULL)) THEN 1.0 ELSE 0.0 END) AS n_missing_route_source_value,
  SUM(CASE WHEN ((dose_unit_source_value IS NULL)) THEN 1.0 ELSE 0.0 END) AS n_missing_dose_unit_source_value
FROM og_008_1787233087
GROUP BY drug_concept_id, drug, ingredient_concept_id, ingredient;

-- ---- statement 32 ----
SELECT
  drug_concept_id,
  drug,
  ingredient_concept_id,
  ingredient,
  drug_exposure_start_date,
  drug_exposure_end_date,
  person_id
FROM og_008_1787233087;

-- ---- statement 33 ----
SELECT
  drug_concept_id,
  drug,
  ingredient_concept_id,
  ingredient,
  quantity,
  person_id
FROM og_008_1787233087;

-- ---- statement 34 ----
SELECT COUNT(*) AS n
FROM person;

-- ---- statement 35 ----
SELECT COUNT(*) AS n
FROM observation_period;

-- ---- statement 36 ----
SELECT
  MAX(observation_period_end_date) AS max,
  MIN(observation_period_start_date) AS min
FROM observation_period;

-- ---- statement 37 ----
SELECT vocabulary_version
FROM vocabulary
WHERE (vocabulary_id = 'None');

-- ---- statement 38 ----
SELECT *
FROM cdm_source;
