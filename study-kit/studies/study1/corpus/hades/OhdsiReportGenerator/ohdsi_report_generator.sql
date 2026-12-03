-- Combined OhdsiReportGenerator SQL (96 files from rendered_pg/OhdsiReportGenerator/inst/sql)

-- ---- sql_server/characterization/getBinaryCaseSeriesV0.sql ----
SELECT 
  d.CDM_SOURCE_ABBREVIATION as database_name,
  d.database_id,
  target.cohort_name as target_name,
  cov.TARGET_COHORT_ID,
  s.min_prior_observation, 
  99999 AS limit_to_first_in_n_days,
  NULL AS nesting_cohort_id,
  NULL AS  nesting_name,
  NULL AS min_age,	
  NULL AS max_age,
  NULL AS study_start,	
  NULL AS study_end,	
  NULL AS gender_concept_ids,
  outcome.cohort_name as outcome_name,
  cov.Outcome_COHORT_ID,
  s.outcome_washout_days,
  s.risk_window_start,
  s.start_anchor,
  s.risk_window_end,
  s.end_anchor,
  max(case 
  when cov.cohort_type = 'CasesBefore' then cov.sum_value
  else 0 
  end) as sum_value_before,
  max(case 
  when cov.cohort_type = 'CasesBefore' then cov.average_value
  else 0 
  end) as average_value_before,
  max(case 
  when cov.cohort_type = 'CasesBetween' then cov.sum_value
  else 0 
  end) as sum_value_during,
  max(case 
  when cov.cohort_type = 'CasesBetween' then cov.average_value
  else 0 
  end) as average_value_during,
    max(case 
  when cov.cohort_type = 'CasesAfter' then cov.sum_value
  else 0 
  end) as sum_value_after,
  max(case 
  when cov.cohort_type = 'CasesAfter' then cov.average_value
  else 0 
  end) as average_value_after,
  cr.covariate_name, 
  cr.covariate_id, 
  s.case_post_outcome_duration, 
  s.case_pre_target_duration
          from
          results.covariates cov
          inner join  results.covariate_ref cr
          on cov.setting_id = cr.setting_id and 
          cov.database_id = cr.database_id and 
          cov.covariate_id = cr.covariate_id
          inner join results.settings s
          on cov.setting_id = s.setting_id
          and cov.database_id = s.database_id
            inner join
  results.database_meta_data d
  on 
  cov.database_id = d.database_id
    inner join 
  results.cohort_definition target
  on 
  target.cohort_definition_id = cov.target_cohort_ID
  inner join 
  results.cohort_definition outcome
  on 
  outcome.cohort_definition_id = cov.outcome_cohort_ID
          where cov.target_cohort_id = 1
          and cov.outcome_cohort_id = @outcome_id
          and cov.cohort_type in ('CasesBetween','CasesAfter','CasesBefore')
          and cr.analysis_id in (109, 110, 217, 218, 305, 417, 418, 505, 605, 713, 805, 926, 927)
  GROUP BY
   d.CDM_SOURCE_ABBREVIATION, d.database_id,
 target.cohort_name, cov.TARGET_COHORT_ID,
outcome.cohort_name, cov.Outcome_COHORT_ID,
  cr.covariate_name, 
  cr.covariate_id, 
  s.min_prior_observation, 
  s.outcome_washout_days,
  s.case_post_outcome_duration, 
  s.case_pre_target_duration,
  s.risk_window_start,
  s.start_anchor,
  s.risk_window_end,
  s.end_anchor
;

-- ---- sql_server/characterization/getBinaryCaseSeriesV3_0_0.sql ----
SELECT 
  d.CDM_SOURCE_ABBREVIATION AS database_name,
  d.database_id,
  cov.characterization_case_id,
  target.cohort_name AS target_name,
  ts.target_id AS target_cohort_id,
  ts.min_prior_observation, 
  ts.limit_to_first_in_n_days,
  NULL AS nesting_cohort_id,
  NULL AS  nesting_name,
  NULL AS min_age,	
  NULL AS max_age,
  NULL AS study_start,	
  NULL AS study_end,	
  NULL AS gender_concept_ids,
  outcome.cohort_name AS outcome_name,
  s.outcome_id AS outcome_cohort_id,
  s.outcome_washout_days,
  s.risk_window_start,
  s.start_anchor,
  s.risk_window_end,
  s.end_anchor,
  cr.covariate_name, 
  cr.covariate_id, 
  cov.before_sum_value AS sum_value_before, 
  cov.before_average_value AS average_value_before,
  cov.during_sum_value AS sum_value_during, 
  cov.during_average_value AS average_value_during,
  cov.after_sum_value AS sum_value_after, 
  cov.after_average_value AS average_value_after,
  cs.case_post_outcome_duration, 
  cs.case_pre_target_duration
FROM results.case_series_covariates cov
INNER JOIN results.covariate_ref cr
ON cov.setting_id = cr.setting_id
AND cov.database_id = cr.database_id 
AND cov.covariate_id = cr.covariate_id
INNER JOIN results.case_series_settings cs
ON cs.setting_id = cov.setting_id
INNER JOIN results.case_settings s
ON cov.characterization_case_id = s.characterization_case_id
AND cov.setting_id = s.setting_id
AND cov.database_id = s.database_id
INNER JOIN results.target_settings ts
ON ts.characterization_target_id = s.characterization_target_id
AND ts.setting_id = s.setting_id
AND ts.database_id = s.database_id
INNER JOIN results.database_meta_data d
ON cov.database_id = d.database_id
INNER JOIN results.cohort_definition target
ON target.cohort_definition_id = ts.target_id
INNER JOIN results.cohort_definition outcome
ON outcome.cohort_definition_id = s.outcome_id
WHERE 1=1
;

-- ---- sql_server/characterization/getBinaryCaseSeriesV4_0_0.sql ----
SELECT 
  d.CDM_SOURCE_ABBREVIATION AS database_name,
  d.database_id,
  cov.characterization_case_id,
  target.cohort_name AS target_name,
  ts.target_id AS target_cohort_id,
  ts.min_prior_observation, 
  ts.limit_to_first_in_n_days,
  ts.nesting_cohort_id,
  nesting.cohort_name AS  nesting_name,
  ts.min_age,	
  ts.max_age,
  ts.study_start,	
  ts.study_end,	
  ts.gender_concept_ids,
  outcome.cohort_name AS outcome_name,
  s.outcome_id AS outcome_cohort_id,
  s.outcome_washout_days,
  s.risk_window_start,
  s.start_anchor,
  s.risk_window_end,
  s.end_anchor,
  cr.covariate_name, 
  cr.covariate_id, 
  cov.before_sum_value AS sum_value_before, 
  cov.before_average_value AS average_value_before,
  cov.during_sum_value AS sum_value_during, 
  cov.during_average_value AS average_value_during,
  cov.after_sum_value AS sum_value_after, 
  cov.after_average_value AS average_value_after,
  cs.case_post_outcome_duration, 
  cs.case_pre_target_duration
FROM results.case_series_covariates cov
INNER JOIN results.covariate_ref cr
ON cov.setting_id = cr.setting_id
AND cov.database_id = cr.database_id 
AND cov.covariate_id = cr.covariate_id
INNER JOIN results.case_series_settings cs
ON cs.setting_id = cov.setting_id
INNER JOIN results.case_settings s
ON cov.characterization_case_id = s.characterization_case_id
AND cov.setting_id = s.setting_id
AND cov.database_id = s.database_id
INNER JOIN results.target_settings ts
ON ts.characterization_target_id = s.characterization_target_id
AND ts.setting_id = s.setting_id
AND ts.database_id = s.database_id
INNER JOIN results.database_meta_data d
ON cov.database_id = d.database_id
INNER JOIN results.cohort_definition target
ON target.cohort_definition_id = ts.target_id
INNER JOIN results.cohort_definition outcome
ON outcome.cohort_definition_id = s.outcome_id
LEFT JOIN results.cohort_definition nesting
ON nesting.cohort_definition_id = ts.nesting_cohort_id
WHERE 1 = 1
;

-- ---- sql_server/characterization/getBinaryRiskFactorsV0.sql ----
SELECT 
  database_name,
  database_id,
  target_name,
  target_cohort_id,
  min_prior_observation,
  limit_to_first_in_n_days,
  nesting_cohort_id,
  nesting_name,
  min_age,	
  max_age,
  study_start,	
  study_end,	
  gender_concept_ids,
  outcome.cohort_name AS outcome_name,
  temp.outcome_cohort_id as outcome_cohort_id,
  outcome_washout_days,
  risk_window_start,
  start_anchor,
  risk_window_end,
  end_anchor,
  covariate_id,	
  covariate_name,
  non_case_count,
  case_count,
  non_case_average,	
  case_average,
CASE WHEN ((case_average*(1.0-case_average)) + (non_case_average*(1.0-non_case_average))) > 0 THEN
(case_average - non_case_average)/SQRT(
((case_average*(1.0-case_average)) + (non_case_average*(1.0-non_case_average)))/2.0
) ELSE 0 END AS smd,
ABS(
CASE WHEN ((case_average*(1.0-case_average)) + (non_case_average*(1.0-non_case_average))) > 0 THEN
(case_average - non_case_average)/SQRT(
((case_average*(1.0-case_average)) + (non_case_average*(1.0-non_case_average)))/2.0
) ELSE 0 END
) AS abs_smd
FROM (
SELECT 
  d.cdm_source_abbreviation AS database_name,
  cov.database_id,
  target.cohort_name AS target_name,
  cov.target_cohort_id AS target_cohort_id,
  s.min_prior_observation,
  99999 AS limit_to_first_in_n_days,
  NULL AS nesting_cohort_id,
  NULL AS nesting_name,
  0 AS min_age,	
  999 AS max_age,
  NULL AS study_start,	
  NULL AS study_end,	
  NULL AS gender_concept_ids,
  MAX(cov.outcome_cohort_id) as outcome_cohort_id,
  MAX(s.outcome_washout_days) as outcome_washout_days,
  MAX(s.risk_window_start) as risk_window_start,
  MAX(s.start_anchor) as start_anchor,
  MAX(s.risk_window_end) as risk_window_end,
  MAX(s.end_anchor) as end_anchor,
  cov.covariate_id,	
  cr.covariate_name,
  --  could subtract 'Exclude'?
  MAX(CASE WHEN cohort_type = 'Target' THEN cov.sum_value ELSE 0 END) AS non_case_count,
  MAX(CASE WHEN cohort_type = 'Cases' THEN cov.sum_value ELSE 0 END) AS case_count,
  MAX(CASE WHEN cohort_type = 'Target' THEN cov.average_value ELSE 0 END) AS non_case_average,	
  MAX(CASE WHEN cohort_type = 'Cases' THEN cov.average_value ELSE 0 END) AS case_average
FROM results.covariates cov
INNER JOIN results.covariate_ref cr
ON cov.database_id = cr.database_id
AND cov.setting_id = cr.setting_id
AND cov.covariate_id = cr.covariate_id
INNER JOIN results.settings s
ON cov.setting_id = s.setting_id
AND cov.database_id = s.database_id
INNER JOIN results.database_meta_data d
ON cov.database_id = d.database_id
INNER JOIN results.cohort_definition target
ON target.cohort_definition_id = cov.target_cohort_id
-- add wheres here
WHERE 
cov.cohort_type in ('Target', 'Cases')
GROUP BY 
  d.cdm_source_abbreviation,
  cov.database_id,
  target.cohort_name,
  cov.target_cohort_id,
  s.min_prior_observation,
  --s.outcome_washout_days,
  --s.risk_window_start,
  --s.start_anchor,
  --s.risk_window_end,
  --s.end_anchor,
  cov.covariate_id,	
  cr.covariate_name
) temp
LEFT JOIN results.cohort_definition outcome
ON outcome.cohort_definition_id = outcome_cohort_id
;

-- ---- sql_server/characterization/getBinaryRiskFactorsV3_0_0.sql ----
SELECT 
  d.cdm_source_abbreviation AS database_name,
  cov.database_id,
  target.cohort_name AS target_name,
  ts.target_id AS target_cohort_id,
  ts.min_prior_observation,
  ts.limit_to_first_in_n_days,
  NULL AS nesting_cohort_id,
  NULL AS  nesting_name,
  NULL AS min_age,	
  NULL AS max_age,
  NULL AS study_start,	
  NULL AS study_end,	
  NULL AS gender_concept_ids,
  outcome.cohort_name AS outcome_name,
  cs.outcome_id as outcome_cohort_id,
  cs.outcome_washout_days,
  cs.risk_window_start,
  cs.start_anchor,
  cs.risk_window_end,
  cs.end_anchor,
  cov.covariate_id,	
  cr.covariate_name,
  cov.non_case_sum_value AS non_case_count,	
  cov.case_sum_value AS case_count,	
  cov.non_case_average_value AS non_case_average,	
  cov.case_average_value AS case_average,	
  cov.standardized_mean_difference AS smd,
  ABS(cov.standardized_mean_difference) AS abs_smd
FROM results.risk_factor_covariates cov
INNER JOIN results.covariate_ref cr
ON cov.database_id = cr.database_id
AND cov.setting_id = cr.setting_id
AND cov.covariate_id = cr.covariate_id
INNER JOIN results.case_settings cs
ON cov.characterization_case_id = cs.characterization_case_id
AND cov.setting_id = cs.setting_id
AND cov.database_id = cs.database_id
INNER JOIN results.target_settings ts
ON ts.characterization_target_id = cs.characterization_target_id
AND ts.setting_id = cs.setting_id
AND ts.database_id = cs.database_id
INNER JOIN results.database_meta_data d
ON cov.database_id = d.database_id
INNER JOIN results.cohort_definition target
ON target.cohort_definition_id = ts.target_id
INNER JOIN results.cohort_definition outcome
ON outcome.cohort_definition_id = cs.outcome_id
-- add wheres here
WHERE 1=1
;

-- ---- sql_server/characterization/getBinaryRiskFactorsV4_0_0.sql ----
SELECT 
  d.cdm_source_abbreviation AS database_name,
  cov.database_id,
  target.cohort_name AS target_name,
  ts.target_id AS target_cohort_id,
  ts.min_prior_observation,
  ts.limit_to_first_in_n_days,
  ts.nesting_cohort_id,
  nesting.cohort_name AS nesting_name,
  ts.min_age,	
  ts.max_age,
  ts.study_start,	
  ts.study_end,	
  ts.gender_concept_ids,
  outcome.cohort_name AS outcome_name,
  cs.outcome_id as outcome_cohort_id,
  cs.outcome_washout_days,
  cs.risk_window_start,
  cs.start_anchor,
  cs.risk_window_end,
  cs.end_anchor,
  cov.covariate_id,	
  cr.covariate_name,
  cov.non_case_sum_value AS non_case_count,	
  cov.case_sum_value AS case_count,	
  cov.non_case_average_value AS non_case_average,	
  cov.case_average_value AS case_average,	
  cov.standardized_mean_difference AS smd,
  ABS(cov.standardized_mean_difference) AS abs_smd
FROM results.risk_factor_covariates cov
INNER JOIN results.covariate_ref cr
ON cov.database_id = cr.database_id
AND cov.setting_id = cr.setting_id
AND cov.covariate_id = cr.covariate_id
INNER JOIN results.case_settings cs
ON cov.characterization_case_id = cs.characterization_case_id
AND cov.setting_id = cs.setting_id
AND cov.database_id = cs.database_id
INNER JOIN results.target_settings ts
ON ts.characterization_target_id = cs.characterization_target_id
AND ts.setting_id = cs.setting_id
AND ts.database_id = cs.database_id
INNER JOIN results.database_meta_data d
ON cov.database_id = d.database_id
INNER JOIN results.cohort_definition target
ON target.cohort_definition_id = ts.target_id
INNER JOIN results.cohort_definition outcome
ON outcome.cohort_definition_id = cs.outcome_id
LEFT JOIN results.cohort_definition nesting
ON nesting.cohort_definition_id = ts.nesting_cohort_id
-- add wheres here
WHERE 1=1
;

-- ---- sql_server/characterization/getBinaryTargetBaselineV0.sql ----
SELECT
0 as setting_id,
c.database_id,
c.target_cohort_id as characterization_target_id,
c.target_cohort_id,
s.min_prior_observation,
99999 as limit_to_first_in_n_days,
  NULL AS nesting_cohort_id,
  NULL AS  nesting_name,
  NULL AS min_age,	
  NULL AS max_age,
  NULL AS study_start,	
  NULL AS study_end,	
  NULL AS gender_concept_ids,
c.covariate_id,
coi.covariate_name,
coi.analysis_id,
--coi.analysis_name,
c.sum_value,
c.average_value
from 
results.COVARIATES c
 inner join 
results.COVARIATE_REF coi
on 
c.database_id = coi.database_id and
c.setting_id = coi.setting_id and
c.covariate_id = coi.covariate_id
inner join results.settings s
on s.setting_id = c.setting_id
and s.database_id = c.database_id
  WHERE
  c.COHORT_TYPE = 'Target'
;

