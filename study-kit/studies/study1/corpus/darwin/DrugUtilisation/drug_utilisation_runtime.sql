-- DrugUtilisation runtime SQL (1166 unique statements captured from a duckdb Eunomia CDM via capture_runtime_sql.R; duckdb dialect)

-- ---- statement 1 ----
SELECT table_name FROM information_schema.tables WHERE table_schema = 'main';

-- ---- statement 2 ----
SELECT * FROM og_042_1787232981 WHERE FALSE;

-- ---- statement 3 ----
CREATE  TABLE og_042_1787232981 AS SELECT #1,#2 FROM _duckdb_write_view_unvqeqlldy;

-- ---- statement 4 ----
SELECT *
FROM og_042_1787232981 q01
WHERE (0 = 1);

-- ---- statement 5 ----
SELECT * FROM og_043_1787232981 WHERE FALSE;

-- ---- statement 6 ----
CREATE TEMPORARY TABLE 
og_043_1787232981 AS
SELECT *
FROM og_042_1787232981;

-- ---- statement 7 ----
DROP TABLE og_042_1787232981;

-- ---- statement 8 ----
CREATE TABLE main.dus_cohort AS SELECT
  cohort_definition_id,
  person_id AS subject_id,
  drug_exposure_start_date AS cohort_start_date,
  drug_exposure_end_date AS cohort_end_date
FROM drug_exposure
INNER JOIN og_043_1787232981
  ON (drug_exposure.drug_concept_id = og_043_1787232981.drug_concept_id);

-- ---- statement 9 ----
SELECT * FROM dus_cohort WHERE FALSE;

-- ---- statement 10 ----
SELECT *
FROM dus_cohort q01
WHERE (0 = 1);

-- ---- statement 11 ----
SELECT COUNT(*) AS n
FROM dus_cohort;

-- ---- statement 12 ----
SELECT
  SUM(TRY_CAST((cohort_start_date IS NULL) AS INTEGER)) AS na_start,
  SUM(TRY_CAST((cohort_end_date IS NULL) AND NOT((cohort_start_date IS NULL)) AS INTEGER)) AS na_end,
  SUM(TRY_CAST(cohort_start_date > cohort_end_date AS INTEGER)) AS start_before_end
FROM dus_cohort;

-- ---- statement 13 ----
CREATE TABLE main.dvyts_temp_table AS SELECT
  cohort_definition_id,
  subject_id,
  CASE WHEN (cohort_start_date < observation_period_start_date) THEN observation_period_start_date WHEN NOT (cohort_start_date < observation_period_start_date) THEN cohort_start_date END AS cohort_start_date,
  CASE WHEN (cohort_end_date > observation_period_end_date) THEN observation_period_end_date WHEN NOT (cohort_end_date > observation_period_end_date) THEN cohort_end_date END AS cohort_end_date,
  observation_period_id
FROM (
  SELECT
    LHS.*,
    observation_period_id,
    observation_period_start_date,
    observation_period_end_date
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        cohort_definition_id,
        subject_id,
        cohort_start_date,
        COALESCE(cohort_end_date, cohort_start_date) AS cohort_end_date
      FROM dus_cohort
      WHERE (NOT((cohort_start_date IS NULL)))
    ) q01
    WHERE (cohort_start_date <= cohort_end_date)
  ) LHS
  INNER JOIN observation_period
    ON (LHS.subject_id = observation_period.person_id)
) q01
WHERE
  (cohort_start_date <= observation_period_end_date) AND
  (cohort_end_date >= observation_period_start_date);

-- ---- statement 14 ----
SELECT * FROM dvyts_temp_table WHERE FALSE;

-- ---- statement 15 ----
SELECT *
FROM dvyts_temp_table q01
WHERE (0 = 1);

-- ---- statement 16 ----
DROP TABLE dus_cohort;

-- ---- statement 17 ----
CREATE TABLE main.dus_cohort AS SELECT *
FROM dvyts_temp_table;

-- ---- statement 18 ----
DROP TABLE dvyts_temp_table;

-- ---- statement 19 ----
SELECT COUNT(*) AS n
FROM (
  SELECT
    dus_cohort.*,
    1 AS number_exposures,
    TRY_CAST(DATEDIFF('day', cohort_start_date, cohort_end_date) AS INTEGER) + 1 AS days_prescribed
  FROM dus_cohort
) q01;

-- ---- statement 20 ----
CREATE TABLE main.udaqc_temp_table AS SELECT
  cohort_definition_id,
  subject_id,
  observation_period_id,
  MIN(date_event) AS cohort_start_date,
  MAX(date_event) AS cohort_end_date,
  TRY_CAST(SUM(number_exposures) AS INTEGER) AS number_exposures,
  TRY_CAST(SUM(days_prescribed) AS INTEGER) AS days_prescribed
FROM (
  SELECT
    cohort_definition_id,
    subject_id,
    observation_period_id,
    date_event,
    number_exposures,
    days_prescribed,
    date_id,
    SUM(era_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id, era_id ROWS UNBOUNDED PRECEDING) AS era_id
  FROM (
    SELECT
      q01.*,
      CASE WHEN (SUM(date_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN (-1) WHEN NOT (SUM(date_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN 0 END AS era_id
    FROM (
      SELECT q01.*, -1.0 AS date_id
      FROM (
        SELECT
          cohort_definition_id,
          subject_id,
          observation_period_id,
          cohort_start_date AS date_event,
          1 AS number_exposures,
          TRY_CAST(DATEDIFF('day', cohort_start_date, cohort_end_date) AS INTEGER) + 1 AS days_prescribed
        FROM dus_cohort
      ) q01

      UNION ALL

      SELECT q01.*, 0 AS number_exposures, 0 AS days_prescribed, 1.0 AS date_id
      FROM (
        SELECT
          cohort_definition_id,
          subject_id,
          observation_period_id,
          cohort_end_date AS date_event
        FROM dus_cohort
      ) q01
    ) q01
  ) q01
) q01
GROUP BY cohort_definition_id, subject_id, observation_period_id, era_id;

-- ---- statement 21 ----
SELECT * FROM udaqc_temp_table WHERE FALSE;

-- ---- statement 22 ----
SELECT *
FROM udaqc_temp_table q01
WHERE (0 = 1);

-- ---- statement 23 ----
CREATE TABLE main.dus_cohort AS SELECT *
FROM udaqc_temp_table;

-- ---- statement 24 ----
DROP TABLE udaqc_temp_table;

-- ---- statement 25 ----
SELECT * FROM dus_cohort_set WHERE FALSE;

-- ---- statement 26 ----
CREATE  TABLE dus_cohort_set AS SELECT #1,#2,#3 FROM _duckdb_write_view_qxtwlperhx;

-- ---- statement 27 ----
SELECT *
FROM dus_cohort_set q02
WHERE (0 = 1);

-- ---- statement 28 ----
SELECT
  cohort_definition_id,
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM dus_cohort
GROUP BY cohort_definition_id;

-- ---- statement 29 ----
SELECT cohort_definition_id
FROM dus_cohort_set;

-- ---- statement 30 ----
SELECT * FROM dus_cohort_attrition WHERE FALSE;

-- ---- statement 31 ----
CREATE  TABLE dus_cohort_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_onjnkcnjyp;

-- ---- statement 32 ----
SELECT *
FROM dus_cohort_attrition q01
WHERE (0 = 1);

-- ---- statement 33 ----
SELECT * FROM dus_cohort_codelist WHERE FALSE;

-- ---- statement 34 ----
CREATE  TABLE dus_cohort_codelist AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_tztxjgbttf;

-- ---- statement 35 ----
SELECT *
FROM dus_cohort_codelist q02
WHERE (0 = 1);

-- ---- statement 36 ----
SELECT dus_cohort.*
FROM dus_cohort
LIMIT 1;

-- ---- statement 37 ----
SELECT *
FROM dus_cohort_set;

-- ---- statement 38 ----
SELECT *
FROM dus_cohort_attrition;

-- ---- statement 39 ----
SELECT *
FROM dus_cohort_codelist;

-- ---- statement 40 ----
SELECT codelist_type
FROM dus_cohort_codelist;

-- ---- statement 41 ----
SELECT DISTINCT cohort_definition_id
FROM dus_cohort;

-- ---- statement 42 ----
SELECT DISTINCT cohort_definition_id
FROM dus_cohort_set;

-- ---- statement 43 ----
SELECT DISTINCT cohort_definition_id
FROM dus_cohort_attrition;

-- ---- statement 44 ----
SELECT DISTINCT cohort_definition_id
FROM dus_cohort_codelist;

-- ---- statement 45 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN (cohort_end_date < cohort_start_date) THEN 1 WHEN NOT (cohort_end_date < cohort_start_date) THEN 0 END AS end_before_start
  FROM dus_cohort
) q01
WHERE (end_before_start = 1);

-- ---- statement 46 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN (cohort_end_date >= next_cohort_start_date) THEN 1 WHEN NOT (cohort_end_date >= next_cohort_start_date) THEN 0 END AS overlap
  FROM (
    SELECT
      dus_cohort.*,
      LEAD(cohort_start_date, 1, NULL) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date) AS next_cohort_start_date
    FROM dus_cohort
  ) q01
) q01
WHERE (overlap = 1);

-- ---- statement 47 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN ((cohort_definition_id IS NULL) OR (subject_id IS NULL) OR (cohort_start_date IS NULL) OR (cohort_end_date IS NULL)) THEN 1 WHEN NOT ((cohort_definition_id IS NULL) OR (subject_id IS NULL) OR (cohort_start_date IS NULL) OR (cohort_end_date IS NULL)) THEN 0 END AS missing
  FROM dus_cohort
) q01
WHERE (missing = 1);

-- ---- statement 48 ----
SELECT COUNT(*) AS n
FROM (
  SELECT dus_cohort.*
  FROM dus_cohort
  WHERE NOT EXISTS (
    SELECT 1 FROM (
    SELECT
      cohort_definition_id,
      subject_id,
      cohort_start_date,
      cohort_end_date,
      observation_period_start_date,
      observation_period_end_date
    FROM dus_cohort
    INNER JOIN observation_period
      ON (dus_cohort.subject_id = observation_period.person_id)
) RHS
    WHERE
      (dus_cohort.cohort_definition_id = RHS.cohort_definition_id) AND
      (dus_cohort.subject_id = RHS.subject_id) AND
      (dus_cohort.cohort_start_date = RHS.cohort_start_date) AND
      (dus_cohort.cohort_end_date = RHS.cohort_end_date) AND
      (RHS.cohort_start_date >= RHS.observation_period_start_date AND RHS.cohort_start_date <= RHS.observation_period_end_date AND RHS.cohort_end_date >= RHS.observation_period_start_date AND RHS.cohort_end_date <= RHS.observation_period_end_date)
  )
) q01;

-- ---- statement 49 ----
SELECT COUNT(*) AS n
FROM (
  SELECT
    cohort_definition_id,
    subject_id,
    cohort_start_date,
    cohort_end_date,
    observation_period_id,
    number_exposures,
    days_prescribed
  FROM dus_cohort
) q01;

-- ---- statement 50 ----
CREATE TABLE main.kucwb_temp_table AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  TRY_CAST(DATE_ADD(cohort_end_date, INTERVAL (-1) day) AS DATE) AS cohort_end_date
FROM (
  SELECT
    cohort_definition_id,
    subject_id,
    observation_period_id,
    era_id,
    MIN(date_event) AS cohort_start_date,
    MAX(date_event) AS cohort_end_date
  FROM (
    SELECT
      cohort_definition_id,
      subject_id,
      observation_period_id,
      date_event,
      date_id,
      SUM(era_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id, era_id ROWS UNBOUNDED PRECEDING) AS era_id
    FROM (
      SELECT
        q01.*,
        CASE WHEN (SUM(date_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN (-1) WHEN NOT (SUM(date_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN 0 END AS era_id
      FROM (
        SELECT q01.*, -1.0 AS date_id
        FROM (
          SELECT
            cohort_definition_id,
            subject_id,
            observation_period_id,
            cohort_start_date AS date_event
          FROM dus_cohort
        ) q01

        UNION ALL

        SELECT
          cohort_definition_id,
          subject_id,
          observation_period_id,
          TRY_CAST(DATE_ADD(date_event, INTERVAL (1) day) AS DATE) AS date_event,
          date_id
        FROM (
          SELECT q01.*, 1.0 AS date_id
          FROM (
            SELECT
              cohort_definition_id,
              subject_id,
              observation_period_id,
              cohort_end_date AS date_event
            FROM dus_cohort
          ) q01
        ) q01
      ) q01
    ) q01
  ) q01
  GROUP BY cohort_definition_id, subject_id, observation_period_id, era_id
) q01;

-- ---- statement 51 ----
SELECT * FROM kucwb_temp_table WHERE FALSE;

-- ---- statement 52 ----
SELECT *
FROM kucwb_temp_table q01
WHERE (0 = 1);

-- ---- statement 53 ----
CREATE TABLE main.dus_cohort AS SELECT *
FROM kucwb_temp_table;

-- ---- statement 54 ----
DROP TABLE kucwb_temp_table;

-- ---- statement 55 ----
SELECT
  cohort_definition_id,
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT dus_cohort.*
  FROM dus_cohort
  WHERE (cohort_definition_id IN (1, 2))
) q01
GROUP BY cohort_definition_id;

-- ---- statement 56 ----
SELECT cohort_name
FROM dus_cohort_set;

-- ---- statement 57 ----
SELECT dus_cohort_set.*
FROM dus_cohort_set
LIMIT 1;

-- ---- statement 58 ----
CREATE TABLE main.og_044_1787232982 AS SELECT *
FROM dus_cohort_set;

-- ---- statement 59 ----
SELECT * FROM og_044_1787232982 WHERE FALSE;

-- ---- statement 60 ----
SELECT *
FROM og_044_1787232982 q01
WHERE (0 = 1);

-- ---- statement 61 ----
DROP TABLE dus_cohort_set;

-- ---- statement 62 ----
CREATE TABLE main.dus_cohort_set AS SELECT *
FROM og_044_1787232982;

-- ---- statement 63 ----
SELECT *
FROM dus_cohort_set q01
WHERE (0 = 1);

-- ---- statement 64 ----
DROP TABLE og_044_1787232982;

-- ---- statement 65 ----
DROP TABLE dus_cohort_attrition;

-- ---- statement 66 ----
CREATE  TABLE dus_cohort_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_kralbeuhva;

-- ---- statement 67 ----
SELECT *
FROM dus_cohort_attrition q02
WHERE (0 = 1);

-- ---- statement 68 ----
SELECT dus_cohort_codelist.*
FROM dus_cohort_codelist
LIMIT 1;

-- ---- statement 69 ----
CREATE TABLE main.og_045_1787232982 AS SELECT *
FROM dus_cohort_codelist;

-- ---- statement 70 ----
SELECT * FROM og_045_1787232982 WHERE FALSE;

-- ---- statement 71 ----
SELECT *
FROM og_045_1787232982 q01
WHERE (0 = 1);

-- ---- statement 72 ----
DROP TABLE dus_cohort_codelist;

-- ---- statement 73 ----
CREATE TABLE main.dus_cohort_codelist AS SELECT *
FROM og_045_1787232982;

-- ---- statement 74 ----
SELECT *
FROM dus_cohort_codelist q01
WHERE (0 = 1);

-- ---- statement 75 ----
DROP TABLE og_045_1787232982;

-- ---- statement 76 ----
SELECT descendant_concept_id
FROM concept_ancestor
WHERE (ancestor_concept_id IN (1125315));

-- ---- statement 77 ----
SELECT * FROM tmp_003_og_046_1787232982 WHERE FALSE;

-- ---- statement 78 ----
CREATE  TABLE tmp_003_og_046_1787232982 AS SELECT #1,#2 FROM _duckdb_write_view_dxwkpzwsoj;

-- ---- statement 79 ----
SELECT *
FROM tmp_003_og_046_1787232982 q01
WHERE (0 = 1);

-- ---- statement 80 ----
SELECT cohort_start_date
FROM (
  SELECT DISTINCT q01.*
  FROM (
    SELECT subject_id, cohort_start_date, cohort_end_date
    FROM (
      SELECT dus_cohort.*
      FROM dus_cohort
      WHERE (cohort_definition_id IN (1, 2))
    ) LHS
    LEFT JOIN dus_cohort_set
      ON (LHS.cohort_definition_id = dus_cohort_set.cohort_definition_id)
  ) q01
) q01
LIMIT 1;

-- ---- statement 81 ----
CREATE TABLE main.og_048_1787232982 AS SELECT DISTINCT subject_id, cohort_start_date
FROM (
  SELECT DISTINCT q01.*
  FROM (
    SELECT subject_id, cohort_start_date, cohort_end_date
    FROM (
      SELECT dus_cohort.*
      FROM dus_cohort
      WHERE (cohort_definition_id IN (1, 2))
    ) LHS
    LEFT JOIN dus_cohort_set
      ON (LHS.cohort_definition_id = dus_cohort_set.cohort_definition_id)
  ) q01
) q01;

-- ---- statement 82 ----
SELECT * FROM og_048_1787232982 WHERE FALSE;

-- ---- statement 83 ----
SELECT *
FROM og_048_1787232982 q01
WHERE (0 = 1);

-- ---- statement 84 ----
CREATE TABLE main.jzgut_temp_table AS SELECT subject_id, cohort_start_date, end_date AS id_pty
FROM (
  SELECT
    og_048_1787232982.*,
    observation_period_start_date AS start_date,
    observation_period_end_date AS end_date
  FROM og_048_1787232982
  INNER JOIN observation_period
    ON (og_048_1787232982.subject_id = observation_period.person_id)
) q01
WHERE (start_date <= cohort_start_date AND end_date >= cohort_start_date);

-- ---- statement 85 ----
SELECT * FROM jzgut_temp_table WHERE FALSE;

-- ---- statement 86 ----
SELECT *
FROM jzgut_temp_table q01
WHERE (0 = 1);

-- ---- statement 87 ----
DROP TABLE og_048_1787232982;

-- ---- statement 88 ----
CREATE TABLE main.og_048_1787232982 AS SELECT *
FROM jzgut_temp_table;

-- ---- statement 89 ----
DROP TABLE jzgut_temp_table;

-- ---- statement 90 ----
CREATE TABLE main.tmp_003_og_047_1787232982 AS SELECT LHS.*, id_pty
FROM (
  SELECT DISTINCT q01.*
  FROM (
    SELECT subject_id, cohort_start_date, cohort_end_date
    FROM (
      SELECT dus_cohort.*
      FROM dus_cohort
      WHERE (cohort_definition_id IN (1, 2))
    ) LHS
    LEFT JOIN dus_cohort_set
      ON (LHS.cohort_definition_id = dus_cohort_set.cohort_definition_id)
  ) q01
) LHS
LEFT JOIN og_048_1787232982
  ON (
    LHS.subject_id = og_048_1787232982.subject_id AND
    LHS.cohort_start_date = og_048_1787232982.cohort_start_date
  );

-- ---- statement 91 ----
SELECT * FROM tmp_003_og_047_1787232982 WHERE FALSE;

-- ---- statement 92 ----
SELECT *
FROM tmp_003_og_047_1787232982 q01
WHERE (0 = 1);

-- ---- statement 93 ----
CREATE TABLE main.tmp_003_og_049_1787232982 AS SELECT q01.*
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    cohort_end_date,
    drug_exposure_start_date,
    CASE WHEN ((drug_exposure_end_date IS NULL)) THEN drug_exposure_start_date WHEN NOT ((drug_exposure_end_date IS NULL)) THEN drug_exposure_end_date END AS drug_exposure_end_date,
    quantity,
    drug_concept_id,
    concept_name
  FROM (
    SELECT
      LHS.*,
      drug_exposure_start_date,
      drug_exposure_end_date,
      quantity,
      drug_concept_id,
      concept_name
    FROM (
      SELECT
        subject_id,
        cohort_start_date,
        CASE WHEN ((cohort_end_date IS NULL)) THEN id_pty WHEN NOT ((cohort_end_date IS NULL)) THEN cohort_end_date END AS cohort_end_date
      FROM tmp_003_og_047_1787232982
    ) LHS
    INNER JOIN (
      SELECT
        person_id AS subject_id,
        drug_exposure_start_date,
        drug_exposure_end_date,
        quantity,
        drug_exposure.drug_concept_id AS drug_concept_id,
        concept_name
      FROM drug_exposure
      INNER JOIN tmp_003_og_046_1787232982
        ON (drug_exposure.drug_concept_id = tmp_003_og_046_1787232982.drug_concept_id)
    ) RHS
      ON (LHS.subject_id = RHS.subject_id)
  ) q01
) q01
WHERE
  (drug_exposure_start_date <= drug_exposure_end_date) AND
  (drug_exposure_start_date >= cohort_start_date AND drug_exposure_start_date <= cohort_end_date);

-- ---- statement 94 ----
SELECT * FROM tmp_003_og_049_1787232982 WHERE FALSE;

-- ---- statement 95 ----
SELECT *
FROM tmp_003_og_049_1787232982 q01
WHERE (0 = 1);

-- ---- statement 96 ----
SELECT DISTINCT concept_name
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    cohort_end_date,
    concept_name,
    TRY_CAST(COUNT(*) AS INTEGER) AS number_exposures,
    MIN(drug_exposure_start_date) AS time_to_exposure,
    TRY_CAST(SUM(quantity) AS DOUBLE) AS cumulative_quantity
  FROM tmp_003_og_049_1787232982
  GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name
) q01;

-- ---- statement 97 ----
SELECT * FROM og_050_1787232982 WHERE FALSE;

-- ---- statement 98 ----
CREATE TEMPORARY TABLE 
og_050_1787232982 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  cohort_name,
  COALESCE(number_exposures_xxid1xx, 0) AS number_exposures_xxid1xx,
  time_to_exposure_xxid1xx,
  COALESCE(cumulative_quantity_xxid1xx, 0) AS cumulative_quantity_xxid1xx
FROM (
  SELECT
    "...1".*,
    cohort_name,
    number_exposures_xxid1xx,
    time_to_exposure_xxid1xx,
    cumulative_quantity_xxid1xx
  FROM (
    SELECT dus_cohort.*
    FROM dus_cohort
    WHERE (cohort_definition_id IN (1, 2))
  ) "...1"
  LEFT JOIN dus_cohort_set
    ON ("...1".cohort_definition_id = dus_cohort_set.cohort_definition_id)
  LEFT JOIN (
    SELECT
      subject_id,
      cohort_start_date,
      cohort_end_date,
      MAX(CASE WHEN (concept_name = 'xxid1xx') THEN number_exposures END) AS number_exposures_xxid1xx,
      MAX(CASE WHEN (concept_name = 'xxid1xx') THEN time_to_exposure END) AS time_to_exposure_xxid1xx,
      MAX(CASE WHEN (concept_name = 'xxid1xx') THEN cumulative_quantity END) AS cumulative_quantity_xxid1xx
    FROM (
      SELECT
        subject_id,
        cohort_start_date,
        cohort_end_date,
        concept_name,
        number_exposures,
        CASE WHEN (time_to_exposure <= cohort_start_date) THEN 0 WHEN NOT (time_to_exposure <= cohort_start_date) THEN (TRY_CAST(DATEDIFF('day', cohort_start_date, time_to_exposure) AS INTEGER)) END AS time_to_exposure,
        cumulative_quantity
      FROM (
        SELECT
          subject_id,
          cohort_start_date,
          cohort_end_date,
          concept_name,
          TRY_CAST(COUNT(*) AS INTEGER) AS number_exposures,
          MIN(drug_exposure_start_date) AS time_to_exposure,
          TRY_CAST(SUM(quantity) AS DOUBLE) AS cumulative_quantity
        FROM tmp_003_og_049_1787232982
        GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name
      ) q01
    ) q01
    GROUP BY subject_id, cohort_start_date, cohort_end_date
  ) "...3"
    ON (
      "...1".subject_id = "...3".subject_id AND
      "...1".cohort_start_date = "...3".cohort_start_date AND
      "...1".cohort_end_date = "...3".cohort_end_date
    )
) q01;

-- ---- statement 99 ----
SELECT DISTINCT concept_name
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    cohort_end_date,
    drug_exposure_start_date,
    drug_exposure_end_date,
    quantity,
    drug_concept_id,
    concept_name
  FROM (
    SELECT
      tmp_003_og_049_1787232982.*,
      MIN(drug_exposure_start_date) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name) AS col01
    FROM tmp_003_og_049_1787232982
  ) q01
  WHERE (drug_exposure_start_date = col01)
) q01
GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name;

-- ---- statement 100 ----
SELECT * FROM og_051_1787232982 WHERE FALSE;

-- ---- statement 101 ----
CREATE TEMPORARY TABLE 
og_051_1787232982 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  cohort_name,
  number_exposures_xxid1xx,
  time_to_exposure_xxid1xx,
  cumulative_quantity_xxid1xx,
  COALESCE(initial_quantity_xxid1xx, 0) AS initial_quantity_xxid1xx,
  initial_exposure_duration_xxid1xx
FROM (
  SELECT
    og_050_1787232982.*,
    initial_quantity_xxid1xx,
    initial_exposure_duration_xxid1xx
  FROM og_050_1787232982
  LEFT JOIN (
    SELECT
      subject_id,
      cohort_start_date,
      cohort_end_date,
      MAX(CASE WHEN (concept_name = 'xxid1xx') THEN initial_quantity END) AS initial_quantity_xxid1xx,
      MAX(CASE WHEN (concept_name = 'xxid1xx') THEN initial_exposure_duration END) AS initial_exposure_duration_xxid1xx
    FROM (
      SELECT
        subject_id,
        cohort_start_date,
        cohort_end_date,
        concept_name,
        TRY_CAST(SUM(quantity) AS DOUBLE) AS initial_quantity,
        MAX(TRY_CAST(DATEDIFF('day', drug_exposure_start_date, drug_exposure_end_date) AS INTEGER) + 1) AS initial_exposure_duration
      FROM (
        SELECT
          subject_id,
          cohort_start_date,
          cohort_end_date,
          drug_exposure_start_date,
          drug_exposure_end_date,
          quantity,
          drug_concept_id,
          concept_name
        FROM (
          SELECT
            tmp_003_og_049_1787232982.*,
            MIN(drug_exposure_start_date) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name) AS col01
          FROM tmp_003_og_049_1787232982
        ) q01
        WHERE (drug_exposure_start_date = col01)
      ) q01
      GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name
    ) q01
    GROUP BY subject_id, cohort_start_date, cohort_end_date
  ) RHS
    ON (
      og_050_1787232982.subject_id = RHS.subject_id AND
      og_050_1787232982.cohort_start_date = RHS.cohort_start_date AND
      og_050_1787232982.cohort_end_date = RHS.cohort_end_date
    )
) q01;

-- ---- statement 102 ----
SELECT COUNT(*) AS n
FROM tmp_003_og_049_1787232982;

-- ---- statement 103 ----
SELECT DISTINCT concept_name
FROM (
  SELECT
    q01.*,
    TRY_CAST(DATEDIFF('day', drug_exposure_start_date, drug_exposure_end_date) AS INTEGER) + 1 AS exposed_time
  FROM (
    SELECT
      subject_id,
      cohort_start_date,
      cohort_end_date,
      concept_name,
      CASE WHEN (drug_exposure_start_date <= cohort_start_date) THEN cohort_start_date WHEN NOT (drug_exposure_start_date <= cohort_start_date) THEN drug_exposure_start_date END AS drug_exposure_start_date,
      CASE WHEN (drug_exposure_end_date >= cohort_end_date) THEN cohort_end_date WHEN NOT (drug_exposure_end_date >= cohort_end_date) THEN drug_exposure_end_date END AS drug_exposure_end_date
    FROM (
      SELECT
        subject_id,
        cohort_start_date,
        cohort_end_date,
        concept_name,
        drug_exposure_start_date,
        TRY_CAST(DATE_ADD(drug_exposure_end_date, INTERVAL (-1) day) AS DATE) AS drug_exposure_end_date
      FROM (
        SELECT
          subject_id,
          cohort_start_date,
          cohort_end_date,
          concept_name,
          era_id,
          MIN(date_event) AS drug_exposure_start_date,
          MAX(date_event) AS drug_exposure_end_date
        FROM (
          SELECT
            subject_id,
            cohort_start_date,
            cohort_end_date,
            concept_name,
            date_event,
            date_id,
            SUM(era_id) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name ORDER BY date_event, date_id, era_id ROWS UNBOUNDED PRECEDING) AS era_id
          FROM (
            SELECT
              q01.*,
              CASE WHEN (SUM(date_id) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN (-1) WHEN NOT (SUM(date_id) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN 0 END AS era_id
            FROM (
              SELECT q01.*, -1.0 AS date_id
              FROM (
                SELECT
                  subject_id,
                  cohort_start_date,
                  cohort_end_date,
                  concept_name,
                  drug_exposure_start_date AS date_event
                FROM tmp_003_og_049_1787232982
              ) q01

              UNION ALL

              SELECT
                subject_id,
                cohort_start_date,
                cohort_end_date,
                concept_name,
                TRY_CAST(DATE_ADD(date_event, INTERVAL (1) day) AS DATE) AS date_event,
                date_id
              FROM (
                SELECT q01.*, 1.0 AS date_id
                FROM (
                  SELECT
                    subject_id,
                    cohort_start_date,
                    cohort_end_date,
                    concept_name,
                    drug_exposure_end_date AS date_event
                  FROM tmp_003_og_049_1787232982
                ) q01
              ) q01
            ) q01
          ) q01
        ) q01
        GROUP BY
          subject_id,
          cohort_start_date,
          cohort_end_date,
          concept_name,
          era_id
      ) q01
    ) q01
  ) q01
) q01
GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name;

-- ---- statement 104 ----
SELECT * FROM og_052_1787232983 WHERE FALSE;

-- ---- statement 105 ----
CREATE TEMPORARY TABLE 
og_052_1787232983 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  cohort_name,
  number_exposures_xxid1xx,
  time_to_exposure_xxid1xx,
  cumulative_quantity_xxid1xx,
  initial_quantity_xxid1xx,
  initial_exposure_duration_xxid1xx,
  COALESCE(number_eras_xxid1xx, 0) AS number_eras_xxid1xx,
  COALESCE(days_exposed_xxid1xx, 0) AS days_exposed_xxid1xx
FROM (
  SELECT og_051_1787232982.*, number_eras_xxid1xx, days_exposed_xxid1xx
  FROM og_051_1787232982
  LEFT JOIN (
    SELECT
      subject_id,
      cohort_start_date,
      cohort_end_date,
      MAX(CASE WHEN (concept_name = 'xxid1xx') THEN number_eras END) AS number_eras_xxid1xx,
      MAX(CASE WHEN (concept_name = 'xxid1xx') THEN days_exposed END) AS days_exposed_xxid1xx
    FROM (
      SELECT
        subject_id,
        cohort_start_date,
        cohort_end_date,
        concept_name,
        TRY_CAST(COUNT(*) AS INTEGER) AS number_eras,
        TRY_CAST(SUM(exposed_time) AS INTEGER) AS days_exposed
      FROM (
        SELECT
          q01.*,
          TRY_CAST(DATEDIFF('day', drug_exposure_start_date, drug_exposure_end_date) AS INTEGER) + 1 AS exposed_time
        FROM (
          SELECT
            subject_id,
            cohort_start_date,
            cohort_end_date,
            concept_name,
            CASE WHEN (drug_exposure_start_date <= cohort_start_date) THEN cohort_start_date WHEN NOT (drug_exposure_start_date <= cohort_start_date) THEN drug_exposure_start_date END AS drug_exposure_start_date,
            CASE WHEN (drug_exposure_end_date >= cohort_end_date) THEN cohort_end_date WHEN NOT (drug_exposure_end_date >= cohort_end_date) THEN drug_exposure_end_date END AS drug_exposure_end_date
          FROM (
            SELECT
              subject_id,
              cohort_start_date,
              cohort_end_date,
              concept_name,
              drug_exposure_start_date,
              TRY_CAST(DATE_ADD(drug_exposure_end_date, INTERVAL (-1) day) AS DATE) AS drug_exposure_end_date
            FROM (
              SELECT
                subject_id,
                cohort_start_date,
                cohort_end_date,
                concept_name,
                era_id,
                MIN(date_event) AS drug_exposure_start_date,
                MAX(date_event) AS drug_exposure_end_date
              FROM (
                SELECT
                  subject_id,
                  cohort_start_date,
                  cohort_end_date,
                  concept_name,
                  date_event,
                  date_id,
                  SUM(era_id) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name ORDER BY date_event, date_id, era_id ROWS UNBOUNDED PRECEDING) AS era_id
                FROM (
                  SELECT
                    q01.*,
                    CASE WHEN (SUM(date_id) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN (-1) WHEN NOT (SUM(date_id) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN 0 END AS era_id
                  FROM (
                    SELECT q01.*, -1.0 AS date_id
                    FROM (
                      SELECT
                        subject_id,
                        cohort_start_date,
                        cohort_end_date,
                        concept_name,
                        drug_exposure_start_date AS date_event
                      FROM tmp_003_og_049_1787232982
                    ) q01

                    UNION ALL

                    SELECT
                      subject_id,
                      cohort_start_date,
                      cohort_end_date,
                      concept_name,
                      TRY_CAST(DATE_ADD(date_event, INTERVAL (1) day) AS DATE) AS date_event,
                      date_id
                    FROM (
                      SELECT q01.*, 1.0 AS date_id
                      FROM (
                        SELECT
                          subject_id,
                          cohort_start_date,
                          cohort_end_date,
                          concept_name,
                          drug_exposure_end_date AS date_event
                        FROM tmp_003_og_049_1787232982
                      ) q01
                    ) q01
                  ) q01
                ) q01
              ) q01
              GROUP BY
                subject_id,
                cohort_start_date,
                cohort_end_date,
                concept_name,
                era_id
            ) q01
          ) q01
        ) q01
      ) q01
      GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name
    ) q01
    GROUP BY subject_id, cohort_start_date, cohort_end_date
  ) RHS
    ON (
      og_051_1787232982.subject_id = RHS.subject_id AND
      og_051_1787232982.cohort_start_date = RHS.cohort_start_date AND
      og_051_1787232982.cohort_end_date = RHS.cohort_end_date
    )
) q01;

-- ---- statement 106 ----
CREATE TABLE main.tmp_003_og_053_1787232983 AS SELECT
  subject_id,
  cohort_start_date,
  cohort_end_date,
  drug_exposure_start_date,
  drug_exposure_end_date,
  quantity,
  drug_concept_id,
  concept_name,
  TRY_CAST(DATEDIFF('day', start_contribution, end_contribution) AS INTEGER) + 1 AS exposure_duration
FROM (
  SELECT
    tmp_003_og_049_1787232982.*,
    CASE WHEN (cohort_start_date <= drug_exposure_start_date) THEN drug_exposure_start_date WHEN NOT (cohort_start_date <= drug_exposure_start_date) THEN cohort_start_date END AS start_contribution,
    CASE WHEN (cohort_end_date >= drug_exposure_end_date) THEN drug_exposure_end_date WHEN NOT (cohort_end_date >= drug_exposure_end_date) THEN cohort_end_date END AS end_contribution
  FROM tmp_003_og_049_1787232982
) q01;

-- ---- statement 107 ----
SELECT * FROM tmp_003_og_053_1787232983 WHERE FALSE;

-- ---- statement 108 ----
SELECT *
FROM tmp_003_og_053_1787232983 q01
WHERE (0 = 1);

-- ---- statement 109 ----
SELECT DISTINCT concept_name
FROM tmp_003_og_053_1787232983
GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name;

-- ---- statement 110 ----
SELECT * FROM og_054_1787232983 WHERE FALSE;

-- ---- statement 111 ----
CREATE TEMPORARY TABLE 
og_054_1787232983 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  cohort_name,
  number_exposures_xxid1xx,
  time_to_exposure_xxid1xx,
  cumulative_quantity_xxid1xx,
  initial_quantity_xxid1xx,
  initial_exposure_duration_xxid1xx,
  number_eras_xxid1xx,
  days_exposed_xxid1xx,
  COALESCE(days_prescribed_xxid1xx, 0) AS days_prescribed_xxid1xx
FROM (
  SELECT og_052_1787232983.*, days_prescribed_xxid1xx
  FROM og_052_1787232983
  LEFT JOIN (
    SELECT
      subject_id,
      cohort_start_date,
      cohort_end_date,
      MAX(CASE WHEN (concept_name = 'xxid1xx') THEN days_prescribed END) AS days_prescribed_xxid1xx
    FROM (
      SELECT
        subject_id,
        cohort_start_date,
        cohort_end_date,
        concept_name,
        TRY_CAST(SUM(exposure_duration) AS INTEGER) AS days_prescribed
      FROM tmp_003_og_053_1787232983
      GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name
    ) q01
    GROUP BY subject_id, cohort_start_date, cohort_end_date
  ) RHS
    ON (
      og_052_1787232983.subject_id = RHS.subject_id AND
      og_052_1787232983.cohort_start_date = RHS.cohort_start_date AND
      og_052_1787232983.cohort_end_date = RHS.cohort_end_date
    )
) q01;

-- ---- statement 112 ----
SELECT * FROM tmp_005_og_057_1787232983 WHERE FALSE;

-- ---- statement 113 ----
CREATE  TABLE tmp_005_og_057_1787232983 AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9 FROM _duckdb_write_view_cgzpxsqhxi;

-- ---- statement 114 ----
SELECT *
FROM tmp_005_og_057_1787232983 q01
WHERE (0 = 1);

-- ---- statement 115 ----
SELECT * FROM og_058_1787232983 WHERE FALSE;

-- ---- statement 116 ----
CREATE TEMPORARY TABLE 
og_058_1787232983 AS
SELECT *
FROM tmp_005_og_057_1787232983;

-- ---- statement 117 ----
DROP TABLE tmp_005_og_057_1787232983;

-- ---- statement 118 ----
CREATE TABLE main.tmp_004_og_056_1787232983 AS SELECT
  drug_concept_id,
  drug_exposure_start_date,
  drug_exposure_end_date,
  quantity,
  CASE
WHEN ((quantity IS NULL)) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (quantity <= 0.0) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (days_exposed <= 0.0) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (denominator_value <= 0.0) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (numerator_value <= 0.0) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (amount_value <= 0.0) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (formula_name = 'concentration formulation') THEN ((numerator_value * quantity) / days_exposed)
WHEN (formula_name = 'fixed amount formulation') THEN ((amount_value * quantity) / days_exposed)
WHEN (formula_name = 'time based with denominator' AND denominator_value > 24.0) THEN ((numerator_value * 24.0) / denominator_value)
WHEN (formula_name = 'time based with denominator' AND denominator_value <= 24.0) THEN numerator_value
WHEN (formula_name = 'time based no denominator') THEN (numerator_value * 24.0)
ELSE TRY_CAST(NULL AS DOUBLE)
END AS daily_dose,
  unit
FROM (
  SELECT
    drug_concept_id,
    drug_exposure_start_date,
    drug_exposure_end_date,
    quantity,
    days_exposed,
    pattern_id,
    CASE WHEN (amount_unit_concept_id = 9655.0) THEN (amount_value / 1000.0) WHEN NOT (amount_unit_concept_id = 9655.0) THEN amount_value END AS amount_value,
    CASE
WHEN (numerator_unit_concept_id = 9655.0) THEN (numerator_value / 1000.0)
WHEN (numerator_unit_concept_id = 9439.0) THEN (numerator_value / 1000000.0)
ELSE numerator_value
END AS numerator_value,
    CASE WHEN (denominator_unit_concept_id = 8519.0) THEN (denominator_value * 1000.0) WHEN NOT (denominator_unit_concept_id = 8519.0) THEN denominator_value END AS denominator_value,
    amount_unit_concept_id,
    numerator_unit_concept_id,
    denominator_unit_concept_id,
    unit,
    formula_name,
    ingredient_concept_id
  FROM (
    SELECT
      LHS.*,
      pattern_id,
      amount_value,
      numerator_value,
      denominator_value,
      amount_unit_concept_id,
      numerator_unit_concept_id,
      denominator_unit_concept_id,
      unit,
      formula_name,
      ingredient_concept_id
    FROM (
      SELECT
        q01.*,
        DATEDIFF('day', drug_exposure_start_date, drug_exposure_end_date) + 1.0 AS days_exposed
      FROM (
        SELECT DISTINCT
          drug_concept_id,
          drug_exposure_start_date,
          drug_exposure_end_date,
          quantity
        FROM tmp_003_og_053_1787232983
      ) q01
    ) LHS
    INNER JOIN (
      SELECT
        drug_concept_id,
        pattern_id,
        amount_value,
        numerator_value,
        denominator_value,
        LHS.amount_unit_concept_id AS amount_unit_concept_id,
        LHS.numerator_unit_concept_id AS numerator_unit_concept_id,
        LHS.denominator_unit_concept_id AS denominator_unit_concept_id,
        unit,
        formula_name,
        ingredient_concept_id
      FROM (
        SELECT
          drug_strength.*,
          CASE WHEN (NOT((amount_value IS NULL))) THEN 1.0 WHEN NOT (NOT((amount_value IS NULL))) THEN 0.0 END AS amount_numeric,
          CASE WHEN (NOT((numerator_value IS NULL))) THEN 1.0 WHEN NOT (NOT((numerator_value IS NULL))) THEN 0.0 END AS numerator_numeric,
          CASE WHEN (NOT((denominator_value IS NULL))) THEN 1.0 WHEN NOT (NOT((denominator_value IS NULL))) THEN 0.0 END AS denominator_numeric
        FROM drug_strength
        WHERE (ingredient_concept_id IN (1125315))
      ) LHS
      LEFT JOIN og_058_1787232983
        ON (
          LHS.amount_numeric IS NOT DISTINCT FROM og_058_1787232983.amount_numeric AND
          LHS.amount_unit_concept_id IS NOT DISTINCT FROM og_058_1787232983.amount_unit_concept_id AND
          LHS.numerator_numeric IS NOT DISTINCT FROM og_058_1787232983.numerator_numeric AND
          LHS.numerator_unit_concept_id IS NOT DISTINCT FROM og_058_1787232983.numerator_unit_concept_id AND
          LHS.denominator_numeric IS NOT DISTINCT FROM og_058_1787232983.denominator_numeric AND
          LHS.denominator_unit_concept_id IS NOT DISTINCT FROM og_058_1787232983.denominator_unit_concept_id
        )
    ) RHS
      ON (LHS.drug_concept_id = RHS.drug_concept_id)
  ) q01
) q01;

-- ---- statement 119 ----
SELECT * FROM tmp_004_og_056_1787232983 WHERE FALSE;

-- ---- statement 120 ----
SELECT *
FROM tmp_004_og_056_1787232983 q01
WHERE (0 = 1);

-- ---- statement 121 ----
CREATE TABLE main.tmp_003_og_055_1787232983 AS SELECT tmp_003_og_053_1787232983.*, daily_dose, unit
FROM tmp_003_og_053_1787232983
LEFT JOIN tmp_004_og_056_1787232983
  ON (
    tmp_003_og_053_1787232983.drug_concept_id = tmp_004_og_056_1787232983.drug_concept_id AND
    tmp_003_og_053_1787232983.drug_exposure_start_date = tmp_004_og_056_1787232983.drug_exposure_start_date AND
    tmp_003_og_053_1787232983.drug_exposure_end_date = tmp_004_og_056_1787232983.drug_exposure_end_date AND
    tmp_003_og_053_1787232983.quantity = tmp_004_og_056_1787232983.quantity
  );

-- ---- statement 122 ----
SELECT * FROM tmp_003_og_055_1787232983 WHERE FALSE;

-- ---- statement 123 ----
SELECT *
FROM tmp_003_og_055_1787232983 q01
WHERE (0 = 1);

-- ---- statement 124 ----
DROP TABLE tmp_004_og_056_1787232983;

-- ---- statement 125 ----
SELECT DISTINCT concept_name, unit
FROM (
  SELECT tmp_003_og_055_1787232983.*
  FROM tmp_003_og_055_1787232983
  WHERE (NOT((daily_dose IS NULL)) AND NOT((unit IS NULL)))
) q01
GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name, unit;

-- ---- statement 126 ----
SELECT * FROM og_059_1787232983 WHERE FALSE;

-- ---- statement 127 ----
CREATE TEMPORARY TABLE 
og_059_1787232983 AS
SELECT og_054_1787232983.*
FROM og_054_1787232983
LEFT JOIN (
  SELECT subject_id, cohort_start_date, cohort_end_date
  FROM (
    SELECT
      subject_id,
      cohort_start_date,
      cohort_end_date,
      concept_name,
      unit,
      SUM(daily_dose * exposure_duration) AS cumulative_dose
    FROM (
      SELECT tmp_003_og_055_1787232983.*
      FROM tmp_003_og_055_1787232983
      WHERE (NOT((daily_dose IS NULL)) AND NOT((unit IS NULL)))
    ) q01
    GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name, unit
  ) q01
  GROUP BY subject_id, cohort_start_date, cohort_end_date
) RHS
  ON (
    og_054_1787232983.subject_id = RHS.subject_id AND
    og_054_1787232983.cohort_start_date = RHS.cohort_start_date AND
    og_054_1787232983.cohort_end_date = RHS.cohort_end_date
  );

-- ---- statement 128 ----
SELECT DISTINCT concept_name, unit
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    cohort_end_date,
    drug_exposure_start_date,
    drug_exposure_end_date,
    quantity,
    drug_concept_id,
    concept_name,
    exposure_duration,
    daily_dose,
    unit
  FROM (
    SELECT
      tmp_003_og_055_1787232983.*,
      MIN(drug_exposure_start_date) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name) AS col01
    FROM tmp_003_og_055_1787232983
    WHERE (NOT((daily_dose IS NULL)) AND NOT((unit IS NULL)))
  ) q01
  WHERE (drug_exposure_start_date = col01 OR drug_exposure_start_date <= cohort_start_date)
) q01
GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name, unit;

