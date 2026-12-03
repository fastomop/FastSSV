-- Combined CohortMethod SQL (10 files from output/rendered_pg/CohortMethod/inst/sql)

-- ---- CreateOrCountCohorts.sql ----
/************************************************************************
Copyright 2026 Observational Health Data Sciences and Informatics
This file is part of CohortMethod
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
-- raw_cohorts
CREATE TEMP TABLE cohort_person
AS
WITH raw_cohorts  AS (
	SELECT exposure_table.person_id AS subject_id,
		drug_concept_id AS cohort_definition_id,
		drug_era_start_date AS cohort_start_date,
		drug_era_end_date AS cohort_end_date
	FROM  CDM_SIM.drug_era exposure_table
	WHERE exposure_table.drug_concept_id IN (, )
)
-- joined_with_obs_period
, joined_with_obs_period AS (
SELECT subject_id,
	  cohort_definition_id,
		cohort_start_date,
		cohort_end_date,
		observation_period_start_date,
		observation_period_end_date
	FROM raw_cohorts
  INNER JOIN cdm.observation_period
	  ON subject_id = person_id
	 WHERE cohort_start_date <= observation_period_end_date
	    AND cohort_start_date >= observation_period_start_date
)
-- Generating a unique row_id that can be used instead of the compound key
-- (subjectId, cohort_definition_id, cohort_start_date) for easier joining etc.
 SELECT
ROW_NUMBER() OVER (ORDER BY subject_id, cohort_start_date) AS row_id,
  subject_id,
	cohort_definition_id,
	cohort_start_date,
	(CAST(cohort_start_date AS DATE) - CAST(observation_period_start_date AS DATE)) AS days_from_obs_start,
		(CAST(cohort_end_date AS DATE) - CAST(cohort_start_date AS DATE))
	 AS days_to_cohort_end,
		(CAST(observation_period_end_date AS DATE) - CAST(cohort_start_date AS DATE))
	 AS days_to_obs_end,
	cohort_end_date
FROM
joined_with_obs_period
;
ANALYZE cohort_person
;


-- ---- CreateResultsDataModel.sql ----
CREATE TABLE @database_schema.@table_prefixcm_attrition (
  	 sequence_number INT NOT NULL,
	 description VARCHAR,
	 subjects INT,
	 exposure_id INT NOT NULL,
	 target_id INT NOT NULL,
	 comparator_id INT NOT NULL,
	 analysis_id INT NOT NULL,
	 outcome_id INT NOT NULL,
	 database_id VARCHAR NOT NULL,
	PRIMARY KEY(sequence_number,exposure_id,target_id,comparator_id,analysis_id,outcome_id,database_id)
);
CREATE TABLE @database_schema.@table_prefixcm_follow_up_dist (
  	 target_id INT NOT NULL,
	 comparator_id INT NOT NULL,
	 outcome_id INT NOT NULL,
	 analysis_id INT NOT NULL,
	 target_min_days NUMERIC,
	 target_p_10_days NUMERIC,
	 target_p_25_days NUMERIC,
	 target_median_days NUMERIC,
	 target_p_75_days NUMERIC,
	 target_p_90_days NUMERIC,
	 target_max_days NUMERIC,
	 comparator_min_days NUMERIC,
	 comparator_p_10_days NUMERIC,
	 comparator_p_25_days NUMERIC,
	 comparator_median_days NUMERIC,
	 comparator_p_75_days NUMERIC,
	 comparator_p_90_days NUMERIC,
	 comparator_max_days NUMERIC,
	 target_min_date DATE,
	 target_max_date DATE,
	 comparator_min_date DATE,
	 comparator_max_date DATE,
	 database_id VARCHAR NOT NULL,
	PRIMARY KEY(target_id,comparator_id,outcome_id,analysis_id,database_id)
);
CREATE TABLE @database_schema.@table_prefixcm_analysis (
  	 analysis_id INT NOT NULL,
	 description VARCHAR,
	 definition VARCHAR,
	PRIMARY KEY(analysis_id)
);
CREATE TABLE @database_schema.@table_prefixcm_result (
  	 analysis_id INT NOT NULL,
	 target_id INT NOT NULL,
	 comparator_id INT NOT NULL,
	 outcome_id INT NOT NULL,
	 rr NUMERIC,
	 ci_95_lb NUMERIC,
	 ci_95_ub NUMERIC,
	 p NUMERIC,
	 target_subjects INT,
	 comparator_subjects INT,
	 target_days INT,
	 comparator_days INT,
	 target_outcomes INT,
	 comparator_outcomes INT,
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
	PRIMARY KEY(analysis_id,target_id,comparator_id,outcome_id,database_id)
);
CREATE TABLE @database_schema.@table_prefixcm_interaction_result (
  	 analysis_id INT NOT NULL,
	 target_id INT NOT NULL,
	 comparator_id INT NOT NULL,
	 outcome_id INT NOT NULL,
	 interaction_covariate_id INT NOT NULL,
	 rr NUMERIC,
	 ci_95_lb NUMERIC,
	 ci_95_ub NUMERIC,
	 p NUMERIC,
	 target_subjects INT,
	 comparator_subjects INT,
	 target_days INT,
	 comparator_days INT,
	 target_outcomes INT,
	 comparator_outcomes INT,
	 log_rr NUMERIC,
	 se_log_rr NUMERIC,
	 calibrated_rr NUMERIC,
	 calibrated_ci_95_lb NUMERIC,
	 calibrated_ci_95_ub NUMERIC,
	 calibrated_p NUMERIC,
	 calibrated_log_rr NUMERIC,
	 calibrated_se_log_rr NUMERIC,
	 database_id VARCHAR NOT NULL,
	PRIMARY KEY(analysis_id,target_id,comparator_id,outcome_id,interaction_covariate_id,database_id)
);
CREATE TABLE @database_schema.@table_prefixcm_covariate (
  	 covariate_id BIGINT NOT NULL,
	 covariate_name VARCHAR,
	 analysis_id INT NOT NULL,
	 covariate_analysis_id INT,
	 database_id VARCHAR NOT NULL,
	PRIMARY KEY(covariate_id,analysis_id,database_id)
);
CREATE TABLE @database_schema.@table_prefixcm_covariate_analysis (
  	 covariate_analysis_id INT NOT NULL,
	 covariate_analysis_name VARCHAR,
	 analysis_id INT NOT NULL,
	PRIMARY KEY(covariate_analysis_id,analysis_id)
);
CREATE TABLE @database_schema.@table_prefixcm_covariate_balance (
  	 database_id VARCHAR NOT NULL,
	 target_id INT NOT NULL,
	 comparator_id INT NOT NULL,
	 outcome_id INT NOT NULL,
	 analysis_id INT NOT NULL,
	 covariate_id BIGINT NOT NULL,
	 target_mean_before NUMERIC,
	 comparator_mean_before NUMERIC,
	 std_diff_before NUMERIC,
	 target_mean_after NUMERIC,
	 comparator_mean_after NUMERIC,
	 std_diff_after NUMERIC,
	PRIMARY KEY(database_id,target_id,comparator_id,outcome_id,analysis_id,covariate_id)
);
CREATE TABLE @database_schema.@table_prefixcm_diagnostics_summary (
  	 analysis_id INT NOT NULL,
	 target_id INT NOT NULL,
	 comparator_id INT NOT NULL,
	 outcome_id INT NOT NULL,
	 database_id VARCHAR NOT NULL,
	 max_sdm NUMERIC,
	 shared_max_sdm NUMERIC,
	 equipoise NUMERIC,
	 mdrr NUMERIC,
	 attrition_fraction NUMERIC,
	 ease NUMERIC,
	 balance_diagnostic VARCHAR(20),
	 shared_balance_diagnostic VARCHAR(20),
	 equipoise_diagnostic VARCHAR(20),
	 mdrr_diagnostic VARCHAR(20),
	 attrition_diagnostic VARCHAR(20),
	 ease_diagnostic VARCHAR(20),
	 unblind INT,
	PRIMARY KEY(analysis_id,target_id,comparator_id,outcome_id,database_id)
);
CREATE TABLE @database_schema.@table_prefixcm_target_comparator_outcome (
  	 outcome_id INT NOT NULL,
	 outcome_of_interest INT,
	 true_effect_size NUMERIC,
	 target_id INT NOT NULL,
	 comparator_id INT NOT NULL,
	PRIMARY KEY(outcome_id,target_id,comparator_id)
);
CREATE TABLE @database_schema.@table_prefixcm_kaplan_meier_dist (
  	 time_day INT NOT NULL,
	 target_survival NUMERIC,
	 target_survival_lb NUMERIC,
	 target_survival_ub NUMERIC,
	 comparator_survival NUMERIC,
	 comparator_survival_lb NUMERIC,
	 comparator_survival_ub NUMERIC,
	 target_at_risk INT,
	 comparator_at_risk INT,
	 target_id INT NOT NULL,
	 comparator_id INT NOT NULL,
	 outcome_id INT NOT NULL,
	 analysis_id INT NOT NULL,
	 database_id VARCHAR NOT NULL,
	PRIMARY KEY(time_day,target_id,comparator_id,outcome_id,analysis_id,database_id)
);
CREATE TABLE @database_schema.@table_prefixcm_likelihood_profile (
  	 log_rr NUMERIC NOT NULL,
	 log_likelihood NUMERIC,
	 target_id INT NOT NULL,
	 comparator_id INT NOT NULL,
	 outcome_id INT NOT NULL,
	 analysis_id INT NOT NULL,
	 database_id VARCHAR NOT NULL,
	PRIMARY KEY(log_rr,target_id,comparator_id,outcome_id,analysis_id,database_id)
);
CREATE TABLE @database_schema.@table_prefixcm_preference_score_dist (
  	 analysis_id INT NOT NULL,
	 target_id INT NOT NULL,
	 comparator_id INT NOT NULL,
	 database_id VARCHAR NOT NULL,
	 preference_score NUMERIC NOT NULL,
	 target_density NUMERIC,
	 comparator_density NUMERIC,
	PRIMARY KEY(analysis_id,target_id,comparator_id,database_id,preference_score)
);
CREATE TABLE @database_schema.@table_prefixcm_propensity_model (
  	 target_id INT NOT NULL,
	 comparator_id INT NOT NULL,
	 analysis_id INT NOT NULL,
	 database_id VARCHAR NOT NULL,
	 covariate_id BIGINT NOT NULL,
	 coefficient NUMERIC,
	PRIMARY KEY(target_id,comparator_id,analysis_id,database_id,covariate_id)
);
CREATE TABLE @database_schema.@table_prefixcm_shared_covariate_balance (
  	 database_id VARCHAR NOT NULL,
	 target_id INT NOT NULL,
	 comparator_id INT NOT NULL,
	 analysis_id INT NOT NULL,
	 covariate_id BIGINT NOT NULL,
	 target_mean_before NUMERIC,
	 comparator_mean_before NUMERIC,
	 std_diff_before NUMERIC,
	 target_mean_after NUMERIC,
	 comparator_mean_after NUMERIC,
	 std_diff_after NUMERIC,
	PRIMARY KEY(database_id,target_id,comparator_id,analysis_id,covariate_id)
);


-- ---- GetCohorts.sql ----
-- Storing person_id as a VARCHAR because R doesn't support 64-bit integers. Generating
-- a proper integer (person_seq_id) on the fly for easy joining, etc.
SELECT row_id,
	person_seq_id,
	CAST(cohort.subject_id AS VARCHAR(30)) AS person_id,
	CASE WHEN cohort_definition_id =  THEN 1 ELSE 0 END AS treatment,
	cohort_start_date,
	days_from_obs_start,
	days_to_cohort_end,
	days_to_obs_end
FROM cohort cohort
INNER JOIN (
	SELECT subject_id,
		ROW_NUMBER() OVER (ORDER BY subject_id) AS person_seq_id
	FROM (
		SELECT DISTINCT subject_id
    FROM cohort cohort
		) tmp
	) unique_ids
	ON cohort.subject_id = unique_ids.subject_id
ORDER BY cohort.subject_id


-- ---- GetOutcomes.sql ----
/************************************************************************
@file GetOutcomes.sql
Copyright 2026 Observational Health Data Sciences and Informatics
This file is part of CohortMethod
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
SELECT DISTINCT row_id,
	ancestor_concept_id AS outcome_id,
	(CAST(condition_era_start_date AS DATE) - CAST(cohort_start_date AS DATE)) AS days_to_event
FROM cohort_person cohort_person
INNER JOIN cdm.condition_era
	ON subject_id = person_id
INNER JOIN (
	SELECT descendant_concept_id,
		ancestor_concept_id
	FROM cdm.concept_ancestor
	WHERE ancestor_concept_id IN ()
	) concept_ancestor
	ON condition_concept_id = descendant_concept_id
WHERE (CAST(cohort_start_date AS DATE) - CAST(condition_era_start_date AS DATE)) <= days_from_obs_start
	AND (CAST(condition_era_start_date AS DATE) - CAST(cohort_start_date AS DATE)) <= days_to_obs_end


-- ---- RemoveCohortTempTables.sql ----
TRUNCATE TABLE cohort_person;
DROP TABLE cohort_person;


-- ---- SampleCohorts.sql ----
/************************************************************************
@file SampleCohorts.sql
Copyright 2026 Observational Health Data Sciences and Informatics
This file is part of CohortMethod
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
DROP TABLE IF EXISTS cohort_sample;
CREATE TEMP TABLE cohort_sample
AS
SELECT
row_id,
	subject_id,
	cohort_start_date,
	days_from_obs_start,
	days_to_cohort_end,
	days_to_obs_end,
	cohort_definition_id
FROM
(
	SELECT row_id,
		subject_id,
		cohort_start_date,
		days_from_obs_start,
		days_to_cohort_end,
		days_to_obs_end,
		cohort_definition_id,
		ROW_NUMBER() OVER ( PARTITION BY cohort_definition_id ORDER BY MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)) AS rn
	FROM cohort_person
) random_order	
WHERE rn <= 2500000;
ANALYZE cohort_sample
;


-- ---- coxibVsNonselVsGiBleed.sql ----
/***********************************
File coxibVsNonselVsGiBleed.sql
***********************************/
DROP TABLE IF EXISTS results.coxibVsNonselVsGiBleed;
CREATE TABLE results.coxibVsNonselVsGiBleed (
  cohort_definition_id INT,
  cohort_start_date DATE,
	cohort_end_date DATE,
	subject_id BIGINT
	);