-- ---- sql_server/characterization/getBinaryTargetBaselineV3_0_0.sql ----
SELECT
c.setting_id,
c.database_id,
ts.characterization_target_id,
ts.target_id as target_cohort_id,
ts.min_prior_observation,
ts.limit_to_first_in_n_days,
NULL as nesting_cohort_id,
NULL as nesting_name,
NULL as min_age,
NULL as max_age,
NULL as study_start,
NULL as study_end,
NULL as gender_concept_ids,
c.covariate_id,
coi.covariate_name,
coi.analysis_id,
--coi.analysis_name,
c.sum_value,
c.average_value
FROM results.target_covariates c
INNER JOIN results.covariate_ref coi
ON c.database_id = coi.database_id
AND c.setting_id = coi.setting_id
AND c.covariate_id = coi.covariate_id
INNER JOIN results.target_settings ts
ON ts.setting_id = c.setting_id
AND ts.database_id = c.database_id
AND ts.characterization_target_id = c.characterization_target_id
WHERE 1 = 1
;

-- ---- sql_server/characterization/getBinaryTargetBaselineV4_0_0.sql ----
SELECT
c.setting_id,
c.database_id,
ts.characterization_target_id,
ts.target_id as target_cohort_id,
ts.min_prior_observation,
ts.limit_to_first_in_n_days,
ts.nesting_cohort_id,
ts.min_age,
ts.max_age,
ts.study_start,
ts.study_end,
ts.gender_concept_ids,
c.covariate_id,
coi.covariate_name,
coi.analysis_id,
--coi.analysis_name,
c.sum_value,
c.average_value
FROM results.target_covariates c
INNER JOIN results.covariate_ref coi
ON c.database_id = coi.database_id
AND c.setting_id = coi.setting_id
AND c.covariate_id = coi.covariate_id
INNER JOIN results.target_settings ts
ON ts.setting_id = c.setting_id
AND ts.database_id = c.database_id
AND ts.characterization_target_id = c.characterization_target_id
WHERE 1 = 1
;

-- ---- sql_server/characterization/getCaseCountsV0.sql ----
select 
  d.cdm_source_abbreviation as database_name,
  d.database_id,
  target_cohorts.cohort_name as target_name,
  cc.target_cohort_ID as target_id,
  cc.min_prior_observation,
  99999 as limit_to_first_in_n_days,
  NULL as nesting_cohort_id,
  NULL as nesting_name,
  NULL as min_age,
  NULL as max_age,	
  NULL as study_start,
  NULL as study_end,
  NULL as gender_concept_ids,
  outcome_cohorts.cohort_name as outcome_name,
  cc.outcome_cohort_ID as outcome_id,
  cc.outcome_washout_days,
  cc.row_count,
  cc.person_count,
  cc.risk_window_start,
  cc.risk_window_end,
  cc.start_anchor,
  cc.end_anchor
  from 
  results.cohort_counts cc
  inner join
  results.database_meta_data d
  on cc.database_id = d.database_id
  inner join 
  results.cohort_definition target_cohorts
  on target_cohorts.cohort_definition_id = cc.target_cohort_ID
  inner join 
  results.cohort_definition outcome_cohorts
  on outcome_cohorts.cohort_definition_id = cc.outcome_cohort_ID
    where 
    cc.COHORT_TYPE in ('Cases')

-- ---- sql_server/characterization/getCaseCountsV3_0_0.sql ----
select 
  cs.setting_id,
  a.database_id,
  cs.characterization_case_id,
  ts.target_id as target_id,
  ts.min_prior_observation,
  ts.limit_to_first_in_n_days,
  NULL as nesting_cohort_id,
  NULL as nesting_name,
  NULL as min_age,
  NULL as max_age,
  NULL as study_start,
  NULL as study_end,
  NULL as gender_concept_ids,
  cs.outcome_id as outcome_id,
  cs.outcome_washout_days,
  a.n as row_count,
  a.n as person_count,
  cs.risk_window_start,
  cs.risk_window_end,
  cs.start_anchor,
  cs.end_anchor
FROM results.attrition a
INNER JOIN results.case_settings cs
ON cs.setting_id = a.setting_id
AND cs.database_id = a.database_id
AND cs.characterization_case_id*10+1 = a.cohort_definition_id
AND a.attr_reason = 'Cases'
INNER JOIN results.target_settings ts
ON ts.setting_id = cs.setting_id
AND ts.database_id = cs.database_id
AND ts.characterization_target_id = cs.characterization_target_id
WHERE 1 = 1

-- ---- sql_server/characterization/getCaseCountsV4_0_0.sql ----
select 
  cc.setting_id,
  cc.database_id,
  cs.characterization_case_id,
  ts.target_id as target_id,
  ts.min_prior_observation,
  ts.limit_to_first_in_n_days,
  ts.nesting_cohort_id,
  ts.min_age,
  ts.max_age,
  ts.study_start,
  ts.study_end,
  ts.gender_concept_ids,
  cs.outcome_id as outcome_id,
  cs.outcome_washout_days,
  cc.n_events as row_count,
  cc.n_people as person_count,
  cs.risk_window_start,
  cs.risk_window_end,
  cs.start_anchor,
  cs.end_anchor
FROM results.case_counts cc
INNER JOIN results.case_settings cs
ON cs.setting_id = cc.setting_id
AND cs.database_id = cc.database_id
AND cs.characterization_case_id = cc.characterization_case_id
AND cc.cohort_type = 'Cases'
INNER JOIN results.target_settings ts
ON ts.setting_id = cs.setting_id
AND ts.database_id = cs.database_id
AND ts.characterization_target_id = cs.characterization_target_id
WHERE 1 = 1

-- ---- sql_server/characterization/getCaseSettingsV0.sql ----
SELECT DISTINCT
'madeup' AS setting_id,
0 AS characterization_case_id,
cd.target_cohort_id as characterization_target_id,
cd.target_cohort_id AS target_id,
cg1.cohort_name as target_name,
99999 AS limit_to_first_in_n_days,
s.min_prior_observation,
NULL AS nesting_cohort_id,
NULL AS nesting_name,
0 AS min_age,
999 AS max_age,
NULL AS study_start,
NULL AS study_end,
NULL AS gender_concept_ids,
cd.outcome_cohort_id AS outcome_id,
cg3.cohort_name as outcome_name,
s.outcome_washout_days,
s.risk_window_start,
s.start_anchor,
s.risk_window_end,
s.end_anchor,
1 AS risk_factor_settings,
1 AS case_series_settings
FROM results.cohort_details cd
INNER JOIN results.settings s
ON cd.database_id = s.database_id
AND cd.setting_id = s.setting_id
INNER JOIN results.cohort_definition cg1
ON cg1.cohort_definition_id = cd.target_cohort_id
INNER JOIN results.cohort_definition cg3
ON cg3.cohort_definition_id = cd.outcome_cohort_id
WHERE cd.cohort_type = 'Cases'
;

-- ---- sql_server/characterization/getCaseSettingsV3_0_0.sql ----
SELECT DISTINCT
ts.setting_id,
cs.characterization_case_id,
ts.characterization_target_id,
ts.target_id,
cg1.cohort_name as target_name,
ts.limit_to_first_in_n_days,
ts.min_prior_observation,
NULL AS nesting_cohort_id,
NULL AS nesting_name,
0 AS min_age,
999 AS max_age,
NULL AS study_start,
NULL AS study_end,
NULL AS gender_concept_ids,
cs.outcome_id,
cg3.cohort_name as outcome_name,
cs.outcome_washout_days,
cs.risk_window_start,
cs.start_anchor,
cs.risk_window_end,
cs.end_anchor,
1 AS risk_factor_settings,
1 AS case_series_settings
FROM results.case_settings cs
INNER JOIN results.target_settings ts
ON cs.characterization_target_id = ts.characterization_target_id
AND cs.database_id = ts.database_id
AND cs.setting_id = ts.setting_id
INNER JOIN results.cohort_definition cg1
ON cg1.cohort_definition_id = ts.target_id
INNER JOIN results.cohort_definition cg3
ON cg3.cohort_definition_id = cs.outcome_id
WHERE 1=1
;

-- ---- sql_server/characterization/getCaseSettingsV4_0_0.sql ----
SELECT DISTINCT
ts.setting_id,
cs.characterization_case_id,
ts.characterization_target_id,
ts.target_id,
cg1.cohort_name as target_name,
ts.limit_to_first_in_n_days,
ts.min_prior_observation,
ts.nesting_cohort_id,
cg2.cohort_name as nesting_name,
ts.min_age,
ts.max_age,
ts.study_start,
ts.study_end,
ts.gender_concept_ids,
cs.outcome_id,
cg3.cohort_name as outcome_name,
cs.outcome_washout_days,
cs.risk_window_start,
cs.start_anchor,
cs.risk_window_end,
cs.end_anchor,
cs.risk_factor_settings,
cs.case_series_settings
FROM results.case_settings cs
INNER JOIN results.target_settings ts
ON cs.characterization_target_id = ts.characterization_target_id
AND cs.database_id = ts.database_id
AND cs.setting_id = ts.setting_id
INNER JOIN results.cohort_definition cg1
ON cg1.cohort_definition_id = ts.target_id
INNER JOIN results.cohort_definition cg3
ON cg3.cohort_definition_id = cs.outcome_id
LEFT join results.cohort_definition cg2
ON cg2.cohort_definition_id = ts.nesting_cohort_ID
WHERE 1=1
;

-- ---- sql_server/characterization/getCharCohortContinuousV0.sql ----
select  
          cov.target_cohort_id as cohort_id,
          --cd.cohort_name,
          d.CDM_SOURCE_ABBREVIATION as database_name,
          ref.covariate_name, 
          s.min_prior_observation,
          99999 AS limit_to_first_in_n_days,
          cov.*
          from   
    results.COVARIATES_continuous cov 
    inner join 
    results.covariate_ref ref
    on cov.covariate_id = ref.covariate_id
    and cov.setting_id = ref.setting_id
    and cov.database_id = ref.database_id
    inner join
    results.settings s 
    on cov.setting_id = s.setting_id
    and cov.database_id = s.database_id
    inner join 
    results.@database_meta_table d 
    on s.database_id = d.database_id
    where cov.cohort_type = 'Target'

-- ---- sql_server/characterization/getCharCohortContinuousV3_0_0.sql ----
SELECT
  ts.target_id as cohort_id,
  --cd.cohort_name,
  d.CDM_SOURCE_ABBREVIATION as database_name,
  ref.covariate_name, 
  ts.min_prior_observation,
  ts.limit_to_first_in_n_days,
  cov.*
FROM results.target_covariates_continuous cov 
INNER JOIN results.covariate_ref ref
ON cov.covariate_id = ref.covariate_id
AND cov.setting_id = ref.setting_id
AND cov.database_id = ref.database_id
INNER JOIN results.target_settings ts 
ON cov.setting_id = ts.setting_id
AND cov.database_id = ts.database_id
AND cov.characterization_target_id = ts.characterization_target_id
INNER JOIN results.@database_meta_table d 
ON ts.database_id = d.database_id
WHERE 1=1    
;

-- ---- sql_server/characterization/getCharacterizationOutcomesCsV3_0_0.sql ----
SELECT 
cg.cohort_name, 
cs.outcome_id AS cohort_definition_id,
'caseSeries' AS type, 
1 AS value
FROM results.case_settings cs 
INNER JOIN results.cohort_definition cg
ON cs.outcome_id = cg.cohort_definition_id
WHERE
cs.runtype = 'case-series' OR cs.runtype = 'risk-factor,case-series'
GROUP BY 
cg.cohort_name, 
cs.outcome_id
;

-- ---- sql_server/characterization/getCharacterizationOutcomesDcrc.sql ----
select cg.cohort_name, dr.outcome_cohort_definition_id as cohort_definition_id,
            'dechalRechal' as type, 1 as value
             from results.dechallenge_rechallenge dr inner join
                  results.cohort_definition cg
              on dr.outcome_cohort_definition_id = cg.cohort_definition_id
              group by cg.cohort_name, dr.outcome_cohort_definition_id
      ;

-- ---- sql_server/characterization/getCharacterizationOutcomesRfV0.sql ----
select cg.cohort_name, cd.outcome_cohort_id as cohort_definition_id,
            'riskFactors' as type, 1 as value
             from results.cohort_details cd inner join
                  results.cohort_definition cg
              on cd.outcome_cohort_id = cg.cohort_definition_id
              where cd.cohort_type = 'Cases'
              group by cg.cohort_name, cd.outcome_cohort_id
      ;

-- ---- sql_server/characterization/getCharacterizationOutcomesRfV3_0_0.sql ----
SELECT 
cg.cohort_name, 
cs.outcome_id AS cohort_definition_id,
'riskFactors' AS type, 
1 AS value
FROM results.case_settings cs 
INNER JOIN results.cohort_definition cg
ON cs.outcome_id = cg.cohort_definition_id
WHERE cs.runtype = 'risk-factor' OR cs.runtype = 'risk-factor,case-series'
GROUP BY 
cg.cohort_name, 
cs.outcome_id
;

-- ---- sql_server/characterization/getCharacterizationOutcomesTarsV0.sql ----
select distinct
        outcome_cohort_id as cohort_definition_id,
        risk_window_start,
        risk_window_end,
        start_anchor,
        end_anchor,
        outcome_washout_days
        from results.cohort_counts
      where outcome_cohort_id is not NULL 
      and outcome_cohort_id != 0
      ;

-- ---- sql_server/characterization/getCharacterizationOutcomesTarsV3_0_0.sql ----
SELECT DISTINCT
  cs.outcome_id as cohort_definition_id,
  cs.risk_window_start,
  cs.risk_window_end,
  cs.start_anchor,
  cs.end_anchor,
  cs.outcome_washout_days
FROM results.case_settings cs
;

-- ---- sql_server/characterization/getCharacterizationOutcomesTte.sql ----
select cg.cohort_name, tte.outcome_cohort_definition_id as cohort_definition_id,
             'timeToEvent' as type, 1 as value
             from results.time_to_event tte inner join
                   results.cohort_definition cg
              on tte.outcome_cohort_definition_id = cg.cohort_definition_id
              group by cg.cohort_name, tte.outcome_cohort_definition_id
      ;

-- ---- sql_server/characterization/getCharacterizationOutcomesV4_0_0.sql ----
SELECT 
      cg.cohort_name as cohort_name,
      outcomes.cohort_definition_id as cohort_definition_id,
      max(outcomes.time_to_event) as time_to_event,
      max(outcomes.dechallenge_rechallenge) as dechal_rechal,
      max(outcomes.risk_factor) as risk_factors,
      max(outcomes.case_series) as case_series
      FROM
      (
      SELECT 
      cohort_definition_id,
      time_to_event,
      dechallenge_rechallenge,
      risk_factor,
      case_series
      FROM 
      (SELECT
      cs.outcome_id	as cohort_definition_id,
      0 as time_to_event,
      0 as dechallenge_rechallenge,
      max(CAST(cs.risk_factor_settings AS INTEGER)) as risk_factor,
      max(CAST(cs.case_series_settings AS INTEGER)) as case_series
      from results.case_settings cs
      GROUP BY cs.outcome_id
      ) outs_rf_cs
      UNION 
      SELECT
      ttes.outcome_id	as cohort_definition_id,
      1 as time_to_event,
      0 as dechallenge_rechallenge,
      0 as risk_factor,
      0 as case_series
      FROM results.time_to_event_settings ttes
            UNION 
      SELECT
      outcome_id	as cohort_definition_id,
      0 as time_to_event,
      1 as dechallenge_rechallenge,
      0 as risk_factor,
      0 as case_series
      FROM results.dechallenge_rechallenge_settings drs
      ) outcomes 
      INNER JOIN
      results.cohort_definition cg
      ON outcomes.cohort_definition_id = cg.cohort_definition_id
      GROUP BY 
      cg.cohort_name,
      outcomes.cohort_definition_id
      ;

-- ---- sql_server/characterization/getCharacterizationTargetsCsV3_0_0.sql ----
SELECT 
cg.cohort_name, 
ts.target_id AS cohort_definition_id,
'caseSeries' AS type, 
1 AS value
FROM results.target_settings ts 
INNER JOIN
(SELECT 
characterization_target_id
FROM results.case_settings cs 
WHERE 
cs.runtype IN ('case-series', 'risk-factor,case-series')
GROUP BY characterization_target_id
) cs_ts
ON ts.characterization_target_id = cs_ts.characterization_target_id  
INNER JOIN results.cohort_definition cg
ON ts.target_id = cg.cohort_definition_id
GROUP BY 
cg.cohort_name,
ts.target_id
;

-- ---- sql_server/characterization/getCharacterizationTargetsDcrc.sql ----
select 
      cg.cohort_name,
      dr.target_cohort_definition_id as cohort_definition_id,
      'dechalRechal' as type,
      1 as value
      from (select distinct target_cohort_definition_id from results.dechallenge_rechallenge) dr
      inner join 
      results.cohort_definition cg
      on dr.target_cohort_definition_id = cg.cohort_definition_id
    ;

-- ---- sql_server/characterization/getCharacterizationTargetsRfV0.sql ----
select
    cg.cohort_name, 
    cd.target_cohort_id as cohort_definition_id,
    'riskFactors' as type,
    1 as value
    from (select distinct target_cohort_id from results.cohort_details
    where cohort_type in ('Cases')) cd
    inner join 
     results.cohort_definition cg
     on cd.target_cohort_id = cg.cohort_definition_id
    ;

-- ---- sql_server/characterization/getCharacterizationTargetsRfV3_0_0.sql ----
SELECT 
cg.cohort_name, 
ts.target_id AS cohort_definition_id,
'riskFactors' AS type, 
1 AS value
FROM results.target_settings ts 
INNER JOIN
(SELECT 
characterization_target_id
FROM results.case_settings cs 
WHERE 
cs.runtype IN ('risk-factor', 'risk-factor,case-series')
GROUP BY characterization_target_id
) cs_ts
ON ts.characterization_target_id = cs_ts.characterization_target_id  
INNER JOIN results.cohort_definition cg
ON ts.target_id = cg.cohort_definition_id
GROUP BY 
cg.cohort_name,
ts.target_id
;

