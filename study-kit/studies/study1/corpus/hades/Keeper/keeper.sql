-- Combined Keeper SQL (5 files from output/rendered_pg/Keeper/inst/sql)

-- ---- ComputeCohortConfusion.sql ----
SELECT SUM(true_positive) AS true_positives,
  SUM(true_negative) AS true_negatives,
  SUM(false_positive) AS false_positives,
  SUM(false_negative) AS false_negatives,
  certainty
FROM (
  SELECT CASE WHEN is_case = 1 AND has_match = 1 AND within_window = 1 THEN 1 ELSE 0 END AS true_positive,
    CASE WHEN is_case = 0 AND has_match = 0 THEN 1 ELSE 0 END AS true_negative,
    CASE WHEN is_case = 0 AND has_match = 1 AND within_window = 1 THEN 1 ELSE 0 END AS false_positive,
    CASE WHEN is_case = 1 AND has_match = 0 THEN 1 ELSE 0 END AS false_negative,
    certainty
  FROM (
    SELECT subject_id,
      is_case,
      certainty,
      MAX(has_match) AS has_match,
      MAX(within_window) AS within_window
    FROM (
      SELECT reference_cohort.subject_id,
        is_case,
        certainty,
        CASE WHEN cohort.subject_id IS NULL THEN 0 ELSE 1 END AS has_match,
        1 AS within_window
      FROM results.@reference_cohort_table reference_cohort
      LEFT JOIN results.cohort cohort
        ON reference_cohort.subject_id = cohort.subject_id
          AND cohort.cohort_definition_id = -1
          AND (CAST(cohort.cohort_start_date AS DATE) - CAST(observation_period_start_date AS DATE)) >= @washout_period
          AND cohort.cohort_start_date <= observation_period_end_date
      WHERE reference_cohort.cohort_definition_id = @reference_cohort_definition_id
        AND (reference_cohort.cohort_start_date IS NULL OR (CAST(reference_cohort.cohort_start_date AS DATE) - CAST(observation_period_start_date AS DATE)) >= @washout_period)
    ) tmp
    GROUP BY subject_id,
      is_case,
      certainty
  ) tmp2
) tmp3
GROUP BY certainty;

-- ---- CreateKeeperCohort.sql ----
DROP TABLE IF EXISTS cohort;
CREATE TEMP TABLE cohort
AS
SELECT
subject_id,
	generated_id,
	cohort_start_date
FROM
(
	SELECT subject_id,
		ROW_NUMBER() OVER (ORDER BY MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)) AS generated_id,
		cohort_start_date
	FROM cohort
	WHERE cohort_definition_id = -1
) tmp
WHERE generated_id <= @sample_size;
ANALYZE cohort
;

-- ---- CreateSensCohortRatios.sql ----
DROP TABLE IF EXISTS concept_ratios;
CREATE TEMP TABLE concept_ratios
AS
WITH doi_persons  AS (
	SELECT DISTINCT person_id
	FROM cdm.condition_occurrence
	INNER JOIN cdm.concept_ancestor
	  ON condition_concept_id = descendant_concept_id
	WHERE ancestor_concept_id IN (
	  SELECT concept_id
	  FROM concept_sets
	  WHERE concept_set_name = 'doi'
	)
)
 SELECT
concept_id,
	concept_name,
	vocabulary_id,
	concept_set_name,
	concept_person_count,
	concept_doi_person_count,
	doi_person_count,
	person_count,
	concept_doi_person_count / CAST(concept_person_count AS NUMERIC) AS ppv