INSERT INTO results.coxibVsNonselVsGiBleed (
	cohort_definition_id,
	cohort_start_date,
	cohort_end_date,
	subject_id
	)
SELECT 1, -- Exposure
	drug_era_start_date,
	drug_era_end_date,
	person_id
FROM cdm.drug_era
WHERE drug_concept_id = 1118084;-- celecoxib
INSERT INTO results.coxibVsNonselVsGiBleed (
	cohort_definition_id,
	cohort_start_date,
	cohort_end_date,
	subject_id
	)
SELECT 2, -- Comparator
	drug_era_start_date,
	drug_era_end_date,
	person_id
FROM cdm.drug_era
WHERE drug_concept_id = 1124300; --diclofenac
INSERT INTO results.coxibVsNonselVsGiBleed (
	cohort_definition_id,
	cohort_start_date,
	cohort_end_date,
	subject_id
	)
SELECT 3, -- Outcome
	condition_start_date,
	condition_end_date,
	condition_occurrence.person_id
FROM cdm.condition_occurrence
INNER JOIN cdm.visit_occurrence
	ON condition_occurrence.visit_occurrence_id = visit_occurrence.visit_occurrence_id
WHERE condition_concept_id IN (
		SELECT descendant_concept_id
		FROM cdm.concept_ancestor
		WHERE ancestor_concept_id = 192671 -- GI - Gastrointestinal haemorrhage
		)
	AND visit_occurrence.visit_concept_id IN (9201, 9203);


