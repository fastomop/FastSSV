-- Combined PatientLevelPrediction SQL (9 files from output/rendered_pg/PatientLevelPrediction/inst/sql)

-- ---- sql_server/CreateCohorts.sql ----
/************************************************************************
@file CreateCohorts.sql
Copyright 2021 Observational Health Data Sciences and Informatics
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
CREATE TEMP TABLE cohort_person
AS
SELECT
ROW_NUMBER() OVER (ORDER BY subject_id, cohort_start_date) AS row_id,
	subject_id,
	cohort_definition_id,
	cohort_start_date, cohort_end_date,
	(CAST(cohort_start_date AS DATE) - CAST(observation_period_start_date AS DATE)) AS days_from_obs_start,
		(CAST(cohort_end_date AS DATE) - CAST(cohort_start_date AS DATE))
	 AS days_to_cohort_end,
		(CAST(observation_period_end_date AS DATE) - CAST(cohort_start_date AS DATE)) 
	 AS days_to_obs_end,
	EXTRACT(YEAR FROM cohort_start_date)-year_of_birth as age_year,
	gender_concept_id as gender
FROM
( -- raw_cohorts 
	SELECT subject_id,
			    AS cohort_definition_id,
		     cohort_start_date,
		     cohort_end_date
	FROM results.cohort cohort_table
	WHERE cohort_definition_id IN ()
	) raw_cohorts
INNER JOIN cdm.observation_period as op
	ON subject_id = op.person_id
INNER JOIN cdm.person as p
 ON op.person_id = p.person_id
WHERE cohort_start_date <= op.observation_period_end_date
	AND cohort_start_date >= op.observation_period_start_date
;
ANALYZE cohort_person
;

-- ---- sql_server/GetCohorts.sql ----
SELECT cast(row_id as int) row_id,
	subject_id,
	cohort_definition_id AS target_id,
	cohort_start_date,
	days_from_obs_start,
	days_to_cohort_end,
	days_to_obs_end,
	age_year,
	gender
FROM cohort_person cohort
ORDER BY subject_id

-- ---- sql_server/GetOutcomes.sql ----
/************************************************************************
@file GetOutcomes.sql
Copyright 2021 Observational Health Data Sciences and Informatics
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
SELECT DISTINCT cast(row_id as int) row_id,
	outcome.cohort_definition_id AS outcome_id,
	(CAST(outcome.cohort_start_date AS DATE) - CAST(cohort_person.cohort_start_date AS DATE)) AS days_to_event
FROM cohort_person cohort_person
INNER JOIN results.cohort outcome
	ON cohort_person.subject_id = outcome.subject_id
WHERE (CAST(cohort_person.cohort_start_date AS DATE) - CAST(outcome.cohort_start_date AS DATE)) <= days_from_obs_start
	AND (CAST(outcome.cohort_start_date AS DATE) - CAST(cohort_person.cohort_start_date AS DATE)) <= days_to_obs_end
	AND outcome.cohort_definition_id IN ()

-- ---- sql_server/HospitalizationCohorts.sql ----
/***********************************
  File HospitalizationCohorts.sql 
***********************************/
DROP TABLE IF EXISTS results.rehospitalization;
CREATE TABLE results.rehospitalization
 AS
SELECT
visit_occurrence.person_id AS subject_id,
MIN(visit_start_date) AS cohort_start_date,
(MIN(visit_start_date) + @post_time*INTERVAL'1 day') AS cohort_end_date,
1 AS cohort_definition_id
FROM
cdm.visit_occurrence
INNER JOIN cdm.observation_period
ON visit_occurrence.person_id = observation_period.person_id
INNER JOIN cdm.condition_occurrence
ON condition_occurrence.person_id = visit_occurrence.person_id 
WHERE visit_concept_id IN (9201, 9203)
AND (CAST(visit_start_date AS DATE) - CAST(observation_period_start_date AS DATE)) > @pre_time
AND visit_start_date > observation_period_start_date
AND (CAST(observation_period_end_date AS DATE) - CAST(visit_start_date AS DATE)) > @post_time
AND visit_start_date < observation_period_end_date
AND (CAST(visit_start_date AS DATE) - CAST(condition_start_date AS DATE)) > @pre_time
AND condition_start_date <= visit_start_date
AND condition_concept_id IN (
  SELECT descendant_concept_id 
  FROM cdm.concept_ancestor 
  WHERE ancestor_concept_id = 201826) /* Type 2 DM */
  GROUP BY visit_occurrence.person_id;