FROM
(
	SELECT concept_id,
		concept_name,
		vocabulary_id,
		concept_set_name,
		SUM(concept_person_count) AS concept_person_count,
		SUM(concept_doi_person_count) AS concept_doi_person_count
	FROM (
		(SELECT concept_id,
		  concept_name,
		  vocabulary_id,
		  concept_set_name,
		  COUNT(*) AS concept_person_count,
		  SUM(CASE WHEN doi_persons.person_id IS NOT NULL THEN 1 ELSE 0 END) AS concept_doi_person_count
		FROM (
			SELECT DISTINCT person_id,
				concept_id,
				concept_name,
				vocabulary_id,
				concept_set_name
			FROM cdm.drug_exposure
			INNER JOIN cdm.concept_ancestor
			  ON drug_concept_id = descendant_concept_id
			INNER JOIN concept_sets
			  ON ancestor_concept_id = concept_id
			WHERE concept_set_name IN ('drugs')
		) tmp
		LEFT JOIN doi_persons
		  ON tmp.person_id = doi_persons.person_id
		GROUP BY concept_id,
		  concept_name,
		  vocabulary_id,
		  concept_set_name)
		UNION ALL
		(SELECT concept_id,
		  concept_name,
		  vocabulary_id,
		  concept_set_name,
		  COUNT(*) AS concept_person_count,
		  SUM(CASE WHEN doi_persons.person_id IS NOT NULL THEN 1 ELSE 0 END) AS concept_doi_person_count
		FROM (
			SELECT DISTINCT person_id,
				concept_id,
				concept_name,
				vocabulary_id,
				concept_set_name
			FROM cdm.condition_occurrence
			INNER JOIN cdm.concept_ancestor
			  ON condition_concept_id = descendant_concept_id
			INNER JOIN concept_sets
			  ON ancestor_concept_id = concept_id
			WHERE concept_set_name IN ('symptoms', 'complications')
		) tmp
		LEFT JOIN doi_persons
		  ON tmp.person_id = doi_persons.person_id
		GROUP BY concept_id,
		  concept_name,
		  vocabulary_id,
		  concept_set_name)
		UNION ALL
		(SELECT concept_id,
		  concept_name,
		  vocabulary_id,
		  concept_set_name,
		  COUNT(*) AS concept_person_count,
		  SUM(CASE WHEN doi_persons.person_id IS NOT NULL THEN 1 ELSE 0 END) AS concept_doi_person_count
		FROM (
			SELECT DISTINCT person_id,
				concept_id,
				concept_name,
				vocabulary_id,
				concept_set_name
			FROM cdm.observation
			INNER JOIN cdm.concept_ancestor
			  ON observation_concept_id = descendant_concept_id
			INNER JOIN concept_sets
			  ON ancestor_concept_id = concept_id
			WHERE concept_set_name IN ('symptoms')
		) tmp
		LEFT JOIN doi_persons
		  ON tmp.person_id = doi_persons.person_id
		GROUP BY concept_id,
		  concept_name,
		  vocabulary_id,
		  concept_set_name)
		UNION ALL
		(SELECT concept_id,
		  concept_name,
		  vocabulary_id,
		  concept_set_name,
		  COUNT(*) AS concept_person_count,
		  SUM(CASE WHEN doi_persons.person_id IS NOT NULL THEN 1 ELSE 0 END) AS concept_doi_person_count
		FROM (
			SELECT DISTINCT person_id,
				concept_id,
				concept_name,
				vocabulary_id,
				concept_set_name
			FROM cdm.procedure_occurrence
			INNER JOIN cdm.concept_ancestor
			  ON procedure_concept_id = descendant_concept_id
			INNER JOIN concept_sets
			  ON ancestor_concept_id = concept_id
			WHERE concept_set_name IN ('diagnosticProcedures', 'treatmentProcedures')
		) tmp
		LEFT JOIN doi_persons
		  ON tmp.person_id = doi_persons.person_id
		GROUP BY concept_id,
		  concept_name,
		  vocabulary_id,
		  concept_set_name)
		UNION ALL
		(SELECT concept_id,
		  concept_name,
		  vocabulary_id,
		  concept_set_name,
		  COUNT(*) AS concept_person_count,
		  SUM(CASE WHEN doi_persons.person_id IS NOT NULL THEN 1 ELSE 0 END) AS concept_doi_person_count
		FROM (
			SELECT DISTINCT person_id,
				concept_id,
				concept_name,
				vocabulary_id,
				concept_set_name
			FROM cdm.measurement
			INNER JOIN cdm.concept_ancestor
			  ON measurement_concept_id = descendant_concept_id
			INNER JOIN concept_sets
			  ON ancestor_concept_id = concept_id
			WHERE concept_set_name IN ('measurements')
		) tmp
		LEFT JOIN doi_persons
		  ON tmp.person_id = doi_persons.person_id
		GROUP BY concept_id,
		  concept_name,
		  vocabulary_id,
		  concept_set_name)
	) concept_counts
	GROUP BY concept_id,
		concept_name,
		vocabulary_id,
		concept_set_name
) unique_concept_counts
CROSS JOIN (
	SELECT COUNT(*) AS doi_person_count
	FROM doi_persons
) doi_person_count
CROSS JOIN (
	SELECT COUNT(*) AS person_count
	FROM cdm.person
) person_count;
ANALYZE concept_ratios
;