-- ---- sql_server/migrations/Migration_1-v5_2_0.sql ----
-- Database migrations for version 5.2.0
-- This migration updates the schema:
-- 1. Table cm_result add target_estimator, one_sided_p and calibrated_one_sided_p fields
-- 2. Tablec m_interaction_result add target_estimator field
-- 3. Table cm_covariate_balance and cm_shared_covariate_balance add:
--   - mean_before
--   - mean_after
--   - target_std_diff
--   - comparator_std_diff
--   - target_comparator_std_diff
-- 4. Table cm_diagnostics_summary deprecate:
--   - attrition_fraction
--   - attrition_diagnostic
--    Add:
--   - generalizability_max_sdm
--   - generalizability_diagnostic
--   - unblind_for_evidence_synthesis
ALTER TABLE @database_schema.@table_prefixcm_result  ADD COLUMN target_estimator VARCHAR(3), ADD COLUMN one_sided_p NUMERIC, ADD COLUMN calibrated_one_sided_p NUMERIC;
ALTER TABLE @database_schema.@table_prefixcm_interaction_result  ADD COLUMN target_estimator VARCHAR(3);
ALTER TABLE @database_schema.@table_prefixcm_covariate_balance  ADD COLUMN mean_before NUMERIC, ADD COLUMN mean_after NUMERIC, ADD COLUMN target_std_diff NUMERIC, ADD COLUMN comparator_std_diff NUMERIC, ADD COLUMN target_comparator_std_diff NUMERIC;
ALTER TABLE @database_schema.@table_prefixcm_shared_covariate_balance  ADD COLUMN mean_before NUMERIC, ADD COLUMN mean_after NUMERIC, ADD COLUMN target_std_diff NUMERIC, ADD COLUMN comparator_std_diff NUMERIC, ADD COLUMN target_comparator_std_diff NUMERIC;
ALTER TABLE @database_schema.@table_prefixcm_diagnostics_summary  ADD COLUMN generalizability_max_sdm NUMERIC, ADD COLUMN generalizability_diagnostic VARCHAR(20), ADD COLUMN unblind_for_evidence_synthesis INT;


-- ---- sql_server/migrations/Migration_2-v5_2_2.sql ----
-- Generated SQL statements to alter columns to BIGINT data type
-- Alter columns (and primary key) in cm_attrition
CREATE TABLE @database_schema.@table_prefixcm_attrition_new (
  sequence_number INT NOT NULL,
  description VARCHAR NOT NULL,
  subjects INT NOT NULL,
  exposure_id BIGINT NOT NULL,
  target_id BIGINT NOT NULL,
  comparator_id BIGINT NOT NULL,
  analysis_id INT NOT NULL,
  outcome_id BIGINT NOT NULL,
  database_id VARCHAR NOT NULL,
  PRIMARY KEY (sequence_number, exposure_id, target_id, comparator_id, analysis_id, outcome_id, database_id)
);
INSERT INTO @database_schema.@table_prefixcm_attrition_new (
  sequence_number,
  description,
  subjects,
  exposure_id,
  target_id,
  comparator_id,
  analysis_id,
  outcome_id,
  database_id
) SELECT   sequence_number,
  description,
  subjects,
  exposure_id,
  target_id,
  comparator_id,
  analysis_id,
  outcome_id,
  database_id
FROM @database_schema.@table_prefixcm_attrition;
DROP TABLE @database_schema.@table_prefixcm_attrition;
ALTER TABLE @database_schema.@table_prefixcm_attrition_new RENAME TO @table_prefixcm_attrition;
-- Alter columns (and primary key) in cm_follow_up_dist
CREATE TABLE @database_schema.@table_prefixcm_follow_up_dist_new (
  target_id BIGINT NOT NULL,
  comparator_id BIGINT NOT NULL,
  outcome_id BIGINT NOT NULL,
  analysis_id INT NOT NULL,
  target_min_days NUMERIC,
  target_p_10_days NUMERIC,
  target_p_25_days NUMERIC,
  target_median_days NUMERIC,
  target_p_75_days NUMERIC,
  target_p_90_days NUMERIC,
  target_max_days NUMERIC,
  comparator_min_days NUMERIC,
  comparator_p_10_days NUMERIC,
  comparator_p_25_days NUMERIC,
  comparator_median_days NUMERIC,
  comparator_p_75_days NUMERIC,
  comparator_p_90_days NUMERIC,
  comparator_max_days NUMERIC,
  target_min_date DATE,
  target_max_date DATE,
  comparator_min_date DATE,
  comparator_max_date DATE,
  database_id VARCHAR NOT NULL,
  PRIMARY KEY (target_id, comparator_id, outcome_id, analysis_id, database_id)
);
INSERT INTO @database_schema.@table_prefixcm_follow_up_dist_new (
  target_id,
  comparator_id,
  outcome_id,
  analysis_id,
  target_min_days,
  target_p_10_days,
  target_p_25_days,
  target_median_days,
  target_p_75_days,
  target_p_90_days,
  target_max_days,
  comparator_min_days,
  comparator_p_10_days,
  comparator_p_25_days,
  comparator_median_days,
  comparator_p_75_days,
  comparator_p_90_days,
  comparator_max_days,
  target_min_date,
  target_max_date,
  comparator_min_date,
  comparator_max_date,
  database_id
) SELECT   target_id,
  comparator_id,
  outcome_id,
  analysis_id,
  target_min_days,
  target_p_10_days,
  target_p_25_days,
  target_median_days,
  target_p_75_days,
  target_p_90_days,
  target_max_days,
  comparator_min_days,
  comparator_p_10_days,
  comparator_p_25_days,
  comparator_median_days,
  comparator_p_75_days,
  comparator_p_90_days,
  comparator_max_days,
  target_min_date,
  target_max_date,
  comparator_min_date,
  comparator_max_date,
  database_id
FROM @database_schema.@table_prefixcm_follow_up_dist;
DROP TABLE @database_schema.@table_prefixcm_follow_up_dist;
ALTER TABLE @database_schema.@table_prefixcm_follow_up_dist_new RENAME TO @table_prefixcm_follow_up_dist;
-- Alter columns (and primary key) in cm_result
CREATE TABLE @database_schema.@table_prefixcm_result_new (
  analysis_id INT NOT NULL,
  target_id BIGINT NOT NULL,
  comparator_id BIGINT NOT NULL,
  outcome_id BIGINT NOT NULL,
  rr NUMERIC,
  ci_95_lb NUMERIC,
  ci_95_ub NUMERIC,
  p NUMERIC,
  one_sided_p NUMERIC,
  target_subjects INT NOT NULL,
  comparator_subjects INT NOT NULL,
  target_days INT NOT NULL,
  comparator_days INT NOT NULL,
  target_outcomes INT NOT NULL,
  comparator_outcomes INT NOT NULL,
  log_rr NUMERIC,
  se_log_rr NUMERIC,
  llr NUMERIC,
  calibrated_rr NUMERIC,
  calibrated_ci_95_lb NUMERIC,
  calibrated_ci_95_ub NUMERIC,
  calibrated_p NUMERIC,
  calibrated_one_sided_p NUMERIC,
  calibrated_log_rr NUMERIC,
  calibrated_se_log_rr NUMERIC,
  target_estimator VARCHAR NOT NULL,
  database_id VARCHAR NOT NULL,
  PRIMARY KEY (analysis_id, target_id, comparator_id, outcome_id, database_id)
);
INSERT INTO @database_schema.@table_prefixcm_result_new (
  analysis_id,
  target_id,
  comparator_id,
  outcome_id,
  rr,
  ci_95_lb,
  ci_95_ub,
  p,
  one_sided_p,
  target_subjects,
  comparator_subjects,
  target_days,
  comparator_days,
  target_outcomes,
  comparator_outcomes,
  log_rr,
  se_log_rr,
  llr,
  calibrated_rr,
  calibrated_ci_95_lb,
  calibrated_ci_95_ub,
  calibrated_p,
  calibrated_one_sided_p,
  calibrated_log_rr,
  calibrated_se_log_rr,
  target_estimator,
  database_id
) SELECT   analysis_id,
  target_id,
  comparator_id,
  outcome_id,
  rr,
  ci_95_lb,
  ci_95_ub,
  p,
  one_sided_p,
  target_subjects,
  comparator_subjects,
  target_days,
  comparator_days,
  target_outcomes,
  comparator_outcomes,
  log_rr,
  se_log_rr,
  llr,
  calibrated_rr,
  calibrated_ci_95_lb,
  calibrated_ci_95_ub,
  calibrated_p,
  calibrated_one_sided_p,
  calibrated_log_rr,
  calibrated_se_log_rr,
  target_estimator,
  database_id