-- ---- statement 129 ----
SELECT * FROM og_060_1787232983 WHERE FALSE;

-- ---- statement 130 ----
CREATE TEMPORARY TABLE 
og_060_1787232983 AS
SELECT og_059_1787232983.*
FROM og_059_1787232983
LEFT JOIN (
  SELECT subject_id, cohort_start_date, cohort_end_date
  FROM (
    SELECT
      subject_id,
      cohort_start_date,
      cohort_end_date,
      concept_name,
      unit,
      SUM(daily_dose) AS initial_daily_dose
    FROM (
      SELECT
        subject_id,
        cohort_start_date,
        cohort_end_date,
        drug_exposure_start_date,
        drug_exposure_end_date,
        quantity,
        drug_concept_id,
        concept_name,
        exposure_duration,
        daily_dose,
        unit
      FROM (
        SELECT
          tmp_003_og_055_1787232983.*,
          MIN(drug_exposure_start_date) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name) AS col01
        FROM tmp_003_og_055_1787232983
        WHERE (NOT((daily_dose IS NULL)) AND NOT((unit IS NULL)))
      ) q01
      WHERE (drug_exposure_start_date = col01 OR drug_exposure_start_date <= cohort_start_date)
    ) q01
    GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name, unit
  ) q01
  GROUP BY subject_id, cohort_start_date, cohort_end_date
) RHS
  ON (
    og_059_1787232983.subject_id = RHS.subject_id AND
    og_059_1787232983.cohort_start_date = RHS.cohort_start_date AND
    og_059_1787232983.cohort_end_date = RHS.cohort_end_date
  );

-- ---- statement 131 ----
DROP TABLE tmp_003_og_055_1787232983;

-- ---- statement 132 ----
DROP TABLE tmp_003_og_046_1787232982;

-- ---- statement 133 ----
DROP TABLE tmp_003_og_047_1787232982;

-- ---- statement 134 ----
DROP TABLE tmp_003_og_049_1787232982;

-- ---- statement 135 ----
DROP TABLE tmp_003_og_053_1787232983;

-- ---- statement 136 ----
SELECT *
FROM og_060_1787232983;

-- ---- statement 137 ----
SELECT concept_id AS ingredient_id, concept_name AS ingredient
FROM concept
WHERE (concept_class_id = 'Ingredient');

-- ---- statement 138 ----
SELECT * FROM og_061_1787232984 WHERE FALSE;

-- ---- statement 139 ----
CREATE  TABLE og_061_1787232984 AS SELECT #1,#2 FROM _duckdb_write_view_zggdfldhhp;

-- ---- statement 140 ----
SELECT *
FROM og_061_1787232984 q01
WHERE (0 = 1);

-- ---- statement 141 ----
SELECT * FROM tmp_006_og_062_1787232984 WHERE FALSE;

-- ---- statement 142 ----
CREATE  TABLE tmp_006_og_062_1787232984 AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9 FROM _duckdb_write_view_ipiwnizbad;

-- ---- statement 143 ----
SELECT *
FROM tmp_006_og_062_1787232984 q02
WHERE (0 = 1);

-- ---- statement 144 ----
SELECT * FROM og_063_1787232984 WHERE FALSE;

-- ---- statement 145 ----
CREATE TEMPORARY TABLE 
og_063_1787232984 AS
SELECT *
FROM tmp_006_og_062_1787232984;

-- ---- statement 146 ----
DROP TABLE tmp_006_og_062_1787232984;

-- ---- statement 147 ----
SELECT "...1".*, route, concept_name AS ingredient_name
FROM (
  SELECT
    drug_concept_id,
    CASE
WHEN ((quantity IS NULL)) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (quantity <= 0.0) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (days_exposed <= 0.0) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (denominator_value <= 0.0) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (numerator_value <= 0.0) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (amount_value <= 0.0) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (formula_name = 'concentration formulation') THEN ((numerator_value * quantity) / days_exposed)
WHEN (formula_name = 'fixed amount formulation') THEN ((amount_value * quantity) / days_exposed)
WHEN (formula_name = 'time based with denominator' AND denominator_value > 24.0) THEN ((numerator_value * 24.0) / denominator_value)
WHEN (formula_name = 'time based with denominator' AND denominator_value <= 24.0) THEN numerator_value
WHEN (formula_name = 'time based no denominator') THEN (numerator_value * 24.0)
ELSE TRY_CAST(NULL AS DOUBLE)
END AS daily_dose,
    unit,
    pattern_id,
    ingredient_concept_id AS concept_id
  FROM (
    SELECT
      drug_concept_id,
      drug_exposure_start_date,
      drug_exposure_end_date,
      quantity,
      days_exposed,
      pattern_id,
      CASE WHEN (amount_unit_concept_id = 9655.0) THEN (amount_value / 1000.0) WHEN NOT (amount_unit_concept_id = 9655.0) THEN amount_value END AS amount_value,
      CASE
WHEN (numerator_unit_concept_id = 9655.0) THEN (numerator_value / 1000.0)
WHEN (numerator_unit_concept_id = 9439.0) THEN (numerator_value / 1000000.0)
ELSE numerator_value
END AS numerator_value,
      CASE WHEN (denominator_unit_concept_id = 8519.0) THEN (denominator_value * 1000.0) WHEN NOT (denominator_unit_concept_id = 8519.0) THEN denominator_value END AS denominator_value,
      amount_unit_concept_id,
      numerator_unit_concept_id,
      denominator_unit_concept_id,
      unit,
      formula_name,
      ingredient_concept_id
    FROM (
      SELECT
        LHS.*,
        pattern_id,
        amount_value,
        numerator_value,
        denominator_value,
        amount_unit_concept_id,
        numerator_unit_concept_id,
        denominator_unit_concept_id,
        unit,
        formula_name,
        ingredient_concept_id
      FROM (
        SELECT
          q01.*,
          DATEDIFF('day', drug_exposure_start_date, drug_exposure_end_date) + 1.0 AS days_exposed
        FROM (
          SELECT
            drug_exposure.drug_concept_id AS drug_concept_id,
            drug_exposure_start_date,
            drug_exposure_end_date,
            quantity
          FROM drug_exposure
          INNER JOIN (
            SELECT DISTINCT descendant_concept_id AS drug_concept_id
            FROM concept_ancestor
            WHERE (ancestor_concept_id IN (1125315))
          ) RHS
            ON (drug_exposure.drug_concept_id = RHS.drug_concept_id)
        ) q01
      ) LHS
      LEFT JOIN (
        SELECT
          drug_concept_id,
          pattern_id,
          amount_value,
          numerator_value,
          denominator_value,
          LHS.amount_unit_concept_id AS amount_unit_concept_id,
          LHS.numerator_unit_concept_id AS numerator_unit_concept_id,
          LHS.denominator_unit_concept_id AS denominator_unit_concept_id,
          unit,
          formula_name,
          ingredient_concept_id
        FROM (
          SELECT
            drug_strength.*,
            CASE WHEN (NOT((amount_value IS NULL))) THEN 1.0 WHEN NOT (NOT((amount_value IS NULL))) THEN 0.0 END AS amount_numeric,
            CASE WHEN (NOT((numerator_value IS NULL))) THEN 1.0 WHEN NOT (NOT((numerator_value IS NULL))) THEN 0.0 END AS numerator_numeric,
            CASE WHEN (NOT((denominator_value IS NULL))) THEN 1.0 WHEN NOT (NOT((denominator_value IS NULL))) THEN 0.0 END AS denominator_numeric
          FROM drug_strength
          WHERE (ingredient_concept_id IN (1125315))
        ) LHS
        LEFT JOIN og_063_1787232984
          ON (
            LHS.amount_numeric IS NOT DISTINCT FROM og_063_1787232984.amount_numeric AND
            LHS.amount_unit_concept_id IS NOT DISTINCT FROM og_063_1787232984.amount_unit_concept_id AND
            LHS.numerator_numeric IS NOT DISTINCT FROM og_063_1787232984.numerator_numeric AND
            LHS.numerator_unit_concept_id IS NOT DISTINCT FROM og_063_1787232984.numerator_unit_concept_id AND
            LHS.denominator_numeric IS NOT DISTINCT FROM og_063_1787232984.denominator_numeric AND
            LHS.denominator_unit_concept_id IS NOT DISTINCT FROM og_063_1787232984.denominator_unit_concept_id
          )
      ) RHS
        ON (LHS.drug_concept_id = RHS.drug_concept_id)
    ) q01
  ) q01
) "...1"
LEFT JOIN (
  SELECT concept_id_1 AS drug_concept_id, concept_id_2 AS dose_form_concept_id
  FROM concept_relationship
  WHERE (relationship_id = 'RxNorm has dose form')
) "...2"
  ON ("...1".drug_concept_id = "...2".drug_concept_id)
LEFT JOIN og_061_1787232984
  ON ("...2".dose_form_concept_id = og_061_1787232984.dose_form_concept_id)
LEFT JOIN concept
  ON ("...1".concept_id = concept.concept_id);

-- ---- statement 148 ----
DROP TABLE og_061_1787232984;

-- ---- statement 149 ----
SELECT concept_id, concept_name, concept_code
FROM concept
WHERE (standard_concept = 'S') AND (concept_class_id = 'Ingredient');

-- ---- statement 150 ----
SELECT * FROM og_206_1787233360 WHERE FALSE;

-- ---- statement 151 ----
CREATE  TABLE og_206_1787233360 AS SELECT #1 FROM _duckdb_write_view_gqdtkwjoot;

-- ---- statement 152 ----
SELECT *
FROM og_206_1787233360 q01
WHERE (0 = 1);

-- ---- statement 153 ----
SELECT * FROM og_207_1787233360 WHERE FALSE;

-- ---- statement 154 ----
CREATE TEMPORARY TABLE 
og_207_1787233360 AS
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
INNER JOIN og_206_1787233360
  ON (concept_ancestor.ancestor_concept_id = og_206_1787233360.ancestor_concept_id)
LEFT JOIN concept
  ON (concept_ancestor.descendant_concept_id = concept.concept_id);

-- ---- statement 155 ----
SELECT *
FROM og_207_1787233360;

-- ---- statement 156 ----
DROP TABLE og_206_1787233360;

-- ---- statement 157 ----
SELECT * FROM og_208_1787233360 WHERE FALSE;

-- ---- statement 158 ----
CREATE  TABLE og_208_1787233360 AS SELECT #1,#2 FROM _duckdb_write_view_uuqlqjggvl;

-- ---- statement 159 ----
SELECT *
FROM og_208_1787233360 q01
WHERE (0 = 1);

-- ---- statement 160 ----
SELECT * FROM og_209_1787233360 WHERE FALSE;

-- ---- statement 161 ----
CREATE TEMPORARY TABLE 
og_209_1787233360 AS
SELECT *
FROM og_208_1787233360;

-- ---- statement 162 ----
DROP TABLE og_208_1787233360;

-- ---- statement 163 ----
CREATE TABLE main.ing_cohort AS SELECT
  cohort_definition_id,
  person_id AS subject_id,
  drug_exposure_start_date AS cohort_start_date,
  drug_exposure_end_date AS cohort_end_date
FROM drug_exposure
INNER JOIN og_209_1787233360
  ON (drug_exposure.drug_concept_id = og_209_1787233360.drug_concept_id);

-- ---- statement 164 ----
SELECT * FROM ing_cohort WHERE FALSE;

-- ---- statement 165 ----
SELECT *
FROM ing_cohort q01
WHERE (0 = 1);

-- ---- statement 166 ----
SELECT COUNT(*) AS n
FROM ing_cohort;

-- ---- statement 167 ----
SELECT
  SUM(TRY_CAST((cohort_start_date IS NULL) AS INTEGER)) AS na_start,
  SUM(TRY_CAST((cohort_end_date IS NULL) AND NOT((cohort_start_date IS NULL)) AS INTEGER)) AS na_end,
  SUM(TRY_CAST(cohort_start_date > cohort_end_date AS INTEGER)) AS start_before_end
FROM ing_cohort;

-- ---- statement 168 ----
CREATE TABLE main.aoxfm_temp_table AS SELECT
  cohort_definition_id,
  subject_id,
  CASE WHEN (cohort_start_date < observation_period_start_date) THEN observation_period_start_date WHEN NOT (cohort_start_date < observation_period_start_date) THEN cohort_start_date END AS cohort_start_date,
  CASE WHEN (cohort_end_date > observation_period_end_date) THEN observation_period_end_date WHEN NOT (cohort_end_date > observation_period_end_date) THEN cohort_end_date END AS cohort_end_date,
  observation_period_id
FROM (
  SELECT
    LHS.*,
    observation_period_id,
    observation_period_start_date,
    observation_period_end_date
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        cohort_definition_id,
        subject_id,
        cohort_start_date,
        COALESCE(cohort_end_date, cohort_start_date) AS cohort_end_date
      FROM ing_cohort
      WHERE (NOT((cohort_start_date IS NULL)))
    ) q01
    WHERE (cohort_start_date <= cohort_end_date)
  ) LHS
  INNER JOIN observation_period
    ON (LHS.subject_id = observation_period.person_id)
) q01
WHERE
  (cohort_start_date <= observation_period_end_date) AND
  (cohort_end_date >= observation_period_start_date);

-- ---- statement 169 ----
SELECT *
FROM study_cohorts_set;

-- ---- statement 170 ----
SELECT * FROM og_210_1787233360 WHERE FALSE;

-- ---- statement 171 ----
CREATE  TABLE og_210_1787233360 AS SELECT #1 FROM _duckdb_write_view_bacetnzhal;

-- ---- statement 172 ----
SELECT *
FROM og_210_1787233360 q01
WHERE (0 = 1);

-- ---- statement 173 ----
SELECT * FROM og_211_1787233360 WHERE FALSE;

-- ---- statement 174 ----
CREATE TEMPORARY TABLE 
og_211_1787233360 AS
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
INNER JOIN og_210_1787233360
  ON (concept_ancestor.ancestor_concept_id = og_210_1787233360.ancestor_concept_id)
LEFT JOIN concept
  ON (concept_ancestor.descendant_concept_id = concept.concept_id);

-- ---- statement 175 ----
SELECT *
FROM og_211_1787233360;

-- ---- statement 176 ----
DROP TABLE og_210_1787233360;

-- ---- statement 177 ----
SELECT concept_id, concept_name
FROM concept
WHERE (concept_class_id = 'Ingredient');

-- ---- statement 178 ----
SELECT * FROM og_212_1787233360 WHERE FALSE;

-- ---- statement 179 ----
CREATE  TABLE og_212_1787233360 AS SELECT #1,#2 FROM _duckdb_write_view_jmljelfmdw;

-- ---- statement 180 ----
SELECT *
FROM og_212_1787233360 q01
WHERE (0 = 1);

-- ---- statement 181 ----
SELECT * FROM og_213_1787233360 WHERE FALSE;

-- ---- statement 182 ----
CREATE TEMPORARY TABLE 
og_213_1787233360 AS
SELECT *
FROM og_212_1787233360;

-- ---- statement 183 ----
DROP TABLE og_212_1787233360;

-- ---- statement 184 ----
CREATE TABLE main.tmp_028_main AS SELECT
  cohort_definition_id,
  person_id AS subject_id,
  drug_exposure_start_date AS cohort_start_date,
  drug_exposure_end_date AS cohort_end_date
FROM drug_exposure
INNER JOIN og_213_1787233360
  ON (drug_exposure.drug_concept_id = og_213_1787233360.drug_concept_id);

-- ---- statement 185 ----
SELECT * FROM tmp_028_main WHERE FALSE;

-- ---- statement 186 ----
SELECT *
FROM tmp_028_main q01
WHERE (0 = 1);

-- ---- statement 187 ----
SELECT COUNT(*) AS n
FROM tmp_028_main;

-- ---- statement 188 ----
SELECT
  SUM(TRY_CAST((cohort_start_date IS NULL) AS INTEGER)) AS na_start,
  SUM(TRY_CAST((cohort_end_date IS NULL) AND NOT((cohort_start_date IS NULL)) AS INTEGER)) AS na_end,
  SUM(TRY_CAST(cohort_start_date > cohort_end_date AS INTEGER)) AS start_before_end
FROM tmp_028_main;

-- ---- statement 189 ----
CREATE TABLE main.radni_temp_table AS SELECT
  cohort_definition_id,
  subject_id,
  CASE WHEN (cohort_start_date < observation_period_start_date) THEN observation_period_start_date WHEN NOT (cohort_start_date < observation_period_start_date) THEN cohort_start_date END AS cohort_start_date,
  CASE WHEN (cohort_end_date > observation_period_end_date) THEN observation_period_end_date WHEN NOT (cohort_end_date > observation_period_end_date) THEN cohort_end_date END AS cohort_end_date,
  observation_period_id
FROM (
  SELECT
    LHS.*,
    observation_period_id,
    observation_period_start_date,
    observation_period_end_date
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        cohort_definition_id,
        subject_id,
        cohort_start_date,
        COALESCE(cohort_end_date, cohort_start_date) AS cohort_end_date
      FROM tmp_028_main
      WHERE (NOT((cohort_start_date IS NULL)))
    ) q01
    WHERE (cohort_start_date <= cohort_end_date)
  ) LHS
  INNER JOIN observation_period
    ON (LHS.subject_id = observation_period.person_id)
) q01
WHERE
  (cohort_start_date <= observation_period_end_date) AND
  (cohort_end_date >= observation_period_start_date);

-- ---- statement 190 ----
SELECT * FROM og_033_1787233466 WHERE FALSE;

-- ---- statement 191 ----
CREATE  TABLE og_033_1787233466 AS SELECT #1 FROM _duckdb_write_view_clzfvgrtsa;

-- ---- statement 192 ----
SELECT *
FROM og_033_1787233466 q01
WHERE (0 = 1);

-- ---- statement 193 ----
SELECT * FROM og_034_1787233466 WHERE FALSE;

-- ---- statement 194 ----
CREATE TEMPORARY TABLE 
og_034_1787233466 AS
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
INNER JOIN og_033_1787233466
  ON (concept_ancestor.ancestor_concept_id = og_033_1787233466.ancestor_concept_id)
LEFT JOIN concept
  ON (concept_ancestor.descendant_concept_id = concept.concept_id);

-- ---- statement 195 ----
SELECT *
FROM og_034_1787233466;

-- ---- statement 196 ----
DROP TABLE og_033_1787233466;

-- ---- statement 197 ----
SELECT * FROM og_035_1787233466 WHERE FALSE;

-- ---- statement 198 ----
CREATE  TABLE og_035_1787233466 AS SELECT #1,#2 FROM _duckdb_write_view_fhaoydztjn;

-- ---- statement 199 ----
SELECT *
FROM og_035_1787233466 q01
WHERE (0 = 1);

-- ---- statement 200 ----
SELECT * FROM og_036_1787233466 WHERE FALSE;

-- ---- statement 201 ----
CREATE TEMPORARY TABLE 
og_036_1787233466 AS
SELECT *
FROM og_035_1787233466;

-- ---- statement 202 ----
DROP TABLE og_035_1787233466;

-- ---- statement 203 ----
CREATE TABLE main.ing_cohort AS SELECT
  cohort_definition_id,
  person_id AS subject_id,
  drug_exposure_start_date AS cohort_start_date,
  drug_exposure_end_date AS cohort_end_date
FROM drug_exposure
INNER JOIN og_036_1787233466
  ON (drug_exposure.drug_concept_id = og_036_1787233466.drug_concept_id);

-- ---- statement 204 ----
CREATE TABLE main.yukzg_temp_table AS SELECT
  cohort_definition_id,
  subject_id,
  CASE WHEN (cohort_start_date < observation_period_start_date) THEN observation_period_start_date WHEN NOT (cohort_start_date < observation_period_start_date) THEN cohort_start_date END AS cohort_start_date,
  CASE WHEN (cohort_end_date > observation_period_end_date) THEN observation_period_end_date WHEN NOT (cohort_end_date > observation_period_end_date) THEN cohort_end_date END AS cohort_end_date,
  observation_period_id
FROM (
  SELECT
    LHS.*,
    observation_period_id,
    observation_period_start_date,
    observation_period_end_date
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        cohort_definition_id,
        subject_id,
        cohort_start_date,
        COALESCE(cohort_end_date, cohort_start_date) AS cohort_end_date
      FROM ing_cohort
      WHERE (NOT((cohort_start_date IS NULL)))
    ) q01
    WHERE (cohort_start_date <= cohort_end_date)
  ) LHS
  INNER JOIN observation_period
    ON (LHS.subject_id = observation_period.person_id)
) q01
WHERE
  (cohort_start_date <= observation_period_end_date) AND
  (cohort_end_date >= observation_period_start_date);

-- ---- statement 205 ----
SELECT * FROM yukzg_temp_table WHERE FALSE;

-- ---- statement 206 ----
SELECT *
FROM yukzg_temp_table q01
WHERE (0 = 1);

-- ---- statement 207 ----
DROP TABLE ing_cohort;

-- ---- statement 208 ----
CREATE TABLE main.ing_cohort AS SELECT *
FROM yukzg_temp_table;

-- ---- statement 209 ----
DROP TABLE yukzg_temp_table;

-- ---- statement 210 ----
SELECT COUNT(*) AS n
FROM (
  SELECT
    ing_cohort.*,
    1 AS number_exposures,
    TRY_CAST(DATEDIFF('day', cohort_start_date, cohort_end_date) AS INTEGER) + 1 AS days_prescribed
  FROM ing_cohort
) q01;

-- ---- statement 211 ----
CREATE TABLE main.vdpoh_temp_table AS SELECT
  cohort_definition_id,
  subject_id,
  observation_period_id,
  MIN(date_event) AS cohort_start_date,
  MAX(date_event) AS cohort_end_date,
  TRY_CAST(SUM(number_exposures) AS INTEGER) AS number_exposures,
  TRY_CAST(SUM(days_prescribed) AS INTEGER) AS days_prescribed
FROM (
  SELECT
    cohort_definition_id,
    subject_id,
    observation_period_id,
    date_event,
    number_exposures,
    days_prescribed,
    date_id,
    SUM(era_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id, era_id ROWS UNBOUNDED PRECEDING) AS era_id
  FROM (
    SELECT
      q01.*,
      CASE WHEN (SUM(date_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN (-1) WHEN NOT (SUM(date_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN 0 END AS era_id
    FROM (
      SELECT q01.*, -1.0 AS date_id
      FROM (
        SELECT
          cohort_definition_id,
          subject_id,
          observation_period_id,
          cohort_start_date AS date_event,
          1 AS number_exposures,
          TRY_CAST(DATEDIFF('day', cohort_start_date, cohort_end_date) AS INTEGER) + 1 AS days_prescribed
        FROM ing_cohort
      ) q01

      UNION ALL

      SELECT q01.*, 0 AS number_exposures, 0 AS days_prescribed, 1.0 AS date_id
      FROM (
        SELECT
          cohort_definition_id,
          subject_id,
          observation_period_id,
          cohort_end_date AS date_event
        FROM ing_cohort
      ) q01
    ) q01
  ) q01
) q01
GROUP BY cohort_definition_id, subject_id, observation_period_id, era_id;

-- ---- statement 212 ----
SELECT * FROM vdpoh_temp_table WHERE FALSE;

-- ---- statement 213 ----
SELECT *
FROM vdpoh_temp_table q01
WHERE (0 = 1);

-- ---- statement 214 ----
CREATE TABLE main.ing_cohort AS SELECT *
FROM vdpoh_temp_table;

-- ---- statement 215 ----
DROP TABLE vdpoh_temp_table;

-- ---- statement 216 ----
SELECT * FROM ing_cohort_set WHERE FALSE;

-- ---- statement 217 ----
CREATE  TABLE ing_cohort_set AS SELECT #1,#2,#3 FROM _duckdb_write_view_njlyjtvgqe;

-- ---- statement 218 ----
SELECT *
FROM ing_cohort_set q02
WHERE (0 = 1);

-- ---- statement 219 ----
SELECT
  cohort_definition_id,
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM ing_cohort
GROUP BY cohort_definition_id;

-- ---- statement 220 ----
SELECT cohort_definition_id
FROM ing_cohort_set;

-- ---- statement 221 ----
SELECT * FROM ing_cohort_attrition WHERE FALSE;

-- ---- statement 222 ----
CREATE  TABLE ing_cohort_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_pmpuynjohz;

-- ---- statement 223 ----
SELECT *
FROM ing_cohort_attrition q01
WHERE (0 = 1);

-- ---- statement 224 ----
SELECT * FROM ing_cohort_codelist WHERE FALSE;

-- ---- statement 225 ----
CREATE  TABLE ing_cohort_codelist AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_hkwjvjanme;

-- ---- statement 226 ----
SELECT *
FROM ing_cohort_codelist q02
WHERE (0 = 1);

-- ---- statement 227 ----
SELECT ing_cohort.*
FROM ing_cohort
LIMIT 1;

-- ---- statement 228 ----
SELECT *
FROM ing_cohort_set;

-- ---- statement 229 ----
SELECT *
FROM ing_cohort_attrition;

-- ---- statement 230 ----
SELECT *
FROM ing_cohort_codelist;

-- ---- statement 231 ----
SELECT codelist_type
FROM ing_cohort_codelist;

-- ---- statement 232 ----
SELECT DISTINCT cohort_definition_id
FROM ing_cohort;

-- ---- statement 233 ----
SELECT DISTINCT cohort_definition_id
FROM ing_cohort_set;

-- ---- statement 234 ----
SELECT DISTINCT cohort_definition_id
FROM ing_cohort_attrition;

-- ---- statement 235 ----
SELECT DISTINCT cohort_definition_id
FROM ing_cohort_codelist;

-- ---- statement 236 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN (cohort_end_date < cohort_start_date) THEN 1 WHEN NOT (cohort_end_date < cohort_start_date) THEN 0 END AS end_before_start
  FROM ing_cohort
) q01
WHERE (end_before_start = 1);

-- ---- statement 237 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN (cohort_end_date >= next_cohort_start_date) THEN 1 WHEN NOT (cohort_end_date >= next_cohort_start_date) THEN 0 END AS overlap
  FROM (
    SELECT
      ing_cohort.*,
      LEAD(cohort_start_date, 1, NULL) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date) AS next_cohort_start_date
    FROM ing_cohort
  ) q01
) q01
WHERE (overlap = 1);

-- ---- statement 238 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN ((cohort_definition_id IS NULL) OR (subject_id IS NULL) OR (cohort_start_date IS NULL) OR (cohort_end_date IS NULL)) THEN 1 WHEN NOT ((cohort_definition_id IS NULL) OR (subject_id IS NULL) OR (cohort_start_date IS NULL) OR (cohort_end_date IS NULL)) THEN 0 END AS missing
  FROM ing_cohort
) q01
WHERE (missing = 1);

-- ---- statement 239 ----
SELECT COUNT(*) AS n
FROM (
  SELECT ing_cohort.*
  FROM ing_cohort
  WHERE NOT EXISTS (
    SELECT 1 FROM (
    SELECT
      cohort_definition_id,
      subject_id,
      cohort_start_date,
      cohort_end_date,
      observation_period_start_date,
      observation_period_end_date
    FROM ing_cohort
    INNER JOIN observation_period
      ON (ing_cohort.subject_id = observation_period.person_id)
) RHS
    WHERE
      (ing_cohort.cohort_definition_id = RHS.cohort_definition_id) AND
      (ing_cohort.subject_id = RHS.subject_id) AND
      (ing_cohort.cohort_start_date = RHS.cohort_start_date) AND
      (ing_cohort.cohort_end_date = RHS.cohort_end_date) AND
      (RHS.cohort_start_date >= RHS.observation_period_start_date AND RHS.cohort_start_date <= RHS.observation_period_end_date AND RHS.cohort_end_date >= RHS.observation_period_start_date AND RHS.cohort_end_date <= RHS.observation_period_end_date)
  )
) q01;

-- ---- statement 240 ----
SELECT COUNT(*) AS n
FROM (
  SELECT
    cohort_definition_id,
    subject_id,
    cohort_start_date,
    cohort_end_date,
    observation_period_id,
    number_exposures,
    days_prescribed
  FROM ing_cohort
) q01;

