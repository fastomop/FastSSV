-- Combined SelfControlledCaseSeries SQL (15 files from output/rendered_pg/SelfControlledCaseSeries/inst/sql)

-- ============================================================
-- SECTION: root (12 files)
-- ============================================================

-- ---- CountBasePopulation.sql ----
/**********************************************************************
Copyright 2024 Observational Health Data Sciences and Informatics
This file is part of SelfControlledCaseSeries
Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at
   http://www.apache.org/licenses/LICENSE-2.0
Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
***********************************************************************/
SELECT COUNT(*) AS window_count,
  SUM(CAST((CAST(end_date AS DATE) - CAST(start_date AS DATE)) + 1 AS BIGINT)) AS days_count
FROM (
        SELECT observation_period_id,
        	person_id,
        	observation_period_start_date AS start_date,
        	observation_period_end_date AS end_date
        FROM cdm.observation_period
) tmp;

-- ---- CountOutcomes.sql ----
/**********************************************************************
Copyright 2025 Observational Health Data Sciences and Informatics
This file is part of SelfControlledCaseSeries
Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at
   http://www.apache.org/licenses/LICENSE-2.0
Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
***********************************************************************/
SELECT outcome_ids.outcome_id,
	CASE WHEN outcome_subjects IS NULL THEN CAST(0 AS INT) ELSE outcome_subjects END AS outcome_subjects,
	CASE WHEN outcome_events IS NULL THEN CAST(0 AS INT) ELSE outcome_events END AS outcome_events,
	CASE WHEN outcome_obs_periods IS NULL THEN CAST(0 AS INT) ELSE outcome_obs_periods END AS outcome_obs_periods,
	CASE WHEN observed_days IS NULL THEN CAST(0 AS BIGINT) ELSE observed_days END AS observed_days
FROM outcome_ids outcome_ids
LEFT JOIN (
	SELECT outcome_id,
		COUNT(DISTINCT outcomes.person_id) AS outcome_subjects,
		COUNT(*) AS outcome_events,
		COUNT(DISTINCT observation_period_id) AS outcome_obs_periods,
		SUM(CAST((CAST(end_date AS DATE) - CAST(start_date AS DATE)) AS BIGINT) + 1) AS observed_days
	FROM outcomes outcomes
	INNER JOIN cases cases
		ON outcomes.person_id = cases.person_id
			AND outcome_date >= start_date
			AND outcome_date <= end_date
	GROUP BY outcome_id
	) counts
ON outcome_ids.outcome_id = counts.outcome_id;

-- ---- CreateCases.sql ----
/**********************************************************************
Copyright 2025 Observational Health Data Sciences and Informatics
This file is part of SelfControlledCaseSeries
Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at
   http://www.apache.org/licenses/LICENSE-2.0
Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
***********************************************************************/
DROP TABLE IF EXISTS cases;
CREATE TEMP TABLE cases
AS
SELECT
observation_period_id,
	ROW_NUMBER() OVER (ORDER BY observation_period_id) AS case_id,
	person.person_id,
	MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT) AS random_id,
	CASE 
		WHEN observation_period_end_date = (SELECT MAX(observation_period_end_date) FROM cdm.observation_period)
				THEN CAST(1 AS INT)
		ELSE CAST(0 AS INT)
	END AS noninformative_end_censor,
	observation_period_start_date,
	observation_period_start_date AS start_date,
	observation_period_end_date AS end_date,
	TO_DATE(TO_CHAR(year_of_birth,'0000')||'-'||TO_CHAR(COALESCE(month_of_birth,1),'00')||'-'||TO_CHAR(COALESCE(day_of_birth,1),'00'), 'YYYY-MM-DD') AS date_of_birth,
	gender_concept_id
FROM
(
	SELECT DISTINCT observation_period_id,
		observation_period.person_id,
		observation_period_start_date,
		observation_period_end_date
	FROM cdm.observation_period
	INNER JOIN outcomes outcome
		ON 	outcome.person_id = observation_period.person_id
			AND outcome_date >= observation_period_start_date
			AND outcome_date <= observation_period_end_date
	) observation_period
INNER JOIN cdm.person
	ON observation_period.person_id = person.person_id;
ANALYZE cases
;