-- ---- sql_server/characterization/getCharacterizationTargetsTbV0.sql ----
select
    cg.cohort_name, 
    cd.target_cohort_id as cohort_definition_id,
    'databaseComparator' as type,
    1 as value
    from (select distinct target_cohort_id from results.cohort_details
    where cohort_type in ('Target')) cd
    inner join 
     results.cohort_definition cg
     on cd.target_cohort_id = cg.cohort_definition_id
    ;

-- ---- sql_server/characterization/getCharacterizationTargetsTbV3_0_0.sql ----
SELECT 
cg.cohort_name, 
ts.target_id AS cohort_definition_id,
'databaseComparator' AS type, 
1 AS value
FROM results.target_settings ts 
INNER JOIN results.cohort_definition cg
ON ts.target_id = cg.cohort_definition_id
GROUP BY 
cg.cohort_name, 
ts.target_id
;

-- ---- sql_server/characterization/getContinuousCaseSeriesV0.sql ----
SELECT 
  d.CDM_SOURCE_ABBREVIATION as database_name,
  cov.database_id,
  target.cohort_name as target_name,
  cov.TARGET_COHORT_ID,
  s.min_prior_observation, 
  99999 as limit_to_first_in_n_days,
  NULL AS nesting_cohort_id,
  NULL AS nesting_name,
  NULL AS min_age,	
  NULL AS max_age,
  NULL AS study_start,	
  NULL AS study_end,	
  NULL AS gender_concept_ids,
  outcome.cohort_name as outcome_name,
  cov.Outcome_COHORT_ID,
  s.outcome_washout_days,
  s.risk_window_start,
  s.start_anchor,
  s.risk_window_end,
  s.end_anchor,
  cr.covariate_name, 
  cr.covariate_id, 
  max(case when cov.cohort_type = 'CasesBefore' then cov.count_value
  else 0 end) as count_value_before,
  max(case when cov.cohort_type = 'CasesBefore' then cov.min_value
  else 0 end) as min_value_before,
  max(case when cov.cohort_type = 'CasesBefore' then cov.max_value
  else 0 end) as max_value_before,
  max(case when cov.cohort_type = 'CasesBefore' then cov.average_value
  else 0 end) as average_value_before,
  max(case when cov.cohort_type = 'CasesBefore' then cov.standard_deviation
  else 0 end) as standard_deviation_before,
  max(case when cov.cohort_type = 'CasesBefore' then cov.median_value
  else 0 end) as median_value_before,
  max(case when cov.cohort_type = 'CasesBefore' then cov.p_10_value
  else 0 end) as p_10_value_before,
  max(case when cov.cohort_type = 'CasesBefore' then cov.p_25_value
  else 0 end) as p_25_value_before,
  max(case when cov.cohort_type = 'CasesBefore' then cov.p_75_value
  else 0 end) as p_75_value_before,
  max(case when cov.cohort_type = 'CasesBefore' then cov.p_90_value
  else 0 end) as p_90_value_before,
  max(case when cov.cohort_type = 'CasesBetween' then cov.count_value
  else 0 end) as count_value_during,
  max(case when cov.cohort_type = 'CasesBetween' then cov.min_value
  else 0 end) as min_value_during,
  max(case when cov.cohort_type = 'CasesBetween' then cov.max_value
  else 0 end) as max_value_during,
  max(case when cov.cohort_type = 'CasesBetween' then cov.average_value
  else 0 end) as average_value_during,
  max(case when cov.cohort_type = 'CasesBetween' then cov.standard_deviation
  else 0 end) as standard_deviation_during,
  max(case when cov.cohort_type = 'CasesBetween' then cov.median_value
  else 0 end) as median_value_during,
  max(case when cov.cohort_type = 'CasesBetween' then cov.p_10_value
  else 0 end) as p_10_value_during,
  max(case when cov.cohort_type = 'CasesBetween' then cov.p_25_value
  else 0 end) as p_25_value_during,
  max(case when cov.cohort_type = 'CasesBetween' then cov.p_75_value
  else 0 end) as p_75_value_during,
  max(case when cov.cohort_type = 'CasesBetween' then cov.p_90_value
  else 0 end) as p_90_value_during,
  max(case when cov.cohort_type = 'CasesAfter' then cov.count_value
  else 0 end) as count_value_after,
  max(case when cov.cohort_type = 'CasesAfter' then cov.min_value
  else 0 end) as min_value_after,
  max(case when cov.cohort_type = 'CasesAfter' then cov.max_value
  else 0 end) as max_value_after,
  max(case when cov.cohort_type = 'CasesAfter' then cov.average_value
  else 0 end) as average_value_after,
  max(case when cov.cohort_type = 'CasesAfter' then cov.standard_deviation
  else 0 end) as standard_deviation_after,
  max(case when cov.cohort_type = 'CasesAfter' then cov.median_value
  else 0 end) as median_value_after,
  max(case when cov.cohort_type = 'CasesAfter' then cov.p_10_value
  else 0 end) as p_10_value_after,
  max(case when cov.cohort_type = 'CasesAfter' then cov.p_25_value
  else 0 end) as p_25_value_after,
  max(case when cov.cohort_type = 'CasesAfter' then cov.p_75_value
  else 0 end) as p_75_value_after,
  max(case when cov.cohort_type = 'CasesAfter' then cov.p_90_value
  else 0 end) as p_90_value_after,
  s.case_post_outcome_duration, 
  s.case_pre_target_duration
          from
          results.covariates_continuous cov
          inner join  results.covariate_ref cr
          on cov.setting_id = cr.setting_id and 
          cov.database_id = cr.database_id and 
          cov.covariate_id = cr.covariate_id
          inner join results.settings s
          on cov.setting_id = s.setting_id
          and cov.database_id = s.database_id
            inner join
  results.database_meta_data d
  on 
  cov.database_id = d.database_id
    inner join 
  results.cohort_definition target
  on 
  target.cohort_definition_id = cov.target_cohort_ID
  inner join 
  results.cohort_definition outcome
  on 
  outcome.cohort_definition_id = cov.outcome_cohort_ID
          where cov.target_cohort_id = 1
          and cov.outcome_cohort_id = @outcome_id
  and cov.cohort_type in ('CasesBetween','CasesAfter','CasesBefore')
  GROUP BY
   d.CDM_SOURCE_ABBREVIATION,
 cov.database_id,
 target.cohort_name,
cov.TARGET_COHORT_ID,
outcome.cohort_name,
cov.Outcome_COHORT_ID,
  cr.covariate_name, 
  cr.covariate_id, 
  s.min_prior_observation, 
  s.outcome_washout_days,
  s.case_post_outcome_duration, 
  s.case_pre_target_duration,
  s.risk_window_start,
  s.start_anchor,
  s.risk_window_end,
  s.end_anchor
;

-- ---- sql_server/characterization/getContinuousCaseSeriesV3_0_0.sql ----
SELECT 
 d.cdm_source_abbreviation AS database_name,
 cov.database_id,
 cov.characterization_case_id,
 target.cohort_name AS target_name,
 ts.target_id,
 ts.min_prior_observation, 
 ts.limit_to_first_in_n_days,
 NULL AS nesting_cohort_id,	
 NULL AS nesting_name,
 NULL AS min_age,
 NULL AS max_age,	
 NULL AS study_start,	
 NULL AS study_end,	
 NULL AS gender_concept_ids,
 outcome.cohort_name AS outcome_name,
 cs.outcome_id,
 cs.outcome_washout_days,
 cs.risk_window_start,
 cs.start_anchor,
 cs.risk_window_end,
 cs.end_anchor,
 cr.covariate_name, 
 cr.covariate_id, 
 cov.before_count_value AS count_value_before,
 cov.before_min_value AS min_value_before,	
 cov.before_max_value AS max_value_before,	
 cov.before_average_value AS average_value_before,	
 cov.before_standard_deviation AS standard_deviation_before,	
 cov.before_median_value AS median_value_before,	
 cov.before_p_10_value AS p_10_value_before,	
 cov.before_p_25_value AS p_25_value_before,	
 cov.before_p_75_value AS p_75_value_before,
 cov.before_p_90_value AS p_90_value_before,
 -- bug with 3_0_0 where during_count_value was not uploaded
 cov.during_count_value AS count_value_during,
 cov.during_min_value AS min_value_during,	
 cov.during_max_value AS max_value_during,	
 cov.during_average_value AS average_value_during,	
 cov.during_standard_deviation AS standard_deviation_during,	
 cov.during_median_value AS median_value_during,	
 cov.during_p_10_value AS p_10_value_during,	
 cov.during_p_25_value AS p_25_value_during,	
 cov.during_p_75_value AS p_75_value_during,
 cov.during_p_90_value AS p_90_value_during,
 cov.after_count_value AS count_value_after,
 cov.after_min_value AS min_value_after,	
 cov.after_max_value AS max_value_after,	
 cov.after_average_value AS average_value_after,	
 cov.after_standard_deviation AS standard_deviation_after,	
 cov.after_median_value AS median_value_after,	
 cov.after_p_10_value AS p_10_value_after,	
 cov.after_p_25_value AS p_25_value_after,	
 cov.after_p_75_value AS p_75_value_after,
 cov.after_p_90_value AS p_90_value_after,
 css.case_post_outcome_duration, 
 css.case_pre_target_duration
 FROM results.case_series_covariates_continuous cov
 INNER JOIN results.case_settings cs
 ON cs.database_id = cov.database_id
 AND cs.setting_id = cov.setting_id
 AND cs.characterization_case_id = cov.characterization_case_id
 INNER JOIN results.target_settings ts
 ON cs.database_id = ts.database_id
 AND cs.setting_id = ts.setting_id
 AND cs.characterization_target_id = ts.characterization_target_id
 INNER JOIN  results.covariate_ref cr
 ON cov.setting_id = cr.setting_id
 AND cov.database_id = cr.database_id 
 AND cov.covariate_id = cr.covariate_id
 INNER JOIN results.case_series_settings css
 ON cov.setting_id = css.setting_id
 INNER JOIN results.database_meta_data d
 ON cov.database_id = d.database_id
 INNER JOIN results.cohort_definition target
 ON target.cohort_definition_id = ts.target_id
 INNER JOIN results.cohort_definition outcome
 ON outcome.cohort_definition_id = cs.outcome_id
 WHERE 1 = 1
;

-- ---- sql_server/characterization/getContinuousCaseSeriesV4_0_0.sql ----
SELECT 
 d.cdm_source_abbreviation AS database_name,
 cov.database_id,
 cov.characterization_case_id,
 target.cohort_name AS target_name,
 ts.target_id,
 ts.min_prior_observation, 
 ts.limit_to_first_in_n_days,
 ts.nesting_cohort_id,	
 nesting.cohort_name AS nesting_name,
 ts.min_age,
 ts.max_age,	
 ts.study_start,	
 ts.study_end,	
 ts.gender_concept_ids,
 outcome.cohort_name AS outcome_name,
 cs.outcome_id,
 cs.outcome_washout_days,
 cs.risk_window_start,
 cs.start_anchor,
 cs.risk_window_end,
 cs.end_anchor,
 cr.covariate_name, 
 cr.covariate_id, 
 cov.before_count_value AS count_value_before,
 cov.before_min_value AS min_value_before,	
 cov.before_max_value AS max_value_before,	
 cov.before_average_value AS average_value_before,	
 cov.before_standard_deviation AS standard_deviation_before,	
 cov.before_median_value AS median_value_before,	
 cov.before_p_10_value AS p_10_value_before,	
 cov.before_p_25_value AS p_25_value_before,	
 cov.before_p_75_value AS p_75_value_before,
 cov.before_p_90_value AS p_90_value_before,
 cov.during_count_value AS count_value_during,
 cov.during_min_value AS min_value_during,	
 cov.during_max_value AS max_value_during,	
 cov.during_average_value AS average_value_during,	
 cov.during_standard_deviation AS standard_deviation_during,	
 cov.during_median_value AS median_value_during,	
 cov.during_p_10_value AS p_10_value_during,	
 cov.during_p_25_value AS p_25_value_during,	
 cov.during_p_75_value AS p_75_value_during,
 cov.during_p_90_value AS p_90_value_during,
 cov.after_count_value AS count_value_after,
 cov.after_min_value AS min_value_after,	
 cov.after_max_value AS max_value_after,	
 cov.after_average_value AS average_value_after,	
 cov.after_standard_deviation AS standard_deviation_after,	
 cov.after_median_value AS median_value_after,	
 cov.after_p_10_value AS p_10_value_after,	
 cov.after_p_25_value AS p_25_value_after,	
 cov.after_p_75_value AS p_75_value_after,
 cov.after_p_90_value AS p_90_value_after,
 css.case_post_outcome_duration, 
 css.case_pre_target_duration
 FROM results.case_series_covariates_continuous cov
 INNER JOIN results.case_settings cs
 ON cs.database_id = cov.database_id
 AND cs.setting_id = cov.setting_id
 AND cs.characterization_case_id = cov.characterization_case_id
 INNER JOIN results.target_settings ts
 ON cs.database_id = ts.database_id
 AND cs.setting_id = ts.setting_id
 AND cs.characterization_target_id = ts.characterization_target_id
 INNER JOIN  results.covariate_ref cr
 ON cov.setting_id = cr.setting_id
 AND cov.database_id = cr.database_id 
 AND cov.covariate_id = cr.covariate_id
 INNER JOIN results.case_series_settings css
 ON cov.setting_id = css.setting_id
 INNER JOIN results.database_meta_data d
 ON cov.database_id = d.database_id
 INNER JOIN results.cohort_definition target
 ON target.cohort_definition_id = ts.target_id
 INNER JOIN results.cohort_definition outcome
 ON outcome.cohort_definition_id = cs.outcome_id
 LEFT JOIN results.cohort_definition nesting
 ON nesting.cohort_definition_id = ts.nesting_cohort_id
 WHERE 1 = 1
;

-- ---- sql_server/characterization/getContinuousRiskFactorsV0.sql ----
SELECT 
 database_name,
 database_id,
 target_name,
 target_cohort_id,
 min_prior_observation,
 limit_to_first_in_n_days,
 nesting_cohort_id,
 nesting_name,
 min_age,	
 max_age,
 study_start,	
 study_end,	
 gender_concept_ids,
 outcome.cohort_name AS outcome_name,
 temp.outcome_cohort_id as outcome_cohort_id,
 outcome_washout_days,
 risk_window_start,
 start_anchor,
 risk_window_end,
 end_anchor,
 covariate_id,	
 covariate_name,
 target_count_value,
 case_count_value,
 target_min_value,
 case_min_value,
 target_max_value,
 case_max_value,
 target_average_value,	
 case_average_value,
 target_median_value,	
 case_median_value,
 target_p_10_value,	
 case_p_10_value,
 target_p_25_value,	
 case_p_25_value,
 target_p_75_value,	
 case_p_75_value,
 target_p_90_value,	
 case_p_90_value,
 target_standard_deviation,	
 case_standard_deviation,