-- ---- statement 241 ----
CREATE TABLE main.qfhvw_temp_table AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  TRY_CAST(DATE_ADD(cohort_end_date, INTERVAL (-1) day) AS DATE) AS cohort_end_date
FROM (
  SELECT
    cohort_definition_id,
    subject_id,
    observation_period_id,
    era_id,
    MIN(date_event) AS cohort_start_date,
    MAX(date_event) AS cohort_end_date
  FROM (
    SELECT
      cohort_definition_id,
      subject_id,
      observation_period_id,
      date_event,
      date_id,
      SUM(era_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id, era_id ROWS UNBOUNDED PRECEDING) AS era_id
    FROM (
      SELECT
        q01.*,
        CASE WHEN (SUM(date_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN (-1) WHEN NOT (SUM(date_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN 0 END AS era_id
      FROM (
        SELECT q01.*, -1.0 AS date_id
        FROM (
          SELECT
            cohort_definition_id,
            subject_id,
            observation_period_id,
            cohort_start_date AS date_event
          FROM ing_cohort
        ) q01

        UNION ALL

        SELECT
          cohort_definition_id,
          subject_id,
          observation_period_id,
          TRY_CAST(DATE_ADD(date_event, INTERVAL (1) day) AS DATE) AS date_event,
          date_id
        FROM (
          SELECT q01.*, 1.0 AS date_id
          FROM (
            SELECT
              cohort_definition_id,
              subject_id,
              observation_period_id,
              cohort_end_date AS date_event
            FROM ing_cohort
          ) q01
        ) q01
      ) q01
    ) q01
  ) q01
  GROUP BY cohort_definition_id, subject_id, observation_period_id, era_id
) q01;

-- ---- statement 242 ----
SELECT * FROM qfhvw_temp_table WHERE FALSE;

-- ---- statement 243 ----
SELECT *
FROM qfhvw_temp_table q01
WHERE (0 = 1);

-- ---- statement 244 ----
CREATE TABLE main.ing_cohort AS SELECT *
FROM qfhvw_temp_table;

-- ---- statement 245 ----
DROP TABLE qfhvw_temp_table;

-- ---- statement 246 ----
SELECT
  cohort_definition_id,
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT ing_cohort.*
  FROM ing_cohort
  WHERE (cohort_definition_id IN (1))
) q01
GROUP BY cohort_definition_id;

-- ---- statement 247 ----
SELECT cohort_name
FROM ing_cohort_set;

-- ---- statement 248 ----
SELECT ing_cohort_set.*
FROM ing_cohort_set
LIMIT 1;

-- ---- statement 249 ----
CREATE TABLE main.og_037_1787233467 AS SELECT *
FROM ing_cohort_set;

-- ---- statement 250 ----
SELECT * FROM og_037_1787233467 WHERE FALSE;

-- ---- statement 251 ----
SELECT *
FROM og_037_1787233467 q01
WHERE (0 = 1);

-- ---- statement 252 ----
DROP TABLE ing_cohort_set;

-- ---- statement 253 ----
CREATE TABLE main.ing_cohort_set AS SELECT *
FROM og_037_1787233467;

-- ---- statement 254 ----
SELECT *
FROM ing_cohort_set q01
WHERE (0 = 1);

-- ---- statement 255 ----
DROP TABLE og_037_1787233467;

-- ---- statement 256 ----
DROP TABLE ing_cohort_attrition;

-- ---- statement 257 ----
CREATE  TABLE ing_cohort_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_izdekzpaky;

-- ---- statement 258 ----
SELECT *
FROM ing_cohort_attrition q02
WHERE (0 = 1);

-- ---- statement 259 ----
SELECT ing_cohort_codelist.*
FROM ing_cohort_codelist
LIMIT 1;

-- ---- statement 260 ----
CREATE TABLE main.og_038_1787233467 AS SELECT *
FROM ing_cohort_codelist;

-- ---- statement 261 ----
SELECT * FROM og_038_1787233467 WHERE FALSE;

-- ---- statement 262 ----
SELECT *
FROM og_038_1787233467 q01
WHERE (0 = 1);

-- ---- statement 263 ----
DROP TABLE ing_cohort_codelist;

-- ---- statement 264 ----
CREATE TABLE main.ing_cohort_codelist AS SELECT *
FROM og_038_1787233467;

-- ---- statement 265 ----
SELECT *
FROM ing_cohort_codelist q01
WHERE (0 = 1);

-- ---- statement 266 ----
DROP TABLE og_038_1787233467;

-- ---- statement 267 ----
CREATE  TABLE ing_cohort_set AS SELECT #1,#2,#3,#4,#5,#6,#7,#8 FROM _duckdb_write_view_kguykzltau;

-- ---- statement 268 ----
SELECT ing_cohort_attrition.*
FROM ing_cohort_attrition
LIMIT 1;

-- ---- statement 269 ----
CREATE TABLE main.og_039_1787233467 AS SELECT *
FROM ing_cohort_attrition;

-- ---- statement 270 ----
SELECT * FROM og_039_1787233467 WHERE FALSE;

-- ---- statement 271 ----
SELECT *
FROM og_039_1787233467 q01
WHERE (0 = 1);

-- ---- statement 272 ----
CREATE TABLE main.ing_cohort_attrition AS SELECT *
FROM og_039_1787233467;

-- ---- statement 273 ----
DROP TABLE og_039_1787233467;

-- ---- statement 274 ----
CREATE TABLE main.og_040_1787233467 AS SELECT *
FROM ing_cohort_codelist;

-- ---- statement 275 ----
SELECT * FROM og_040_1787233467 WHERE FALSE;

-- ---- statement 276 ----
SELECT *
FROM og_040_1787233467 q01
WHERE (0 = 1);

-- ---- statement 277 ----
CREATE TABLE main.ing_cohort_codelist AS SELECT *
FROM og_040_1787233467;

-- ---- statement 278 ----
DROP TABLE og_040_1787233467;

-- ---- statement 279 ----
SELECT COUNT(*) AS n
FROM (
  SELECT ing_cohort.*
  FROM ing_cohort
  WHERE NOT EXISTS (
    SELECT 1 FROM (
    SELECT
      ing_cohort.*,
      observation_period_start_date,
      observation_period_end_date
    FROM ing_cohort
    INNER JOIN observation_period
      ON (ing_cohort.subject_id = observation_period.person_id)
) RHS
    WHERE
      (ing_cohort.cohort_definition_id = RHS.cohort_definition_id) AND
      (ing_cohort.subject_id = RHS.subject_id) AND
      (ing_cohort.cohort_start_date = RHS.cohort_start_date) AND
      (ing_cohort.cohort_end_date = RHS.cohort_end_date) AND
      (RHS.cohort_start_date >= RHS.observation_period_start_date AND RHS.cohort_start_date <= RHS.observation_period_end_date AND RHS.cohort_end_date >= RHS.observation_period_start_date AND RHS.cohort_end_date <= RHS.observation_period_end_date)
  )
) q01;

-- ---- statement 280 ----
CREATE TABLE main.ayqwv_temp_table AS SELECT cohort_definition_id, subject_id, cohort_start_date, cohort_end_date
FROM (
  SELECT
    ing_cohort.*,
    MIN(cohort_start_date) OVER (PARTITION BY subject_id, cohort_definition_id) AS col01
  FROM ing_cohort
) q01
WHERE (cohort_start_date = col01 OR (NOT(cohort_definition_id IN (1))));

-- ---- statement 281 ----
SELECT * FROM ayqwv_temp_table WHERE FALSE;

-- ---- statement 282 ----
SELECT *
FROM ayqwv_temp_table q01
WHERE (0 = 1);

-- ---- statement 283 ----
CREATE TABLE main.ing_cohort AS SELECT *
FROM ayqwv_temp_table;

-- ---- statement 284 ----
DROP TABLE ayqwv_temp_table;

-- ---- statement 285 ----
CREATE  TABLE ing_cohort_set AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9 FROM _duckdb_write_view_rxqvmdhbxb;

-- ---- statement 286 ----
CREATE TABLE main.og_041_1787233467 AS SELECT *
FROM ing_cohort_attrition;

-- ---- statement 287 ----
SELECT * FROM og_041_1787233467 WHERE FALSE;

-- ---- statement 288 ----
SELECT *
FROM og_041_1787233467 q01
WHERE (0 = 1);

-- ---- statement 289 ----
CREATE TABLE main.ing_cohort_attrition AS SELECT *
FROM og_041_1787233467;

-- ---- statement 290 ----
DROP TABLE og_041_1787233467;

-- ---- statement 291 ----
CREATE TABLE main.og_042_1787233467 AS SELECT *
FROM ing_cohort_codelist;

-- ---- statement 292 ----
SELECT * FROM og_042_1787233467 WHERE FALSE;

-- ---- statement 293 ----
SELECT *
FROM og_042_1787233467 q01
WHERE (0 = 1);

-- ---- statement 294 ----
CREATE TABLE main.ing_cohort_codelist AS SELECT *
FROM og_042_1787233467;

-- ---- statement 295 ----
DROP TABLE og_042_1787233467;

-- ---- statement 296 ----
CREATE TABLE main.og_043_1787233467 AS SELECT *
FROM ing_cohort_set;

-- ---- statement 297 ----
SELECT * FROM og_043_1787233467 WHERE FALSE;

-- ---- statement 298 ----
SELECT *
FROM og_043_1787233467 q01
WHERE (0 = 1);

-- ---- statement 299 ----
CREATE TABLE main.ing_cohort_set AS SELECT *
FROM og_043_1787233467;

-- ---- statement 300 ----
DROP TABLE og_043_1787233467;

-- ---- statement 301 ----
CREATE  TABLE ing_cohort_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_totayacgch;

-- ---- statement 302 ----
CREATE TABLE main.og_044_1787233467 AS SELECT *
FROM ing_cohort_codelist;

-- ---- statement 303 ----
SELECT * FROM og_044_1787233467 WHERE FALSE;

-- ---- statement 304 ----
SELECT *
FROM og_044_1787233467 q01
WHERE (0 = 1);

-- ---- statement 305 ----
CREATE TABLE main.ing_cohort_codelist AS SELECT *
FROM og_044_1787233467;

-- ---- statement 306 ----
DROP TABLE og_044_1787233467;

-- ---- statement 307 ----
CREATE TABLE main.dgqbm_temp_table AS SELECT ing_cohort.*
FROM ing_cohort
WHERE NOT EXISTS (
  SELECT 1 FROM (
  SELECT q01.*, DATEDIFF('day', prior_end_date, cohort_start_date) AS prior_time
  FROM (
    SELECT
      ing_cohort.*,
      LAG(cohort_end_date, 1, NULL) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date) AS prior_end_date
    FROM ing_cohort
    WHERE (cohort_definition_id IN (1))
  ) q01
) RHS
  WHERE
    (ing_cohort.cohort_definition_id = RHS.cohort_definition_id) AND
    (ing_cohort.subject_id = RHS.subject_id) AND
    (ing_cohort.cohort_start_date = RHS.cohort_start_date) AND
    (RHS.prior_time <= 30.0)
);

-- ---- statement 308 ----
SELECT * FROM dgqbm_temp_table WHERE FALSE;

-- ---- statement 309 ----
SELECT *
FROM dgqbm_temp_table q01
WHERE (0 = 1);

-- ---- statement 310 ----
CREATE TABLE main.ing_cohort AS SELECT *
FROM dgqbm_temp_table;

-- ---- statement 311 ----
DROP TABLE dgqbm_temp_table;

-- ---- statement 312 ----
CREATE  TABLE ing_cohort_set AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9,#10 FROM _duckdb_write_view_shptblcbnx;

-- ---- statement 313 ----
CREATE TABLE main.og_045_1787233467 AS SELECT *
FROM ing_cohort_attrition;

-- ---- statement 314 ----
SELECT * FROM og_045_1787233467 WHERE FALSE;

-- ---- statement 315 ----
SELECT *
FROM og_045_1787233467 q01
WHERE (0 = 1);

-- ---- statement 316 ----
CREATE TABLE main.ing_cohort_attrition AS SELECT *
FROM og_045_1787233467;

-- ---- statement 317 ----
DROP TABLE og_045_1787233467;

-- ---- statement 318 ----
CREATE TABLE main.og_046_1787233467 AS SELECT *
FROM ing_cohort_codelist;

-- ---- statement 319 ----
SELECT * FROM og_046_1787233467 WHERE FALSE;

-- ---- statement 320 ----
SELECT *
FROM og_046_1787233467 q01
WHERE (0 = 1);

-- ---- statement 321 ----
CREATE TABLE main.ing_cohort_codelist AS SELECT *
FROM og_046_1787233467;

-- ---- statement 322 ----
DROP TABLE og_046_1787233467;

-- ---- statement 323 ----
CREATE TABLE main.og_047_1787233468 AS SELECT *
FROM ing_cohort_set;

-- ---- statement 324 ----
SELECT * FROM og_047_1787233468 WHERE FALSE;

-- ---- statement 325 ----
SELECT *
FROM og_047_1787233468 q01
WHERE (0 = 1);

-- ---- statement 326 ----
CREATE TABLE main.ing_cohort_set AS SELECT *
FROM og_047_1787233468;

-- ---- statement 327 ----
DROP TABLE og_047_1787233468;

-- ---- statement 328 ----
CREATE  TABLE ing_cohort_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_jbpxohsoha;

-- ---- statement 329 ----
CREATE TABLE main.og_048_1787233468 AS SELECT *
FROM ing_cohort_codelist;

-- ---- statement 330 ----
SELECT * FROM og_048_1787233468 WHERE FALSE;

-- ---- statement 331 ----
SELECT *
FROM og_048_1787233468 q01
WHERE (0 = 1);

-- ---- statement 332 ----
CREATE TABLE main.ing_cohort_codelist AS SELECT *
FROM og_048_1787233468;

-- ---- statement 333 ----
DROP TABLE og_048_1787233468;

-- ---- statement 334 ----
SELECT cohort_start_date
FROM ing_cohort
LIMIT 1;

-- ---- statement 335 ----
CREATE TABLE main.aqcom_temp_table AS SELECT cohort_definition_id, subject_id, cohort_start_date, cohort_end_date
FROM (
  SELECT ing_cohort.*, id_nsf
  FROM ing_cohort
  LEFT JOIN (
    SELECT
      subject_id,
      cohort_start_date,
      TRY_CAST(DATEDIFF('day', start_date, cohort_start_date) AS INTEGER) AS id_nsf
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_date,
        observation_period_end_date AS end_date
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date
        FROM ing_cohort
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_date <= cohort_start_date AND end_date >= cohort_start_date)
  ) RHS
    ON (
      ing_cohort.subject_id = RHS.subject_id AND
      ing_cohort.cohort_start_date = RHS.cohort_start_date
    )
) q01
WHERE (id_nsf >= 180.0 OR (NOT(cohort_definition_id IN (1))));

-- ---- statement 336 ----
SELECT * FROM aqcom_temp_table WHERE FALSE;

-- ---- statement 337 ----
SELECT *
FROM aqcom_temp_table q01
WHERE (0 = 1);

-- ---- statement 338 ----
CREATE TABLE main.ing_cohort AS SELECT *
FROM aqcom_temp_table;

-- ---- statement 339 ----
DROP TABLE aqcom_temp_table;

-- ---- statement 340 ----
CREATE  TABLE ing_cohort_set AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9,#10,#11 FROM _duckdb_write_view_epzibdtlmc;

-- ---- statement 341 ----
CREATE TABLE main.og_049_1787233468 AS SELECT *
FROM ing_cohort_attrition;

-- ---- statement 342 ----
SELECT * FROM og_049_1787233468 WHERE FALSE;

-- ---- statement 343 ----
SELECT *
FROM og_049_1787233468 q01
WHERE (0 = 1);

-- ---- statement 344 ----
CREATE TABLE main.ing_cohort_attrition AS SELECT *
FROM og_049_1787233468;

-- ---- statement 345 ----
DROP TABLE og_049_1787233468;

-- ---- statement 346 ----
CREATE TABLE main.og_050_1787233468 AS SELECT *
FROM ing_cohort_codelist;

-- ---- statement 347 ----
SELECT * FROM og_050_1787233468 WHERE FALSE;

-- ---- statement 348 ----
SELECT *
FROM og_050_1787233468 q01
WHERE (0 = 1);

-- ---- statement 349 ----
CREATE TABLE main.ing_cohort_codelist AS SELECT *
FROM og_050_1787233468;

-- ---- statement 350 ----
DROP TABLE og_050_1787233468;

-- ---- statement 351 ----
CREATE TABLE main.og_051_1787233468 AS SELECT *
FROM ing_cohort_set;

-- ---- statement 352 ----
SELECT * FROM og_051_1787233468 WHERE FALSE;

-- ---- statement 353 ----
SELECT *
FROM og_051_1787233468 q01
WHERE (0 = 1);

-- ---- statement 354 ----
CREATE TABLE main.ing_cohort_set AS SELECT *
FROM og_051_1787233468;

-- ---- statement 355 ----
DROP TABLE og_051_1787233468;

-- ---- statement 356 ----
CREATE  TABLE ing_cohort_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_qkweadqfuy;

-- ---- statement 357 ----
CREATE TABLE main.og_052_1787233468 AS SELECT *
FROM ing_cohort_codelist;

-- ---- statement 358 ----
SELECT * FROM og_052_1787233468 WHERE FALSE;

-- ---- statement 359 ----
SELECT *
FROM og_052_1787233468 q01
WHERE (0 = 1);

-- ---- statement 360 ----
CREATE TABLE main.ing_cohort_codelist AS SELECT *
FROM og_052_1787233468;

-- ---- statement 361 ----
DROP TABLE og_052_1787233468;

-- ---- statement 362 ----
SELECT * FROM tmp_001_og_053_1787233468 WHERE FALSE;

-- ---- statement 363 ----
CREATE  TABLE tmp_001_og_053_1787233468 AS SELECT #1,#2 FROM _duckdb_write_view_ejewceepiy;

-- ---- statement 364 ----
SELECT *
FROM tmp_001_og_053_1787233468 q01
WHERE (0 = 1);

-- ---- statement 365 ----
SELECT cohort_start_date
FROM (
  SELECT DISTINCT subject_id, cohort_start_date, cohort_end_date
  FROM ing_cohort
) q01
LIMIT 1;

-- ---- statement 366 ----
CREATE TABLE main.og_055_1787233468 AS SELECT DISTINCT subject_id, cohort_start_date
FROM (
  SELECT DISTINCT subject_id, cohort_start_date, cohort_end_date
  FROM ing_cohort
) q01;

-- ---- statement 367 ----
SELECT * FROM og_055_1787233468 WHERE FALSE;

-- ---- statement 368 ----
SELECT *
FROM og_055_1787233468 q01
WHERE (0 = 1);

-- ---- statement 369 ----
CREATE TABLE main.rbkfa_temp_table AS SELECT subject_id, cohort_start_date, end_date AS id_uma
FROM (
  SELECT
    og_055_1787233468.*,
    observation_period_start_date AS start_date,
    observation_period_end_date AS end_date
  FROM og_055_1787233468
  INNER JOIN observation_period
    ON (og_055_1787233468.subject_id = observation_period.person_id)
) q01
WHERE (start_date <= cohort_start_date AND end_date >= cohort_start_date);

-- ---- statement 370 ----
SELECT * FROM rbkfa_temp_table WHERE FALSE;

-- ---- statement 371 ----
SELECT *
FROM rbkfa_temp_table q01
WHERE (0 = 1);

-- ---- statement 372 ----
DROP TABLE og_055_1787233468;

-- ---- statement 373 ----
CREATE TABLE main.og_055_1787233468 AS SELECT *
FROM rbkfa_temp_table;

-- ---- statement 374 ----
DROP TABLE rbkfa_temp_table;

-- ---- statement 375 ----
CREATE TABLE main.tmp_001_og_054_1787233468 AS SELECT LHS.*, id_uma
FROM (
  SELECT DISTINCT subject_id, cohort_start_date, cohort_end_date
  FROM ing_cohort
) LHS
LEFT JOIN og_055_1787233468
  ON (
    LHS.subject_id = og_055_1787233468.subject_id AND
    LHS.cohort_start_date = og_055_1787233468.cohort_start_date
  );

-- ---- statement 376 ----
SELECT * FROM tmp_001_og_054_1787233468 WHERE FALSE;

-- ---- statement 377 ----
SELECT *
FROM tmp_001_og_054_1787233468 q01
WHERE (0 = 1);

-- ---- statement 378 ----
CREATE TABLE main.tmp_001_og_056_1787233468 AS SELECT q01.*
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    cohort_end_date,
    drug_exposure_start_date,
    CASE WHEN ((drug_exposure_end_date IS NULL)) THEN drug_exposure_start_date WHEN NOT ((drug_exposure_end_date IS NULL)) THEN drug_exposure_end_date END AS drug_exposure_end_date,
    quantity,
    drug_concept_id,
    concept_name
  FROM (
    SELECT
      LHS.*,
      drug_exposure_start_date,
      drug_exposure_end_date,
      quantity,
      drug_concept_id,
      concept_name
    FROM (
      SELECT
        subject_id,
        cohort_start_date,
        CASE WHEN ((cohort_end_date IS NULL)) THEN id_uma WHEN NOT ((cohort_end_date IS NULL)) THEN cohort_end_date END AS cohort_end_date
      FROM tmp_001_og_054_1787233468
    ) LHS
    INNER JOIN (
      SELECT
        person_id AS subject_id,
        drug_exposure_start_date,
        drug_exposure_end_date,
        quantity,
        drug_exposure.drug_concept_id AS drug_concept_id,
        concept_name
      FROM drug_exposure
      INNER JOIN tmp_001_og_053_1787233468
        ON (drug_exposure.drug_concept_id = tmp_001_og_053_1787233468.drug_concept_id)
    ) RHS
      ON (LHS.subject_id = RHS.subject_id)
  ) q01
) q01
WHERE
  (drug_exposure_start_date <= drug_exposure_end_date) AND
  (drug_exposure_start_date >= cohort_start_date AND drug_exposure_start_date <= cohort_end_date);

-- ---- statement 379 ----
SELECT * FROM tmp_001_og_056_1787233468 WHERE FALSE;

-- ---- statement 380 ----
SELECT *
FROM tmp_001_og_056_1787233468 q01
WHERE (0 = 1);

-- ---- statement 381 ----
SELECT DISTINCT concept_name
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    cohort_end_date,
    concept_name,
    TRY_CAST(COUNT(*) AS INTEGER) AS number_exposures,
    MIN(drug_exposure_start_date) AS time_to_exposure,
    TRY_CAST(SUM(quantity) AS DOUBLE) AS cumulative_quantity
  FROM tmp_001_og_056_1787233468
  GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name
) q01;

-- ---- statement 382 ----
SELECT * FROM og_057_1787233468 WHERE FALSE;

-- ---- statement 383 ----
CREATE TEMPORARY TABLE 
og_057_1787233468 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  COALESCE(number_exposures_ingredient_1125315_descendants, 0) AS number_exposures_ingredient_1125315_descendants,
  time_to_exposure_ingredient_1125315_descendants,
  COALESCE(cumulative_quantity_ingredient_1125315_descendants, 0) AS cumulative_quantity_ingredient_1125315_descendants
FROM (
  SELECT
    ing_cohort.*,
    number_exposures_ingredient_1125315_descendants,
    time_to_exposure_ingredient_1125315_descendants,
    cumulative_quantity_ingredient_1125315_descendants
  FROM ing_cohort
  LEFT JOIN (
    SELECT
      subject_id,
      cohort_start_date,
      cohort_end_date,
      MAX(CASE WHEN (concept_name = 'ingredient_1125315_descendants') THEN number_exposures END) AS number_exposures_ingredient_1125315_descendants,
      MAX(CASE WHEN (concept_name = 'ingredient_1125315_descendants') THEN time_to_exposure END) AS time_to_exposure_ingredient_1125315_descendants,
      MAX(CASE WHEN (concept_name = 'ingredient_1125315_descendants') THEN cumulative_quantity END) AS cumulative_quantity_ingredient_1125315_descendants
    FROM (
      SELECT
        subject_id,
        cohort_start_date,
        cohort_end_date,
        concept_name,
        number_exposures,
        CASE WHEN (time_to_exposure <= cohort_start_date) THEN 0 WHEN NOT (time_to_exposure <= cohort_start_date) THEN (TRY_CAST(DATEDIFF('day', cohort_start_date, time_to_exposure) AS INTEGER)) END AS time_to_exposure,
        cumulative_quantity
      FROM (
        SELECT
          subject_id,
          cohort_start_date,
          cohort_end_date,
          concept_name,
          TRY_CAST(COUNT(*) AS INTEGER) AS number_exposures,
          MIN(drug_exposure_start_date) AS time_to_exposure,
          TRY_CAST(SUM(quantity) AS DOUBLE) AS cumulative_quantity
        FROM tmp_001_og_056_1787233468
        GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name
      ) q01
    ) q01
    GROUP BY subject_id, cohort_start_date, cohort_end_date
  ) RHS
    ON (
      ing_cohort.subject_id = RHS.subject_id AND
      ing_cohort.cohort_start_date = RHS.cohort_start_date AND
      ing_cohort.cohort_end_date = RHS.cohort_end_date
    )
) q01;

-- ---- statement 384 ----
SELECT DISTINCT concept_name
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    cohort_end_date,
    drug_exposure_start_date,
    drug_exposure_end_date,
    quantity,
    drug_concept_id,
    concept_name
  FROM (
    SELECT
      tmp_001_og_056_1787233468.*,
      MIN(drug_exposure_start_date) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name) AS col01
    FROM tmp_001_og_056_1787233468
  ) q01
  WHERE (drug_exposure_start_date = col01)
) q01
GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name;

-- ---- statement 385 ----
SELECT * FROM og_058_1787233468 WHERE FALSE;

-- ---- statement 386 ----
CREATE TEMPORARY TABLE 
og_058_1787233468 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  number_exposures_ingredient_1125315_descendants,
  time_to_exposure_ingredient_1125315_descendants,
  cumulative_quantity_ingredient_1125315_descendants,
  COALESCE(initial_quantity_ingredient_1125315_descendants, 0) AS initial_quantity_ingredient_1125315_descendants,
  initial_exposure_duration_ingredient_1125315_descendants
FROM (
  SELECT
    og_057_1787233468.*,
    initial_quantity_ingredient_1125315_descendants,
    initial_exposure_duration_ingredient_1125315_descendants
  FROM og_057_1787233468
  LEFT JOIN (
    SELECT
      subject_id,
      cohort_start_date,
      cohort_end_date,
      MAX(CASE WHEN (concept_name = 'ingredient_1125315_descendants') THEN initial_quantity END) AS initial_quantity_ingredient_1125315_descendants,
      MAX(CASE WHEN (concept_name = 'ingredient_1125315_descendants') THEN initial_exposure_duration END) AS initial_exposure_duration_ingredient_1125315_descendants
    FROM (
      SELECT
        subject_id,
        cohort_start_date,
        cohort_end_date,
        concept_name,
        TRY_CAST(SUM(quantity) AS DOUBLE) AS initial_quantity,
        MAX(TRY_CAST(DATEDIFF('day', drug_exposure_start_date, drug_exposure_end_date) AS INTEGER) + 1) AS initial_exposure_duration
      FROM (
        SELECT
          subject_id,
          cohort_start_date,
          cohort_end_date,
          drug_exposure_start_date,
          drug_exposure_end_date,
          quantity,
          drug_concept_id,
          concept_name
        FROM (
          SELECT
            tmp_001_og_056_1787233468.*,
            MIN(drug_exposure_start_date) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name) AS col01
          FROM tmp_001_og_056_1787233468
        ) q01
        WHERE (drug_exposure_start_date = col01)
      ) q01
      GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name
    ) q01
    GROUP BY subject_id, cohort_start_date, cohort_end_date
  ) RHS
    ON (
      og_057_1787233468.subject_id = RHS.subject_id AND
      og_057_1787233468.cohort_start_date = RHS.cohort_start_date AND
      og_057_1787233468.cohort_end_date = RHS.cohort_end_date
    )
) q01;

-- ---- statement 387 ----
SELECT COUNT(*) AS n
FROM tmp_001_og_056_1787233468;

-- ---- statement 388 ----
SELECT DISTINCT concept_name
FROM (
  SELECT
    q01.*,
    TRY_CAST(DATEDIFF('day', drug_exposure_start_date, drug_exposure_end_date) AS INTEGER) + 1 AS exposed_time
  FROM (
    SELECT
      subject_id,
      cohort_start_date,
      cohort_end_date,
      concept_name,
      CASE WHEN (drug_exposure_start_date <= cohort_start_date) THEN cohort_start_date WHEN NOT (drug_exposure_start_date <= cohort_start_date) THEN drug_exposure_start_date END AS drug_exposure_start_date,
      CASE WHEN (drug_exposure_end_date >= cohort_end_date) THEN cohort_end_date WHEN NOT (drug_exposure_end_date >= cohort_end_date) THEN drug_exposure_end_date END AS drug_exposure_end_date
    FROM (
      SELECT
        subject_id,
        cohort_start_date,
        cohort_end_date,
        concept_name,
        drug_exposure_start_date,
        TRY_CAST(DATE_ADD(drug_exposure_end_date, INTERVAL (-30) day) AS DATE) AS drug_exposure_end_date
      FROM (
        SELECT
          subject_id,
          cohort_start_date,
          cohort_end_date,
          concept_name,
          era_id,
          MIN(date_event) AS drug_exposure_start_date,
          MAX(date_event) AS drug_exposure_end_date
        FROM (
          SELECT
            subject_id,
            cohort_start_date,
            cohort_end_date,
            concept_name,
            date_event,
            date_id,
            SUM(era_id) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name ORDER BY date_event, date_id, era_id ROWS UNBOUNDED PRECEDING) AS era_id
          FROM (
            SELECT
              q01.*,
              CASE WHEN (SUM(date_id) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN (-1) WHEN NOT (SUM(date_id) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN 0 END AS era_id
            FROM (
              SELECT q01.*, -1.0 AS date_id
              FROM (
                SELECT
                  subject_id,
                  cohort_start_date,
                  cohort_end_date,
                  concept_name,
                  drug_exposure_start_date AS date_event
                FROM tmp_001_og_056_1787233468
              ) q01

              UNION ALL

              SELECT
                subject_id,
                cohort_start_date,
                cohort_end_date,
                concept_name,
                TRY_CAST(DATE_ADD(date_event, INTERVAL (30) day) AS DATE) AS date_event,
                date_id
              FROM (
                SELECT q01.*, 1.0 AS date_id
                FROM (
                  SELECT
                    subject_id,
                    cohort_start_date,
                    cohort_end_date,
                    concept_name,
                    drug_exposure_end_date AS date_event
                  FROM tmp_001_og_056_1787233468
                ) q01
              ) q01
            ) q01
          ) q01
        ) q01
        GROUP BY
          subject_id,
          cohort_start_date,
          cohort_end_date,
          concept_name,
          era_id
      ) q01
    ) q01
  ) q01
) q01
GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name;

-- ---- statement 389 ----
SELECT * FROM og_059_1787233469 WHERE FALSE;

-- ---- statement 390 ----
CREATE TEMPORARY TABLE 
og_059_1787233469 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  number_exposures_ingredient_1125315_descendants,
  time_to_exposure_ingredient_1125315_descendants,
  cumulative_quantity_ingredient_1125315_descendants,
  initial_quantity_ingredient_1125315_descendants,
  initial_exposure_duration_ingredient_1125315_descendants,
  COALESCE(number_eras_ingredient_1125315_descendants, 0) AS number_eras_ingredient_1125315_descendants,
  COALESCE(days_exposed_ingredient_1125315_descendants, 0) AS days_exposed_ingredient_1125315_descendants
FROM (
  SELECT
    og_058_1787233468.*,
    number_eras_ingredient_1125315_descendants,
    days_exposed_ingredient_1125315_descendants
  FROM og_058_1787233468
  LEFT JOIN (
    SELECT
      subject_id,
      cohort_start_date,
      cohort_end_date,
      MAX(CASE WHEN (concept_name = 'ingredient_1125315_descendants') THEN number_eras END) AS number_eras_ingredient_1125315_descendants,
      MAX(CASE WHEN (concept_name = 'ingredient_1125315_descendants') THEN days_exposed END) AS days_exposed_ingredient_1125315_descendants
    FROM (
      SELECT
        subject_id,
        cohort_start_date,
        cohort_end_date,
        concept_name,
        TRY_CAST(COUNT(*) AS INTEGER) AS number_eras,
        TRY_CAST(SUM(exposed_time) AS INTEGER) AS days_exposed
      FROM (
        SELECT
          q01.*,
          TRY_CAST(DATEDIFF('day', drug_exposure_start_date, drug_exposure_end_date) AS INTEGER) + 1 AS exposed_time
        FROM (
          SELECT
            subject_id,
            cohort_start_date,
            cohort_end_date,
            concept_name,
            CASE WHEN (drug_exposure_start_date <= cohort_start_date) THEN cohort_start_date WHEN NOT (drug_exposure_start_date <= cohort_start_date) THEN drug_exposure_start_date END AS drug_exposure_start_date,
            CASE WHEN (drug_exposure_end_date >= cohort_end_date) THEN cohort_end_date WHEN NOT (drug_exposure_end_date >= cohort_end_date) THEN drug_exposure_end_date END AS drug_exposure_end_date
          FROM (
            SELECT
              subject_id,
              cohort_start_date,
              cohort_end_date,
              concept_name,
              drug_exposure_start_date,
              TRY_CAST(DATE_ADD(drug_exposure_end_date, INTERVAL (-30) day) AS DATE) AS drug_exposure_end_date
            FROM (
              SELECT
                subject_id,
                cohort_start_date,
                cohort_end_date,
                concept_name,
                era_id,
                MIN(date_event) AS drug_exposure_start_date,
                MAX(date_event) AS drug_exposure_end_date
              FROM (
                SELECT
                  subject_id,
                  cohort_start_date,
                  cohort_end_date,
                  concept_name,
                  date_event,
                  date_id,
                  SUM(era_id) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name ORDER BY date_event, date_id, era_id ROWS UNBOUNDED PRECEDING) AS era_id
                FROM (
                  SELECT
                    q01.*,
                    CASE WHEN (SUM(date_id) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN (-1) WHEN NOT (SUM(date_id) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN 0 END AS era_id
                  FROM (
                    SELECT q01.*, -1.0 AS date_id
                    FROM (
                      SELECT
                        subject_id,
                        cohort_start_date,
                        cohort_end_date,
                        concept_name,
                        drug_exposure_start_date AS date_event
                      FROM tmp_001_og_056_1787233468
                    ) q01

                    UNION ALL

                    SELECT
                      subject_id,
                      cohort_start_date,
                      cohort_end_date,
                      concept_name,
                      TRY_CAST(DATE_ADD(date_event, INTERVAL (30) day) AS DATE) AS date_event,
                      date_id
                    FROM (
                      SELECT q01.*, 1.0 AS date_id
                      FROM (
                        SELECT
                          subject_id,
                          cohort_start_date,
                          cohort_end_date,
                          concept_name,
                          drug_exposure_end_date AS date_event
                        FROM tmp_001_og_056_1787233468
                      ) q01
                    ) q01
                  ) q01
                ) q01
              ) q01
              GROUP BY
                subject_id,
                cohort_start_date,
                cohort_end_date,
                concept_name,
                era_id
            ) q01
          ) q01
        ) q01
      ) q01
      GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name
    ) q01
    GROUP BY subject_id, cohort_start_date, cohort_end_date
  ) RHS
    ON (
      og_058_1787233468.subject_id = RHS.subject_id AND
      og_058_1787233468.cohort_start_date = RHS.cohort_start_date AND
      og_058_1787233468.cohort_end_date = RHS.cohort_end_date
    )
) q01;

-- ---- statement 391 ----
CREATE TABLE main.tmp_001_og_060_1787233469 AS SELECT
  subject_id,
  cohort_start_date,
  cohort_end_date,
  drug_exposure_start_date,
  drug_exposure_end_date,
  quantity,
  drug_concept_id,
  concept_name,
  TRY_CAST(DATEDIFF('day', start_contribution, end_contribution) AS INTEGER) + 1 AS exposure_duration
FROM (
  SELECT
    tmp_001_og_056_1787233468.*,
    CASE WHEN (cohort_start_date <= drug_exposure_start_date) THEN drug_exposure_start_date WHEN NOT (cohort_start_date <= drug_exposure_start_date) THEN cohort_start_date END AS start_contribution,
    CASE WHEN (cohort_end_date >= drug_exposure_end_date) THEN drug_exposure_end_date WHEN NOT (cohort_end_date >= drug_exposure_end_date) THEN cohort_end_date END AS end_contribution
  FROM tmp_001_og_056_1787233468
) q01;

-- ---- statement 392 ----
SELECT * FROM tmp_001_og_060_1787233469 WHERE FALSE;

-- ---- statement 393 ----
SELECT *
FROM tmp_001_og_060_1787233469 q01
WHERE (0 = 1);

-- ---- statement 394 ----
SELECT DISTINCT concept_name
FROM tmp_001_og_060_1787233469
GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name;

-- ---- statement 395 ----
SELECT * FROM og_061_1787233469 WHERE FALSE;

-- ---- statement 396 ----
CREATE TEMPORARY TABLE 
og_061_1787233469 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  number_exposures_ingredient_1125315_descendants,
  time_to_exposure_ingredient_1125315_descendants,
  cumulative_quantity_ingredient_1125315_descendants,
  initial_quantity_ingredient_1125315_descendants,
  initial_exposure_duration_ingredient_1125315_descendants,
  number_eras_ingredient_1125315_descendants,
  days_exposed_ingredient_1125315_descendants,
  COALESCE(days_prescribed_ingredient_1125315_descendants, 0) AS days_prescribed_ingredient_1125315_descendants
FROM (
  SELECT og_059_1787233469.*, days_prescribed_ingredient_1125315_descendants
  FROM og_059_1787233469
  LEFT JOIN (
    SELECT
      subject_id,
      cohort_start_date,
      cohort_end_date,
      MAX(CASE WHEN (concept_name = 'ingredient_1125315_descendants') THEN days_prescribed END) AS days_prescribed_ingredient_1125315_descendants
    FROM (
      SELECT
        subject_id,
        cohort_start_date,
        cohort_end_date,
        concept_name,
        TRY_CAST(SUM(exposure_duration) AS INTEGER) AS days_prescribed
      FROM tmp_001_og_060_1787233469
      GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name
    ) q01
    GROUP BY subject_id, cohort_start_date, cohort_end_date
  ) RHS
    ON (
      og_059_1787233469.subject_id = RHS.subject_id AND
      og_059_1787233469.cohort_start_date = RHS.cohort_start_date AND
      og_059_1787233469.cohort_end_date = RHS.cohort_end_date
    )
) q01;

-- ---- statement 397 ----
SELECT * FROM tmp_003_og_064_1787233469 WHERE FALSE;

-- ---- statement 398 ----
CREATE  TABLE tmp_003_og_064_1787233469 AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9 FROM _duckdb_write_view_muvsqovylw;

-- ---- statement 399 ----
SELECT *
FROM tmp_003_og_064_1787233469 q01
WHERE (0 = 1);

-- ---- statement 400 ----
SELECT * FROM og_065_1787233469 WHERE FALSE;

-- ---- statement 401 ----
CREATE TEMPORARY TABLE 
og_065_1787233469 AS
SELECT *
FROM tmp_003_og_064_1787233469;

-- ---- statement 402 ----
DROP TABLE tmp_003_og_064_1787233469;

-- ---- statement 403 ----
CREATE TABLE main.tmp_002_og_063_1787233469 AS SELECT
  drug_concept_id,
  drug_exposure_start_date,
  drug_exposure_end_date,
  quantity,
  CASE
WHEN ((quantity IS NULL)) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (quantity <= 0.0) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (days_exposed <= 0.0) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (denominator_value <= 0.0) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (numerator_value <= 0.0) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (amount_value <= 0.0) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (formula_name = 'concentration formulation') THEN ((numerator_value * quantity) / days_exposed)
WHEN (formula_name = 'fixed amount formulation') THEN ((amount_value * quantity) / days_exposed)
WHEN (formula_name = 'time based with denominator' AND denominator_value > 24.0) THEN ((numerator_value * 24.0) / denominator_value)
WHEN (formula_name = 'time based with denominator' AND denominator_value <= 24.0) THEN numerator_value
WHEN (formula_name = 'time based no denominator') THEN (numerator_value * 24.0)
ELSE TRY_CAST(NULL AS DOUBLE)
END AS daily_dose,
  unit
FROM (
  SELECT
    drug_concept_id,
    drug_exposure_start_date,
    drug_exposure_end_date,
    quantity,
    days_exposed,
    pattern_id,
    CASE WHEN (amount_unit_concept_id = 9655.0) THEN (amount_value / 1000.0) WHEN NOT (amount_unit_concept_id = 9655.0) THEN amount_value END AS amount_value,
    CASE
WHEN (numerator_unit_concept_id = 9655.0) THEN (numerator_value / 1000.0)
WHEN (numerator_unit_concept_id = 9439.0) THEN (numerator_value / 1000000.0)
ELSE numerator_value
END AS numerator_value,
    CASE WHEN (denominator_unit_concept_id = 8519.0) THEN (denominator_value * 1000.0) WHEN NOT (denominator_unit_concept_id = 8519.0) THEN denominator_value END AS denominator_value,
    amount_unit_concept_id,
    numerator_unit_concept_id,
    denominator_unit_concept_id,
    unit,
    formula_name,
    ingredient_concept_id
  FROM (
    SELECT
      LHS.*,
      pattern_id,
      amount_value,
      numerator_value,
      denominator_value,
      amount_unit_concept_id,
      numerator_unit_concept_id,
      denominator_unit_concept_id,
      unit,
      formula_name,
      ingredient_concept_id
    FROM (
      SELECT
        q01.*,
        DATEDIFF('day', drug_exposure_start_date, drug_exposure_end_date) + 1.0 AS days_exposed
      FROM (
        SELECT DISTINCT
          drug_concept_id,
          drug_exposure_start_date,
          drug_exposure_end_date,
          quantity
        FROM tmp_001_og_060_1787233469
      ) q01
    ) LHS
    INNER JOIN (
      SELECT
        drug_concept_id,
        pattern_id,
        amount_value,
        numerator_value,
        denominator_value,
        LHS.amount_unit_concept_id AS amount_unit_concept_id,
        LHS.numerator_unit_concept_id AS numerator_unit_concept_id,
        LHS.denominator_unit_concept_id AS denominator_unit_concept_id,
        unit,
        formula_name,
        ingredient_concept_id
      FROM (
        SELECT
          drug_strength.*,
          CASE WHEN (NOT((amount_value IS NULL))) THEN 1.0 WHEN NOT (NOT((amount_value IS NULL))) THEN 0.0 END AS amount_numeric,
          CASE WHEN (NOT((numerator_value IS NULL))) THEN 1.0 WHEN NOT (NOT((numerator_value IS NULL))) THEN 0.0 END AS numerator_numeric,
          CASE WHEN (NOT((denominator_value IS NULL))) THEN 1.0 WHEN NOT (NOT((denominator_value IS NULL))) THEN 0.0 END AS denominator_numeric
        FROM drug_strength
        WHERE (ingredient_concept_id IN (1125315))
      ) LHS
      LEFT JOIN og_065_1787233469
        ON (
          LHS.amount_numeric IS NOT DISTINCT FROM og_065_1787233469.amount_numeric AND
          LHS.amount_unit_concept_id IS NOT DISTINCT FROM og_065_1787233469.amount_unit_concept_id AND
          LHS.numerator_numeric IS NOT DISTINCT FROM og_065_1787233469.numerator_numeric AND
          LHS.numerator_unit_concept_id IS NOT DISTINCT FROM og_065_1787233469.numerator_unit_concept_id AND
          LHS.denominator_numeric IS NOT DISTINCT FROM og_065_1787233469.denominator_numeric AND
          LHS.denominator_unit_concept_id IS NOT DISTINCT FROM og_065_1787233469.denominator_unit_concept_id
        )
    ) RHS
      ON (LHS.drug_concept_id = RHS.drug_concept_id)
  ) q01
) q01;

-- ---- statement 404 ----
SELECT * FROM tmp_002_og_063_1787233469 WHERE FALSE;

-- ---- statement 405 ----
SELECT *
FROM tmp_002_og_063_1787233469 q01
WHERE (0 = 1);

-- ---- statement 406 ----
CREATE TABLE main.tmp_001_og_062_1787233469 AS SELECT tmp_001_og_060_1787233469.*, daily_dose, unit
FROM tmp_001_og_060_1787233469
LEFT JOIN tmp_002_og_063_1787233469
  ON (
    tmp_001_og_060_1787233469.drug_concept_id = tmp_002_og_063_1787233469.drug_concept_id AND
    tmp_001_og_060_1787233469.drug_exposure_start_date = tmp_002_og_063_1787233469.drug_exposure_start_date AND
    tmp_001_og_060_1787233469.drug_exposure_end_date = tmp_002_og_063_1787233469.drug_exposure_end_date AND
    tmp_001_og_060_1787233469.quantity = tmp_002_og_063_1787233469.quantity
  );

-- ---- statement 407 ----
SELECT * FROM tmp_001_og_062_1787233469 WHERE FALSE;

-- ---- statement 408 ----
SELECT *
FROM tmp_001_og_062_1787233469 q01
WHERE (0 = 1);

-- ---- statement 409 ----
DROP TABLE tmp_002_og_063_1787233469;

-- ---- statement 410 ----
SELECT DISTINCT concept_name, unit
FROM (
  SELECT tmp_001_og_062_1787233469.*
  FROM tmp_001_og_062_1787233469
  WHERE (NOT((daily_dose IS NULL)) AND NOT((unit IS NULL)))
) q01
GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name, unit;

-- ---- statement 411 ----
SELECT * FROM og_066_1787233469 WHERE FALSE;

-- ---- statement 412 ----
CREATE TEMPORARY TABLE 
og_066_1787233469 AS
SELECT og_061_1787233469.*
FROM og_061_1787233469
LEFT JOIN (
  SELECT subject_id, cohort_start_date, cohort_end_date
  FROM (
    SELECT
      subject_id,
      cohort_start_date,
      cohort_end_date,
      concept_name,
      unit,
      SUM(daily_dose * exposure_duration) AS cumulative_dose
    FROM (
      SELECT tmp_001_og_062_1787233469.*
      FROM tmp_001_og_062_1787233469
      WHERE (NOT((daily_dose IS NULL)) AND NOT((unit IS NULL)))
    ) q01
    GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name, unit
  ) q01
  GROUP BY subject_id, cohort_start_date, cohort_end_date
) RHS
  ON (
    og_061_1787233469.subject_id = RHS.subject_id AND
    og_061_1787233469.cohort_start_date = RHS.cohort_start_date AND
    og_061_1787233469.cohort_end_date = RHS.cohort_end_date
  );

-- ---- statement 413 ----
SELECT DISTINCT concept_name, unit
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    cohort_end_date,
    drug_exposure_start_date,
    drug_exposure_end_date,
    quantity,
    drug_concept_id,
    concept_name,
    exposure_duration,
    daily_dose,
    unit
  FROM (
    SELECT
      tmp_001_og_062_1787233469.*,
      MIN(drug_exposure_start_date) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name) AS col01
    FROM tmp_001_og_062_1787233469
    WHERE (NOT((daily_dose IS NULL)) AND NOT((unit IS NULL)))
  ) q01
  WHERE (drug_exposure_start_date = col01 OR drug_exposure_start_date <= cohort_start_date)
) q01
GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name, unit;