FROM @database_schema.@table_prefixcm_result;
DROP TABLE @database_schema.@table_prefixcm_result;
ALTER TABLE @database_schema.@table_prefixcm_result_new RENAME TO @table_prefixcm_result;
-- Alter columns (and primary key) in cm_interaction_result
CREATE TABLE @database_schema.@table_prefixcm_interaction_result_new (
  analysis_id INT NOT NULL,
  target_id BIGINT NOT NULL,
  comparator_id BIGINT NOT NULL,
  outcome_id BIGINT NOT NULL,
  interaction_covariate_id INT NOT NULL,
  rr NUMERIC NOT NULL,
  ci_95_lb NUMERIC NOT NULL,
  ci_95_ub NUMERIC NOT NULL,
  p NUMERIC NOT NULL,
  target_subjects INT NOT NULL,
  comparator_subjects INT NOT NULL,
  target_days INT NOT NULL,
  comparator_days INT NOT NULL,
  target_outcomes INT NOT NULL,
  comparator_outcomes INT NOT NULL,
  log_rr NUMERIC,
  se_log_rr NUMERIC,
  calibrated_rr NUMERIC,
  calibrated_ci_95_lb NUMERIC,
  calibrated_ci_95_ub NUMERIC,
  calibrated_p NUMERIC,
  calibrated_log_rr NUMERIC,
  calibrated_se_log_rr NUMERIC,
  target_estimator VARCHAR NOT NULL,
  database_id VARCHAR NOT NULL,
  PRIMARY KEY (analysis_id, target_id, comparator_id, outcome_id, interaction_covariate_id, database_id)
);
INSERT INTO @database_schema.@table_prefixcm_interaction_result_new (
  analysis_id,
  target_id,
  comparator_id,
  outcome_id,
  interaction_covariate_id,
  rr,
  ci_95_lb,
  ci_95_ub,
  p,
  target_subjects,
  comparator_subjects,
  target_days,
  comparator_days,
  target_outcomes,
  comparator_outcomes,
  log_rr,
  se_log_rr,
  calibrated_rr,
  calibrated_ci_95_lb,
  calibrated_ci_95_ub,
  calibrated_p,
  calibrated_log_rr,
  calibrated_se_log_rr,
  target_estimator,
  database_id
) SELECT   analysis_id,
  target_id,
  comparator_id,
  outcome_id,
  interaction_covariate_id,
  rr,
  ci_95_lb,
  ci_95_ub,
  p,
  target_subjects,
  comparator_subjects,
  target_days,
  comparator_days,
  target_outcomes,
  comparator_outcomes,
  log_rr,
  se_log_rr,
  calibrated_rr,
  calibrated_ci_95_lb,
  calibrated_ci_95_ub,
  calibrated_p,
  calibrated_log_rr,
  calibrated_se_log_rr,
  target_estimator,
  database_id
FROM @database_schema.@table_prefixcm_interaction_result;
DROP TABLE @database_schema.@table_prefixcm_interaction_result;
ALTER TABLE @database_schema.@table_prefixcm_interaction_result_new RENAME TO @table_prefixcm_interaction_result;
-- Alter columns (and primary key) in cm_covariate_balance
CREATE TABLE @database_schema.@table_prefixcm_covariate_balance_new (
  database_id VARCHAR NOT NULL,
  target_id BIGINT NOT NULL,
  comparator_id BIGINT NOT NULL,
  outcome_id BIGINT NOT NULL,
  analysis_id INT NOT NULL,
  covariate_id BIGINT NOT NULL,
  target_mean_before NUMERIC,
  comparator_mean_before NUMERIC,
  mean_before NUMERIC,
  std_diff_before NUMERIC,
  mean_after NUMERIC,
  target_mean_after NUMERIC,
  comparator_mean_after NUMERIC,
  std_diff_after NUMERIC,
  target_std_diff NUMERIC,
  comparator_std_diff NUMERIC,
  target_comparator_std_diff NUMERIC,
  PRIMARY KEY (database_id, target_id, comparator_id, outcome_id, analysis_id, covariate_id)
);
INSERT INTO @database_schema.@table_prefixcm_covariate_balance_new (
  database_id,
  target_id,
  comparator_id,
  outcome_id,
  analysis_id,
  covariate_id,
  target_mean_before,
  comparator_mean_before,
  mean_before,
  std_diff_before,
  mean_after,
  target_mean_after,
  comparator_mean_after,
  std_diff_after,
  target_std_diff,
  comparator_std_diff,
  target_comparator_std_diff
) SELECT   database_id,
  target_id,
  comparator_id,
  outcome_id,
  analysis_id,
  covariate_id,
  target_mean_before,
  comparator_mean_before,
  mean_before,
  std_diff_before,
  mean_after,
  target_mean_after,
  comparator_mean_after,
  std_diff_after,
  target_std_diff,
  comparator_std_diff,
  target_comparator_std_diff
FROM @database_schema.@table_prefixcm_covariate_balance;
DROP TABLE @database_schema.@table_prefixcm_covariate_balance;
ALTER TABLE @database_schema.@table_prefixcm_covariate_balance_new RENAME TO @table_prefixcm_covariate_balance;
-- Alter columns (and primary key) in cm_diagnostics_summary
CREATE TABLE @database_schema.@table_prefixcm_diagnostics_summary_new (
  analysis_id INT NOT NULL,
  target_id BIGINT NOT NULL,
  comparator_id BIGINT NOT NULL,
  outcome_id BIGINT NOT NULL,
  database_id VARCHAR NOT NULL,
  max_sdm NUMERIC,
  shared_max_sdm NUMERIC,
  equipoise NUMERIC,
  mdrr NUMERIC,
  attrition_fraction NUMERIC,
  generalizability_max_sdm NUMERIC,
  ease NUMERIC,
  balance_diagnostic VARCHAR(20) NOT NULL,
  shared_balance_diagnostic VARCHAR(20) NOT NULL,
  equipoise_diagnostic VARCHAR(20) NOT NULL,
  mdrr_diagnostic VARCHAR(20) NOT NULL,
  attrition_diagnostic VARCHAR(20),
  generalizability_diagnostic VARCHAR(20) NOT NULL,
  ease_diagnostic VARCHAR(20) NOT NULL,
  unblind INT NOT NULL,
  unblind_for_evidence_synthesis INT NOT NULL,
  PRIMARY KEY (analysis_id, target_id, comparator_id, outcome_id, database_id)
);
INSERT INTO @database_schema.@table_prefixcm_diagnostics_summary_new (
  analysis_id,
  target_id,
  comparator_id,
  outcome_id,
  database_id,
  max_sdm,
  shared_max_sdm,
  equipoise,
  mdrr,
  attrition_fraction,
  generalizability_max_sdm,
  ease,
  balance_diagnostic,
  shared_balance_diagnostic,
  equipoise_diagnostic,
  mdrr_diagnostic,
  attrition_diagnostic,
  generalizability_diagnostic,
  ease_diagnostic,
  unblind,
  unblind_for_evidence_synthesis
) SELECT   analysis_id,
  target_id,
  comparator_id,
  outcome_id,
  database_id,
  max_sdm,
  shared_max_sdm,
  equipoise,
  mdrr,
  attrition_fraction,
  generalizability_max_sdm,
  ease,
  balance_diagnostic,
  shared_balance_diagnostic,
  equipoise_diagnostic,
  mdrr_diagnostic,
  attrition_diagnostic,
  generalizability_diagnostic,
  ease_diagnostic,
  unblind,
  unblind_for_evidence_synthesis
FROM @database_schema.@table_prefixcm_diagnostics_summary;
DROP TABLE @database_schema.@table_prefixcm_diagnostics_summary;
ALTER TABLE @database_schema.@table_prefixcm_diagnostics_summary_new RENAME TO @table_prefixcm_diagnostics_summary;
-- Alter columns (and primary key) in cm_target_comparator_outcome
CREATE TABLE @database_schema.@table_prefixcm_target_comparator_outcome_new (
  outcome_id BIGINT NOT NULL,
  outcome_of_interest INT NOT NULL,
  true_effect_size NUMERIC,
  target_id BIGINT NOT NULL,
  comparator_id BIGINT NOT NULL,
  PRIMARY KEY (outcome_id, target_id, comparator_id)
);
INSERT INTO @database_schema.@table_prefixcm_target_comparator_outcome_new (
  outcome_id,
  outcome_of_interest,
  true_effect_size,
  target_id,
  comparator_id
) SELECT   outcome_id,
  outcome_of_interest,
  true_effect_size,
  target_id,
  comparator_id