INSERT INTO results.rehospitalization
SELECT visit_occurrence.person_id AS subject_id,
visit_start_date AS cohort_start_date,
visit_end_date AS cohort_end_date,
2 AS cohort_definition_id
FROM results.rehospitalization
INNER JOIN cdm.visit_occurrence
ON visit_occurrence.person_id = rehospitalization.subject_id
WHERE visit_concept_id IN (9201, 9203)
AND visit_start_date > cohort_start_date
AND visit_start_date <= cohort_end_date
AND cohort_definition_id = 1;

-- ---- sql_server/PlpResultTables.sql ----
-- this links the PLP cohort_definition_id to the COHORT_DEFINITION
CREATE TABLE results.cohorts ( 
    cohort_id int GENERATED ALWAYS AS IDENTITY NOT NULL PRIMARY KEY, -- 
    cohort_definition_id int NOT NULL, -- the atlas id check type
    cohort_name TEXT NOT NULL
);
-- NEW - needs to match cohort generator COHORT_DEFINITION
CREATE TABLE results.COHORT_DEFINITION (
    cohort_definition_id int, -- check type
    cohort_name TEXT NOT NULL,
    description TEXT,
    json TEXT,
    sql_command TEXT
);
-- link the database_id in the results with the database_meta_data_id
CREATE TABLE results.database_details ( -- DATABASE_META_DATA
    database_id int GENERATED ALWAYS AS IDENTITY NOT NULL PRIMARY KEY,
    database_meta_data_id TEXT -- databaseId strategus 
);
-- NEW - needs to match stragegus DATABASE_META_DATA
CREATE TABLE results.DATABASE_META_DATA (
    database_id TEXT PRIMARY KEY,
    cdm_source_name TEXT NOT NULL,
    cdm_source_abbreviation TEXT NOT NULL,
    CDM_HOLDER TEXT, 
    SOURCE_DESCRIPTION TEXT,
    SOURCE_DOCUMENTATION_REFERENCE TEXT,
    CDM_ETL_REFERENCE TEXT, 
    SOURCE_RELEASE_DATE TEXT, -- not date due to sqlite and consistency
    CDM_RELEASE_DATE TEXT, -- not date due to sqlite and consistency
    CDM_VERSION TEXT,
    VOCABULARY_VERSION TEXT,
    MAX_OBS_PERIOD_END_DATE TEXT -- not date due to sqlite and consistency
);
CREATE TABLE results.tars (
    tar_id int GENERATED ALWAYS AS IDENTITY NOT NULL PRIMARY KEY,
    tar_start_day int NOT NULL,
	  tar_start_anchor char(20) NOT NULL,
    tar_end_day int NOT NULL,
	  tar_end_anchor char(20) NOT NULL
);
CREATE TABLE results.population_settings(
    population_setting_id int GENERATED ALWAYS AS IDENTITY NOT NULL PRIMARY KEY,
    population_settings_json TEXT NOT NULL
);
CREATE TABLE results.covariate_settings(
    covariate_setting_id int GENERATED ALWAYS AS IDENTITY NOT NULL PRIMARY KEY,
    covariate_settings_json TEXT NOT NULL
);
CREATE TABLE results.model_settings(
    model_setting_id int GENERATED ALWAYS AS IDENTITY NOT NULL PRIMARY KEY,
    model_type VARCHAR(50),
    model_settings_json TEXT
);
CREATE TABLE results.split_settings( -- was training_settings
    split_setting_id int GENERATED ALWAYS AS IDENTITY NOT NULL PRIMARY KEY,
    split_settings_json TEXT
);
CREATE TABLE results.plp_data_settings( -- new
    plp_data_setting_id int GENERATED ALWAYS AS IDENTITY NOT NULL PRIMARY KEY,
    plp_data_settings_json TEXT
);
CREATE TABLE results.feature_engineering_settings( -- new
    feature_engineering_setting_id int GENERATED ALWAYS AS IDENTITY NOT NULL PRIMARY KEY,
    feature_engineering_settings_json TEXT
);
CREATE TABLE results.tidy_covariates_settings( -- new
    tidy_covariates_setting_id int GENERATED ALWAYS AS IDENTITY NOT NULL PRIMARY KEY,
    tidy_covariates_settings_json TEXT
);
CREATE TABLE results.sample_settings( -- new
    sample_setting_id int GENERATED ALWAYS AS IDENTITY NOT NULL PRIMARY KEY,
    sample_settings_json TEXT
);
CREATE TABLE  results.model_designs (
    model_design_id int GENERATED ALWAYS AS IDENTITY NOT NULL PRIMARY KEY,
    --model_name CHAR(50) NOT NULL,
    target_id int NOT NULL,
    outcome_id int NOT NULL,
    tar_id int NOT NULL,
    plp_data_setting_id int NOT NULL, -- new
	  population_setting_id int NOT NULL,
	  model_setting_id int NOT NULL,
	  covariate_setting_id int NOT NULL,
	  sample_setting_id int NOT NULL, -- new
	  split_setting_id int NOT NULL, -- new
	  feature_engineering_setting_id int NOT NULL, -- new
	  tidy_covariates_setting_id int NOT NULL, -- new
    FOREIGN KEY (target_id) REFERENCES results.cohorts(cohort_id),
    FOREIGN KEY (outcome_id) REFERENCES results.cohorts(cohort_id),
    FOREIGN KEY (tar_id) REFERENCES results.tars(tar_id),
	  FOREIGN KEY (population_setting_id) REFERENCES results.population_settings(population_setting_id),
    FOREIGN KEY (model_setting_id) REFERENCES results.model_settings(model_setting_id),
	  FOREIGN KEY (covariate_setting_id) REFERENCES results.covariate_settings(covariate_setting_id),
	  FOREIGN KEY (sample_setting_id) REFERENCES results.sample_settings(sample_setting_id),  -- new
	  FOREIGN KEY (split_setting_id) REFERENCES results.split_settings(split_setting_id),  -- new
	  FOREIGN KEY (plp_data_setting_id) REFERENCES results.plp_data_settings(plp_data_setting_id), -- new
	  FOREIGN KEY (feature_engineering_setting_id) REFERENCES results.feature_engineering_settings(feature_engineering_setting_id), -- new
	  FOREIGN KEY (tidy_covariates_setting_id) REFERENCES results.tidy_covariates_settings(tidy_covariates_setting_id) -- new
);
-- diagnostics holder
CREATE TABLE  results.diagnostics(
   diagnostic_id int GENERATED ALWAYS AS IDENTITY NOT NULL PRIMARY KEY,
   model_design_id int,
   database_id int NOT NULL,
   execution_date_time VARCHAR(100),
   FOREIGN KEY (model_design_id) REFERENCES results.model_designs(model_design_id),
   FOREIGN KEY (database_id) REFERENCES results.database_details(database_id)
);
CREATE TABLE  results.diagnostic_summary(
   diagnostic_id int NOT NULL,
   probast_id varchar(50),
   result_value varchar(50),
   FOREIGN KEY (diagnostic_id) REFERENCES results.diagnostics(diagnostic_id)
);
CREATE TABLE  results.diagnostic_predictors( -- call this kmplot
   diagnostic_id int NOT NULL,
   days_to_event int,
   outcome_at_time int,
   observed_at_start_of_day bigint,
   probast_id varchar(50),
   input_type varchar(50),
   FOREIGN KEY (diagnostic_id) REFERENCES results.diagnostics(diagnostic_id)
);
CREATE TABLE  results.diagnostic_participants(
   diagnostic_id int NOT NULL,
   design varchar(50),
   metric varchar(50),
   value NUMERIC,
   probast_id varchar(50),
   FOREIGN KEY (diagnostic_id) REFERENCES results.diagnostics(diagnostic_id)
);
CREATE TABLE  results.diagnostic_outcomes(
   diagnostic_id int NOT NULL,
   xvalue int,
   outcome_percent NUMERIC,
   aggregation varchar(50),
   probast_id varchar(50),
   input_type varchar(50),
   FOREIGN KEY (diagnostic_id) REFERENCES results.diagnostics(diagnostic_id)
);
CREATE TABLE  results.diagnostic_designs(
   diagnostic_id int NOT NULL,
   probast_id varchar(50),
   value varchar(50),
   FOREIGN KEY (diagnostic_id) REFERENCES results.diagnostics(diagnostic_id)
);
-- end diagnostics
-- results
CREATE TABLE  results.models(
    model_id int GENERATED ALWAYS AS IDENTITY NOT NULL PRIMARY KEY,
    analysis_id varchar(50),
    model_design_id int,
    database_id int NOT NULL,
    model_type VARCHAR(50),
    plp_model_file text NOT NULL, -- reference to saved model location
	  train_details TEXT, -- new this contains all the trainDetails
	  preprocessing TEXT, -- new this contains the preprocessing required
	  execution_date_time VARCHAR(100),
	  training_time VARCHAR(100), -- previously new
	  intercept NUMERIC,
	  FOREIGN KEY (model_design_id) REFERENCES results.model_designs(model_design_id),
    FOREIGN KEY (database_id) REFERENCES results.database_details(database_id)
);
-- make this relcaibration specific?
CREATE TABLE  results.recalibrations (
    recalibration_id int GENERATED ALWAYS AS IDENTITY NOT NULL PRIMARY KEY,
	  original_model_id int NOT NULL,
	  recalibrated_model_id int NOT NULL,
	  recalibration_type varchar(15),
	  recalibration_json TEXT,
	  FOREIGN KEY (original_model_id) REFERENCES results.models(model_id),
	  FOREIGN KEY (recalibrated_model_id) REFERENCES results.models(model_id)
);
CREATE TABLE  results.performances (
    performance_id int GENERATED ALWAYS AS IDENTITY NOT NULL PRIMARY KEY,
    model_design_id int NOT NULL,
    development_database_id int NOT NULL,
    validation_database_id int NOT NULL,
    target_id int NOT NULL,
    outcome_id int NOT NULL,
    tar_id int NOT NULL,
    plp_data_setting_id int NOT NULL, -- added
	  population_setting_id int NOT NULL,
	  model_development int NOT NULL, -- added
    execution_date_time VARCHAR(100),
    plp_version char(10),
    FOREIGN KEY (model_design_id) REFERENCES results.model_designs(model_design_id),
    FOREIGN KEY (development_database_id) REFERENCES results.database_details(database_id),
    FOREIGN KEY (validation_database_id) REFERENCES results.database_details(database_id),
    FOREIGN KEY (target_id) REFERENCES results.cohorts(cohort_id),
    FOREIGN KEY (outcome_id) REFERENCES results.cohorts(cohort_id),
    FOREIGN KEY (tar_id) REFERENCES results.tars(tar_id),
    FOREIGN KEY (plp_data_setting_id) REFERENCES results.plp_data_settings(plp_data_setting_id), -- new
	  FOREIGN KEY (population_setting_id) REFERENCES results.population_settings(population_setting_id)
);
-- new
CREATE TABLE results.attrition (
	  performance_id int NOT NULL,
	  outcome_id int,
	  description varchar(1000),
	  target_count int, -- is this still target?
	  unique_people int,
	  outcomes int,
    FOREIGN KEY (performance_id) REFERENCES results.performances(performance_id)
);
CREATE TABLE results.prediction_distribution (
    --distribution_id int GENERATED ALWAYS AS IDENTITY NOT NULL PRIMARY KEY,
	  performance_id int NOT NULL,
    evaluation char(10),
    class_label int,
    person_count int,
    average_predicted_probability NUMERIC,
    st_dev_predicted_probability NUMERIC,
    min_predicted_probability NUMERIC,
    p_05_predicted_probability NUMERIC,
    p_25_predicted_probability NUMERIC,
    median_predicted_probability NUMERIC,
    p_75_predicted_probability NUMERIC,
    p_95_predicted_probability NUMERIC,
    max_predicted_probability NUMERIC,
    FOREIGN KEY (performance_id) REFERENCES results.performances(performance_id)
);
CREATE TABLE results.covariate_summary(
    --cov_sum_id int GENERATED ALWAYS AS IDENTITY NOT NULL PRIMARY KEY,
	performance_id int NOT NULL,
    covariate_id bigint NOT NULL,
	covariate_name VARCHAR(1000) NOT NULL,
    concept_id int NOT NULL,
    covariate_value NUMERIC NOT NULL,
    covariate_count int NOT NULL,
	covariate_mean NUMERIC NOT NULL,
	covariate_st_dev NUMERIC NOT NULL,
	with_no_outcome_covariate_count int NOT NULL,
    with_no_outcome_covariate_mean NUMERIC NOT NULL,
	with_no_outcome_covariate_st_dev NUMERIC NOT NULL,
    with_outcome_covariate_count int NOT NULL,
    with_outcome_covariate_mean NUMERIC NOT NULL,
	with_outcome_covariate_st_dev NUMERIC NOT NULL,
    standardized_mean_diff NUMERIC NOT NULL,
    FOREIGN KEY (performance_id) REFERENCES results.performances(performance_id)
);
CREATE TABLE results.threshold_summary(
    --threshold_summary_id int GENERATED ALWAYS AS IDENTITY NOT NULL PRIMARY KEY,
    performance_id int NOT NULL,
    evaluation char(10),
    prediction_threshold NUMERIC,
    preference_threshold NUMERIC,
    positive_count int,
    negative_count int,
    true_count int,
    false_count int,
    true_positive_count int,
    true_negative_count int,
    false_positive_count int,
    false_negative_count int,
    f_1_score NUMERIC,
    accuracy NUMERIC,
    sensitivity NUMERIC,
    false_negative_rate NUMERIC,
    false_positive_rate NUMERIC,
    specificity NUMERIC,
    positive_predictive_value NUMERIC,
    false_discovery_rate NUMERIC,
    negative_predictive_value NUMERIC,
    false_omission_rate NUMERIC,
    positive_likelihood_ratio NUMERIC,
    negative_likelihood_ratio NUMERIC,
    diagnostic_odds_ratio NUMERIC,
    FOREIGN KEY (performance_id) REFERENCES results.performances(performance_id)
);
CREATE TABLE results.calibration_summary(
    --calibration_summary_id int GENERATED ALWAYS AS IDENTITY NOT NULL PRIMARY KEY,
    performance_id int NOT NULL,
    evaluation char(10),
    prediction_threshold NUMERIC,
    person_count_at_risk int,
    person_count_with_outcome int,
    average_predicted_probability NUMERIC,
    st_dev_predicted_probability NUMERIC,
    min_predicted_probability NUMERIC,
    p_25_predicted_probability NUMERIC,
    median_predicted_probability NUMERIC,
    p_75_predicted_probability NUMERIC,
    max_predicted_probability NUMERIC,
    observed_incidence NUMERIC,
    FOREIGN KEY (performance_id) REFERENCES results.performances(performance_id)
);
CREATE TABLE results.evaluation_statistics (
    --evaluation_stat_id int GENERATED ALWAYS AS IDENTITY NOT NULL PRIMARY KEY,
	performance_id int NOT NULL,
	evaluation char(10),
  metric varchar(50),
	value NUMERIC,
    FOREIGN KEY (performance_id) REFERENCES results.performances(performance_id)
);
CREATE TABLE results.demographic_summary(
    --demographic_summary_id int GENERATED ALWAYS AS IDENTITY NOT NULL PRIMARY KEY,
    performance_id int NOT NULL,
    evaluation char(10),
    age_group char(20),
    gen_group char(20),
    person_count_at_risk int,
    person_count_with_outcome int,
    average_predicted_probability NUMERIC,
    st_dev_predicted_probability NUMERIC,
    min_predicted_probability NUMERIC,
    p_25_predicted_probability NUMERIC,
    p_50_predicted_probability NUMERIC,
    p_75_predicted_probability NUMERIC,
    max_predicted_probability NUMERIC,
    FOREIGN KEY (performance_id) REFERENCES results.performances(performance_id)
);