-- ---- statement 414 ----
SELECT * FROM og_067_1787233470 WHERE FALSE;

-- ---- statement 415 ----
CREATE TEMPORARY TABLE 
og_067_1787233470 AS
SELECT og_066_1787233469.*
FROM og_066_1787233469
LEFT JOIN (
  SELECT subject_id, cohort_start_date, cohort_end_date
  FROM (
    SELECT
      subject_id,
      cohort_start_date,
      cohort_end_date,
      concept_name,
      unit,
      SUM(daily_dose) AS initial_daily_dose
    FROM (
      SELECT
        subject_id,
        cohort_start_date,
        cohort_end_date,
        drug_exposure_start_date,
        drug_exposure_end_date,
        quantity,
        drug_concept_id,
        concept_name,
        exposure_duration,
        daily_dose,
        unit
      FROM (
        SELECT
          tmp_001_og_062_1787233469.*,
          MIN(drug_exposure_start_date) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name) AS col01
        FROM tmp_001_og_062_1787233469
        WHERE (NOT((daily_dose IS NULL)) AND NOT((unit IS NULL)))
      ) q01
      WHERE (drug_exposure_start_date = col01 OR drug_exposure_start_date <= cohort_start_date)
    ) q01
    GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name, unit
  ) q01
  GROUP BY subject_id, cohort_start_date, cohort_end_date
) RHS
  ON (
    og_066_1787233469.subject_id = RHS.subject_id AND
    og_066_1787233469.cohort_start_date = RHS.cohort_start_date AND
    og_066_1787233469.cohort_end_date = RHS.cohort_end_date
  );

-- ---- statement 416 ----
DROP TABLE tmp_001_og_062_1787233469;

-- ---- statement 417 ----
DROP TABLE tmp_001_og_053_1787233468;

-- ---- statement 418 ----
DROP TABLE tmp_001_og_054_1787233468;

-- ---- statement 419 ----
DROP TABLE tmp_001_og_056_1787233468;

-- ---- statement 420 ----
DROP TABLE tmp_001_og_060_1787233469;

-- ---- statement 421 ----
SELECT og_067_1787233470.*
FROM og_067_1787233470
LIMIT 10;

-- ---- statement 422 ----
SELECT cohort_definition_id
FROM study_cohorts
LIMIT 1;

-- ---- statement 423 ----
SELECT * FROM tmp_005_og_069_1787233470 WHERE FALSE;

-- ---- statement 424 ----
CREATE  TABLE tmp_005_og_069_1787233470 AS SELECT #1,#2 FROM _duckdb_write_view_tvpqxcgwoo;

-- ---- statement 425 ----
SELECT *
FROM tmp_005_og_069_1787233470 q01
WHERE (0 = 1);

-- ---- statement 426 ----
CREATE TABLE main.tmp_005_og_070_1787233470 AS SELECT
  LHS.*,
  observation_period_start_date AS id_dig,
  observation_period_end_date AS id_wog
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM ing_cohort
) LHS
INNER JOIN observation_period
  ON (LHS.subject_id = observation_period.person_id);

-- ---- statement 427 ----
SELECT * FROM tmp_005_og_070_1787233470 WHERE FALSE;

-- ---- statement 428 ----
SELECT *
FROM tmp_005_og_070_1787233470 q01
WHERE (0 = 1);

-- ---- statement 429 ----
CREATE TABLE main.tmp_005_og_071_1787233470 AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_dig) AS INTEGER) AS id_dig,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_wog) AS INTEGER) AS id_wog
FROM tmp_005_og_070_1787233470
WHERE (cohort_start_date >= id_dig AND cohort_start_date <= id_wog);

-- ---- statement 430 ----
SELECT * FROM tmp_005_og_071_1787233470 WHERE FALSE;

-- ---- statement 431 ----
SELECT *
FROM tmp_005_og_071_1787233470 q01
WHERE (0 = 1);

-- ---- statement 432 ----
CREATE TABLE main.tmp_005_og_072_1787233470 AS SELECT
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
        FROM (
          SELECT DISTINCT subject_id, cohort_start_date
          FROM ing_cohort
        ) q01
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
      INNER JOIN tmp_005_og_069_1787233470
        ON (study_cohorts.cohort_definition_id = tmp_005_og_069_1787233470.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 433 ----
SELECT * FROM tmp_005_og_072_1787233470 WHERE FALSE;

-- ---- statement 434 ----
SELECT *
FROM tmp_005_og_072_1787233470 q01
WHERE (0 = 1);

-- ---- statement 435 ----
CREATE TABLE main.tmp_005_og_073_1787233470 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_005_og_072_1787233470
WHERE ("end" >= -30.0 AND "start" <= 0.0);

-- ---- statement 436 ----
SELECT * FROM tmp_005_og_073_1787233470 WHERE FALSE;

-- ---- statement 437 ----
SELECT *
FROM tmp_005_og_073_1787233470 q01
WHERE (0 = 1);

-- ---- statement 438 ----
CREATE TABLE main.tmp_005_og_074_1787233470 AS SELECT q01.*, 'win1' AS window_name
FROM (
  SELECT q01.*, 1.0 AS flag
  FROM (
    SELECT DISTINCT subject_id, index_date, id_name
    FROM tmp_005_og_073_1787233470
  ) q01
) q01;

-- ---- statement 439 ----
SELECT * FROM tmp_005_og_074_1787233470 WHERE FALSE;

-- ---- statement 440 ----
SELECT *
FROM tmp_005_og_074_1787233470 q01
WHERE (0 = 1);

-- ---- statement 441 ----
SELECT DISTINCT id_name, window_name
FROM tmp_005_og_074_1787233470;

-- ---- statement 442 ----
CREATE TABLE main.tmp_005_og_075_1787233470 AS SELECT
  subject_id,
  index_date AS cohort_start_date,
  MAX(CASE WHEN (id_name = 'amoxicillin' AND window_name = 'win1') THEN flag WHEN NOT (id_name = 'amoxicillin' AND window_name = 'win1') THEN 0.0 END) AS x_win1_amoxicillin,
  MAX(CASE WHEN (id_name = 'gibleed' AND window_name = 'win1') THEN flag WHEN NOT (id_name = 'gibleed' AND window_name = 'win1') THEN 0.0 END) AS x_win1_gibleed,
  MAX(CASE WHEN (id_name = 'sinusitis' AND window_name = 'win1') THEN flag WHEN NOT (id_name = 'sinusitis' AND window_name = 'win1') THEN 0.0 END) AS x_win1_sinusitis,
  MAX(CASE WHEN (id_name = 'acetaminophen' AND window_name = 'win1') THEN flag WHEN NOT (id_name = 'acetaminophen' AND window_name = 'win1') THEN 0.0 END) AS x_win1_acetaminophen
FROM tmp_005_og_074_1787233470
GROUP BY subject_id, index_date;

-- ---- statement 443 ----
SELECT * FROM tmp_005_og_075_1787233470 WHERE FALSE;

-- ---- statement 444 ----
SELECT *
FROM tmp_005_og_075_1787233470 q01
WHERE (0 = 1);

-- ---- statement 445 ----
CREATE TABLE main.tmp_005_og_076_1787233470 AS SELECT
  LHS.*,
  x_win1_amoxicillin,
  x_win1_gibleed,
  x_win1_sinusitis,
  x_win1_acetaminophen
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM ing_cohort
) LHS
LEFT JOIN tmp_005_og_075_1787233470
  ON (
    LHS.subject_id = tmp_005_og_075_1787233470.subject_id AND
    LHS.cohort_start_date = tmp_005_og_075_1787233470.cohort_start_date
  );

-- ---- statement 446 ----
SELECT * FROM tmp_005_og_076_1787233470 WHERE FALSE;

-- ---- statement 447 ----
SELECT *
FROM tmp_005_og_076_1787233470 q01
WHERE (0 = 1);

-- ---- statement 448 ----
CREATE TABLE main.tmp_005_og_077_1787233470 AS SELECT
  subject_id,
  cohort_start_date,
  CASE WHEN ((x_win1_amoxicillin IS NULL)) THEN 0.0 WHEN NOT ((x_win1_amoxicillin IS NULL)) THEN x_win1_amoxicillin END AS x_win1_amoxicillin,
  CASE WHEN ((x_win1_gibleed IS NULL)) THEN 0.0 WHEN NOT ((x_win1_gibleed IS NULL)) THEN x_win1_gibleed END AS x_win1_gibleed,
  CASE WHEN ((x_win1_sinusitis IS NULL)) THEN 0.0 WHEN NOT ((x_win1_sinusitis IS NULL)) THEN x_win1_sinusitis END AS x_win1_sinusitis,
  CASE WHEN ((x_win1_acetaminophen IS NULL)) THEN 0.0 WHEN NOT ((x_win1_acetaminophen IS NULL)) THEN x_win1_acetaminophen END AS x_win1_acetaminophen
FROM tmp_005_og_076_1787233470;

-- ---- statement 449 ----
SELECT * FROM tmp_005_og_077_1787233470 WHERE FALSE;

-- ---- statement 450 ----
SELECT *
FROM tmp_005_og_077_1787233470 q01
WHERE (0 = 1);

-- ---- statement 451 ----
CREATE TABLE main.tmp_004_og_068_1787233470 AS SELECT
  subject_id,
  cohort_start_date,
  CASE WHEN (id_dig <= 0.0 AND id_wog >= -30.0) THEN x_win1_amoxicillin WHEN NOT (id_dig <= 0.0 AND id_wog >= -30.0) THEN NULL END AS x_win1_amoxicillin,
  CASE WHEN (id_dig <= 0.0 AND id_wog >= -30.0) THEN x_win1_gibleed WHEN NOT (id_dig <= 0.0 AND id_wog >= -30.0) THEN NULL END AS x_win1_gibleed,
  CASE WHEN (id_dig <= 0.0 AND id_wog >= -30.0) THEN x_win1_sinusitis WHEN NOT (id_dig <= 0.0 AND id_wog >= -30.0) THEN NULL END AS x_win1_sinusitis,
  CASE WHEN (id_dig <= 0.0 AND id_wog >= -30.0) THEN x_win1_acetaminophen WHEN NOT (id_dig <= 0.0 AND id_wog >= -30.0) THEN NULL END AS x_win1_acetaminophen
FROM (
  SELECT tmp_005_og_077_1787233470.*, id_dig, id_wog
  FROM tmp_005_og_077_1787233470
  LEFT JOIN tmp_005_og_071_1787233470
    ON (
      tmp_005_og_077_1787233470.subject_id = tmp_005_og_071_1787233470.subject_id AND
      tmp_005_og_077_1787233470.cohort_start_date = tmp_005_og_071_1787233470.cohort_start_date
    )
) q01;

-- ---- statement 452 ----
SELECT * FROM tmp_004_og_068_1787233470 WHERE FALSE;

-- ---- statement 453 ----
SELECT *
FROM tmp_004_og_068_1787233470 q01
WHERE (0 = 1);

-- ---- statement 454 ----
DROP TABLE tmp_005_og_069_1787233470;

-- ---- statement 455 ----
DROP TABLE tmp_005_og_070_1787233470;

-- ---- statement 456 ----
DROP TABLE tmp_005_og_071_1787233470;

-- ---- statement 457 ----
DROP TABLE tmp_005_og_072_1787233470;

-- ---- statement 458 ----
DROP TABLE tmp_005_og_073_1787233470;

-- ---- statement 459 ----
DROP TABLE tmp_005_og_074_1787233470;

-- ---- statement 460 ----
DROP TABLE tmp_005_og_075_1787233470;

-- ---- statement 461 ----
DROP TABLE tmp_005_og_076_1787233470;

-- ---- statement 462 ----
DROP TABLE tmp_005_og_077_1787233470;

-- ---- statement 463 ----
SELECT DISTINCT
  x_win1_acetaminophen,
  x_win1_amoxicillin,
  x_win1_gibleed,
  x_win1_sinusitis
FROM tmp_004_og_068_1787233470;

-- ---- statement 464 ----
SELECT * FROM tmp_006_og_078_1787233470 WHERE FALSE;

-- ---- statement 465 ----
CREATE  TABLE tmp_006_og_078_1787233470 AS SELECT #1,#2,#3,#4,#5 FROM _duckdb_write_view_zbddaiurva;

-- ---- statement 466 ----
SELECT *
FROM tmp_006_og_078_1787233470 q01
WHERE (0 = 1);

-- ---- statement 467 ----
CREATE TABLE main.tmp_004_og_079_1787233470 AS SELECT
  subject_id,
  cohort_start_date,
  COALESCE(indication_m30_to_0, 'not in observation') AS indication_m30_to_0
FROM (
  SELECT subject_id, cohort_start_date, indication_m30_to_0
  FROM tmp_004_og_068_1787233470
  LEFT JOIN tmp_006_og_078_1787233470
    ON (
      tmp_004_og_068_1787233470.x_win1_acetaminophen = tmp_006_og_078_1787233470.x_win1_acetaminophen AND
      tmp_004_og_068_1787233470.x_win1_amoxicillin = tmp_006_og_078_1787233470.x_win1_amoxicillin AND
      tmp_004_og_068_1787233470.x_win1_gibleed = tmp_006_og_078_1787233470.x_win1_gibleed AND
      tmp_004_og_068_1787233470.x_win1_sinusitis = tmp_006_og_078_1787233470.x_win1_sinusitis
    )
) q01;

-- ---- statement 468 ----
SELECT * FROM tmp_004_og_079_1787233470 WHERE FALSE;

-- ---- statement 469 ----
SELECT *
FROM tmp_004_og_079_1787233470 q01
WHERE (0 = 1);

-- ---- statement 470 ----
DROP TABLE tmp_006_og_078_1787233470;

-- ---- statement 471 ----
SELECT * FROM og_080_1787233470 WHERE FALSE;

-- ---- statement 472 ----
CREATE TEMPORARY TABLE 
og_080_1787233470 AS
SELECT ing_cohort.*, indication_m30_to_0
FROM ing_cohort
LEFT JOIN tmp_004_og_079_1787233470
  ON (
    ing_cohort.subject_id = tmp_004_og_079_1787233470.subject_id AND
    ing_cohort.cohort_start_date = tmp_004_og_079_1787233470.cohort_start_date
  );

-- ---- statement 473 ----
DROP TABLE tmp_004_og_068_1787233470;

-- ---- statement 474 ----
DROP TABLE tmp_004_og_079_1787233470;

-- ---- statement 475 ----
SELECT og_080_1787233470.*
FROM og_080_1787233470
LIMIT 10;

-- ---- statement 476 ----
SELECT cohort_definition_id
FROM ing_cohort
LIMIT 1;

-- ---- statement 477 ----
SELECT * FROM tmp_009_og_083_1787233470 WHERE FALSE;

-- ---- statement 478 ----
CREATE  TABLE tmp_009_og_083_1787233470 AS SELECT #1,#2 FROM _duckdb_write_view_fdpilwhoqa;

-- ---- statement 479 ----
SELECT *
FROM tmp_009_og_083_1787233470 q01
WHERE (0 = 1);

-- ---- statement 480 ----
CREATE TABLE main.tmp_009_og_084_1787233470 AS SELECT
  LHS.*,
  observation_period_start_date AS id_qbs,
  observation_period_end_date AS id_hcd
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM study_cohorts
  WHERE (cohort_definition_id IN (1, 2, 3, 4))
) LHS
INNER JOIN observation_period
  ON (LHS.subject_id = observation_period.person_id);

-- ---- statement 481 ----
SELECT * FROM tmp_009_og_084_1787233470 WHERE FALSE;

-- ---- statement 482 ----
SELECT *
FROM tmp_009_og_084_1787233470 q01
WHERE (0 = 1);

-- ---- statement 483 ----
CREATE TABLE main.tmp_009_og_085_1787233470 AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_qbs) AS INTEGER) AS id_qbs,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_hcd) AS INTEGER) AS id_hcd
FROM tmp_009_og_084_1787233470
WHERE (cohort_start_date >= id_qbs AND cohort_start_date <= id_hcd);

-- ---- statement 484 ----
SELECT * FROM tmp_009_og_085_1787233470 WHERE FALSE;

-- ---- statement 485 ----
SELECT *
FROM tmp_009_og_085_1787233470 q01
WHERE (0 = 1);

-- ---- statement 486 ----
CREATE TABLE main.tmp_009_og_086_1787233470 AS SELECT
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
        FROM (
          SELECT DISTINCT subject_id, cohort_start_date
          FROM study_cohorts
          WHERE (cohort_definition_id IN (1, 2, 3, 4))
        ) q01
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
      FROM ing_cohort
      INNER JOIN tmp_009_og_083_1787233470
        ON (ing_cohort.cohort_definition_id = tmp_009_og_083_1787233470.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 487 ----
SELECT * FROM tmp_009_og_086_1787233470 WHERE FALSE;

-- ---- statement 488 ----
SELECT *
FROM tmp_009_og_086_1787233470 q01
WHERE (0 = 1);

-- ---- statement 489 ----
CREATE TABLE main.tmp_009_og_087_1787233470 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_009_og_086_1787233470
WHERE ("end" >= 0.0 AND "start" <= 90.0);

-- ---- statement 490 ----
SELECT * FROM tmp_009_og_087_1787233470 WHERE FALSE;

-- ---- statement 491 ----
SELECT *
FROM tmp_009_og_087_1787233470 q01
WHERE (0 = 1);

-- ---- statement 492 ----
CREATE TABLE main.tmp_009_og_088_1787233470 AS SELECT q01.*, 'win1' AS window_name
FROM (
  SELECT q01.*, 1.0 AS flag
  FROM (
    SELECT DISTINCT subject_id, index_date, id_name
    FROM tmp_009_og_087_1787233470
  ) q01
) q01;

-- ---- statement 493 ----
SELECT * FROM tmp_009_og_088_1787233470 WHERE FALSE;

-- ---- statement 494 ----
SELECT *
FROM tmp_009_og_088_1787233470 q01
WHERE (0 = 1);

-- ---- statement 495 ----
SELECT DISTINCT id_name, window_name
FROM tmp_009_og_088_1787233470;

-- ---- statement 496 ----
CREATE TABLE main.tmp_009_og_089_1787233471 AS SELECT
  subject_id,
  index_date AS cohort_start_date,
  MAX(CASE WHEN (id_name = 'acetaminophen' AND window_name = 'win1') THEN flag WHEN NOT (id_name = 'acetaminophen' AND window_name = 'win1') THEN 0.0 END) AS x_win1_acetaminophen
FROM tmp_009_og_088_1787233470
GROUP BY subject_id, index_date;

-- ---- statement 497 ----
SELECT * FROM tmp_009_og_089_1787233471 WHERE FALSE;

-- ---- statement 498 ----
SELECT *
FROM tmp_009_og_089_1787233471 q01
WHERE (0 = 1);

-- ---- statement 499 ----
CREATE TABLE main.tmp_009_og_090_1787233471 AS SELECT LHS.*, x_win1_acetaminophen
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM study_cohorts
  WHERE (cohort_definition_id IN (1, 2, 3, 4))
) LHS
LEFT JOIN tmp_009_og_089_1787233471
  ON (
    LHS.subject_id = tmp_009_og_089_1787233471.subject_id AND
    LHS.cohort_start_date = tmp_009_og_089_1787233471.cohort_start_date
  );

-- ---- statement 500 ----
SELECT * FROM tmp_009_og_090_1787233471 WHERE FALSE;

-- ---- statement 501 ----
SELECT *
FROM tmp_009_og_090_1787233471 q01
WHERE (0 = 1);

-- ---- statement 502 ----
CREATE TABLE main.tmp_009_og_091_1787233471 AS SELECT
  subject_id,
  cohort_start_date,
  CASE WHEN ((x_win1_acetaminophen IS NULL)) THEN 0.0 WHEN NOT ((x_win1_acetaminophen IS NULL)) THEN x_win1_acetaminophen END AS x_win1_acetaminophen
FROM tmp_009_og_090_1787233471;

-- ---- statement 503 ----
SELECT * FROM tmp_009_og_091_1787233471 WHERE FALSE;

-- ---- statement 504 ----
SELECT *
FROM tmp_009_og_091_1787233471 q01
WHERE (0 = 1);

-- ---- statement 505 ----
CREATE TABLE main.tmp_008_og_082_1787233470 AS SELECT
  subject_id,
  cohort_start_date,
  CASE WHEN (id_qbs <= 90.0 AND id_hcd >= 0.0) THEN x_win1_acetaminophen WHEN NOT (id_qbs <= 90.0 AND id_hcd >= 0.0) THEN NULL END AS x_win1_acetaminophen
FROM (
  SELECT tmp_009_og_091_1787233471.*, id_qbs, id_hcd
  FROM tmp_009_og_091_1787233471
  LEFT JOIN tmp_009_og_085_1787233470
    ON (
      tmp_009_og_091_1787233471.subject_id = tmp_009_og_085_1787233470.subject_id AND
      tmp_009_og_091_1787233471.cohort_start_date = tmp_009_og_085_1787233470.cohort_start_date
    )
) q01;

-- ---- statement 506 ----
SELECT * FROM tmp_008_og_082_1787233470 WHERE FALSE;

-- ---- statement 507 ----
SELECT *
FROM tmp_008_og_082_1787233470 q01
WHERE (0 = 1);

-- ---- statement 508 ----
DROP TABLE tmp_009_og_083_1787233470;

-- ---- statement 509 ----
DROP TABLE tmp_009_og_084_1787233470;

-- ---- statement 510 ----
DROP TABLE tmp_009_og_085_1787233470;

-- ---- statement 511 ----
DROP TABLE tmp_009_og_086_1787233470;

-- ---- statement 512 ----
DROP TABLE tmp_009_og_087_1787233470;

-- ---- statement 513 ----
DROP TABLE tmp_009_og_088_1787233470;

-- ---- statement 514 ----
DROP TABLE tmp_009_og_089_1787233471;

-- ---- statement 515 ----
DROP TABLE tmp_009_og_090_1787233471;

-- ---- statement 516 ----
DROP TABLE tmp_009_og_091_1787233471;

-- ---- statement 517 ----
SELECT DISTINCT x_win1_acetaminophen
FROM tmp_008_og_082_1787233470;

-- ---- statement 518 ----
SELECT * FROM tmp_010_og_092_1787233471 WHERE FALSE;

-- ---- statement 519 ----
CREATE  TABLE tmp_010_og_092_1787233471 AS SELECT #1,#2 FROM _duckdb_write_view_icnnnwkbid;

-- ---- statement 520 ----
SELECT *
FROM tmp_010_og_092_1787233471 q01
WHERE (0 = 1);

-- ---- statement 521 ----
CREATE TABLE main.tmp_008_og_093_1787233471 AS SELECT
  subject_id,
  cohort_start_date,
  COALESCE(xyz_win1, 'not in observation') AS xyz_win1
FROM (
  SELECT subject_id, cohort_start_date, xyz_win1
  FROM tmp_008_og_082_1787233470
  LEFT JOIN tmp_010_og_092_1787233471
    ON (tmp_008_og_082_1787233470.x_win1_acetaminophen = tmp_010_og_092_1787233471.x_win1_acetaminophen)
) q01;

-- ---- statement 522 ----
SELECT * FROM tmp_008_og_093_1787233471 WHERE FALSE;

-- ---- statement 523 ----
SELECT *
FROM tmp_008_og_093_1787233471 q01
WHERE (0 = 1);

-- ---- statement 524 ----
DROP TABLE tmp_010_og_092_1787233471;

-- ---- statement 525 ----
CREATE TABLE main.tmp_007_og_081_1787233470 AS SELECT LHS.*, xyz_win1
FROM (
  SELECT study_cohorts.*
  FROM study_cohorts
  WHERE (cohort_definition_id IN (1, 2, 3, 4))
) LHS
LEFT JOIN tmp_008_og_093_1787233471
  ON (
    LHS.subject_id = tmp_008_og_093_1787233471.subject_id AND
    LHS.cohort_start_date = tmp_008_og_093_1787233471.cohort_start_date
  );

-- ---- statement 526 ----
SELECT * FROM tmp_007_og_081_1787233470 WHERE FALSE;

-- ---- statement 527 ----
SELECT *
FROM tmp_007_og_081_1787233470 q01
WHERE (0 = 1);

-- ---- statement 528 ----
DROP TABLE tmp_008_og_082_1787233470;

-- ---- statement 529 ----
DROP TABLE tmp_008_og_093_1787233471;

-- ---- statement 530 ----
SELECT COUNT(*) AS n
FROM (
  SELECT tmp_007_og_081_1787233470.*
  FROM tmp_007_og_081_1787233470
  LIMIT 1
) q01;

-- ---- statement 531 ----
SELECT cohort_definition_id
FROM tmp_007_og_081_1787233470
LIMIT 1;

-- ---- statement 532 ----
SELECT subject_id
FROM tmp_007_og_081_1787233470
LIMIT 1;

-- ---- statement 533 ----
SELECT cohort_start_date
FROM tmp_007_og_081_1787233470
LIMIT 1;

-- ---- statement 534 ----
SELECT cohort_end_date
FROM tmp_007_og_081_1787233470
LIMIT 1;

-- ---- statement 535 ----
SELECT xyz_win1
FROM tmp_007_og_081_1787233470
LIMIT 1;

-- ---- statement 536 ----
SELECT * FROM og_094_1787233471 WHERE FALSE;

-- ---- statement 537 ----
CREATE TEMPORARY TABLE 
og_094_1787233471 AS
SELECT q01.*, ROW_NUMBER() OVER (ORDER BY cohort_definition_id) AS strata_id
FROM (
  SELECT DISTINCT cohort_definition_id
  FROM tmp_007_og_081_1787233470
) q01;

-- ---- statement 538 ----
SELECT *
FROM og_094_1787233471;

-- ---- statement 539 ----
SELECT strata_id, SUM(id_sdn) AS denominator
FROM (
  SELECT q01.*, 1.0 AS id_sdn
  FROM (
    SELECT strata_id, subject_id, xyz_win1
    FROM tmp_007_og_081_1787233470
    INNER JOIN og_094_1787233471
      ON (tmp_007_og_081_1787233470.cohort_definition_id = og_094_1787233471.cohort_definition_id)
  ) q01
) q01
GROUP BY strata_id;

-- ---- statement 540 ----
SELECT strata_id, xyz_win1, SUM(id_sdn) AS count
FROM (
  SELECT q01.*, 1.0 AS id_sdn
  FROM (
    SELECT strata_id, subject_id, xyz_win1
    FROM tmp_007_og_081_1787233470
    INNER JOIN og_094_1787233471
      ON (tmp_007_og_081_1787233470.cohort_definition_id = og_094_1787233471.cohort_definition_id)
  ) q01
) q01
GROUP BY strata_id, xyz_win1;

-- ---- statement 541 ----
DROP TABLE tmp_007_og_081_1787233470;

-- ---- statement 542 ----
SELECT * FROM tmp_013_og_097_1787233471 WHERE FALSE;

-- ---- statement 543 ----
CREATE  TABLE tmp_013_og_097_1787233471 AS SELECT #1,#2 FROM _duckdb_write_view_fddtnarits;

-- ---- statement 544 ----
SELECT *
FROM tmp_013_og_097_1787233471 q01
WHERE (0 = 1);

-- ---- statement 545 ----
CREATE TABLE main.tmp_013_og_098_1787233471 AS SELECT
  LHS.*,
  observation_period_start_date AS id_gzh,
  observation_period_end_date AS id_iak
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM ing_cohort
  WHERE (cohort_definition_id IN (1))
) LHS
INNER JOIN observation_period
  ON (LHS.subject_id = observation_period.person_id);

-- ---- statement 546 ----
SELECT * FROM tmp_013_og_098_1787233471 WHERE FALSE;

-- ---- statement 547 ----
SELECT *
FROM tmp_013_og_098_1787233471 q01
WHERE (0 = 1);

-- ---- statement 548 ----
CREATE TABLE main.tmp_013_og_099_1787233471 AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_gzh) AS INTEGER) AS id_gzh,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_iak) AS INTEGER) AS id_iak
FROM tmp_013_og_098_1787233471
WHERE (cohort_start_date >= id_gzh AND cohort_start_date <= id_iak);

-- ---- statement 549 ----
SELECT * FROM tmp_013_og_099_1787233471 WHERE FALSE;

-- ---- statement 550 ----
SELECT *
FROM tmp_013_og_099_1787233471 q01
WHERE (0 = 1);

-- ---- statement 551 ----
CREATE TABLE main.tmp_013_og_100_1787233471 AS SELECT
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
        FROM (
          SELECT DISTINCT subject_id, cohort_start_date
          FROM ing_cohort
          WHERE (cohort_definition_id IN (1))
        ) q01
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
      INNER JOIN tmp_013_og_097_1787233471
        ON (study_cohorts.cohort_definition_id = tmp_013_og_097_1787233471.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 552 ----
SELECT * FROM tmp_013_og_100_1787233471 WHERE FALSE;

-- ---- statement 553 ----
SELECT *
FROM tmp_013_og_100_1787233471 q01
WHERE (0 = 1);

-- ---- statement 554 ----
CREATE TABLE main.tmp_013_og_101_1787233471 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_013_og_100_1787233471
WHERE ("end" >= -30.0 AND "start" <= 0.0);

-- ---- statement 555 ----
SELECT * FROM tmp_013_og_101_1787233471 WHERE FALSE;

-- ---- statement 556 ----
SELECT *
FROM tmp_013_og_101_1787233471 q01
WHERE (0 = 1);

-- ---- statement 557 ----
CREATE TABLE main.tmp_013_og_102_1787233471 AS SELECT q01.*, 'win1' AS window_name
FROM (
  SELECT q01.*, 1.0 AS flag
  FROM (
    SELECT DISTINCT subject_id, index_date, id_name
    FROM tmp_013_og_101_1787233471
  ) q01
) q01;

-- ---- statement 558 ----
SELECT * FROM tmp_013_og_102_1787233471 WHERE FALSE;

-- ---- statement 559 ----
SELECT *
FROM tmp_013_og_102_1787233471 q01
WHERE (0 = 1);

-- ---- statement 560 ----
SELECT DISTINCT id_name, window_name
FROM tmp_013_og_102_1787233471;

-- ---- statement 561 ----
CREATE TABLE main.tmp_013_og_103_1787233471 AS SELECT
  subject_id,
  index_date AS cohort_start_date,
  MAX(CASE WHEN (id_name = 'sinusitis' AND window_name = 'win1') THEN flag WHEN NOT (id_name = 'sinusitis' AND window_name = 'win1') THEN 0.0 END) AS x_win1_sinusitis,
  MAX(CASE WHEN (id_name = 'amoxicillin' AND window_name = 'win1') THEN flag WHEN NOT (id_name = 'amoxicillin' AND window_name = 'win1') THEN 0.0 END) AS x_win1_amoxicillin,
  MAX(CASE WHEN (id_name = 'acetaminophen' AND window_name = 'win1') THEN flag WHEN NOT (id_name = 'acetaminophen' AND window_name = 'win1') THEN 0.0 END) AS x_win1_acetaminophen,
  MAX(CASE WHEN (id_name = 'gibleed' AND window_name = 'win1') THEN flag WHEN NOT (id_name = 'gibleed' AND window_name = 'win1') THEN 0.0 END) AS x_win1_gibleed
FROM tmp_013_og_102_1787233471
GROUP BY subject_id, index_date;

-- ---- statement 562 ----
SELECT * FROM tmp_013_og_103_1787233471 WHERE FALSE;

-- ---- statement 563 ----
SELECT *
FROM tmp_013_og_103_1787233471 q01
WHERE (0 = 1);

-- ---- statement 564 ----
CREATE TABLE main.tmp_013_og_104_1787233471 AS SELECT
  LHS.*,
  x_win1_sinusitis,
  x_win1_amoxicillin,
  x_win1_acetaminophen,
  x_win1_gibleed
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM ing_cohort
  WHERE (cohort_definition_id IN (1))
) LHS
LEFT JOIN tmp_013_og_103_1787233471
  ON (
    LHS.subject_id = tmp_013_og_103_1787233471.subject_id AND
    LHS.cohort_start_date = tmp_013_og_103_1787233471.cohort_start_date
  );