CASE WHEN (case_standard_deviation + target_standard_deviation) > 0 THEN
(case_average_value -target_average_value)/SQRT(
(case_standard_deviation + target_standard_deviation)/2
) ELSE 0 END AS smd,
ABS(
CASE WHEN (case_standard_deviation + target_standard_deviation) > 0 THEN
(case_average_value -target_average_value)/SQRT(
(case_standard_deviation + target_standard_deviation)/2
) ELSE 0 END
) AS abs_smd
FROM (
SELECT 
  d.cdm_source_abbreviation AS database_name,
  cov.database_id,
  target.cohort_name AS target_name,
  cov.target_cohort_id AS target_cohort_id,
  s.min_prior_observation,
  99999 AS limit_to_first_in_n_days,
  NULL AS nesting_cohort_id,
  NULL AS nesting_name,
  0 AS min_age,	
  999 AS max_age,
  NULL AS study_start,	
  NULL AS study_end,	
  NULL AS gender_concept_ids,
  MAX(cov.outcome_cohort_id) as outcome_cohort_id,
  MAX(s.outcome_washout_days) as outcome_washout_days,
  MAX(s.risk_window_start) as risk_window_start,
  MAX(s.start_anchor) as start_anchor,
  MAX(s.risk_window_end) as risk_window_end,
  MAX(s.end_anchor) as end_anchor,
  cov.covariate_id,	
  cr.covariate_name,
  --  could subtract 'Exclude'?
  MAX(CASE WHEN cohort_type = 'Target' THEN cov.count_value ELSE 0 END) AS target_count_value,
  MAX(CASE WHEN cohort_type = 'Cases' THEN cov.count_value ELSE 0 END) AS case_count_value,
  MAX(CASE WHEN cohort_type = 'Target' THEN cov.min_value ELSE 0 END) AS target_min_value,
  MAX(CASE WHEN cohort_type = 'Cases' THEN cov.min_value ELSE 0 END) AS case_min_value,
  MAX(CASE WHEN cohort_type = 'Target' THEN cov.max_value ELSE 0 END) AS target_max_value,
  MAX(CASE WHEN cohort_type = 'Cases' THEN cov.max_value ELSE 0 END) AS case_max_value,
  MAX(CASE WHEN cohort_type = 'Target' THEN cov.average_value ELSE 0 END) AS target_average_value,	
  MAX(CASE WHEN cohort_type = 'Cases' THEN cov.average_value ELSE 0 END) AS case_average_value,
  MAX(CASE WHEN cohort_type = 'Target' THEN cov.median_value ELSE 0 END) AS target_median_value,	
  MAX(CASE WHEN cohort_type = 'Cases' THEN cov.median_value ELSE 0 END) AS case_median_value,
  MAX(CASE WHEN cohort_type = 'Target' THEN cov.p_10_value ELSE 0 END) AS target_p_10_value,	
  MAX(CASE WHEN cohort_type = 'Cases' THEN cov.p_10_value ELSE 0 END) AS case_p_10_value,
  MAX(CASE WHEN cohort_type = 'Target' THEN cov.p_25_value ELSE 0 END) AS target_p_25_value,	
  MAX(CASE WHEN cohort_type = 'Cases' THEN cov.p_25_value ELSE 0 END) AS case_p_25_value,
  MAX(CASE WHEN cohort_type = 'Target' THEN cov.p_75_value ELSE 0 END) AS target_p_75_value,	
  MAX(CASE WHEN cohort_type = 'Cases' THEN cov.p_75_value ELSE 0 END) AS case_p_75_value,
  MAX(CASE WHEN cohort_type = 'Target' THEN cov.p_90_value ELSE 0 END) AS target_p_90_value,	
  MAX(CASE WHEN cohort_type = 'Cases' THEN cov.p_90_value ELSE 0 END) AS case_p_90_value,
  MAX(CASE WHEN cohort_type = 'Target' THEN cov.standard_deviation ELSE 0 END) AS target_standard_deviation,	
  MAX(CASE WHEN cohort_type = 'Cases' THEN cov.standard_deviation ELSE 0 END) AS case_standard_deviation
FROM results.covariates_continuous cov
INNER JOIN results.covariate_ref cr
ON cov.database_id = cr.database_id
AND cov.setting_id = cr.setting_id
AND cov.covariate_id = cr.covariate_id
INNER JOIN results.settings s
ON cov.setting_id = s.setting_id
AND cov.database_id = s.database_id
INNER JOIN results.database_meta_data d
ON cov.database_id = d.database_id
INNER JOIN results.cohort_definition target
ON target.cohort_definition_id = cov.target_cohort_id
-- add wheres here
WHERE 
cov.cohort_type in ('Target', 'Cases')
GROUP BY 
  d.cdm_source_abbreviation,
  cov.database_id,
  target.cohort_name,
  cov.target_cohort_id,
  s.min_prior_observation,
  --s.outcome_washout_days,
  --s.risk_window_start,
  --s.start_anchor,
  --s.risk_window_end,
  --s.end_anchor,
  cov.covariate_id,	
  cr.covariate_name
) temp
INNER JOIN results.cohort_definition outcome
ON outcome.cohort_definition_id = temp.outcome_cohort_id
;

-- ---- sql_server/characterization/getContinuousRiskFactorsV3_0_0.sql ----
SELECT 
d.cdm_source_abbreviation AS database_name,
cov.database_id,
target.cohort_name AS target_name,
ts.target_id AS target_cohort_id,
ts.min_prior_observation,
ts.limit_to_first_in_n_days,
  NULL AS nesting_cohort_id,
  NULL AS nesting_name,
  NULL AS min_age,	
  NULL AS max_age,
  NULL AS study_start,	
  NULL AS study_end,	
  NULL AS gender_concept_ids,
outcome.cohort_name AS outcome_name,
cs.outcome_id as outcome_cohort_id,
cs.outcome_washout_days,
cs.risk_window_start,
cs.start_anchor,
cs.risk_window_end,
cs.end_anchor,
cov.covariate_id,	
cr.covariate_name,
cov.non_case_count_value AS target_count_value,	
cov.case_count_value,	
cov.non_case_min_value AS target_min_value,	
cov.case_min_value,	
cov.non_case_max_value AS target_max_value,	
cov.case_max_value,	
cov.non_case_average_value AS target_average_value,	
cov.case_average_value,	
cov.non_case_median_value AS target_median_value,	
cov.case_median_value,
cov.non_case_p_10_value AS target_p_10_value,	
cov.case_p_10_value,
cov.non_case_p_25_value AS target_p_25_value,	
cov.case_p_25_value,	
cov.non_case_p_75_value AS target_p_75_value,	
cov.case_p_75_value,
cov.non_case_p_90_value AS target_p_90_value,	
cov.case_p_90_value,	
cov.non_case_standard_deviation AS target_standard_deviation,	
cov.case_standard_deviation,
cov.standardized_mean_difference AS smd,
ABS(cov.standardized_mean_difference) AS abs_smd
FROM results.risk_factor_covariates_continuous cov
INNER JOIN results.covariate_ref cr
ON cov.database_id = cr.database_id
AND cov.setting_id = cr.setting_id
AND cov.covariate_id = cr.covariate_id
INNER JOIN results.case_settings cs
ON cov.characterization_case_id = cs.characterization_case_id
AND cov.setting_id = cs.setting_id
AND cov.database_id = cs.database_id
INNER JOIN results.target_settings ts
ON ts.characterization_target_id = cs.characterization_target_id
AND ts.setting_id = cs.setting_id
AND ts.database_id = cs.database_id
INNER JOIN results.database_meta_data d
ON cov.database_id = d.database_id
INNER JOIN results.cohort_definition target
ON target.cohort_definition_id = ts.target_id
INNER JOIN results.cohort_definition outcome
ON outcome.cohort_definition_id = cs.outcome_id
-- add wheres here
WHERE 1=1
;

-- ---- sql_server/characterization/getContinuousRiskFactorsV4_0_0.sql ----
SELECT 
d.cdm_source_abbreviation AS database_name,
cov.database_id,
target.cohort_name AS target_name,
ts.target_id AS target_cohort_id,
ts.min_prior_observation,
ts.limit_to_first_in_n_days,
ts.nesting_cohort_id,
nesting.cohort_name AS nesting_name,
ts.min_age,	
ts.max_age,
ts.study_start,	
ts.study_end,	
ts.gender_concept_ids,
outcome.cohort_name AS outcome_name,
cs.outcome_id as outcome_cohort_id,
cs.outcome_washout_days,
cs.risk_window_start,
cs.start_anchor,
cs.risk_window_end,
cs.end_anchor,
cov.covariate_id,	
cr.covariate_name,
cov.non_case_count_value AS target_count_value,	
cov.case_count_value,	
cov.non_case_min_value AS target_min_value,	
cov.case_min_value,	
cov.non_case_max_value AS target_max_value,	
cov.case_max_value,	
cov.non_case_average_value AS target_average_value,	
cov.case_average_value,	
cov.non_case_median_value AS target_median_value,	
cov.case_median_value,
cov.non_case_p_10_value AS target_p_10_value,	
cov.case_p_10_value,
cov.non_case_p_25_value AS target_p_25_value,	
cov.case_p_25_value,	
cov.non_case_p_75_value AS target_p_75_value,	
cov.case_p_75_value,
cov.non_case_p_90_value AS target_p_90_value,	
cov.case_p_90_value,	
cov.non_case_standard_deviation AS target_standard_deviation,	
cov.case_standard_deviation,
cov.standardized_mean_difference AS smd,
ABS(cov.standardized_mean_difference) AS abs_smd
FROM results.risk_factor_covariates_continuous cov
INNER JOIN results.covariate_ref cr
ON cov.database_id = cr.database_id
AND cov.setting_id = cr.setting_id
AND cov.covariate_id = cr.covariate_id
INNER JOIN results.case_settings cs
ON cov.characterization_case_id = cs.characterization_case_id
AND cov.setting_id = cs.setting_id
AND cov.database_id = cs.database_id
INNER JOIN results.target_settings ts
ON ts.characterization_target_id = cs.characterization_target_id
AND ts.setting_id = cs.setting_id
AND ts.database_id = cs.database_id
INNER JOIN results.database_meta_data d
ON cov.database_id = d.database_id
INNER JOIN results.cohort_definition target
ON target.cohort_definition_id = ts.target_id
INNER JOIN results.cohort_definition outcome
ON outcome.cohort_definition_id = cs.outcome_id
LEFT JOIN results.cohort_definition nesting
ON nesting.cohort_definition_id = ts.nesting_cohort_id
-- add wheres here
WHERE 1=1
;

-- ---- sql_server/characterization/getContinuousTargetBaselineV0.sql ----
select 
0 as setting_id,
t.database_id,
t.target_cohort_id as characterization_target_id,
t.target_cohort_id,
t.min_prior_observation,
99999 as limit_to_first_in_n_days,
  NULL AS nesting_cohort_id,
  NULL AS  nesting_name,
  NULL AS min_age,	
  NULL AS max_age,
  NULL AS study_start,	
  NULL AS study_end,	
  NULL AS gender_concept_ids,
t.covariate_name,
t.covariate_id,
t.count_value,
t.min_value,
t.max_value,
t.average_value,
t.standard_deviation,
t.median_value,
t.p_10_value,
t.p_25_value,
t.p_75_value,
t.p_90_value
FROM 
(select 
c.database_id,
cd.target_cohort_id,
s.min_prior_observation,
coi.covariate_name,
coi.covariate_id,
c.count_value,
c.min_value,
c.max_value,
c.average_value,
c.standard_deviation,
c.median_value,
c.p_10_value,
c.p_25_value,
c.p_75_value,
c.p_90_value
from results.COVARIATES_CONTINUOUS c
 inner join
(
select * from results.COVARIATE_REF 
) coi
on 
c.database_id = coi.database_id and
c.setting_id = coi.setting_id and
c.covariate_id = coi.covariate_id
inner join
results.COHORT_DETAILS cd
on cd.target_cohort_id = c.target_cohort_id
and cd.cohort_type = c.cohort_type
and cd.database_id = c.database_id 
and cd.setting_id = c.setting_id 
inner join results.settings s
on s.setting_id = c.setting_id
and s.database_id = c.database_id
where 
cd.COHORT_TYPE = 'Target'
) t
  inner join
  results.database_meta_data d
  on 
  t.database_id = d.database_id
  inner join 
  results.cohort_definition target
  on 
  target.cohort_definition_id = t.target_cohort_id
;

-- ---- sql_server/characterization/getContinuousTargetBaselineV3_0_0.sql ----
SELECT
t.setting_id,
t.database_id,
ts.characterization_target_id,
ts.target_id AS target_cohort_id,
ts.min_prior_observation,
ts.limit_to_first_in_n_days,
  NULL AS nesting_cohort_id,
  NULL AS  nesting_name,
  NULL AS min_age,	
  NULL AS max_age,
  NULL AS study_start,	
  NULL AS study_end,	
  NULL AS gender_concept_ids,
cr.covariate_name,
t.covariate_id,
t.count_value,
t.min_value,
t.max_value,
t.average_value,
t.standard_deviation,
t.median_value,
t.p_10_value,
t.p_25_value,
t.p_75_value,
t.p_90_value
FROM results.target_covariates_continuous t
INNER JOIN results.covariate_ref cr
ON t.database_id = cr.database_id
AND t.setting_id = cr.setting_id
AND t.covariate_id = cr.covariate_id
INNER JOIN results.target_settings ts
ON t.database_id = ts.database_id
AND t.setting_id = ts.setting_id
AND t.characterization_target_id = ts.characterization_target_id
WHERE 1 = 1
;

-- ---- sql_server/characterization/getContinuousTargetBaselineV4_0_0.sql ----
SELECT
t.setting_id,
t.database_id,
ts.characterization_target_id,
ts.target_id AS target_cohort_id,
ts.min_prior_observation,
ts.limit_to_first_in_n_days,
ts.nesting_cohort_id,
ts.min_age,	
ts.max_age,
ts.study_start,	
ts.study_end,	
ts.gender_concept_ids,
cr.covariate_name,
t.covariate_id,
t.count_value,
t.min_value,
t.max_value,
t.average_value,
t.standard_deviation,
t.median_value,
t.p_10_value,
t.p_25_value,
t.p_75_value,
t.p_90_value
FROM results.target_covariates_continuous t
INNER JOIN results.covariate_ref cr
ON t.database_id = cr.database_id
AND t.setting_id = cr.setting_id
AND t.covariate_id = cr.covariate_id
INNER JOIN results.target_settings ts
ON t.database_id = ts.database_id
AND t.setting_id = ts.setting_id
AND t.characterization_target_id = ts.characterization_target_id
WHERE 1 = 1
;

-- ---- sql_server/characterization/getDechallengeRechallengeFails.sql ----
SELECT * 
FROM results.RECHALLENGE_FAIL_CASE_SERIES 
WHERE @column_name = 1
AND OUTCOME_COHORT_DEFINITION_ID = @outcome_id
AND DATABASE_ID = '1'
;

-- ---- sql_server/characterization/getDechallengeRechallengeV3_0_0.sql ----
SELECT 
          d.CDM_SOURCE_ABBREVIATION as database_name,
          d.database_id,
          dr.target_cohort_definition_id as characterization_target_id,
          target_cohorts.cohort_name as target_name,
          dr.target_cohort_definition_id as target_id,
          NULL as limit_to_first_in_n_days,
          NULL as min_prior_observation,
          NULL as nesting_cohort_id,
          NULL as  nesting_name,
          NULL as min_age,
          NULL as max_age,
          NULL as study_start,
          NULL as study_end,
          NULL as gender_concept_ids,
          outcome_cohorts.cohort_name as outcome_name,
          dr.outcome_cohort_definition_id as outcome_id,
          dr.dechallenge_stop_interval,
          dr.dechallenge_evaluation_window,
          dr.num_exposure_eras,
          dr.num_persons_exposed,
          dr.num_cases,
          dr.dechallenge_attempt,
          dr.dechallenge_fail,
          dr.dechallenge_success,
          dr.rechallenge_attempt,
          dr.rechallenge_fail,
          dr.rechallenge_success,
          dr.pct_dechallenge_attempt,
          dr.pct_dechallenge_fail,
          dr.pct_dechallenge_success,
          dr.pct_rechallenge_attempt,
          dr.pct_rechallenge_fail,
          dr.pct_rechallenge_success
          FROM results.DECHALLENGE_RECHALLENGE dr 
          inner join results.database_meta_data d
          on dr.database_id = d.database_id
           inner join results.cohort_definition target_cohorts
           on target_cohorts.cohort_definition_id = dr.TARGET_COHORT_DEFINITION_ID
           inner join results.cohort_definition outcome_cohorts
           on outcome_cohorts.cohort_definition_id = dr.OUTCOME_COHORT_DEFINITION_ID
          where 1 = 1
          ;

-- ---- sql_server/characterization/getDechallengeRechallengeV4_0_0.sql ----
SELECT 
          d.CDM_SOURCE_ABBREVIATION as database_name,
          d.database_id,
          dr.characterization_target_id,
          target_cohorts.cohort_name as target_name,
          ts.target_id as target_id,
          ts.limit_to_first_in_n_days,
          ts.min_prior_observation,
          ts.nesting_cohort_id,
          nesting_cohorts.cohort_name as nesting_name,
          ts.min_age,
          ts.max_age,
          ts.study_start,
          ts.study_end,
          ts.gender_concept_ids,
          outcome_cohorts.cohort_name as outcome_name,
          dr.outcome_cohort_definition_id as outcome_id,
          dr.dechallenge_stop_interval,
          dr.dechallenge_evaluation_window,
          dr.num_exposure_eras,
          dr.num_persons_exposed,
          dr.num_cases,
          dr.dechallenge_attempt,
          dr.dechallenge_fail,
          dr.dechallenge_success,
          dr.rechallenge_attempt,
          dr.rechallenge_fail,
          dr.rechallenge_success,
          dr.pct_dechallenge_attempt,
          dr.pct_dechallenge_fail,
          dr.pct_dechallenge_success,
          dr.pct_rechallenge_attempt,
          dr.pct_rechallenge_fail,
          dr.pct_rechallenge_success
          FROM results.DECHALLENGE_RECHALLENGE dr 
          INNER JOIN results.target_settings ts
          ON dr.characterization_target_id = ts.characterization_target_id
          AND dr.database_id = ts.database_id
          INNER JOIN results.database_meta_data d
          ON dr.database_id = d.database_id
          INNER JOIN results.cohort_definition target_cohorts
          ON target_cohorts.cohort_definition_id = ts.TARGET_ID
          INNER JOIN results.cohort_definition outcome_cohorts
          ON outcome_cohorts.cohort_definition_id = dr.OUTCOME_COHORT_DEFINITION_ID
          LEFT JOIN results.cohort_definition nesting_cohorts
          ON nesting_cohorts.cohort_definition_id = ts.nesting_cohort_id
          where 1 = 1
          ;

-- ---- sql_server/characterization/getIncidenceOutcomesV0.sql ----
select distinct
  cg.cohort_name, 
  ci.outcome_cohort_definition_id as cohort_definition_id,
  'cohortIncidence' as type,
  1 as value 
  from 
  results.outcome_def as ci
  inner join 
  results.cohort_definition cg
  on ci.outcome_cohort_definition_id = cg.cohort_definition_id
  ;