-- ---- CreateSensitiveCohort.sql ----
DROP TABLE IF EXISTS doi_cohort;
DROP TABLE IF EXISTS combi_cohort;
-- #doi_cohort
CREATE TEMP TABLE doi_cohort
AS
SELECT
condition_occurrence.person_id AS subject_id,
	MIN(condition_start_date) AS cohort_start_date
FROM
cdm.condition_occurrence
INNER JOIN cdm.concept_ancestor
	ON condition_concept_id = descendant_concept_id
INNER JOIN cdm.observation_period
	ON condition_occurrence.person_id = observation_period.person_id
		AND condition_start_date >= observation_period_start_date
		AND condition_start_date <= observation_period_end_date
WHERE ancestor_concept_id IN (
	SELECT concept_id
	FROM concept_sets
	WHERE concept_set_name = 'doi'
)
GROUP BY condition_occurrence.person_id;
ANALYZE doi_cohort
;
-- #combi_cohort
CREATE TEMP TABLE combi_cohort
AS
SELECT
events.person_id AS subject_id,
	MIN(start_date) AS cohort_start_date
FROM
(
	SELECT person_id,
		drug_exposure_start_date AS start_date,
		'drugs' AS category
	FROM cdm.drug_exposure
	INNER JOIN cdm.concept_ancestor
	  ON drug_concept_id = descendant_concept_id
	INNER JOIN concept_ratios
	  ON ancestor_concept_id = concept_id
	WHERE concept_set_name IN ('drugs')
		AND ppv > 0.1
	UNION ALL
	SELECT person_id,
		procedure_date AS start_date,
		'treatmentProcedures' AS category
	FROM cdm.procedure_occurrence
	INNER JOIN cdm.concept_ancestor
	  ON procedure_concept_id = descendant_concept_id
	INNER JOIN concept_ratios
	  ON ancestor_concept_id = concept_id
	WHERE concept_set_name IN ('treatmentProcedures')
		AND ppv > 0.1
	UNION ALL
	SELECT person_id,
		observation_date AS start_date,
		'symptoms' AS category
	FROM cdm.observation
	INNER JOIN cdm.concept_ancestor
	  ON observation_concept_id = descendant_concept_id
	INNER JOIN concept_ratios
	  ON ancestor_concept_id = concept_id
	WHERE concept_set_name IN ('symptoms')
		AND ppv > 0.1
	UNION ALL
	SELECT person_id,
		condition_start_date AS start_date,
		'symptoms' AS category
	FROM cdm.condition_occurrence
	INNER JOIN cdm.concept_ancestor
	  ON condition_concept_id = descendant_concept_id
	INNER JOIN concept_ratios
	  ON ancestor_concept_id = concept_id
	WHERE concept_set_name IN ('symptoms')
		AND ppv > 0.1
	UNION ALL
	SELECT person_id,
		condition_start_date AS start_date,
		'complications' AS category
	FROM cdm.condition_occurrence
	INNER JOIN cdm.concept_ancestor
	  ON condition_concept_id = descendant_concept_id
	INNER JOIN concept_ratios
	  ON ancestor_concept_id = concept_id
	WHERE concept_set_name IN ('complications')
		AND ppv > 0.1
	UNION ALL
	SELECT person_id,
		procedure_date AS start_date,
		'diagnosticProcedures' AS category
	FROM cdm.procedure_occurrence
	INNER JOIN cdm.concept_ancestor
	  ON procedure_concept_id = descendant_concept_id
	INNER JOIN concept_ratios
	  ON ancestor_concept_id = concept_id
	WHERE concept_set_name IN ('diagnosticProcedures')
		AND ppv > 0.1
	UNION ALL
	SELECT person_id,
		measurement_date AS start_date,
		'measurements' AS category
	FROM cdm.measurement
	INNER JOIN cdm.concept_ancestor
	  ON measurement_concept_id = descendant_concept_id
	INNER JOIN concept_ratios
	  ON ancestor_concept_id = concept_id
	WHERE concept_set_name IN ('measurements')
		AND ppv > 0.1
	) events
INNER JOIN cdm.observation_period
	ON events.person_id = observation_period.person_id
		AND start_date >= observation_period_start_date
		AND start_date <= observation_period_end_date