-- ---- statement 565 ----
SELECT * FROM tmp_013_og_104_1787233471 WHERE FALSE;

-- ---- statement 566 ----
SELECT *
FROM tmp_013_og_104_1787233471 q01
WHERE (0 = 1);

-- ---- statement 567 ----
CREATE TABLE main.tmp_013_og_105_1787233471 AS SELECT
  subject_id,
  cohort_start_date,
  CASE WHEN ((x_win1_sinusitis IS NULL)) THEN 0.0 WHEN NOT ((x_win1_sinusitis IS NULL)) THEN x_win1_sinusitis END AS x_win1_sinusitis,
  CASE WHEN ((x_win1_amoxicillin IS NULL)) THEN 0.0 WHEN NOT ((x_win1_amoxicillin IS NULL)) THEN x_win1_amoxicillin END AS x_win1_amoxicillin,
  CASE WHEN ((x_win1_acetaminophen IS NULL)) THEN 0.0 WHEN NOT ((x_win1_acetaminophen IS NULL)) THEN x_win1_acetaminophen END AS x_win1_acetaminophen,
  CASE WHEN ((x_win1_gibleed IS NULL)) THEN 0.0 WHEN NOT ((x_win1_gibleed IS NULL)) THEN x_win1_gibleed END AS x_win1_gibleed
FROM tmp_013_og_104_1787233471;

-- ---- statement 568 ----
SELECT * FROM tmp_013_og_105_1787233471 WHERE FALSE;

-- ---- statement 569 ----
SELECT *
FROM tmp_013_og_105_1787233471 q01
WHERE (0 = 1);

-- ---- statement 570 ----
CREATE TABLE main.tmp_012_og_096_1787233471 AS SELECT
  subject_id,
  cohort_start_date,
  CASE WHEN (id_gzh <= 0.0 AND id_iak >= -30.0) THEN x_win1_sinusitis WHEN NOT (id_gzh <= 0.0 AND id_iak >= -30.0) THEN NULL END AS x_win1_sinusitis,
  CASE WHEN (id_gzh <= 0.0 AND id_iak >= -30.0) THEN x_win1_amoxicillin WHEN NOT (id_gzh <= 0.0 AND id_iak >= -30.0) THEN NULL END AS x_win1_amoxicillin,
  CASE WHEN (id_gzh <= 0.0 AND id_iak >= -30.0) THEN x_win1_acetaminophen WHEN NOT (id_gzh <= 0.0 AND id_iak >= -30.0) THEN NULL END AS x_win1_acetaminophen,
  CASE WHEN (id_gzh <= 0.0 AND id_iak >= -30.0) THEN x_win1_gibleed WHEN NOT (id_gzh <= 0.0 AND id_iak >= -30.0) THEN NULL END AS x_win1_gibleed
FROM (
  SELECT tmp_013_og_105_1787233471.*, id_gzh, id_iak
  FROM tmp_013_og_105_1787233471
  LEFT JOIN tmp_013_og_099_1787233471
    ON (
      tmp_013_og_105_1787233471.subject_id = tmp_013_og_099_1787233471.subject_id AND
      tmp_013_og_105_1787233471.cohort_start_date = tmp_013_og_099_1787233471.cohort_start_date
    )
) q01;

-- ---- statement 571 ----
SELECT * FROM tmp_012_og_096_1787233471 WHERE FALSE;

-- ---- statement 572 ----
SELECT *
FROM tmp_012_og_096_1787233471 q01
WHERE (0 = 1);

-- ---- statement 573 ----
DROP TABLE tmp_013_og_097_1787233471;

-- ---- statement 574 ----
DROP TABLE tmp_013_og_098_1787233471;

-- ---- statement 575 ----
DROP TABLE tmp_013_og_099_1787233471;

-- ---- statement 576 ----
DROP TABLE tmp_013_og_100_1787233471;

-- ---- statement 577 ----
DROP TABLE tmp_013_og_101_1787233471;

-- ---- statement 578 ----
DROP TABLE tmp_013_og_102_1787233471;

-- ---- statement 579 ----
DROP TABLE tmp_013_og_103_1787233471;

-- ---- statement 580 ----
DROP TABLE tmp_013_og_104_1787233471;

-- ---- statement 581 ----
DROP TABLE tmp_013_og_105_1787233471;

-- ---- statement 582 ----
SELECT DISTINCT
  x_win1_acetaminophen,
  x_win1_amoxicillin,
  x_win1_gibleed,
  x_win1_sinusitis
FROM tmp_012_og_096_1787233471;

-- ---- statement 583 ----
SELECT * FROM tmp_014_og_106_1787233472 WHERE FALSE;

-- ---- statement 584 ----
CREATE  TABLE tmp_014_og_106_1787233472 AS SELECT #1,#2,#3,#4,#5 FROM _duckdb_write_view_kwcdfopovl;

-- ---- statement 585 ----
SELECT *
FROM tmp_014_og_106_1787233472 q01
WHERE (0 = 1);

-- ---- statement 586 ----
CREATE TABLE main.tmp_012_og_107_1787233472 AS SELECT
  subject_id,
  cohort_start_date,
  COALESCE(xyz_win1, 'not in observation') AS xyz_win1
FROM (
  SELECT subject_id, cohort_start_date, xyz_win1
  FROM tmp_012_og_096_1787233471
  LEFT JOIN tmp_014_og_106_1787233472
    ON (
      tmp_012_og_096_1787233471.x_win1_acetaminophen = tmp_014_og_106_1787233472.x_win1_acetaminophen AND
      tmp_012_og_096_1787233471.x_win1_amoxicillin = tmp_014_og_106_1787233472.x_win1_amoxicillin AND
      tmp_012_og_096_1787233471.x_win1_gibleed = tmp_014_og_106_1787233472.x_win1_gibleed AND
      tmp_012_og_096_1787233471.x_win1_sinusitis = tmp_014_og_106_1787233472.x_win1_sinusitis
    )
) q01;

-- ---- statement 587 ----
SELECT * FROM tmp_012_og_107_1787233472 WHERE FALSE;

-- ---- statement 588 ----
SELECT *
FROM tmp_012_og_107_1787233472 q01
WHERE (0 = 1);

-- ---- statement 589 ----
DROP TABLE tmp_014_og_106_1787233472;

-- ---- statement 590 ----
CREATE TABLE main.tmp_011_og_095_1787233471 AS SELECT LHS.*, xyz_win1
FROM (
  SELECT ing_cohort.*
  FROM ing_cohort
  WHERE (cohort_definition_id IN (1))
) LHS
LEFT JOIN tmp_012_og_107_1787233472
  ON (
    LHS.subject_id = tmp_012_og_107_1787233472.subject_id AND
    LHS.cohort_start_date = tmp_012_og_107_1787233472.cohort_start_date
  );

-- ---- statement 591 ----
SELECT * FROM tmp_011_og_095_1787233471 WHERE FALSE;

-- ---- statement 592 ----
SELECT *
FROM tmp_011_og_095_1787233471 q01
WHERE (0 = 1);

-- ---- statement 593 ----
DROP TABLE tmp_012_og_096_1787233471;

-- ---- statement 594 ----
DROP TABLE tmp_012_og_107_1787233472;

-- ---- statement 595 ----
SELECT COUNT(*) AS n
FROM (
  SELECT tmp_011_og_095_1787233471.*
  FROM tmp_011_og_095_1787233471
  LIMIT 1
) q01;

-- ---- statement 596 ----
SELECT cohort_definition_id
FROM tmp_011_og_095_1787233471
LIMIT 1;

-- ---- statement 597 ----
SELECT subject_id
FROM tmp_011_og_095_1787233471
LIMIT 1;

-- ---- statement 598 ----
SELECT cohort_start_date
FROM tmp_011_og_095_1787233471
LIMIT 1;

-- ---- statement 599 ----
SELECT cohort_end_date
FROM tmp_011_og_095_1787233471
LIMIT 1;

-- ---- statement 600 ----
SELECT xyz_win1
FROM tmp_011_og_095_1787233471
LIMIT 1;

-- ---- statement 601 ----
SELECT * FROM og_108_1787233472 WHERE FALSE;

-- ---- statement 602 ----
CREATE TEMPORARY TABLE 
og_108_1787233472 AS
SELECT q01.*, ROW_NUMBER() OVER (ORDER BY cohort_definition_id) AS strata_id
FROM (
  SELECT DISTINCT cohort_definition_id
  FROM tmp_011_og_095_1787233471
) q01;

-- ---- statement 603 ----
SELECT *
FROM og_108_1787233472;

-- ---- statement 604 ----
SELECT strata_id, SUM(id_ipu) AS denominator
FROM (
  SELECT q01.*, 1.0 AS id_ipu
  FROM (
    SELECT strata_id, subject_id, xyz_win1
    FROM tmp_011_og_095_1787233471
    INNER JOIN og_108_1787233472
      ON (tmp_011_og_095_1787233471.cohort_definition_id = og_108_1787233472.cohort_definition_id)
  ) q01
) q01
GROUP BY strata_id;

-- ---- statement 605 ----
SELECT strata_id, xyz_win1, SUM(id_ipu) AS count
FROM (
  SELECT q01.*, 1.0 AS id_ipu
  FROM (
    SELECT strata_id, subject_id, xyz_win1
    FROM tmp_011_og_095_1787233471
    INNER JOIN og_108_1787233472
      ON (tmp_011_og_095_1787233471.cohort_definition_id = og_108_1787233472.cohort_definition_id)
  ) q01
) q01
GROUP BY strata_id, xyz_win1;

-- ---- statement 606 ----
DROP TABLE tmp_011_og_095_1787233471;

-- ---- statement 607 ----
SELECT COUNT(*) AS n
FROM (
  SELECT ing_cohort.*
  FROM ing_cohort
  LIMIT 1
) q01;

-- ---- statement 608 ----
SELECT cohort_start_date
FROM ing_cohort
WHERE (cohort_definition_id = 1)
LIMIT 1;

-- ---- statement 609 ----
SELECT LHS.*, observation_end_date
FROM (
  SELECT ing_cohort.*
  FROM ing_cohort
  WHERE (cohort_definition_id = 1)
) LHS
LEFT JOIN (
  SELECT subject_id, cohort_start_date, end_date AS observation_end_date
  FROM (
    SELECT
      LHS.*,
      observation_period_start_date AS start_date,
      observation_period_end_date AS end_date
    FROM (
      SELECT DISTINCT subject_id, cohort_start_date
      FROM ing_cohort
      WHERE (cohort_definition_id = 1)
    ) LHS
    INNER JOIN observation_period
      ON (LHS.subject_id = observation_period.person_id)
  ) q01
  WHERE (start_date <= cohort_start_date AND end_date >= cohort_start_date)
) RHS
  ON (
    LHS.subject_id = RHS.subject_id AND
    LHS.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 610 ----
CREATE TABLE main.tmp_016_og_110_1787233473 AS SELECT DISTINCT cohort_definition_id, subject_id, cohort_end_date
FROM ing_cohort
WHERE (cohort_definition_id IN (1));

-- ---- statement 611 ----
SELECT * FROM tmp_016_og_110_1787233473 WHERE FALSE;

-- ---- statement 612 ----
SELECT *
FROM tmp_016_og_110_1787233473 q01
WHERE (0 = 1);

-- ---- statement 613 ----
SELECT cohort_end_date
FROM tmp_016_og_110_1787233473
LIMIT 1;

-- ---- statement 614 ----
CREATE TABLE main.tmp_016_og_111_1787233473 AS SELECT DISTINCT q01.*
FROM (
  SELECT tmp_016_og_110_1787233473.*, censor_days
  FROM tmp_016_og_110_1787233473
  LEFT JOIN (
    SELECT
      subject_id,
      cohort_end_date,
      TRY_CAST(DATEDIFF('day', cohort_end_date, end_date) AS INTEGER) AS censor_days
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_date,
        observation_period_end_date AS end_date
      FROM (
        SELECT DISTINCT subject_id, cohort_end_date
        FROM tmp_016_og_110_1787233473
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_date <= cohort_end_date AND end_date >= cohort_end_date)
  ) RHS
    ON (
      tmp_016_og_110_1787233473.subject_id = RHS.subject_id AND
      tmp_016_og_110_1787233473.cohort_end_date = RHS.cohort_end_date
    )
) q01;

-- ---- statement 615 ----
SELECT * FROM tmp_016_og_111_1787233473 WHERE FALSE;

-- ---- statement 616 ----
SELECT *
FROM tmp_016_og_111_1787233473 q01
WHERE (0 = 1);

-- ---- statement 617 ----
CREATE TABLE main.tmp_016_og_112_1787233473 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_end_date,
  censor_days,
  CASE WHEN (restart_days > censor_days) THEN NULL WHEN NOT (restart_days > censor_days) THEN restart_days END AS restart_days
FROM (
  SELECT tmp_016_og_111_1787233473.*, restart_days
  FROM tmp_016_og_111_1787233473
  LEFT JOIN (
    SELECT
      cohort_definition_id,
      subject_id,
      cohort_end_date,
      TRY_CAST(DATEDIFF('day', cohort_end_date, cohort_start_date) AS INTEGER) AS restart_days
    FROM (
      SELECT
        cohort_definition_id,
        subject_id,
        cohort_end_date,
        MIN(cohort_start_date) AS cohort_start_date,
        'drop' AS ".group"
      FROM (
        SELECT q01.*
        FROM (
          SELECT LHS.*, cohort_start_date
          FROM (
            SELECT DISTINCT cohort_definition_id, subject_id, cohort_end_date
            FROM tmp_016_og_111_1787233473
          ) LHS
          INNER JOIN (
            SELECT DISTINCT cohort_definition_id, subject_id, cohort_start_date
            FROM ing_cohort
            WHERE (cohort_definition_id IN (1))
          ) RHS
            ON (
              LHS.cohort_definition_id = RHS.cohort_definition_id AND
              LHS.subject_id = RHS.subject_id
            )
        ) q01
        WHERE (cohort_start_date > cohort_end_date)
      ) q01
      GROUP BY cohort_definition_id, subject_id, cohort_end_date
    ) q01
  ) RHS
    ON (
      tmp_016_og_111_1787233473.cohort_definition_id = RHS.cohort_definition_id AND
      tmp_016_og_111_1787233473.subject_id = RHS.subject_id AND
      tmp_016_og_111_1787233473.cohort_end_date = RHS.cohort_end_date
    )
) q01;

-- ---- statement 618 ----
SELECT * FROM tmp_016_og_112_1787233473 WHERE FALSE;

-- ---- statement 619 ----
SELECT *
FROM tmp_016_og_112_1787233473 q01
WHERE (0 = 1);

-- ---- statement 620 ----
CREATE TABLE main.tmp_016_og_113_1787233473 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_end_date,
  censor_days,
  restart_days,
  CASE WHEN (switch_days > censor_days) THEN NULL WHEN NOT (switch_days > censor_days) THEN switch_days END AS switch_days
FROM (
  SELECT tmp_016_og_112_1787233473.*, switch_days
  FROM tmp_016_og_112_1787233473
  LEFT JOIN (
    SELECT
      subject_id,
      cohort_end_date,
      TRY_CAST(DATEDIFF('day', cohort_end_date, switch_start) AS INTEGER) AS switch_days
    FROM (
      SELECT
        subject_id,
        cohort_end_date,
        MIN(switch_start) AS switch_start,
        'drop' AS ".group"
      FROM (
        SELECT q01.*
        FROM (
          SELECT LHS.*, cohort_end_date
          FROM (
            SELECT DISTINCT
              subject_id,
              cohort_start_date AS switch_start,
              cohort_end_date AS switch_end
            FROM study_cohorts
            WHERE (cohort_definition_id IN (1, 2, 3, 4))
          ) LHS
          INNER JOIN (
            SELECT DISTINCT subject_id, cohort_end_date
            FROM tmp_016_og_112_1787233473
          ) RHS
            ON (LHS.subject_id = RHS.subject_id)
        ) q01
        WHERE (cohort_end_date <= switch_end AND cohort_end_date <= switch_start)
      ) q01
      GROUP BY subject_id, cohort_end_date
    ) q01
  ) RHS
    ON (
      tmp_016_og_112_1787233473.subject_id = RHS.subject_id AND
      tmp_016_og_112_1787233473.cohort_end_date = RHS.cohort_end_date
    )
) q01;

-- ---- statement 621 ----
SELECT * FROM tmp_016_og_113_1787233473 WHERE FALSE;

-- ---- statement 622 ----
SELECT *
FROM tmp_016_og_113_1787233473 q01
WHERE (0 = 1);

-- ---- statement 623 ----
CREATE TABLE main.tmp_016_og_114_1787233473 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_end_date,
  CASE
WHEN (restart_days <= 365.0 AND switch_days <= 365.0) THEN 'restart and switch'
WHEN (restart_days <= 365.0) THEN 'restart'
WHEN (switch_days <= 365.0) THEN 'switch'
ELSE 'untreated'
END AS drug_restart_in_365_days
FROM tmp_016_og_113_1787233473;

-- ---- statement 624 ----
SELECT * FROM tmp_016_og_114_1787233473 WHERE FALSE;

-- ---- statement 625 ----
SELECT *
FROM tmp_016_og_114_1787233473 q01
WHERE (0 = 1);

-- ---- statement 626 ----
CREATE TABLE main.tmp_015_og_109_1787233473 AS SELECT LHS.*, drug_restart_in_365_days
FROM (
  SELECT ing_cohort.*
  FROM ing_cohort
  WHERE (cohort_definition_id IN (1))
) LHS
LEFT JOIN tmp_016_og_114_1787233473
  ON (
    LHS.cohort_definition_id = tmp_016_og_114_1787233473.cohort_definition_id AND
    LHS.subject_id = tmp_016_og_114_1787233473.subject_id AND
    LHS.cohort_end_date = tmp_016_og_114_1787233473.cohort_end_date
  );

-- ---- statement 627 ----
SELECT * FROM tmp_015_og_109_1787233473 WHERE FALSE;

-- ---- statement 628 ----
SELECT *
FROM tmp_015_og_109_1787233473 q01
WHERE (0 = 1);

-- ---- statement 629 ----
DROP TABLE tmp_016_og_110_1787233473;

-- ---- statement 630 ----
DROP TABLE tmp_016_og_111_1787233473;

-- ---- statement 631 ----
DROP TABLE tmp_016_og_112_1787233473;

-- ---- statement 632 ----
DROP TABLE tmp_016_og_113_1787233473;

-- ---- statement 633 ----
DROP TABLE tmp_016_og_114_1787233473;

-- ---- statement 634 ----
CREATE TABLE main.qeilk_temp_table AS SELECT LHS.*, cohort_name
FROM (
  SELECT
    cohort_definition_id,
    subject_id,
    cohort_start_date,
    cohort_end_date,
    drug_restart_in_365_days
  FROM (
    SELECT
      tmp_015_og_109_1787233473.*,
      MIN(cohort_start_date) OVER (PARTITION BY cohort_definition_id, subject_id) AS col01
    FROM tmp_015_og_109_1787233473
  ) q01
  WHERE (cohort_start_date = col01)
) LHS
LEFT JOIN ing_cohort_set
  ON (LHS.cohort_definition_id = ing_cohort_set.cohort_definition_id);

-- ---- statement 635 ----
SELECT * FROM qeilk_temp_table WHERE FALSE;

-- ---- statement 636 ----
SELECT *
FROM qeilk_temp_table q01
WHERE (0 = 1);

-- ---- statement 637 ----
DROP TABLE tmp_015_og_109_1787233473;

-- ---- statement 638 ----
CREATE TABLE main.tmp_015_og_109_1787233473 AS SELECT *
FROM qeilk_temp_table;

-- ---- statement 639 ----
DROP TABLE qeilk_temp_table;

-- ---- statement 640 ----
SELECT COUNT(*) AS n
FROM (
  SELECT tmp_015_og_109_1787233473.*
  FROM tmp_015_og_109_1787233473
  LIMIT 1
) q01;

-- ---- statement 641 ----
SELECT cohort_definition_id
FROM tmp_015_og_109_1787233473
LIMIT 1;

-- ---- statement 642 ----
SELECT subject_id
FROM tmp_015_og_109_1787233473
LIMIT 1;

-- ---- statement 643 ----
SELECT cohort_start_date
FROM tmp_015_og_109_1787233473
LIMIT 1;

-- ---- statement 644 ----
SELECT cohort_end_date
FROM tmp_015_og_109_1787233473
LIMIT 1;

-- ---- statement 645 ----
SELECT drug_restart_in_365_days
FROM tmp_015_og_109_1787233473
LIMIT 1;

-- ---- statement 646 ----
SELECT cohort_name
FROM tmp_015_og_109_1787233473
LIMIT 1;

-- ---- statement 647 ----
SELECT * FROM og_115_1787233473 WHERE FALSE;

-- ---- statement 648 ----
CREATE TEMPORARY TABLE 
og_115_1787233473 AS
SELECT q01.*, ROW_NUMBER() OVER (ORDER BY cohort_name) AS strata_id
FROM (
  SELECT DISTINCT cohort_name
  FROM tmp_015_og_109_1787233473
) q01;

-- ---- statement 649 ----
SELECT *
FROM og_115_1787233473;

-- ---- statement 650 ----
SELECT strata_id, SUM(id_vnn) AS denominator
FROM (
  SELECT q01.*, 1.0 AS id_vnn
  FROM (
    SELECT strata_id, subject_id, drug_restart_in_365_days
    FROM tmp_015_og_109_1787233473
    INNER JOIN og_115_1787233473
      ON (tmp_015_og_109_1787233473.cohort_name = og_115_1787233473.cohort_name)
  ) q01
) q01
GROUP BY strata_id;

-- ---- statement 651 ----
SELECT strata_id, drug_restart_in_365_days, SUM(id_vnn) AS count
FROM (
  SELECT q01.*, 1.0 AS id_vnn
  FROM (
    SELECT strata_id, subject_id, drug_restart_in_365_days
    FROM tmp_015_og_109_1787233473
    INNER JOIN og_115_1787233473
      ON (tmp_015_og_109_1787233473.cohort_name = og_115_1787233473.cohort_name)
  ) q01
) q01
GROUP BY strata_id, drug_restart_in_365_days;

-- ---- statement 652 ----
SELECT * FROM og_226_1787233510 WHERE FALSE;

-- ---- statement 653 ----
CREATE  TABLE og_226_1787233510 AS SELECT #1 FROM _duckdb_write_view_slgejlqtcm;

-- ---- statement 654 ----
SELECT *
FROM og_226_1787233510 q01
WHERE (0 = 1);

-- ---- statement 655 ----
SELECT * FROM og_227_1787233510 WHERE FALSE;

-- ---- statement 656 ----
CREATE TEMPORARY TABLE 
og_227_1787233510 AS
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
INNER JOIN og_226_1787233510
  ON (concept_ancestor.ancestor_concept_id = og_226_1787233510.ancestor_concept_id)
LEFT JOIN concept
  ON (concept_ancestor.descendant_concept_id = concept.concept_id);

-- ---- statement 657 ----
SELECT *
FROM og_227_1787233510;

-- ---- statement 658 ----
DROP TABLE og_226_1787233510;

-- ---- statement 659 ----
SELECT * FROM og_228_1787233510 WHERE FALSE;

-- ---- statement 660 ----
CREATE  TABLE og_228_1787233510 AS SELECT #1,#2 FROM _duckdb_write_view_suefaltxsz;

-- ---- statement 661 ----
SELECT *
FROM og_228_1787233510 q01
WHERE (0 = 1);

-- ---- statement 662 ----
SELECT * FROM og_229_1787233510 WHERE FALSE;

-- ---- statement 663 ----
CREATE TEMPORARY TABLE 
og_229_1787233510 AS
SELECT *
FROM og_228_1787233510;

-- ---- statement 664 ----
DROP TABLE og_228_1787233510;

-- ---- statement 665 ----
CREATE TABLE main.tmp_039_main AS SELECT
  cohort_definition_id,
  person_id AS subject_id,
  drug_exposure_start_date AS cohort_start_date,
  drug_exposure_end_date AS cohort_end_date
FROM drug_exposure
INNER JOIN og_229_1787233510
  ON (drug_exposure.drug_concept_id = og_229_1787233510.drug_concept_id);

-- ---- statement 666 ----
SELECT * FROM tmp_039_main WHERE FALSE;

-- ---- statement 667 ----
SELECT *
FROM tmp_039_main q01
WHERE (0 = 1);

-- ---- statement 668 ----
SELECT COUNT(*) AS n
FROM tmp_039_main;

-- ---- statement 669 ----
SELECT
  SUM(TRY_CAST((cohort_start_date IS NULL) AS INTEGER)) AS na_start,
  SUM(TRY_CAST((cohort_end_date IS NULL) AND NOT((cohort_start_date IS NULL)) AS INTEGER)) AS na_end,
  SUM(TRY_CAST(cohort_start_date > cohort_end_date AS INTEGER)) AS start_before_end
FROM tmp_039_main;

-- ---- statement 670 ----
CREATE TABLE main.rytkj_temp_table AS SELECT
  cohort_definition_id,
  subject_id,
  CASE WHEN (cohort_start_date < observation_period_start_date) THEN observation_period_start_date WHEN NOT (cohort_start_date < observation_period_start_date) THEN cohort_start_date END AS cohort_start_date,
  CASE WHEN (cohort_end_date > observation_period_end_date) THEN observation_period_end_date WHEN NOT (cohort_end_date > observation_period_end_date) THEN cohort_end_date END AS cohort_end_date,
  observation_period_id
FROM (
  SELECT
    LHS.*,
    observation_period_id,
    observation_period_start_date,
    observation_period_end_date
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        cohort_definition_id,
        subject_id,
        cohort_start_date,
        COALESCE(cohort_end_date, cohort_start_date) AS cohort_end_date
      FROM tmp_039_main
      WHERE (NOT((cohort_start_date IS NULL)))
    ) q01
    WHERE (cohort_start_date <= cohort_end_date)
  ) LHS
  INNER JOIN observation_period
    ON (LHS.subject_id = observation_period.person_id)
) q01
WHERE
  (cohort_start_date <= observation_period_end_date) AND
  (cohort_end_date >= observation_period_start_date);

-- ---- statement 671 ----
SELECT * FROM rytkj_temp_table WHERE FALSE;

-- ---- statement 672 ----
SELECT *
FROM rytkj_temp_table q01
WHERE (0 = 1);

-- ---- statement 673 ----
DROP TABLE tmp_039_main;

-- ---- statement 674 ----
CREATE TABLE main.tmp_039_main AS SELECT *
FROM rytkj_temp_table;

-- ---- statement 675 ----
DROP TABLE rytkj_temp_table;

-- ---- statement 676 ----
SELECT COUNT(*) AS n
FROM (
  SELECT
    tmp_039_main.*,
    1 AS number_exposures,
    TRY_CAST(DATEDIFF('day', cohort_start_date, cohort_end_date) AS INTEGER) + 1 AS days_prescribed
  FROM tmp_039_main
) q01;

-- ---- statement 677 ----
CREATE TABLE main.fbhzs_temp_table AS SELECT
  cohort_definition_id,
  subject_id,
  observation_period_id,
  MIN(date_event) AS cohort_start_date,
  MAX(date_event) AS cohort_end_date,
  TRY_CAST(SUM(number_exposures) AS INTEGER) AS number_exposures,
  TRY_CAST(SUM(days_prescribed) AS INTEGER) AS days_prescribed
FROM (
  SELECT
    cohort_definition_id,
    subject_id,
    observation_period_id,
    date_event,
    number_exposures,
    days_prescribed,
    date_id,
    SUM(era_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id, era_id ROWS UNBOUNDED PRECEDING) AS era_id
  FROM (
    SELECT
      q01.*,
      CASE WHEN (SUM(date_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN (-1) WHEN NOT (SUM(date_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN 0 END AS era_id
    FROM (
      SELECT q01.*, -1.0 AS date_id
      FROM (
        SELECT
          cohort_definition_id,
          subject_id,
          observation_period_id,
          cohort_start_date AS date_event,
          1 AS number_exposures,
          TRY_CAST(DATEDIFF('day', cohort_start_date, cohort_end_date) AS INTEGER) + 1 AS days_prescribed
        FROM tmp_039_main
      ) q01

      UNION ALL

      SELECT q01.*, 0 AS number_exposures, 0 AS days_prescribed, 1.0 AS date_id
      FROM (
        SELECT
          cohort_definition_id,
          subject_id,
          observation_period_id,
          cohort_end_date AS date_event
        FROM tmp_039_main
      ) q01
    ) q01
  ) q01
) q01
GROUP BY cohort_definition_id, subject_id, observation_period_id, era_id;

-- ---- statement 678 ----
SELECT * FROM fbhzs_temp_table WHERE FALSE;

-- ---- statement 679 ----
SELECT *
FROM fbhzs_temp_table q01
WHERE (0 = 1);

-- ---- statement 680 ----
CREATE TABLE main.tmp_039_main AS SELECT *
FROM fbhzs_temp_table;

-- ---- statement 681 ----
DROP TABLE fbhzs_temp_table;

-- ---- statement 682 ----
SELECT * FROM tmp_039_main_set WHERE FALSE;

-- ---- statement 683 ----
CREATE  TABLE tmp_039_main_set AS SELECT #1,#2,#3 FROM _duckdb_write_view_vzhbatjokw;

-- ---- statement 684 ----
SELECT *
FROM tmp_039_main_set q02
WHERE (0 = 1);

-- ---- statement 685 ----
SELECT
  cohort_definition_id,
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM tmp_039_main
GROUP BY cohort_definition_id;

-- ---- statement 686 ----
SELECT cohort_definition_id
FROM tmp_039_main_set;

-- ---- statement 687 ----
SELECT * FROM tmp_039_main_attrition WHERE FALSE;

-- ---- statement 688 ----
CREATE  TABLE tmp_039_main_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_dtvowmtixd;

-- ---- statement 689 ----
SELECT *
FROM tmp_039_main_attrition q01
WHERE (0 = 1);

-- ---- statement 690 ----
SELECT * FROM tmp_039_main_codelist WHERE FALSE;

-- ---- statement 691 ----
CREATE  TABLE tmp_039_main_codelist AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_cysjisdwku;

-- ---- statement 692 ----
SELECT *
FROM tmp_039_main_codelist q02
WHERE (0 = 1);

-- ---- statement 693 ----
SELECT tmp_039_main.*
FROM tmp_039_main
LIMIT 1;

-- ---- statement 694 ----
SELECT *
FROM tmp_039_main_set;

-- ---- statement 695 ----
SELECT *
FROM tmp_039_main_attrition;

-- ---- statement 696 ----
SELECT *
FROM tmp_039_main_codelist;

-- ---- statement 697 ----
SELECT codelist_type
FROM tmp_039_main_codelist;

-- ---- statement 698 ----
SELECT DISTINCT cohort_definition_id
FROM tmp_039_main;

-- ---- statement 699 ----
SELECT DISTINCT cohort_definition_id
FROM tmp_039_main_set;

-- ---- statement 700 ----
SELECT DISTINCT cohort_definition_id
FROM tmp_039_main_attrition;

-- ---- statement 701 ----
SELECT DISTINCT cohort_definition_id
FROM tmp_039_main_codelist;

-- ---- statement 702 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN (cohort_end_date < cohort_start_date) THEN 1 WHEN NOT (cohort_end_date < cohort_start_date) THEN 0 END AS end_before_start
  FROM tmp_039_main
) q01
WHERE (end_before_start = 1);

-- ---- statement 703 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN (cohort_end_date >= next_cohort_start_date) THEN 1 WHEN NOT (cohort_end_date >= next_cohort_start_date) THEN 0 END AS overlap
  FROM (
    SELECT
      tmp_039_main.*,
      LEAD(cohort_start_date, 1, NULL) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date) AS next_cohort_start_date
    FROM tmp_039_main
  ) q01
) q01
WHERE (overlap = 1);

-- ---- statement 704 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN ((cohort_definition_id IS NULL) OR (subject_id IS NULL) OR (cohort_start_date IS NULL) OR (cohort_end_date IS NULL)) THEN 1 WHEN NOT ((cohort_definition_id IS NULL) OR (subject_id IS NULL) OR (cohort_start_date IS NULL) OR (cohort_end_date IS NULL)) THEN 0 END AS missing
  FROM tmp_039_main
) q01
WHERE (missing = 1);

-- ---- statement 705 ----
SELECT COUNT(*) AS n
FROM (
  SELECT tmp_039_main.*
  FROM tmp_039_main
  WHERE NOT EXISTS (
    SELECT 1 FROM (
    SELECT
      cohort_definition_id,
      subject_id,
      cohort_start_date,
      cohort_end_date,
      observation_period_start_date,
      observation_period_end_date
    FROM tmp_039_main
    INNER JOIN observation_period
      ON (tmp_039_main.subject_id = observation_period.person_id)
) RHS
    WHERE
      (tmp_039_main.cohort_definition_id = RHS.cohort_definition_id) AND
      (tmp_039_main.subject_id = RHS.subject_id) AND
      (tmp_039_main.cohort_start_date = RHS.cohort_start_date) AND
      (tmp_039_main.cohort_end_date = RHS.cohort_end_date) AND
      (RHS.cohort_start_date >= RHS.observation_period_start_date AND RHS.cohort_start_date <= RHS.observation_period_end_date AND RHS.cohort_end_date >= RHS.observation_period_start_date AND RHS.cohort_end_date <= RHS.observation_period_end_date)
  )
) q01;

-- ---- statement 706 ----
SELECT COUNT(*) AS n
FROM (
  SELECT
    cohort_definition_id,
    subject_id,
    cohort_start_date,
    cohort_end_date,
    observation_period_id,
    number_exposures,
    days_prescribed
  FROM tmp_039_main
) q01;