FROM @database_schema.@table_prefixcm_target_comparator_outcome;
DROP TABLE @database_schema.@table_prefixcm_target_comparator_outcome;
ALTER TABLE @database_schema.@table_prefixcm_target_comparator_outcome_new RENAME TO @table_prefixcm_target_comparator_outcome;
-- Alter columns (and primary key) in cm_kaplan_meier_dist
CREATE TABLE @database_schema.@table_prefixcm_kaplan_meier_dist_new (
  time_day INT NOT NULL,
  target_survival NUMERIC NOT NULL,
  target_survival_lb NUMERIC NOT NULL,
  target_survival_ub NUMERIC NOT NULL,
  comparator_survival NUMERIC NOT NULL,
  comparator_survival_lb NUMERIC NOT NULL,
  comparator_survival_ub NUMERIC NOT NULL,
  target_at_risk INT,
  comparator_at_risk INT,
  target_id BIGINT NOT NULL,
  comparator_id BIGINT NOT NULL,
  outcome_id BIGINT NOT NULL,
  analysis_id INT NOT NULL,
  database_id VARCHAR NOT NULL,
  PRIMARY KEY (time_day, target_id, comparator_id, outcome_id, analysis_id, database_id)
);
INSERT INTO @database_schema.@table_prefixcm_kaplan_meier_dist_new (
  time_day,
  target_survival,
  target_survival_lb,
  target_survival_ub,
  comparator_survival,
  comparator_survival_lb,
  comparator_survival_ub,
  target_at_risk,
  comparator_at_risk,
  target_id,
  comparator_id,
  outcome_id,
  analysis_id,
  database_id
) SELECT   time_day,
  target_survival,
  target_survival_lb,
  target_survival_ub,
  comparator_survival,
  comparator_survival_lb,
  comparator_survival_ub,
  target_at_risk,
  comparator_at_risk,
  target_id,
  comparator_id,
  outcome_id,
  analysis_id,
  database_id
FROM @database_schema.@table_prefixcm_kaplan_meier_dist;
DROP TABLE @database_schema.@table_prefixcm_kaplan_meier_dist;
ALTER TABLE @database_schema.@table_prefixcm_kaplan_meier_dist_new RENAME TO @table_prefixcm_kaplan_meier_dist;
-- Alter columns (and primary key) in cm_likelihood_profile
CREATE TABLE @database_schema.@table_prefixcm_likelihood_profile_new (
  log_rr NUMERIC NOT NULL,
  log_likelihood NUMERIC NOT NULL,
  target_id BIGINT NOT NULL,
  comparator_id BIGINT NOT NULL,
  outcome_id BIGINT NOT NULL,
  analysis_id INT NOT NULL,
  database_id VARCHAR NOT NULL,
  PRIMARY KEY (log_rr, target_id, comparator_id, outcome_id, analysis_id, database_id)
);
INSERT INTO @database_schema.@table_prefixcm_likelihood_profile_new (
  log_rr,
  log_likelihood,
  target_id,
  comparator_id,
  outcome_id,
  analysis_id,
  database_id
) SELECT   log_rr,
  log_likelihood,
  target_id,
  comparator_id,
  outcome_id,
  analysis_id,
  database_id
FROM @database_schema.@table_prefixcm_likelihood_profile;
DROP TABLE @database_schema.@table_prefixcm_likelihood_profile;
ALTER TABLE @database_schema.@table_prefixcm_likelihood_profile_new RENAME TO @table_prefixcm_likelihood_profile;
-- Alter columns (and primary key) in cm_preference_score_dist
CREATE TABLE @database_schema.@table_prefixcm_preference_score_dist_new (
  analysis_id INT NOT NULL,
  target_id BIGINT NOT NULL,
  comparator_id BIGINT NOT NULL,
  database_id VARCHAR NOT NULL,
  preference_score NUMERIC NOT NULL,
  target_density NUMERIC NOT NULL,
  comparator_density NUMERIC NOT NULL,
  PRIMARY KEY (analysis_id, target_id, comparator_id, database_id, preference_score)
);
INSERT INTO @database_schema.@table_prefixcm_preference_score_dist_new (
  analysis_id,
  target_id,
  comparator_id,
  database_id,
  preference_score,
  target_density,
  comparator_density
) SELECT   analysis_id,
  target_id,
  comparator_id,
  database_id,
  preference_score,
  target_density,
  comparator_density
FROM @database_schema.@table_prefixcm_preference_score_dist;
DROP TABLE @database_schema.@table_prefixcm_preference_score_dist;
ALTER TABLE @database_schema.@table_prefixcm_preference_score_dist_new RENAME TO @table_prefixcm_preference_score_dist;
-- Alter columns (and primary key) in cm_propensity_model
CREATE TABLE @database_schema.@table_prefixcm_propensity_model_new (
  target_id BIGINT NOT NULL,
  comparator_id BIGINT NOT NULL,
  analysis_id INT NOT NULL,
  database_id VARCHAR NOT NULL,
  covariate_id BIGINT NOT NULL,
  coefficient NUMERIC NOT NULL,
  PRIMARY KEY (target_id, comparator_id, analysis_id, database_id, covariate_id)
);
INSERT INTO @database_schema.@table_prefixcm_propensity_model_new (
  target_id,
  comparator_id,
  analysis_id,
  database_id,
  covariate_id,
  coefficient
) SELECT   target_id,
  comparator_id,
  analysis_id,
  database_id,
  covariate_id,
  coefficient
FROM @database_schema.@table_prefixcm_propensity_model;
DROP TABLE @database_schema.@table_prefixcm_propensity_model;
ALTER TABLE @database_schema.@table_prefixcm_propensity_model_new RENAME TO @table_prefixcm_propensity_model;
-- Alter columns (and primary key) in cm_shared_covariate_balance
CREATE TABLE @database_schema.@table_prefixcm_shared_covariate_balance_new (
  database_id VARCHAR NOT NULL,
  target_id BIGINT NOT NULL,
  comparator_id BIGINT NOT NULL,
  analysis_id INT NOT NULL,
  covariate_id BIGINT NOT NULL,
  mean_before NUMERIC,
  target_mean_before NUMERIC,
  comparator_mean_before NUMERIC,
  std_diff_before NUMERIC,
  mean_after NUMERIC,
  target_mean_after NUMERIC,
  comparator_mean_after NUMERIC,
  std_diff_after NUMERIC,
  target_std_diff NUMERIC,
  comparator_std_diff NUMERIC,
  target_comparator_std_diff NUMERIC,
  PRIMARY KEY (database_id, target_id, comparator_id, analysis_id, covariate_id)
);
INSERT INTO @database_schema.@table_prefixcm_shared_covariate_balance_new (
  database_id,
  target_id,
  comparator_id,
  analysis_id,
  covariate_id,
  mean_before,
  target_mean_before,
  comparator_mean_before,
  std_diff_before,
  mean_after,
  target_mean_after,
  comparator_mean_after,
  std_diff_after,
  target_std_diff,
  comparator_std_diff,
  target_comparator_std_diff
) SELECT   database_id,
  target_id,
  comparator_id,
  analysis_id,
  covariate_id,
  mean_before,
  target_mean_before,
  comparator_mean_before,
  std_diff_before,
  mean_after,
  target_mean_after,
  comparator_mean_after,
  std_diff_after,
  target_std_diff,
  comparator_std_diff,
  target_comparator_std_diff
FROM @database_schema.@table_prefixcm_shared_covariate_balance;
DROP TABLE @database_schema.@table_prefixcm_shared_covariate_balance;
ALTER TABLE @database_schema.@table_prefixcm_shared_covariate_balance_new RENAME TO @table_prefixcm_shared_covariate_balance;


-- ---- sql_server/migrations/Migration_3-v6_0_0.sql ----
-- Database migrations for version 6.0.0
-- This migration updates the schema:
-- 1. Adds the gradient field to the cm_likelihood_profile table.
-- 2. Adds the sdm_family_wise_min_p field to the cm_diagnostics_summary table.
-- 3. Adds the shared_sdm_family_wise_min_p field to the cm_diagnostics_summary table.
-- 4. Add the cm_target_comparator table.
-- 5. Adds the target_comparator_id field, changing the primary key to use this field instead of target_id and comparator_id, for these tables:
--   - cm_attrition
--   - cm_follow_up_dist
--   - cm_result
--   - cm_interaction_result
--   - cm_covariate_balance
--   - cm_diagnostics_summary
--   - cm_target_comparator_outcome
--   - cm_target_comparator_outcome
--   - cm_kaplan_meier_dist
--   - cm_likelihood_profile
--   - cm_preference_score_dist
--   - cm_propensity_model
--   - cm_shared_covariate_balance
-- 6. Changes the data type of the interaction_covariate_id field in the cm_interaction_result table from INT to BIGINT.
-- 7. Add the std_diff_var_before, balanced_before, std_diff_var_after, and balanced_after fields to the cm_covariate_balance and cm_shared_covariate_balance tables.
ALTER TABLE @database_schema.@table_prefixcm_likelihood_profile  ADD COLUMN gradient NUMERIC;
ALTER TABLE @database_schema.@table_prefixcm_diagnostics_summary  ADD COLUMN sdm_family_wise_min_p NUMERIC;
ALTER TABLE @database_schema.@table_prefixcm_diagnostics_summary  ADD COLUMN shared_sdm_family_wise_min_p NUMERIC;
CREATE TABLE @database_schema.@table_prefixcm_target_comparator (
  target_comparator_id BIGINT NOT NULL,
  target_id BIGINT NOT NULL,
  comparator_id BIGINT NOT NULL,
  nesting_cohort_id BIGINT,
  PRIMARY KEY(target_comparator_id)
);
INSERT INTO @database_schema.@table_prefixcm_target_comparator (
  target_comparator_id,
  target_id,
  comparator_id
)
SELECT (CAST(target_id * 2654435769 / 4096 AS BIGINT) & 1048575)*4194304 +
    (CAST(comparator_id * 2654435769 / 1024 AS BIGINT) & 4194303) AS target_comparator_id,
  target_id,
  comparator_id