WHERE events.person_id NOT IN (SELECT subject_id FROM doi_cohort)
GROUP BY events.person_id
HAVING COUNT(DISTINCT category) >= 2;
ANALYZE combi_cohort
;
DELETE FROM results.cohort
WHERE cohort_definition_id = -1;
INSERT INTO results.cohort (cohort_definition_id, subject_id, cohort_start_date, cohort_end_date)
SELECT CAST(-1 AS BIGINT) AS cohort_definition_id,
	subject_id,
	cohort_start_date,
	cohort_start_date AS cohort_end_date
FROM (
	SELECT subject_id, 
		cohort_start_date
	FROM doi_cohort
	UNION ALL
	SELECT subject_id, 
		cohort_start_date
	FROM combi_cohort
) tmp;

-- ---- Keeper.sql ----
DROP TABLE IF EXISTS full_concept_sets;
DROP TABLE IF EXISTS demographics;
DROP TABLE IF EXISTS presentation;
DROP TABLE IF EXISTS visits;
DROP TABLE IF EXISTS symptoms;
DROP TABLE IF EXISTS prior_disease;
DROP TABLE IF EXISTS post_disease;
DROP TABLE IF EXISTS prior_drugs;
DROP TABLE IF EXISTS post_drugs;
DROP TABLE IF EXISTS prior_treatment_procedures;
DROP TABLE IF EXISTS post_treatment_procedures;
DROP TABLE IF EXISTS alternative_diagnoses;
DROP TABLE IF EXISTS diagnostic_procedures;
DROP TABLE IF EXISTS measurements;
DROP TABLE IF EXISTS death;
CREATE TEMP TABLE full_concept_sets
AS
SELECT
concept_id,
	concept_set_name,
	CASE
	  WHEN MIN(target) = 0 AND MAX(target) = 1 THEN 2
	  ELSE MAX(target)
	END AS target
FROM
concept_sets
GROUP BY concept_id,
	concept_set_name;
ANALYZE full_concept_sets
;
-- Demographics
CREATE TEMP TABLE demographics
AS
SELECT
CAST(subject_id AS VARCHAR) AS person_id,
  cohort_start_date,
	generated_id,
	FLOOR((CAST(cohort_start_date AS DATE) - CAST(TO_DATE(TO_CHAR(year_of_birth,'0000')||'-'||TO_CHAR(COALESCE(month_of_birth, 1),'00')||'-'||TO_CHAR(COALESCE(day_of_birth, 1),'00'), 'YYYY-MM-DD') AS DATE)) / 365.25) AS age,
	gender_concept_id,
	gender_concept.concept_name AS gender_concept_name,
	(CAST(observation_period_start_date AS DATE) - CAST(cohort_start_date AS DATE)) AS observation_start_day,
	(CAST(observation_period_end_date AS DATE) - CAST(cohort_start_date AS DATE)) AS observation_end_day,
	race_concept_id,
	CASE WHEN race_concept.concept_name IS NULL THEN '' ELSE race_concept.concept_name END AS race_concept_name,
	ethnicity_concept_id,
	CASE WHEN ethnicity_concept.concept_name IS NULL THEN '' ELSE ethnicity_concept.concept_name END AS ethnicity_concept_name,
	1 AS target
FROM
cohort cohort
INNER JOIN cdm.person
	ON person.person_id = cohort.subject_id
INNER JOIN cdm.observation_period
	ON observation_period.person_id = cohort.subject_id
		AND observation_period_start_date <= cohort_start_date
		AND observation_period_end_date >= cohort_start_date
INNER JOIN cdm.concept gender_concept
	ON gender_concept.concept_id = gender_concept_id
LEFT JOIN cdm.concept race_concept
	ON race_concept.concept_id = race_concept_id
		AND race_concept_id != 0
LEFT JOIN cdm.concept ethnicity_concept
	ON ethnicity_concept.concept_id = ethnicity_concept_id
		AND ethnicity_concept_id != 0;
ANALYZE demographics
;
-- Presentation
CREATE TEMP TABLE presentation
AS
SELECT
generated_id,
	concept_id,
	concept_name,
	extra_data,
	MAX(COALESCE(target, -1)) AS target