-- ---- sql_server/RemoveCohortTempTables.sql ----
TRUNCATE TABLE cohort_person;
DROP TABLE cohort_person;

-- ---- sql_server/UpdateVersionNumber.sql ----
DELETE FROM results.package_version;
INSERT INTO results.package_version (version_number) VALUES ('6.0.10');

-- ---- sql_server/migrations/Migration_1-store_version.sql ----
-- Database migrations for verion 6.0.10
-- This migration updates the schema:
 -- 1. to store the patient level prediction version
 -- 2. Add a migrations table for supporting database migrations
-- Create table indicating version number of ddl
DROP TABLE IF EXISTS results.package_version;
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE results.package_version (
    version_number VARCHAR(50) PRIMARY KEY
);

-- ---- sql_server/migrations/Migration_2-add_hyperparameter_settings.sql ----
-- Database migration to persist hyperparameter settings as model design settings
IF OBJECT_ID('results.hyperparameter_settings', 'U') IS NULL
BEGIN
  CREATE TABLE results.hyperparameter_settings (
      hyperparameter_setting_id int IDENTITY(1,1) NOT NULL PRIMARY KEY,
      hyperparameter_settings_json TEXT NOT NULL
  );
END;
IF NOT EXISTS (
  SELECT 1
  FROM results.hyperparameter_settings
)
BEGIN
  INSERT INTO results.hyperparameter_settings (hyperparameter_settings_json)
  VALUES ('{}');
END;
IF COL_LENGTH('results.model_designs', 'hyperparameter_setting_id') IS NULL
BEGIN
  ALTER TABLE results.model_designs
   ADD COLUMN hyperparameter_setting_id int;
END;
UPDATE md
SET md.hyperparameter_setting_id = hp.hyperparameter_setting_id
FROM results.model_designs md
CROSS JOIN (
  SELECT MIN(hyperparameter_setting_id) AS hyperparameter_setting_id
  FROM results.hyperparameter_settings
) hp
WHERE md.hyperparameter_setting_id IS NULL;
