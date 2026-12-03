-- Combined MethodEvaluation SQL (23 files from output/rendered_pg/MethodEvaluation/inst/sql)

-- ---- sql_server/CohortSourceCodes.sql ----
SELECT codeset_id,
	concept.concept_id,
	concept.concept_name,
	source_value,
	source_concept.vocabulary_id AS source_vocabulary_id,
	source_concept_id,
	source_concept.concept_name AS source_concept_name,
	event_year,
	event_month,
	person_count
FROM (
	SELECT codeset_id,
		concept_id,
		condition_source_value AS source_value,
		condition_source_concept_id AS source_concept_id,
		EXTRACT(YEAR FROM condition_start_date) AS event_year,
		EXTRACT(MONTH FROM condition_start_date) AS event_month,
		COUNT(DISTINCT observation_period.person_id) AS person_count
	FROM Codesets
	INNER JOIN cdm.condition_occurrence
		ON condition_concept_id = concept_id
	INNER JOIN cdm.observation_period
		ON condition_occurrence.person_id = observation_period.person_id
			AND condition_start_date >= observation_period_start_date
			AND condition_start_date <= observation_period_end_date
	GROUP BY codeset_id,
		concept_id,
		condition_source_value,
		condition_source_concept_id,
		EXTRACT(YEAR FROM condition_start_date),
		EXTRACT(MONTH FROM condition_start_date)
	UNION ALL
	SELECT codeset_id,
		concept_id,
		drug_source_value AS source_value,
		drug_source_concept_id AS source_concept_id,
		EXTRACT(YEAR FROM drug_exposure_start_date) AS event_year,
		EXTRACT(MONTH FROM drug_exposure_start_date) AS event_month,
		COUNT(DISTINCT observation_period.person_id) AS person_count
	FROM Codesets
	INNER JOIN cdm.drug_exposure
		ON drug_concept_id = concept_id
	INNER JOIN cdm.observation_period
		ON drug_exposure.person_id = observation_period.person_id
			AND drug_exposure_start_date >= observation_period_start_date
			AND drug_exposure_start_date <= observation_period_end_date
	GROUP BY codeset_id,
		concept_id,
		drug_source_value,
		drug_source_concept_id,
		EXTRACT(YEAR FROM drug_exposure_start_date),
		EXTRACT(MONTH FROM drug_exposure_start_date)
	UNION ALL
	SELECT codeset_id,
		concept_id,
		procedure_source_value AS source_value,
		procedure_source_concept_id AS source_concept_id,
		EXTRACT(YEAR FROM procedure_date) AS event_year,
		EXTRACT(MONTH FROM procedure_date) AS event_month,
		COUNT(DISTINCT observation_period.person_id) AS person_count
	FROM Codesets
	INNER JOIN cdm.procedure_occurrence
		ON procedure_concept_id = concept_id
	INNER JOIN cdm.observation_period
		ON procedure_occurrence.person_id = observation_period.person_id
			AND procedure_date >= observation_period_start_date
			AND procedure_date <= observation_period_end_date
	GROUP BY codeset_id,
		concept_id,
		procedure_source_value,
		procedure_source_concept_id,
		EXTRACT(YEAR FROM procedure_date),
		EXTRACT(MONTH FROM procedure_date)
	UNION ALL
	SELECT codeset_id,
		concept_id,
		measurement_source_value AS source_value,
		measurement_source_concept_id AS source_concept_id,
		EXTRACT(YEAR FROM measurement_date) AS event_year,
		EXTRACT(MONTH FROM measurement_date) AS event_month,
		COUNT(DISTINCT observation_period.person_id) AS person_count
	FROM Codesets
	INNER JOIN cdm.measurement
		ON measurement_concept_id = concept_id
	INNER JOIN cdm.observation_period
		ON measurement.person_id = observation_period.person_id
			AND measurement_date >= observation_period_start_date
			AND measurement_date <= observation_period_end_date
	GROUP BY codeset_id,
		concept_id,
		measurement_source_value,
		measurement_source_concept_id,
		EXTRACT(YEAR FROM measurement_date),
		EXTRACT(MONTH FROM measurement_date)
	UNION ALL
	SELECT codeset_id,
		concept_id,
		observation_source_value AS source_value,
		observation_source_concept_id AS source_concept_id,
		EXTRACT(YEAR FROM observation_date) AS event_year,
		EXTRACT(MONTH FROM observation_date) AS event_month,
		COUNT(DISTINCT observation_period.person_id) AS person_count
	FROM Codesets
	INNER JOIN cdm.observation
		ON observation_concept_id = concept_id
	INNER JOIN cdm.observation_period
		ON observation.person_id = observation_period.person_id
			AND observation_date >= observation_period_start_date
			AND observation_date <= observation_period_end_date
	GROUP BY codeset_id,
		concept_id,
		observation_source_value,
		observation_source_concept_id,
		EXTRACT(YEAR FROM observation_date),
		EXTRACT(MONTH FROM observation_date)
	UNION ALL
	SELECT codeset_id,
		concept_id,
		visit_source_value AS source_value,
		visit_source_concept_id AS source_concept_id,
		EXTRACT(YEAR FROM visit_start_date) AS event_year,
		EXTRACT(MONTH FROM visit_start_date) AS event_month,
		COUNT(DISTINCT observation_period.person_id) AS person_count
	FROM Codesets
	INNER JOIN cdm.visit_occurrence
		ON visit_concept_id = concept_id
	INNER JOIN cdm.observation_period
		ON visit_occurrence.person_id = observation_period.person_id
			AND visit_start_date >= observation_period_start_date
			AND visit_start_date <= observation_period_end_date
	GROUP BY codeset_id,
		concept_id,
		visit_source_value,
		visit_source_concept_id,
		EXTRACT(YEAR FROM visit_start_date),
		EXTRACT(MONTH FROM visit_start_date)
	) person_counts
INNER JOIN cdm.concept
	ON person_counts.concept_id = concept.concept_id
LEFT JOIN cdm.concept source_concept
	ON source_concept_id = source_concept.concept_id;

-- ---- sql_server/CopyOutcomes.sql ----
DROP TABLE IF EXISTS results.cohort;
CREATE TABLE results.cohort 
 AS
SELECT
cohort_definition_id, cohort_start_date, cohort_end_date, subject_id 
FROM
(
-- Add new outcomes:
SELECT cohort_definition_id, 
	cohort_start_date, 
	NULL AS cohort_end_date, 
	subject_id 
FROM temp_outcomes 
	UNION ALL
-- Copy old outcomes:
	SELECT to_copy.new_outcome_id AS cohort_definition_id,
		cohort_start_date,
		cohort_end_date,
		subject_id
	FROM results.cohort
	INNER JOIN to_copy to_copy
	ON cohort_definition_id = to_copy.outcome_id
) temp
;

-- ---- sql_server/CreateCohortTable.sql ----
DROP TABLE IF EXISTS results.cohort;
CREATE TABLE results.cohort (
	cohort_definition_id INT,
	subject_id BIGINT,
	cohort_start_date DATE,
	cohort_end_date DATE
	);
DROP TABLE IF EXISTS cohort_inclusion;
DROP TABLE IF EXISTS cohort_inc_result;
DROP TABLE IF EXISTS cohort_inc_stats;
DROP TABLE IF EXISTS cohort_summary_stats;
CREATE TEMP TABLE cohort_inclusion  (cohort_definition_id INT NOT NULL,
	rule_sequence INT NOT NULL,
	name VARCHAR(255) NULL,
	description VARCHAR(1000) NULL
	);
CREATE TEMP TABLE cohort_inc_result  (cohort_definition_id INT NOT NULL,
	inclusion_rule_mask BIGINT NOT NULL,
	person_count BIGINT NOT NULL
	);
CREATE TEMP TABLE cohort_inc_stats  (cohort_definition_id INT NOT NULL,
	rule_sequence INT NOT NULL,
	person_count BIGINT NOT NULL,
	gain_count BIGINT NOT NULL,
	person_total BIGINT NOT NULL
	);
CREATE TEMP TABLE cohort_summary_stats  (cohort_definition_id INT NOT NULL,
	base_count BIGINT NOT NULL,
	final_count BIGINT NOT NULL
	);

-- ---- sql_server/CreateExposedCohorts.sql ----
/************************************************************************
@file CreateExposedCohorts.sql
Copyright 2026 Observational Health Data Sciences and Informatics
This file is part of MethodEvaluation
Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at
    http://www.apache.org/licenses/LICENSE-2.0
Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
************************************************************************/
DROP TABLE IF EXISTS cohort_person;
--HINT DISTRIBUTE_ON_KEY(subject_id)
CREATE TEMP TABLE cohort_person
AS
SELECT
ROW_NUMBER() OVER (ORDER BY cohort_definition_id, subject_id, cohort_start_date) AS row_id,
  cohort_definition_id,
	subject_id,
	cohort_start_date,
	cohort_end_date,
	observation_period_end_date,
	era_number
FROM
(
	SELECT 
		cohort_definition_id,
		subject_id,
		(cohort_start_date + 0*INTERVAL'1 day') AS cohort_start_date,
			CASE WHEN (cohort_end_date + 0*INTERVAL'1 day') > observation_period_end_date THEN observation_period_end_date ELSE (cohort_end_date + 0*INTERVAL'1 day') END AS cohort_end_date,
		observation_period_start_date,
		observation_period_end_date,
		era_number
	FROM 
	(
	SELECT drug_concept_id AS cohort_definition_id, 
		person_id AS subject_id,
		drug_era_start_date AS cohort_start_date, 
		drug_era_end_date AS cohort_end_date,
		ROW_NUMBER () OVER (PARTITION BY drug_concept_id, person_id ORDER BY drug_era_start_date) AS era_number
	FROM cdm.drug_era 
	WHERE drug_concept_id IN ()
	) exposure
	INNER JOIN cdm.observation_period
		ON observation_period.person_id = exposure.subject_id
		AND cohort_start_date >= observation_period_start_date
		AND cohort_start_date <= observation_period_end_date
) unfiltered
WHERE cohort_start_date <= observation_period_end_date
	AND cohort_end_date >= (cohort_start_date + 2 - 1*INTERVAL'1 day')
	AND cohort_start_date >= (observation_period_start_date + 183*INTERVAL'1 day')
;
ANALYZE cohort_person
;

-- ---- sql_server/CreateOmopHois.sql ----
/************************************************************************
Copyright 2026 Observational Health Data Sciences and Informatics
This file is part of MethodEvaluation
Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at
    http://www.apache.org/licenses/LICENSE-2.0
Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
************************************************************************/
DROP TABLE IF EXISTS results.cohort;
CREATE TABLE results.cohort (
	cohort_definition_id INT NOT NULL,
	cohort_start_date DATE NOT NULL,
	cohort_end_date DATE NULL,
	subject_id BIGINT NOT NULL
	);
-- Acute Liver Injury
-- 1. Broad definition
INSERT INTO results.cohort (
	subject_id,
	cohort_start_date,
	cohort_end_date,
	cohort_definition_id
	)
SELECT DISTINCT person_id,
	condition_start_date,
	condition_end_date,
	500000301