FROM
(
  -- Condition occurrences
	SELECT generated_id,
		concept.concept_id,
		concept.concept_name,	
		CASE 
			WHEN type_concept.concept_name IS NOT NULL AND status_concept.concept_name IS NOT NULL THEN CONCAT(type_concept.concept_name, ', ', status_concept.concept_name)
			WHEN type_concept.concept_name IS NOT NULL THEN type_concept.concept_name
			WHEN status_concept.concept_name IS NOT NULL THEN status_concept.concept_name
			ELSE ''
		END AS extra_data,
		target
	FROM cohort cohort
	INNER JOIN cdm.condition_occurrence
		ON condition_occurrence.person_id = cohort.subject_id
			AND condition_start_date = cohort_start_date
	INNER JOIN cdm.concept 
		ON condition_concept_id = concept.concept_id
	LEFT JOIN cdm.concept type_concept
		ON condition_type_concept_id = type_concept.concept_id
			AND condition_type_concept_id != 0
	LEFT JOIN cdm.concept status_concept
		ON condition_status_concept_id = status_concept.concept_id
			AND condition_status_concept_id != 0
	LEFT JOIN full_concept_sets full_concept_sets
		ON condition_concept_id = full_concept_sets.concept_id
	WHERE condition_concept_id != 0
	UNION ALL
	-- observations
	SELECT generated_id,
		observation_concept_id AS concept_id,
		concept.concept_name,
		CASE 
			WHEN value_as_concept_id != 0 AND value_concept.concept_name IS NOT NULL THEN value_concept.concept_name
			WHEN value_as_number IS NOT NULL THEN CONCAT(
				value_as_number,
				CASE WHEN unit_concept_id = 0 OR unit_concept.concept_name IS NULL THEN '' ELSE CONCAT(' ', unit_concept.concept_name) END
			)
			WHEN value_as_string IS NOT NULL THEN value_as_string
			ELSE ''
		END AS extra_data,
		target
	FROM cohort cohort
	INNER JOIN cdm.observation
		ON cohort.subject_id = observation.person_id
			AND observation_date = cohort_start_date
	INNER JOIN cdm.concept 
		ON observation_concept_id = concept.concept_id
	LEFT JOIN cdm.concept value_concept
		ON value_as_concept_id = value_concept.concept_id
	LEFT JOIN cdm.concept unit_concept
		ON unit_concept_id = unit_concept.concept_id
	LEFT JOIN full_concept_sets full_concept_sets
		ON observation_concept_id = full_concept_sets.concept_id
	WHERE observation_concept_id != 0
	) tmp
GROUP BY generated_id,
	concept_id,
	concept_name,
	extra_data;
ANALYZE presentation
;
-- Visits
CREATE TEMP TABLE visits
AS
SELECT
generated_id,
	(CAST(visit_start_date AS DATE) - CAST(cohort_start_date AS DATE)) AS start_day,
	(CAST(visit_end_date AS DATE) - CAST(cohort_start_date AS DATE)) AS end_day,	
	visit_concept.concept_id,
	CASE WHEN visit_concept.concept_id = 0 THEN '' ELSE visit_concept.concept_name END AS concept_name,
	CASE WHEN specialty.concept_name IS NULL OR specialty.concept_id = 0 THEN '' ELSE specialty.concept_name END AS extra_data,
	1 AS target
FROM
cohort cohort
INNER JOIN cdm.visit_occurrence
	ON visit_occurrence.person_id = cohort.subject_id
		AND (CAST(visit_end_date AS DATE) - CAST(cohort_start_date AS DATE)) >= -30
		AND (CAST(visit_start_date AS DATE) - CAST(cohort_start_date AS DATE)) <= 30
INNER JOIN cdm.concept visit_concept
	ON visit_concept_id = visit_concept.concept_id
LEFT JOIN cdm.provider
	ON visit_occurrence.provider_id = provider.provider_id
LEFT JOIN cdm.concept specialty
	ON provider.specialty_concept_id = specialty.concept_id;
ANALYZE visits
;
-- Prior symptoms [-30,0)
CREATE TEMP TABLE symptoms
AS
SELECT
generated_id,
	start_day,
	concept_id,
	concept_name,
	MAX(target) AS target