-- ---- sql_server/characterization/getIncidenceRatesV0.sql ----
select 
    d.cdm_source_abbreviation as database_name, 
    d.database_id,
    cg1.cohort_name as target_name,
    i.target_cohort_definition_id as target_id,
    cg2.cohort_name as outcome_name,
    i.outcome_cohort_definition_id as outcome_id, 
    i.clean_window,
    i.subgroup_name,
    i.age_group_name,
    i.gender_name,
    i.start_year,
    i.tar_start_with,
    i.tar_start_offset,
    i.tar_end_with,
    i.tar_end_offset,
    i.persons_at_risk_pe,
    i.persons_at_risk,
    i.person_days_pe,
    i.person_days,
    i.person_outcomes_pe,
    i.person_outcomes,
    i.outcomes_pe,
    i.outcomes,
    i.incidence_proportion_p100p,
    i.incidence_rate_p100py
    from 
    (select od.outcome_cohort_definition_id, od.clean_window, agd.age_group_name, 
    tad.tar_start_with, tad.tar_start_offset, tad.tar_end_with, tad.tar_end_offset,
    sd.subgroup_name, i.*
  from results.INCIDENCE_SUMMARY i
  join results.OUTCOME_DEF 
  od on i.outcome_id = od.outcome_id
    and i.ref_id = od.ref_id
  join results.TAR_DEF tad on i.tar_id = tad.tar_id
    and i.ref_id = tad.ref_id
  join results.SUBGROUP_DEF sd on i.subgroup_id = sd.subgroup_id
    and i.ref_id = sd.ref_id
  left join results.AGE_GROUP_DEF agd on i.age_group_id = agd.age_group_id
    and i.ref_id = agd.ref_id
 ) i
    inner join results.database_meta_data_name d
    on d.database_id = i.database_id
    inner join results.cohort_definition cg1 
    on cg1.cohort_definition_id = i.target_cohort_definition_id
    inner join results.cohort_definition cg2
    on cg2.cohort_definition_id = i.outcome_cohort_definition_id
    where 
    1 = 1
    ;

-- ---- sql_server/characterization/getIncidenceTargetSettings.sql ----
select distinct
cg.subset_parent as parent_cohort_definition_id,
parent.cohort_name as parent_cohort_name,
0 AS setting_id,
0 AS characterization_target_id,
ci.target_cohort_definition_id AS cohort_definition_id,
cg.cohort_name,
0 AS limit_to_first_in_n_days,
0 AS min_prior_observation,
NULL AS nesting_cohort_id,
NULL AS nesting_name,
NULL AS min_age,
NULL AS max_age,
NULL AS study_start,
NULL AS study_end,
NULL AS gender_concept_ids,
0 AS time_to_event,
0 AS dechal_rechal,
0 AS database_comparator,
0 AS cohort_comparator,
0 AS risk_factors,
0 AS case_series,
1 as cohort_incidence
  from results.target_def as ci
  inner join results.cohort_definition cg
  on ci.target_cohort_definition_id = cg.cohort_definition_id
  INNER join results.cohort_definition parent
  ON parent.cohort_definition_id = cg.subset_parent
;

-- ---- sql_server/characterization/getIncidenceTargetsV0.sql ----
select distinct
  cg.cohort_name, 
  ci.target_cohort_definition_id as cohort_definition_id,
  'cohortIncidence' as type,
  1 as value 
  from 
  results.target_def as ci
  inner join 
  results.cohort_definition cg
  on ci.target_cohort_definition_id = cg.cohort_definition_id
  ;

-- ---- sql_server/characterization/getNonCaseCountsV0.sql ----
-- replacing this with just returning the target count for simplicity 
-- can be simplified a lot more now as ignoring excludes...
select distinct
  targets.database_name,
  targets.database_id,
  target_cohorts.cohort_name as target_name,
  targets.target_id,
  targets.min_prior_observation,
  99999 as limit_to_first_in_n_days,
  NULL as nesting_cohort_id,
  NULL as nesting_name,
  NULL as min_age,
  NULL as max_age,	
  NULL as study_start,
  NULL as study_end,
  NULL as gender_concept_ids,
  outcome_cohorts.cohort_name as outcome_name,
  targets.outcome_id,
  targets.outcome_washout_days,
  targets.row_count as row_count,
  targets.person_count as person_count,
  targets.person_count as without_excluded_person_count
  from
  (select 
  d.CDM_SOURCE_ABBREVIATION as database_name,
  d.database_id,
  cc.target_cohort_ID as target_id,
  s2.outcome_cohort_id as outcome_id,
  cc.row_count,
  cc.person_count,
  cc.min_prior_observation,
  s2.outcome_washout_days
  from 
  results.cohort_counts cc
  inner join
  results.database_meta_data_name d
  on cc.database_id = d.database_id
  inner join
(
select distinct 
tcd.target_cohort_id,
tcd.outcome_cohort_id,
ts.outcome_washout_days
from
results.settings ts
inner join
results.cohort_details tcd
on ts.setting_id = tcd.setting_id
and ts.database_id = tcd.database_id
where tcd.outcome_cohort_id != 0
) s2
on  
cc.target_cohort_id = s2.target_cohort_id
  where 
    cc.COHORT_TYPE in ('Target')
    ) targets
  inner join results.cohort_definition target_cohorts
    on target_cohorts.cohort_definition_id = targets.target_id
  left join results.cohort_definition outcome_cohorts
    on outcome_cohorts.cohort_definition_id = targets.outcome_id
  ;

-- ---- sql_server/characterization/getNonCaseCountsV3_0_0.sql ----
select 
  a.database_id,
  cs.characterization_case_id,
  ts.target_id as target_id,
  ts.min_prior_observation,
  ts.limit_to_first_in_n_days,
  NULL as nesting_cohort_id,
  NULL as nesting_name,
  NULL as min_age,
  NULL as max_age,
  NULL as study_start,
  NULL as study_end,
  NULL as gender_concept_ids,
  cs.outcome_id as outcome_id,
  a.n as row_count,
  a.n as person_count,
  a.n as without_excluded_person_count,
  cs.outcome_washout_days,
  cs.risk_window_start, -- not in v0
  cs.risk_window_end, -- not in v0
  cs.start_anchor, -- not in v0
  cs.end_anchor -- not in v0
FROM results.attrition a
INNER JOIN results.case_settings cs
ON cs.setting_id = a.setting_id
AND cs.database_id = a.database_id
AND cs.characterization_case_id*10+2 = a.cohort_definition_id
AND a.attr_reason = 'Non-cases'
INNER JOIN results.target_settings ts
ON ts.setting_id = cs.setting_id
AND ts.database_id = cs.database_id
AND ts.characterization_target_id = cs.characterization_target_id
WHERE 1 = 1

-- ---- sql_server/characterization/getNonCaseCountsV4_0_0.sql ----
select 
 cc.setting_id,
 cc.database_id,
 cc.characterization_case_id,
 ts.target_id as target_id,
  ts.min_prior_observation,
  ts.limit_to_first_in_n_days,
  ts.nesting_cohort_id,
  ts.min_age,
  ts.max_age,
  ts.study_start,
  ts.study_end,
  ts.gender_concept_ids,
  cs.outcome_id as outcome_id,
  cc.n_events as row_count,
  cc.n_people as person_count,
  cc.n_people as without_excluded_person_count,
  cs.outcome_washout_days,
  cs.risk_window_start, -- not in v0
  cs.risk_window_end, -- not in v0
  cs.start_anchor, -- not in v0
  cs.end_anchor -- not in v0
FROM results.case_counts cc
INNER JOIN results.case_settings cs
ON cs.setting_id = cc.setting_id
AND cs.database_id = cc.database_id
AND cs.characterization_case_id = cc.characterization_case_id
AND cc.cohort_type = 'non-cases'
INNER JOIN results.target_settings ts
ON ts.setting_id = cs.setting_id
AND ts.database_id = cs.database_id
AND ts.characterization_target_id = cs.characterization_target_id
WHERE 1 = 1

-- ---- sql_server/characterization/getTargetCountsV0.sql ----
SELECT 
0 as setting_id,
cc.database_id,
cc.target_cohort_id as characterization_target_id,
cc.target_cohort_id as target_id,
cc.min_prior_observation,
99999 as limit_to_first_in_n_days,
max(cc.person_count) as N
FROM results.cohort_counts cc
WHERE cc.cohort_type = 'Target'
GROUP BY
cc.database_id, 
cc.target_cohort_id, 
cc.min_prior_observation
;

-- ---- sql_server/characterization/getTargetCountsV3_0_0.sql ----
SELECT 
ca.setting_id,
ca.database_id,
ts.characterization_target_id,
ts.target_id as target_id,
ts.min_prior_observation,
ts.limit_to_first_in_n_days,
max(ca.n) as n
FROM results.attrition ca
INNER JOIN results.target_settings ts
ON ts.setting_id = ca.setting_id
AND ts.database_id = ca.database_id
AND ts.characterization_target_id = ca.cohort_definition_id
WHERE 1 = 1
GROUP BY
ca.setting_id,
ca.database_id,
ts.characterization_target_id,
ts.target_id, 
ts.min_prior_observation, 
ts.limit_to_first_in_n_days
;

-- ---- sql_server/characterization/getTargetCountsV4_0_0.sql ----
SELECT 
tc.setting_id,
tc.database_id,
tc.characterization_target_id,
ts.target_id as target_id,
ts.min_prior_observation,
ts.limit_to_first_in_n_days,
tc.n_events as n
FROM results.target_counts tc
WHERE 1 = 1
;

-- ---- sql_server/characterization/getTargetIds.sql ----
SELECT DISTINCT 
ts.target_id AS cohort_definition_id,
cg1.cohort_name,
max(CAST(ts.time_to_event_settings AS INT)) AS time_to_event,
max(CAST(ts.dechallenge_rechallenge_settings AS INT))  AS dechal_rechal,
max(CAST(ts.target_baseline_settings AS INT))  AS database_comparator,
max(CAST(ts.target_baseline_settings AS INT))  AS cohort_comparator,
max(CAST(ts.risk_factor_settings AS INT))  AS risk_factors,
max(CAST(ts.case_series_settings AS INT))  AS case_series
FROM results.target_settings ts
INNER JOIN results.cohort_definition cg1
ON cg1.cohort_definition_id = ts.target_id
GROUP BY 
ts.target_id,
cg1.cohort_name
;

-- ---- sql_server/characterization/getTargetSettingsV0.sql ----
SELECT DISTINCT
parent_cohort_definition_id,
parent_cohort_name,
setting_id,
characterization_target_id,
cohort_definition_id,
cohort_name,
limit_to_first_in_n_days,
min_prior_observation,
nesting_cohort_id,
nesting_name,
min_age,
max_age,
study_start,
study_end,
gender_concept_ids,
MAX(time_to_event) as time_to_event,
MAX(dechal_rechal) as dechal_rechal,
MAX(database_comparator) as database_comparator,
MAX(cohort_comparator) as cohort_comparator,
MAX(risk_factors) as risk_factors,
MAX(case_series) as case_series
FROM
(
SELECT
cg1.subset_parent as parent_cohort_definition_id,
parent.cohort_name as parent_cohort_name,
'madeup' AS setting_id,
cd.target_cohort_id AS characterization_target_id,
cd.target_cohort_id AS cohort_definition_id,
cg1.cohort_name,
99999 AS limit_to_first_in_n_days,
s.min_prior_observation,
0 AS nesting_cohort_id,
NULL AS nesting_name,
0 AS min_age,
999 AS max_age,
NULL AS study_start,
NULL AS study_end,
NULL AS gender_concept_ids,
0 AS time_to_event,
0 AS dechal_rechal,
1 AS database_comparator,
1 AS cohort_comparator,
1 AS risk_factors,
1 AS case_series
FROM (select distinct setting_id, database_id, target_cohort_id from results.cohort_details
    where cohort_type in ('Target')) cd
INNER JOIN results.settings s
ON s.setting_id = cd.setting_id
AND s.database_id = cd.database_id
INNER JOIN results.cohort_definition cg1
ON cg1.cohort_definition_id = cd.target_cohort_id
INNER join results.cohort_definition parent
ON parent.cohort_definition_id = cg1.subset_parent
WHERE 1=1
UNION
SELECT
cg1.subset_parent as parent_cohort_definition_id,
parent.cohort_name as parent_cohort_name,
'madeup' AS setting_id,
tte.target_cohort_definition_id AS characterization_target_id,
tte.target_cohort_definition_id AS cohort_definition_id,
cg1.cohort_name,
0 AS limit_to_first_in_n_days,
0 AS min_prior_observation,
0 AS nesting_cohort_id,
NULL AS nesting_name,
0 AS min_age,
999 AS max_age,
NULL AS study_start,
NULL AS study_end,
NULL AS gender_concept_ids,
1 AS time_to_event,
0 AS dechal_rechal,
0 AS database_comparator,
0 AS cohort_comparator,
0 AS risk_factors,
0 AS case_series
FROM (SELECT DISTINCT 
target_cohort_definition_id 
FROM results.time_to_event) tte
INNER JOIN results.cohort_definition cg1
ON cg1.cohort_definition_id = tte.target_cohort_definition_id
INNER join results.cohort_definition parent
ON parent.cohort_definition_id = cg1.subset_parent
WHERE 1=1
UNION
SELECT
cg1.subset_parent as parent_cohort_definition_id,
parent.cohort_name as parent_cohort_name,
'madeup' AS setting_id,
dcrc.target_cohort_definition_id AS characterization_target_id,
dcrc.target_cohort_definition_id AS cohort_definition_id,
cg1.cohort_name,
0 AS limit_to_first_in_n_days,
0 AS min_prior_observation,
0 AS nesting_cohort_id,
NULL AS nesting_name,
0 AS min_age,
999 AS max_age,
NULL AS study_start,
NULL AS study_end,
NULL AS gender_concept_ids,
0 AS time_to_event,
1 AS dechal_rechal,
0 AS database_comparator,
0 AS cohort_comparator,
0 AS risk_factors,
0 AS case_series
FROM (SELECT DISTINCT 
target_cohort_definition_id 
FROM results.dechallenge_rechallenge) dcrc
INNER JOIN results.cohort_definition cg1
ON cg1.cohort_definition_id = dcrc.target_cohort_definition_id
INNER join results.cohort_definition parent
ON parent.cohort_definition_id = cg1.subset_parent
WHERE 1=1
) temp
GROUP BY
parent_cohort_definition_id,
parent_cohort_name,
setting_id,
characterization_target_id,
cohort_definition_id,
cohort_name,
limit_to_first_in_n_days,
min_prior_observation,
nesting_cohort_id,
nesting_name,
min_age,
max_age,
study_start,
study_end,
gender_concept_ids
;

-- ---- sql_server/characterization/getTargetSettingsV3_0_0.sql ----
SELECT 
parent_cohort_definition_id,
parent_cohort_name,
setting_id,
characterization_target_id,
cohort_definition_id,
cohort_name,
limit_to_first_in_n_days,
min_prior_observation,
nesting_cohort_id,
nesting_name,
min_age,
max_age,
study_start,
study_end,
gender_concept_ids,
MAX(time_to_event) as time_to_event,
MAX(dechal_rechal) as dechal_rechal,
MAX(database_comparator) as database_comparator,
MAX(cohort_comparator) as cohort_comparator,
MAX(risk_factors) as risk_factors,
MAX(case_series) as case_series
FROM
(
SELECT
cg1.subset_parent as parent_cohort_definition_id,
parent.cohort_name as parent_cohort_name,
ts.setting_id,
ts.characterization_target_id,
ts.target_id AS cohort_definition_id,
cg1.cohort_name,
ts.limit_to_first_in_n_days,
ts.min_prior_observation,
0 AS nesting_cohort_id,
NULL AS nesting_name,
0 AS min_age,
9999 AS max_age,
NULL AS study_start,
NULL AS study_end,
NULL AS gender_concept_ids,
0 AS time_to_event,
0 AS dechal_rechal,
1 AS database_comparator,
1 AS cohort_comparator,
1 AS risk_factors,
1 AS case_series
FROM results.target_settings ts
INNER JOIN results.cohort_definition cg1
ON cg1.cohort_definition_id = ts.target_id
INNER join results.cohort_definition parent
ON parent.cohort_definition_id = cg1.subset_parent
WHERE 1=1
UNION
SELECT
cg1.subset_parent as parent_cohort_definition_id,
parent.cohort_name as parent_cohort_name,
'madeup' AS setting_id,
tte.target_cohort_definition_id AS characterization_target_id,
tte.target_cohort_definition_id AS cohort_definition_id,
cg1.cohort_name,
0 AS limit_to_first_in_n_days,
0 AS min_prior_observation,
0 AS nesting_cohort_id,
NULL AS nesting_name,
0 AS min_age,
9999 AS max_age,
NULL AS study_start,
NULL AS study_end,
NULL AS gender_concept_ids,
1 AS time_to_event,
0 AS dechal_rechal,
0 AS database_comparator,
0 AS cohort_comparator,
0 AS risk_factors,
0 AS case_series
FROM (SELECT DISTINCT 
target_cohort_definition_id 
FROM results.time_to_event) tte
INNER JOIN results.cohort_definition cg1
ON cg1.cohort_definition_id = tte.target_cohort_definition_id
INNER join results.cohort_definition parent
ON parent.cohort_definition_id = cg1.subset_parent
WHERE 1=1
UNION
SELECT
cg1.subset_parent as parent_cohort_definition_id,
parent.cohort_name as parent_cohort_name,
'madeup' AS setting_id,
dcrc.target_cohort_definition_id AS characterization_target_id,
dcrc.target_cohort_definition_id AS cohort_definition_id,
cg1.cohort_name,
0 AS limit_to_first_in_n_days,
0 AS min_prior_observation,
0 AS nesting_cohort_id,
NULL AS nesting_name,
0 AS min_age,
9999 AS max_age,
NULL AS study_start,
NULL AS study_end,
NULL AS gender_concept_ids,
0 AS time_to_event,
1 AS dechal_rechal,
0 AS database_comparator,
0 AS cohort_comparator,
0 AS risk_factors,
0 AS case_series
FROM (SELECT DISTINCT 
target_cohort_definition_id 
FROM results.dechallenge_rechallenge) dcrc
INNER JOIN results.cohort_definition cg1
ON cg1.cohort_definition_id = dcrc.target_cohort_definition_id
INNER join results.cohort_definition parent
ON parent.cohort_definition_id = cg1.subset_parent
WHERE 1=1
) temp
GROUP BY
parent_cohort_definition_id,
parent_cohort_name,
setting_id,
characterization_target_id,
cohort_definition_id,
cohort_name,
limit_to_first_in_n_days,
min_prior_observation,
nesting_cohort_id,
nesting_name,
min_age,
max_age,
study_start,
study_end,
gender_concept_ids
;