FROM cdm.condition_occurrence
WHERE condition_concept_id IN (
		SELECT descendant_concept_id
		FROM cdm.concept_ancestor
		WHERE ancestor_concept_id IN (
				SELECT standard.concept_id
				FROM cdm.concept icd9
				INNER JOIN cdm.concept_relationship
					ON concept_id_1 = icd9.concept_id
				INNER JOIN cdm.concept standard
					ON concept_id_2 = standard.concept_id
				WHERE relationship_id = 'Maps to'
					AND icd9.vocabulary_id = 'ICD9CM'
					AND standard.standard_concept = 'S'
					AND standard.domain_id = 'Condition'
					AND (
						icd9.concept_code LIKE '277.4'
						OR icd9.concept_code LIKE '570%'
						OR icd9.concept_code LIKE '572.2'
						OR icd9.concept_code LIKE '572.4%'
						OR icd9.concept_code LIKE '573%'
						OR icd9.concept_code LIKE '576.8'
						OR icd9.concept_code LIKE '782.4'
						OR icd9.concept_code LIKE '789.1%'
						OR icd9.concept_code LIKE '790.4%'
						OR icd9.concept_code LIKE '794.8%'
						)
				)
		);
-- Acute Kidney Injury
-- 1. Broad definition
INSERT INTO results.cohort (
	subject_id,
	cohort_start_date,
	cohort_end_date,
	cohort_definition_id
	)
SELECT DISTINCT person_id,
	condition_start_date,
	condition_end_date,
	500000401
FROM cdm.condition_occurrence
WHERE condition_concept_id IN (
		SELECT descendant_concept_id
		FROM cdm.concept_ancestor
		WHERE ancestor_concept_id IN (
				SELECT standard.concept_id
				FROM cdm.concept icd9
				INNER JOIN cdm.concept_relationship
					ON concept_id_1 = icd9.concept_id
				INNER JOIN cdm.concept standard
					ON concept_id_2 = standard.concept_id
				WHERE relationship_id = 'Maps to'
					AND icd9.vocabulary_id = 'ICD9CM'
					AND standard.standard_concept = 'S'
					AND standard.domain_id = 'Condition'
					AND icd9.concept_code LIKE '584%'
				)
		);
-- Acute Myocardial Infarction
-- 1. Broad definition 
INSERT INTO results.cohort (
	subject_id,
	cohort_start_date,
	cohort_end_date,
	cohort_definition_id
	)
-- get cases with diagnostic code irrespective of hospitalization
SELECT DISTINCT person_id,
	condition_start_date,
	condition_end_date,
	500000801
FROM cdm.condition_occurrence
WHERE condition_concept_id IN (
		SELECT descendant_concept_id
		FROM cdm.concept_ancestor
		WHERE ancestor_concept_id IN (
				SELECT standard.concept_id
				FROM cdm.concept icd9
				INNER JOIN cdm.concept_relationship
					ON concept_id_1 = icd9.concept_id
				INNER JOIN cdm.concept standard
					ON concept_id_2 = standard.concept_id
				WHERE relationship_id = 'Maps to'
					AND icd9.vocabulary_id = 'ICD9CM'
					AND standard.standard_concept = 'S'
					AND standard.domain_id = 'Condition'
					AND (
						icd9.concept_code LIKE '410%'
						OR icd9.concept_code LIKE '411.1'
						OR icd9.concept_code LIKE '411.8'
						)
				)
		)
UNION
-- add the angina during hospitalization
SELECT DISTINCT o.person_id,
	o.condition_start_date,
	o.condition_end_date,
	500000801
FROM cdm.condition_occurrence o
INNER JOIN cdm.visit_occurrence v
	ON v.person_id = o.person_id
		AND o.condition_start_date >= v.visit_start_date
		AND o.condition_start_date <= v.visit_end_date
		AND v.visit_concept_id IN (9203 /* ER */, 9201 /* Inpatient*/)
WHERE o.condition_concept_id IN (
		SELECT descendant_concept_id
		FROM cdm.concept_ancestor
		WHERE ancestor_concept_id IN (
				SELECT standard.concept_id
				FROM cdm.concept icd9
				INNER JOIN cdm.concept_relationship
					ON concept_id_1 = icd9.concept_id
				INNER JOIN cdm.concept standard
					ON concept_id_2 = standard.concept_id
				WHERE relationship_id = 'Maps to'
					AND icd9.vocabulary_id = 'ICD9CM'
					AND standard.standard_concept = 'S'
					AND standard.domain_id = 'Condition'
					AND icd9.concept_code = '413.9'
				)
		);
-- GI Bleed
-- 3. Narrow definition and diagnostic procedure without hospitalization
INSERT INTO results.cohort (
	subject_id,
	cohort_start_date,
	cohort_end_date,
	cohort_definition_id
	)
SELECT DISTINCT person_id,
	condition_start_date,
	condition_end_date,
	500001003
FROM cdm.condition_occurrence
WHERE condition_concept_id IN (
		SELECT descendant_concept_id
		FROM cdm.concept_ancestor
		WHERE ancestor_concept_id IN (
				SELECT standard.concept_id
				FROM cdm.concept icd9
				INNER JOIN cdm.concept_relationship
					ON concept_id_1 = icd9.concept_id
				INNER JOIN cdm.concept standard
					ON concept_id_2 = standard.concept_id
				WHERE relationship_id = 'Maps to'
					AND icd9.vocabulary_id = 'ICD9CM'
					AND standard.standard_concept = 'S'
					AND standard.domain_id = 'Condition'
					AND icd9.concept_code IN ('534.20', '535.01', '533.20', '533.0', '534.0', '534.2', '532.21', '535.31', '531.31', '533.00', '533.21', '531.21', '532.00', '534.00', '532.2', '531.0', '532.01', '534.31', '535.11', '535.00', '531.20', '531.00', '534.01', '532.0', '534.21', '531.2', '533.2', '533.01', '534.30', '531.01', '532.20', '532.60', '532.61', '534.40', '534.41', '532.41', '533.4', '531.60', '531.40', '531.61', '531.6', '531.4', '534.61', '533.6', '532.6', '532.4', '532.40', '534.4', '534.60', '534.6', '531.41', '578', '456.0', '530.82', '530.21', '530.7', '456.20', '535.71', '772.4', '533.41', '533.40', '578.0', '535.21', '784.8', '533.60', '535.61', '533.61', '578.1')
				)
		);

-- ---- sql_server/GetExposedCohorts.sql ----
/************************************************************************
@file GetExposedCohorts.sql
Copyright 2026 Observational Health Data Sciences and Informatics
This file is part of MethodEvaluation
Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at
    http://www.apache.org/licenses/LICENSE-2.0
Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
************************************************************************/
SELECT row_id,
	cohort_definition_id AS exposure_id,
	CAST(subject_id AS VARCHAR(30)) AS person_id,
	cohort_start_date,
	(CAST(cohort_end_date AS DATE) - CAST(cohort_start_date AS DATE)) AS days_at_risk,
	(CAST(observation_period_end_date AS DATE) - CAST(cohort_start_date AS DATE)) AS days_observed,
	era_number
FROM cohort_person

-- ---- sql_server/GetOutcomes.sql ----
/************************************************************************
@file GetOutcomes.sql
Copyright 2026 Observational Health Data Sciences and Informatics
This file is part of MethodEvaluation
Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at
    http://www.apache.org/licenses/LICENSE-2.0
Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
************************************************************************/
SELECT row_id,
	outcome_id,
	SUM(within_observation) AS y_itt,
	SUM(within_cohort) AS y,
	MIN(time_to_event) AS time_to_event
FROM (
	SELECT DISTINCT	exposure.row_id,
		outcome.outcome_id,
		CASE 
			WHEN outcome_date <= exposure.cohort_end_date THEN 1
			ELSE 0
		END AS within_cohort,
		1 AS within_observation,
		(CAST(outcome_date AS DATE) - CAST(exposure.cohort_start_date AS DATE)) AS time_to_event
	FROM cohort_person exposure
	INNER JOIN exposure_outcome exposure_outcome
	ON exposure_outcome.exposure_id = exposure.cohort_definition_id
	INNER JOIN (
		SELECT cohort_definition_id AS outcome_id,
		  subject_id AS person_id,
		  cohort_start_date AS outcome_date
		FROM results.cohort co1
		) outcome
	ON outcome.person_id = exposure.subject_id
		AND outcome_date >= exposure.cohort_start_date
		AND outcome_date <= exposure.observation_period_end_date
		AND outcome.outcome_id = exposure_outcome.outcome_id
	) tmp
GROUP BY row_id,
	outcome_id;

-- ---- sql_server/GetPriorOutcomes.sql ----
/************************************************************************
@file GetPriorOutcomes.sql
Copyright 2026 Observational Health Data Sciences and Informatics
This file is part of MethodEvaluation
Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at
    http://www.apache.org/licenses/LICENSE-2.0
Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
************************************************************************/
SELECT exposure.row_id,
	outcome.outcome_id
FROM cohort_person exposure
INNER JOIN exposure_outcome exposure_outcome
ON exposure_outcome.exposure_id = exposure.cohort_definition_id
INNER JOIN (
	SELECT cohort_definition_id AS outcome_id,
	  subject_id AS person_id,
	  cohort_start_date AS outcome_date
	FROM results.cohort co1
) outcome
ON outcome.person_id = exposure.subject_id
	AND outcome_date < exposure.cohort_start_date
	AND outcome.outcome_id = exposure_outcome.outcome_id
GROUP BY exposure.row_id,
	outcome.outcome_id;

-- ---- sql_server/MDRR.sql ----
/************************************************************************
@file MDRR.sql
Copyright 2026 Observational Health Data Sciences and Informatics
This file is part of MethodEvaluation
Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at
    http://www.apache.org/licenses/LICENSE-2.0
Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
************************************************************************/
CREATE TEMP TABLE drug_prev_count
AS
SELECT
drug_concept_id AS drug_concept_id,
	FLOOR((EXTRACT(YEAR FROM drug_era_start_date) - year_of_birth) / 10) AS age_group,
	gender_concept_id,
	COUNT(person.person_id) AS person_count
FROM
(
	SELECT person_id AS person_id,
		drug_concept_id,
		MIN(drug_era_start_date) AS drug_era_start_date
	FROM cdm.drug_era
	WHERE drug_concept_id IN (1,2,3)
	GROUP BY person_id,
		drug_concept_id
	) persons_with_drug
INNER JOIN cdm.person
	ON persons_with_drug.person_id = person.person_id
GROUP BY drug_concept_id,
	FLOOR((EXTRACT(YEAR FROM drug_era_start_date) - year_of_birth) / 10),
	gender_concept_id;
ANALYZE drug_prev_count
;
CREATE TEMP TABLE condition_prev_count
AS
SELECT
condition_concept_id AS condition_concept_id,
	FLOOR((EXTRACT(YEAR FROM condition_era_start_date) - year_of_birth) / 10) AS age_group,
	gender_concept_id,
	COUNT(person.person_id) AS person_count
FROM
(
	SELECT person_id AS person_id,
		condition_concept_id,
		MIN(condition_era_start_date) AS condition_era_start_date
	FROM results.cohort
	WHERE condition_concept_id IN (1,2,3)
	GROUP BY person_id,
		condition_concept_id
	) persons_with_condition