FROM
(
	SELECT generated_id,
		(CAST(condition_start_date AS DATE) - CAST(cohort_start_date AS DATE)) AS start_day,
		condition_concept_id AS concept_id,
		concept_name,
		target		
	FROM cohort cohort
	INNER JOIN cdm.condition_occurrence
		ON cohort.subject_id = condition_occurrence.person_id
			AND condition_start_date < cohort_start_date
			AND (CAST(cohort_start_date AS DATE) - CAST(condition_start_date AS DATE)) <= 30
	INNER JOIN cdm.concept 
		ON condition_concept_id = concept.concept_id
	INNER JOIN full_concept_sets full_concept_sets
		ON condition_concept_id = full_concept_sets.concept_id
	WHERE concept_set_name = 'symptoms'
		AND full_concept_sets.concept_id NOT IN (SELECT concept_id FROM full_concept_sets WHERE concept_set_name IN ('doi', 'complications'))
	UNION ALL 	
	SELECT generated_id,
		(CAST(observation_date AS DATE) - CAST(cohort_start_date AS DATE)) AS start_day,
		observation_concept_id AS concept_id,
		concept_name,
		target		
	FROM cohort cohort
	INNER JOIN cdm.observation
		ON cohort.subject_id = observation.person_id
			AND observation_date < cohort_start_date
			AND (CAST(cohort_start_date AS DATE) - CAST(observation_date AS DATE)) <= 30
	INNER JOIN cdm.concept 
		ON observation_concept_id = concept.concept_id
	INNER JOIN full_concept_sets full_concept_sets
		ON observation_concept_id = full_concept_sets.concept_id
	WHERE concept_set_name = 'symptoms'
		AND full_concept_sets.concept_id NOT IN (SELECT concept_id FROM full_concept_sets WHERE concept_set_name IN ('doi', 'complications'))
) tmp
GROUP BY generated_id,
	start_day,
	concept_id,
	concept_name;
ANALYZE symptoms
;
-- Prior disease history
CREATE TEMP TABLE prior_disease
AS
SELECT
generated_id,
	(CAST(condition_start_date AS DATE) - CAST(cohort_start_date AS DATE)) AS start_day,
	condition_concept_id AS concept_id,
	concept_name,
	MAX(target) AS target
FROM
cohort cohort
INNER JOIN cdm.condition_occurrence
	ON cohort.subject_id = condition_occurrence.person_id
		AND condition_start_date < cohort_start_date
INNER JOIN cdm.concept 
	ON condition_concept_id = concept.concept_id
INNER JOIN full_concept_sets full_concept_sets
	ON condition_concept_id = full_concept_sets.concept_id
WHERE concept_set_name IN ('doi', 'complications')
GROUP BY generated_id,
	(CAST(condition_start_date AS DATE) - CAST(cohort_start_date AS DATE)),
	condition_concept_id,
	concept_name;
ANALYZE prior_disease
;
-- Post disease history
CREATE TEMP TABLE post_disease
AS
SELECT
generated_id,
	(CAST(condition_start_date AS DATE) - CAST(cohort_start_date AS DATE)) AS start_day,
	condition_concept_id AS concept_id,
	concept_name,
	MAX(target) AS target
FROM
cohort cohort
INNER JOIN cdm.condition_occurrence
	ON cohort.subject_id = condition_occurrence.person_id
		AND condition_start_date > cohort_start_date
INNER JOIN cdm.concept 
	ON condition_concept_id = concept.concept_id
INNER JOIN full_concept_sets full_concept_sets
	ON condition_concept_id = full_concept_sets.concept_id
WHERE concept_set_name IN ('doi', 'complications')
GROUP BY generated_id,
	(CAST(condition_start_date AS DATE) - CAST(cohort_start_date AS DATE)),
	condition_concept_id,
	concept_name;
ANALYZE post_disease
;
-- Drugs prior 
CREATE TEMP TABLE prior_drugs
AS
SELECT
generated_id,
	(CAST(drug_era_start_date AS DATE) - CAST(cohort_start_date AS DATE)) AS start_day,
	(CAST(drug_era_end_date AS DATE) - CAST(cohort_start_date AS DATE)) AS end_day,
	drug_concept_id AS concept_id,
	concept_name,
	MAX(target) AS target
FROM
cohort cohort
INNER JOIN cdm.drug_era
	ON cohort.subject_id = drug_era.person_id
		AND drug_era_start_date < cohort_start_date
INNER JOIN cdm.concept 
	ON drug_concept_id = concept.concept_id
INNER JOIN full_concept_sets full_concept_sets
	ON drug_concept_id = full_concept_sets.concept_id