FROM @database_schema.@table_prefixcm_result
GROUP BY target_id,
  comparator_id;
-------------------------------------------------------------------
-- 1. cm_attrition
-------------------------------------------------------------------
CREATE TABLE @database_schema.@table_prefixcm_attrition_new (
  sequence_number INT NOT NULL,
  description VARCHAR,
  subjects INT,
  exposure_id BIGINT NOT NULL,
  target_comparator_id BIGINT NOT NULL,
  analysis_id INT NOT NULL,
  outcome_id BIGINT NOT NULL,
  database_id VARCHAR NOT NULL,
  PRIMARY KEY(sequence_number,exposure_id,target_comparator_id,analysis_id,outcome_id,database_id)
);
INSERT INTO @database_schema.@table_prefixcm_attrition_new (sequence_number,
  description,
  subjects,
  exposure_id,
  target_comparator_id,
  analysis_id,
  outcome_id,
  database_id)
SELECT sequence_number,
  description,
  subjects,
  exposure_id,
  (CAST(target_id * 2654435769 / 4096 AS BIGINT) & 1048575)*4194304 +
    (CAST(comparator_id * 2654435769 / 1024 AS BIGINT) & 4194303) AS target_comparator_id,
  analysis_id,
  outcome_id,
  database_id
FROM @database_schema.@table_prefixcm_attrition;
DROP TABLE @database_schema.@table_prefixcm_attrition;
ALTER TABLE @database_schema.@table_prefixcm_attrition_new RENAME TO @table_prefixcm_attrition;
-------------------------------------------------------------------
-- 2. cm_follow_up_dist
-------------------------------------------------------------------
CREATE TABLE @database_schema.@table_prefixcm_follow_up_dist_new (
  target_comparator_id BIGINT NOT NULL,
  outcome_id BIGINT NOT NULL,
  analysis_id INT NOT NULL,
  target_min_days NUMERIC,
  target_p_10_days NUMERIC,
  target_p_25_days NUMERIC,
  target_median_days NUMERIC,
  target_p_75_days NUMERIC,
  target_p_90_days NUMERIC,
  target_max_days NUMERIC,
  comparator_min_days NUMERIC,
  comparator_p_10_days NUMERIC,
  comparator_p_25_days NUMERIC,
  comparator_median_days NUMERIC,
  comparator_p_75_days NUMERIC,
  comparator_p_90_days NUMERIC,
  comparator_max_days NUMERIC,
  target_min_date DATE,
  target_max_date DATE,
  comparator_min_date DATE,
  comparator_max_date DATE,
  database_id VARCHAR NOT NULL,
  PRIMARY KEY(target_comparator_id,outcome_id,analysis_id,database_id)
);
INSERT INTO @database_schema.@table_prefixcm_follow_up_dist_new (
  target_comparator_id,
  outcome_id,
  analysis_id,
  target_min_days,
  target_p_10_days,
  target_p_25_days,
  target_median_days,
  target_p_75_days,
  target_p_90_days,
  target_max_days,
  comparator_min_days,
  comparator_p_10_days,
  comparator_p_25_days,
  comparator_median_days,
  comparator_p_75_days,
  comparator_p_90_days,
  comparator_max_days,
  target_min_date,
  target_max_date,
  comparator_min_date,
  comparator_max_date,
  database_id)
SELECT (CAST(target_id * 2654435769 / 4096 AS BIGINT) & 1048575)*4194304 +
    (CAST(comparator_id * 2654435769 / 1024 AS BIGINT) & 4194303) AS target_comparator_id,
  outcome_id,
  analysis_id,
  target_min_days,
  target_p_10_days,
  target_p_25_days,
  target_median_days,
  target_p_75_days,
  target_p_90_days,
  target_max_days,
  comparator_min_days,
  comparator_p_10_days,
  comparator_p_25_days,
  comparator_median_days,
  comparator_p_75_days,
  comparator_p_90_days,
  comparator_max_days,
  target_min_date,
  target_max_date,
  comparator_min_date,
  comparator_max_date,
  database_id
FROM @database_schema.@table_prefixcm_follow_up_dist;
DROP TABLE @database_schema.@table_prefixcm_follow_up_dist;
ALTER TABLE @database_schema.@table_prefixcm_follow_up_dist_new RENAME TO @table_prefixcm_follow_up_dist;
-------------------------------------------------------------------
-- 3. cm_result
-------------------------------------------------------------------
CREATE TABLE @database_schema.@table_prefixcm_result_new (
  analysis_id INT NOT NULL,
  target_comparator_id BIGINT NOT NULL,
  outcome_id BIGINT NOT NULL,
  rr NUMERIC,
  ci_95_lb NUMERIC,
  ci_95_ub NUMERIC,
  p NUMERIC,
  one_sided_p NUMERIC,
  target_subjects INT,
  comparator_subjects INT,
  target_days INT,
  comparator_days INT,
  target_outcomes INT,
  comparator_outcomes INT,
  log_rr NUMERIC,
  se_log_rr NUMERIC,
  llr NUMERIC,
  calibrated_rr NUMERIC,
  calibrated_ci_95_lb NUMERIC,
  calibrated_ci_95_ub NUMERIC,
  calibrated_p NUMERIC,
  calibrated_one_sided_p NUMERIC,
  calibrated_log_rr NUMERIC,
  calibrated_se_log_rr NUMERIC,
  target_estimator VARCHAR,
  database_id VARCHAR NOT NULL,
  PRIMARY KEY(analysis_id,target_comparator_id,outcome_id,database_id)
);
INSERT INTO @database_schema.@table_prefixcm_result_new (
  analysis_id,
  target_comparator_id,
  outcome_id,
  rr,
  ci_95_lb,
  ci_95_ub,
  p,
  one_sided_p,
  target_subjects,
  comparator_subjects,
  target_days,
  comparator_days,
  target_outcomes,
  comparator_outcomes,
  log_rr,
  se_log_rr,
  llr,
  calibrated_rr,
  calibrated_ci_95_lb,
  calibrated_ci_95_ub,
  calibrated_p,
  calibrated_one_sided_p,
  calibrated_log_rr,
  calibrated_se_log_rr,
  target_estimator,
  database_id)
SELECT analysis_id,
  (CAST(target_id * 2654435769 / 4096 AS BIGINT) & 1048575)*4194304 +
    (CAST(comparator_id * 2654435769 / 1024 AS BIGINT) & 4194303) AS target_comparator_id,
  outcome_id,
  rr,
  ci_95_lb,
  ci_95_ub,
  p,
  one_sided_p,
  target_subjects,
  comparator_subjects,
  target_days,
  comparator_days,
  target_outcomes,
  comparator_outcomes,
  log_rr,
  se_log_rr,
  llr,
  calibrated_rr,
  calibrated_ci_95_lb,
  calibrated_ci_95_ub,
  calibrated_p,
  calibrated_one_sided_p,
  calibrated_log_rr,
  calibrated_se_log_rr,
  target_estimator,
  database_id