-- ---- statement 707 ----
CREATE TABLE main.slmxa_temp_table AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  TRY_CAST(DATE_ADD(cohort_end_date, INTERVAL (-30) day) AS DATE) AS cohort_end_date
FROM (
  SELECT
    cohort_definition_id,
    subject_id,
    observation_period_id,
    era_id,
    MIN(date_event) AS cohort_start_date,
    MAX(date_event) AS cohort_end_date
  FROM (
    SELECT
      cohort_definition_id,
      subject_id,
      observation_period_id,
      date_event,
      date_id,
      SUM(era_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id, era_id ROWS UNBOUNDED PRECEDING) AS era_id
    FROM (
      SELECT
        q01.*,
        CASE WHEN (SUM(date_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN (-1) WHEN NOT (SUM(date_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN 0 END AS era_id
      FROM (
        SELECT q01.*, -1.0 AS date_id
        FROM (
          SELECT
            cohort_definition_id,
            subject_id,
            observation_period_id,
            cohort_start_date AS date_event
          FROM tmp_039_main
        ) q01

        UNION ALL

        SELECT
          cohort_definition_id,
          subject_id,
          observation_period_id,
          TRY_CAST(DATE_ADD(date_event, INTERVAL (30) day) AS DATE) AS date_event,
          date_id
        FROM (
          SELECT q01.*, 1.0 AS date_id
          FROM (
            SELECT
              cohort_definition_id,
              subject_id,
              observation_period_id,
              cohort_end_date AS date_event
            FROM tmp_039_main
          ) q01
        ) q01
      ) q01
    ) q01
  ) q01
  GROUP BY cohort_definition_id, subject_id, observation_period_id, era_id
) q01;

-- ---- statement 708 ----
SELECT * FROM slmxa_temp_table WHERE FALSE;

-- ---- statement 709 ----
SELECT *
FROM slmxa_temp_table q01
WHERE (0 = 1);

-- ---- statement 710 ----
CREATE TABLE main.tmp_039_main AS SELECT *
FROM slmxa_temp_table;

-- ---- statement 711 ----
DROP TABLE slmxa_temp_table;

-- ---- statement 712 ----
SELECT
  cohort_definition_id,
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT tmp_039_main.*
  FROM tmp_039_main
  WHERE (cohort_definition_id IN (1))
) q01
GROUP BY cohort_definition_id;

-- ---- statement 713 ----
SELECT cohort_name
FROM tmp_039_main_set;

-- ---- statement 714 ----
SELECT tmp_039_main_set.*
FROM tmp_039_main_set
LIMIT 1;

-- ---- statement 715 ----
CREATE TABLE main.og_230_1787233511 AS SELECT *
FROM tmp_039_main_set;

-- ---- statement 716 ----
SELECT * FROM og_230_1787233511 WHERE FALSE;

-- ---- statement 717 ----
SELECT *
FROM og_230_1787233511 q01
WHERE (0 = 1);

-- ---- statement 718 ----
DROP TABLE tmp_039_main_set;

-- ---- statement 719 ----
CREATE TABLE main.tmp_039_main_set AS SELECT *
FROM og_230_1787233511;

-- ---- statement 720 ----
SELECT *
FROM tmp_039_main_set q01
WHERE (0 = 1);

-- ---- statement 721 ----
DROP TABLE og_230_1787233511;

-- ---- statement 722 ----
DROP TABLE tmp_039_main_attrition;

-- ---- statement 723 ----
CREATE  TABLE tmp_039_main_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_fzetkwgghv;

-- ---- statement 724 ----
SELECT *
FROM tmp_039_main_attrition q02
WHERE (0 = 1);

-- ---- statement 725 ----
SELECT tmp_039_main_codelist.*
FROM tmp_039_main_codelist
LIMIT 1;

-- ---- statement 726 ----
CREATE TABLE main.og_231_1787233511 AS SELECT *
FROM tmp_039_main_codelist;

-- ---- statement 727 ----
SELECT * FROM og_231_1787233511 WHERE FALSE;

-- ---- statement 728 ----
SELECT *
FROM og_231_1787233511 q01
WHERE (0 = 1);

-- ---- statement 729 ----
DROP TABLE tmp_039_main_codelist;

-- ---- statement 730 ----
CREATE TABLE main.tmp_039_main_codelist AS SELECT *
FROM og_231_1787233511;

-- ---- statement 731 ----
SELECT *
FROM tmp_039_main_codelist q01
WHERE (0 = 1);

-- ---- statement 732 ----
DROP TABLE og_231_1787233511;

-- ---- statement 733 ----
SELECT * FROM og_232_1787233511 WHERE FALSE;

-- ---- statement 734 ----
CREATE  TABLE og_232_1787233511 AS SELECT #1,#2 FROM _duckdb_write_view_uyxuunexdt;

-- ---- statement 735 ----
SELECT *
FROM og_232_1787233511 q01
WHERE (0 = 1);

-- ---- statement 736 ----
SELECT * FROM og_233_1787233511 WHERE FALSE;

-- ---- statement 737 ----
CREATE TEMPORARY TABLE 
og_233_1787233511 AS
SELECT *
FROM og_232_1787233511;

-- ---- statement 738 ----
DROP TABLE og_232_1787233511;

-- ---- statement 739 ----
CREATE TABLE main.tmp_039_main AS SELECT
  cohort_definition_id,
  person_id AS subject_id,
  drug_exposure_start_date AS cohort_start_date,
  drug_exposure_end_date AS cohort_end_date
FROM drug_exposure
INNER JOIN og_233_1787233511
  ON (drug_exposure.drug_concept_id = og_233_1787233511.drug_concept_id);

-- ---- statement 740 ----
CREATE TABLE main.exbvo_temp_table AS SELECT
  cohort_definition_id,
  subject_id,
  CASE WHEN (cohort_start_date < observation_period_start_date) THEN observation_period_start_date WHEN NOT (cohort_start_date < observation_period_start_date) THEN cohort_start_date END AS cohort_start_date,
  CASE WHEN (cohort_end_date > observation_period_end_date) THEN observation_period_end_date WHEN NOT (cohort_end_date > observation_period_end_date) THEN cohort_end_date END AS cohort_end_date,
  observation_period_id
FROM (
  SELECT
    LHS.*,
    observation_period_id,
    observation_period_start_date,
    observation_period_end_date
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        cohort_definition_id,
        subject_id,
        cohort_start_date,
        COALESCE(cohort_end_date, cohort_start_date) AS cohort_end_date
      FROM tmp_039_main
      WHERE (NOT((cohort_start_date IS NULL)))
    ) q01
    WHERE (cohort_start_date <= cohort_end_date)
  ) LHS
  INNER JOIN observation_period
    ON (LHS.subject_id = observation_period.person_id)
) q01
WHERE
  (cohort_start_date <= observation_period_end_date) AND
  (cohort_end_date >= observation_period_start_date);

-- ---- statement 741 ----
SELECT * FROM exbvo_temp_table WHERE FALSE;

-- ---- statement 742 ----
SELECT *
FROM exbvo_temp_table q01
WHERE (0 = 1);

-- ---- statement 743 ----
CREATE TABLE main.tmp_039_main AS SELECT *
FROM exbvo_temp_table;

-- ---- statement 744 ----
DROP TABLE exbvo_temp_table;

-- ---- statement 745 ----
CREATE TABLE main.kjzug_temp_table AS SELECT
  cohort_definition_id,
  subject_id,
  observation_period_id,
  MIN(date_event) AS cohort_start_date,
  MAX(date_event) AS cohort_end_date,
  TRY_CAST(SUM(number_exposures) AS INTEGER) AS number_exposures,
  TRY_CAST(SUM(days_prescribed) AS INTEGER) AS days_prescribed
FROM (
  SELECT
    cohort_definition_id,
    subject_id,
    observation_period_id,
    date_event,
    number_exposures,
    days_prescribed,
    date_id,
    SUM(era_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id, era_id ROWS UNBOUNDED PRECEDING) AS era_id
  FROM (
    SELECT
      q01.*,
      CASE WHEN (SUM(date_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN (-1) WHEN NOT (SUM(date_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN 0 END AS era_id
    FROM (
      SELECT q01.*, -1.0 AS date_id
      FROM (
        SELECT
          cohort_definition_id,
          subject_id,
          observation_period_id,
          cohort_start_date AS date_event,
          1 AS number_exposures,
          TRY_CAST(DATEDIFF('day', cohort_start_date, cohort_end_date) AS INTEGER) + 1 AS days_prescribed
        FROM tmp_039_main
      ) q01

      UNION ALL

      SELECT q01.*, 0 AS number_exposures, 0 AS days_prescribed, 1.0 AS date_id
      FROM (
        SELECT
          cohort_definition_id,
          subject_id,
          observation_period_id,
          cohort_end_date AS date_event
        FROM tmp_039_main
      ) q01
    ) q01
  ) q01
) q01
GROUP BY cohort_definition_id, subject_id, observation_period_id, era_id;

-- ---- statement 746 ----
SELECT * FROM kjzug_temp_table WHERE FALSE;

-- ---- statement 747 ----
SELECT *
FROM kjzug_temp_table q01
WHERE (0 = 1);

-- ---- statement 748 ----
CREATE TABLE main.tmp_039_main AS SELECT *
FROM kjzug_temp_table;

-- ---- statement 749 ----
DROP TABLE kjzug_temp_table;

-- ---- statement 750 ----
CREATE  TABLE tmp_039_main_set AS SELECT #1,#2,#3 FROM _duckdb_write_view_htsjerbzgb;

-- ---- statement 751 ----
CREATE  TABLE tmp_039_main_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_ieankpljix;

-- ---- statement 752 ----
CREATE  TABLE tmp_039_main_codelist AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_yhswfbmdkl;

-- ---- statement 753 ----
CREATE TABLE main.hfnqg_temp_table AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  TRY_CAST(DATE_ADD(cohort_end_date, INTERVAL (-30) day) AS DATE) AS cohort_end_date,
  number_exposures,
  days_prescribed
FROM (
  SELECT
    cohort_definition_id,
    subject_id,
    observation_period_id,
    era_id,
    MIN(date_event) AS cohort_start_date,
    MAX(date_event) AS cohort_end_date,
    TRY_CAST(SUM(number_exposures) AS INTEGER) AS number_exposures,
    TRY_CAST(SUM(days_prescribed) AS INTEGER) AS days_prescribed
  FROM (
    SELECT
      cohort_definition_id,
      subject_id,
      observation_period_id,
      date_event,
      number_exposures,
      days_prescribed,
      date_id,
      SUM(era_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id, era_id ROWS UNBOUNDED PRECEDING) AS era_id
    FROM (
      SELECT
        q01.*,
        CASE WHEN (SUM(date_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN (-1) WHEN NOT (SUM(date_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN 0 END AS era_id
      FROM (
        SELECT q01.*, -1.0 AS date_id
        FROM (
          SELECT
            cohort_definition_id,
            subject_id,
            observation_period_id,
            cohort_start_date AS date_event,
            number_exposures,
            days_prescribed
          FROM tmp_039_main
        ) q01

        UNION ALL

        SELECT
          cohort_definition_id,
          subject_id,
          observation_period_id,
          TRY_CAST(DATE_ADD(date_event, INTERVAL (30) day) AS DATE) AS date_event,
          number_exposures,
          days_prescribed,
          date_id
        FROM (
          SELECT
            q01.*,
            1.0 AS date_id,
            0 AS number_exposures,
            0 AS days_prescribed
          FROM (
            SELECT
              cohort_definition_id,
              subject_id,
              observation_period_id,
              cohort_end_date AS date_event
            FROM tmp_039_main
          ) q01
        ) q01
      ) q01
    ) q01
  ) q01
  GROUP BY cohort_definition_id, subject_id, observation_period_id, era_id
) q01;

-- ---- statement 754 ----
SELECT * FROM hfnqg_temp_table WHERE FALSE;

-- ---- statement 755 ----
SELECT *
FROM hfnqg_temp_table q01
WHERE (0 = 1);

-- ---- statement 756 ----
CREATE TABLE main.tmp_039_main AS SELECT *
FROM hfnqg_temp_table;

-- ---- statement 757 ----
DROP TABLE hfnqg_temp_table;

-- ---- statement 758 ----
CREATE TABLE main.og_234_1787233512 AS SELECT *
FROM tmp_039_main_set;

-- ---- statement 759 ----
SELECT * FROM og_234_1787233512 WHERE FALSE;

-- ---- statement 760 ----
SELECT *
FROM og_234_1787233512 q01
WHERE (0 = 1);

-- ---- statement 761 ----
CREATE TABLE main.tmp_039_main_set AS SELECT *
FROM og_234_1787233512;

-- ---- statement 762 ----
DROP TABLE og_234_1787233512;

-- ---- statement 763 ----
CREATE  TABLE tmp_039_main_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_itqqfjiojq;

-- ---- statement 764 ----
CREATE TABLE main.og_235_1787233512 AS SELECT *
FROM tmp_039_main_codelist;

-- ---- statement 765 ----
SELECT * FROM og_235_1787233512 WHERE FALSE;

-- ---- statement 766 ----
SELECT *
FROM og_235_1787233512 q01
WHERE (0 = 1);

-- ---- statement 767 ----
CREATE TABLE main.tmp_039_main_codelist AS SELECT *
FROM og_235_1787233512;

-- ---- statement 768 ----
DROP TABLE og_235_1787233512;

-- ---- statement 769 ----
SELECT cohort_start_date
FROM tmp_039_main
LIMIT 1;

-- ---- statement 770 ----
CREATE TABLE main.tmp_039_inclusion AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  number_exposures,
  days_prescribed
FROM (
  SELECT tmp_039_main.*, id_nps
  FROM tmp_039_main
  LEFT JOIN (
    SELECT
      subject_id,
      cohort_start_date,
      TRY_CAST(DATEDIFF('day', start_date, cohort_start_date) AS INTEGER) AS id_nps
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_date,
        observation_period_end_date AS end_date
      FROM (
        SELECT DISTINCT subject_id, cohort_start_date
        FROM tmp_039_main
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_date <= cohort_start_date AND end_date >= cohort_start_date)
  ) RHS
    ON (
      tmp_039_main.subject_id = RHS.subject_id AND
      tmp_039_main.cohort_start_date = RHS.cohort_start_date
    )
) q01
WHERE (id_nps >= 365.0 OR (NOT(cohort_definition_id IN (1))));

-- ---- statement 771 ----
SELECT * FROM tmp_039_inclusion WHERE FALSE;

-- ---- statement 772 ----
SELECT *
FROM tmp_039_inclusion q01
WHERE (0 = 1);

-- ---- statement 773 ----
SELECT * FROM tmp_039_inclusion_set WHERE FALSE;

-- ---- statement 774 ----
CREATE  TABLE tmp_039_inclusion_set AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_sjsrfsdzmn;

-- ---- statement 775 ----
SELECT *
FROM tmp_039_inclusion_set q02
WHERE (0 = 1);

-- ---- statement 776 ----
SELECT tmp_039_main_attrition.*
FROM tmp_039_main_attrition
LIMIT 1;

-- ---- statement 777 ----
CREATE TABLE main.og_236_1787233512 AS SELECT *
FROM tmp_039_main_attrition;

-- ---- statement 778 ----
SELECT * FROM og_236_1787233512 WHERE FALSE;

-- ---- statement 779 ----
SELECT *
FROM og_236_1787233512 q01
WHERE (0 = 1);

-- ---- statement 780 ----
CREATE TABLE main.tmp_039_inclusion_attrition AS SELECT *
FROM og_236_1787233512;

-- ---- statement 781 ----
SELECT * FROM tmp_039_inclusion_attrition WHERE FALSE;

-- ---- statement 782 ----
SELECT *
FROM tmp_039_inclusion_attrition q01
WHERE (0 = 1);

-- ---- statement 783 ----
DROP TABLE og_236_1787233512;

-- ---- statement 784 ----
CREATE TABLE main.og_237_1787233512 AS SELECT *
FROM tmp_039_main_codelist;

-- ---- statement 785 ----
SELECT * FROM og_237_1787233512 WHERE FALSE;

-- ---- statement 786 ----
SELECT *
FROM og_237_1787233512 q01
WHERE (0 = 1);

-- ---- statement 787 ----
CREATE TABLE main.tmp_039_inclusion_codelist AS SELECT *
FROM og_237_1787233512;

-- ---- statement 788 ----
SELECT * FROM tmp_039_inclusion_codelist WHERE FALSE;

-- ---- statement 789 ----
SELECT *
FROM tmp_039_inclusion_codelist q01
WHERE (0 = 1);

-- ---- statement 790 ----
DROP TABLE og_237_1787233512;

-- ---- statement 791 ----
SELECT tmp_039_inclusion.*
FROM tmp_039_inclusion
LIMIT 1;

-- ---- statement 792 ----
SELECT *
FROM tmp_039_inclusion_set;

-- ---- statement 793 ----
SELECT *
FROM tmp_039_inclusion_attrition;

-- ---- statement 794 ----
SELECT *
FROM tmp_039_inclusion_codelist;

-- ---- statement 795 ----
SELECT codelist_type
FROM tmp_039_inclusion_codelist;

-- ---- statement 796 ----
SELECT DISTINCT cohort_definition_id
FROM tmp_039_inclusion;

-- ---- statement 797 ----
SELECT DISTINCT cohort_definition_id
FROM tmp_039_inclusion_set;

-- ---- statement 798 ----
SELECT DISTINCT cohort_definition_id
FROM tmp_039_inclusion_attrition;

-- ---- statement 799 ----
SELECT DISTINCT cohort_definition_id
FROM tmp_039_inclusion_codelist;

-- ---- statement 800 ----
SELECT
  cohort_definition_id,
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT tmp_039_inclusion.*
  FROM tmp_039_inclusion
  WHERE (cohort_definition_id IN (1))
) q01
GROUP BY cohort_definition_id;

-- ---- statement 801 ----
SELECT cohort_name
FROM tmp_039_inclusion_set;

-- ---- statement 802 ----
SELECT tmp_039_inclusion_set.*
FROM tmp_039_inclusion_set
LIMIT 1;

-- ---- statement 803 ----
CREATE TABLE main.og_238_1787233512 AS SELECT *
FROM tmp_039_inclusion_set;

-- ---- statement 804 ----
SELECT * FROM og_238_1787233512 WHERE FALSE;

-- ---- statement 805 ----
SELECT *
FROM og_238_1787233512 q01
WHERE (0 = 1);

-- ---- statement 806 ----
DROP TABLE tmp_039_inclusion_set;

-- ---- statement 807 ----
CREATE TABLE main.tmp_039_inclusion_set AS SELECT *
FROM og_238_1787233512;

-- ---- statement 808 ----
SELECT *
FROM tmp_039_inclusion_set q01
WHERE (0 = 1);

-- ---- statement 809 ----
DROP TABLE og_238_1787233512;

-- ---- statement 810 ----
DROP TABLE tmp_039_inclusion_attrition;

-- ---- statement 811 ----
CREATE  TABLE tmp_039_inclusion_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_dghofqcsdl;

-- ---- statement 812 ----
SELECT *
FROM tmp_039_inclusion_attrition q02
WHERE (0 = 1);

-- ---- statement 813 ----
SELECT tmp_039_inclusion_codelist.*
FROM tmp_039_inclusion_codelist
LIMIT 1;

-- ---- statement 814 ----
CREATE TABLE main.og_239_1787233512 AS SELECT *
FROM tmp_039_inclusion_codelist;

-- ---- statement 815 ----
SELECT * FROM og_239_1787233512 WHERE FALSE;

-- ---- statement 816 ----
SELECT *
FROM og_239_1787233512 q01
WHERE (0 = 1);

-- ---- statement 817 ----
DROP TABLE tmp_039_inclusion_codelist;

-- ---- statement 818 ----
CREATE TABLE main.tmp_039_inclusion_codelist AS SELECT *
FROM og_239_1787233512;

-- ---- statement 819 ----
DROP TABLE og_239_1787233512;

-- ---- statement 820 ----
CREATE TABLE main.kfole_temp_table AS SELECT tmp_039_inclusion.*
FROM tmp_039_inclusion
WHERE NOT EXISTS (
  SELECT 1 FROM (
  SELECT q01.*, DATEDIFF('day', prior_end_date, cohort_start_date) AS prior_time
  FROM (
    SELECT
      tmp_039_inclusion.*,
      LAG(cohort_end_date, 1, NULL) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date) AS prior_end_date
    FROM tmp_039_inclusion
    WHERE (cohort_definition_id IN (1))
  ) q01
) RHS
  WHERE
    (tmp_039_inclusion.cohort_definition_id = RHS.cohort_definition_id) AND
    (tmp_039_inclusion.subject_id = RHS.subject_id) AND
    (tmp_039_inclusion.cohort_start_date = RHS.cohort_start_date) AND
    (RHS.prior_time <= 365.0)
);

-- ---- statement 821 ----
SELECT * FROM kfole_temp_table WHERE FALSE;

-- ---- statement 822 ----
SELECT *
FROM kfole_temp_table q01
WHERE (0 = 1);

-- ---- statement 823 ----
DROP TABLE tmp_039_inclusion;

-- ---- statement 824 ----
CREATE TABLE main.tmp_039_inclusion AS SELECT *
FROM kfole_temp_table;

-- ---- statement 825 ----
DROP TABLE kfole_temp_table;

-- ---- statement 826 ----
CREATE  TABLE tmp_039_inclusion_set AS SELECT #1,#2,#3,#4,#5 FROM _duckdb_write_view_ywciyfjnmx;

-- ---- statement 827 ----
SELECT tmp_039_inclusion_attrition.*
FROM tmp_039_inclusion_attrition
LIMIT 1;

-- ---- statement 828 ----
CREATE TABLE main.og_240_1787233512 AS SELECT *
FROM tmp_039_inclusion_attrition;

-- ---- statement 829 ----
SELECT * FROM og_240_1787233512 WHERE FALSE;

-- ---- statement 830 ----
SELECT *
FROM og_240_1787233512 q01
WHERE (0 = 1);

-- ---- statement 831 ----
CREATE TABLE main.tmp_039_inclusion_attrition AS SELECT *
FROM og_240_1787233512;

-- ---- statement 832 ----
DROP TABLE og_240_1787233512;

-- ---- statement 833 ----
CREATE TABLE main.og_241_1787233513 AS SELECT *
FROM tmp_039_inclusion_codelist;

-- ---- statement 834 ----
SELECT * FROM og_241_1787233513 WHERE FALSE;

-- ---- statement 835 ----
SELECT *
FROM og_241_1787233513 q01
WHERE (0 = 1);

-- ---- statement 836 ----
CREATE TABLE main.tmp_039_inclusion_codelist AS SELECT *
FROM og_241_1787233513;

-- ---- statement 837 ----
DROP TABLE og_241_1787233513;

-- ---- statement 838 ----
CREATE TABLE main.og_242_1787233513 AS SELECT *
FROM tmp_039_inclusion_set;

-- ---- statement 839 ----
SELECT * FROM og_242_1787233513 WHERE FALSE;

-- ---- statement 840 ----
SELECT *
FROM og_242_1787233513 q01
WHERE (0 = 1);

-- ---- statement 841 ----
CREATE TABLE main.tmp_039_inclusion_set AS SELECT *
FROM og_242_1787233513;

-- ---- statement 842 ----
DROP TABLE og_242_1787233513;

-- ---- statement 843 ----
CREATE  TABLE tmp_039_inclusion_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_bypvnpknsg;

-- ---- statement 844 ----
CREATE TABLE main.og_243_1787233513 AS SELECT *
FROM tmp_039_inclusion_codelist;

-- ---- statement 845 ----
SELECT * FROM og_243_1787233513 WHERE FALSE;

-- ---- statement 846 ----
SELECT *
FROM og_243_1787233513 q01
WHERE (0 = 1);

-- ---- statement 847 ----
CREATE TABLE main.tmp_039_inclusion_codelist AS SELECT *
FROM og_243_1787233513;

-- ---- statement 848 ----
DROP TABLE og_243_1787233513;

-- ---- statement 849 ----
SELECT * FROM og_244_1787233513 WHERE FALSE;

-- ---- statement 850 ----
CREATE  TABLE og_244_1787233513 AS SELECT #1 FROM _duckdb_write_view_lzsdytoijj;

-- ---- statement 851 ----
SELECT *
FROM og_244_1787233513 q01
WHERE (0 = 1);

-- ---- statement 852 ----
SELECT * FROM og_245_1787233513 WHERE FALSE;

-- ---- statement 853 ----
CREATE TEMPORARY TABLE 
og_245_1787233513 AS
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
INNER JOIN og_244_1787233513
  ON (concept_ancestor.ancestor_concept_id = og_244_1787233513.ancestor_concept_id)
LEFT JOIN concept
  ON (concept_ancestor.descendant_concept_id = concept.concept_id);

-- ---- statement 854 ----
SELECT *
FROM og_245_1787233513;

-- ---- statement 855 ----
DROP TABLE og_244_1787233513;

-- ---- statement 856 ----
SELECT * FROM og_246_1787233513 WHERE FALSE;

-- ---- statement 857 ----
CREATE  TABLE og_246_1787233513 AS SELECT #1 FROM _duckdb_write_view_kvzmziiyjw;

-- ---- statement 858 ----
SELECT *
FROM og_246_1787233513 q01
WHERE (0 = 1);

-- ---- statement 859 ----
SELECT * FROM og_247_1787233513 WHERE FALSE;

-- ---- statement 860 ----
CREATE TEMPORARY TABLE 
og_247_1787233513 AS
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
INNER JOIN og_246_1787233513
  ON (concept_ancestor.ancestor_concept_id = og_246_1787233513.ancestor_concept_id)
LEFT JOIN concept
  ON (concept_ancestor.descendant_concept_id = concept.concept_id);

-- ---- statement 861 ----
SELECT *
FROM og_247_1787233513;

-- ---- statement 862 ----
DROP TABLE og_246_1787233513;

-- ---- statement 863 ----
SELECT * FROM og_248_1787233513 WHERE FALSE;

-- ---- statement 864 ----
CREATE  TABLE og_248_1787233513 AS SELECT #1 FROM _duckdb_write_view_ydplktolcn;

-- ---- statement 865 ----
SELECT *
FROM og_248_1787233513 q01
WHERE (0 = 1);

-- ---- statement 866 ----
SELECT * FROM og_249_1787233513 WHERE FALSE;

-- ---- statement 867 ----
CREATE TEMPORARY TABLE 
og_249_1787233513 AS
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
INNER JOIN og_248_1787233513
  ON (concept_ancestor.ancestor_concept_id = og_248_1787233513.ancestor_concept_id)
LEFT JOIN concept
  ON (concept_ancestor.descendant_concept_id = concept.concept_id);

-- ---- statement 868 ----
SELECT *
FROM og_249_1787233513;

-- ---- statement 869 ----
DROP TABLE og_248_1787233513;

-- ---- statement 870 ----
SELECT * FROM og_250_1787233513 WHERE FALSE;

-- ---- statement 871 ----
CREATE  TABLE og_250_1787233513 AS SELECT #1,#2 FROM _duckdb_write_view_gsgfzjxzvm;

-- ---- statement 872 ----
SELECT *
FROM og_250_1787233513 q01
WHERE (0 = 1);

-- ---- statement 873 ----
SELECT * FROM og_251_1787233513 WHERE FALSE;

-- ---- statement 874 ----
CREATE TEMPORARY TABLE 
og_251_1787233513 AS
SELECT *
FROM og_250_1787233513;

-- ---- statement 875 ----
DROP TABLE og_250_1787233513;

-- ---- statement 876 ----
CREATE TABLE main.tmp_039_alt AS SELECT
  cohort_definition_id,
  person_id AS subject_id,
  drug_exposure_start_date AS cohort_start_date,
  drug_exposure_end_date AS cohort_end_date
FROM drug_exposure
INNER JOIN og_251_1787233513
  ON (drug_exposure.drug_concept_id = og_251_1787233513.drug_concept_id);

-- ---- statement 877 ----
SELECT * FROM tmp_039_alt WHERE FALSE;

-- ---- statement 878 ----
SELECT *
FROM tmp_039_alt q01
WHERE (0 = 1);

-- ---- statement 879 ----
SELECT COUNT(*) AS n
FROM tmp_039_alt;

-- ---- statement 880 ----
SELECT
  SUM(TRY_CAST((cohort_start_date IS NULL) AS INTEGER)) AS na_start,
  SUM(TRY_CAST((cohort_end_date IS NULL) AND NOT((cohort_start_date IS NULL)) AS INTEGER)) AS na_end,
  SUM(TRY_CAST(cohort_start_date > cohort_end_date AS INTEGER)) AS start_before_end
FROM tmp_039_alt;

-- ---- statement 881 ----
CREATE TABLE main.yxmhl_temp_table AS SELECT
  cohort_definition_id,
  subject_id,
  CASE WHEN (cohort_start_date < observation_period_start_date) THEN observation_period_start_date WHEN NOT (cohort_start_date < observation_period_start_date) THEN cohort_start_date END AS cohort_start_date,
  CASE WHEN (cohort_end_date > observation_period_end_date) THEN observation_period_end_date WHEN NOT (cohort_end_date > observation_period_end_date) THEN cohort_end_date END AS cohort_end_date,
  observation_period_id
FROM (
  SELECT
    LHS.*,
    observation_period_id,
    observation_period_start_date,
    observation_period_end_date
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        cohort_definition_id,
        subject_id,
        cohort_start_date,
        COALESCE(cohort_end_date, cohort_start_date) AS cohort_end_date
      FROM tmp_039_alt
      WHERE (NOT((cohort_start_date IS NULL)))
    ) q01
    WHERE (cohort_start_date <= cohort_end_date)
  ) LHS
  INNER JOIN observation_period
    ON (LHS.subject_id = observation_period.person_id)
) q01
WHERE
  (cohort_start_date <= observation_period_end_date) AND
  (cohort_end_date >= observation_period_start_date);

-- ---- statement 882 ----
SELECT * FROM yxmhl_temp_table WHERE FALSE;

-- ---- statement 883 ----
SELECT *
FROM yxmhl_temp_table q01
WHERE (0 = 1);

-- ---- statement 884 ----
DROP TABLE tmp_039_alt;

-- ---- statement 885 ----
CREATE TABLE main.tmp_039_alt AS SELECT *
FROM yxmhl_temp_table;

-- ---- statement 886 ----
DROP TABLE yxmhl_temp_table;

-- ---- statement 887 ----
SELECT COUNT(*) AS n
FROM (
  SELECT
    tmp_039_alt.*,
    1 AS number_exposures,
    TRY_CAST(DATEDIFF('day', cohort_start_date, cohort_end_date) AS INTEGER) + 1 AS days_prescribed
  FROM tmp_039_alt
) q01;

-- ---- statement 888 ----
CREATE TABLE main.ijgsc_temp_table AS SELECT
  cohort_definition_id,
  subject_id,
  observation_period_id,
  MIN(date_event) AS cohort_start_date,
  MAX(date_event) AS cohort_end_date,
  TRY_CAST(SUM(number_exposures) AS INTEGER) AS number_exposures,
  TRY_CAST(SUM(days_prescribed) AS INTEGER) AS days_prescribed
FROM (
  SELECT
    cohort_definition_id,
    subject_id,
    observation_period_id,
    date_event,
    number_exposures,
    days_prescribed,
    date_id,
    SUM(era_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id, era_id ROWS UNBOUNDED PRECEDING) AS era_id
  FROM (
    SELECT
      q01.*,
      CASE WHEN (SUM(date_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN (-1) WHEN NOT (SUM(date_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN 0 END AS era_id
    FROM (
      SELECT q01.*, -1.0 AS date_id
      FROM (
        SELECT
          cohort_definition_id,
          subject_id,
          observation_period_id,
          cohort_start_date AS date_event,
          1 AS number_exposures,
          TRY_CAST(DATEDIFF('day', cohort_start_date, cohort_end_date) AS INTEGER) + 1 AS days_prescribed
        FROM tmp_039_alt
      ) q01

      UNION ALL

      SELECT q01.*, 0 AS number_exposures, 0 AS days_prescribed, 1.0 AS date_id
      FROM (
        SELECT
          cohort_definition_id,
          subject_id,
          observation_period_id,
          cohort_end_date AS date_event
        FROM tmp_039_alt
      ) q01
    ) q01
  ) q01
) q01
GROUP BY cohort_definition_id, subject_id, observation_period_id, era_id;

-- ---- statement 889 ----
SELECT * FROM ijgsc_temp_table WHERE FALSE;

-- ---- statement 890 ----
SELECT *
FROM ijgsc_temp_table q01
WHERE (0 = 1);

-- ---- statement 891 ----
CREATE TABLE main.tmp_039_alt AS SELECT *
FROM ijgsc_temp_table;

-- ---- statement 892 ----
DROP TABLE ijgsc_temp_table;

-- ---- statement 893 ----
SELECT * FROM tmp_039_alt_set WHERE FALSE;

-- ---- statement 894 ----
CREATE  TABLE tmp_039_alt_set AS SELECT #1,#2,#3 FROM _duckdb_write_view_crcdhuudcb;

-- ---- statement 895 ----
SELECT *
FROM tmp_039_alt_set q02
WHERE (0 = 1);

-- ---- statement 896 ----
SELECT
  cohort_definition_id,
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM tmp_039_alt
GROUP BY cohort_definition_id;

-- ---- statement 897 ----
SELECT cohort_definition_id
FROM tmp_039_alt_set;

-- ---- statement 898 ----
SELECT * FROM tmp_039_alt_attrition WHERE FALSE;

-- ---- statement 899 ----
CREATE  TABLE tmp_039_alt_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_djonjzcjcz;

-- ---- statement 900 ----
SELECT *
FROM tmp_039_alt_attrition q01
WHERE (0 = 1);

-- ---- statement 901 ----
SELECT * FROM tmp_039_alt_codelist WHERE FALSE;

-- ---- statement 902 ----
CREATE  TABLE tmp_039_alt_codelist AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_erojiuameb;

-- ---- statement 903 ----
SELECT *
FROM tmp_039_alt_codelist q02
WHERE (0 = 1);

-- ---- statement 904 ----
SELECT tmp_039_alt.*
FROM tmp_039_alt
LIMIT 1;

-- ---- statement 905 ----
SELECT *
FROM tmp_039_alt_set;

-- ---- statement 906 ----
SELECT *
FROM tmp_039_alt_attrition;

-- ---- statement 907 ----
SELECT *
FROM tmp_039_alt_codelist;

-- ---- statement 908 ----
SELECT codelist_type
FROM tmp_039_alt_codelist;

-- ---- statement 909 ----
SELECT DISTINCT cohort_definition_id
FROM tmp_039_alt;

-- ---- statement 910 ----
SELECT DISTINCT cohort_definition_id
FROM tmp_039_alt_set;

-- ---- statement 911 ----
SELECT DISTINCT cohort_definition_id
FROM tmp_039_alt_attrition;

-- ---- statement 912 ----
SELECT DISTINCT cohort_definition_id
FROM tmp_039_alt_codelist;

-- ---- statement 913 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN (cohort_end_date < cohort_start_date) THEN 1 WHEN NOT (cohort_end_date < cohort_start_date) THEN 0 END AS end_before_start
  FROM tmp_039_alt
) q01
WHERE (end_before_start = 1);

-- ---- statement 914 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN (cohort_end_date >= next_cohort_start_date) THEN 1 WHEN NOT (cohort_end_date >= next_cohort_start_date) THEN 0 END AS overlap
  FROM (
    SELECT
      tmp_039_alt.*,
      LEAD(cohort_start_date, 1, NULL) OVER (PARTITION BY cohort_definition_id, subject_id ORDER BY cohort_start_date) AS next_cohort_start_date
    FROM tmp_039_alt
  ) q01
) q01
WHERE (overlap = 1);

-- ---- statement 915 ----
SELECT q01.*
FROM (
  SELECT
    subject_id,
    CASE WHEN ((cohort_definition_id IS NULL) OR (subject_id IS NULL) OR (cohort_start_date IS NULL) OR (cohort_end_date IS NULL)) THEN 1 WHEN NOT ((cohort_definition_id IS NULL) OR (subject_id IS NULL) OR (cohort_start_date IS NULL) OR (cohort_end_date IS NULL)) THEN 0 END AS missing
  FROM tmp_039_alt
) q01
WHERE (missing = 1);

-- ---- statement 916 ----
SELECT COUNT(*) AS n
FROM (
  SELECT tmp_039_alt.*
  FROM tmp_039_alt
  WHERE NOT EXISTS (
    SELECT 1 FROM (
    SELECT
      cohort_definition_id,
      subject_id,
      cohort_start_date,
      cohort_end_date,
      observation_period_start_date,
      observation_period_end_date
    FROM tmp_039_alt
    INNER JOIN observation_period
      ON (tmp_039_alt.subject_id = observation_period.person_id)
) RHS
    WHERE
      (tmp_039_alt.cohort_definition_id = RHS.cohort_definition_id) AND
      (tmp_039_alt.subject_id = RHS.subject_id) AND
      (tmp_039_alt.cohort_start_date = RHS.cohort_start_date) AND
      (tmp_039_alt.cohort_end_date = RHS.cohort_end_date) AND
      (RHS.cohort_start_date >= RHS.observation_period_start_date AND RHS.cohort_start_date <= RHS.observation_period_end_date AND RHS.cohort_end_date >= RHS.observation_period_start_date AND RHS.cohort_end_date <= RHS.observation_period_end_date)
  )
) q01;

-- ---- statement 917 ----
SELECT COUNT(*) AS n
FROM (
  SELECT
    cohort_definition_id,
    subject_id,
    cohort_start_date,
    cohort_end_date,
    observation_period_id,
    number_exposures,
    days_prescribed
  FROM tmp_039_alt
) q01;

-- ---- statement 918 ----
CREATE TABLE main.hnljw_temp_table AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  TRY_CAST(DATE_ADD(cohort_end_date, INTERVAL (-1) day) AS DATE) AS cohort_end_date
FROM (
  SELECT
    cohort_definition_id,
    subject_id,
    observation_period_id,
    era_id,
    MIN(date_event) AS cohort_start_date,
    MAX(date_event) AS cohort_end_date
  FROM (
    SELECT
      cohort_definition_id,
      subject_id,
      observation_period_id,
      date_event,
      date_id,
      SUM(era_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id, era_id ROWS UNBOUNDED PRECEDING) AS era_id
    FROM (
      SELECT
        q01.*,
        CASE WHEN (SUM(date_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN (-1) WHEN NOT (SUM(date_id) OVER (PARTITION BY cohort_definition_id, subject_id, observation_period_id ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN 0 END AS era_id
      FROM (
        SELECT q01.*, -1.0 AS date_id
        FROM (
          SELECT
            cohort_definition_id,
            subject_id,
            observation_period_id,
            cohort_start_date AS date_event
          FROM tmp_039_alt
        ) q01

        UNION ALL

        SELECT
          cohort_definition_id,
          subject_id,
          observation_period_id,
          TRY_CAST(DATE_ADD(date_event, INTERVAL (1) day) AS DATE) AS date_event,
          date_id
        FROM (
          SELECT q01.*, 1.0 AS date_id
          FROM (
            SELECT
              cohort_definition_id,
              subject_id,
              observation_period_id,
              cohort_end_date AS date_event
            FROM tmp_039_alt
          ) q01
        ) q01
      ) q01
    ) q01
  ) q01
  GROUP BY cohort_definition_id, subject_id, observation_period_id, era_id
) q01;

-- ---- statement 919 ----
SELECT * FROM hnljw_temp_table WHERE FALSE;

-- ---- statement 920 ----
SELECT *
FROM hnljw_temp_table q01
WHERE (0 = 1);

-- ---- statement 921 ----
CREATE TABLE main.tmp_039_alt AS SELECT *
FROM hnljw_temp_table;

-- ---- statement 922 ----
DROP TABLE hnljw_temp_table;

-- ---- statement 923 ----
SELECT
  cohort_definition_id,
  COUNT(*) AS number_records,
  COUNT(DISTINCT row(subject_id)) AS number_subjects
FROM (
  SELECT tmp_039_alt.*
  FROM tmp_039_alt
  WHERE (cohort_definition_id IN (1, 2, 3))
) q01
GROUP BY cohort_definition_id;

-- ---- statement 924 ----
SELECT cohort_name
FROM tmp_039_alt_set;

-- ---- statement 925 ----
SELECT tmp_039_alt_set.*
FROM tmp_039_alt_set
LIMIT 1;

-- ---- statement 926 ----
CREATE TABLE main.og_252_1787233514 AS SELECT *
FROM tmp_039_alt_set;

-- ---- statement 927 ----
SELECT * FROM og_252_1787233514 WHERE FALSE;

-- ---- statement 928 ----
SELECT *
FROM og_252_1787233514 q01
WHERE (0 = 1);

-- ---- statement 929 ----
DROP TABLE tmp_039_alt_set;

-- ---- statement 930 ----
CREATE TABLE main.tmp_039_alt_set AS SELECT *
FROM og_252_1787233514;

-- ---- statement 931 ----
SELECT *
FROM tmp_039_alt_set q01
WHERE (0 = 1);

-- ---- statement 932 ----
DROP TABLE og_252_1787233514;

-- ---- statement 933 ----
DROP TABLE tmp_039_alt_attrition;

-- ---- statement 934 ----
CREATE  TABLE tmp_039_alt_attrition AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_zgvwxmycor;

-- ---- statement 935 ----
SELECT *
FROM tmp_039_alt_attrition q02
WHERE (0 = 1);

-- ---- statement 936 ----
SELECT tmp_039_alt_codelist.*
FROM tmp_039_alt_codelist
LIMIT 1;

-- ---- statement 937 ----
CREATE TABLE main.og_253_1787233514 AS SELECT *
FROM tmp_039_alt_codelist;

-- ---- statement 938 ----
SELECT * FROM og_253_1787233514 WHERE FALSE;

-- ---- statement 939 ----
SELECT *
FROM og_253_1787233514 q01
WHERE (0 = 1);

-- ---- statement 940 ----
DROP TABLE tmp_039_alt_codelist;

-- ---- statement 941 ----
CREATE TABLE main.tmp_039_alt_codelist AS SELECT *
FROM og_253_1787233514;

-- ---- statement 942 ----
SELECT *
FROM tmp_039_alt_codelist q01
WHERE (0 = 1);

-- ---- statement 943 ----
DROP TABLE og_253_1787233514;

-- ---- statement 944 ----
CREATE  TABLE tmp_039_alt_set AS SELECT #1,#2,#3,#4,#5,#6,#7,#8 FROM _duckdb_write_view_stqpxkydmz;

-- ---- statement 945 ----
SELECT tmp_039_alt_attrition.*
FROM tmp_039_alt_attrition
LIMIT 1;

-- ---- statement 946 ----
CREATE TABLE main.og_254_1787233514 AS SELECT *
FROM tmp_039_alt_attrition;

-- ---- statement 947 ----
SELECT * FROM og_254_1787233514 WHERE FALSE;

-- ---- statement 948 ----
SELECT *
FROM og_254_1787233514 q01
WHERE (0 = 1);

-- ---- statement 949 ----
CREATE TABLE main.tmp_039_alt_attrition AS SELECT *
FROM og_254_1787233514;

-- ---- statement 950 ----
DROP TABLE og_254_1787233514;

-- ---- statement 951 ----
CREATE TABLE main.og_255_1787233514 AS SELECT *
FROM tmp_039_alt_codelist;

-- ---- statement 952 ----
SELECT * FROM og_255_1787233514 WHERE FALSE;

-- ---- statement 953 ----
SELECT *
FROM og_255_1787233514 q01
WHERE (0 = 1);

-- ---- statement 954 ----
CREATE TABLE main.tmp_039_alt_codelist AS SELECT *
FROM og_255_1787233514;

-- ---- statement 955 ----
DROP TABLE og_255_1787233514;

-- ---- statement 956 ----
SELECT COUNT(*) AS n
FROM (
  SELECT tmp_039_alt.*
  FROM tmp_039_alt
  WHERE NOT EXISTS (
    SELECT 1 FROM (
    SELECT
      tmp_039_alt.*,
      observation_period_start_date,
      observation_period_end_date
    FROM tmp_039_alt
    INNER JOIN observation_period
      ON (tmp_039_alt.subject_id = observation_period.person_id)
) RHS
    WHERE
      (tmp_039_alt.cohort_definition_id = RHS.cohort_definition_id) AND
      (tmp_039_alt.subject_id = RHS.subject_id) AND
      (tmp_039_alt.cohort_start_date = RHS.cohort_start_date) AND
      (tmp_039_alt.cohort_end_date = RHS.cohort_end_date) AND
      (RHS.cohort_start_date >= RHS.observation_period_start_date AND RHS.cohort_start_date <= RHS.observation_period_end_date AND RHS.cohort_end_date >= RHS.observation_period_start_date AND RHS.cohort_end_date <= RHS.observation_period_end_date)
  )
) q01;

-- ---- statement 957 ----
SELECT * FROM tmp_040_og_256_1787233514 WHERE FALSE;

-- ---- statement 958 ----
CREATE  TABLE tmp_040_og_256_1787233514 AS SELECT #1,#2 FROM _duckdb_write_view_prmaqoujcq;

-- ---- statement 959 ----
SELECT *
FROM tmp_040_og_256_1787233514 q01
WHERE (0 = 1);

-- ---- statement 960 ----
SELECT cohort_start_date
FROM (
  SELECT DISTINCT q01.*
  FROM (
    SELECT subject_id, cohort_start_date, cohort_end_date
    FROM (
      SELECT
        cohort_definition_id,
        subject_id,
        cohort_start_date,
        cohort_end_date
      FROM tmp_039_main
      WHERE (cohort_definition_id IN (1))
    ) LHS
    LEFT JOIN tmp_039_main_set
      ON (LHS.cohort_definition_id = tmp_039_main_set.cohort_definition_id)
  ) q01
) q01
LIMIT 1;

-- ---- statement 961 ----
CREATE TABLE main.og_258_1787233514 AS SELECT DISTINCT subject_id, cohort_start_date
FROM (
  SELECT DISTINCT q01.*
  FROM (
    SELECT subject_id, cohort_start_date, cohort_end_date
    FROM (
      SELECT
        cohort_definition_id,
        subject_id,
        cohort_start_date,
        cohort_end_date
      FROM tmp_039_main
      WHERE (cohort_definition_id IN (1))
    ) LHS
    LEFT JOIN tmp_039_main_set
      ON (LHS.cohort_definition_id = tmp_039_main_set.cohort_definition_id)
  ) q01
) q01;

-- ---- statement 962 ----
SELECT * FROM og_258_1787233514 WHERE FALSE;

-- ---- statement 963 ----
SELECT *
FROM og_258_1787233514 q01
WHERE (0 = 1);

-- ---- statement 964 ----
CREATE TABLE main.jcvmg_temp_table AS SELECT subject_id, cohort_start_date, end_date AS id_avn
FROM (
  SELECT
    og_258_1787233514.*,
    observation_period_start_date AS start_date,
    observation_period_end_date AS end_date
  FROM og_258_1787233514
  INNER JOIN observation_period
    ON (og_258_1787233514.subject_id = observation_period.person_id)
) q01
WHERE (start_date <= cohort_start_date AND end_date >= cohort_start_date);

-- ---- statement 965 ----
SELECT * FROM jcvmg_temp_table WHERE FALSE;

-- ---- statement 966 ----
SELECT *
FROM jcvmg_temp_table q01
WHERE (0 = 1);

-- ---- statement 967 ----
DROP TABLE og_258_1787233514;

-- ---- statement 968 ----
CREATE TABLE main.og_258_1787233514 AS SELECT *
FROM jcvmg_temp_table;

-- ---- statement 969 ----
DROP TABLE jcvmg_temp_table;

-- ---- statement 970 ----
CREATE TABLE main.tmp_040_og_257_1787233514 AS SELECT LHS.*, id_avn
FROM (
  SELECT DISTINCT q01.*
  FROM (
    SELECT subject_id, cohort_start_date, cohort_end_date
    FROM (
      SELECT
        cohort_definition_id,
        subject_id,
        cohort_start_date,
        cohort_end_date
      FROM tmp_039_main
      WHERE (cohort_definition_id IN (1))
    ) LHS
    LEFT JOIN tmp_039_main_set
      ON (LHS.cohort_definition_id = tmp_039_main_set.cohort_definition_id)
  ) q01
) LHS
LEFT JOIN og_258_1787233514
  ON (
    LHS.subject_id = og_258_1787233514.subject_id AND
    LHS.cohort_start_date = og_258_1787233514.cohort_start_date
  );

-- ---- statement 971 ----
SELECT * FROM tmp_040_og_257_1787233514 WHERE FALSE;

-- ---- statement 972 ----
SELECT *
FROM tmp_040_og_257_1787233514 q01
WHERE (0 = 1);

-- ---- statement 973 ----
CREATE TABLE main.tmp_040_og_259_1787233514 AS SELECT q01.*
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    cohort_end_date,
    drug_exposure_start_date,
    CASE WHEN ((drug_exposure_end_date IS NULL)) THEN drug_exposure_start_date WHEN NOT ((drug_exposure_end_date IS NULL)) THEN drug_exposure_end_date END AS drug_exposure_end_date,
    quantity,
    drug_concept_id,
    concept_name
  FROM (
    SELECT
      LHS.*,
      drug_exposure_start_date,
      drug_exposure_end_date,
      quantity,
      drug_concept_id,
      concept_name
    FROM (
      SELECT
        subject_id,
        cohort_start_date,
        CASE WHEN ((cohort_end_date IS NULL)) THEN id_avn WHEN NOT ((cohort_end_date IS NULL)) THEN cohort_end_date END AS cohort_end_date
      FROM tmp_040_og_257_1787233514
    ) LHS
    INNER JOIN (
      SELECT
        person_id AS subject_id,
        drug_exposure_start_date,
        drug_exposure_end_date,
        quantity,
        drug_exposure.drug_concept_id AS drug_concept_id,
        concept_name
      FROM drug_exposure
      INNER JOIN tmp_040_og_256_1787233514
        ON (drug_exposure.drug_concept_id = tmp_040_og_256_1787233514.drug_concept_id)
    ) RHS
      ON (LHS.subject_id = RHS.subject_id)
  ) q01
) q01
WHERE
  (drug_exposure_start_date <= drug_exposure_end_date) AND
  (drug_exposure_start_date >= cohort_start_date AND drug_exposure_start_date <= cohort_end_date);

-- ---- statement 974 ----
SELECT * FROM tmp_040_og_259_1787233514 WHERE FALSE;

-- ---- statement 975 ----
SELECT *
FROM tmp_040_og_259_1787233514 q01
WHERE (0 = 1);

-- ---- statement 976 ----
SELECT DISTINCT concept_name
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    cohort_end_date,
    concept_name,
    TRY_CAST(COUNT(*) AS INTEGER) AS number_exposures,
    MIN(drug_exposure_start_date) AS time_to_exposure,
    TRY_CAST(SUM(quantity) AS DOUBLE) AS cumulative_quantity
  FROM tmp_040_og_259_1787233514
  GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name
) q01;

-- ---- statement 977 ----
SELECT * FROM og_260_1787233515 WHERE FALSE;

-- ---- statement 978 ----
CREATE TEMPORARY TABLE 
og_260_1787233515 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  cohort_name,
  COALESCE(number_exposures_xxid1xx, 0) AS number_exposures_xxid1xx,
  time_to_exposure_xxid1xx,
  COALESCE(cumulative_quantity_xxid1xx, 0) AS cumulative_quantity_xxid1xx
FROM (
  SELECT
    "...1".*,
    cohort_name,
    number_exposures_xxid1xx,
    time_to_exposure_xxid1xx,
    cumulative_quantity_xxid1xx
  FROM (
    SELECT cohort_definition_id, subject_id, cohort_start_date, cohort_end_date
    FROM tmp_039_main
    WHERE (cohort_definition_id IN (1))
  ) "...1"
  LEFT JOIN tmp_039_main_set
    ON ("...1".cohort_definition_id = tmp_039_main_set.cohort_definition_id)
  LEFT JOIN (
    SELECT
      subject_id,
      cohort_start_date,
      cohort_end_date,
      MAX(CASE WHEN (concept_name = 'xxid1xx') THEN number_exposures END) AS number_exposures_xxid1xx,
      MAX(CASE WHEN (concept_name = 'xxid1xx') THEN time_to_exposure END) AS time_to_exposure_xxid1xx,
      MAX(CASE WHEN (concept_name = 'xxid1xx') THEN cumulative_quantity END) AS cumulative_quantity_xxid1xx
    FROM (
      SELECT
        subject_id,
        cohort_start_date,
        cohort_end_date,
        concept_name,
        number_exposures,
        CASE WHEN (time_to_exposure <= cohort_start_date) THEN 0 WHEN NOT (time_to_exposure <= cohort_start_date) THEN (TRY_CAST(DATEDIFF('day', cohort_start_date, time_to_exposure) AS INTEGER)) END AS time_to_exposure,
        cumulative_quantity
      FROM (
        SELECT
          subject_id,
          cohort_start_date,
          cohort_end_date,
          concept_name,
          TRY_CAST(COUNT(*) AS INTEGER) AS number_exposures,
          MIN(drug_exposure_start_date) AS time_to_exposure,
          TRY_CAST(SUM(quantity) AS DOUBLE) AS cumulative_quantity
        FROM tmp_040_og_259_1787233514
        GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name
      ) q01
    ) q01
    GROUP BY subject_id, cohort_start_date, cohort_end_date
  ) "...3"
    ON (
      "...1".subject_id = "...3".subject_id AND
      "...1".cohort_start_date = "...3".cohort_start_date AND
      "...1".cohort_end_date = "...3".cohort_end_date
    )
) q01;

-- ---- statement 979 ----
SELECT DISTINCT concept_name
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    cohort_end_date,
    drug_exposure_start_date,
    drug_exposure_end_date,
    quantity,
    drug_concept_id,
    concept_name
  FROM (
    SELECT
      tmp_040_og_259_1787233514.*,
      MIN(drug_exposure_start_date) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name) AS col01
    FROM tmp_040_og_259_1787233514
  ) q01
  WHERE (drug_exposure_start_date = col01)
) q01
GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name;

-- ---- statement 980 ----
SELECT * FROM og_261_1787233515 WHERE FALSE;

-- ---- statement 981 ----
CREATE TEMPORARY TABLE 
og_261_1787233515 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  cohort_name,
  number_exposures_xxid1xx,
  time_to_exposure_xxid1xx,
  cumulative_quantity_xxid1xx,
  COALESCE(initial_quantity_xxid1xx, 0) AS initial_quantity_xxid1xx,
  initial_exposure_duration_xxid1xx
FROM (
  SELECT
    og_260_1787233515.*,
    initial_quantity_xxid1xx,
    initial_exposure_duration_xxid1xx
  FROM og_260_1787233515
  LEFT JOIN (
    SELECT
      subject_id,
      cohort_start_date,
      cohort_end_date,
      MAX(CASE WHEN (concept_name = 'xxid1xx') THEN initial_quantity END) AS initial_quantity_xxid1xx,
      MAX(CASE WHEN (concept_name = 'xxid1xx') THEN initial_exposure_duration END) AS initial_exposure_duration_xxid1xx
    FROM (
      SELECT
        subject_id,
        cohort_start_date,
        cohort_end_date,
        concept_name,
        TRY_CAST(SUM(quantity) AS DOUBLE) AS initial_quantity,
        MAX(TRY_CAST(DATEDIFF('day', drug_exposure_start_date, drug_exposure_end_date) AS INTEGER) + 1) AS initial_exposure_duration
      FROM (
        SELECT
          subject_id,
          cohort_start_date,
          cohort_end_date,
          drug_exposure_start_date,
          drug_exposure_end_date,
          quantity,
          drug_concept_id,
          concept_name
        FROM (
          SELECT
            tmp_040_og_259_1787233514.*,
            MIN(drug_exposure_start_date) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name) AS col01
          FROM tmp_040_og_259_1787233514
        ) q01
        WHERE (drug_exposure_start_date = col01)
      ) q01
      GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name
    ) q01
    GROUP BY subject_id, cohort_start_date, cohort_end_date
  ) RHS
    ON (
      og_260_1787233515.subject_id = RHS.subject_id AND
      og_260_1787233515.cohort_start_date = RHS.cohort_start_date AND
      og_260_1787233515.cohort_end_date = RHS.cohort_end_date
    )
) q01;

-- ---- statement 982 ----
SELECT COUNT(*) AS n
FROM tmp_040_og_259_1787233514;

-- ---- statement 983 ----
SELECT DISTINCT concept_name
FROM (
  SELECT
    q01.*,
    TRY_CAST(DATEDIFF('day', drug_exposure_start_date, drug_exposure_end_date) AS INTEGER) + 1 AS exposed_time
  FROM (
    SELECT
      subject_id,
      cohort_start_date,
      cohort_end_date,
      concept_name,
      CASE WHEN (drug_exposure_start_date <= cohort_start_date) THEN cohort_start_date WHEN NOT (drug_exposure_start_date <= cohort_start_date) THEN drug_exposure_start_date END AS drug_exposure_start_date,
      CASE WHEN (drug_exposure_end_date >= cohort_end_date) THEN cohort_end_date WHEN NOT (drug_exposure_end_date >= cohort_end_date) THEN drug_exposure_end_date END AS drug_exposure_end_date
    FROM (
      SELECT
        subject_id,
        cohort_start_date,
        cohort_end_date,
        concept_name,
        drug_exposure_start_date,
        TRY_CAST(DATE_ADD(drug_exposure_end_date, INTERVAL (-30) day) AS DATE) AS drug_exposure_end_date
      FROM (
        SELECT
          subject_id,
          cohort_start_date,
          cohort_end_date,
          concept_name,
          era_id,
          MIN(date_event) AS drug_exposure_start_date,
          MAX(date_event) AS drug_exposure_end_date
        FROM (
          SELECT
            subject_id,
            cohort_start_date,
            cohort_end_date,
            concept_name,
            date_event,
            date_id,
            SUM(era_id) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name ORDER BY date_event, date_id, era_id ROWS UNBOUNDED PRECEDING) AS era_id
          FROM (
            SELECT
              q01.*,
              CASE WHEN (SUM(date_id) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN (-1) WHEN NOT (SUM(date_id) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN 0 END AS era_id
            FROM (
              SELECT q01.*, -1.0 AS date_id
              FROM (
                SELECT
                  subject_id,
                  cohort_start_date,
                  cohort_end_date,
                  concept_name,
                  drug_exposure_start_date AS date_event
                FROM tmp_040_og_259_1787233514
              ) q01

              UNION ALL

              SELECT
                subject_id,
                cohort_start_date,
                cohort_end_date,
                concept_name,
                TRY_CAST(DATE_ADD(date_event, INTERVAL (30) day) AS DATE) AS date_event,
                date_id
              FROM (
                SELECT q01.*, 1.0 AS date_id
                FROM (
                  SELECT
                    subject_id,
                    cohort_start_date,
                    cohort_end_date,
                    concept_name,
                    drug_exposure_end_date AS date_event
                  FROM tmp_040_og_259_1787233514
                ) q01
              ) q01
            ) q01
          ) q01
        ) q01
        GROUP BY
          subject_id,
          cohort_start_date,
          cohort_end_date,
          concept_name,
          era_id
      ) q01
    ) q01
  ) q01
) q01
GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name;

-- ---- statement 984 ----
SELECT * FROM og_262_1787233515 WHERE FALSE;

-- ---- statement 985 ----
CREATE TEMPORARY TABLE 
og_262_1787233515 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  cohort_name,
  number_exposures_xxid1xx,
  time_to_exposure_xxid1xx,
  cumulative_quantity_xxid1xx,
  initial_quantity_xxid1xx,
  initial_exposure_duration_xxid1xx,
  COALESCE(number_eras_xxid1xx, 0) AS number_eras_xxid1xx,
  COALESCE(days_exposed_xxid1xx, 0) AS days_exposed_xxid1xx
FROM (
  SELECT og_261_1787233515.*, number_eras_xxid1xx, days_exposed_xxid1xx
  FROM og_261_1787233515
  LEFT JOIN (
    SELECT
      subject_id,
      cohort_start_date,
      cohort_end_date,
      MAX(CASE WHEN (concept_name = 'xxid1xx') THEN number_eras END) AS number_eras_xxid1xx,
      MAX(CASE WHEN (concept_name = 'xxid1xx') THEN days_exposed END) AS days_exposed_xxid1xx
    FROM (
      SELECT
        subject_id,
        cohort_start_date,
        cohort_end_date,
        concept_name,
        TRY_CAST(COUNT(*) AS INTEGER) AS number_eras,
        TRY_CAST(SUM(exposed_time) AS INTEGER) AS days_exposed
      FROM (
        SELECT
          q01.*,
          TRY_CAST(DATEDIFF('day', drug_exposure_start_date, drug_exposure_end_date) AS INTEGER) + 1 AS exposed_time
        FROM (
          SELECT
            subject_id,
            cohort_start_date,
            cohort_end_date,
            concept_name,
            CASE WHEN (drug_exposure_start_date <= cohort_start_date) THEN cohort_start_date WHEN NOT (drug_exposure_start_date <= cohort_start_date) THEN drug_exposure_start_date END AS drug_exposure_start_date,
            CASE WHEN (drug_exposure_end_date >= cohort_end_date) THEN cohort_end_date WHEN NOT (drug_exposure_end_date >= cohort_end_date) THEN drug_exposure_end_date END AS drug_exposure_end_date
          FROM (
            SELECT
              subject_id,
              cohort_start_date,
              cohort_end_date,
              concept_name,
              drug_exposure_start_date,
              TRY_CAST(DATE_ADD(drug_exposure_end_date, INTERVAL (-30) day) AS DATE) AS drug_exposure_end_date
            FROM (
              SELECT
                subject_id,
                cohort_start_date,
                cohort_end_date,
                concept_name,
                era_id,
                MIN(date_event) AS drug_exposure_start_date,
                MAX(date_event) AS drug_exposure_end_date
              FROM (
                SELECT
                  subject_id,
                  cohort_start_date,
                  cohort_end_date,
                  concept_name,
                  date_event,
                  date_id,
                  SUM(era_id) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name ORDER BY date_event, date_id, era_id ROWS UNBOUNDED PRECEDING) AS era_id
                FROM (
                  SELECT
                    q01.*,
                    CASE WHEN (SUM(date_id) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN (-1) WHEN NOT (SUM(date_id) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name ORDER BY date_event, date_id ROWS UNBOUNDED PRECEDING) = -1.0 AND date_id = -1.0) THEN 0 END AS era_id
                  FROM (
                    SELECT q01.*, -1.0 AS date_id
                    FROM (
                      SELECT
                        subject_id,
                        cohort_start_date,
                        cohort_end_date,
                        concept_name,
                        drug_exposure_start_date AS date_event
                      FROM tmp_040_og_259_1787233514
                    ) q01

                    UNION ALL

                    SELECT
                      subject_id,
                      cohort_start_date,
                      cohort_end_date,
                      concept_name,
                      TRY_CAST(DATE_ADD(date_event, INTERVAL (30) day) AS DATE) AS date_event,
                      date_id
                    FROM (
                      SELECT q01.*, 1.0 AS date_id
                      FROM (
                        SELECT
                          subject_id,
                          cohort_start_date,
                          cohort_end_date,
                          concept_name,
                          drug_exposure_end_date AS date_event
                        FROM tmp_040_og_259_1787233514
                      ) q01
                    ) q01
                  ) q01
                ) q01
              ) q01
              GROUP BY
                subject_id,
                cohort_start_date,
                cohort_end_date,
                concept_name,
                era_id
            ) q01
          ) q01
        ) q01
      ) q01
      GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name
    ) q01
    GROUP BY subject_id, cohort_start_date, cohort_end_date
  ) RHS
    ON (
      og_261_1787233515.subject_id = RHS.subject_id AND
      og_261_1787233515.cohort_start_date = RHS.cohort_start_date AND
      og_261_1787233515.cohort_end_date = RHS.cohort_end_date
    )
) q01;

-- ---- statement 986 ----
CREATE TABLE main.tmp_040_og_263_1787233515 AS SELECT
  subject_id,
  cohort_start_date,
  cohort_end_date,
  drug_exposure_start_date,
  drug_exposure_end_date,
  quantity,
  drug_concept_id,
  concept_name,
  TRY_CAST(DATEDIFF('day', start_contribution, end_contribution) AS INTEGER) + 1 AS exposure_duration
FROM (
  SELECT
    tmp_040_og_259_1787233514.*,
    CASE WHEN (cohort_start_date <= drug_exposure_start_date) THEN drug_exposure_start_date WHEN NOT (cohort_start_date <= drug_exposure_start_date) THEN cohort_start_date END AS start_contribution,
    CASE WHEN (cohort_end_date >= drug_exposure_end_date) THEN drug_exposure_end_date WHEN NOT (cohort_end_date >= drug_exposure_end_date) THEN cohort_end_date END AS end_contribution
  FROM tmp_040_og_259_1787233514
) q01;

-- ---- statement 987 ----
SELECT * FROM tmp_040_og_263_1787233515 WHERE FALSE;

-- ---- statement 988 ----
SELECT *
FROM tmp_040_og_263_1787233515 q01
WHERE (0 = 1);

-- ---- statement 989 ----
SELECT DISTINCT concept_name
FROM tmp_040_og_263_1787233515
GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name;

-- ---- statement 990 ----
SELECT * FROM og_264_1787233515 WHERE FALSE;

-- ---- statement 991 ----
CREATE TEMPORARY TABLE 
og_264_1787233515 AS
SELECT
  cohort_definition_id,
  subject_id,
  cohort_start_date,
  cohort_end_date,
  cohort_name,
  number_exposures_xxid1xx,
  time_to_exposure_xxid1xx,
  cumulative_quantity_xxid1xx,
  initial_quantity_xxid1xx,
  initial_exposure_duration_xxid1xx,
  number_eras_xxid1xx,
  days_exposed_xxid1xx,
  COALESCE(days_prescribed_xxid1xx, 0) AS days_prescribed_xxid1xx
FROM (
  SELECT og_262_1787233515.*, days_prescribed_xxid1xx
  FROM og_262_1787233515
  LEFT JOIN (
    SELECT
      subject_id,
      cohort_start_date,
      cohort_end_date,
      MAX(CASE WHEN (concept_name = 'xxid1xx') THEN days_prescribed END) AS days_prescribed_xxid1xx
    FROM (
      SELECT
        subject_id,
        cohort_start_date,
        cohort_end_date,
        concept_name,
        TRY_CAST(SUM(exposure_duration) AS INTEGER) AS days_prescribed
      FROM tmp_040_og_263_1787233515
      GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name
    ) q01
    GROUP BY subject_id, cohort_start_date, cohort_end_date
  ) RHS
    ON (
      og_262_1787233515.subject_id = RHS.subject_id AND
      og_262_1787233515.cohort_start_date = RHS.cohort_start_date AND
      og_262_1787233515.cohort_end_date = RHS.cohort_end_date
    )
) q01;

-- ---- statement 992 ----
SELECT * FROM tmp_042_og_267_1787233515 WHERE FALSE;

-- ---- statement 993 ----
CREATE  TABLE tmp_042_og_267_1787233515 AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9 FROM _duckdb_write_view_jgvnksxgdp;

-- ---- statement 994 ----
SELECT *
FROM tmp_042_og_267_1787233515 q01
WHERE (0 = 1);

-- ---- statement 995 ----
SELECT * FROM og_268_1787233516 WHERE FALSE;

-- ---- statement 996 ----
CREATE TEMPORARY TABLE 
og_268_1787233516 AS
SELECT *
FROM tmp_042_og_267_1787233515;

-- ---- statement 997 ----
DROP TABLE tmp_042_og_267_1787233515;

-- ---- statement 998 ----
CREATE TABLE main.tmp_041_og_266_1787233515 AS SELECT
  drug_concept_id,
  drug_exposure_start_date,
  drug_exposure_end_date,
  quantity,
  CASE
WHEN ((quantity IS NULL)) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (quantity <= 0.0) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (days_exposed <= 0.0) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (denominator_value <= 0.0) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (numerator_value <= 0.0) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (amount_value <= 0.0) THEN (TRY_CAST(NULL AS DOUBLE))
WHEN (formula_name = 'concentration formulation') THEN ((numerator_value * quantity) / days_exposed)
WHEN (formula_name = 'fixed amount formulation') THEN ((amount_value * quantity) / days_exposed)
WHEN (formula_name = 'time based with denominator' AND denominator_value > 24.0) THEN ((numerator_value * 24.0) / denominator_value)
WHEN (formula_name = 'time based with denominator' AND denominator_value <= 24.0) THEN numerator_value
WHEN (formula_name = 'time based no denominator') THEN (numerator_value * 24.0)
ELSE TRY_CAST(NULL AS DOUBLE)
END AS daily_dose,
  unit
FROM (
  SELECT
    drug_concept_id,
    drug_exposure_start_date,
    drug_exposure_end_date,
    quantity,
    days_exposed,
    pattern_id,
    CASE WHEN (amount_unit_concept_id = 9655.0) THEN (amount_value / 1000.0) WHEN NOT (amount_unit_concept_id = 9655.0) THEN amount_value END AS amount_value,
    CASE
WHEN (numerator_unit_concept_id = 9655.0) THEN (numerator_value / 1000.0)
WHEN (numerator_unit_concept_id = 9439.0) THEN (numerator_value / 1000000.0)
ELSE numerator_value
END AS numerator_value,
    CASE WHEN (denominator_unit_concept_id = 8519.0) THEN (denominator_value * 1000.0) WHEN NOT (denominator_unit_concept_id = 8519.0) THEN denominator_value END AS denominator_value,
    amount_unit_concept_id,
    numerator_unit_concept_id,
    denominator_unit_concept_id,
    unit,
    formula_name,
    ingredient_concept_id
  FROM (
    SELECT
      LHS.*,
      pattern_id,
      amount_value,
      numerator_value,
      denominator_value,
      amount_unit_concept_id,
      numerator_unit_concept_id,
      denominator_unit_concept_id,
      unit,
      formula_name,
      ingredient_concept_id
    FROM (
      SELECT
        q01.*,
        DATEDIFF('day', drug_exposure_start_date, drug_exposure_end_date) + 1.0 AS days_exposed
      FROM (
        SELECT DISTINCT
          drug_concept_id,
          drug_exposure_start_date,
          drug_exposure_end_date,
          quantity
        FROM tmp_040_og_263_1787233515
      ) q01
    ) LHS
    INNER JOIN (
      SELECT
        drug_concept_id,
        pattern_id,
        amount_value,
        numerator_value,
        denominator_value,
        LHS.amount_unit_concept_id AS amount_unit_concept_id,
        LHS.numerator_unit_concept_id AS numerator_unit_concept_id,
        LHS.denominator_unit_concept_id AS denominator_unit_concept_id,
        unit,
        formula_name,
        ingredient_concept_id
      FROM (
        SELECT
          drug_strength.*,
          CASE WHEN (NOT((amount_value IS NULL))) THEN 1.0 WHEN NOT (NOT((amount_value IS NULL))) THEN 0.0 END AS amount_numeric,
          CASE WHEN (NOT((numerator_value IS NULL))) THEN 1.0 WHEN NOT (NOT((numerator_value IS NULL))) THEN 0.0 END AS numerator_numeric,
          CASE WHEN (NOT((denominator_value IS NULL))) THEN 1.0 WHEN NOT (NOT((denominator_value IS NULL))) THEN 0.0 END AS denominator_numeric
        FROM drug_strength
        WHERE (ingredient_concept_id IN (1125315))
      ) LHS
      LEFT JOIN og_268_1787233516
        ON (
          LHS.amount_numeric IS NOT DISTINCT FROM og_268_1787233516.amount_numeric AND
          LHS.amount_unit_concept_id IS NOT DISTINCT FROM og_268_1787233516.amount_unit_concept_id AND
          LHS.numerator_numeric IS NOT DISTINCT FROM og_268_1787233516.numerator_numeric AND
          LHS.numerator_unit_concept_id IS NOT DISTINCT FROM og_268_1787233516.numerator_unit_concept_id AND
          LHS.denominator_numeric IS NOT DISTINCT FROM og_268_1787233516.denominator_numeric AND
          LHS.denominator_unit_concept_id IS NOT DISTINCT FROM og_268_1787233516.denominator_unit_concept_id
        )
    ) RHS
      ON (LHS.drug_concept_id = RHS.drug_concept_id)
  ) q01
) q01;

-- ---- statement 999 ----
SELECT * FROM tmp_041_og_266_1787233515 WHERE FALSE;

-- ---- statement 1000 ----
SELECT *
FROM tmp_041_og_266_1787233515 q01
WHERE (0 = 1);

-- ---- statement 1001 ----
CREATE TABLE main.tmp_040_og_265_1787233515 AS SELECT tmp_040_og_263_1787233515.*, daily_dose, unit
FROM tmp_040_og_263_1787233515
LEFT JOIN tmp_041_og_266_1787233515
  ON (
    tmp_040_og_263_1787233515.drug_concept_id = tmp_041_og_266_1787233515.drug_concept_id AND
    tmp_040_og_263_1787233515.drug_exposure_start_date = tmp_041_og_266_1787233515.drug_exposure_start_date AND
    tmp_040_og_263_1787233515.drug_exposure_end_date = tmp_041_og_266_1787233515.drug_exposure_end_date AND
    tmp_040_og_263_1787233515.quantity = tmp_041_og_266_1787233515.quantity
  );

-- ---- statement 1002 ----
SELECT * FROM tmp_040_og_265_1787233515 WHERE FALSE;

-- ---- statement 1003 ----
SELECT *
FROM tmp_040_og_265_1787233515 q01
WHERE (0 = 1);

-- ---- statement 1004 ----
DROP TABLE tmp_041_og_266_1787233515;

-- ---- statement 1005 ----
SELECT DISTINCT concept_name, unit
FROM (
  SELECT tmp_040_og_265_1787233515.*
  FROM tmp_040_og_265_1787233515
  WHERE (NOT((daily_dose IS NULL)) AND NOT((unit IS NULL)))
) q01
GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name, unit;

-- ---- statement 1006 ----
SELECT * FROM og_269_1787233516 WHERE FALSE;

-- ---- statement 1007 ----
CREATE TEMPORARY TABLE 
og_269_1787233516 AS
SELECT og_264_1787233515.*
FROM og_264_1787233515
LEFT JOIN (
  SELECT subject_id, cohort_start_date, cohort_end_date
  FROM (
    SELECT
      subject_id,
      cohort_start_date,
      cohort_end_date,
      concept_name,
      unit,
      SUM(daily_dose * exposure_duration) AS cumulative_dose
    FROM (
      SELECT tmp_040_og_265_1787233515.*
      FROM tmp_040_og_265_1787233515
      WHERE (NOT((daily_dose IS NULL)) AND NOT((unit IS NULL)))
    ) q01
    GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name, unit
  ) q01
  GROUP BY subject_id, cohort_start_date, cohort_end_date
) RHS
  ON (
    og_264_1787233515.subject_id = RHS.subject_id AND
    og_264_1787233515.cohort_start_date = RHS.cohort_start_date AND
    og_264_1787233515.cohort_end_date = RHS.cohort_end_date
  );

-- ---- statement 1008 ----
SELECT DISTINCT concept_name, unit
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    cohort_end_date,
    drug_exposure_start_date,
    drug_exposure_end_date,
    quantity,
    drug_concept_id,
    concept_name,
    exposure_duration,
    daily_dose,
    unit
  FROM (
    SELECT
      tmp_040_og_265_1787233515.*,
      MIN(drug_exposure_start_date) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name) AS col01
    FROM tmp_040_og_265_1787233515
    WHERE (NOT((daily_dose IS NULL)) AND NOT((unit IS NULL)))
  ) q01
  WHERE (drug_exposure_start_date = col01 OR drug_exposure_start_date <= cohort_start_date)
) q01
GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name, unit;

-- ---- statement 1009 ----
SELECT * FROM og_270_1787233516 WHERE FALSE;

-- ---- statement 1010 ----
CREATE TEMPORARY TABLE 
og_270_1787233516 AS
SELECT og_269_1787233516.*
FROM og_269_1787233516
LEFT JOIN (
  SELECT subject_id, cohort_start_date, cohort_end_date
  FROM (
    SELECT
      subject_id,
      cohort_start_date,
      cohort_end_date,
      concept_name,
      unit,
      SUM(daily_dose) AS initial_daily_dose
    FROM (
      SELECT
        subject_id,
        cohort_start_date,
        cohort_end_date,
        drug_exposure_start_date,
        drug_exposure_end_date,
        quantity,
        drug_concept_id,
        concept_name,
        exposure_duration,
        daily_dose,
        unit
      FROM (
        SELECT
          tmp_040_og_265_1787233515.*,
          MIN(drug_exposure_start_date) OVER (PARTITION BY subject_id, cohort_start_date, cohort_end_date, concept_name) AS col01
        FROM tmp_040_og_265_1787233515
        WHERE (NOT((daily_dose IS NULL)) AND NOT((unit IS NULL)))
      ) q01
      WHERE (drug_exposure_start_date = col01 OR drug_exposure_start_date <= cohort_start_date)
    ) q01
    GROUP BY subject_id, cohort_start_date, cohort_end_date, concept_name, unit
  ) q01
  GROUP BY subject_id, cohort_start_date, cohort_end_date
) RHS
  ON (
    og_269_1787233516.subject_id = RHS.subject_id AND
    og_269_1787233516.cohort_start_date = RHS.cohort_start_date AND
    og_269_1787233516.cohort_end_date = RHS.cohort_end_date
  );

-- ---- statement 1011 ----
DROP TABLE tmp_040_og_265_1787233515;

-- ---- statement 1012 ----
DROP TABLE tmp_040_og_256_1787233514;

-- ---- statement 1013 ----
DROP TABLE tmp_040_og_257_1787233514;

-- ---- statement 1014 ----
DROP TABLE tmp_040_og_259_1787233514;

-- ---- statement 1015 ----
DROP TABLE tmp_040_og_263_1787233515;

-- ---- statement 1016 ----
SELECT *
FROM og_270_1787233516;

-- ---- statement 1017 ----
CREATE TABLE main.tmp_044_og_272_1787233516 AS SELECT DISTINCT cohort_definition_id, subject_id, cohort_end_date
FROM tmp_039_main
WHERE (cohort_definition_id IN (1));

-- ---- statement 1018 ----
SELECT * FROM tmp_044_og_272_1787233516 WHERE FALSE;

-- ---- statement 1019 ----
SELECT *
FROM tmp_044_og_272_1787233516 q01
WHERE (0 = 1);

-- ---- statement 1020 ----
SELECT cohort_end_date
FROM tmp_044_og_272_1787233516
LIMIT 1;

-- ---- statement 1021 ----
CREATE TABLE main.tmp_044_og_273_1787233516 AS SELECT DISTINCT q01.*
FROM (
  SELECT tmp_044_og_272_1787233516.*, censor_days
  FROM tmp_044_og_272_1787233516
  LEFT JOIN (
    SELECT
      subject_id,
      cohort_end_date,
      TRY_CAST(DATEDIFF('day', cohort_end_date, end_date) AS INTEGER) AS censor_days
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_date,
        observation_period_end_date AS end_date
      FROM (
        SELECT DISTINCT subject_id, cohort_end_date
        FROM tmp_044_og_272_1787233516
      ) LHS
      INNER JOIN observation_period
        ON (LHS.subject_id = observation_period.person_id)
    ) q01
    WHERE (start_date <= cohort_end_date AND end_date >= cohort_end_date)
  ) RHS
    ON (
      tmp_044_og_272_1787233516.subject_id = RHS.subject_id AND
      tmp_044_og_272_1787233516.cohort_end_date = RHS.cohort_end_date
    )
) q01;

-- ---- statement 1022 ----
SELECT * FROM tmp_044_og_273_1787233516 WHERE FALSE;

-- ---- statement 1023 ----
SELECT *
FROM tmp_044_og_273_1787233516 q01
WHERE (0 = 1);

-- ---- statement 1024 ----
CREATE TABLE main.tmp_044_og_274_1787233516 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_end_date,
  censor_days,
  CASE WHEN (restart_days > censor_days) THEN NULL WHEN NOT (restart_days > censor_days) THEN restart_days END AS restart_days
FROM (
  SELECT tmp_044_og_273_1787233516.*, restart_days
  FROM tmp_044_og_273_1787233516
  LEFT JOIN (
    SELECT
      cohort_definition_id,
      subject_id,
      cohort_end_date,
      TRY_CAST(DATEDIFF('day', cohort_end_date, cohort_start_date) AS INTEGER) AS restart_days
    FROM (
      SELECT
        cohort_definition_id,
        subject_id,
        cohort_end_date,
        MIN(cohort_start_date) AS cohort_start_date,
        'drop' AS ".group"
      FROM (
        SELECT q01.*
        FROM (
          SELECT LHS.*, cohort_start_date
          FROM (
            SELECT DISTINCT cohort_definition_id, subject_id, cohort_end_date
            FROM tmp_044_og_273_1787233516
          ) LHS
          INNER JOIN (
            SELECT DISTINCT cohort_definition_id, subject_id, cohort_start_date
            FROM tmp_039_main
            WHERE (cohort_definition_id IN (1))
          ) RHS
            ON (
              LHS.cohort_definition_id = RHS.cohort_definition_id AND
              LHS.subject_id = RHS.subject_id
            )
        ) q01
        WHERE (cohort_start_date > cohort_end_date)
      ) q01
      GROUP BY cohort_definition_id, subject_id, cohort_end_date
    ) q01
  ) RHS
    ON (
      tmp_044_og_273_1787233516.cohort_definition_id = RHS.cohort_definition_id AND
      tmp_044_og_273_1787233516.subject_id = RHS.subject_id AND
      tmp_044_og_273_1787233516.cohort_end_date = RHS.cohort_end_date
    )
) q01;

-- ---- statement 1025 ----
SELECT * FROM tmp_044_og_274_1787233516 WHERE FALSE;

-- ---- statement 1026 ----
SELECT *
FROM tmp_044_og_274_1787233516 q01
WHERE (0 = 1);

-- ---- statement 1027 ----
CREATE TABLE main.tmp_044_og_275_1787233516 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_end_date,
  censor_days,
  restart_days,
  CASE WHEN (switch_days > censor_days) THEN NULL WHEN NOT (switch_days > censor_days) THEN switch_days END AS switch_days
FROM (
  SELECT tmp_044_og_274_1787233516.*, switch_days
  FROM tmp_044_og_274_1787233516
  LEFT JOIN (
    SELECT
      subject_id,
      cohort_end_date,
      TRY_CAST(DATEDIFF('day', cohort_end_date, switch_start) AS INTEGER) AS switch_days
    FROM (
      SELECT
        subject_id,
        cohort_end_date,
        MIN(switch_start) AS switch_start,
        'drop' AS ".group"
      FROM (
        SELECT q01.*
        FROM (
          SELECT LHS.*, cohort_end_date
          FROM (
            SELECT DISTINCT
              subject_id,
              cohort_start_date AS switch_start,
              cohort_end_date AS switch_end
            FROM tmp_039_alt
            WHERE (cohort_definition_id IN (1, 2, 3))
          ) LHS
          INNER JOIN (
            SELECT DISTINCT subject_id, cohort_end_date
            FROM tmp_044_og_274_1787233516
          ) RHS
            ON (LHS.subject_id = RHS.subject_id)
        ) q01
        WHERE (cohort_end_date <= switch_end AND cohort_end_date <= switch_start)
      ) q01
      GROUP BY subject_id, cohort_end_date
    ) q01
  ) RHS
    ON (
      tmp_044_og_274_1787233516.subject_id = RHS.subject_id AND
      tmp_044_og_274_1787233516.cohort_end_date = RHS.cohort_end_date
    )
) q01;

-- ---- statement 1028 ----
SELECT * FROM tmp_044_og_275_1787233516 WHERE FALSE;

-- ---- statement 1029 ----
SELECT *
FROM tmp_044_og_275_1787233516 q01
WHERE (0 = 1);

-- ---- statement 1030 ----
CREATE TABLE main.tmp_044_og_276_1787233517 AS SELECT
  cohort_definition_id,
  subject_id,
  cohort_end_date,
  CASE
WHEN (restart_days <= 99999999999999.0 AND switch_days <= 99999999999999.0) THEN 'restart and switch'
WHEN (restart_days <= 99999999999999.0) THEN 'restart'
WHEN (switch_days <= 99999999999999.0) THEN 'switch'
ELSE 'untreated'
END AS drug_restart_in_inf_days
FROM tmp_044_og_275_1787233516;

-- ---- statement 1031 ----
SELECT * FROM tmp_044_og_276_1787233517 WHERE FALSE;

-- ---- statement 1032 ----
SELECT *
FROM tmp_044_og_276_1787233517 q01
WHERE (0 = 1);

-- ---- statement 1033 ----
CREATE TABLE main.tmp_043_og_271_1787233516 AS SELECT LHS.*, drug_restart_in_inf_days
FROM (
  SELECT tmp_039_main.*
  FROM tmp_039_main
  WHERE (cohort_definition_id IN (1))
) LHS
LEFT JOIN tmp_044_og_276_1787233517
  ON (
    LHS.cohort_definition_id = tmp_044_og_276_1787233517.cohort_definition_id AND
    LHS.subject_id = tmp_044_og_276_1787233517.subject_id AND
    LHS.cohort_end_date = tmp_044_og_276_1787233517.cohort_end_date
  );

-- ---- statement 1034 ----
SELECT * FROM tmp_043_og_271_1787233516 WHERE FALSE;

-- ---- statement 1035 ----
SELECT *
FROM tmp_043_og_271_1787233516 q01
WHERE (0 = 1);

-- ---- statement 1036 ----
DROP TABLE tmp_044_og_272_1787233516;

-- ---- statement 1037 ----
DROP TABLE tmp_044_og_273_1787233516;

-- ---- statement 1038 ----
DROP TABLE tmp_044_og_274_1787233516;

-- ---- statement 1039 ----
DROP TABLE tmp_044_og_275_1787233516;

-- ---- statement 1040 ----
DROP TABLE tmp_044_og_276_1787233517;

-- ---- statement 1041 ----
CREATE TABLE main.zyxnt_temp_table AS SELECT LHS.*, cohort_name
FROM (
  SELECT
    cohort_definition_id,
    subject_id,
    cohort_start_date,
    cohort_end_date,
    number_exposures,
    days_prescribed,
    drug_restart_in_inf_days
  FROM (
    SELECT
      tmp_043_og_271_1787233516.*,
      MIN(cohort_start_date) OVER (PARTITION BY cohort_definition_id, subject_id) AS col01
    FROM tmp_043_og_271_1787233516
  ) q01
  WHERE (cohort_start_date = col01)
) LHS
LEFT JOIN tmp_039_main_set
  ON (LHS.cohort_definition_id = tmp_039_main_set.cohort_definition_id);

-- ---- statement 1042 ----
SELECT * FROM zyxnt_temp_table WHERE FALSE;

-- ---- statement 1043 ----
SELECT *
FROM zyxnt_temp_table q01
WHERE (0 = 1);

-- ---- statement 1044 ----
DROP TABLE tmp_043_og_271_1787233516;

-- ---- statement 1045 ----
CREATE TABLE main.tmp_043_og_271_1787233516 AS SELECT *
FROM zyxnt_temp_table;

-- ---- statement 1046 ----
DROP TABLE zyxnt_temp_table;

-- ---- statement 1047 ----
SELECT COUNT(*) AS n
FROM (
  SELECT tmp_043_og_271_1787233516.*
  FROM tmp_043_og_271_1787233516
  LIMIT 1
) q01;

-- ---- statement 1048 ----
SELECT cohort_definition_id
FROM tmp_043_og_271_1787233516
LIMIT 1;

-- ---- statement 1049 ----
SELECT subject_id
FROM tmp_043_og_271_1787233516
LIMIT 1;

-- ---- statement 1050 ----
SELECT cohort_start_date
FROM tmp_043_og_271_1787233516
LIMIT 1;

-- ---- statement 1051 ----
SELECT cohort_end_date
FROM tmp_043_og_271_1787233516
LIMIT 1;

-- ---- statement 1052 ----
SELECT number_exposures
FROM tmp_043_og_271_1787233516
LIMIT 1;

-- ---- statement 1053 ----
SELECT days_prescribed
FROM tmp_043_og_271_1787233516
LIMIT 1;

-- ---- statement 1054 ----
SELECT drug_restart_in_inf_days
FROM tmp_043_og_271_1787233516
LIMIT 1;

-- ---- statement 1055 ----
SELECT cohort_name
FROM tmp_043_og_271_1787233516
LIMIT 1;

-- ---- statement 1056 ----
SELECT * FROM og_277_1787233517 WHERE FALSE;

-- ---- statement 1057 ----
CREATE TEMPORARY TABLE 
og_277_1787233517 AS
SELECT q01.*, ROW_NUMBER() OVER (ORDER BY cohort_name) AS strata_id
FROM (
  SELECT DISTINCT cohort_name
  FROM tmp_043_og_271_1787233516
) q01;

-- ---- statement 1058 ----
SELECT *
FROM og_277_1787233517;

-- ---- statement 1059 ----
SELECT strata_id, SUM(id_ibg) AS denominator
FROM (
  SELECT q01.*, 1.0 AS id_ibg
  FROM (
    SELECT strata_id, subject_id, drug_restart_in_inf_days
    FROM tmp_043_og_271_1787233516
    INNER JOIN og_277_1787233517
      ON (tmp_043_og_271_1787233516.cohort_name = og_277_1787233517.cohort_name)
  ) q01
) q01
GROUP BY strata_id;

-- ---- statement 1060 ----
SELECT strata_id, drug_restart_in_inf_days, SUM(id_ibg) AS count
FROM (
  SELECT q01.*, 1.0 AS id_ibg
  FROM (
    SELECT strata_id, subject_id, drug_restart_in_inf_days
    FROM tmp_043_og_271_1787233516
    INNER JOIN og_277_1787233517
      ON (tmp_043_og_271_1787233516.cohort_name = og_277_1787233517.cohort_name)
  ) q01
) q01
GROUP BY strata_id, drug_restart_in_inf_days;

-- ---- statement 1061 ----
SELECT COUNT(*) AS n
FROM (
  SELECT tmp_039_main.*
  FROM tmp_039_main
  LIMIT 1
) q01;

-- ---- statement 1062 ----
SELECT cohort_start_date
FROM tmp_039_main
WHERE (cohort_definition_id = 1)
LIMIT 1;

-- ---- statement 1063 ----
SELECT LHS.*, observation_end_date
FROM (
  SELECT tmp_039_main.*
  FROM tmp_039_main
  WHERE (cohort_definition_id = 1)
) LHS
LEFT JOIN (
  SELECT subject_id, cohort_start_date, end_date AS observation_end_date
  FROM (
    SELECT
      LHS.*,
      observation_period_start_date AS start_date,
      observation_period_end_date AS end_date
    FROM (
      SELECT DISTINCT subject_id, cohort_start_date
      FROM tmp_039_main
      WHERE (cohort_definition_id = 1)
    ) LHS
    INNER JOIN observation_period
      ON (LHS.subject_id = observation_period.person_id)
  ) q01
  WHERE (start_date <= cohort_start_date AND end_date >= cohort_start_date)
) RHS
  ON (
    LHS.subject_id = RHS.subject_id AND
    LHS.cohort_start_date = RHS.cohort_start_date
  );

-- ---- statement 1064 ----
SELECT cohort_definition_id
FROM tmp_039_alt
LIMIT 1;

-- ---- statement 1065 ----
SELECT * FROM tmp_047_og_280_1787233518 WHERE FALSE;

-- ---- statement 1066 ----
CREATE  TABLE tmp_047_og_280_1787233518 AS SELECT #1,#2 FROM _duckdb_write_view_qhwvmbulhi;

-- ---- statement 1067 ----
SELECT *
FROM tmp_047_og_280_1787233518 q01
WHERE (0 = 1);

-- ---- statement 1068 ----
CREATE TABLE main.tmp_047_og_281_1787233518 AS SELECT
  LHS.*,
  observation_period_start_date AS id_rpn,
  observation_period_end_date AS id_qrc
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM tmp_039_main
  WHERE (cohort_definition_id IN (1))
) LHS
INNER JOIN observation_period
  ON (LHS.subject_id = observation_period.person_id);

-- ---- statement 1069 ----
SELECT * FROM tmp_047_og_281_1787233518 WHERE FALSE;

-- ---- statement 1070 ----
SELECT *
FROM tmp_047_og_281_1787233518 q01
WHERE (0 = 1);

-- ---- statement 1071 ----
CREATE TABLE main.tmp_047_og_282_1787233518 AS SELECT
  subject_id,
  cohort_start_date,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_rpn) AS INTEGER) AS id_rpn,
  TRY_CAST(DATEDIFF('day', cohort_start_date, id_qrc) AS INTEGER) AS id_qrc