WHERE concept_set_name = 'drugs'
GROUP BY generated_id,
	(CAST(drug_era_start_date AS DATE) - CAST(cohort_start_date AS DATE)),
	(CAST(drug_era_end_date AS DATE) - CAST(cohort_start_date AS DATE)),
	drug_concept_id,
	concept_name;
ANALYZE prior_drugs
;
-- Drugs after 
CREATE TEMP TABLE post_drugs
AS
SELECT
generated_id,
	(CAST(drug_era_start_date AS DATE) - CAST(cohort_start_date AS DATE)) AS start_day,
	(CAST(drug_era_end_date AS DATE) - CAST(cohort_start_date AS DATE)) AS end_day,
	drug_concept_id AS concept_id,
	concept_name,
	MAX(target) AS target
FROM
cohort cohort
INNER JOIN cdm.drug_era
	ON cohort.subject_id = drug_era.person_id
		AND drug_era_start_date >= cohort_start_date
INNER JOIN cdm.concept 
	ON drug_concept_id = concept.concept_id
INNER JOIN full_concept_sets full_concept_sets
	ON drug_concept_id = full_concept_sets.concept_id
WHERE concept_set_name = 'drugs'
GROUP BY generated_id,
	(CAST(drug_era_start_date AS DATE) - CAST(cohort_start_date AS DATE)),
	(CAST(drug_era_end_date AS DATE) - CAST(cohort_start_date AS DATE)),
	drug_concept_id,
	concept_name;
ANALYZE post_drugs
;
-- Treatment procedures prior 
CREATE TEMP TABLE prior_treatment_procedures
AS
SELECT
generated_id,
	(CAST(procedure_date AS DATE) - CAST(cohort_start_date AS DATE)) AS start_day,
	procedure_concept_id AS concept_id,
	concept_name,
	MAX(target) AS target
FROM
cohort cohort
INNER JOIN cdm.procedure_occurrence
	ON cohort.subject_id = procedure_occurrence.person_id
		AND procedure_date < cohort_start_date
INNER JOIN cdm.concept 
	ON procedure_concept_id = concept.concept_id
INNER JOIN full_concept_sets full_concept_sets
	ON procedure_concept_id = full_concept_sets.concept_id
WHERE concept_set_name = 'treatmentProcedures'
GROUP BY generated_id,
	(CAST(procedure_date AS DATE) - CAST(cohort_start_date AS DATE)),
	procedure_concept_id,
	concept_name;
ANALYZE prior_treatment_procedures
;
-- Treatment procedures after 
CREATE TEMP TABLE post_treatment_procedures
AS
SELECT
generated_id,
	(CAST(procedure_date AS DATE) - CAST(cohort_start_date AS DATE)) AS start_day,
	procedure_concept_id AS concept_id,
	concept_name,
	MAX(target) AS target
FROM
cohort cohort
INNER JOIN cdm.procedure_occurrence
	ON cohort.subject_id = procedure_occurrence.person_id
		AND procedure_date >= cohort_start_date
INNER JOIN cdm.concept 
	ON procedure_concept_id = concept.concept_id
INNER JOIN full_concept_sets full_concept_sets
	ON procedure_concept_id = full_concept_sets.concept_id
WHERE concept_set_name = 'treatmentProcedures'
GROUP BY generated_id,
	(CAST(procedure_date AS DATE) - CAST(cohort_start_date AS DATE)),
	procedure_concept_id,
	concept_name;
ANALYZE post_treatment_procedures
;
-- alternative diagnosis within +-90 days
CREATE TEMP TABLE alternative_diagnoses
AS
SELECT
generated_id,
	(CAST(condition_start_date AS DATE) - CAST(cohort_start_date AS DATE)) AS start_day,
	condition_concept_id AS concept_id,
	concept_name,
	0 AS target
FROM
cohort cohort
INNER JOIN cdm.condition_occurrence
	ON cohort.subject_id = condition_occurrence.person_id
		AND (CAST(condition_start_date AS DATE) - CAST(cohort_start_date AS DATE)) >= -90
		AND (CAST(condition_start_date AS DATE) - CAST(cohort_start_date AS DATE)) <= 90
INNER JOIN cdm.concept 
	ON condition_concept_id = concept.concept_id
INNER JOIN full_concept_sets full_concept_sets
	ON condition_concept_id = full_concept_sets.concept_id