-- ---- CreateEras.sql ----
/**********************************************************************
Copyright 2025 Observational Health Data Sciences and Informatics
This file is part of SelfControlledCaseSeries
Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at
   http://www.apache.org/licenses/LICENSE-2.0
Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
***********************************************************************/
DROP TABLE IF EXISTS eras;
DROP TABLE IF EXISTS era_ref;
CREATE TEMP TABLE eras  (era_type VARCHAR(3),
	case_id INT,
	era_id INT,
	era_value NUMERIC,
	era_start_day INT,
	era_end_day INT
);
CREATE TEMP TABLE era_ref  (era_type VARCHAR(3),
	era_id INT,
	era_name VARCHAR(255),
	min_observed_date DATE,
	max_observed_date DATE
);
/* Create exposure eras */
INSERT INTO eras (era_type, case_id, era_id, era_value, era_start_day, era_end_day)
SELECT DISTINCT 'rx',
	cases.case_id,
	drug_concept_id,
	1,
	(CAST(drug_era_start_date AS DATE) - CAST(observation_period_start_date AS DATE)),
	(CAST(drug_era_end_date AS DATE) - CAST(observation_period_start_date AS DATE))
FROM cdm.drug_era
INNER JOIN cases cases
	ON drug_era.person_id = cases.person_id
		AND drug_era_start_date <= end_date
		AND drug_era_end_date >= observation_period_start_date
;
INSERT INTO era_ref (era_type, era_id, era_name, min_observed_date, max_observed_date)
SELECT 'rx',
	concept_id,
	concept_name,
	min_observed_date,
	max_observed_date
FROM (
	SELECT DISTINCT era_id
	FROM eras
	WHERE era_type = 'rx'
	) eras
LEFT JOIN cdm.concept
	ON eras.era_id = concept.concept_id
INNER JOIN (
	SELECT drug_concept_id,
		MIN(drug_era_start_date) AS min_observed_date,
		MAX(drug_era_end_date) AS max_observed_date
	FROM cdm.drug_era
	GROUP BY drug_concept_id
	) min_max_date
	ON eras.era_id = min_max_date.drug_concept_id;
/* Create outcome eras */
INSERT INTO eras (era_type, case_id, era_id, era_value, era_start_day, era_end_day)
SELECT DISTINCT 'hoi',
	cases.case_id,
	outcome_id,
	1,
	(CAST(outcome_date AS DATE) - CAST(observation_period_start_date AS DATE)),
	(CAST(outcome_date AS DATE) - CAST(observation_period_start_date AS DATE))
FROM outcomes outcomes
INNER JOIN cases cases
	ON outcomes.person_id = cases.person_id
		AND outcome_date <= end_date
		AND outcome_date >= observation_period_start_date;
INSERT INTO era_ref (era_type, era_id, era_name, min_observed_date, max_observed_date)
SELECT 'hoi',
	era_id,
	CONCAT('Outcome cohort ', era_id),
	min_observed_date,
	max_observed_date
FROM (
	SELECT DISTINCT era_id
	FROM eras
	WHERE era_type = 'hoi'
	) eras
INNER JOIN (
	SELECT cohort_definition_id,
		MIN(cohort_start_date) AS min_observed_date,
		MAX(COALESCE(cohort_end_date,cohort_start_date)) AS max_observed_date
	FROM results.cohort 
	GROUP BY cohort_definition_id
	) min_max_date
	ON eras.era_id = min_max_date.cohort_definition_id;
/* Create custom eras */
/**********************************************************************
		Delete covariates with era_id = 0 or small cell count
***********************************************************************/
DELETE FROM eras
WHERE era_id = 0;
DELETE FROM eras
WHERE era_id IN (
	  SELECT era_id
	  FROM eras
		GROUP BY era_id
	  HAVING COUNT(era_id) < 100
	);