INNER JOIN cdm.person
	ON persons_with_condition.person_id = person.person_id
GROUP BY condition_concept_id,
	FLOOR((EXTRACT(YEAR FROM condition_era_start_date) - year_of_birth) / 10),
	gender_concept_id;
ANALYZE condition_prev_count
;
CREATE TEMP TABLE prev_count
AS
SELECT
FLOOR((EXTRACT(YEAR FROM observation_period_start_date) - year_of_birth) / 10) AS age_group,
	gender_concept_id,
	COUNT(person.person_id) AS person_count
FROM
(
	SELECT person_id,
		min(observation_period_start_date) AS observation_period_start_date
	FROM cdm.observation_period
	GROUP BY person_id
	) observation_period
INNER JOIN cdm.person
	ON observation_period.person_id = person.person_id
GROUP BY FLOOR((EXTRACT(YEAR FROM observation_period_start_date) - year_of_birth) / 10),
	gender_concept_id;
ANALYZE prev_count
;
CREATE TEMP TABLE mdrr
AS
SELECT
drug_concept_id,
	condition_concept_id,
	SUM(drug_person_count) AS drug_person_count,
	SUM(condition_person_count) AS condition_person_count,
	SUM(person_count) AS person_count,
	SUM(expected_count) AS expected_count,
	CASE 
		WHEN SUM(expected_count) > 0.01
			THEN POWER(1 + ((1.96 + 0.842) / (2 * SQRT(SUM(expected_count)))), 2)
		ELSE POWER(1 + ((1.96 + 0.842) / (2 * SQRT(0.01))), 2)
		END AS mdrr
FROM
(
	SELECT dc.drug_concept_id,
		cc.condition_concept_id,
		cc.gender_concept_id,
		cc.age_group,
		dc.person_count AS drug_person_count,
		cc.person_count AS condition_person_count,
		pc.person_count AS person_count,
		dc.person_count * (cc.person_count / CAST(pc.person_count AS NUMERIC)) AS expected_count
	FROM condition_prev_count cc
	INNER JOIN prev_count pc
		ON cc.age_group = pc.age_group
			AND cc.gender_concept_id = pc.gender_concept_id
	INNER JOIN drug_prev_count dc
		ON cc.age_group = dc.age_group
			AND cc.gender_concept_id = dc.gender_concept_id
	) per_age_sex
GROUP BY drug_concept_id,
  condition_concept_id;
ANALYZE mdrr
;
TRUNCATE TABLE drug_prev_count;
DROP TABLE drug_prev_count;
TRUNCATE TABLE condition_prev_count;
DROP TABLE condition_prev_count;
TRUNCATE TABLE prev_count;
DROP TABLE prev_count;

-- ---- sql_server/MDRR_Drop_temp_tables.sql ----
TRUNCATE TABLE mdrr;
DROP TABLE mdrr;

-- ---- sql_server/NegativeControls.sql ----
/************************************************************************
Copyright 2026 Observational Health Data Sciences and Informatics
This file is part of MethodEvaluation
Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at
    http://www.apache.org/licenses/LICENSE-2.0
Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
************************************************************************/
INSERT INTO  results.cohort (cohort_definition_id, subject_id, cohort_start_date, cohort_end_date)
SELECT ancestor_concept_id AS cohort_definition_id,
	condition_occurrence.person_id AS subject_id,
	MIN(condition_start_date) AS cohort_start_date,
	MIN(condition_start_date) AS cohort_end_date
FROM cdm.condition_occurrence
INNER JOIN cdm.concept_ancestor
	ON condition_concept_id = descendant_concept_id
WHERE ancestor_concept_id IN (@outcome_ids)
GROUP BY ancestor_concept_id,
	person_id;

-- ---- sql_server/NestingCohorts.sql ----
/************************************************************************
Copyright 2026 Observational Health Data Sciences and Informatics
This file is part of MethodEvaluation
Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at
    http://www.apache.org/licenses/LICENSE-2.0
Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
************************************************************************/
INSERT INTO  results.cohort (cohort_definition_id, subject_id, cohort_start_date, cohort_end_date)
SELECT ancestor_concept_id AS cohort_definition_id,
  	condition_occurrence.person_id AS subject_id,
  	MIN(condition_start_date) AS cohort_start_date,
  	observation_period_end_date AS cohort_end_date
FROM cdm.condition_occurrence
INNER JOIN cdm.concept_ancestor
	ON condition_concept_id = descendant_concept_id
INNER JOIN cdm.observation_period
  ON condition_occurrence.person_id = observation_period.person_id
    AND condition_start_date >= observation_period_start_date
    AND condition_start_date <= observation_period_end_date
WHERE ancestor_concept_id IN (@nesting_ids)
GROUP BY ancestor_concept_id,
	condition_occurrence.person_id,
	observation_period_end_date;
INSERT INTO  results.cohort (cohort_definition_id, subject_id, cohort_start_date, cohort_end_date)
SELECT ancestor_concept_id AS cohort_definition_id,
	procedure_occurrence.person_id AS subject_id,
	MIN(procedure_date) AS cohort_start_date,
  observation_period_end_date AS cohort_end_date
FROM cdm.procedure_occurrence
INNER JOIN cdm.concept_ancestor
	ON procedure_concept_id = descendant_concept_id
INNER JOIN cdm.observation_period
  ON procedure_occurrence.person_id = observation_period.person_id
    AND procedure_date >= observation_period_start_date
    AND procedure_date <= observation_period_end_date
WHERE ancestor_concept_id IN (@nesting_ids)
GROUP BY ancestor_concept_id,
	procedure_occurrence.person_id,
	observation_period_end_date;

-- ---- sql_server/ObservedPerCalendarMonth.sql ----
SELECT starts.event_year,
	starts.event_month,
	start_count,
	end_count
FROM (
	SELECT EXTRACT(YEAR FROM observation_period_start_date) AS event_year,
		EXTRACT(MONTH FROM observation_period_start_date) AS event_month,
		COUNT(*) AS start_count
	FROM cdm.observation_period
	GROUP BY EXTRACT(YEAR FROM observation_period_start_date),
		EXTRACT(MONTH FROM observation_period_start_date)
	) starts
FULL JOIN (
	SELECT EXTRACT(YEAR FROM observation_period_end_date) AS event_year,
		EXTRACT(MONTH FROM observation_period_end_date) AS event_month,
		COUNT(*) AS end_count
	FROM cdm.observation_period
	GROUP BY EXTRACT(YEAR FROM observation_period_end_date),
		EXTRACT(MONTH FROM observation_period_end_date)
	) ends
	ON starts.event_year = ends.event_year
		AND starts.event_month = ends.event_month

-- ---- sql_server/OrphanCodeSearch.sql ----
WITH drug_concept_count
AS (
	SELECT code,
		COUNT(*) AS drug_concept_count
	FROM orphan_codes
	INNER JOIN cdm.drug_exposure
		ON drug_source_concept_id = concept_id
	WHERE concept_id != 0
	GROUP BY code
	),
drug_code_count
AS (
	SELECT code,
		COUNT(*) AS drug_code_count
	FROM orphan_codes
	INNER JOIN cdm.drug_exposure
		ON drug_source_value = code
	WHERE concept_id = 0
	GROUP BY code
	),
condition_concept_count
AS (
	SELECT code,
		COUNT(*) AS condition_concept_count
	FROM orphan_codes
	INNER JOIN cdm.condition_occurrence
		ON condition_source_concept_id = concept_id
	WHERE concept_id != 0
	GROUP BY code
	),
condition_code_count
AS (
	SELECT code,
		COUNT(*) AS condition_code_count
	FROM orphan_codes
	INNER JOIN cdm.condition_occurrence
		ON condition_source_value = code
	WHERE concept_id = 0
	GROUP BY code
	),
procedure_concept_count
AS (
	SELECT code,
		COUNT(*) AS procedure_concept_count
	FROM orphan_codes
	INNER JOIN cdm.procedure_occurrence
		ON procedure_source_concept_id = concept_id
	WHERE concept_id != 0
	GROUP BY code
	),
procedure_code_count
AS (
	SELECT code,
		COUNT(*) AS procedure_code_count
	FROM orphan_codes
	INNER JOIN cdm.procedure_occurrence
		ON procedure_source_value = code
	WHERE concept_id = 0
	GROUP BY code
	),
device_concept_count
AS (
	SELECT code,
		COUNT(*) AS device_concept_count
	FROM orphan_codes
	INNER JOIN cdm.device_exposure
		ON device_source_concept_id = concept_id
	WHERE concept_id != 0
	GROUP BY code
	),
device_code_count
AS (
	SELECT code,
		COUNT(*) AS device_code_count
	FROM orphan_codes
	INNER JOIN cdm.device_exposure
		ON device_source_value = code
	WHERE concept_id = 0
	GROUP BY code
	),
measurement_concept_count
AS (
	SELECT code,
		COUNT(*) AS measurement_concept_count
	FROM orphan_codes
	INNER JOIN cdm.measurement
		ON measurement_source_concept_id = concept_id
	WHERE concept_id != 0
	GROUP BY code
	),
measurement_code_count
AS (
	SELECT code,
		COUNT(*) AS measurement_code_count
	FROM orphan_codes
	INNER JOIN cdm.measurement
		ON measurement_source_value = code
	WHERE concept_id = 0
	GROUP BY code
	),
observation_concept_count
AS (
	SELECT code,
		COUNT(*) AS observation_concept_count
	FROM orphan_codes
	INNER JOIN cdm.observation
		ON observation_source_concept_id = concept_id
	WHERE concept_id != 0
	GROUP BY code
	),
observation_code_count
AS (
	SELECT code,
		COUNT(*) AS observation_code_count
	FROM orphan_codes
	INNER JOIN cdm.observation
		ON observation_source_value = code
	WHERE concept_id = 0
	GROUP BY code
	)
SELECT orphan_codes.concept_id,
	orphan_codes.code,
	description,
	source_table,
	vocabulary_id,
	CASE 
		WHEN drug_concept_count IS NULL
			THEN 0
		ELSE drug_concept_count
		END + CASE 
		WHEN drug_code_count IS NULL
			THEN 0
		ELSE drug_code_count
		END AS drug_count,
	CASE 
		WHEN condition_concept_count IS NULL
			THEN 0
		ELSE condition_concept_count
		END + CASE 
		WHEN condition_code_count IS NULL
			THEN 0
		ELSE condition_code_count
		END AS condition_count,
	CASE 
		WHEN procedure_concept_count IS NULL
			THEN 0
		ELSE procedure_concept_count
		END + CASE 
		WHEN procedure_code_count IS NULL
			THEN 0
		ELSE procedure_code_count
		END AS procedure_count,
	CASE 
		WHEN device_concept_count IS NULL
			THEN 0
		ELSE device_concept_count
		END + CASE 
		WHEN device_code_count IS NULL
			THEN 0
		ELSE device_code_count
		END AS device_count,
	CASE 
		WHEN measurement_concept_count IS NULL
			THEN 0
		ELSE measurement_concept_count
		END + CASE 
		WHEN measurement_code_count IS NULL
			THEN 0
		ELSE measurement_code_count
		END AS measurement_count,
	CASE 
		WHEN observation_concept_count IS NULL
			THEN 0
		ELSE observation_concept_count
		END + CASE 
		WHEN observation_code_count IS NULL
			THEN 0
		ELSE observation_code_count
		END AS observation_count