WHERE concept_set_name = 'alternativeDiagnosis'
GROUP BY generated_id,
	(CAST(condition_start_date AS DATE) - CAST(cohort_start_date AS DATE)),
	condition_concept_id,
	concept_name;
ANALYZE alternative_diagnoses
;
-- Diagnostic procedures within +-30 days 
CREATE TEMP TABLE diagnostic_procedures
AS
SELECT
generated_id,
	(CAST(procedure_date AS DATE) - CAST(cohort_start_date AS DATE)) AS start_day,
	procedure_concept_id AS concept_id,
	concept_name,
	MAX(target) AS target
FROM
cohort cohort
INNER JOIN cdm.procedure_occurrence
	ON cohort.subject_id = procedure_occurrence.person_id
		AND (CAST(procedure_date AS DATE) - CAST(cohort_start_date AS DATE)) >= -30
		AND (CAST(procedure_date AS DATE) - CAST(cohort_start_date AS DATE)) <= 30
INNER JOIN cdm.concept 
	ON procedure_concept_id = concept.concept_id
INNER JOIN full_concept_sets full_concept_sets
	ON procedure_concept_id = full_concept_sets.concept_id
WHERE concept_set_name = 'diagnosticProcedures'
GROUP BY generated_id,
	(CAST(procedure_date AS DATE) - CAST(cohort_start_date AS DATE)),
	procedure_concept_id,
	concept_name;
ANALYZE diagnostic_procedures
;
-- Measurements within +-30 days 
CREATE TEMP TABLE measurements
AS
SELECT
generated_id,
	start_day,
	concept_id,
	concept_name,
	extra_data,
	MAX(target) AS target
FROM
(
	SELECT generated_id,
		(CAST(measurement_date AS DATE) - CAST(cohort_start_date AS DATE)) AS start_day,
		measurement_concept_id AS concept_id,
		concept.concept_name,
		CASE 
			WHEN value_as_concept_id != 0 AND value_concept.concept_name IS NOT NULL THEN value_concept.concept_name
			WHEN value_as_number IS NOT NULL THEN CONCAT(
				CASE WHEN operator_concept_id = 0 OR operator_concept.concept_name IS NULL THEN '' ELSE operator_concept.concept_name END,
				value_as_number,
				CASE WHEN unit_concept_id = 0 OR unit_concept.concept_name IS NULL THEN '' ELSE CONCAT(' ', unit_concept.concept_name) END,
				CASE 
					WHEN range_low IS NULL OR range_high IS NULL THEN '' 
					ELSE 
						CASE 
							WHEN value_as_number > range_high THEN ', abnormal - high'
							WHEN value_as_number < range_low THEN ', abnormal - low'
							ELSE ', normal'
						END
				END
			)
			ELSE ''
		END AS extra_data,
		target
	FROM cohort cohort
	INNER JOIN cdm.measurement
		ON cohort.subject_id = measurement.person_id
			AND (CAST(measurement_date AS DATE) - CAST(cohort_start_date AS DATE)) >= -30
			AND (CAST(measurement_date AS DATE) - CAST(cohort_start_date AS DATE)) <= 30
	INNER JOIN cdm.concept 
		ON measurement_concept_id = concept.concept_id
	INNER JOIN full_concept_sets full_concept_sets
		ON measurement_concept_id = full_concept_sets.concept_id
	LEFT JOIN cdm.concept value_concept
		ON value_as_concept_id = value_concept.concept_id
	LEFT JOIN cdm.concept unit_concept
		ON unit_concept_id = unit_concept.concept_id
	LEFT JOIN cdm.concept operator_concept
		ON operator_concept_id = operator_concept.concept_id
	WHERE concept_set_name = 'measurements'
) tmp
GROUP BY generated_id,
	start_day,
	concept_id,
	concept_name,
	extra_data;
ANALYZE measurements
;
-- Death
CREATE TEMP TABLE death
AS
SELECT
generated_id,
	(CAST(death_date AS DATE) - CAST(cohort_start_date AS DATE)) AS start_day,
	cause_concept_id AS concept_id,
	CASE WHEN concept_name IS NULL THEN 'Death' ELSE CONCAT('Death due to ', concept_name) END AS concept_name,
	1 AS target
FROM
cohort cohort
INNER JOIN cdm.death
	ON cohort.subject_id = death.person_id
		AND death_date > cohort_start_date
LEFT JOIN cdm.concept 
	ON cause_concept_id = concept_id;
ANALYZE death
;