-- ---- CreateResultsDataModel.sql ----
CREATE TABLE results.sccs_analysis (
  	 analysis_id INT NOT NULL,
	 description VARCHAR,
	 definition VARCHAR,
	PRIMARY KEY(analysis_id)
);
CREATE TABLE results.sccs_covariate_analysis (
  	 analysis_id INT NOT NULL,
	 covariate_analysis_id INT NOT NULL,
	 covariate_analysis_name VARCHAR,
	 variable_of_interest INT,
	PRIMARY KEY(analysis_id,covariate_analysis_id)
);
CREATE TABLE results.sccs_covariate (
  	 analysis_id INT NOT NULL,
	 exposures_outcome_set_id INT NOT NULL,
	 covariate_id INT NOT NULL,
	 covariate_name VARCHAR,
	 era_id INT,
	 covariate_analysis_id INT,
	 database_id VARCHAR NOT NULL,
	PRIMARY KEY(analysis_id,exposures_outcome_set_id,covariate_id,database_id)
);
CREATE TABLE results.sccs_era (
  	 exposures_outcome_set_id INT NOT NULL,
	 analysis_id INT NOT NULL,
	 era_type VARCHAR NOT NULL,
	 era_id INT NOT NULL,
	 era_name VARCHAR,
	 database_id VARCHAR NOT NULL,
	PRIMARY KEY(exposures_outcome_set_id,analysis_id,era_type,era_id,database_id)
);
CREATE TABLE results.sccs_exposures_outcome_set (
  	 exposures_outcome_set_id INT NOT NULL,
	 outcome_id INT,
	PRIMARY KEY(exposures_outcome_set_id)
);
CREATE TABLE results.sccs_exposure (
  	 exposures_outcome_set_id INT NOT NULL,
	 era_id INT NOT NULL,
	 true_effect_size NUMERIC,
	PRIMARY KEY(exposures_outcome_set_id,era_id)
);
CREATE TABLE results.sccs_spline (
  	 analysis_id INT NOT NULL,
	 exposures_outcome_set_id INT NOT NULL,
	 database_id VARCHAR NOT NULL,
	 spline_type VARCHAR NOT NULL,
	 knot_month NUMERIC NOT NULL,
	 rr NUMERIC,
	PRIMARY KEY(analysis_id,exposures_outcome_set_id,database_id,spline_type,knot_month)
);
CREATE TABLE results.sccs_censor_model (
  	 analysis_id INT NOT NULL,
	 exposures_outcome_set_id INT NOT NULL,
	 database_id VARCHAR NOT NULL,
	 parameter_id INT NOT NULL,
	 parameter_value NUMERIC,
	 model_type VARCHAR,
	PRIMARY KEY(analysis_id,exposures_outcome_set_id,database_id,parameter_id)
);
CREATE TABLE results.sccs_result (
  	 analysis_id INT NOT NULL,
	 exposures_outcome_set_id INT NOT NULL,
	 covariate_id INT NOT NULL,
	 rr NUMERIC,
	 ci_95_lb NUMERIC,
	 ci_95_ub NUMERIC,
	 p NUMERIC,
	 outcome_subjects INT,
	 outcome_events INT,
	 outcome_observation_periods INT,
	 covariate_subjects INT,
	 covariate_days INT,
	 covariate_eras INT,
	 covariate_outcomes INT,
	 observed_days BIGINT,
	 log_rr NUMERIC,
	 se_log_rr NUMERIC,
	 llr NUMERIC,
	 calibrated_rr NUMERIC,
	 calibrated_ci_95_lb NUMERIC,
	 calibrated_ci_95_ub NUMERIC,
	 calibrated_p NUMERIC,
	 calibrated_log_rr NUMERIC,
	 calibrated_se_log_rr NUMERIC,
	 database_id VARCHAR NOT NULL,
	PRIMARY KEY(analysis_id,exposures_outcome_set_id,covariate_id,database_id)
);
CREATE TABLE results.sccs_covariate_result (
  	 analysis_id INT NOT NULL,
	 exposures_outcome_set_id INT NOT NULL,
	 database_id VARCHAR NOT NULL,
	 covariate_id INT NOT NULL,
	 rr NUMERIC,
	 ci_95_lb NUMERIC,
	 ci_95_ub NUMERIC,
	PRIMARY KEY(analysis_id,exposures_outcome_set_id,database_id,covariate_id)
);
CREATE TABLE results.sccs_attrition (
  	 sequence_number INT NOT NULL,
	 description VARCHAR,
	 analysis_id INT NOT NULL,
	 exposures_outcome_set_id INT NOT NULL,
	 covariate_id INT NOT NULL,
	 database_id VARCHAR NOT NULL,
	 outcome_subjects INT,
	 outcome_events INT,
	 outcome_observation_periods INT,
	 observed_days BIGINT,
	PRIMARY KEY(sequence_number,analysis_id,exposures_outcome_set_id,covariate_id,database_id)
);
CREATE TABLE results.sccs_likelihood_profile (
  	 log_rr NUMERIC NOT NULL,
	 log_likelihood NUMERIC,
	 covariate_id INT NOT NULL,
	 exposures_outcome_set_id INT NOT NULL,
	 analysis_id INT NOT NULL,
	 database_id VARCHAR NOT NULL,
	PRIMARY KEY(log_rr,covariate_id,exposures_outcome_set_id,analysis_id,database_id)
);
CREATE TABLE results.sccs_time_trend (
  	 analysis_id INT NOT NULL,
	 exposures_outcome_set_id INT NOT NULL,
	 database_id VARCHAR NOT NULL,
	 calendar_year INT NOT NULL,
	 calendar_month INT NOT NULL,
	 observed_subjects INT,
	 outcome_rate NUMERIC,
	 adjusted_rate NUMERIC,
	 stable INT,
	 p NUMERIC,
	PRIMARY KEY(analysis_id,exposures_outcome_set_id,database_id,calendar_year,calendar_month)
);
CREATE TABLE results.sccs_time_to_event (
  	 analysis_id INT NOT NULL,
	 exposures_outcome_set_id INT NOT NULL,
	 database_id VARCHAR NOT NULL,
	 era_id INT NOT NULL,
	 week INT NOT NULL,
	 observed_subjects INT,
	 outcomes INT,
	PRIMARY KEY(analysis_id,exposures_outcome_set_id,database_id,era_id,week)
);
CREATE TABLE results.sccs_age_spanning (
  	 analysis_id INT NOT NULL,
	 exposures_outcome_set_id INT NOT NULL,
	 database_id VARCHAR NOT NULL,
	 age_month INT NOT NULL,
	 cover_before_after_subjects INT,
	PRIMARY KEY(analysis_id,exposures_outcome_set_id,database_id,age_month)
);
CREATE TABLE results.sccs_calendar_time_spanning (
  	 analysis_id INT NOT NULL,
	 exposures_outcome_set_id INT NOT NULL,
	 database_id VARCHAR NOT NULL,
	 calendar_year INT NOT NULL,
	 calendar_month INT NOT NULL,
	 cover_before_after_subjects INT,
	PRIMARY KEY(analysis_id,exposures_outcome_set_id,database_id,calendar_year,calendar_month)
);
CREATE TABLE results.sccs_event_dep_observation (
  	 analysis_id INT NOT NULL,
	 exposures_outcome_set_id INT NOT NULL,
	 database_id VARCHAR NOT NULL,
	 months_to_end INT NOT NULL,
	 censored INT NOT NULL,
	 outcomes INT,
	PRIMARY KEY(analysis_id,exposures_outcome_set_id,database_id,months_to_end,censored)
);
CREATE TABLE results.sccs_diagnostics_summary (
  	 analysis_id INT NOT NULL,
	 exposures_outcome_set_id INT NOT NULL,
	 covariate_id INT NOT NULL,
	 database_id VARCHAR NOT NULL,
	 mdrr NUMERIC,
	 ease NUMERIC,
	 time_trend_p NUMERIC,
	 pre_exposure_p NUMERIC,
	 mdrr_diagnostic VARCHAR(20),
	 ease_diagnostic VARCHAR(20),
	 time_trend_diagnostic VARCHAR(20),
	 pre_exposure_diagnostic VARCHAR(20),
	 unblind INT,
	PRIMARY KEY(analysis_id,exposures_outcome_set_id,covariate_id,database_id)
);