FROM @database_schema.@table_prefixcm_result;
DROP TABLE @database_schema.@table_prefixcm_result;
ALTER TABLE @database_schema.@table_prefixcm_result_new RENAME TO @table_prefixcm_result;
-------------------------------------------------------------------
-- 4. cm_interaction_result
-------------------------------------------------------------------
CREATE TABLE @database_schema.@table_prefixcm_interaction_result_new (
  analysis_id INT NOT NULL,
  target_comparator_id BIGINT NOT NULL,
  outcome_id BIGINT NOT NULL,
  interaction_covariate_id BIGINT NOT NULL,
  rr NUMERIC,
  ci_95_lb NUMERIC,
  ci_95_ub NUMERIC,
  p NUMERIC,
  target_subjects INT,
  comparator_subjects INT,
  target_days INT,
  comparator_days INT,
  target_outcomes INT,
  comparator_outcomes INT,
  log_rr NUMERIC,
  se_log_rr NUMERIC,
  calibrated_rr NUMERIC,
  calibrated_ci_95_lb NUMERIC,
  calibrated_ci_95_ub NUMERIC,
  calibrated_p NUMERIC,
  calibrated_log_rr NUMERIC,
  calibrated_se_log_rr NUMERIC,
  target_estimator VARCHAR,
  database_id VARCHAR NOT NULL,
  PRIMARY KEY(analysis_id,target_comparator_id,outcome_id,interaction_covariate_id,database_id)
);
INSERT INTO @database_schema.@table_prefixcm_interaction_result_new (
  analysis_id,
  target_comparator_id,
  outcome_id,
  interaction_covariate_id,
  rr,
  ci_95_lb,
  ci_95_ub,
  p,
  target_subjects,
  comparator_subjects,
  target_days,
  comparator_days,
  target_outcomes,
  comparator_outcomes,
  log_rr,
  se_log_rr,
  calibrated_rr,
  calibrated_ci_95_lb,
  calibrated_ci_95_ub,
  calibrated_p,
  calibrated_log_rr,
  calibrated_se_log_rr,
  target_estimator,
  database_id)
SELECT analysis_id,
  (CAST(target_id * 2654435769 / 4096 AS BIGINT) & 1048575)*4194304 +
    (CAST(comparator_id * 2654435769 / 1024 AS BIGINT) & 4194303) AS target_comparator_id,
  outcome_id,
  interaction_covariate_id,
  rr,
  ci_95_lb,
  ci_95_ub,
  p,
  target_subjects,
  comparator_subjects,
  target_days,
  comparator_days,
  target_outcomes,
  comparator_outcomes,
  log_rr,
  se_log_rr,
  calibrated_rr,
  calibrated_ci_95_lb,
  calibrated_ci_95_ub,
  calibrated_p,
  calibrated_log_rr,
  calibrated_se_log_rr,
  target_estimator,
  database_id
FROM @database_schema.@table_prefixcm_interaction_result;
DROP TABLE @database_schema.@table_prefixcm_interaction_result;
ALTER TABLE @database_schema.@table_prefixcm_interaction_result_new RENAME TO @table_prefixcm_interaction_result;
-------------------------------------------------------------------
-- 5. cm_covariate_balance
-------------------------------------------------------------------
CREATE TABLE @database_schema.@table_prefixcm_covariate_balance_new (
  database_id VARCHAR NOT NULL,
  target_comparator_id BIGINT NOT NULL,
  outcome_id BIGINT NOT NULL,
  analysis_id INT NOT NULL,
  covariate_id BIGINT NOT NULL,
  target_mean_before NUMERIC,
  comparator_mean_before NUMERIC,
  mean_before NUMERIC,
  std_diff_before NUMERIC,
  std_diff_var_before NUMERIC,
  balanced_before INT,
  mean_after NUMERIC,
  target_mean_after NUMERIC,
  comparator_mean_after NUMERIC,
  std_diff_after NUMERIC,
  std_diff_var_after NUMERIC,
  balanced_after INT,
  target_std_diff NUMERIC,
  comparator_std_diff NUMERIC,
  target_comparator_std_diff NUMERIC,
  PRIMARY KEY(database_id,target_comparator_id,outcome_id,analysis_id,covariate_id)
);
INSERT INTO @database_schema.@table_prefixcm_covariate_balance_new (
  database_id,
  target_comparator_id,
  outcome_id,
  analysis_id,
  covariate_id,
  target_mean_before,
  comparator_mean_before,
  mean_before,
  std_diff_before,
  mean_after,
  target_mean_after,
  comparator_mean_after,
  std_diff_after,
  target_std_diff,
  comparator_std_diff,
  target_comparator_std_diff)
SELECT database_id,
  (CAST(target_id * 2654435769 / 4096 AS BIGINT) & 1048575)*4194304 +
    (CAST(comparator_id * 2654435769 / 1024 AS BIGINT) & 4194303) AS target_comparator_id,
  outcome_id,
  analysis_id,
  covariate_id,
  target_mean_before,
  comparator_mean_before,
  mean_before,
  std_diff_before,
  mean_after,
  target_mean_after,
  comparator_mean_after,
  std_diff_after,
  target_std_diff,
  comparator_std_diff,
  target_comparator_std_diff
FROM @database_schema.@table_prefixcm_covariate_balance;
DROP TABLE @database_schema.@table_prefixcm_covariate_balance;
ALTER TABLE @database_schema.@table_prefixcm_covariate_balance_new RENAME TO @table_prefixcm_covariate_balance;
-------------------------------------------------------------------
-- 6. cm_diagnostics_summary
-------------------------------------------------------------------
CREATE TABLE @database_schema.@table_prefixcm_diagnostics_summary_new (
  analysis_id INT NOT NULL,
  target_comparator_id BIGINT NOT NULL,
  outcome_id BIGINT NOT NULL,
  database_id VARCHAR NOT NULL,
  max_sdm NUMERIC,
  sdm_family_wise_min_p NUMERIC,
  shared_max_sdm NUMERIC,
  shared_sdm_family_wise_min_p NUMERIC,
  equipoise NUMERIC,
  mdrr NUMERIC,
  attrition_fraction NUMERIC,
  generalizability_max_sdm NUMERIC,
  ease NUMERIC,
  balance_diagnostic VARCHAR(20),
  shared_balance_diagnostic VARCHAR(20),
  equipoise_diagnostic VARCHAR(20),
  mdrr_diagnostic VARCHAR(20),
  attrition_diagnostic VARCHAR(20),
  generalizability_diagnostic VARCHAR(20),
  ease_diagnostic VARCHAR(20),
  unblind INT,
  unblind_for_evidence_synthesis INT,
  PRIMARY KEY(analysis_id,target_comparator_id,outcome_id,database_id)
);
INSERT INTO @database_schema.@table_prefixcm_diagnostics_summary_new (
  analysis_id,
  target_comparator_id,
  outcome_id,
  database_id,
  max_sdm,
  sdm_family_wise_min_p,
  shared_max_sdm,
  shared_sdm_family_wise_min_p,
  equipoise,
  mdrr,
  attrition_fraction,
  generalizability_max_sdm,
  ease,
  balance_diagnostic,
  shared_balance_diagnostic,
  equipoise_diagnostic,
  mdrr_diagnostic,
  attrition_diagnostic,
  generalizability_diagnostic,
  ease_diagnostic,
  unblind,
  unblind_for_evidence_synthesis)
SELECT analysis_id,
  (CAST(target_id * 2654435769 / 4096 AS BIGINT) & 1048575)*4194304 +
    (CAST(comparator_id * 2654435769 / 1024 AS BIGINT) & 4194303) AS target_comparator_id,
  outcome_id,
  database_id,
  max_sdm,
  sdm_family_wise_min_p,
  shared_max_sdm,
  shared_sdm_family_wise_min_p,
  equipoise,
  mdrr,
  attrition_fraction,
  generalizability_max_sdm,
  ease,
  balance_diagnostic,
  shared_balance_diagnostic,
  equipoise_diagnostic,
  mdrr_diagnostic,
  attrition_diagnostic,
  generalizability_diagnostic,
  ease_diagnostic,
  unblind,
  unblind_for_evidence_synthesis
FROM @database_schema.@table_prefixcm_diagnostics_summary;
DROP TABLE @database_schema.@table_prefixcm_diagnostics_summary;
ALTER TABLE @database_schema.@table_prefixcm_diagnostics_summary_new RENAME TO @table_prefixcm_diagnostics_summary;
-------------------------------------------------------------------
-- 7. cm_target_comparator_outcome
-------------------------------------------------------------------
CREATE TABLE @database_schema.@table_prefixcm_target_comparator_outcome_new (
  outcome_id BIGINT NOT NULL,
  outcome_of_interest INT,
  true_effect_size NUMERIC,
  target_comparator_id BIGINT NOT NULL,
  PRIMARY KEY(outcome_id,target_comparator_id)
);
INSERT INTO @database_schema.@table_prefixcm_target_comparator_outcome_new (
  outcome_id,
  outcome_of_interest,
  true_effect_size,
  target_comparator_id)
SELECT outcome_id,
  outcome_of_interest,
  true_effect_size,
  (CAST(target_id * 2654435769 / 4096 AS BIGINT) & 1048575)*4194304 +
    (CAST(comparator_id * 2654435769 / 1024 AS BIGINT) & 4194303) AS target_comparator_id