-- ---- sql_server/characterization/getTargetSettingsV4_0_0.sql ----
SELECT DISTINCT 
cg1.subset_parent as parent_cohort_definition_id,
parent.cohort_name as parent_cohort_name,
ts.setting_id,
ts.characterization_target_id,
ts.target_id AS cohort_definition_id,
cg1.cohort_name,
ts.limit_to_first_in_n_days,
ts.min_prior_observation,
ts.nesting_cohort_id,
cg2.cohort_name as nesting_name,
ts.min_age,
ts.max_age,
ts.study_start,
ts.study_end,
ts.gender_concept_ids,
ts.time_to_event_settings AS time_to_event,
ts.dechallenge_rechallenge_settings AS dechal_rechal,
ts.target_baseline_settings AS database_comparator,
ts.target_baseline_settings AS cohort_comparator,
ts.risk_factor_settings AS risk_factors,
ts.case_series_settings AS case_series
FROM results.target_settings ts
INNER JOIN results.cohort_definition cg1
ON cg1.cohort_definition_id = ts.target_id
LEFT join results.cohort_definition cg2
ON cg2.cohort_definition_id = ts.nesting_cohort_ID
INNER join results.cohort_definition parent
ON parent.cohort_definition_id = cg1.subset_parent
WHERE 1=1
;

-- ---- sql_server/characterization/getTimeToEventV3_0_0.sql ----
SELECT 
          d.CDM_SOURCE_ABBREVIATION as database_name,
          d.database_id,
          target_cohorts.cohort_name as target_name,
          tte.target_cohort_definition_id as characterization_target_id,
          tte.target_cohort_definition_id as target_id,
          NULL as limit_to_first_in_n_days,
          NULL as min_prior_observation,
          NULL as nesting_cohort_id,
          NULL as  nesting_name,
          NULL as min_age,
          NULL as max_age,
          NULL as study_start,
          NULL as study_end,
          NULL as gender_concept_ids,
          outcome_cohorts.cohort_name as outcome_name,
          tte.outcome_cohort_definition_id as outcome_id,
          tte.outcome_type,
          tte.target_outcome_type,
          tte.time_to_event,
          tte.num_events,
          tte.time_scale
          FROM results.TIME_TO_EVENT tte
          inner join results.database_meta_data d
          on tte.database_id = d.database_id
           inner join results.cohort_definition target_cohorts
           on target_cohorts.cohort_definition_id = tte.TARGET_COHORT_DEFINITION_ID
           inner join results.cohort_definition outcome_cohorts
           on outcome_cohorts.cohort_definition_id = tte.OUTCOME_COHORT_DEFINITION_ID
          where 1 = 1
          ;

-- ---- sql_server/characterization/getTimeToEventV4_0_0.sql ----
SELECT 
          d.CDM_SOURCE_ABBREVIATION as database_name,
          d.database_id,
          tte.characterization_target_id,
          target_cohorts.cohort_name as target_name,
          ts.target_id as target_id,
          ts.limit_to_first_in_n_days,
          ts.min_prior_observation,
          ts.nesting_cohort_id,
          nesting_cohorts.cohort_name as nesting_name,
          ts.min_age,
          ts.max_age,
          ts.study_start,
          ts.study_end,
          ts.gender_concept_ids,
          outcome_cohorts.cohort_name as outcome_name,
          tte.outcome_cohort_definition_id as outcome_id,
          tte.outcome_type,
          tte.target_outcome_type,
          tte.time_to_event,
          tte.num_events,
          tte.time_scale
          FROM results.TIME_TO_EVENT tte
          INNER JOIN 
          results.target_settings ts
          ON tte.characterization_target_id = ts.characterization_target_id
          AND tte.database_id = ts.database_id
          inner join results.database_meta_data d
          on tte.database_id = d.database_id
           inner join results.cohort_definition target_cohorts
           on target_cohorts.cohort_definition_id = ts.TARGET_ID
           inner join results.cohort_definition outcome_cohorts
           on outcome_cohorts.cohort_definition_id = tte.OUTCOME_COHORT_DEFINITION_ID
           LEFT join results.cohort_definition nesting_cohorts
           on nesting_cohorts.cohort_definition_id = ts.nesting_cohort_id
          where 1 = 1
          ;

-- ---- sql_server/characterization/indexesCharacterizationV0.sql ----
CREATE INDEX IF NOT EXISTS c_cc_t_o ON results.cohort_counts(target_cohort_id, outcome_cohort_id);
ANALYZE results.cohort_counts;
CREATE INDEX IF NOT EXISTS c_cd_cohort_type_idx ON results.cohort_details(cohort_type);
CREATE INDEX IF NOT EXISTS c_cd_cohort_type_outcome_idx ON results.cohort_details(cohort_type, outcome_cohort_id);
CREATE INDEX IF NOT EXISTS c_cd_cohort_type_target_idx ON results.cohort_details(cohort_type, target_cohort_id);
CREATE INDEX IF NOT EXISTS c_cd_outcome_type_target ON results.cohort_details(outcome_cohort_id, cohort_type, target_cohort_id);
CREATE INDEX IF NOT EXISTS c_cohort_details_idx ON results.cohort_details(database_id, setting_id, cohort_type, target_cohort_id, outcome_cohort_id);
ANALYZE results.cohort_details;
CREATE INDEX IF NOT EXISTS c_cr_db_set_cov_an ON results.covariate_ref(database_id, setting_id, covariate_id, analysis_id);
ANALYZE results.covariate_ref;
CREATE INDEX IF NOT EXISTS c_c_tid_type ON results.covariates(target_cohort_id, cohort_type);
ANALYZE results.covariates;
CREATE INDEX IF NOT EXISTS c_dr_outcome_target_db ON results.dechallenge_rechallenge(outcome_cohort_definition_id, target_cohort_definition_id, database_id);
CREATE INDEX IF NOT EXISTS c_dr_target_outcome_db ON results.dechallenge_rechallenge(target_cohort_definition_id, outcome_cohort_definition_id, database_id);
ANALYZE results.dechallenge_rechallenge;
CREATE INDEX IF NOT EXISTS c_dfcs_outcome_target_db_options ON results.rechallenge_fail_case_series(outcome_cohort_definition_id, target_cohort_definition_id, database_id, dechallenge_stop_interval, dechallenge_evaluation_window);
CREATE INDEX IF NOT EXISTS c_dfcs_target_outcome_db ON results.rechallenge_fail_case_series(target_cohort_definition_id, outcome_cohort_definition_id, database_id);
ANALYZE results.rechallenge_fail_case_series;
CREATE INDEX IF NOT EXISTS c_tte_outcome_target ON results.time_to_event(outcome_cohort_definition_id, target_cohort_definition_id);
CREATE INDEX IF NOT EXISTS c_tte_outcome_target_db ON results.time_to_event(outcome_cohort_definition_id, target_cohort_definition_id, database_id);
CREATE INDEX IF NOT EXISTS c_tte_target ON results.time_to_event(target_cohort_definition_id);
CREATE INDEX IF NOT EXISTS c_tte_target_outcome ON results.time_to_event(target_cohort_definition_id, outcome_cohort_definition_id);
ANALYZE results.time_to_event;

-- ---- sql_server/characterization/indexesCharacterizationV3_0_0.sql ----
CREATE INDEX IF NOT EXISTS c_ar_db_set_an_cov ON results.analysis_ref(database_id, setting_id, analysis_id);
ANALYZE results.analysis_ref;
CREATE INDEX IF NOT EXISTS c_cr_db_set_an ON results.covariate_ref(database_id, setting_id, analysis_id, covariate_id);
ANALYZE results.covariate_ref;
CREATE INDEX IF NOT EXISTS c_att_db_set_cohort ON results.attrition(database_id, setting_id, cohort_definition_id);
ANALYZE results.attrition;
CREATE INDEX IF NOT EXISTS c_ts_target ON results.target_settings(target_id);
CREATE INDEX IF NOT EXISTS c_ts_db_set_target ON results.target_settings(database_id, setting_id, characterization_target_id);
CREATE INDEX IF NOT EXISTS c_ts_char_target ON results.target_settings (characterization_target_id, target_id);
ANALYZE results.target_settings;
CREATE INDEX IF NOT EXISTS c_cs_outcome ON results.case_settings(outcome_id);
CREATE INDEX IF NOT EXISTS c_cs_db_set_case ON results.case_settings(database_id, setting_id, characterization_case_id);
CREATE INDEX IF NOT EXISTS c_cs_runtype_target ON results.case_settings (runtype, characterization_target_id);
ANALYZE results.case_settings;
CREATE INDEX IF NOT EXISTS c_tc_db_set_target ON results.target_covariates(database_id, setting_id, characterization_target_id);
CREATE INDEX IF NOT EXISTS c_tcc_db_set_target ON results.target_covariates_continuous(database_id, setting_id, characterization_target_id);
ANALYZE results.target_covariates;
ANALYZE results.target_covariates_continuous;
CREATE INDEX IF NOT EXISTS c_rfc_db_set_case ON results.risk_factor_covariates(database_id, setting_id, characterization_case_id);
CREATE INDEX IF NOT EXISTS c_rfcc_db_set_case ON results.risk_factor_covariates_continuous(database_id, setting_id, characterization_case_id);
ANALYZE results.risk_factor_covariates;
ANALYZE results.risk_factor_covariates_continuous;
CREATE INDEX IF NOT EXISTS c_csc_db_set_case ON results.case_series_covariates(database_id, setting_id, characterization_case_id);
CREATE INDEX IF NOT EXISTS c_cscc_db_set_case ON results.case_series_covariates_continuous(database_id, setting_id, characterization_case_id);
ANALYZE results.case_series_covariates;
ANALYZE results.case_series_covariates_continuous;
CREATE INDEX IF NOT EXISTS c_dr_outcome_target_db ON results.dechallenge_rechallenge(outcome_cohort_definition_id, target_cohort_definition_id, database_id);
CREATE INDEX IF NOT EXISTS c_dr_target_outcome_db ON results.dechallenge_rechallenge(target_cohort_definition_id, outcome_cohort_definition_id, database_id);
ANALYZE results.dechallenge_rechallenge;
CREATE INDEX IF NOT EXISTS c_dfcs_outcome_target_db_options ON results.rechallenge_fail_case_series(outcome_cohort_definition_id, target_cohort_definition_id, database_id, dechallenge_stop_interval, dechallenge_evaluation_window);
CREATE INDEX IF NOT EXISTS c_dfcs_target_outcome_db ON results.rechallenge_fail_case_series(target_cohort_definition_id, outcome_cohort_definition_id, database_id);
ANALYZE results.rechallenge_fail_case_series;
CREATE INDEX IF NOT EXISTS c_tte_outcome_target ON results.time_to_event(outcome_cohort_definition_id, target_cohort_definition_id);
CREATE INDEX IF NOT EXISTS c_tte_outcome_target_db ON results.time_to_event(outcome_cohort_definition_id, target_cohort_definition_id, database_id);
CREATE INDEX IF NOT EXISTS c_tte_target ON results.time_to_event(target_cohort_definition_id);
CREATE INDEX IF NOT EXISTS c_tte_target_outcome ON results.time_to_event(target_cohort_definition_id, outcome_cohort_definition_id);
ANALYZE results.time_to_event;

-- ---- sql_server/characterization/indexesCharacterizationV4_0_0.sql ----
CREATE INDEX IF NOT EXISTS c_ar_db_set_an_cov ON results.analysis_ref(database_id, setting_id, analysis_id);
ANALYZE results.analysis_ref;
CREATE INDEX IF NOT EXISTS c_cr_db_set_an ON results.covariate_ref(database_id, setting_id, analysis_id, covariate_id);
ANALYZE results.covariate_ref;
CREATE INDEX IF NOT EXISTS c_att_db_set_cohort ON results.case_attrition(database_id, setting_id, characterization_case_id);
ANALYZE results.case_attrition;
CREATE INDEX IF NOT EXISTS c_att_db_set_cohort ON results.target_attrition(database_id, setting_id, characterization_target_id);
ANALYZE results.target_attrition;
CREATE INDEX IF NOT EXISTS c_ts_target ON results.target_settings(target_id);
CREATE INDEX IF NOT EXISTS c_ts_db_set_target ON results.target_settings(database_id, setting_id, characterization_target_id);
CREATE INDEX IF NOT EXISTS c_ts_char_target ON results.target_settings (characterization_target_id, target_id);
ANALYZE results.target_settings;
CREATE INDEX IF NOT EXISTS c_cs_outcome ON results.case_settings(outcome_id);
CREATE INDEX IF NOT EXISTS c_cs_db_set_case ON results.case_settings(database_id, setting_id, characterization_case_id);
CREATE INDEX IF NOT EXISTS c_cs_runtype_target ON results.case_settings (characterization_target_id);
ANALYZE results.case_settings;
CREATE INDEX IF NOT EXISTS c_tc_db_set_target ON results.target_covariates(database_id, setting_id, characterization_target_id);
CREATE INDEX IF NOT EXISTS c_tcc_db_set_target ON results.target_covariates_continuous(database_id, setting_id, characterization_target_id);
ANALYZE results.target_covariates;
ANALYZE results.target_covariates_continuous;
CREATE INDEX IF NOT EXISTS c_rfc_db_set_case ON results.risk_factor_covariates(database_id, setting_id, characterization_case_id);
CREATE INDEX IF NOT EXISTS c_rfcc_db_set_case ON results.risk_factor_covariates_continuous(database_id, setting_id, characterization_case_id);
ANALYZE results.risk_factor_covariates;
ANALYZE results.risk_factor_covariates_continuous;
CREATE INDEX IF NOT EXISTS c_csc_db_set_case ON results.case_series_covariates(database_id, setting_id, characterization_case_id);
CREATE INDEX IF NOT EXISTS c_cscc_db_set_case ON results.case_series_covariates_continuous(database_id, setting_id, characterization_case_id);
ANALYZE results.case_series_covariates;
ANALYZE results.case_series_covariates_continuous;
CREATE INDEX IF NOT EXISTS c_dr_db_ctarget_outcome ON results.dechallenge_rechallenge(database_id, characterization_target_id, outcome_cohort_definition_id);
CREATE INDEX IF NOT EXISTS c_dr_ctarget ON results.dechallenge_rechallenge(characterization_target_id);
ANALYZE results.dechallenge_rechallenge;
CREATE INDEX IF NOT EXISTS c_dfcs_db_ctarget_outcome ON results.rechallenge_fail_case_series(database_id, characterization_target_id, outcome_cohort_definition_id);
CREATE INDEX IF NOT EXISTS c_dfcs_ctarget ON results.rechallenge_fail_case_series(characterization_target_id);
ANALYZE results.rechallenge_fail_case_series;
CREATE INDEX IF NOT EXISTS c_tte_ctarget_outcome ON results.time_to_event(characterization_target_id, outcome_cohort_definition_id);
CREATE INDEX IF NOT EXISTS c_tte_ctarget ON results.time_to_event(characterization_target_id);
CREATE INDEX IF NOT EXISTS c_tte_db_ctarget ON results.time_to_event(database_id, characterization_target_id);
CREATE INDEX IF NOT EXISTS c_tte_outcome ON results.time_to_event(outcome_cohort_definition_id);
ANALYZE results.time_to_event;

-- ---- sql_server/characterization/indexesCiV0.sql ----
CREATE INDEX IF NOT EXISTS ci_incidence_summary_idx ON results.incidence_summary (database_id, target_cohort_definition_id, tar_id, subgroup_id, outcome_id, age_group_id, gender_id);
CREATE INDEX IF NOT EXISTS ci_get_outcome_summary_tid_oid ON results.incidence_summary(target_cohort_definition_id,outcome_id);
CREATE INDEX IF NOT EXISTS ci_incidence_year_age_gender_idx ON results.incidence_summary (start_year, age_group_id, gender_id);
CREATE INDEX IF NOT EXISTS ci_i_ref_out ON results.incidence_summary(ref_id, outcome_id);
CREATE INDEX IF NOT EXISTS ci_i_tar_ref_out ON results.incidence_summary(target_cohort_definition_id,ref_id, outcome_id);
ANALYZE results.incidence_summary;
CREATE INDEX IF NOT EXISTS ci_get_outcome_def ON results.outcome_def(outcome_cohort_definition_id);
CREATE INDEX IF NOT EXISTS ci_od_out_ref_oid ON results.outcome_def(outcome_cohort_definition_id,ref_id, outcome_id);
ANALYZE results.outcome_def;
CREATE INDEX IF NOT EXISTS ci_td_ref_tar ON results.TAR_DEF(ref_id, tar_id);
ANALYZE results.TAR_DEF;
CREATE INDEX IF NOT EXISTS ci_sd_ref_sub ON results.SUBGROUP_DEF(ref_id, subgroup_id);
ANALYZE results.SUBGROUP_DEF;
CREATE INDEX IF NOT EXISTS ci_agd_ref_age ON results.AGE_GROUP_DEF(ref_id, age_group_id);
ANALYZE results.AGE_GROUP_DEF;