-- ---- QueryCases.sql ----
/**********************************************************************
@file QueryCases.sql
Copyright 2025 Observational Health Data Sciences and Informatics
This file is part of SelfControlledCaseSeries
Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at
   http://www.apache.org/licenses/LICENSE-2.0
Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
***********************************************************************/
SELECT
	CAST(observation_period_id AS VARCHAR(30)) AS observation_period_id,
	case_id,
	CAST(person_id AS VARCHAR(30)) AS person_id,
	noninformative_end_censor,
	observation_period_start_date,
	(CAST(start_date AS DATE) - CAST(observation_period_start_date AS DATE)) AS start_day,
	(CAST(end_date AS DATE) - CAST(observation_period_start_date AS DATE)) AS end_day,
	(CAST(observation_period_start_date AS DATE) - CAST(date_of_birth AS DATE)) AS age_at_obs_start,	
	gender_concept_id
FROM cases cases
ORDER BY case_id;

-- ---- QueryEras.sql ----
/**********************************************************************
@file QueryCases.sql
Copyright 2025 Observational Health Data Sciences and Informatics
This file is part of SelfControlledCaseSeries
Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at
   http://www.apache.org/licenses/LICENSE-2.0
Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
***********************************************************************/
SELECT era_type,
	case_id,
	era_id,
	era_value,
	era_start_day,
	era_end_day