FROM @database_schema.@table_prefixcm_target_comparator_outcome;
DROP TABLE @database_schema.@table_prefixcm_target_comparator_outcome;
ALTER TABLE @database_schema.@table_prefixcm_target_comparator_outcome_new RENAME TO @table_prefixcm_target_comparator_outcome;
-------------------------------------------------------------------
-- 8. cm_kaplan_meier_dist
-------------------------------------------------------------------
CREATE TABLE @database_schema.@table_prefixcm_kaplan_meier_dist_new (
  time_day INT NOT NULL,
  target_survival NUMERIC,
  target_survival_lb NUMERIC,
  target_survival_ub NUMERIC,
  comparator_survival NUMERIC,
  comparator_survival_lb NUMERIC,
  comparator_survival_ub NUMERIC,
  target_at_risk INT,
  comparator_at_risk INT,
  target_comparator_id BIGINT NOT NULL,
  outcome_id BIGINT NOT NULL,
  analysis_id INT NOT NULL,
  database_id VARCHAR NOT NULL,
  PRIMARY KEY(time_day,target_comparator_id,outcome_id,analysis_id,database_id)
);
INSERT INTO @database_schema.@table_prefixcm_kaplan_meier_dist_new (
  time_day,
  target_survival,
  target_survival_lb,
  target_survival_ub,
  comparator_survival,
  comparator_survival_lb,
  comparator_survival_ub,
  target_at_risk,
  comparator_at_risk,
  target_comparator_id,
  outcome_id,
  analysis_id,
  database_id)
SELECT time_day,
  target_survival,
  target_survival_lb,
  target_survival_ub,
  comparator_survival,
  comparator_survival_lb,
  comparator_survival_ub,
  target_at_risk,
  comparator_at_risk,
  (CAST(target_id * 2654435769 / 4096 AS BIGINT) & 1048575)*4194304 +
    (CAST(comparator_id * 2654435769 / 1024 AS BIGINT) & 4194303) AS target_comparator_id,
  outcome_id,
  analysis_id,
  database_id
FROM @database_schema.@table_prefixcm_kaplan_meier_dist;
DROP TABLE @database_schema.@table_prefixcm_kaplan_meier_dist;
ALTER TABLE @database_schema.@table_prefixcm_kaplan_meier_dist_new RENAME TO @table_prefixcm_kaplan_meier_dist;
-------------------------------------------------------------------
-- 9. cm_likelihood_profile
-------------------------------------------------------------------
CREATE TABLE @database_schema.@table_prefixcm_likelihood_profile_new (
  log_rr NUMERIC NOT NULL,
  log_likelihood NUMERIC,
  gradient NUMERIC,
  target_comparator_id BIGINT NOT NULL,
  outcome_id BIGINT NOT NULL,
  analysis_id INT NOT NULL,
  database_id VARCHAR NOT NULL,
  PRIMARY KEY(log_rr,target_comparator_id,outcome_id,analysis_id,database_id)
);
INSERT INTO @database_schema.@table_prefixcm_likelihood_profile_new (
  log_rr,
  log_likelihood,
  gradient,
  target_comparator_id,
  outcome_id,
  analysis_id,
  database_id)
SELECT log_rr,
  log_likelihood,
  gradient,
  (CAST(target_id * 2654435769 / 4096 AS BIGINT) & 1048575)*4194304 +
    (CAST(comparator_id * 2654435769 / 1024 AS BIGINT) & 4194303) AS target_comparator_id,
  outcome_id,
  analysis_id,
  database_id
FROM @database_schema.@table_prefixcm_likelihood_profile;
DROP TABLE @database_schema.@table_prefixcm_likelihood_profile;
ALTER TABLE @database_schema.@table_prefixcm_likelihood_profile_new RENAME TO @table_prefixcm_likelihood_profile;
-------------------------------------------------------------------
-- 10. cm_preference_score_dist
-------------------------------------------------------------------
CREATE TABLE @database_schema.@table_prefixcm_preference_score_dist_new (
  analysis_id INT NOT NULL,
  target_comparator_id BIGINT NOT NULL,
  database_id VARCHAR NOT NULL,
  preference_score NUMERIC NOT NULL,
  target_density NUMERIC,
  comparator_density NUMERIC,
  PRIMARY KEY(analysis_id,target_comparator_id,database_id,preference_score)
);
INSERT INTO @database_schema.@table_prefixcm_preference_score_dist_new (
  analysis_id,
  target_comparator_id,
  database_id,
  preference_score,
  target_density,
  comparator_density)
SELECT analysis_id,
  (CAST(target_id * 2654435769 / 4096 AS BIGINT) & 1048575)*4194304 +
    (CAST(comparator_id * 2654435769 / 1024 AS BIGINT) & 4194303) AS target_comparator_id,
  database_id,
  preference_score,
  target_density,
  comparator_density
FROM @database_schema.@table_prefixcm_preference_score_dist;
DROP TABLE @database_schema.@table_prefixcm_preference_score_dist;
ALTER TABLE @database_schema.@table_prefixcm_preference_score_dist_new RENAME TO @table_prefixcm_preference_score_dist;
-------------------------------------------------------------------
-- 11. cm_propensity_model
-------------------------------------------------------------------
CREATE TABLE @database_schema.@table_prefixcm_propensity_model_new (
  target_comparator_id BIGINT NOT NULL,
  analysis_id INT NOT NULL,
  database_id VARCHAR NOT NULL,
  covariate_id BIGINT NOT NULL,
  coefficient NUMERIC,
  PRIMARY KEY(target_comparator_id,analysis_id,database_id,covariate_id)
);
INSERT INTO @database_schema.@table_prefixcm_propensity_model_new (
  target_comparator_id,
  analysis_id,
  database_id,
  covariate_id,
  coefficient)
SELECT (CAST(target_id * 2654435769 / 4096 AS BIGINT) & 1048575)*4194304 +
    (CAST(comparator_id * 2654435769 / 1024 AS BIGINT) & 4194303) AS target_comparator_id,
  analysis_id,
  database_id,
  covariate_id,
  coefficient
FROM @database_schema.@table_prefixcm_propensity_model;
DROP TABLE @database_schema.@table_prefixcm_propensity_model;
ALTER TABLE @database_schema.@table_prefixcm_propensity_model_new RENAME TO @table_prefixcm_propensity_model;
-------------------------------------------------------------------
-- 12. cm_shared_covariate_balance
-------------------------------------------------------------------
CREATE TABLE @database_schema.@table_prefixcm_shared_covariate_balance_new (
  database_id VARCHAR NOT NULL,
  target_comparator_id BIGINT NOT NULL,
  analysis_id INT NOT NULL,
  covariate_id BIGINT NOT NULL,
  mean_before NUMERIC,
  target_mean_before NUMERIC,
  comparator_mean_before NUMERIC,
  std_diff_before NUMERIC,
  std_diff_var_before NUMERIC,
  balanced_before INT,
  mean_after NUMERIC,
  target_mean_after NUMERIC,
  comparator_mean_after NUMERIC,
  std_diff_after NUMERIC,
  std_diff_var_after NUMERIC,
  balanced_after INT,
  target_std_diff NUMERIC,
  comparator_std_diff NUMERIC,
  target_comparator_std_diff NUMERIC,
  PRIMARY KEY(database_id,target_comparator_id,analysis_id,covariate_id)
);
INSERT INTO @database_schema.@table_prefixcm_shared_covariate_balance_new (
  database_id,
  target_comparator_id,
  analysis_id,
  covariate_id,
  mean_before,
  target_mean_before,
  comparator_mean_before,
  std_diff_before,
  mean_after,
  target_mean_after,
  comparator_mean_after,
  std_diff_after,
  target_std_diff,
  comparator_std_diff,
  target_comparator_std_diff)
SELECT database_id,
  (CAST(target_id * 2654435769 / 4096 AS BIGINT) & 1048575)*4194304 +
    (CAST(comparator_id * 2654435769 / 1024 AS BIGINT) & 4194303) AS target_comparator_id,
  analysis_id,
  covariate_id,
  mean_before,
  target_mean_before,
  comparator_mean_before,
  std_diff_before,
  mean_after,
  target_mean_after,
  comparator_mean_after,
  std_diff_after,
  target_std_diff,
  comparator_std_diff,
  target_comparator_std_diff
FROM @database_schema.@table_prefixcm_shared_covariate_balance;
DROP TABLE @database_schema.@table_prefixcm_shared_covariate_balance;
ALTER TABLE @database_schema.@table_prefixcm_shared_covariate_balance_new RENAME TO @table_prefixcm_shared_covariate_balance;