-- ---- sql_server/characterization/tteOptimizationV0.sql ----
DROP TABLE IF EXISTS results.time_to_event_targets;
CREATE TABLE results.time_to_event_targets
 AS
SELECT
distinct target_cohort_definition_id 
FROM
results.time_to_event;
CREATE INDEX IF NOT EXISTS c_ttet_tid 
ON results.time_to_event_targets(target_cohort_definition_id);
ANALYZE results.time_to_event_targets;

-- ---- sql_server/cohort/getCohortAttrition.sql ----
SELECT 
	cat.database_id,
	dt.cdm_source_name as database_name,
	cat.cohort_definition_id, 
	cat.mode_id, 
	cat.cohort_entry, 
	cat.rule_sequence,
	COALESCE(cit.name, 'cohort entry') rule_name,
	cat.person_count
FROM results.cohort_attrition cat
INNER JOIN results.database_meta_data dt ON cat.database_id = dt.database_id
LEFT JOIN results.cohort_inclusion cit ON 
  cat.cohort_definition_id = cit.cohort_definition_id AND
  cat.rule_sequence = cit.rule_sequence
order by 
    cat.database_id,
	cat.cohort_definition_id,
	cat.mode_id,
	cat.rule_sequence
;

-- ---- sql_server/cohort/getCohortCounts.sql ----
SELECT
cc.cohort_id,
cd.cohort_name,
cc.cohort_entries,
cc.cohort_subjects,
dt.cdm_source_name as database_name,
dt.database_id
FROM results.COHORT_COUNT cc
INNER JOIN results.database_meta_data dt
ON cc.database_id = dt.database_id
INNER JOIN results.COHORT_DEFINITION cd
ON cd.cohort_definition_id = cc.cohort_id
;

-- ---- sql_server/cohort/getCohortDefinitionsV0.sql ----
SELECT cd.*,
  csd.json as subset_definition_json
FROM results.COHORT_DEFINITION cd
left join
results.cohort_subset_definition csd
on cd.subset_definition_id = csd.subset_definition_id
;

-- ---- sql_server/cohort/getCohortDefinitionsV1.sql ----
SELECT cd.*,
  csd.json as subset_definition_json,
  ctd.template_name,
  ctd.template_sql,
  ctd.json as template_json
FROM results.COHORT_DEFINITION cd
left join
results.cohort_subset_definition csd
on cd.subset_definition_id = csd.subset_definition_id
left join results.cohort_template_link ctl
ON ctl.cohort_definition_id = cd.cohort_definition_id
left join results.cohort_template_definition ctd
ON ctl.template_definition_id = ctd.template_definition_id
;

-- ---- sql_server/cohort/getCohortInclusionRules.sql ----
SELECT
ci.cohort_definition_id,
cd.cohort_name,
ci.rule_sequence,
ci.name as rule_name
FROM results.COHORT_INCLUSION ci
INNER JOIN results.COHORT_DEFINITION cd
ON cd.cohort_definition_id = ci.cohort_definition_id
;

-- ---- sql_server/cohort/getCohortInclusionStats.sql ----
SELECT
cir.database_id,
dt.cdm_source_name as database_name,
cir.cohort_definition_id,
cd.cohort_name,
cir.inclusion_rule_mask,
cir.person_count,
cir.mode_id
FROM results.COHORT_INC_RESULT cir
INNER JOIN results.database_meta_data dt
ON cir.database_id = dt.database_id
INNER JOIN results.cohort_definition cd
ON cir.cohort_definition_id = cd.cohort_definition_id
;

-- ---- sql_server/cohort/getCohortInclusionSummary.sql ----
SELECT
css.cohort_definition_id,
cd.cohort_name,
css.base_count,
css.final_count,
css.mode_id,
dt.cdm_source_name as database_name,
dt.database_id
FROM results.COHORT_SUMMARY_STATS css
INNER JOIN results.database_meta_data dt
ON css.database_id = dt.database_id
INNER JOIN results.COHORT_DEFINITION cd
ON cd.cohort_definition_id = css.cohort_definition_id
;

-- ---- sql_server/cohort/getCohortMetaV0.sql ----
SELECT
cg.cohort_id,
cg.cohort_name,
cg.generation_status,
cg.start_time,
cg.end_time,
dt.cdm_source_name as database_name,
dt.database_id
FROM results.COHORT_GENERATION cg
INNER JOIN results.database_meta_data dt
ON cg.database_id = dt.database_id
;

-- ---- sql_server/cohort/getCohortMetaV1.sql ----
SELECT
cg.cohort_definition_id as cohort_id,
cd.cohort_name,
cg.generation_status,
cg.start_time,
cg.end_time,
dt.cdm_source_name as database_name,
dt.database_id
FROM results.COHORT_GENERATION cg
INNER JOIN results.COHORT_DEFINITION cd ON 
  cg.cohort_definition_id = cd.cohort_definition_id
INNER JOIN results.database_meta_data dt
ON cg.database_id = dt.database_id
;

-- ---- sql_server/cohort/getCohortSubsetAttrition.sql ----
SELECT 
	csat.database_id,
	dt.cdm_source_name as database_name,
	csat.cohort_definition_id, 
	csat.subset_definition_id, 
	csat.subset_parent_id, 
	csat.mode_id, 
	csat.cohort_entry, 
	csat.operator_sequence,
	COALESCE(csot.operator_name, 'cohort entry') operator_name,
	csot.operator_type,
	csat.count_value
FROM results.cohort_subset_attrition csat
INNER JOIN results.database_meta_data dt ON csat.database_id = dt.database_id
LEFT JOIN results.cohort_subset_operator csot ON 
  csat.subset_definition_id = csot.subset_definition_id AND
  csat.operator_sequence = csot.operator_sequence
order by 
    csat.database_id,
	csat.cohort_definition_id, 
	csat.subset_definition_id, 
	csat.subset_parent_id, 
	csat.mode_id, 
	csat.operator_sequence
;

-- ---- sql_server/cohort/getCohortSubsetDefinitions.sql ----
select *
from results.cohort_subset_definition
;

-- ---- sql_server/cohort/indexesCgV0.sql ----
CREATE INDEX IF NOT EXISTS cg_cc_db ON results.cohort_count(database_id);
ANALYZE results.cohort_count;
CREATE INDEX IF NOT EXISTS cg_cd_subset ON results.cohort_definition(subset_definition_id);
ANALYZE results.cohort_definition;

-- ---- sql_server/cohort/indexesCgV1.sql ----
CREATE INDEX IF NOT EXISTS cg_cc_db ON results.cohort_count(database_id);
ANALYZE results.cohort_count;
CREATE INDEX IF NOT EXISTS cg_cd_subset ON results.cohort_definition(subset_definition_id);
CREATE INDEX IF NOT EXISTS cg_cd_id ON results.cohort_definition(cohort_definition_id);
ANALYZE results.cohort_definition;
CREATE INDEX IF NOT EXISTS cg_ctl_cdef_tdef ON results.cohort_template_link(cohort_definition_id,template_definition_id);
ANALYZE results.cohort_template_link;
CREATE INDEX IF NOT EXISTS cg_ctd_tdef ON results.cohort_template_definition(template_definition_id);
ANALYZE results.cohort_template_definition;

-- ---- sql_server/estimation/getCMEstimationV5.sql ----
SELECT db.cdm_source_abbreviation AS database_name
	,db.database_id
	,r.analysis_id
	,a.description
	,c1.cohort_name AS target_name
	,r.target_id
	,c2.cohort_name AS comparator_name
	,r.comparator_id
	,NULL AS indication_name
	,0 AS indication_id
	,c3.cohort_name AS outcome_name
	,r.outcome_id
	,CASE 
		WHEN COALESCE(unblind.unblind, 0) = 0
			THEN NULL
		ELSE r.calibrated_rr
		END calibrated_rr
	,CASE 
		WHEN COALESCE(unblind.unblind, 0) = 0
			THEN NULL
		ELSE r.calibrated_ci_95_lb
		END calibrated_ci_95_lb
	,CASE 
		WHEN COALESCE(unblind.unblind, 0) = 0
			THEN NULL
		ELSE r.calibrated_ci_95_ub
		END calibrated_ci_95_ub
	,CASE 
		WHEN COALESCE(unblind.unblind, 0) = 0
			THEN NULL
		ELSE r.calibrated_p
		END calibrated_p
	,CASE 
		WHEN COALESCE(unblind.unblind, 0) = 0
			THEN NULL
		ELSE r.calibrated_one_sided_p
		END calibrated_one_sided_p
	,CASE 
		WHEN COALESCE(unblind.unblind, 0) = 0
			THEN NULL
		ELSE r.calibrated_log_rr
		END calibrated_log_rr
	,CASE 
		WHEN COALESCE(unblind.unblind, 0) = 0
			THEN NULL
		ELSE r.calibrated_se_log_rr
		END calibrated_se_log_rr
	,r.target_subjects
	,r.comparator_subjects
	,r.target_days
	,r.comparator_days
	,r.target_outcomes
	,r.comparator_outcomes
	,unblind.unblind
	,unblind.unblind_for_evidence_synthesis
	,r.target_estimator
FROM results.result AS r
INNER JOIN results.target_comparator_outcome AS tco ON r.target_id = tco.target_id
	AND r.comparator_id = tco.comparator_id
	AND r.outcome_id = tco.outcome_id
INNER JOIN results.diagnostics_summary AS unblind ON r.analysis_id = unblind.analysis_id
	AND r.target_id = unblind.target_id
	AND r.comparator_id = unblind.comparator_id
	AND r.outcome_id = unblind.outcome_id
	AND r.database_id = unblind.database_id
INNER JOIN results.database_meta_data AS db ON db.database_id = r.database_id
INNER JOIN results.cohort_definition AS c1 ON c1.cohort_definition_id = r.target_id
INNER JOIN results.cohort_definition AS c2 ON c2.cohort_definition_id = r.comparator_id
INNER JOIN results.cohort_definition AS c3 ON c3.cohort_definition_id = r.outcome_id
INNER JOIN results.analysis AS a ON a.analysis_id = r.analysis_id
WHERE tco.outcome_of_interest = 1   ;

-- ---- sql_server/estimation/getCMEstimationV6.sql ----
SELECT db.cdm_source_abbreviation AS database_name
	,db.database_id
	,r.analysis_id
	,a.description
	,tc.target_comparator_id
	,c1.cohort_name AS target_name
	,tc.target_id
	,c2.cohort_name AS comparator_name
	,tc.comparator_id
	,c4.cohort_name AS indication_name
	,COALESCE(tc.nesting_cohort_id,0) AS indication_id
	,c3.cohort_name AS outcome_name
	,r.outcome_id
	,CASE 
		WHEN COALESCE(unblind.unblind, 0) = 0
			THEN NULL
		ELSE r.calibrated_rr
		END calibrated_rr
	,CASE 
		WHEN COALESCE(unblind.unblind, 0) = 0
			THEN NULL
		ELSE r.calibrated_ci_95_lb
		END calibrated_ci_95_lb
	,CASE 
		WHEN COALESCE(unblind.unblind, 0) = 0
			THEN NULL
		ELSE r.calibrated_ci_95_ub
		END calibrated_ci_95_ub
	,CASE 
		WHEN COALESCE(unblind.unblind, 0) = 0
			THEN NULL
		ELSE r.calibrated_p
		END calibrated_p
	,CASE 
		WHEN COALESCE(unblind.unblind, 0) = 0
			THEN NULL
		ELSE r.calibrated_one_sided_p
		END calibrated_one_sided_p
	,CASE 
		WHEN COALESCE(unblind.unblind, 0) = 0
			THEN NULL
		ELSE r.calibrated_log_rr
		END calibrated_log_rr
	,CASE 
		WHEN COALESCE(unblind.unblind, 0) = 0
			THEN NULL
		ELSE r.calibrated_se_log_rr
		END calibrated_se_log_rr
	,r.target_subjects
	,r.comparator_subjects
	,r.target_days
	,r.comparator_days
	,r.target_outcomes
	,r.comparator_outcomes
	,unblind.unblind
	,unblind.unblind_for_evidence_synthesis
	,r.target_estimator
FROM results.target_comparator tc
INNER JOIN results.result AS r ON tc.target_comparator_id = r.target_comparator_id
INNER JOIN results.target_comparator_outcome AS tco ON tco.target_comparator_id = r.target_comparator_id
    AND tco.outcome_id = r.outcome_id
INNER JOIN results.diagnostics_summary AS unblind ON r.analysis_id = unblind.analysis_id
	AND r.target_comparator_id = unblind.target_comparator_id
	AND r.outcome_id = unblind.outcome_id
	AND r.database_id = unblind.database_id
INNER JOIN results.database_meta_data AS db ON db.database_id = r.database_id
INNER JOIN results.cohort_definition AS c1 ON c1.cohort_definition_id = tc.target_id
INNER JOIN results.cohort_definition AS c2 ON c2.cohort_definition_id = tc.comparator_id
INNER JOIN results.cohort_definition AS c3 ON c3.cohort_definition_id = r.outcome_id
LEFT JOIN results.cohort_definition AS c4 ON c4.cohort_definition_id = tc.nesting_cohort_id
INNER JOIN results.analysis AS a ON a.analysis_id = r.analysis_id
WHERE tco.outcome_of_interest = 1 
;

-- ---- sql_server/estimation/getCmDiagnosticsDataV5.sql ----
SELECT DISTINCT dmd.cdm_source_abbreviation database_name
	,dmd.database_id
	,cma.analysis_id
	,cma.description
	,cgcd1.cohort_name target_name
	,cmds.target_id
	,cgcd2.cohort_name comparator_name
	,cmds.comparator_id
	,NULL AS indication_name
	,0 AS indication_id
	,cgcd3.cohort_name outcome_name
	,cmds.outcome_id
	,cmds.max_sdm
	,NULL AS sdm_family_wise_min_p
	,cmds.shared_max_sdm
	,NULL AS shared_sdm_family_wise_min_p
	,cmds.equipoise
	,cmds.mdrr
	,cmds.attrition_fraction
	,cmds.ease
	,cmds.balance_diagnostic
	,cmds.shared_balance_diagnostic
	,-- added back
	cmds.equipoise_diagnostic
	,cmds.mdrr_diagnostic
	,cmds.attrition_diagnostic
	,cmds.ease_diagnostic
	,cmds.unblind_for_evidence_synthesis
	,cmds.unblind
FROM results.diagnostics_summary cmds
INNER JOIN results.analysis cma ON cmds.analysis_id = cma.analysis_id
INNER JOIN results.database_meta_data dmd ON dmd.database_id = cmds.database_id
INNER JOIN results.cohort_definition cgcd1 ON cmds.target_id = cgcd1.cohort_definition_id
INNER JOIN results.cohort_definition cgcd2 ON cmds.comparator_id = cgcd2.cohort_definition_id
INNER JOIN results.cohort_definition cgcd3 ON cmds.outcome_id = cgcd3.cohort_definition_id
WHERE cmds.database_id IS NOT NULL     ;

-- ---- sql_server/estimation/getCmDiagnosticsDataV6.sql ----
SELECT DISTINCT dmd.cdm_source_abbreviation database_name
	,dmd.database_id
	,cma.analysis_id
	,cma.description
	,cgcd1.cohort_name target_name
	,tc.target_id
	,cgcd2.cohort_name comparator_name
	,tc.comparator_id
	,cgcd4.cohort_name indication_name
	,COALESCE(tc.nesting_cohort_id,0) indication_id
	,cgcd3.cohort_name outcome_name
	,cmds.outcome_id
	,cmds.max_sdm
	,cmds.sdm_family_wise_min_p
	,cmds.shared_max_sdm
	,cmds.shared_sdm_family_wise_min_p
	,cmds.equipoise
	,cmds.mdrr
	,cmds.attrition_fraction
	,cmds.ease
	,cmds.balance_diagnostic
	,cmds.shared_balance_diagnostic
	,-- added back
	cmds.equipoise_diagnostic
	,cmds.mdrr_diagnostic
	,cmds.attrition_diagnostic
	,cmds.ease_diagnostic
	,cmds.unblind_for_evidence_synthesis
	,cmds.unblind
FROM results.diagnostics_summary cmds
INNER JOIN results.analysis cma ON cmds.analysis_id = cma.analysis_id
INNER JOIN results.database_meta_data dmd ON dmd.database_id = cmds.database_id
INNER JOIN results.target_comparator tc ON tc.target_comparator_id = cmds.target_comparator_id
INNER JOIN results.cohort_definition cgcd1 ON tc.target_id = cgcd1.cohort_definition_id
INNER JOIN results.cohort_definition cgcd2 ON tc.comparator_id = cgcd2.cohort_definition_id
INNER JOIN results.cohort_definition cgcd3 ON cmds.outcome_id = cgcd3.cohort_definition_id
LEFT JOIN results.cohort_definition cgcd4 ON tc.nesting_cohort_id = cgcd4.cohort_definition_id
WHERE cmds.database_id IS NOT NULL 
;