FROM eras
ORDER BY case_id;

-- ---- RemoveTempTables.sql ----
TRUNCATE TABLE cases;
DROP TABLE cases;
TRUNCATE TABLE eras;
DROP TABLE eras;
TRUNCATE TABLE era_ref;
DROP TABLE era_ref;
TRUNCATE TABLE outcome_ids;
DROP TABLE outcome_ids;
TRUNCATE TABLE outcomes;
DROP TABLE outcomes;

-- ---- SampleCases.sql ----
/**********************************************************************
Copyright 2025 Observational Health Data Sciences and Informatics
This file is part of SelfControlledCaseSeries
Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at
   http://www.apache.org/licenses/LICENSE-2.0
Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
***********************************************************************/
DROP TABLE IF EXISTS sampled_cases_per_o;
DROP TABLE IF EXISTS sampled_cases;
CREATE TEMP TABLE sampled_cases_per_o
AS
SELECT
case_id,
	start_date,
	end_date,
	outcome_id
FROM
(
	SELECT case_id,
		start_date,
		end_date,
		outcome_id,
		ROW_NUMBER() OVER (PARTITION BY outcome_id ORDER BY random_id) AS rn
	FROM (
		SELECT DISTINCT case_id,
			start_date,
			end_date,
			outcome_id,
			random_id
		FROM cases cases
		INNER JOIN outcomes outcomes
			ON outcomes.person_id = cases.person_id
				AND outcome_date >= start_date
				AND outcome_date <= end_date
	) cases
) temp
WHERE rn <= 1000000;
ANALYZE sampled_cases_per_o
;
CREATE TEMP TABLE sampled_cases
AS
SELECT
cases.*
FROM
(
	SELECT DISTINCT case_id,
		start_date,
		end_date
	FROM sampled_cases_per_o
	) sampled_ids
INNER JOIN cases cases
	ON cases.case_id = sampled_ids.case_id
		AND cases.start_date = sampled_ids.start_date
		AND cases.end_date = sampled_ids.end_date;
ANALYZE sampled_cases
;

-- ---- SelectOutcomes.sql ----
/**********************************************************************
Copyright 2025 Observational Health Data Sciences and Informatics
Copyright 2025 Observational Health Data Sciences and Informatics
This file is part of SelfControlledCaseSeries
Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at
   http://www.apache.org/licenses/LICENSE-2.0
Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
***********************************************************************/
DROP TABLE IF EXISTS outcomes;
 /* outcome table has same structure as cohort table */
CREATE TEMP TABLE outcomes
AS
SELECT
subject_id AS person_id,
	cohort_definition_id AS outcome_id,
	cohort_start_date AS outcome_date
FROM
results.cohort outcome
INNER JOIN outcome_ids
	ON cohort_definition_id = outcome_id;
ANALYZE outcomes
;

-- ---- VignetteWithSampling.sql ----
DROP TABLE IF EXISTS results.@outcomeTable;
CREATE TABLE results.@outcomeTable
 AS
SELECT
1 AS cohort_definition_id,
	subject_id,
	cohort_start_date,
	cohort_end_date
FROM
(
	SELECT ROW_NUMBER()OVER (ORDER BY MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)) AS rn,
		condition_start_date AS cohort_start_date,
		condition_end_date AS cohort_end_date,
		condition_occurrence.person_id AS subject_id
	FROM cdm.condition_occurrence
	INNER JOIN cdm.visit_occurrence
		ON condition_occurrence.visit_occurrence_id = visit_occurrence.visit_occurrence_id
	WHERE condition_concept_id IN (
			SELECT descendant_concept_id
			FROM cdm.concept_ancestor
			WHERE ancestor_concept_id = 192671 -- GI - Gastrointestinal haemorrhage
			)
		AND visit_occurrence.visit_concept_id IN (9201, 9203)
	) all_outcomes
WHERE rn <= @max_outcomes;

-- ============================================================
-- SECTION: sql_server (3 files)
-- ============================================================

-- ---- sql_server/migrations/Migration_1-v5_0_0.sql ----
-- Database migrations for version 5.0.0
-- This migration updates the schema:
 -- 1. Deprecates the outcome_rate_ adjusted_rate, stable, and p fields from the time_trend  table (no change to the data).
 -- 2. Adds the ratio and adjusted_ratio fields to the time_trend  table