FROM orphan_codes orphan_codes
LEFT JOIN drug_concept_count
	ON orphan_codes.code = drug_concept_count.code
LEFT JOIN drug_code_count
	ON orphan_codes.code = drug_code_count.code
LEFT JOIN condition_concept_count
	ON orphan_codes.code = condition_concept_count.code
LEFT JOIN condition_code_count
	ON orphan_codes.code = condition_code_count.code
LEFT JOIN procedure_concept_count
	ON orphan_codes.code = procedure_concept_count.code
LEFT JOIN procedure_code_count
	ON orphan_codes.code = procedure_code_count.code
LEFT JOIN device_concept_count
	ON orphan_codes.code = device_concept_count.code
LEFT JOIN device_code_count
	ON orphan_codes.code = device_code_count.code
LEFT JOIN measurement_concept_count
	ON orphan_codes.code = measurement_concept_count.code
LEFT JOIN measurement_code_count
	ON orphan_codes.code = measurement_code_count.code
LEFT JOIN observation_concept_count
	ON orphan_codes.code = observation_concept_count.code
LEFT JOIN observation_code_count
	ON orphan_codes.code = observation_code_count.code;

-- ---- sql_server/PrepareOrphanCodeSearch.sql ----
CREATE TEMP TABLE standard_concepts
AS
SELECT
standard.concept_id,
	standard.concept_name
FROM
cdm.concept ancestor
INNER JOIN cdm.concept_ancestor
	ON ancestor_concept_id = ancestor.concept_id
INNER JOIN cdm.concept standard
	ON descendant_concept_id = standard.concept_id
WHERE ancestor.concept_name = '@concept_name';
ANALYZE standard_concepts
;
CREATE TEMP TABLE mapped_source_codes
AS
SELECT
source_code.concept_id,
	source_code.concept_name
FROM
cdm.concept source_code
INNER JOIN cdm.concept_relationship
	ON concept_id_1 = source_code.concept_id
INNER JOIN standard_concepts standard
	ON concept_id_2 = standard.concept_id
WHERE concept_relationship.invalid_reason IS NULL
	AND relationship_id = 'Maps to';
ANALYZE mapped_source_codes
;
SELECT concept_id,
	code,
	source_table,
	description,
	vocabulary_id
INTO orphan_codes
FROM (	
	SELECT concept_id,
		concept_code AS code,
		concept_name AS description,
		CAST('concept' AS VARCHAR(21)) AS source_table,
		vocabulary_id
	FROM cdm.concept
	WHERE (
			@concept_name_clause
			)
		AND concept_id NOT IN (
			SELECT concept_id
			FROM standard_concepts
			)
		AND concept_id NOT IN (
			SELECT concept_id
			FROM mapped_source_codes
			)
	UNION
	SELECT source_concept_ID AS concept_id,
		source_code AS code,
		source_code_description AS description,
		CAST('source_to_concept_map' AS VARCHAR(21)) AS source_table,
		source_vocabulary_id AS vocabulary_id
	FROM cdm.source_to_concept_map
	WHERE (
			@source_code_description_clause
			)
		AND target_concept_id NOT IN (
			SELECT concept_id
			FROM standard_concepts
			)
	) temp

-- ---- sql_server/SampleExposedCohorts.sql ----
/************************************************************************
@file GetExposedCohorts.sql
Copyright 2026 Observational Health Data Sciences and Informatics
This file is part of MethodEvaluation
Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at
    http://www.apache.org/licenses/LICENSE-2.0
Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
************************************************************************/
--HINT DISTRIBUTE_ON_KEY(subject_id)
CREATE TEMP TABLE sampled_person
AS
SELECT
row_id,
	cohort_definition_id,
	subject_id,
	cohort_start_date,
	cohort_end_date,
	era_number
FROM
(
	SELECT ROW_NUMBER() OVER (ORDER BY MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)) AS rn,
		row_id,
		cohort_definition_id,
		subject_id,
		cohort_start_date,
		cohort_end_date,
		era_number
	FROM cohort_person
	WHERE cohort_definition_id IN (1,2,3)
) temp
WHERE rn <= 100000;
ANALYZE sampled_person
;

-- ---- sql_server/VignetteOutcomes.sql ----
/***********************************
File VignetteOutcomes.sql
***********************************/
DROP TABLE IF EXISTS results.@outcomesTable;
CREATE TABLE results.@outcomesTable
 AS
SELECT
ancestor_concept_id AS cohort_definition_id,
	condition_start_date AS cohort_start_date,
	condition_end_date AS cohort_end_date,
	condition_occurrence.person_id AS subject_id
FROM
cdm.condition_occurrence
INNER JOIN cdm.visit_occurrence
	ON condition_occurrence.visit_occurrence_id = visit_occurrence.visit_occurrence_id
INNER JOIN cdm.concept_ancestor
	ON condition_concept_id = descendant_concept_id
WHERE ancestor_concept_id IN (192671, 24609, 29735, 73754, 80004, 134718, 139099, 141932, 192367, 193739, 194997, 197236, 199074, 255573, 257007, 313459, 314658, 316084, 319843, 321596, 374366, 375292, 380094, 433753, 433811, 436665, 436676, 436940, 437784, 438134, 440358, 440374, 443617, 443800, 4084966, 4288310)
	AND visit_occurrence.visit_concept_id IN (9201, 9203);