-- ---- sql_server/estimation/getCmMetaEstimationV5.sql ----
SELECT ev.evidence_synthesis_description AS database_name
	,r.analysis_id
	,a.description
	,c1.cohort_name AS target_name
	,r.target_id
	,c2.cohort_name AS comparator_name
	,r.comparator_id
	,NULL AS indication_name
	,0 AS indication_id
	,c3.cohort_name AS outcome_name
	,r.outcome_id
	,r.calibrated_rr
	,CAST(r.calibrated_ci_95_lb AS DOUBLE PRECISION)
	,CAST(r.calibrated_ci_95_ub AS DOUBLE PRECISION)
	,CAST(r.calibrated_p AS DOUBLE PRECISION)
	, r.calibrated_log_rr
	,r.calibrated_se_log_rr
	,r.target_subjects
	,r.comparator_subjects
	,r.target_days
	,r.comparator_days
	,r.target_outcomes
	,r.comparator_outcomes
	,unblind.unblind
	,r.n_databases
	,NULL as pi_95_lb
	,NULL as pi_95_ub
	,CAST(NULL AS DOUBLE PRECISION) as calibrated_pi_95_lb
	,CAST(NULL AS DOUBLE PRECISION) as calibrated_pi_95_ub
	,unblind.tau
	,unblind.i_2
FROM results.cm_result AS r
INNER JOIN results.target_comparator_outcome AS tco ON r.target_id = tco.target_id
	AND r.comparator_id = tco.comparator_id
	AND r.outcome_id = tco.outcome_id
INNER JOIN results.cm_diagnostics_summary AS unblind ON r.analysis_id = unblind.analysis_id
	AND r.target_id = unblind.target_id
	AND r.comparator_id = unblind.comparator_id
	AND r.outcome_id = unblind.outcome_id
INNER JOIN results.cohort_definition AS c1 ON c1.cohort_definition_id = r.target_id
INNER JOIN results.cohort_definition AS c2 ON c2.cohort_definition_id = r.comparator_id
INNER JOIN results.cohort_definition AS c3 ON c3.cohort_definition_id = r.outcome_id
INNER JOIN results.analysis AS a ON a.analysis_id = r.analysis_id
INNER JOIN results.analysis AS ev ON ev.evidence_synthesis_analysis_id = r.evidence_synthesis_analysis_id
WHERE r.calibrated_rr != 0
	AND tco.outcome_of_interest = 1
	AND unblind.unblind = 1   ;

-- ---- sql_server/estimation/getCmMetaEstimationV6.sql ----
SELECT ev.evidence_synthesis_description AS database_name
	,r.analysis_id
	,a.description
	,c1.cohort_name AS target_name
	,tc.target_id
	,c2.cohort_name AS comparator_name
	,tc.comparator_id
	,c4.cohort_name AS indication_name
	,COALESCE(tc.nesting_cohort_id,0) AS indication_id
	,c3.cohort_name AS outcome_name
	,r.outcome_id
	,CASE WHEN unblind.unblind = 1 THEN r.calibrated_rr ELSE NULL END calibrated_rr
	,CASE WHEN unblind.unblind = 1 THEN r.calibrated_ci_95_lb ELSE NULL END calibrated_ci_95_lb
	,CASE WHEN unblind.unblind = 1 THEN r.calibrated_ci_95_ub ELSE NULL END calibrated_ci_95_ub
	,CASE WHEN unblind.unblind = 1 THEN r.calibrated_p ELSE NULL END calibrated_p
	,CASE WHEN unblind.unblind = 1 THEN r.calibrated_log_rr ELSE NULL END calibrated_log_rr
	,CASE WHEN unblind.unblind = 1 THEN r.calibrated_se_log_rr ELSE NULL END calibrated_se_log_rr
	,CASE WHEN unblind.unblind = 1 THEN r.target_subjects ELSE NULL END target_subjects
	,CASE WHEN unblind.unblind = 1 THEN r.comparator_subjects ELSE NULL END comparator_subjects
	,CASE WHEN unblind.unblind = 1 THEN r.target_days ELSE NULL END target_days
	,CASE WHEN unblind.unblind = 1 THEN r.comparator_days ELSE NULL END comparator_days
	,CASE WHEN unblind.unblind = 1 THEN r.target_outcomes ELSE NULL END target_outcomes
	,CASE WHEN unblind.unblind = 1 THEN r.comparator_outcomes ELSE NULL END comparator_outcomes
	,unblind.unblind
	,r.n_databases
	,CASE WHEN unblind.unblind = 1 THEN r.pi_95_lb ELSE NULL END pi_95_lb
	,CASE WHEN unblind.unblind = 1 THEN r.pi_95_ub ELSE NULL END pi_95_ub
	,CASE WHEN unblind.unblind = 1 THEN r.calibrated_pi_95_lb ELSE NULL END calibrated_pi_95_lb
	,CASE WHEN unblind.unblind = 1 THEN r.calibrated_pi_95_ub ELSE NULL END calibrated_pi_95_ub
	,unblind.tau
	,unblind.i_2
FROM results.cm_result AS r
INNER JOIN results.target_comparator AS tc ON r.target_comparator_id = tc.target_comparator_id
INNER JOIN results.target_comparator_outcome AS tco ON r.target_comparator_id = tco.target_comparator_id
	AND r.outcome_id = tco.outcome_id
INNER JOIN results.cm_diagnostics_summary AS unblind ON r.analysis_id = unblind.analysis_id
	AND r.target_comparator_id = unblind.target_comparator_id
	AND r.outcome_id = unblind.outcome_id
INNER JOIN results.cohort_definition AS c1 ON c1.cohort_definition_id = tc.target_id
INNER JOIN results.cohort_definition AS c2 ON c2.cohort_definition_id = tc.comparator_id
INNER JOIN results.cohort_definition AS c3 ON c3.cohort_definition_id = r.outcome_id
LEFT JOIN results.cohort_definition AS c4 ON c4.cohort_definition_id = tc.nesting_cohort_id
INNER JOIN results.analysis AS a ON a.analysis_id = r.analysis_id
INNER JOIN results.analysis AS ev ON ev.evidence_synthesis_analysis_id = r.evidence_synthesis_analysis_id
WHERE r.calibrated_rr != 0
	AND tco.outcome_of_interest = 1
	;

-- ---- sql_server/estimation/getCmNegativeControlEstimatesV5.sql ----
--FALSE
--@indication_id
SELECT cmr.*
	,cmtco.true_effect_size effect_size
	,ds.ease
FROM results.result cmr
INNER JOIN results.target_comparator_outcome cmtco ON cmr.target_id = cmtco.target_id
	AND cmr.comparator_id = cmtco.comparator_id
	AND cmr.outcome_id = cmtco.outcome_id
INNER JOIN results.diagnostics_summary ds ON ds.target_id = cmr.target_id
	AND ds.comparator_id = cmr.comparator_id
	AND ds.analysis_id = cmr.analysis_id
	AND ds.database_id = cmr.database_id
	AND ds.outcome_id = cmr.outcome_id
WHERE cmtco.outcome_of_interest != 1     ;

-- ---- sql_server/estimation/getCmNegativeControlEstimatesV6.sql ----
SELECT cmr.*
	,cmtco.true_effect_size effect_size
	,ds.ease
FROM results.result cmr
INNER JOIN results.target_comparator tc ON cmr.target_comparator_id = tc.target_comparator_id
INNER JOIN results.target_comparator_outcome cmtco ON cmr.target_comparator_id = cmtco.target_comparator_id
	AND cmr.outcome_id = cmtco.outcome_id
INNER JOIN results.diagnostics_summary ds ON ds.target_comparator_id = cmr.target_comparator_id
	AND ds.analysis_id = cmr.analysis_id
	AND ds.database_id = cmr.database_id
	AND ds.outcome_id = cmr.outcome_id
WHERE cmtco.outcome_of_interest != 1 
;

-- ---- sql_server/estimation/getCmOutcomesV5.sql ----
SELECT DISTINCT cd.cohort_name
	,cr.outcome_id AS cohort_definition_id
	,'cohortMethod' AS type
	,1 AS value
FROM results.result AS cr
INNER JOIN results.target_comparator_outcome AS tco ON cr.target_id = tco.target_id
	AND cr.comparator_id = tco.comparator_id
	AND cr.outcome_id = tco.outcome_id
INNER JOIN results.cohort_definition cd ON cr.outcome_id = cd.cohort_definition_id
WHERE tco.outcome_of_interest = 1 ;

-- ---- sql_server/estimation/getCmOutcomesV6.sql ----
SELECT DISTINCT cd.cohort_name
	,tco.outcome_id AS cohort_definition_id
	,'cohortMethod' AS type
	,1 AS value
FROM results.target_comparator AS tc
INNER JOIN results.target_comparator_outcome AS tco ON tc.target_comparator_id = tco.target_comparator_id
INNER JOIN results.cohort_definition cd ON tco.outcome_id = cd.cohort_definition_id
WHERE tco.outcome_of_interest = 1 ;

-- ---- sql_server/estimation/getCmPropensityModelV5.sql ----
--FALSE
--@indication_id
SELECT cmc.covariate_id
	,cmc.covariate_name
	,cmpm.coefficient
FROM (
	SELECT covariate_id
		,covariate_name
	FROM results.covariate
	WHERE analysis_id = 1
		AND database_id = '1'
	UNION
	SELECT 0 AS covariate_id
		,'intercept' AS covariate_name
	) cmc
JOIN results.propensity_model cmpm ON cmc.covariate_id = cmpm.covariate_id
WHERE cmpm.target_id = 1
	AND cmpm.comparator_id = @comparator_id
	AND cmpm.analysis_id = 1
	AND cmpm.database_id = '1';

-- ---- sql_server/estimation/getCmPropensityModelV6.sql ----
SELECT cmc.covariate_id
	,cmc.covariate_name
	,cmpm.coefficient
FROM (
	SELECT covariate_id
		,covariate_name
	FROM results.covariate
	WHERE analysis_id = 1
		AND database_id = '1'
	UNION
	SELECT 0 AS covariate_id
		,'intercept' AS covariate_name
	) cmc
JOIN results.propensity_model cmpm ON cmc.covariate_id = cmpm.covariate_id
JOIN results.target_comparator tc ON tc.target_comparator_id = cmpm.target_comparator_id
WHERE tc.target_id = 1
	AND tc.comparator_id = @comparator_id 
	AND cmpm.analysis_id = 1
	AND cmpm.database_id = '1';

-- ---- sql_server/estimation/getCmTableV5.sql ----
--FALSE
--@indication_id
SELECT dmd.cdm_source_abbreviation database_name
	,a.description AS analysis_description
	,c1.cohort_name AS target_name
	,c2.cohort_name AS comparator_name
	,NULL AS nesting_name
	,  tab.*
FROM results.@table AS tab 
INNER JOIN results.cohort_definition AS c1 ON c1.cohort_definition_id = tab.target_id
INNER JOIN results.cohort_definition AS c2 ON c2.cohort_definition_id = tab.comparator_id 
INNER JOIN results.analysis AS a ON a.analysis_id = tab.analysis_id
INNER JOIN results.database_meta_data AS dmd ON dmd.database_id = tab.database_id
WHERE 1 = 1  
;

-- ---- sql_server/estimation/getCmTableV6.sql ----
SELECT dmd.cdm_source_abbreviation database_name
	,a.description AS analysis_description
	,c1.cohort_name AS target_name
	,c2.cohort_name AS comparator_name
	,c4.cohort_name AS nesting_name
	,  tab.*
FROM results.@table AS tab
INNER JOIN results.target_comparator tc 
ON tc.target_comparator_id = tab.target_comparator_id 
INNER JOIN results.cohort_definition AS c1 ON c1.cohort_definition_id = tc.target_id
INNER JOIN results.cohort_definition AS c2 ON c2.cohort_definition_id = tc.comparator_id 
LEFT JOIN results.cohort_definition AS c4 ON c4.cohort_definition_id = tc.nesting_cohort_id
INNER JOIN results.analysis AS a ON a.analysis_id = tab.analysis_id
INNER JOIN results.database_meta_data AS dmd ON dmd.database_id = tab.database_id
WHERE 1 = 1 
;

-- ---- sql_server/estimation/getCmTargetsV5.sql ----
SELECT DISTINCT cd.cohort_name
	,cr.target_id AS cohort_definition_id
	,'cohortMethod' AS type
	,1 AS value
FROM results.result AS cr
INNER JOIN results.cohort_definition cd ON cr.target_id = cd.cohort_definition_id;

-- ---- sql_server/estimation/getCmTargetsV6.sql ----
SELECT DISTINCT t.cohort_name
	,tc.target_id AS cohort_definition_id
	,'cohortMethod' AS type
	,1 AS value
FROM results.target_comparator AS tc
INNER JOIN results.cohort_definition t 
ON tc.target_id = t.cohort_definition_id;

-- ---- sql_server/estimation/getSccsMetaEstimationV0.sql ----
SELECT 
  d.cdm_source_abbreviation as database_name,
  d.database_id as database_id,
  a.analysis_id,
  a.description,
  c2.cohort_name as target_name,
  cov.era_id as target_id,
  c.cohort_name as outcome_name,
  eos.outcome_id,
  cg3.cohort_name as indication_name,
  eos.nesting_cohort_id as indication_id,
  cov.covariate_name,
  NULL as time_stability_p,
  NULL as time_stability_diagnostic,
  NULL as event_exposure_lb,
  NULL as event_exposure_ub,
  NULL as event_exposure_diagnostic,
  NULL as event_observation_lb,
  NULL as event_observation_ub,
  NULL as event_observation_diagnostic,
  NULL as rare_outcome_prevalence,
  NULL as rare_outcome_diagnostic,
  ds.ease,
  ds.ease_diagnostic,
  ds.mdrr,
  ds.mdrr_diagnostic,
  ds.unblind,
  ds.unblind_for_evidence_synthesis,
  ds.time_trend_p,
  ds.pre_exposure_p,
  ds.time_trend_diagnostic,
  ds.pre_exposure_diagnostic
  FROM results.diagnostics_summary ds
  INNER JOIN results.exposures_outcome_set eos
  ON ds.exposures_outcome_set_id = eos.exposures_outcome_set_id
  INNER JOIN results.cohort_definition AS c
  ON c.cohort_definition_id = eos.outcome_id
  INNER JOIN results.database_meta_data d
  ON d.database_id = ds.database_id
  INNER JOIN results.analysis a
  ON a.analysis_id = ds.analysis_id
  INNER JOIN results.covariate cov
  ON cov.covariate_id = ds.covariate_id
  AND cov.exposures_outcome_set_id = ds.exposures_outcome_set_id 
  AND cov.analysis_id = ds.analysis_id 
  AND cov.database_id = ds.database_id
  INNER JOIN results.cohort_definition AS c2
  ON cov.era_id = c2.cohort_definition_id
  LEFT JOIN results.cohort_definition AS cg3
  ON eos.nesting_cohort_id = cg3.cohort_definition_id
   WHERE 1 = 1
  ;

-- ---- sql_server/estimation/getSccsMetaEstimationV6_1_4.sql ----
SELECT 
  d.cdm_source_abbreviation as database_name,
  d.database_id as database_id,
  a.analysis_id,
  a.description,
  c2.cohort_name as target_name,
  cov.era_id as target_id,
  c.cohort_name as outcome_name,
  eos.outcome_id,
  cg3.cohort_name as indication_name,
  eos.nesting_cohort_id as indication_id,
  cov.covariate_name,
  ds.time_stability_p,
  ds.time_stability_diagnostic,
  ds.event_exposure_lb,
  ds.event_exposure_ub,
  ds.event_exposure_diagnostic,
  ds.event_observation_lb,
  ds.event_observation_ub,
  ds.event_observation_diagnostic,
  ds.rare_outcome_prevalence,
  ds.rare_outcome_diagnostic,
  ds.ease,
  ds.ease_diagnostic,
  ds.mdrr,
  ds.mdrr_diagnostic,
  ds.unblind,
  ds.unblind_for_evidence_synthesis,
  ds.time_trend_p,
  ds.pre_exposure_p,
  ds.time_trend_diagnostic,
  ds.pre_exposure_diagnostic
  FROM results.diagnostics_summary ds
  INNER JOIN results.exposures_outcome_set eos
  ON ds.exposures_outcome_set_id = eos.exposures_outcome_set_id
  INNER JOIN results.cohort_definition AS c
  ON c.cohort_definition_id = eos.outcome_id
  INNER JOIN results.database_meta_data d
  ON d.database_id = ds.database_id
  INNER JOIN results.analysis a
  ON a.analysis_id = ds.analysis_id
  INNER JOIN results.covariate cov
  ON cov.covariate_id = ds.covariate_id
  AND cov.exposures_outcome_set_id = ds.exposures_outcome_set_id 
  AND cov.analysis_id = ds.analysis_id 
  AND cov.database_id = ds.database_id
  INNER JOIN results.cohort_definition AS c2
  ON cov.era_id = c2.cohort_definition_id
  LEFT JOIN results.cohort_definition AS cg3
  ON eos.nesting_cohort_id = cg3.cohort_definition_id
   WHERE 1 = 1
  ;

-- ---- sql_server/estimation/indexesSccsV0.sql ----
CREATE INDEX IF NOT EXISTS sccs_get_target_index_covariate ON results.covariate(exposures_outcome_set_id, database_id, analysis_id, covariate_id, era_id);
ANALYZE results.covariate;
CREATE INDEX IF NOT EXISTS sccs_get_target_index ON results.result(exposures_outcome_set_id, database_id, analysis_id, covariate_id);
ANALYZE results.result;