ALTER TABLE results.sccs_time_trend  ADD COLUMN ratio NUMERIC, ADD COLUMN adjusted_ratio NUMERIC;

-- ---- sql_server/migrations/Migration_2-v5_1_0.sql ----
-- Database migrations for version 5.1.0
-- This migration updates the schema:
-- 1. Adds the nesting_cohort_id to the sccs_exposures_outcome_set table.
-- 2. Adds the one_sided_p and calibrated_one_sided_p fields to the sccs_result table.
-- 3. Adds the unblind_for_evidence_synthesis field to the sccs_diagnostics_summary table.
ALTER TABLE results.sccs_exposures_outcome_set  ADD COLUMN nesting_cohort_id INT;
ALTER TABLE results.sccs_result  ADD COLUMN one_sided_p NUMERIC, ADD COLUMN calibrated_one_sided_p NUMERIC;
ALTER TABLE results.sccs_diagnostics_summary  ADD COLUMN unblind_for_evidence_synthesis INT;

-- ---- sql_server/migrations/Migration_3-v6_0_0.sql ----
-- Database migrations for version 6.0.0
-- This migration updates the schema:
-- 1. Deprecates the sccs_event_dep_observation table. (No changes)
-- 2. Adds pre_exposure and end_of_observation_period fields to sccs_covariate_analysis table.
-- 3. Deprecates the time_trend_p, time_trend_diagnostic, pre_exposure_p and pre_exposure_diagnostic from sccs_diagnostics_summary table. (No changes)
-- 4. Adds the time_stability_p, time_stability_diagnostic, event_exposure_lb, event_exposure_ub,  event_exposure_diagnostic, event_observation_lb, event_observation_ub, event_observation_diagnostic, rare_outcome_prevalence, and rare_outcome_diagnostic fields to the sccs_diagnostics_summary table.
-- 5. Adds the gradient field to the sccs_likelihood_profile table.
ALTER TABLE results.sccs_covariate_analysis  ADD COLUMN pre_exposure INT;
ALTER TABLE results.sccs_covariate_analysis  ADD COLUMN end_of_observation_period INT;
ALTER TABLE results.sccs_diagnostics_summary  ADD COLUMN time_stability_p NUMERIC;
ALTER TABLE results.sccs_diagnostics_summary  ADD COLUMN time_stability_diagnostic VARCHAR(20);
ALTER TABLE results.sccs_diagnostics_summary  ADD COLUMN event_exposure_lb NUMERIC;
ALTER TABLE results.sccs_diagnostics_summary  ADD COLUMN event_exposure_ub NUMERIC;
ALTER TABLE results.sccs_diagnostics_summary  ADD COLUMN event_exposure_diagnostic VARCHAR(20);
ALTER TABLE results.sccs_diagnostics_summary  ADD COLUMN event_observation_lb NUMERIC;
ALTER TABLE results.sccs_diagnostics_summary  ADD COLUMN event_observation_ub NUMERIC;
ALTER TABLE results.sccs_diagnostics_summary  ADD COLUMN event_observation_diagnostic VARCHAR(20);
ALTER TABLE results.sccs_diagnostics_summary  ADD COLUMN rare_outcome_prevalence NUMERIC;
ALTER TABLE results.sccs_diagnostics_summary  ADD COLUMN rare_outcome_diagnostic VARCHAR(20);
ALTER TABLE results.sccs_likelihood_profile  ADD COLUMN gradient NUMERIC;

-- ============================================================
-- SECTION: root (12 files)
-- ============================================================

-- ---- vignette.sql ----
/***********************************
File vignette.sql 
***********************************/
DROP TABLE IF EXISTS results.@outcomeTable;
CREATE TABLE results.@outcomeTable
 AS
SELECT
1 AS cohort_definition_id,
	condition_start_date AS cohort_start_date,
	condition_end_date AS cohort_end_date,
	condition_occurrence.person_id AS subject_id
FROM
cdm.condition_occurrence
INNER JOIN cdm.visit_occurrence
	ON condition_occurrence.visit_occurrence_id = visit_occurrence.visit_occurrence_id
WHERE condition_concept_id IN (
		SELECT descendant_concept_id
		FROM cdm.concept_ancestor
		WHERE ancestor_concept_id = 192671 -- GI - Gastrointestinal haemorrhage
		)
	AND visit_occurrence.visit_concept_id IN (9201, 9203);