-- ---- sql_server/ace_inhibitors.sql ----
CREATE TEMP TABLE Codesets  (codeset_id int NOT NULL,
  concept_id bigint NOT NULL
)
;
INSERT INTO Codesets (codeset_id, concept_id)
SELECT 0 as codeset_id, c.concept_id FROM (select distinct I.concept_id FROM
( 
  select concept_id from cdm.CONCEPT where (concept_id in (316866))
UNION  select c.concept_id
  from cdm.CONCEPT c
  join cdm.CONCEPT_ANCESTOR ca on c.concept_id = ca.descendant_concept_id
  WHERE c.invalid_reason is null
  and (ca.ancestor_concept_id in (316866))
) I
) C UNION ALL 
SELECT 3 as codeset_id, c.concept_id FROM (select distinct I.concept_id FROM
( 
  select concept_id from cdm.CONCEPT where (concept_id in (1335471,1340128,1341927,1363749,1308216,1310756,1373225,1331235,1334456,1342439))
UNION  select c.concept_id
  from cdm.CONCEPT c
  join cdm.CONCEPT_ANCESTOR ca on c.concept_id = ca.descendant_concept_id
  WHERE c.invalid_reason is null
  and (ca.ancestor_concept_id in (1335471,1340128,1341927,1363749,1308216,1310756,1373225,1331235,1334456,1342439))
) I
) C;
ANALYZE Codesets;
CREATE TEMP TABLE qualified_events
AS
SELECT
event_id, person_id, start_date, end_date, op_start_date, op_end_date, visit_occurrence_id
FROM
(
  select pe.event_id, pe.person_id, pe.start_date, pe.end_date, pe.op_start_date, pe.op_end_date, row_number() over (partition by pe.person_id order by pe.start_date ASC) as ordinal, cast(pe.visit_occurrence_id as bigint) as visit_occurrence_id
  FROM (-- Begin Primary Events
select P.ordinal as event_id, P.person_id, P.start_date, P.end_date, op_start_date, op_end_date, cast(P.visit_occurrence_id as bigint) as visit_occurrence_id
FROM
(
  select E.person_id, E.start_date, E.end_date,
         row_number() OVER (PARTITION BY E.person_id ORDER BY E.sort_date ASC, E.event_id) ordinal,
         OP.observation_period_start_date as op_start_date, OP.observation_period_end_date as op_end_date, cast(E.visit_occurrence_id as bigint) as visit_occurrence_id
  FROM 
  (
  -- Begin Drug Exposure Criteria
select C.person_id, C.drug_exposure_id as event_id, C.start_date, C.end_date,
  C.visit_occurrence_id,C.start_date as sort_date
from 
(
  select de.person_id,de.drug_exposure_id,de.drug_concept_id,de.visit_occurrence_id,days_supply,quantity,refills,de.drug_exposure_start_date as start_date, COALESCE(de.drug_exposure_end_date, (de.drug_exposure_start_date + de.days_supply*INTERVAL'1 day'), (de.drug_exposure_start_date + 1*INTERVAL'1 day')) as end_date 
  FROM cdm.DRUG_EXPOSURE de
JOIN Codesets cs on (de.drug_concept_id = cs.concept_id and cs.codeset_id = 3)
) C
-- End Drug Exposure Criteria
  ) E
	JOIN cdm.observation_period OP on E.person_id = OP.person_id and E.start_date >=  OP.observation_period_start_date and E.start_date <= op.observation_period_end_date
  WHERE (OP.OBSERVATION_PERIOD_START_DATE + 0*INTERVAL'1 day') <= E.START_DATE AND (E.START_DATE + 0*INTERVAL'1 day') <= OP.OBSERVATION_PERIOD_END_DATE
) P
-- End Primary Events
) pe
) QE
;
ANALYZE qualified_events
;
--- Inclusion Rule Inserts
CREATE TEMP TABLE Inclusion_0
AS
SELECT
0 as inclusion_rule_id, person_id, event_id
FROM
(
  select pe.person_id, pe.event_id
  FROM qualified_events pe
JOIN (
-- Begin Criteria Group
select 0 as index_id, person_id, event_id
FROM
(
  select E.person_id, E.event_id 
  FROM qualified_events E
  INNER JOIN
  (
    -- Begin Correlated Criteria
select 0 as index_id, cc.person_id, cc.event_id
from (SELECT p.person_id, p.event_id 
FROM qualified_events P
JOIN (
  -- Begin Condition Occurrence Criteria
SELECT C.person_id, C.condition_occurrence_id as event_id, C.start_date, C.end_date,
  C.visit_occurrence_id, C.start_date as sort_date
FROM 
(
  SELECT co.person_id,co.condition_occurrence_id,co.condition_concept_id,co.visit_occurrence_id,co.condition_start_date as start_date, COALESCE(co.condition_end_date, (co.condition_start_date + 1*INTERVAL'1 day')) as end_date 
  FROM cdm.CONDITION_OCCURRENCE co
  JOIN Codesets cs on (co.condition_concept_id = cs.concept_id and cs.codeset_id = 0)
) C
-- End Condition Occurrence Criteria
) A on A.person_id = P.person_id  AND A.START_DATE >= P.OP_START_DATE AND A.START_DATE <= P.OP_END_DATE AND A.START_DATE >= P.OP_START_DATE AND A.START_DATE <= P.OP_END_DATE ) cc 
GROUP BY cc.person_id, cc.event_id
HAVING COUNT(cc.event_id) >= 1
-- End Correlated Criteria
  ) CQ on E.person_id = CQ.person_id and E.event_id = CQ.event_id
  GROUP BY E.person_id, E.event_id
  HAVING COUNT(index_id) = 1
) G
-- End Criteria Group
) AC on AC.person_id = pe.person_id AND AC.event_id = pe.event_id
) Results
;
ANALYZE Inclusion_0
;
CREATE TEMP TABLE inclusion_events
AS
SELECT
inclusion_rule_id, person_id, event_id
FROM
(select inclusion_rule_id, person_id, event_id from Inclusion_0) I;
ANALYZE inclusion_events
;
TRUNCATE TABLE Inclusion_0;
DROP TABLE Inclusion_0;
CREATE TEMP TABLE included_events
AS
SELECT
event_id, person_id, start_date, end_date, op_start_date, op_end_date
FROM
(
  SELECT event_id, person_id, start_date, end_date, op_start_date, op_end_date, row_number() over (partition by person_id order by start_date ASC) as ordinal
  from
  (
    select Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date, SUM(coalesce(POWER(cast(2 as bigint), I.inclusion_rule_id), 0)) as inclusion_rule_mask
    from qualified_events Q
    LEFT JOIN inclusion_events I on I.person_id = Q.person_id and I.event_id = Q.event_id
    GROUP BY Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date
  ) MG -- matching groups
  -- the matching group with all bits set ( POWER(2,# of inclusion rules) - 1 = inclusion_rule_mask
  WHERE (MG.inclusion_rule_mask = POWER(cast(2 as bigint),1)-1)
) Results
;
ANALYZE included_events
;
-- custom era strategy
CREATE TEMP TABLE drugTarget
AS
WITH ctePersons(person_id)  AS (
	select distinct person_id from included_events
)
 SELECT
person_id, drug_exposure_start_date, drug_exposure_end_date
FROM
(
	select de.PERSON_ID, DRUG_EXPOSURE_START_DATE, COALESCE(DRUG_EXPOSURE_END_DATE, (DRUG_EXPOSURE_START_DATE + DAYS_SUPPLY*INTERVAL'1 day'), (DRUG_EXPOSURE_START_DATE + 1*INTERVAL'1 day')) as DRUG_EXPOSURE_END_DATE 
	FROM cdm.DRUG_EXPOSURE de
	JOIN ctePersons p on de.person_id = p.person_id
	JOIN Codesets cs on cs.codeset_id = 3 AND de.drug_concept_id = cs.concept_id
	UNION ALL
	select de.PERSON_ID, DRUG_EXPOSURE_START_DATE, COALESCE(DRUG_EXPOSURE_END_DATE, (DRUG_EXPOSURE_START_DATE + DAYS_SUPPLY*INTERVAL'1 day'), (DRUG_EXPOSURE_START_DATE + 1*INTERVAL'1 day')) as DRUG_EXPOSURE_END_DATE 
	FROM cdm.DRUG_EXPOSURE de
	JOIN ctePersons p on de.person_id = p.person_id
	JOIN Codesets cs on cs.codeset_id = 3 AND de.drug_source_concept_id = cs.concept_id
) E
;
ANALYZE drugTarget
;
CREATE TEMP TABLE strategy_ends
AS
SELECT
et.event_id, et.person_id, ERAS.era_end_date as end_date
FROM
included_events et
JOIN 
(
  select person_id, min(start_date) as era_start_date, (max(end_date) + -1 * 30*INTERVAL'1 day') as era_end_date
  from (
    select person_id, start_date, end_date, sum(is_start) over (partition by person_id order by start_date, is_start desc rows unbounded preceding) group_idx
    from (
      select person_id, start_date, end_date, 
        case when max(end_date) over (partition by person_id order by start_date rows between unbounded preceding and 1 preceding) >= start_date then 0 else 1 end is_start
      from (
        select person_id, drug_exposure_start_date as start_date, (DRUG_EXPOSURE_END_DATE + (30 + 0)*INTERVAL'1 day') as end_date
        FROM drugTarget
      ) DT
    ) ST
  ) GR
  group by person_id, group_idx
) ERAS on ERAS.person_id = et.person_id 
WHERE et.start_date between ERAS.era_start_date and ERAS.era_end_date;
ANALYZE strategy_ends
;
TRUNCATE TABLE drugTarget;
DROP TABLE drugTarget;
-- generate cohort periods into #final_cohort
CREATE TEMP TABLE cohort_rows
AS
SELECT
person_id, start_date, end_date
FROM
( -- first_ends
	select F.person_id, F.start_date, F.end_date
	FROM (
	  select I.event_id, I.person_id, I.start_date, CE.end_date, row_number() over (partition by I.person_id, I.event_id order by CE.end_date) as ordinal
	  from included_events I
	  join ( -- cohort_ends
-- cohort exit dates
-- By default, cohort exit at the event's op end date
select event_id, person_id, op_end_date as end_date from included_events
UNION ALL
-- End Date Strategy
SELECT event_id, person_id, end_date from strategy_ends
    ) CE on I.event_id = CE.event_id and I.person_id = CE.person_id and CE.end_date >= I.start_date
	) F
	WHERE F.ordinal = 1
) FE;
ANALYZE cohort_rows
;
CREATE TEMP TABLE final_cohort
AS
SELECT
person_id, min(start_date) as start_date, (max(end_date) + -1 * 0*INTERVAL'1 day') as end_date
FROM
(
  select person_id, start_date, end_date, sum(is_start) over (partition by person_id order by start_date, is_start desc rows unbounded preceding) group_idx
  from (
    select person_id, start_date, end_date, 
      case when max(end_date) over (partition by person_id order by start_date rows between unbounded preceding and 1 preceding) >= start_date then 0 else 1 end is_start
    from (
      select person_id, start_date, (end_date + 0*INTERVAL'1 day') as end_date
      from cohort_rows
    ) CR
  ) ST
) GR
group by person_id, group_idx;
ANALYZE final_cohort
;
DELETE FROM results.cohort where cohort_definition_id = 1;
INSERT INTO results.cohort (cohort_definition_id, subject_id, cohort_start_date, cohort_end_date)
select 1 as cohort_definition_id, person_id, start_date, end_date 
FROM final_cohort CO
;
TRUNCATE TABLE strategy_ends;
DROP TABLE strategy_ends;
TRUNCATE TABLE cohort_rows;
DROP TABLE cohort_rows;
TRUNCATE TABLE final_cohort;
DROP TABLE final_cohort;
TRUNCATE TABLE inclusion_events;
DROP TABLE inclusion_events;
TRUNCATE TABLE qualified_events;
DROP TABLE qualified_events;
TRUNCATE TABLE included_events;
DROP TABLE included_events;
TRUNCATE TABLE Codesets;
DROP TABLE Codesets;

-- ---- sql_server/acute_pancreatitis.sql ----
CREATE TEMP TABLE Codesets  (codeset_id int NOT NULL,
  concept_id bigint NOT NULL
)
;
INSERT INTO Codesets (codeset_id, concept_id)
SELECT 0 as codeset_id, c.concept_id FROM (select distinct I.concept_id FROM
( 
  select concept_id from cdm.CONCEPT where (concept_id in (199074))
UNION  select c.concept_id
  from cdm.CONCEPT c
  join cdm.CONCEPT_ANCESTOR ca on c.concept_id = ca.descendant_concept_id
  WHERE c.invalid_reason is null
  and (ca.ancestor_concept_id in (199074))
) I
) C;
ANALYZE Codesets;
CREATE TEMP TABLE qualified_events
AS
SELECT
event_id, person_id, start_date, end_date, op_start_date, op_end_date, visit_occurrence_id
FROM
(
  select pe.event_id, pe.person_id, pe.start_date, pe.end_date, pe.op_start_date, pe.op_end_date, row_number() over (partition by pe.person_id order by pe.start_date ASC) as ordinal, cast(pe.visit_occurrence_id as bigint) as visit_occurrence_id
  FROM (-- Begin Primary Events
select P.ordinal as event_id, P.person_id, P.start_date, P.end_date, op_start_date, op_end_date, cast(P.visit_occurrence_id as bigint) as visit_occurrence_id
FROM
(
  select E.person_id, E.start_date, E.end_date,
         row_number() OVER (PARTITION BY E.person_id ORDER BY E.sort_date ASC, E.event_id) ordinal,
         OP.observation_period_start_date as op_start_date, OP.observation_period_end_date as op_end_date, cast(E.visit_occurrence_id as bigint) as visit_occurrence_id
  FROM 
  (
  -- Begin Condition Occurrence Criteria
SELECT C.person_id, C.condition_occurrence_id as event_id, C.start_date, C.end_date,
  C.visit_occurrence_id, C.start_date as sort_date
FROM 
(
  SELECT co.person_id,co.condition_occurrence_id,co.condition_concept_id,co.visit_occurrence_id,co.condition_type_concept_id,co.condition_start_date as start_date, COALESCE(co.condition_end_date, (co.condition_start_date + 1*INTERVAL'1 day')) as end_date 
  FROM cdm.CONDITION_OCCURRENCE co
  JOIN Codesets cs on (co.condition_concept_id = cs.concept_id and cs.codeset_id = 0)
) C
JOIN cdm.VISIT_OCCURRENCE V on C.visit_occurrence_id = V.visit_occurrence_id and C.person_id = V.person_id
WHERE C.condition_type_concept_id  in (38000183,38000248,38000199,38000250,44786627,38000184)
AND V.visit_concept_id in (9203,9201)
-- End Condition Occurrence Criteria
  ) E
	JOIN cdm.observation_period OP on E.person_id = OP.person_id and E.start_date >=  OP.observation_period_start_date and E.start_date <= op.observation_period_end_date
  WHERE (OP.OBSERVATION_PERIOD_START_DATE + 0*INTERVAL'1 day') <= E.START_DATE AND (E.START_DATE + 0*INTERVAL'1 day') <= OP.OBSERVATION_PERIOD_END_DATE
) P
WHERE P.ordinal = 1
-- End Primary Events
) pe
) QE
;
ANALYZE qualified_events
;
--- Inclusion Rule Inserts
CREATE TEMP TABLE inclusion_events  (inclusion_rule_id bigint,
	person_id bigint,
	event_id bigint
);
CREATE TEMP TABLE included_events
AS
SELECT
event_id, person_id, start_date, end_date, op_start_date, op_end_date
FROM
(
  SELECT event_id, person_id, start_date, end_date, op_start_date, op_end_date, row_number() over (partition by person_id order by start_date ASC) as ordinal
  from
  (
    select Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date, SUM(coalesce(POWER(cast(2 as bigint), I.inclusion_rule_id), 0)) as inclusion_rule_mask
    from qualified_events Q
    LEFT JOIN inclusion_events I on I.person_id = Q.person_id and I.event_id = Q.event_id
    GROUP BY Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date
  ) MG -- matching groups
) Results
;
ANALYZE included_events
;
-- generate cohort periods into #final_cohort
CREATE TEMP TABLE cohort_rows
AS
SELECT
person_id, start_date, end_date
FROM
( -- first_ends
	select F.person_id, F.start_date, F.end_date
	FROM (
	  select I.event_id, I.person_id, I.start_date, CE.end_date, row_number() over (partition by I.person_id, I.event_id order by CE.end_date) as ordinal
	  from included_events I
	  join ( -- cohort_ends
-- cohort exit dates
-- By default, cohort exit at the event's op end date
select event_id, person_id, op_end_date as end_date from included_events
    ) CE on I.event_id = CE.event_id and I.person_id = CE.person_id and CE.end_date >= I.start_date
	) F
	WHERE F.ordinal = 1
) FE;
ANALYZE cohort_rows
;
CREATE TEMP TABLE final_cohort
AS
SELECT
person_id, min(start_date) as start_date, (max(end_date) + -1 * 0*INTERVAL'1 day') as end_date
FROM
(
  select person_id, start_date, end_date, sum(is_start) over (partition by person_id order by start_date, is_start desc rows unbounded preceding) group_idx
  from (
    select person_id, start_date, end_date, 
      case when max(end_date) over (partition by person_id order by start_date rows between unbounded preceding and 1 preceding) >= start_date then 0 else 1 end is_start
    from (
      select person_id, start_date, (end_date + 0*INTERVAL'1 day') as end_date
      from cohort_rows
    ) CR
  ) ST
) GR
group by person_id, group_idx;
ANALYZE final_cohort
;
DELETE FROM results.cohort where cohort_definition_id = 1;
INSERT INTO results.cohort (cohort_definition_id, subject_id, cohort_start_date, cohort_end_date)
select 1 as cohort_definition_id, person_id, start_date, end_date 
FROM final_cohort CO
;
TRUNCATE TABLE cohort_rows;
DROP TABLE cohort_rows;
TRUNCATE TABLE final_cohort;
DROP TABLE final_cohort;
TRUNCATE TABLE inclusion_events;
DROP TABLE inclusion_events;
TRUNCATE TABLE qualified_events;
DROP TABLE qualified_events;
TRUNCATE TABLE included_events;
DROP TABLE included_events;
TRUNCATE TABLE Codesets;
DROP TABLE Codesets;

-- ---- sql_server/gi_bleed.sql ----
CREATE TEMP TABLE Codesets  (codeset_id int NOT NULL,
  concept_id bigint NOT NULL
)
;
INSERT INTO Codesets (codeset_id, concept_id)
SELECT 2 as codeset_id, c.concept_id FROM (select distinct I.concept_id FROM
( 
  select concept_id from cdm.CONCEPT where (concept_id in (4280942,28779,198798,4112183,194382,192671,196436,4338225,194690,443530,194395,4048064))
UNION  select c.concept_id
  from cdm.CONCEPT c
  join cdm.CONCEPT_ANCESTOR ca on c.concept_id = ca.descendant_concept_id
  WHERE c.invalid_reason is null
  and (ca.ancestor_concept_id in (4280942,28779,198798,4112183,192671,4338225,194395,4048064))
) I
LEFT JOIN
(
  select concept_id from cdm.CONCEPT where (concept_id in (194158))
UNION  select c.concept_id
  from cdm.CONCEPT c
  join cdm.CONCEPT_ANCESTOR ca on c.concept_id = ca.descendant_concept_id
  WHERE c.invalid_reason is null
  and (ca.ancestor_concept_id in (194158))
) E ON I.concept_id = E.concept_id
WHERE E.concept_id is null
) C;
ANALYZE Codesets;
CREATE TEMP TABLE qualified_events
AS
SELECT
event_id, person_id, start_date, end_date, op_start_date, op_end_date, visit_occurrence_id
FROM
(
  select pe.event_id, pe.person_id, pe.start_date, pe.end_date, pe.op_start_date, pe.op_end_date, row_number() over (partition by pe.person_id order by pe.start_date ASC) as ordinal, cast(pe.visit_occurrence_id as bigint) as visit_occurrence_id
  FROM (-- Begin Primary Events
select P.ordinal as event_id, P.person_id, P.start_date, P.end_date, op_start_date, op_end_date, cast(P.visit_occurrence_id as bigint) as visit_occurrence_id
FROM
(
  select E.person_id, E.start_date, E.end_date,
         row_number() OVER (PARTITION BY E.person_id ORDER BY E.sort_date ASC, E.event_id) ordinal,
         OP.observation_period_start_date as op_start_date, OP.observation_period_end_date as op_end_date, cast(E.visit_occurrence_id as bigint) as visit_occurrence_id
  FROM 
  (
  -- Begin Condition Occurrence Criteria
SELECT C.person_id, C.condition_occurrence_id as event_id, C.start_date, C.end_date,
  C.visit_occurrence_id, C.start_date as sort_date
FROM 
(
  SELECT co.person_id,co.condition_occurrence_id,co.condition_concept_id,co.visit_occurrence_id,co.condition_type_concept_id,co.condition_start_date as start_date, COALESCE(co.condition_end_date, (co.condition_start_date + 1*INTERVAL'1 day')) as end_date 
  FROM cdm.CONDITION_OCCURRENCE co
  JOIN Codesets cs on (co.condition_concept_id = cs.concept_id and cs.codeset_id = 2)
) C
JOIN cdm.VISIT_OCCURRENCE V on C.visit_occurrence_id = V.visit_occurrence_id and C.person_id = V.person_id
WHERE C.condition_type_concept_id  in (38000183,38000199,44786627,38000184,38000200)
AND V.visit_concept_id in (9203,9201)
-- End Condition Occurrence Criteria
  ) E
	JOIN cdm.observation_period OP on E.person_id = OP.person_id and E.start_date >=  OP.observation_period_start_date and E.start_date <= op.observation_period_end_date
  WHERE (OP.OBSERVATION_PERIOD_START_DATE + 0*INTERVAL'1 day') <= E.START_DATE AND (E.START_DATE + 0*INTERVAL'1 day') <= OP.OBSERVATION_PERIOD_END_DATE
) P
WHERE P.ordinal = 1
-- End Primary Events
) pe
) QE
;
ANALYZE qualified_events
;
--- Inclusion Rule Inserts
CREATE TEMP TABLE inclusion_events  (inclusion_rule_id bigint,
	person_id bigint,
	event_id bigint
);
CREATE TEMP TABLE included_events
AS
SELECT
event_id, person_id, start_date, end_date, op_start_date, op_end_date
FROM
(
  SELECT event_id, person_id, start_date, end_date, op_start_date, op_end_date, row_number() over (partition by person_id order by start_date ASC) as ordinal
  from
  (
    select Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date, SUM(coalesce(POWER(cast(2 as bigint), I.inclusion_rule_id), 0)) as inclusion_rule_mask
    from qualified_events Q
    LEFT JOIN inclusion_events I on I.person_id = Q.person_id and I.event_id = Q.event_id
    GROUP BY Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date
  ) MG -- matching groups
) Results
;
ANALYZE included_events
;
-- generate cohort periods into #final_cohort
CREATE TEMP TABLE cohort_rows
AS
SELECT
person_id, start_date, end_date
FROM
( -- first_ends
	select F.person_id, F.start_date, F.end_date
	FROM (
	  select I.event_id, I.person_id, I.start_date, CE.end_date, row_number() over (partition by I.person_id, I.event_id order by CE.end_date) as ordinal
	  from included_events I
	  join ( -- cohort_ends
-- cohort exit dates
-- By default, cohort exit at the event's op end date
select event_id, person_id, op_end_date as end_date from included_events
    ) CE on I.event_id = CE.event_id and I.person_id = CE.person_id and CE.end_date >= I.start_date
	) F
	WHERE F.ordinal = 1
) FE;
ANALYZE cohort_rows
;
CREATE TEMP TABLE final_cohort
AS
SELECT
person_id, min(start_date) as start_date, (max(end_date) + -1 * 0*INTERVAL'1 day') as end_date
FROM
(
  select person_id, start_date, end_date, sum(is_start) over (partition by person_id order by start_date, is_start desc rows unbounded preceding) group_idx
  from (
    select person_id, start_date, end_date, 
      case when max(end_date) over (partition by person_id order by start_date rows between unbounded preceding and 1 preceding) >= start_date then 0 else 1 end is_start
    from (
      select person_id, start_date, (end_date + 0*INTERVAL'1 day') as end_date
      from cohort_rows
    ) CR
  ) ST
) GR
group by person_id, group_idx;
ANALYZE final_cohort
;
DELETE FROM results.cohort where cohort_definition_id = 1;
INSERT INTO results.cohort (cohort_definition_id, subject_id, cohort_start_date, cohort_end_date)
select 1 as cohort_definition_id, person_id, start_date, end_date 
FROM final_cohort CO
;
TRUNCATE TABLE cohort_rows;
DROP TABLE cohort_rows;
TRUNCATE TABLE final_cohort;
DROP TABLE final_cohort;
TRUNCATE TABLE inclusion_events;
DROP TABLE inclusion_events;
TRUNCATE TABLE qualified_events;
DROP TABLE qualified_events;
TRUNCATE TABLE included_events;
DROP TABLE included_events;
TRUNCATE TABLE Codesets;
DROP TABLE Codesets;

-- ---- sql_server/ibd.sql ----
CREATE TEMP TABLE Codesets  (codeset_id int NOT NULL,
  concept_id bigint NOT NULL
)
;
INSERT INTO Codesets (codeset_id, concept_id)
SELECT 0 as codeset_id, c.concept_id FROM (select distinct I.concept_id FROM
( 
  select concept_id from cdm.CONCEPT where (concept_id in (4074815))
UNION  select c.concept_id
  from cdm.CONCEPT c
  join cdm.CONCEPT_ANCESTOR ca on c.concept_id = ca.descendant_concept_id
  WHERE c.invalid_reason is null
  and (ca.ancestor_concept_id in (4074815))
) I
) C;
ANALYZE Codesets;
CREATE TEMP TABLE qualified_events
AS
SELECT
event_id, person_id, start_date, end_date, op_start_date, op_end_date, visit_occurrence_id
FROM
(
  select pe.event_id, pe.person_id, pe.start_date, pe.end_date, pe.op_start_date, pe.op_end_date, row_number() over (partition by pe.person_id order by pe.start_date ASC) as ordinal, cast(pe.visit_occurrence_id as bigint) as visit_occurrence_id
  FROM (-- Begin Primary Events
select P.ordinal as event_id, P.person_id, P.start_date, P.end_date, op_start_date, op_end_date, cast(P.visit_occurrence_id as bigint) as visit_occurrence_id
FROM
(
  select E.person_id, E.start_date, E.end_date,
         row_number() OVER (PARTITION BY E.person_id ORDER BY E.sort_date ASC, E.event_id) ordinal,
         OP.observation_period_start_date as op_start_date, OP.observation_period_end_date as op_end_date, cast(E.visit_occurrence_id as bigint) as visit_occurrence_id
  FROM 
  (
  -- Begin Condition Occurrence Criteria
SELECT C.person_id, C.condition_occurrence_id as event_id, C.start_date, C.end_date,
  C.visit_occurrence_id, C.start_date as sort_date
FROM 
(
  SELECT co.person_id,co.condition_occurrence_id,co.condition_concept_id,co.visit_occurrence_id,co.condition_start_date as start_date, COALESCE(co.condition_end_date, (co.condition_start_date + 1*INTERVAL'1 day')) as end_date 
  FROM cdm.CONDITION_OCCURRENCE co
  JOIN Codesets cs on (co.condition_concept_id = cs.concept_id and cs.codeset_id = 0)
) C
-- End Condition Occurrence Criteria
  ) E
	JOIN cdm.observation_period OP on E.person_id = OP.person_id and E.start_date >=  OP.observation_period_start_date and E.start_date <= op.observation_period_end_date
  WHERE (OP.OBSERVATION_PERIOD_START_DATE + 0*INTERVAL'1 day') <= E.START_DATE AND (E.START_DATE + 0*INTERVAL'1 day') <= OP.OBSERVATION_PERIOD_END_DATE
) P
WHERE P.ordinal = 1
-- End Primary Events
) pe
) QE
;
ANALYZE qualified_events
;
--- Inclusion Rule Inserts
CREATE TEMP TABLE inclusion_events  (inclusion_rule_id bigint,
	person_id bigint,
	event_id bigint
);
CREATE TEMP TABLE included_events
AS
SELECT
event_id, person_id, start_date, end_date, op_start_date, op_end_date
FROM
(
  SELECT event_id, person_id, start_date, end_date, op_start_date, op_end_date, row_number() over (partition by person_id order by start_date ASC) as ordinal
  from
  (
    select Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date, SUM(coalesce(POWER(cast(2 as bigint), I.inclusion_rule_id), 0)) as inclusion_rule_mask
    from qualified_events Q
    LEFT JOIN inclusion_events I on I.person_id = Q.person_id and I.event_id = Q.event_id
    GROUP BY Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date
  ) MG -- matching groups
) Results
;
ANALYZE included_events
;
-- generate cohort periods into #final_cohort
CREATE TEMP TABLE cohort_rows
AS
SELECT
person_id, start_date, end_date
FROM
( -- first_ends
	select F.person_id, F.start_date, F.end_date
	FROM (
	  select I.event_id, I.person_id, I.start_date, CE.end_date, row_number() over (partition by I.person_id, I.event_id order by CE.end_date) as ordinal
	  from included_events I
	  join ( -- cohort_ends
-- cohort exit dates
-- By default, cohort exit at the event's op end date
select event_id, person_id, op_end_date as end_date from included_events
    ) CE on I.event_id = CE.event_id and I.person_id = CE.person_id and CE.end_date >= I.start_date
	) F
	WHERE F.ordinal = 1
) FE;
ANALYZE cohort_rows
;
CREATE TEMP TABLE final_cohort
AS
SELECT
person_id, min(start_date) as start_date, (max(end_date) + -1 * 0*INTERVAL'1 day') as end_date
FROM
(
  select person_id, start_date, end_date, sum(is_start) over (partition by person_id order by start_date, is_start desc rows unbounded preceding) group_idx
  from (
    select person_id, start_date, end_date, 
      case when max(end_date) over (partition by person_id order by start_date rows between unbounded preceding and 1 preceding) >= start_date then 0 else 1 end is_start
    from (
      select person_id, start_date, (end_date + 0*INTERVAL'1 day') as end_date
      from cohort_rows
    ) CR
  ) ST
) GR
group by person_id, group_idx;
ANALYZE final_cohort
;
DELETE FROM results.cohort where cohort_definition_id = 1;
INSERT INTO results.cohort (cohort_definition_id, subject_id, cohort_start_date, cohort_end_date)
select 1 as cohort_definition_id, person_id, start_date, end_date 
FROM final_cohort CO
;
TRUNCATE TABLE cohort_rows;
DROP TABLE cohort_rows;
TRUNCATE TABLE final_cohort;
DROP TABLE final_cohort;
TRUNCATE TABLE inclusion_events;
DROP TABLE inclusion_events;
TRUNCATE TABLE qualified_events;
DROP TABLE qualified_events;
TRUNCATE TABLE included_events;
DROP TABLE included_events;
TRUNCATE TABLE Codesets;
DROP TABLE Codesets;

-- ---- sql_server/stroke.sql ----
CREATE TEMP TABLE Codesets  (codeset_id int NOT NULL,
  concept_id bigint NOT NULL
)
;
INSERT INTO Codesets (codeset_id, concept_id)
SELECT 0 as codeset_id, c.concept_id FROM (select distinct I.concept_id FROM
( 
  select concept_id from cdm.CONCEPT where (concept_id in (374060,376713,4108356,4110192,4043731,432923))
UNION  select c.concept_id
  from cdm.CONCEPT c
  join cdm.CONCEPT_ANCESTOR ca on c.concept_id = ca.descendant_concept_id
  WHERE c.invalid_reason is null
  and (ca.ancestor_concept_id in (374060,376713,4108356,4110192,4043731,432923))
) I
LEFT JOIN
(
  select concept_id from cdm.CONCEPT where (concept_id in (4345688,42873157,260841,441709,443752))
UNION  select c.concept_id
  from cdm.CONCEPT c
  join cdm.CONCEPT_ANCESTOR ca on c.concept_id = ca.descendant_concept_id
  WHERE c.invalid_reason is null
  and (ca.ancestor_concept_id in (4345688,42873157,260841,441709,443752))
) E ON I.concept_id = E.concept_id
WHERE E.concept_id is null
) C;
ANALYZE Codesets;
CREATE TEMP TABLE qualified_events
AS
SELECT
event_id, person_id, start_date, end_date, op_start_date, op_end_date, visit_occurrence_id
FROM
(
  select pe.event_id, pe.person_id, pe.start_date, pe.end_date, pe.op_start_date, pe.op_end_date, row_number() over (partition by pe.person_id order by pe.start_date ASC) as ordinal, cast(pe.visit_occurrence_id as bigint) as visit_occurrence_id
  FROM (-- Begin Primary Events
select P.ordinal as event_id, P.person_id, P.start_date, P.end_date, op_start_date, op_end_date, cast(P.visit_occurrence_id as bigint) as visit_occurrence_id
FROM
(
  select E.person_id, E.start_date, E.end_date,
         row_number() OVER (PARTITION BY E.person_id ORDER BY E.sort_date ASC, E.event_id) ordinal,
         OP.observation_period_start_date as op_start_date, OP.observation_period_end_date as op_end_date, cast(E.visit_occurrence_id as bigint) as visit_occurrence_id
  FROM 
  (
  -- Begin Condition Occurrence Criteria
SELECT C.person_id, C.condition_occurrence_id as event_id, C.start_date, C.end_date,
  C.visit_occurrence_id, C.start_date as sort_date
FROM 
(
  SELECT co.person_id,co.condition_occurrence_id,co.condition_concept_id,co.visit_occurrence_id,co.condition_type_concept_id,co.condition_start_date as start_date, COALESCE(co.condition_end_date, (co.condition_start_date + 1*INTERVAL'1 day')) as end_date 
  FROM cdm.CONDITION_OCCURRENCE co
  JOIN Codesets cs on (co.condition_concept_id = cs.concept_id and cs.codeset_id = 0)
) C
JOIN cdm.VISIT_OCCURRENCE V on C.visit_occurrence_id = V.visit_occurrence_id and C.person_id = V.person_id
WHERE C.condition_type_concept_id  in (38000183,38000248,38000199,38000250,44786627,38000184)
AND V.visit_concept_id in (9203,9201)
-- End Condition Occurrence Criteria
  ) E
	JOIN cdm.observation_period OP on E.person_id = OP.person_id and E.start_date >=  OP.observation_period_start_date and E.start_date <= op.observation_period_end_date
  WHERE (OP.OBSERVATION_PERIOD_START_DATE + 0*INTERVAL'1 day') <= E.START_DATE AND (E.START_DATE + 0*INTERVAL'1 day') <= OP.OBSERVATION_PERIOD_END_DATE
) P
WHERE P.ordinal = 1
-- End Primary Events
) pe
) QE
;
ANALYZE qualified_events
;
--- Inclusion Rule Inserts
CREATE TEMP TABLE inclusion_events  (inclusion_rule_id bigint,
	person_id bigint,
	event_id bigint
);
CREATE TEMP TABLE included_events
AS
SELECT
event_id, person_id, start_date, end_date, op_start_date, op_end_date
FROM
(
  SELECT event_id, person_id, start_date, end_date, op_start_date, op_end_date, row_number() over (partition by person_id order by start_date ASC) as ordinal
  from
  (
    select Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date, SUM(coalesce(POWER(cast(2 as bigint), I.inclusion_rule_id), 0)) as inclusion_rule_mask
    from qualified_events Q
    LEFT JOIN inclusion_events I on I.person_id = Q.person_id and I.event_id = Q.event_id
    GROUP BY Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date
  ) MG -- matching groups
) Results
WHERE Results.ordinal = 1
;
ANALYZE included_events
;
-- generate cohort periods into #final_cohort
CREATE TEMP TABLE cohort_rows
AS
SELECT
person_id, start_date, end_date
FROM
( -- first_ends
	select F.person_id, F.start_date, F.end_date
	FROM (
	  select I.event_id, I.person_id, I.start_date, CE.end_date, row_number() over (partition by I.person_id, I.event_id order by CE.end_date) as ordinal
	  from included_events I
	  join ( -- cohort_ends
-- cohort exit dates
-- By default, cohort exit at the event's op end date
select event_id, person_id, op_end_date as end_date from included_events
    ) CE on I.event_id = CE.event_id and I.person_id = CE.person_id and CE.end_date >= I.start_date
	) F
	WHERE F.ordinal = 1
) FE;
ANALYZE cohort_rows
;
CREATE TEMP TABLE final_cohort
AS
SELECT
person_id, min(start_date) as start_date, (max(end_date) + -1 * 0*INTERVAL'1 day') as end_date
FROM
(
  select person_id, start_date, end_date, sum(is_start) over (partition by person_id order by start_date, is_start desc rows unbounded preceding) group_idx
  from (
    select person_id, start_date, end_date, 
      case when max(end_date) over (partition by person_id order by start_date rows between unbounded preceding and 1 preceding) >= start_date then 0 else 1 end is_start
    from (
      select person_id, start_date, (end_date + 0*INTERVAL'1 day') as end_date
      from cohort_rows
    ) CR
  ) ST
) GR
group by person_id, group_idx;
ANALYZE final_cohort
;
DELETE FROM results.cohort where cohort_definition_id = 1;
INSERT INTO results.cohort (cohort_definition_id, subject_id, cohort_start_date, cohort_end_date)
select 1 as cohort_definition_id, person_id, start_date, end_date 
FROM final_cohort CO
;
TRUNCATE TABLE cohort_rows;
DROP TABLE cohort_rows;
TRUNCATE TABLE final_cohort;
DROP TABLE final_cohort;
TRUNCATE TABLE inclusion_events;
DROP TABLE inclusion_events;
TRUNCATE TABLE qualified_events;
DROP TABLE qualified_events;
TRUNCATE TABLE included_events;
DROP TABLE included_events;
TRUNCATE TABLE Codesets;
DROP TABLE Codesets;

-- ---- sql_server/thiazides_diuretics.sql ----
CREATE TEMP TABLE Codesets  (codeset_id int NOT NULL,
  concept_id bigint NOT NULL
)
;
INSERT INTO Codesets (codeset_id, concept_id)
SELECT 0 as codeset_id, c.concept_id FROM (select distinct I.concept_id FROM
( 
  select concept_id from cdm.CONCEPT where (concept_id in (316866))
UNION  select c.concept_id
  from cdm.CONCEPT c
  join cdm.CONCEPT_ANCESTOR ca on c.concept_id = ca.descendant_concept_id
  WHERE c.invalid_reason is null
  and (ca.ancestor_concept_id in (316866))
) I
) C UNION ALL 
SELECT 4 as codeset_id, c.concept_id FROM (select distinct I.concept_id FROM
( 
  select concept_id from cdm.CONCEPT where (concept_id in (1395058,974166,978555,907013))
UNION  select c.concept_id
  from cdm.CONCEPT c
  join cdm.CONCEPT_ANCESTOR ca on c.concept_id = ca.descendant_concept_id
  WHERE c.invalid_reason is null
  and (ca.ancestor_concept_id in (1395058,974166,978555,907013))
) I
) C;
ANALYZE Codesets;
CREATE TEMP TABLE qualified_events
AS
SELECT
event_id, person_id, start_date, end_date, op_start_date, op_end_date, visit_occurrence_id
FROM
(
  select pe.event_id, pe.person_id, pe.start_date, pe.end_date, pe.op_start_date, pe.op_end_date, row_number() over (partition by pe.person_id order by pe.start_date ASC) as ordinal, cast(pe.visit_occurrence_id as bigint) as visit_occurrence_id
  FROM (-- Begin Primary Events
select P.ordinal as event_id, P.person_id, P.start_date, P.end_date, op_start_date, op_end_date, cast(P.visit_occurrence_id as bigint) as visit_occurrence_id
FROM
(
  select E.person_id, E.start_date, E.end_date,
         row_number() OVER (PARTITION BY E.person_id ORDER BY E.sort_date ASC, E.event_id) ordinal,
         OP.observation_period_start_date as op_start_date, OP.observation_period_end_date as op_end_date, cast(E.visit_occurrence_id as bigint) as visit_occurrence_id
  FROM 
  (
  -- Begin Drug Exposure Criteria
select C.person_id, C.drug_exposure_id as event_id, C.start_date, C.end_date,
  C.visit_occurrence_id,C.start_date as sort_date
from 
(
  select de.person_id,de.drug_exposure_id,de.drug_concept_id,de.visit_occurrence_id,days_supply,quantity,refills,de.drug_exposure_start_date as start_date, COALESCE(de.drug_exposure_end_date, (de.drug_exposure_start_date + de.days_supply*INTERVAL'1 day'), (de.drug_exposure_start_date + 1*INTERVAL'1 day')) as end_date 
  FROM cdm.DRUG_EXPOSURE de
JOIN Codesets cs on (de.drug_concept_id = cs.concept_id and cs.codeset_id = 4)
) C
-- End Drug Exposure Criteria
  ) E
	JOIN cdm.observation_period OP on E.person_id = OP.person_id and E.start_date >=  OP.observation_period_start_date and E.start_date <= op.observation_period_end_date
  WHERE (OP.OBSERVATION_PERIOD_START_DATE + 0*INTERVAL'1 day') <= E.START_DATE AND (E.START_DATE + 0*INTERVAL'1 day') <= OP.OBSERVATION_PERIOD_END_DATE
) P
-- End Primary Events
) pe
) QE
;
ANALYZE qualified_events
;
--- Inclusion Rule Inserts
CREATE TEMP TABLE Inclusion_0
AS
SELECT
0 as inclusion_rule_id, person_id, event_id
FROM
(
  select pe.person_id, pe.event_id
  FROM qualified_events pe
JOIN (
-- Begin Criteria Group
select 0 as index_id, person_id, event_id
FROM
(
  select E.person_id, E.event_id 
  FROM qualified_events E
  INNER JOIN
  (
    -- Begin Correlated Criteria
select 0 as index_id, cc.person_id, cc.event_id
from (SELECT p.person_id, p.event_id 
FROM qualified_events P
JOIN (
  -- Begin Condition Occurrence Criteria
SELECT C.person_id, C.condition_occurrence_id as event_id, C.start_date, C.end_date,
  C.visit_occurrence_id, C.start_date as sort_date
FROM 
(
  SELECT co.person_id,co.condition_occurrence_id,co.condition_concept_id,co.visit_occurrence_id,co.condition_start_date as start_date, COALESCE(co.condition_end_date, (co.condition_start_date + 1*INTERVAL'1 day')) as end_date 
  FROM cdm.CONDITION_OCCURRENCE co
  JOIN Codesets cs on (co.condition_concept_id = cs.concept_id and cs.codeset_id = 0)
) C
-- End Condition Occurrence Criteria
) A on A.person_id = P.person_id  AND A.START_DATE >= P.OP_START_DATE AND A.START_DATE <= P.OP_END_DATE AND A.START_DATE >= P.OP_START_DATE AND A.START_DATE <= P.OP_END_DATE ) cc 
GROUP BY cc.person_id, cc.event_id
HAVING COUNT(cc.event_id) >= 1
-- End Correlated Criteria
  ) CQ on E.person_id = CQ.person_id and E.event_id = CQ.event_id
  GROUP BY E.person_id, E.event_id
  HAVING COUNT(index_id) = 1
) G
-- End Criteria Group
) AC on AC.person_id = pe.person_id AND AC.event_id = pe.event_id
) Results
;
ANALYZE Inclusion_0
;
CREATE TEMP TABLE inclusion_events
AS
SELECT
inclusion_rule_id, person_id, event_id
FROM
(select inclusion_rule_id, person_id, event_id from Inclusion_0) I;
ANALYZE inclusion_events
;
TRUNCATE TABLE Inclusion_0;
DROP TABLE Inclusion_0;
CREATE TEMP TABLE included_events
AS
SELECT
event_id, person_id, start_date, end_date, op_start_date, op_end_date
FROM
(
  SELECT event_id, person_id, start_date, end_date, op_start_date, op_end_date, row_number() over (partition by person_id order by start_date ASC) as ordinal
  from
  (
    select Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date, SUM(coalesce(POWER(cast(2 as bigint), I.inclusion_rule_id), 0)) as inclusion_rule_mask
    from qualified_events Q
    LEFT JOIN inclusion_events I on I.person_id = Q.person_id and I.event_id = Q.event_id
    GROUP BY Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date
  ) MG -- matching groups
  -- the matching group with all bits set ( POWER(2,# of inclusion rules) - 1 = inclusion_rule_mask
  WHERE (MG.inclusion_rule_mask = POWER(cast(2 as bigint),1)-1)
) Results
;
ANALYZE included_events
;
-- custom era strategy
CREATE TEMP TABLE drugTarget
AS
WITH ctePersons(person_id)  AS (
	select distinct person_id from included_events
)
 SELECT
person_id, drug_exposure_start_date, drug_exposure_end_date
FROM
(
	select de.PERSON_ID, DRUG_EXPOSURE_START_DATE, COALESCE(DRUG_EXPOSURE_END_DATE, (DRUG_EXPOSURE_START_DATE + DAYS_SUPPLY*INTERVAL'1 day'), (DRUG_EXPOSURE_START_DATE + 1*INTERVAL'1 day')) as DRUG_EXPOSURE_END_DATE 
	FROM cdm.DRUG_EXPOSURE de
	JOIN ctePersons p on de.person_id = p.person_id
	JOIN Codesets cs on cs.codeset_id = 4 AND de.drug_concept_id = cs.concept_id
	UNION ALL
	select de.PERSON_ID, DRUG_EXPOSURE_START_DATE, COALESCE(DRUG_EXPOSURE_END_DATE, (DRUG_EXPOSURE_START_DATE + DAYS_SUPPLY*INTERVAL'1 day'), (DRUG_EXPOSURE_START_DATE + 1*INTERVAL'1 day')) as DRUG_EXPOSURE_END_DATE 
	FROM cdm.DRUG_EXPOSURE de
	JOIN ctePersons p on de.person_id = p.person_id
	JOIN Codesets cs on cs.codeset_id = 4 AND de.drug_source_concept_id = cs.concept_id
) E
;
ANALYZE drugTarget
;
CREATE TEMP TABLE strategy_ends
AS
SELECT
et.event_id, et.person_id, ERAS.era_end_date as end_date
FROM
included_events et
JOIN 
(
  select person_id, min(start_date) as era_start_date, (max(end_date) + -1 * 30*INTERVAL'1 day') as era_end_date
  from (
    select person_id, start_date, end_date, sum(is_start) over (partition by person_id order by start_date, is_start desc rows unbounded preceding) group_idx
    from (
      select person_id, start_date, end_date, 
        case when max(end_date) over (partition by person_id order by start_date rows between unbounded preceding and 1 preceding) >= start_date then 0 else 1 end is_start
      from (
        select person_id, drug_exposure_start_date as start_date, (DRUG_EXPOSURE_END_DATE + (30 + 0)*INTERVAL'1 day') as end_date
        FROM drugTarget
      ) DT
    ) ST
  ) GR
  group by person_id, group_idx
) ERAS on ERAS.person_id = et.person_id 
WHERE et.start_date between ERAS.era_start_date and ERAS.era_end_date;
ANALYZE strategy_ends
;
TRUNCATE TABLE drugTarget;
DROP TABLE drugTarget;
-- generate cohort periods into #final_cohort
CREATE TEMP TABLE cohort_rows
AS
SELECT
person_id, start_date, end_date
FROM
( -- first_ends
	select F.person_id, F.start_date, F.end_date
	FROM (
	  select I.event_id, I.person_id, I.start_date, CE.end_date, row_number() over (partition by I.person_id, I.event_id order by CE.end_date) as ordinal
	  from included_events I
	  join ( -- cohort_ends
-- cohort exit dates
-- By default, cohort exit at the event's op end date
select event_id, person_id, op_end_date as end_date from included_events
UNION ALL
-- End Date Strategy
SELECT event_id, person_id, end_date from strategy_ends
    ) CE on I.event_id = CE.event_id and I.person_id = CE.person_id and CE.end_date >= I.start_date
	) F
	WHERE F.ordinal = 1
) FE;
ANALYZE cohort_rows
;
CREATE TEMP TABLE final_cohort
AS
SELECT
person_id, min(start_date) as start_date, (max(end_date) + -1 * 0*INTERVAL'1 day') as end_date
FROM
(
  select person_id, start_date, end_date, sum(is_start) over (partition by person_id order by start_date, is_start desc rows unbounded preceding) group_idx
  from (
    select person_id, start_date, end_date, 
      case when max(end_date) over (partition by person_id order by start_date rows between unbounded preceding and 1 preceding) >= start_date then 0 else 1 end is_start
    from (
      select person_id, start_date, (end_date + 0*INTERVAL'1 day') as end_date
      from cohort_rows
    ) CR
  ) ST
) GR
group by person_id, group_idx;
ANALYZE final_cohort
;
DELETE FROM results.cohort where cohort_definition_id = 1;
INSERT INTO results.cohort (cohort_definition_id, subject_id, cohort_start_date, cohort_end_date)
select 1 as cohort_definition_id, person_id, start_date, end_date 
FROM final_cohort CO
;
TRUNCATE TABLE strategy_ends;
DROP TABLE strategy_ends;
TRUNCATE TABLE cohort_rows;
DROP TABLE cohort_rows;
TRUNCATE TABLE final_cohort;
DROP TABLE final_cohort;
TRUNCATE TABLE inclusion_events;
DROP TABLE inclusion_events;
TRUNCATE TABLE qualified_events;
DROP TABLE qualified_events;
TRUNCATE TABLE included_events;
DROP TABLE included_events;
TRUNCATE TABLE Codesets;
DROP TABLE Codesets;