FROM tmp_047_og_281_1787233518
WHERE (cohort_start_date >= id_rpn AND cohort_start_date <= id_qrc);

-- ---- statement 1072 ----
SELECT * FROM tmp_047_og_282_1787233518 WHERE FALSE;

-- ---- statement 1073 ----
SELECT *
FROM tmp_047_og_282_1787233518 q01
WHERE (0 = 1);

-- ---- statement 1074 ----
CREATE TABLE main.tmp_047_og_283_1787233518 AS SELECT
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
        FROM (
          SELECT DISTINCT subject_id, cohort_start_date
          FROM tmp_039_main
          WHERE (cohort_definition_id IN (1))
        ) q01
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
      FROM tmp_039_alt
      INNER JOIN tmp_047_og_280_1787233518
        ON (tmp_039_alt.cohort_definition_id = tmp_047_og_280_1787233518.cohort_definition_id)
    ) q01
  ) RHS
    ON (LHS.subject_id = RHS.subject_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 1075 ----
SELECT * FROM tmp_047_og_283_1787233518 WHERE FALSE;

-- ---- statement 1076 ----
SELECT *
FROM tmp_047_og_283_1787233518 q01
WHERE (0 = 1);

-- ---- statement 1077 ----
CREATE TABLE main.tmp_047_og_284_1787233518 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_047_og_283_1787233518
WHERE ("start" <= -1.0);

-- ---- statement 1078 ----
SELECT * FROM tmp_047_og_284_1787233518 WHERE FALSE;

-- ---- statement 1079 ----
SELECT *
FROM tmp_047_og_284_1787233518 q01
WHERE (0 = 1);

-- ---- statement 1080 ----
CREATE TABLE main.tmp_047_og_285_1787233518 AS SELECT q01.*, 'win1' AS window_name
FROM (
  SELECT q01.*, 1.0 AS flag
  FROM (
    SELECT DISTINCT subject_id, index_date, id_name
    FROM tmp_047_og_284_1787233518
  ) q01
) q01;

-- ---- statement 1081 ----
SELECT * FROM tmp_047_og_285_1787233518 WHERE FALSE;

-- ---- statement 1082 ----
SELECT *
FROM tmp_047_og_285_1787233518 q01
WHERE (0 = 1);

-- ---- statement 1083 ----
CREATE TABLE main.tmp_047_og_286_1787233519 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_047_og_283_1787233518
WHERE ("end" >= 0.0 AND "start" <= 0.0);

-- ---- statement 1084 ----
SELECT * FROM tmp_047_og_286_1787233519 WHERE FALSE;

-- ---- statement 1085 ----
SELECT *
FROM tmp_047_og_286_1787233519 q01
WHERE (0 = 1);

-- ---- statement 1086 ----
CREATE TABLE main.tmp_047_og_287_1787233519 AS SELECT *
FROM tmp_047_og_285_1787233518

UNION ALL

SELECT q01.*, 'win2' AS window_name
FROM (
  SELECT q01.*, 1.0 AS flag
  FROM (
    SELECT DISTINCT subject_id, index_date, id_name
    FROM tmp_047_og_286_1787233519
  ) q01
) q01;

-- ---- statement 1087 ----
SELECT * FROM tmp_047_og_287_1787233519 WHERE FALSE;

-- ---- statement 1088 ----
SELECT *
FROM tmp_047_og_287_1787233519 q01
WHERE (0 = 1);

-- ---- statement 1089 ----
CREATE TABLE main.tmp_047_og_288_1787233519 AS SELECT subject_id, index_date, id_name, "start"
FROM tmp_047_og_283_1787233518
WHERE ("end" >= 1.0);

-- ---- statement 1090 ----
SELECT * FROM tmp_047_og_288_1787233519 WHERE FALSE;

-- ---- statement 1091 ----
SELECT *
FROM tmp_047_og_288_1787233519 q01
WHERE (0 = 1);

-- ---- statement 1092 ----
CREATE TABLE main.tmp_047_og_289_1787233519 AS SELECT *
FROM tmp_047_og_287_1787233519

UNION ALL

SELECT q01.*, 'win3' AS window_name
FROM (
  SELECT q01.*, 1.0 AS flag
  FROM (
    SELECT DISTINCT subject_id, index_date, id_name
    FROM tmp_047_og_288_1787233519
  ) q01
) q01;

-- ---- statement 1093 ----
SELECT * FROM tmp_047_og_289_1787233519 WHERE FALSE;

-- ---- statement 1094 ----
SELECT *
FROM tmp_047_og_289_1787233519 q01
WHERE (0 = 1);

-- ---- statement 1095 ----
SELECT DISTINCT id_name, window_name
FROM tmp_047_og_289_1787233519;

-- ---- statement 1096 ----
CREATE TABLE main.tmp_047_og_290_1787233519 AS SELECT
  subject_id,
  index_date AS cohort_start_date,
  MAX(CASE WHEN (id_name = 'ibuprofen' AND window_name = 'win2') THEN flag WHEN NOT (id_name = 'ibuprofen' AND window_name = 'win2') THEN 0.0 END) AS x_win2_ibuprofen,
  MAX(CASE WHEN (id_name = 'ibuprofen' AND window_name = 'win3') THEN flag WHEN NOT (id_name = 'ibuprofen' AND window_name = 'win3') THEN 0.0 END) AS x_win3_ibuprofen,
  MAX(CASE WHEN (id_name = 'diclofenac' AND window_name = 'win3') THEN flag WHEN NOT (id_name = 'diclofenac' AND window_name = 'win3') THEN 0.0 END) AS x_win3_diclofenac,
  MAX(CASE WHEN (id_name = 'aspirin' AND window_name = 'win2') THEN flag WHEN NOT (id_name = 'aspirin' AND window_name = 'win2') THEN 0.0 END) AS x_win2_aspirin,
  MAX(CASE WHEN (id_name = 'diclofenac' AND window_name = 'win1') THEN flag WHEN NOT (id_name = 'diclofenac' AND window_name = 'win1') THEN 0.0 END) AS x_win1_diclofenac,
  MAX(CASE WHEN (id_name = 'ibuprofen' AND window_name = 'win1') THEN flag WHEN NOT (id_name = 'ibuprofen' AND window_name = 'win1') THEN 0.0 END) AS x_win1_ibuprofen,
  MAX(CASE WHEN (id_name = 'aspirin' AND window_name = 'win3') THEN flag WHEN NOT (id_name = 'aspirin' AND window_name = 'win3') THEN 0.0 END) AS x_win3_aspirin,
  MAX(CASE WHEN (id_name = 'aspirin' AND window_name = 'win1') THEN flag WHEN NOT (id_name = 'aspirin' AND window_name = 'win1') THEN 0.0 END) AS x_win1_aspirin
FROM tmp_047_og_289_1787233519
GROUP BY subject_id, index_date;

-- ---- statement 1097 ----
SELECT * FROM tmp_047_og_290_1787233519 WHERE FALSE;

-- ---- statement 1098 ----
SELECT *
FROM tmp_047_og_290_1787233519 q01
WHERE (0 = 1);

-- ---- statement 1099 ----
CREATE TABLE main.tmp_047_og_291_1787233519 AS SELECT
  LHS.*,
  x_win2_ibuprofen,
  x_win3_ibuprofen,
  x_win3_diclofenac,
  x_win2_aspirin,
  x_win1_diclofenac,
  x_win1_ibuprofen,
  x_win3_aspirin,
  x_win1_aspirin
FROM (
  SELECT DISTINCT subject_id, cohort_start_date
  FROM tmp_039_main
  WHERE (cohort_definition_id IN (1))
) LHS
LEFT JOIN tmp_047_og_290_1787233519
  ON (
    LHS.subject_id = tmp_047_og_290_1787233519.subject_id AND
    LHS.cohort_start_date = tmp_047_og_290_1787233519.cohort_start_date
  );

-- ---- statement 1100 ----
SELECT * FROM tmp_047_og_291_1787233519 WHERE FALSE;

-- ---- statement 1101 ----
SELECT *
FROM tmp_047_og_291_1787233519 q01
WHERE (0 = 1);

-- ---- statement 1102 ----
CREATE TABLE main.tmp_047_og_292_1787233519 AS SELECT
  subject_id,
  cohort_start_date,
  CASE WHEN ((x_win2_ibuprofen IS NULL)) THEN 0.0 WHEN NOT ((x_win2_ibuprofen IS NULL)) THEN x_win2_ibuprofen END AS x_win2_ibuprofen,
  CASE WHEN ((x_win3_ibuprofen IS NULL)) THEN 0.0 WHEN NOT ((x_win3_ibuprofen IS NULL)) THEN x_win3_ibuprofen END AS x_win3_ibuprofen,
  CASE WHEN ((x_win3_diclofenac IS NULL)) THEN 0.0 WHEN NOT ((x_win3_diclofenac IS NULL)) THEN x_win3_diclofenac END AS x_win3_diclofenac,
  CASE WHEN ((x_win2_aspirin IS NULL)) THEN 0.0 WHEN NOT ((x_win2_aspirin IS NULL)) THEN x_win2_aspirin END AS x_win2_aspirin,
  CASE WHEN ((x_win1_diclofenac IS NULL)) THEN 0.0 WHEN NOT ((x_win1_diclofenac IS NULL)) THEN x_win1_diclofenac END AS x_win1_diclofenac,
  CASE WHEN ((x_win1_ibuprofen IS NULL)) THEN 0.0 WHEN NOT ((x_win1_ibuprofen IS NULL)) THEN x_win1_ibuprofen END AS x_win1_ibuprofen,
  CASE WHEN ((x_win3_aspirin IS NULL)) THEN 0.0 WHEN NOT ((x_win3_aspirin IS NULL)) THEN x_win3_aspirin END AS x_win3_aspirin,
  CASE WHEN ((x_win1_aspirin IS NULL)) THEN 0.0 WHEN NOT ((x_win1_aspirin IS NULL)) THEN x_win1_aspirin END AS x_win1_aspirin
FROM tmp_047_og_291_1787233519;

-- ---- statement 1103 ----
SELECT * FROM tmp_047_og_292_1787233519 WHERE FALSE;

-- ---- statement 1104 ----
SELECT *
FROM tmp_047_og_292_1787233519 q01
WHERE (0 = 1);

-- ---- statement 1105 ----
CREATE TABLE main.tmp_047_og_293_1787233519 AS SELECT tmp_047_og_292_1787233519.*, 0.0 AS x_win2_diclofenac
FROM tmp_047_og_292_1787233519;

-- ---- statement 1106 ----
SELECT * FROM tmp_047_og_293_1787233519 WHERE FALSE;

-- ---- statement 1107 ----
SELECT *
FROM tmp_047_og_293_1787233519 q01
WHERE (0 = 1);

-- ---- statement 1108 ----
CREATE TABLE main.tmp_046_og_279_1787233518 AS SELECT
  subject_id,
  cohort_start_date,
  CASE WHEN (id_rpn <= 0.0 AND id_qrc >= 0.0) THEN x_win2_ibuprofen WHEN NOT (id_rpn <= 0.0 AND id_qrc >= 0.0) THEN NULL END AS x_win2_ibuprofen,
  CASE WHEN (id_qrc >= 1.0) THEN x_win3_ibuprofen WHEN NOT (id_qrc >= 1.0) THEN NULL END AS x_win3_ibuprofen,
  CASE WHEN (id_qrc >= 1.0) THEN x_win3_diclofenac WHEN NOT (id_qrc >= 1.0) THEN NULL END AS x_win3_diclofenac,
  CASE WHEN (id_rpn <= 0.0 AND id_qrc >= 0.0) THEN x_win2_aspirin WHEN NOT (id_rpn <= 0.0 AND id_qrc >= 0.0) THEN NULL END AS x_win2_aspirin,
  CASE WHEN (id_rpn <= -1.0) THEN x_win1_diclofenac WHEN NOT (id_rpn <= -1.0) THEN NULL END AS x_win1_diclofenac,
  CASE WHEN (id_rpn <= -1.0) THEN x_win1_ibuprofen WHEN NOT (id_rpn <= -1.0) THEN NULL END AS x_win1_ibuprofen,
  CASE WHEN (id_qrc >= 1.0) THEN x_win3_aspirin WHEN NOT (id_qrc >= 1.0) THEN NULL END AS x_win3_aspirin,
  CASE WHEN (id_rpn <= -1.0) THEN x_win1_aspirin WHEN NOT (id_rpn <= -1.0) THEN NULL END AS x_win1_aspirin,
  CASE WHEN (id_rpn <= 0.0 AND id_qrc >= 0.0) THEN x_win2_diclofenac WHEN NOT (id_rpn <= 0.0 AND id_qrc >= 0.0) THEN NULL END AS x_win2_diclofenac
FROM (
  SELECT tmp_047_og_293_1787233519.*, id_rpn, id_qrc
  FROM tmp_047_og_293_1787233519
  LEFT JOIN tmp_047_og_282_1787233518
    ON (
      tmp_047_og_293_1787233519.subject_id = tmp_047_og_282_1787233518.subject_id AND
      tmp_047_og_293_1787233519.cohort_start_date = tmp_047_og_282_1787233518.cohort_start_date
    )
) q01;

-- ---- statement 1109 ----
SELECT * FROM tmp_046_og_279_1787233518 WHERE FALSE;

-- ---- statement 1110 ----
SELECT *
FROM tmp_046_og_279_1787233518 q01
WHERE (0 = 1);

-- ---- statement 1111 ----
DROP TABLE tmp_047_og_280_1787233518;

-- ---- statement 1112 ----
DROP TABLE tmp_047_og_281_1787233518;

-- ---- statement 1113 ----
DROP TABLE tmp_047_og_282_1787233518;

-- ---- statement 1114 ----
DROP TABLE tmp_047_og_283_1787233518;

-- ---- statement 1115 ----
DROP TABLE tmp_047_og_284_1787233518;

-- ---- statement 1116 ----
DROP TABLE tmp_047_og_285_1787233518;

-- ---- statement 1117 ----
DROP TABLE tmp_047_og_286_1787233519;

-- ---- statement 1118 ----
DROP TABLE tmp_047_og_287_1787233519;

-- ---- statement 1119 ----
DROP TABLE tmp_047_og_288_1787233519;

-- ---- statement 1120 ----
DROP TABLE tmp_047_og_289_1787233519;

-- ---- statement 1121 ----
DROP TABLE tmp_047_og_290_1787233519;

-- ---- statement 1122 ----
DROP TABLE tmp_047_og_291_1787233519;

-- ---- statement 1123 ----
DROP TABLE tmp_047_og_292_1787233519;

-- ---- statement 1124 ----
DROP TABLE tmp_047_og_293_1787233519;

-- ---- statement 1125 ----
SELECT DISTINCT x_win1_aspirin, x_win1_diclofenac, x_win1_ibuprofen
FROM tmp_046_og_279_1787233518;

-- ---- statement 1126 ----
SELECT * FROM tmp_048_og_294_1787233519 WHERE FALSE;

-- ---- statement 1127 ----
CREATE  TABLE tmp_048_og_294_1787233519 AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_mtcxjhedhj;

-- ---- statement 1128 ----
SELECT *
FROM tmp_048_og_294_1787233519 q01
WHERE (0 = 1);

-- ---- statement 1129 ----
SELECT DISTINCT x_win2_aspirin, x_win2_diclofenac, x_win2_ibuprofen
FROM tmp_046_og_279_1787233518;

-- ---- statement 1130 ----
SELECT * FROM tmp_048_og_295_1787233519 WHERE FALSE;

-- ---- statement 1131 ----
CREATE  TABLE tmp_048_og_295_1787233519 AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_yslejdobua;

-- ---- statement 1132 ----
SELECT *
FROM tmp_048_og_295_1787233519 q01
WHERE (0 = 1);

-- ---- statement 1133 ----
SELECT DISTINCT x_win3_aspirin, x_win3_diclofenac, x_win3_ibuprofen
FROM tmp_046_og_279_1787233518;

-- ---- statement 1134 ----
SELECT * FROM tmp_048_og_296_1787233519 WHERE FALSE;

-- ---- statement 1135 ----
CREATE  TABLE tmp_048_og_296_1787233519 AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_cvnshfrkkt;

-- ---- statement 1136 ----
SELECT *
FROM tmp_048_og_296_1787233519 q01
WHERE (0 = 1);

-- ---- statement 1137 ----
CREATE TABLE main.tmp_046_og_297_1787233519 AS SELECT
  subject_id,
  cohort_start_date,
  COALESCE(xyz_win1, 'not in observation') AS xyz_win1,
  COALESCE(xyz_win2, 'not in observation') AS xyz_win2,
  COALESCE(xyz_win3, 'not in observation') AS xyz_win3
FROM (
  SELECT subject_id, cohort_start_date, xyz_win1, xyz_win2, xyz_win3
  FROM tmp_046_og_279_1787233518
  LEFT JOIN tmp_048_og_294_1787233519
    ON (
      tmp_046_og_279_1787233518.x_win1_aspirin = tmp_048_og_294_1787233519.x_win1_aspirin AND
      tmp_046_og_279_1787233518.x_win1_diclofenac = tmp_048_og_294_1787233519.x_win1_diclofenac AND
      tmp_046_og_279_1787233518.x_win1_ibuprofen = tmp_048_og_294_1787233519.x_win1_ibuprofen
    )
  LEFT JOIN tmp_048_og_295_1787233519
    ON (
      tmp_046_og_279_1787233518.x_win2_aspirin = tmp_048_og_295_1787233519.x_win2_aspirin AND
      tmp_046_og_279_1787233518.x_win2_diclofenac = tmp_048_og_295_1787233519.x_win2_diclofenac AND
      tmp_046_og_279_1787233518.x_win2_ibuprofen = tmp_048_og_295_1787233519.x_win2_ibuprofen
    )
  LEFT JOIN tmp_048_og_296_1787233519
    ON (
      tmp_046_og_279_1787233518.x_win3_aspirin = tmp_048_og_296_1787233519.x_win3_aspirin AND
      tmp_046_og_279_1787233518.x_win3_diclofenac = tmp_048_og_296_1787233519.x_win3_diclofenac AND
      tmp_046_og_279_1787233518.x_win3_ibuprofen = tmp_048_og_296_1787233519.x_win3_ibuprofen
    )
) q01;

-- ---- statement 1138 ----
SELECT * FROM tmp_046_og_297_1787233519 WHERE FALSE;

-- ---- statement 1139 ----
SELECT *
FROM tmp_046_og_297_1787233519 q01
WHERE (0 = 1);

-- ---- statement 1140 ----
DROP TABLE tmp_048_og_294_1787233519;

-- ---- statement 1141 ----
DROP TABLE tmp_048_og_295_1787233519;

-- ---- statement 1142 ----
DROP TABLE tmp_048_og_296_1787233519;

-- ---- statement 1143 ----
CREATE TABLE main.tmp_045_og_278_1787233518 AS SELECT LHS.*, xyz_win1, xyz_win2, xyz_win3
FROM (
  SELECT tmp_039_main.*
  FROM tmp_039_main
  WHERE (cohort_definition_id IN (1))
) LHS
LEFT JOIN tmp_046_og_297_1787233519
  ON (
    LHS.subject_id = tmp_046_og_297_1787233519.subject_id AND
    LHS.cohort_start_date = tmp_046_og_297_1787233519.cohort_start_date
  );

-- ---- statement 1144 ----
SELECT * FROM tmp_045_og_278_1787233518 WHERE FALSE;

-- ---- statement 1145 ----
SELECT *
FROM tmp_045_og_278_1787233518 q01
WHERE (0 = 1);

-- ---- statement 1146 ----
DROP TABLE tmp_046_og_279_1787233518;

-- ---- statement 1147 ----
DROP TABLE tmp_046_og_297_1787233519;

-- ---- statement 1148 ----
SELECT COUNT(*) AS n
FROM (
  SELECT tmp_045_og_278_1787233518.*
  FROM tmp_045_og_278_1787233518
  LIMIT 1
) q01;

-- ---- statement 1149 ----
SELECT cohort_definition_id
FROM tmp_045_og_278_1787233518
LIMIT 1;

-- ---- statement 1150 ----
SELECT subject_id
FROM tmp_045_og_278_1787233518
LIMIT 1;

-- ---- statement 1151 ----
SELECT cohort_start_date
FROM tmp_045_og_278_1787233518
LIMIT 1;

-- ---- statement 1152 ----
SELECT cohort_end_date
FROM tmp_045_og_278_1787233518
LIMIT 1;

-- ---- statement 1153 ----
SELECT number_exposures
FROM tmp_045_og_278_1787233518
LIMIT 1;

-- ---- statement 1154 ----
SELECT days_prescribed
FROM tmp_045_og_278_1787233518
LIMIT 1;

-- ---- statement 1155 ----
SELECT xyz_win1
FROM tmp_045_og_278_1787233518
LIMIT 1;

-- ---- statement 1156 ----
SELECT xyz_win2
FROM tmp_045_og_278_1787233518
LIMIT 1;

-- ---- statement 1157 ----
SELECT xyz_win3
FROM tmp_045_og_278_1787233518
LIMIT 1;

-- ---- statement 1158 ----
SELECT * FROM og_298_1787233519 WHERE FALSE;

-- ---- statement 1159 ----
CREATE TEMPORARY TABLE 
og_298_1787233519 AS
SELECT q01.*, ROW_NUMBER() OVER (ORDER BY cohort_definition_id) AS strata_id
FROM (
  SELECT DISTINCT cohort_definition_id
  FROM tmp_045_og_278_1787233518
) q01;

-- ---- statement 1160 ----
SELECT *
FROM og_298_1787233519;

-- ---- statement 1161 ----
SELECT strata_id, SUM(id_aey) AS denominator
FROM (
  SELECT q01.*, 1.0 AS id_aey
  FROM (
    SELECT strata_id, subject_id, xyz_win1, xyz_win2, xyz_win3
    FROM tmp_045_og_278_1787233518
    INNER JOIN og_298_1787233519
      ON (tmp_045_og_278_1787233518.cohort_definition_id = og_298_1787233519.cohort_definition_id)
  ) q01
) q01
GROUP BY strata_id;

-- ---- statement 1162 ----
SELECT strata_id, xyz_win1, SUM(id_aey) AS count
FROM (
  SELECT q01.*, 1.0 AS id_aey
  FROM (
    SELECT strata_id, subject_id, xyz_win1, xyz_win2, xyz_win3
    FROM tmp_045_og_278_1787233518
    INNER JOIN og_298_1787233519
      ON (tmp_045_og_278_1787233518.cohort_definition_id = og_298_1787233519.cohort_definition_id)
  ) q01
) q01
GROUP BY strata_id, xyz_win1;

-- ---- statement 1163 ----
SELECT strata_id, xyz_win2, SUM(id_aey) AS count
FROM (
  SELECT q01.*, 1.0 AS id_aey
  FROM (
    SELECT strata_id, subject_id, xyz_win1, xyz_win2, xyz_win3
    FROM tmp_045_og_278_1787233518
    INNER JOIN og_298_1787233519
      ON (tmp_045_og_278_1787233518.cohort_definition_id = og_298_1787233519.cohort_definition_id)
  ) q01
) q01
GROUP BY strata_id, xyz_win2;

-- ---- statement 1164 ----
SELECT strata_id, xyz_win3, SUM(id_aey) AS count
FROM (
  SELECT q01.*, 1.0 AS id_aey
  FROM (
    SELECT strata_id, subject_id, xyz_win1, xyz_win2, xyz_win3
    FROM tmp_045_og_278_1787233518
    INNER JOIN og_298_1787233519
      ON (tmp_045_og_278_1787233518.cohort_definition_id = og_298_1787233519.cohort_definition_id)
  ) q01
) q01
GROUP BY strata_id, xyz_win3;

-- ---- statement 1165 ----
DROP TABLE tmp_045_og_278_1787233518;

-- ---- statement 1166 ----
SELECT COUNT(*) AS n
FROM person;
