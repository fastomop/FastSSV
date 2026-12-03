-- Combined Characterization SQL (29 files from output/rendered_pg/Characterization/inst/sql)

-- ---- sql_server/CaseCohorts.sql ----
-- PER Setting (newt, outcome, outcome washout, tar)
-- 1) get all the people with the outcome in TAR
DROP TABLE IF EXISTS characterization_cases;
-- cases (first outcome date)
CREATE TEMP TABLE characterization_cases
AS
SELECT
case_settings.characterization_case_id as cohort_definition_id,
t.row_id,
t.subject_id,
t.cohort_start_date,
t.cohort_end_date,
MIN(o.cohort_start_date) AS outcome_start_date,
MIN(o.cohort_end_date) AS outcome_end_date,
t.cohort_definition_id AS characterization_target_id,
o.cohort_definition_id AS outcome_cohort_id,
t.observation_period_start_date,
t.observation_period_end_date
FROM
results.@characterization_table t
INNER JOIN
( SELECT *,
  -- NOTE this does not consider observation period
  -- and no outcome erification if done currently
  COALESCE((CAST(cohort_start_date AS DATE) - CAST(MAX(cohort_end_date) OVER (PARTITION BY subject_id, cohort_definition_id ORDER BY cohort_start_date ASC ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS DATE)),(@outcome_washout+1)) AS outcome_washout_time
  FROM FALSE_schema.cohort
  WHERE cohort_definition_id IN (@outcome_cohort_ids)
) o
ON t.subject_id = o.subject_id
INNER JOIN
(SELECT * FROM results.@case_settings_table
 WHERE outcome_washout_days = @outcome_washout
 AND risk_window_start = @risk_window_start
 AND risk_window_end = @risk_window_end
 AND start_anchor = '@start_anchor'
 AND end_anchor = '@end_anchor'
) case_settings
ON t.cohort_definition_id = case_settings.characterization_target_id
AND o.cohort_definition_id = case_settings.outcome_id
WHERE case_settings.characterization_target_id IN (@characterization_target_ids)
AND o.outcome_washout_time > @outcome_washout
AND o.cohort_start_date >= t.observation_period_start_date
AND o.cohort_start_date <= t.observation_period_end_date
-- outcome starts before TAR end
AND o.cohort_start_date <= (t.@end_anchor_date + @risk_window_end*INTERVAL'1 day')
-- outcome starts after TAR start
AND o.cohort_start_date >= (t.@start_anchor_date + @risk_window_start*INTERVAL'1 day')
-- make sure to only get first outcome date during TAR
GROUP BY
case_settings.characterization_case_id,
t.row_id,
t.subject_id,
t.cohort_start_date,
t.cohort_end_date,
t.cohort_definition_id,
o.cohort_definition_id,
t.observation_period_start_date,
t.observation_period_end_date
;
ANALYZE characterization_cases
;
-- add case count table
DELETE FROM results.@case_count_table
WHERE cohort_type = 'Cases'
AND characterization_case_id in
(SELECT DISTINCT cohort_definition_id FROM characterization_cases);
INSERT INTO results.@case_count_table(
characterization_case_id, cohort_type, n_events, n_people
)
SELECT
CAST(cohort_definition_id as BIGINT),
'Cases',
count(*),
count(distinct subject_id)
FROM characterization_cases
GROUP BY
CAST(cohort_definition_id as BIGINT)
;
-- clean up
DROP TABLE IF EXISTS characterization_cases;

-- ---- sql_server/CaseSeriesBinaryExtraction.sql ----
SELECT * FROM
(
SELECT
FLOOR(cohort_definition_id/10) as characterization_case_id,
covariate_id,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 3 THEN sum_value
  ELSE 0
END
) AS before_sum_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 3 THEN average_value
  ELSE 0
END
) AS before_average_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 4 THEN sum_value
  ELSE 0
END
) AS during_sum_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 4 THEN average_value
  ELSE 0
END
) AS during_average_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 5 THEN sum_value
  ELSE 0
END
) AS after_sum_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 5 THEN average_value
  ELSE 0
END
) AS after_average_value
FROM @characterization_fe_table
where cohort_definition_id in (-1s)
GROUP BY
FLOOR(cohort_definition_id/10),
covariate_id
) main_table
WHERE (before_sum_value + during_sum_value + after_sum_value) >= @min_count
AND (COALESCE(before_average_value,0) >= @min_characterization_mean
     OR
     COALESCE(during_average_value,0) >= @min_characterization_mean
     OR
     COALESCE(after_average_value,0) >= @min_characterization_mean
     )
;

-- ---- sql_server/CaseSeriesContinuousExtraction.sql ----
SELECT * FROM
(
SELECT
FLOOR(cohort_definition_id/10) as characterization_case_id,
covariate_id,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 3 THEN count_value
  ELSE 0
END
) AS before_count_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 3 THEN average_value
  ELSE 0
END
) AS before_average_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 3 THEN min_value
  ELSE 0
END
) AS before_min_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 3 THEN max_value
  ELSE 0
END
) AS before_max_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 3 THEN median_value
  ELSE 0
END
) AS before_median_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 3 THEN standard_deviation
  ELSE 0
END
) AS before_standard_deviation,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 3 THEN p10_value
  ELSE 0
END
) AS before_p10_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 3 THEN p25_value
  ELSE 0
END
) AS before_p25_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 3 THEN p75_value
  ELSE 0
END
) AS before_p75_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 3 THEN p90_value
  ELSE 0
END
) AS before_p90_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 4 THEN count_value
  ELSE 0
END
) AS during_count_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 4 THEN average_value
  ELSE 0
END
) AS during_average_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 4 THEN min_value
  ELSE 0
END
) AS during_min_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 4 THEN max_value
  ELSE 0
END
) AS during_max_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 4 THEN median_value
  ELSE 0
END
) AS during_median_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 4 THEN standard_deviation
  ELSE 0
END
) AS during_standard_deviation,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 4 THEN p10_value
  ELSE 0
END
) AS during_p10_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 4 THEN p25_value
  ELSE 0
END
) AS during_p25_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 4 THEN p75_value
  ELSE 0
END
) AS during_p75_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 4 THEN p90_value
  ELSE 0
END
) AS during_p90_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 5 THEN count_value
  ELSE 0
END
) AS after_count_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 5 THEN average_value
  ELSE 0
END
) AS after_average_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 5 THEN min_value
  ELSE 0
END
) AS after_min_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 5 THEN max_value
  ELSE 0
END
) AS after_max_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 5 THEN median_value
  ELSE 0
END
) AS after_median_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 5 THEN standard_deviation
  ELSE 0
END
) AS after_standard_deviation,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 5 THEN p10_value
  ELSE 0
END
) AS after_p10_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 5 THEN p25_value
  ELSE 0
END
) AS after_p25_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 5 THEN p75_value
  ELSE 0
END
) AS after_p75_value,
MAX(
CASE
  WHEN (cohort_definition_id - FLOOR(cohort_definition_id/10)*10) = 5 THEN p90_value
  ELSE 0
END
) AS after_p90_value
FROM @characterization_fe_table
where cohort_definition_id in (-1s)
GROUP BY
FLOOR(cohort_definition_id/10),
covariate_id
) main_table
WHERE (before_count_value + during_count_value + after_count_value) >= @min_count
;

-- ---- sql_server/ConceptCountsDuring.sql ----
-- adding line below to prevent warnings
DROP TABLE IF EXISTS fake;
CREATE TEMP TABLE fake 
AS
SELECT
'row_id' as cname 
FROM
cdm.condition_occurrence WHERE 1 = 0;
ANALYZE fake ;
-- Feature construction
CREATE TEMP TABLE cov -- #concept_count_data ?
AS
SELECT
CAST(1000 + 1 AS BIGINT) AS covariate_id,
	row_id,
	concept_count AS covariate_value
FROM
(
	SELECT
		cohort_definition_id,
		subject_id,
		cohort_start_date,
		COUNT(*) AS concept_count
	FROM cohort cohort
	INNER JOIN cdm.condition_occurrence
		ON cohort.subject_id = condition_occurrence.person_id
	WHERE @domain_start_date <= (cohort.cohort_end_date + 0*INTERVAL'1 day')
		AND @domain_end_date >= (cohort.cohort_start_date + 0*INTERVAL'1 day')
		AND @domain_concept_id != 0
		AND @domain_concept_id NOT IN (SELECT id FROM @excluded_concept_table)
		AND @domain_concept_id IN (SELECT id FROM @included_concept_table)
	GROUP BY
		cohort_definition_id,
		subject_id,
		cohort_start_date
	) raw_data;
ANALYZE cov -- #concept_count_data ?
;
CREATE TEMP TABLE concept_count_stats
AS
WITH t1  AS (
	SELECT cohort_definition_id,
		COUNT(*) AS cnt
	FROM cohort
	GROUP BY cohort_definition_id
	),
t2 AS (
	SELECT cohort_definition_id,
		COUNT(*) AS cnt,
		MIN(concept_count) AS min_concept_count,
		MAX(concept_count) AS max_concept_count,
		SUM(CAST(concept_count AS BIGINT)) AS sum_concept_count,
		SUM(CAST(concept_count AS BIGINT) * CAST(concept_count AS BIGINT)) AS squared_concept_count
	FROM concept_count_data
	GROUP BY cohort_definition_id
	)
 SELECT
t1.cohort_definition_id,
	CASE WHEN t2.cnt = t1.cnt THEN t2.min_concept_count ELSE 0 END AS min_value,
	t2.max_concept_count AS max_value,
	CAST(t2.sum_concept_count / (1.0 * t1.cnt) AS NUMERIC) AS average_value,
	CAST(CASE
		WHEN t2.cnt = 1 THEN 0
		ELSE SQRT((1.0 * t2.cnt*t2.squared_concept_count - 1.0 * t2.sum_concept_count*t2.sum_concept_count) / (1.0 * t2.cnt*(1.0 * t2.cnt - 1)))
	END AS NUMERIC) AS standard_deviation,
	t2.cnt AS count_value,
	t1.cnt - t2.cnt AS count_no_value,
	t1.cnt AS population_size
FROM
t1
INNER JOIN t2
	ON t1.cohort_definition_id = t2.cohort_definition_id;
ANALYZE concept_count_stats
;
CREATE TEMP TABLE concept_count_prep
AS
SELECT
cohort_definition_id,
	concept_count,
	COUNT(*) AS total,
	ROW_NUMBER() OVER (PARTITION BY cohort_definition_id ORDER BY concept_count) AS rn
FROM
concept_count_data
GROUP BY cohort_definition_id,
	concept_count;
ANALYZE concept_count_prep
;
CREATE TEMP TABLE concept_count_prep2
AS
SELECT
s.cohort_definition_id,
	s.concept_count,
	SUM(p.total) AS accumulated
FROM
concept_count_prep s
INNER JOIN concept_count_prep p
	ON p.rn <= s.rn
		AND p.cohort_definition_id = s.cohort_definition_id
GROUP BY s.cohort_definition_id,
	s.concept_count;
ANALYZE concept_count_prep2
;
CREATE TEMP TABLE cov
AS
SELECT
CAST(1000 + 1 AS BIGINT) AS covariate_id,
	o.cohort_definition_id,
	o.count_value,
	o.min_value,
	o.max_value,
	CAST(o.average_value AS NUMERIC) average_value,
	CAST(o.standard_deviation AS NUMERIC) standard_deviation,
	CASE
		WHEN .50 * o.population_size < count_no_value THEN 0
		ELSE MIN(CASE WHEN p.accumulated + count_no_value >= .50 * o.population_size THEN concept_count	END)
		END AS median_value,
	CASE
		WHEN .10 * o.population_size < count_no_value THEN 0
		ELSE MIN(CASE WHEN p.accumulated + count_no_value >= .10 * o.population_size THEN concept_count	END)
		END AS p10_value,
	CASE
		WHEN .25 * o.population_size < count_no_value THEN 0
		ELSE MIN(CASE WHEN p.accumulated + count_no_value >= .25 * o.population_size THEN concept_count	END)
		END AS p25_value,
	CASE
		WHEN .75 * o.population_size < count_no_value THEN 0
		ELSE MIN(CASE WHEN p.accumulated + count_no_value >= .75 * o.population_size THEN concept_count	END)
		END AS p75_value,
	CASE
		WHEN .90 * o.population_size < count_no_value THEN 0
		ELSE MIN(CASE WHEN p.accumulated + count_no_value >= .90 * o.population_size THEN concept_count	END)
		END AS p90_value
FROM
concept_count_prep2 p
CROSS JOIN concept_count_stats o
WHERE 1000 + 1 IN (SELECT id FROM FALSE)
GROUP BY o.cohort_definition_id,
	o.count_value,
	o.count_no_value,
	o.min_value,
	o.max_value,
	o.average_value,
	o.standard_deviation,
	o.population_size;
ANALYZE cov
;
TRUNCATE TABLE concept_count_data;
DROP TABLE concept_count_data;
TRUNCATE TABLE concept_count_stats;
DROP TABLE concept_count_stats;
TRUNCATE TABLE concept_count_prep;
DROP TABLE concept_count_prep;
TRUNCATE TABLE concept_count_prep2;
DROP TABLE concept_count_prep2;
-- Reference construction
INSERT INTO cov_ref (
	covariate_id,
	covariate_name,
	analysis_id,
	concept_id
	)
SELECT covariate_id,
	CAST('condition_occurrence concept count during day cohort start through cohort end concept_count relative to index' AS VARCHAR(512)) AS covariate_name,
	1 AS analysis_id,
	0 AS concept_id
FROM (
	SELECT DISTINCT covariate_id
	FROM cov
	) t1
;
INSERT INTO analysis_ref (
	analysis_id,
	analysis_name,
	domain_id,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	CAST('N' AS VARCHAR(1)) AS is_binary,
	CAST('Y' AS VARCHAR(1)) AS missing_means_zero;

-- ---- sql_server/CreateTargetCohortTable.sql ----
DROP TABLE IF EXISTS results.@characterization_table;
CREATE TABLE results.@characterization_table(
cohort_definition_id BIGINT,
row_id BIGINT,
subject_id BIGINT,
cohort_start_date DATE,
cohort_end_date DATE,
observation_period_start_date DATE,
observation_period_end_date DATE,
char_type VARCHAR(20)
);
DROP TABLE IF EXISTS results.@target_attrition_table;
CREATE TABLE results.@target_attrition_table(
characterization_target_id BIGINT,
attr_order INT,
attr_reason VARCHAR(200),
n_events BIGINT,
n_people BIGINT
);
DROP TABLE IF EXISTS results.@case_attrition_table;
CREATE TABLE results.@case_attrition_table(
characterization_case_id BIGINT,
attr_order INT,
attr_reason VARCHAR(200),
n_events BIGINT,
n_people BIGINT
);
-- count tables
DROP TABLE IF EXISTS results.@target_count_table;
CREATE TABLE results.@target_count_table(
characterization_target_id BIGINT,
n_events BIGINT,
n_people BIGINT
);
DROP TABLE IF EXISTS results.@case_count_table;
CREATE TABLE results.@case_count_table(
characterization_case_id BIGINT,
cohort_type VARCHAR(10),
n_events BIGINT,
n_people BIGINT
);
-- outcome era table
DROP TABLE IF EXISTS results.@outcome_era_table;
CREATE TABLE results.@outcome_era_table(
cohort_definition_id BIGINT,
outcome_washout BIGINT,
subject_id BIGINT,
cohort_start_date DATE,
cohort_end_date DATE
);

-- ---- sql_server/DechallengeRechallenge.sql ----
DROP TABLE IF EXISTS target_cohort;
CREATE TEMP TABLE target_cohort
AS
SELECT
* 
FROM
results.@characterization_table
where cohort_definition_id in (@characterization_target_ids)
;
ANALYZE target_cohort
;
DROP TABLE IF EXISTS outcome_cohort;
CREATE TEMP TABLE outcome_cohort
AS
SELECT
* 
FROM
results.cohort
where cohort_definition_id in (@outcome_ids)
;
ANALYZE outcome_cohort
;
DROP TABLE IF EXISTS challenge;
CREATE TEMP TABLE challenge
AS
SELECT
'@database_id' as database_id,
@dechallenge_stop_interval as dechallenge_stop_interval,
@dechallenge_evaluation_window as dechallenge_evaluation_window,
target_cohort_definition_id as characterization_target_id, -- renamed
outcome_cohort_definition_id,
num_exposure_eras,
num_persons_exposed,
num_cases,
dechallenge_attempt,
dechallenge_fail,
dechallenge_success,
rechallenge_attempt,
rechallenge_fail,
rechallenge_success,
case when num_cases > 0 then 1.0*dechallenge_attempt / num_cases else null end as pct_dechallenge_attempt,
case when dechallenge_attempt > 0 then 1.0*dechallenge_success / dechallenge_attempt else null end as pct_dechallenge_success,
case when dechallenge_attempt > 0 then 1.0*dechallenge_fail / dechallenge_attempt else null end as pct_dechallenge_fail,
case when dechallenge_attempt > 0 then 1.0*rechallenge_attempt / dechallenge_attempt else null end as pct_rechallenge_attempt,
case when rechallenge_attempt > 0 then 1.0*rechallenge_success / rechallenge_attempt else null end as pct_rechallenge_success,
case when rechallenge_attempt > 0 then 1.0*rechallenge_fail / rechallenge_attempt else null end as pct_rechallenge_fail
FROM
(
	select cases.target_cohort_definition_id, cases.outcome_cohort_definition_id,
		exposures.num_exposure_eras,
		exposures.num_persons_exposed,
    cases.num_cases,
		case when dechallenge_attempt.num_cases_dechallenge_attempt is not null then dechallenge_attempt.num_cases_dechallenge_attempt else 0 end as dechallenge_attempt,
		case when dechallenge_fail.num_cases_dechallenge_fail is not null then dechallenge_fail.num_cases_dechallenge_fail else 0 end as dechallenge_fail,
		case when dechallenge_attempt.num_cases_dechallenge_attempt is not null then dechallenge_attempt.num_cases_dechallenge_attempt else 0 end - case when dechallenge_fail.num_cases_dechallenge_fail is not null then dechallenge_fail.num_cases_dechallenge_fail else 0 end as dechallenge_success,
		case when rechallenge_attempt.num_cases_rechallenge is not null then rechallenge_attempt.num_cases_rechallenge else 0 end as rechallenge_attempt,
		case when rechallenge_fail.num_cases_rechallenge is not null then rechallenge_fail.num_cases_rechallenge else 0 end as rechallenge_fail,
		case when rechallenge_attempt.num_cases_rechallenge is not null then rechallenge_attempt.num_cases_rechallenge else 0 end - case when rechallenge_fail.num_cases_rechallenge is not null then rechallenge_fail.num_cases_rechallenge else 0 end as rechallenge_success
from
	(
	   select cohort_definition_id, count(subject_id) as num_exposure_eras, count(distinct subject_id) as num_persons_exposed
	   from target_cohort
	   group by cohort_definition_id
	) exposures
	inner join
  (
  select
  target_cohort_definition_id,
  outcome_cohort_definition_id,
  sum(num_cases) as num_cases
  from
  (
	select dc1.cohort_definition_id as target_cohort_definition_id,
	io1.cohort_definition_id as outcome_cohort_definition_id,
	count(dc1.subject_id) as num_cases
	from target_cohort dc1
	inner join outcome_cohort io1
	on dc1.subject_id = io1.subject_id
	and io1.cohort_start_date > dc1.cohort_start_date  and io1.cohort_start_date <= dc1.cohort_end_date
	group by dc1.cohort_definition_id, io1.cohort_definition_id
	--union
	--select distinct
	--dc1_temp.cohort_definition_id as target_cohort_definition_id,
	--io1_temp.cohort_definition_id as outcome_cohort_definition_id,
	--0 as num_cases
	--from #target_cohort dc1_temp
	--cross join #outcome_cohort io1_temp
	) temp_cases
	group by
	target_cohort_definition_id,
  outcome_cohort_definition_id
	) cases
	on exposures.cohort_definition_id = cases.target_cohort_definition_id
	left join
	(
	select dc1.cohort_definition_id as target_cohort_definition_id, io1.cohort_definition_id as outcome_cohort_definition_id, count(distinct dc1.subject_id) as num_cases_dechallenge_attempt
	from target_cohort dc1
	inner join outcome_cohort io1
	on dc1.subject_id = io1.subject_id
	and io1.cohort_start_date > dc1.cohort_start_date and io1.cohort_start_date <= dc1.cohort_end_date
	and dc1.cohort_end_date <= (io1.cohort_start_date + @dechallenge_stop_interval*INTERVAL'1 day')
	group by dc1.cohort_definition_id, io1.cohort_definition_id
	) dechallenge_attempt
	on cases.target_cohort_definition_id = dechallenge_attempt.target_cohort_definition_id
	and cases.outcome_cohort_definition_id = dechallenge_attempt.outcome_cohort_definition_id
	left join
	(
	select dc1.cohort_definition_id as target_cohort_definition_id, io1.cohort_definition_id as outcome_cohort_definition_id, count(distinct dc1.subject_id) as num_cases_dechallenge_fail
	from target_cohort dc1
	inner join outcome_cohort io1
	on dc1.subject_id = io1.subject_id
	and io1.cohort_start_date > dc1.cohort_start_date and io1.cohort_start_date <= dc1.cohort_end_date
	and dc1.cohort_end_date <= (io1.cohort_start_date + @dechallenge_stop_interval*INTERVAL'1 day')
	inner join outcome_cohort ro1
	on dc1.subject_id = ro1.subject_id
	and io1.cohort_definition_id = ro1.cohort_definition_id
	and ro1.cohort_start_date > dc1.cohort_end_date
	and ro1.cohort_start_date <= (dc1.cohort_end_date + @dechallenge_evaluation_window*INTERVAL'1 day')
	group by dc1.cohort_definition_id, io1.cohort_definition_id
	) dechallenge_fail
	on cases.target_cohort_definition_id = dechallenge_fail.target_cohort_definition_id
	and cases.outcome_cohort_definition_id = dechallenge_fail.outcome_cohort_definition_id
	left join
	(
	select dc1.cohort_definition_id as target_cohort_definition_id, io1.cohort_definition_id as outcome_cohort_definition_id, count(distinct dc1.subject_id) as num_cases_rechallenge
	from target_cohort dc1
	inner join outcome_cohort  io1
	on dc1.subject_id = io1.subject_id
	and io1.cohort_start_date > dc1.cohort_start_date and io1.cohort_start_date <= dc1.cohort_end_date
	and dc1.cohort_end_date <= (io1.cohort_start_date + @dechallenge_stop_interval*INTERVAL'1 day')
	left join outcome_cohort ro0
	on dc1.subject_id = ro0.subject_id
	and io1.cohort_definition_id = ro0.cohort_definition_id
	and ro0.cohort_start_date > dc1.cohort_end_date
	and ro0.cohort_start_date <= (dc1.cohort_end_date + @dechallenge_evaluation_window*INTERVAL'1 day')
	inner join target_cohort de1
	on dc1.subject_id = de1.subject_id
	and dc1.cohort_definition_id = de1.cohort_definition_id
	and de1.cohort_start_date > (dc1.cohort_end_date + @dechallenge_evaluation_window*INTERVAL'1 day')
	where ro0.subject_id is null
	group by dc1.cohort_definition_id, io1.cohort_definition_id
	) rechallenge_attempt
	on cases.target_cohort_definition_id = rechallenge_attempt.target_cohort_definition_id
	and cases.outcome_cohort_definition_id = rechallenge_attempt.outcome_cohort_definition_id
	left join
	(
	select dc1.cohort_definition_id as target_cohort_definition_id, io1.cohort_definition_id as outcome_cohort_definition_id, count(distinct dc1.subject_id) as num_cases_rechallenge
	from target_cohort  dc1
	inner join outcome_cohort io1
	on dc1.subject_id = io1.subject_id
	and io1.cohort_start_date > dc1.cohort_start_date and io1.cohort_start_date <= dc1.cohort_end_date
	and dc1.cohort_end_date <= (io1.cohort_start_date + @dechallenge_stop_interval*INTERVAL'1 day')
	left join outcome_cohort ro0
	on dc1.subject_id = ro0.subject_id
	and io1.cohort_definition_id = ro0.cohort_definition_id
	and ro0.cohort_start_date > dc1.cohort_end_date
	and ro0.cohort_start_date <= (dc1.cohort_end_date + @dechallenge_evaluation_window*INTERVAL'1 day')
	inner join target_cohort de1
	on dc1.subject_id = de1.subject_id
	and dc1.cohort_definition_id = de1.cohort_definition_id
	and de1.cohort_start_date > (dc1.cohort_end_date + @dechallenge_evaluation_window*INTERVAL'1 day')
	inner join outcome_cohort ro1
	on de1.subject_id = ro1.subject_id
	and io1.cohort_definition_id = ro1.cohort_definition_id
	and ro1.cohort_start_date > de1.cohort_start_date
	and ro1.cohort_start_date <= de1.cohort_end_date
	where ro0.subject_id is null
	group by dc1.cohort_definition_id, io1.cohort_definition_id
	) rechallenge_fail
	on cases.target_cohort_definition_id = rechallenge_fail.target_cohort_definition_id
	and cases.outcome_cohort_definition_id = rechallenge_fail.outcome_cohort_definition_id
) t1
;
ANALYZE challenge
;

-- ---- sql_server/DomainConceptDuring.sql ----
-- adding lines below to prevent warning
DROP TABLE IF EXISTS fake;
CREATE TEMP TABLE fake 
AS
SELECT
'@domain_end_date' as cname 
FROM
cdm.condition_occurrence WHERE 1 = 0;
ANALYZE fake ;
-- Feature construction
CREATE TEMP TABLE cov
AS
SELECT
CAST(@domain_concept_id AS BIGINT) * 1000 + 1 AS covariate_id,
	row_id,
	1 AS covariate_value
FROM
(
	SELECT DISTINCT @domain_concept_id,
		cohort.row_id AS row_id
	FROM cohort cohort
	INNER JOIN cdm.condition_occurrence
		ON cohort.subject_id = condition_occurrence.person_id
	WHERE @domain_start_date >= cohort.cohort_start_date AND @domain_start_date <= cohort.cohort_end_date
		AND @domain_concept_id NOT IN (SELECT id FROM @excluded_concept_table)
		AND @domain_concept_id IN (SELECT id FROM @included_concept_table)
		AND CAST(@domain_concept_id AS BIGINT) * 1000 + 1 IN (SELECT id FROM FALSE)
) by_row_id
;
ANALYZE cov
;
-- Reference construction
INSERT INTO cov_ref (
	covariate_id,
	covariate_name,
	analysis_id,
	concept_id
	)
SELECT covariate_id,
	CAST(CONCAT('condition_occurrence during starting between cohort start and cohort end: ', CASE WHEN concept_name IS NULL THEN 'Unknown concept' ELSE concept_name END ) AS VARCHAR(512)) AS covariate_name,
	1 AS analysis_id,
	CAST((covariate_id - 1) / 1000 AS INT) AS concept_id
FROM (
	SELECT DISTINCT covariate_id
	FROM cov
	) t1
LEFT JOIN cdm.concept
	ON concept_id = CAST((covariate_id - 1) / 1000 AS INT);
INSERT INTO analysis_ref (
	analysis_id,
	analysis_name,
	domain_id,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	CAST('Y' AS VARCHAR(1)) AS is_binary,
	CAST(NULL AS VARCHAR(1)) AS missing_means_zero;

-- ---- sql_server/DomainConceptGroupDuring.sql ----
-- add dummy code with all imputs to stop annoying warnings
DROP TABLE IF EXISTS fake;
CREATE TEMP TABLE fake 
AS
SELECT
'@domain_end_date' as cname 
FROM
cdm.condition_occurrence WHERE 1 = 0;
ANALYZE fake ;
DROP TABLE IF EXISTS groups;
CREATE TEMP TABLE groups
AS
SELECT
DISTINCT descendant_concept_id,
  ancestor_concept_id
FROM
cdm.concept_ancestor
INNER JOIN (
	SELECT concept_id
	FROM cdm.concept
	INNER JOIN (
	  SELECT *
	  FROM cdm.concept_ancestor
	  WHERE ancestor_concept_id = 441840 /* SNOMED clinical finding */
	  AND (min_levels_of_separation > 2
		OR descendant_concept_id IN (433736, 433595, 441408, 72404, 192671, 137977, 434621, 437312, 439847, 4171917, 438555, 4299449, 375258, 76784, 40483532, 4145627, 434157, 433778, 258449, 313878)
		)
	) temp
	  ON concept_id = descendant_concept_id
	WHERE concept_name NOT LIKE '%finding'
		AND concept_name NOT LIKE 'Disorder of%'
		AND concept_name NOT LIKE 'Finding of%'
		AND concept_name NOT LIKE 'Disease of%'
		AND concept_name NOT LIKE 'Injury of%'
		AND concept_name NOT LIKE '%by site'
		AND concept_name NOT LIKE '%by body site'
		AND concept_name NOT LIKE '%by mechanism'
		AND concept_name NOT LIKE '%of body region'
		AND concept_name NOT LIKE '%of anatomical site'
		AND concept_name NOT LIKE '%of specific body structure%'
		AND domain_id = 'Condition'
		AND concept_id NOT IN (SELECT id FROM @excluded_concept_table)
		AND concept_id IN (SELECT id FROM @included_concept_table)
) valid_groups
	ON ancestor_concept_id = valid_groups.concept_id
WHERE
	ancestor_concept_id NOT IN (SELECT id FROM @excluded_concept_table)
	AND descendant_concept_id NOT IN (SELECT id FROM @excluded_concept_table)
	AND ancestor_concept_id IN (SELECT id FROM @included_concept_table)
	AND descendant_concept_id IN (SELECT id FROM @included_concept_table)
;
ANALYZE groups
;
-- Feature construction
CREATE TEMP TABLE cov
AS
SELECT
CAST(ancestor_concept_id AS BIGINT) * 1000 + 1 AS covariate_id,
	row_id,
	1 AS covariate_value
FROM
(
	SELECT DISTINCT ancestor_concept_id,
		cohort.row_id AS row_id
	FROM cohort cohort
	INNER JOIN cdm.condition_occurrence
		ON cohort.subject_id = condition_occurrence.person_id
	INNER JOIN groups
		ON @domain_concept_id = descendant_concept_id
	WHERE @domain_start_date >= cohort.cohort_start_date AND @domain_start_date <= cohort.cohort_end_date
			AND CAST(ancestor_concept_id AS BIGINT) * 1000 + 1 IN (SELECT id FROM FALSE)
) temp
;
ANALYZE cov
;
TRUNCATE TABLE groups;
DROP TABLE groups;
-- Reference construction
INSERT INTO cov_ref (
	covariate_id,
	covariate_name,
	analysis_id,
	concept_id
	)
SELECT covariate_id,
	CAST(CONCAT('condition_occurrence group (@analysis_name) starting between cohort start and cohort end: ', CASE WHEN concept_name IS NULL THEN 'Unknown concept' ELSE concept_name END ) AS VARCHAR(512)) AS covariate_name,
	1 AS analysis_id,
	CAST((covariate_id - 1) / 1000 AS INT) AS concept_id
FROM (
	SELECT DISTINCT covariate_id
	FROM cov
	) t1
LEFT JOIN cdm.concept
	ON concept_id = CAST((covariate_id - 1) / 1000 AS INT);
INSERT INTO analysis_ref (
	analysis_id,
	analysis_name,
	domain_id,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	CAST('Y' AS VARCHAR(1)) AS is_binary,
	CAST(NULL AS VARCHAR(1)) AS missing_means_zero;

-- ---- sql_server/DropCaseCovariate.sql ----
-- clean up by removing the temp tables
TRUNCATE TABLE targets_all;
DROP TABLE targets_all;
TRUNCATE TABLE targets_inclusions;
DROP TABLE targets_inclusions;
TRUNCATE TABLE outcomes_all;
DROP TABLE outcomes_all;
TRUNCATE TABLE outcomes_washout;
DROP TABLE outcomes_washout;
TRUNCATE TABLE cohort_details;
DROP TABLE cohort_details;
TRUNCATE TABLE cases_tar;
DROP TABLE cases_tar;
TRUNCATE TABLE case_exclude;
DROP TABLE case_exclude;
TRUNCATE TABLE cases;
DROP TABLE cases;
TRUNCATE TABLE case_series;
DROP TABLE case_series;

-- ---- sql_server/DropCaseSeriesTempTables.sql ----
-- clean up by removing the temp tables
TRUNCATE TABLE fe_covariate_case;
DROP TABLE fe_covariate_case;
TRUNCATE TABLE fe_covariate_continuous_case;
DROP TABLE fe_covariate_continuous_case;
TRUNCATE TABLE fe_covariate_ref_case;
DROP TABLE fe_covariate_ref_case;
TRUNCATE TABLE fe_analysis_ref_case;
DROP TABLE fe_analysis_ref_case;
DROP TABLE IF EXISTS fe_time_ref_case;

-- ---- sql_server/DropDechallengeRechallenge.sql ----
-- clean up by removing the temp tables
TRUNCATE TABLE target_cohort;
DROP TABLE target_cohort;
TRUNCATE TABLE outcome_cohort;
DROP TABLE outcome_cohort;
TRUNCATE TABLE challenge;
DROP TABLE challenge;

-- ---- sql_server/DropRechallengeFailCaseSeries.sql ----
-- clean up by removing the temp tables
TRUNCATE TABLE target_cohort;
DROP TABLE target_cohort;
TRUNCATE TABLE outcome_cohort;
DROP TABLE outcome_cohort;
TRUNCATE TABLE fail_case_series;
DROP TABLE fail_case_series;

-- ---- sql_server/DropRiskFactorTempTables.sql ----
-- clean up by removing the temp tables
TRUNCATE TABLE fe_covariate_rf;
DROP TABLE fe_covariate_rf;
TRUNCATE TABLE fe_covariate_continuous_rf;
DROP TABLE fe_covariate_continuous_rf;
TRUNCATE TABLE fe_covariate_ref_rf;
DROP TABLE fe_covariate_ref_rf;
TRUNCATE TABLE fe_analysis_ref_rf;
DROP TABLE fe_analysis_ref_rf;
DROP TABLE IF EXISTS fe_time_ref_rf;

-- ---- sql_server/DropTargetCohortTable.sql ----
DROP TABLE IF EXISTS results.@characterization_table;
DROP TABLE IF EXISTS results.@target_count_table;
DROP TABLE IF EXISTS results.@case_count_table;
DROP TABLE IF EXISTS results.@target_attrition_table;
DROP TABLE IF EXISTS results.@case_attrition_table;
DROP TABLE IF EXISTS results.@target_settings_table;
DROP TABLE IF EXISTS results.@case_settings_table;
DROP TABLE IF EXISTS results.@outcome_era_table;

-- ---- sql_server/DropTargetCovariate.sql ----
-- clean up by removing the temp tables
TRUNCATE TABLE targets_all;
DROP TABLE targets_all;
TRUNCATE TABLE targets_inclusions;
DROP TABLE targets_inclusions;
TRUNCATE TABLE cohort_details;
DROP TABLE cohort_details;
TRUNCATE TABLE agg_cohorts_before;
DROP TABLE agg_cohorts_before;
TRUNCATE TABLE agg_cohorts_extras;
DROP TABLE agg_cohorts_extras;

-- ---- sql_server/DropTimeToEvent.sql ----
-- clean up by removing the temp tables
TRUNCATE TABLE cohort_settings;
DROP TABLE cohort_settings;
TRUNCATE TABLE targets;
DROP TABLE targets;
TRUNCATE TABLE outcomes;
DROP TABLE outcomes;
TRUNCATE TABLE target_w_outcome;
DROP TABLE target_w_outcome;
TRUNCATE TABLE two_fu_bounds;
DROP TABLE two_fu_bounds;
TRUNCATE TABLE two_tte;
DROP TABLE two_tte;
TRUNCATE TABLE two_tte_summary;
DROP TABLE two_tte_summary;

-- ---- sql_server/GetTimeToEvent.sql ----
--select * from #two_fu_bounds;
select * from two_tte_summary;

-- ---- sql_server/IncludeDescendants.sql ----
/************************************************************************
Copyright 2024 Observational Health Data Sciences and Informatics
This file is part of Characterization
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
INSERT INTO include_concepts (id)
SELECT descendant_concept_id
FROM include_concepts this_table
INNER JOIN cdm.concept_ancestor
ON concept_id = ancestor_concept_id
WHERE concept_id != descendant_concept_id;

-- ---- sql_server/NonCaseCohorts.sql ----
-- clean this table at the end
DROP TABLE IF EXISTS temp_non_cases;
DROP TABLE IF EXISTS temp_non_cases_with_tar;
DROP TABLE IF EXISTS temp_non_cases_pass_washout;
CREATE TEMP TABLE temp_non_cases
AS
SELECT
case_settings.characterization_case_id*10+2 as cohort_definition_id,
    t.row_id,
    t.subject_id,
    t.cohort_start_date,
    t.cohort_end_date,
    -- has no tar ignoring outcome washout (CI excluded)
    MAX(CASE WHEN (t.@start_anchor_date + @risk_window_start*INTERVAL'1 day') > (t.@end_anchor_date + @risk_window_end*INTERVAL'1 day') THEN 1 else 0 END) AS no_tar_ignoring_outcome_washout,
    MAX(CASE WHEN (t.@start_anchor_date + @risk_window_start*INTERVAL'1 day') > t.observation_period_end_date THEN 1 else 0 END) AS no_tar_obs,
    -- has no tar due to outcome washout (CI excluded but in pe)
    MAX(CASE WHEN (CAST((t.@end_anchor_date + @risk_window_end*INTERVAL'1 day') AS DATE) - CAST((o.cohort_end_date + @outcome_washout*INTERVAL'1 day')  AS DATE)) <= 0 THEN 1 ELSE 0 END) AS no_tar_because_outcome_washout,
    -- leaves database leading to no TAR
    MAX(CASE WHEN (CAST(t.observation_period_end_date AS DATE) - CAST((o.cohort_end_date + @outcome_washout*INTERVAL'1 day')  AS DATE)) <= 0 THEN 1 ELSE 0 END) AS no_tar_washout_and_obs,
    -- outcome overlaps the washout before tar (used by plp to exclude)
    MAX(CASE
    WHEN o.cohort_start_date IS NOT NULL
    AND o.cohort_start_date < (t.@start_anchor_date + @risk_window_start*INTERVAL'1 day')
    -- Note: should this be >= or > ??
    AND o.cohort_end_date >= ((t.@start_anchor_date + @risk_window_start*INTERVAL'1 day') + -@outcome_washout*INTERVAL'1 day')
    THEN 1 else 0 END) AS outcome_in_washout_before_tar,
    -- ADD has outcome in TAR (left join CASES on characterization_target_id, row_id and )
    MAX(CASE WHEN cases.row_id IS NOT NULL THEN 1 else 0 END) AS outcome_during_tar
FROM
results.@characterization_table t
        INNER JOIN
    (SELECT * FROM results.@case_settings_table
      WHERE outcome_washout_days = @outcome_washout
      AND risk_window_start = @risk_window_start
      AND risk_window_end = @risk_window_end
      AND start_anchor = '@start_anchor'
      AND end_anchor = '@end_anchor'
    ) case_settings
    ON t.cohort_definition_id = case_settings.characterization_target_id
    -- EDITED to collapse using outcome washout
     LEFT JOIN results.@outcome_era_table o
     --LEFT JOIN FALSE_schema.cohort o
    ON t.subject_id = o.subject_id
    AND case_settings.outcome_id = o.cohort_definition_id
    AND o.outcome_washout = @outcome_washout
    -- outcome starts before TAR start
    AND o.cohort_start_date < (t.@start_anchor_date + @risk_window_start*INTERVAL'1 day')
    -- outcome end after washout prior before TAR start
    AND o.cohort_end_date >= ((t.@start_anchor_date + @risk_window_start*INTERVAL'1 day') + -@outcome_washout*INTERVAL'1 day')
    -- join to cases
    LEFT JOIN (SELECT * from results.@characterization_table
    WHERE char_type = 'cases' ) cases
    ON cases.cohort_definition_id = case_settings.characterization_case_id*10+1
    AND cases.row_id = t.row_id
    WHERE case_settings.outcome_id IN (@outcome_cohort_ids)
    AND case_settings.characterization_target_id IN (@characterization_target_ids)
    GROUP BY
    case_settings.characterization_case_id,
    t.row_id,
    t.subject_id,
    t.cohort_start_date,
    t.cohort_end_date;
ANALYZE temp_non_cases
    ;
-- remove existing results
DELETE FROM results.@characterization_table
WHERE char_type = 'non-cases'
AND cohort_definition_id in (SELECT DISTINCT cohort_definition_id FROM temp_non_cases)
;
-- now determine the non-cases
  INSERT INTO results.@characterization_table(
    cohort_definition_id, row_id, subject_id, cohort_start_date, cohort_end_date, char_type
  )
  SELECT
  temp.cohort_definition_id,
  temp.row_id,
  temp.subject_id,
  temp.cohort_start_date,
  temp.cohort_end_date,
  'non-cases' as char_type
  FROM temp_non_cases temp
  -- not a case
  WHERE temp.outcome_during_tar = 0
  ;
-- add counts
-- add case count table
DELETE FROM results.@case_count_table
WHERE cohort_type = 'non-cases'
AND characterization_case_id in
(SELECT DISTINCT CAST((cohort_definition_id-2.0)/10.0 as BIGINT) FROM temp_non_cases);
INSERT INTO results.@case_count_table(
characterization_case_id, cohort_type, n_events, n_people
)
SELECT
CAST((cohort_definition_id-2.0)/10.0 as BIGINT),
'non-cases',
count(*),
count(distinct subject_id)
FROM  temp_non_cases temp
-- not a case
WHERE temp.outcome_during_tar = 0
GROUP BY
cohort_definition_id
;
-- add the reasons for lost people due to tar/washout
CREATE TEMP TABLE temp_non_cases_with_tar
AS
SELECT
*
FROM
temp_non_cases temp
;
ANALYZE temp_non_cases_with_tar
;
CREATE TEMP TABLE temp_non_cases_pass_washout
AS
SELECT
*
FROM
temp_non_cases_with_tar temp
;
ANALYZE temp_non_cases_pass_washout
;
-- next
DELETE FROM results.@case_attrition_table
WHERE characterization_case_id in
(SELECT DISTINCT CAST((cohort_definition_id-2.0)/10.0 AS BIGINT) FROM temp_non_cases);
INSERT INTO results.@case_attrition_table(
characterization_case_id, attr_order, attr_reason,
n_events, n_people
)
SELECT * FROM
(
SELECT
CAST((cohort_definition_id - 2.0)/10.0 AS BIGINT) as characterization_case_id,
8 as attr_order,
'Has some TAR' as attr_reason,
count(*) as n_events,
count(distinct subject_id) as n_people
FROM temp_non_cases_with_tar
GROUP BY cohort_definition_id
) temp
-- add 0s
UNION
SELECT
CAST((cohort_definition_id - 2.0)/10.0 AS BIGINT),
8,
'Has some TAR',
0,
0
FROM temp_non_cases
WHERE cohort_definition_id NOT IN
(SELECT distinct cohort_definition_id FROM temp_non_cases_with_tar)
;
INSERT INTO results.@case_attrition_table(
characterization_case_id, attr_order, attr_reason,
n_events, n_people
)
SELECT * FROM
(
SELECT
CAST((cohort_definition_id - 2.0)/10.0 AS BIGINT) as characterization_case_id,
9 as attr_order,
'Remains after outcome washout' as attr_reason,
count(*) as n_events,
count(distinct subject_id) as n_people
FROM temp_non_cases_pass_washout
GROUP BY cohort_definition_id
) temp
UNION
SELECT
CAST((cohort_definition_id - 2.0)/10.0 AS BIGINT),
9,
'Remains after outcome washout',
0,
0
FROM temp_non_cases_with_tar
WHERE cohort_definition_id NOT IN
(SELECT distinct cohort_definition_id FROM temp_non_cases_pass_washout)
;
-- cleaning table
DROP TABLE IF EXISTS temp_non_cases;
DROP TABLE IF EXISTS temp_non_cases_with_tar;
DROP TABLE IF EXISTS temp_non_cases_pass_washout;

-- ---- sql_server/OutcomeEras.sql ----
-- remove existing results
DELETE FROM results.@outcome_era_table
WHERE cohort_definition_id in (@outcome_ids)
AND outcome_washout = @outcome_washout
;
-- now determine the non-cases
  INSERT INTO results.@outcome_era_table(
    cohort_definition_id, outcome_washout, subject_id, cohort_start_date, cohort_end_date
  )
SELECT
  cohort_definition_id,
  @outcome_washout as outcome_washout,
  subject_id,
  MIN(cohort_start_date) AS cohort_start_date,
  MAX(cohort_end_date) AS cohort_end_date
FROM (
  SELECT
    cohort_definition_id,
    subject_id,
    cohort_start_date,
    cohort_end_date,
    SUM(
     CASE WHEN previous_cohort_end_date >= cohort_start_date THEN 0
     ELSE 1
     END)
    OVER (
      PARTITION BY cohort_definition_id, subject_id
      ORDER BY cohort_start_date
      ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS era_count
  FROM (
    SELECT
      cohort_definition_id,
      subject_id,
      cohort_start_date,
      cohort_end_date,
      MAX((cohort_end_date + @outcome_washout*INTERVAL'1 day')) OVER (
        PARTITION BY cohort_definition_id, subject_id
        ORDER BY cohort_start_date ASC
        ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
      ) AS previous_cohort_end_date
    FROM FALSE_schema.cohort
    WHERE cohort_definition_id IN (@outcome_ids)
  ) prior_eras
) temp
GROUP BY
cohort_definition_id,
subject_id,
era_count;

-- ---- sql_server/RechallengeFailCaseSeries.sql ----
-- here we join the original target table to the subset target table via
-- the target_settings table to class each era as included in the subset or not
-- this ensures to target era id in the final results accounts for all exposures
-- not just those that occur in the subset but we know which exposures occured in
-- the subset (included = 1)
DROP TABLE IF EXISTS target_cohort;
CREATE TEMP TABLE target_cohort
AS
SELECT
ts.characterization_target_id as cohort_definition_id,
tc.subject_id,
tc.cohort_start_date,
tc.cohort_end_date,
CASE WHEN sc.subject_id is NULL THEN 0 ELSE 1 END included
FROM
results.cohort tc
INNER JOIN results.@target_settings ts
ON tc.cohort_definition_id = ts.target_id
LEFT JOIN results.@characterization_table sc
ON sc.subject_id = tc.subject_id
AND sc.cohort_start_date = tc.cohort_start_date
AND sc.cohort_definition_id = ts.characterization_target_id
WHERE sc.cohort_definition_id in (@characterization_target_ids)
;
ANALYZE target_cohort
;
DROP TABLE IF EXISTS outcome_cohort;
CREATE TEMP TABLE outcome_cohort
AS
SELECT
* 
FROM
results.cohort
where cohort_definition_id in (@outcome_ids)
;
ANALYZE outcome_cohort
;
DROP TABLE IF EXISTS fail_case_series;
--extract persons that are rechallenge fails
CREATE TEMP TABLE fail_case_series
AS
SELECT
'@database_id' as database_id,
  @dechallenge_stop_interval as dechallenge_stop_interval,
  @dechallenge_evaluation_window as dechallenge_evaluation_window,
  dc1.cohort_definition_id as characterization_target_id, -- renamed this
  dc1.included, -- new: whether the target era is in the target eras subset of interest
  io1.cohort_definition_id as outcome_cohort_definition_id,
  dense_rank() over (partition by dc1.cohort_definition_id, io1.cohort_definition_id order by (CAST(dc1.cohort_start_date AS DATE) - CAST(dc0.cohort_start_date AS DATE)), dc1.subject_id) as person_key,
  CAST(NULL AS BIGINT) as subject_id,  --this is the field that we would want to allow parameter to make nullable or not export
  dc1.era_number as dechallenge_exposure_number,
  (CAST(dc1.cohort_start_date AS DATE) - CAST(dc0.cohort_start_date AS DATE)) as dechallenge_exposure_start_date_offset,
  (CAST(dc1.cohort_end_date AS DATE) - CAST(dc0.cohort_start_date AS DATE)) as dechallenge_exposure_end_date_offset,
  io1.era_number as dechallenge_outcome_number,
  (CAST(io1.cohort_start_date AS DATE) - CAST(dc0.cohort_start_date AS DATE)) as dechallenge_outcome_start_date_offset,
  de1.era_number as rechallenge_exposure_number,
  (CAST(de1.cohort_start_date AS DATE) - CAST(dc0.cohort_start_date AS DATE)) as rechallenge_exposure_start_date_offset,
  (CAST(de1.cohort_end_date AS DATE) - CAST(dc0.cohort_start_date AS DATE)) as rechallenge_exposure_end_date_offset,
  ro1.era_number as rechallenge_outcome_number,
  (CAST(ro1.cohort_start_date AS DATE) - CAST(dc0.cohort_start_date AS DATE)) as rechallenge_outcome_start_date_offset
FROM
(select *,
  cohort_start_date as dc0_start_date,
  cohort_end_date as dc0_end_date,
  row_number() over (partition by cohort_definition_id, subject_id order by cohort_start_date) as era_number from target_cohort
  ) dc0
  inner join
  (select *,
  cohort_start_date as dc1_start_date,
  cohort_end_date as dc1_end_date,
  row_number() over (partition by cohort_definition_id, subject_id order by cohort_start_date) as era_number from target_cohort
  )  dc1
  on dc0.subject_id = dc1.subject_id
  and dc0.cohort_definition_id = dc1.cohort_definition_id
  and dc0.era_number = 1
	inner join
	(select *,
	cohort_start_date as io1_start_date,
  cohort_end_date as io1_end_date,
	row_number() over (partition by cohort_definition_id, subject_id order by cohort_start_date) as era_number from outcome_cohort
	) io1
	on dc1.subject_id = io1.subject_id
	and io1.io1_start_date > dc1.dc1_start_date and io1.io1_start_date <= dc1.dc1_end_date
	and dc1.dc1_end_date <= (io1.io1_start_date + @dechallenge_stop_interval*INTERVAL'1 day') -- exposure ends shortly after outcome starts
	left join outcome_cohort ro0 -- used to exclude people who have the outcome between exposure or next eligible time
	on dc1.subject_id = ro0.subject_id
	and io1.cohort_definition_id = ro0.cohort_definition_id
	and ro0.cohort_start_date > dc1.dc1_end_date
	and ro0.cohort_start_date <= (dc1.dc1_end_date + @dechallenge_evaluation_window*INTERVAL'1 day')   --this should be parameterized to be the dechallenge window required for success/failure
	inner join
	(select *,
	cohort_start_date as de1_start_date,
  cohort_end_date as de1_end_date,
	row_number() over (partition by cohort_definition_id, subject_id order by cohort_start_date) as era_number from target_cohort
	) de1
	on dc1.subject_id = de1.subject_id
	and dc1.cohort_definition_id = de1.cohort_definition_id
	and de1.de1_start_date > (dc1.dc1_end_date + @dechallenge_evaluation_window*INTERVAL'1 day')   --using same dechallenge window to detrmine when rechallenge attempt can start
	inner join
	(select *,
	cohort_start_date as ro1_start_date,
  cohort_end_date as ro1_end_date,
	row_number() over (partition by cohort_definition_id, subject_id order by cohort_start_date) as era_number from outcome_cohort
	) ro1
	on de1.subject_id = ro1.subject_id
	and io1.cohort_definition_id = ro1.cohort_definition_id
	and ro1.ro1_start_date > de1.de1_start_date
	and ro1.ro1_start_date <= de1.de1_end_date
	where ro0.subject_id is null
;
ANALYZE fail_case_series
;

-- ---- sql_server/ResultTables.sql ----
CREATE TABLE results.time_to_event (
    database_id varchar(100) NOT NULL,
    target_cohort_definition_id bigint NOT NULL,
    outcome_cohort_definition_id bigint NOT NULL,
    outcome_type varchar(20) NOT NULL,
    target_outcome_type varchar(40) NOT NULL,
    time_to_event int NOT NULL,
    num_events int NOT NULL,
    time_scale varchar(20) NOT NULL,
    PRIMARY KEY (database_id, target_cohort_definition_id, outcome_cohort_definition_id, outcome_type, target_outcome_type, time_to_event, time_scale)
);
CREATE TABLE results.rechallenge_fail_case_series (
    --run_id,
    database_id varchar(100) NOT NULL,
    dechallenge_stop_interval int NOT NULL,
    dechallenge_evaluation_window int NOT NULL,
    target_cohort_definition_id bigint NOT NULL,
    outcome_cohort_definition_id bigint NOT NULL,
    person_key int NOT NULL,
    subject_id bigint,
    dechallenge_exposure_number int NOT NULL,
    dechallenge_exposure_start_date_offset int NOT NULL,
    dechallenge_exposure_end_date_offset int NOT NULL,
    dechallenge_outcome_number int NOT NULL,
    dechallenge_outcome_start_date_offset int NOT NULL,
    rechallenge_exposure_number int NOT NULL,
    rechallenge_exposure_start_date_offset int NOT NULL,
    rechallenge_exposure_end_date_offset int NOT NULL,
    rechallenge_outcome_number int NOT NULL,
    rechallenge_outcome_start_date_offset int NOT NULL,
    PRIMARY KEY (database_id, dechallenge_stop_interval,dechallenge_evaluation_window, target_cohort_definition_id,
    outcome_cohort_definition_id, person_key, dechallenge_exposure_number, dechallenge_outcome_number,
    rechallenge_exposure_number, rechallenge_outcome_number)
);
CREATE TABLE results.dechallenge_rechallenge (
    database_id varchar(100) NOT NULL,
    dechallenge_stop_interval int NOT NULL,
    dechallenge_evaluation_window int NOT NULL,
    target_cohort_definition_id bigint NOT NULL,
    outcome_cohort_definition_id bigint NOT NULL,
    num_exposure_eras int NOT NULL,
    num_persons_exposed int NOT NULL,
    num_cases int,
    dechallenge_attempt int,
    dechallenge_fail int,
    dechallenge_success int,
    rechallenge_attempt int,
    rechallenge_fail int,
    rechallenge_success int,
    pct_dechallenge_attempt NUMERIC,
    pct_dechallenge_success NUMERIC,
    pct_dechallenge_fail NUMERIC,
    pct_rechallenge_attempt NUMERIC,
    pct_rechallenge_success NUMERIC,
    pct_rechallenge_fail NUMERIC,
    PRIMARY KEY (database_id, dechallenge_stop_interval, dechallenge_evaluation_window, target_cohort_definition_id,
    outcome_cohort_definition_id)
);
CREATE TABLE results.analysis_ref (
    database_id varchar(100) NOT NULL,
    setting_id varchar(50) NOT NULL,
    analysis_id int NOT NULL,
    analysis_name TEXT NOT NULL,
    domain_id varchar(30),
    start_day int,
    end_day int,
    is_binary varchar(1),
    missing_means_zero varchar(1),
    PRIMARY KEY (database_id, setting_id, analysis_id)
);
CREATE TABLE results.covariate_ref (
    database_id varchar(100) NOT NULL,
    setting_id varchar(50) NOT NULL,
    covariate_id bigint NOT NULL,
    covariate_name TEXT NOT NULL,
    analysis_id int,
    concept_id bigint,
    value_as_concept_id int,
    collisions int,
    PRIMARY KEY (database_id, setting_id, covariate_id)
);
-- TARGETS
CREATE TABLE results.target_covariates (
    database_id varchar(100) NOT NULL,
    setting_id varchar(50) NOT NULL,
    characterization_target_id bigint NOT NULL,
    covariate_id bigint NOT NULL,
    sum_value bigint,
    average_value NUMERIC,
    PRIMARY KEY (database_id, setting_id, characterization_target_id, covariate_id)
);
CREATE TABLE results.target_covariates_continuous (
    database_id varchar(100) NOT NULL,
    setting_id varchar(50) NOT NULL,
    characterization_target_id bigint NOT NULL,
    covariate_id bigint NOT NULL,
    count_value bigint,
    min_value NUMERIC,
    max_value NUMERIC,
    average_value NUMERIC,
    standard_deviation NUMERIC,
    median_value NUMERIC,
    p_10_value NUMERIC,
    p_25_value NUMERIC,
    p_75_value NUMERIC,
    p_90_value NUMERIC,
    PRIMARY KEY (database_id, setting_id, characterization_target_id, covariate_id)
);
-- RISK FACTOR
CREATE TABLE results.risk_factor_covariates (
    database_id varchar(100) NOT NULL,
    setting_id varchar(50) NOT NULL,
    characterization_case_id bigint NOT NULL,
    covariate_id bigint NOT NULL,
    non_case_sum_value bigint,
    non_case_average_value NUMERIC,
    case_sum_value bigint,
    case_average_value NUMERIC,
    standardized_mean_difference NUMERIC,
    PRIMARY KEY (database_id, setting_id, characterization_case_id, covariate_id)
);
CREATE TABLE results.risk_factor_covariates_continuous (
    database_id varchar(100) NOT NULL,
    setting_id varchar(50) NOT NULL,
    characterization_case_id BIGINT NOT NULL,
    covariate_id bigint NOT NULL,
    case_count_value bigint,
    case_min_value NUMERIC,
    case_max_value NUMERIC,
    case_average_value NUMERIC,
    case_standard_deviation NUMERIC,
    case_median_value NUMERIC,
    case_p_10_value NUMERIC,
    case_p_25_value NUMERIC,
    case_p_75_value NUMERIC,
    case_p_90_value NUMERIC,
    non_case_count_value bigint,
    non_case_min_value NUMERIC,
    non_case_max_value NUMERIC,
    non_case_average_value NUMERIC,
    non_case_standard_deviation NUMERIC,
    non_case_median_value NUMERIC,
    non_case_p_10_value NUMERIC,
    non_case_p_25_value NUMERIC,
    non_case_p_75_value NUMERIC,
    non_case_p_90_value NUMERIC,
    standardized_mean_difference NUMERIC,
    PRIMARY KEY (database_id, setting_id, characterization_case_id, covariate_id)
);
-- CASE SERIES
CREATE TABLE results.case_series_covariates (
    database_id varchar(100) NOT NULL,
    setting_id varchar(50) NOT NULL,
    characterization_case_id bigint NOT NULL,
    covariate_id bigint NOT NULL,
    before_sum_value bigint,
    before_average_value NUMERIC,
    during_sum_value bigint,
    during_average_value NUMERIC,
    after_sum_value bigint,
    after_average_value NUMERIC,
    PRIMARY KEY (database_id, setting_id, characterization_case_id, covariate_id)
);
CREATE TABLE results.case_series_covariates_continuous (
    database_id varchar(100) NOT NULL,
    setting_id varchar(50) NOT NULL,
    characterization_case_id BIGINT NOT NULL,
    covariate_id bigint NOT NULL,
    before_count_value bigint,
    before_min_value NUMERIC,
    before_max_value NUMERIC,
    before_average_value NUMERIC,
    before_standard_deviation NUMERIC,
    before_median_value NUMERIC,
    before_p_10_value NUMERIC,
    before_p_25_value NUMERIC,
    before_p_75_value NUMERIC,
    before_p_90_value NUMERIC,
    during_count_value bigint,
    during_min_value NUMERIC,
    during_max_value NUMERIC,
    during_average_value NUMERIC,
    during_standard_deviation NUMERIC,
    during_median_value NUMERIC,
    during_p_10_value NUMERIC,
    during_p_25_value NUMERIC,
    during_p_75_value NUMERIC,
    during_p_90_value NUMERIC,
    after_count_value bigint,
    after_min_value NUMERIC,
    after_max_value NUMERIC,
    after_average_value NUMERIC,
    after_standard_deviation NUMERIC,
    after_median_value NUMERIC,
    after_p_10_value NUMERIC,
    after_p_25_value NUMERIC,
    after_p_75_value NUMERIC,
    after_p_90_value NUMERIC,
    PRIMARY KEY (database_id, setting_id, characterization_case_id, covariate_id)
);
-- SETTINGS
CREATE TABLE results.execution_settings (
    setting_id varchar(50) NOT NULL,
    database_id varchar(100) NOT NULL,
    database_hash varchar(50) NOT NULL,
    mode varchar(15),
    min_characterization_mean NUMERIC,
    min_covariate_count INT,
    min_smd NUMERIC,
    min_target_size BIGINT,
    min_case_size BIGINT,
    PRIMARY KEY (setting_id, database_id)
);
CREATE TABLE results.target_settings (
    setting_id varchar(50) NOT NULL,
    database_id varchar(100) NOT NULL,
    characterization_target_id BIGINT NOT NULL,
    target_id BIGINT,
    limit_to_first_in_n_days INT,
    min_prior_observation INT,
    PRIMARY KEY (setting_id, database_id,characterization_target_id)
);
CREATE TABLE results.case_settings (
    setting_id varchar(50) NOT NULL,
    database_id varchar(100) NOT NULL,
    characterization_case_id BIGINT NOT NULL,
    characterization_target_id BIGINT,
    outcome_id BIGINT,
    outcome_washout_days INT,
    start_anchor VARCHAR(15),
    end_anchor VARCHAR(15),
    risk_window_start INT,
    risk_window_end INT,
    runtype VARCHAR(50), -- need to add migration to add risk_factor_settings and case_series_settings
    PRIMARY KEY (setting_id, database_id,characterization_case_id)
);
CREATE TABLE results.case_series_settings (
    setting_id varchar(50) NOT NULL,
    case_pre_target_duration int,
    case_post_outcome_duration int,
    PRIMARY KEY (setting_id)
);

-- ---- sql_server/RiskFactorBinaryExtraction.sql ----
WITH
cohort_of_int AS (
SELECT
characterization_case_id,
characterization_case_id*10+2 as non_case_id,
characterization_case_id*10+1 as case_id
FROM results.@case_settings_table
WHERE characterization_case_id in (@characterization_case_ids)
),
char_counts AS (
SELECT cohort_definition_id, count(*) as n
FROM results.@characterization_table
WHERE cohort_definition_id in (
SELECT non_case_id FROM cohort_of_int
UNION
SELECT case_id FROM cohort_of_int
)
GROUP BY cohort_definition_id
)
SELECT
characterization_case_id,
covariate_id,
non_case_sum_value,
case_sum_value,
non_case_average_value,
case_average_value,
CASE WHEN st_dev = 0 THEN mean_diff ELSE mean_diff/st_dev END as standardized_mean_difference
FROM
(
SELECT
COALESCE(non_cases.characterization_case_id,cases.characterization_case_id) as characterization_case_id,
COALESCE(non_cases.covariate_id,cases.covariate_id) as covariate_id,
COALESCE(non_case_sum_value,0) as non_case_sum_value,
COALESCE(case_sum_value,0) as case_sum_value,
COALESCE(non_case_average_value,0) as non_case_average_value,
COALESCE(case_average_value,0) as case_average_value,
(COALESCE(case_average_value,0.0) - COALESCE(non_case_average_value,0.0))*1.0 as mean_diff,
SQRT(
(
  (
    (POWER((1.0 - COALESCE(case_average_value,0.0)),2) * COALESCE(case_sum_value*1.0,0.0)) +
    (POWER((0.0 - COALESCE(case_average_value,0.0)),2) * (COALESCE(case_n*1.0,0.0) - COALESCE(case_sum_value*1.0,0.0)))
  )/CASE WHEN COALESCE(case_n*1.0-1.0,1.0) = 0 THEN 1.0 ELSE COALESCE(case_n*1.0-1.0,1.0) END
+
  (
    (POWER((1.0 - COALESCE(non_case_average_value,0.0)),2) * COALESCE(non_case_sum_value*1.0,0.0)) +
    (POWER((0.0 - COALESCE(non_case_average_value,0.0)),2) * (COALESCE(non_case_n*1.0,0.0) - COALESCE(non_case_sum_value*1.0,0)))
  )/CASE WHEN COALESCE(non_case_n*1.0-1.0,1.0) = 0 THEN 1.0 ELSE COALESCE(non_case_n*1.0-1.0,1.0) END
  )/2.0
  ) as st_dev
FROM
(SELECT
counts.n as non_case_n,
coi.characterization_case_id,
covariate_id,
sum_value as non_case_sum_value,
average_value as non_case_average_value
FROM @characterization_fe_table INNER JOIN char_counts counts
ON @characterization_fe_table.cohort_definition_id = counts.cohort_definition_id
INNER JOIN cohort_of_int coi
ON coi.non_case_id = counts.cohort_definition_id
) non_cases
FULL JOIN
(SELECT
counts.n as case_n,
coi.characterization_case_id,
covariate_id,
sum_value as case_sum_value,
average_value as case_average_value
FROM @characterization_fe_table INNER JOIN char_counts counts
ON @characterization_fe_table.cohort_definition_id = counts.cohort_definition_id
INNER JOIN cohort_of_int coi
ON coi.case_id = counts.cohort_definition_id
) cases
ON non_cases.characterization_case_id = cases.characterization_case_id
AND non_cases.covariate_id = cases.covariate_id
) smd_table
WHERE  abs(CASE WHEN st_dev = 0 THEN mean_diff ELSE mean_diff/st_dev END) >= @smd_min
AND (COALESCE(non_case_sum_value,0) + COALESCE(case_sum_value,0) ) >= @min_count
AND (COALESCE(non_case_average_value,0) >= @min_characterization_mean
     OR
     COALESCE(case_average_value,0) >= @min_characterization_mean )
;

-- ---- sql_server/RiskFactorContinuousExtraction.sql ----
WITH
cohort_of_int AS (
SELECT
characterization_case_id,
characterization_case_id*10+2 as non_case_id,
characterization_case_id*10+1 as case_id
FROM results.@case_settings_table
WHERE characterization_case_id in (@characterization_case_ids)
),
char_counts AS (
SELECT cohort_definition_id, count(*) as n
FROM results.@characterization_table
WHERE cohort_definition_id in (
SELECT non_case_id FROM cohort_of_int
UNION
SELECT case_id FROM cohort_of_int
)
GROUP BY cohort_definition_id
)
SELECT
characterization_case_id,
covariate_id,
non_case_count_value,
case_count_value,
non_case_min_value,
case_min_value,
non_case_max_value,
case_max_value,
non_case_average_value,
case_average_value,
non_case_median_value,
case_median_value,
non_case_p10_value,
case_p10_value,
non_case_p25_value,
case_p25_value,
non_case_p75_value,
case_p75_value,
non_case_p90_value,
case_p90_value,
non_case_standard_deviation,
case_standard_deviation,
CASE WHEN st_dev = 0 THEN mean_diff ELSE mean_diff/st_dev END as standardized_mean_difference
FROM
(
SELECT
COALESCE(non_cases.characterization_case_id,cases.characterization_case_id) as characterization_case_id,
COALESCE(non_cases.covariate_id,cases.covariate_id) as covariate_id,
COALESCE(non_case_count_value,0) as non_case_count_value,
COALESCE(case_count_value,0) as case_count_value,
COALESCE(non_case_min_value,0) as non_case_min_value,
COALESCE(case_min_value,0) as case_min_value,
COALESCE(non_case_max_value,0) as non_case_max_value,
COALESCE(case_max_value,0) as case_max_value,
COALESCE(non_case_average_value,0) as non_case_average_value,
COALESCE(case_average_value,0) as case_average_value,
COALESCE(non_case_median_value,0) as non_case_median_value,
COALESCE(case_median_value,0) as case_median_value,
COALESCE(non_case_p10_value,0) as non_case_p10_value,
COALESCE(case_p10_value,0) as case_p10_value,
COALESCE(non_case_p25_value,0) as non_case_p25_value,
COALESCE(case_p25_value,0) as case_p25_value,
COALESCE(non_case_p75_value,0) as non_case_p75_value,
COALESCE(case_p75_value,0) as case_p75_value,
COALESCE(non_case_p90_value,0) as non_case_p90_value,
COALESCE(case_p90_value,0) as case_p90_value,
COALESCE(non_case_standard_deviation,0) as non_case_standard_deviation,
COALESCE(case_standard_deviation,0) as case_standard_deviation,
(COALESCE(case_average_value,0.0) - COALESCE(non_case_average_value,0.0))*1.0 as mean_diff,
SQRT(
(POWER(COALESCE(case_standard_deviation,0.0),2) + POWER(COALESCE(non_case_standard_deviation,0.0),2))
/2.0) as st_dev
FROM
(SELECT
counts.n as non_case_n,
coi.characterization_case_id,
covariate_id,
count_value as non_case_count_value,
min_value as non_case_min_value,
max_value as non_case_max_value,
standard_deviation as non_case_standard_deviation,
median_value as non_case_median_value,
p10_value as non_case_p10_value,
p25_value as non_case_p25_value,
p75_value as non_case_p75_value,
p90_value as non_case_p90_value,
average_value as non_case_average_value
FROM @characterization_fe_table INNER JOIN char_counts counts
ON @characterization_fe_table.cohort_definition_id = counts.cohort_definition_id
INNER JOIN cohort_of_int coi
ON coi.non_case_id = counts.cohort_definition_id
) non_cases
FULL JOIN
(SELECT
counts.n as case_n,
coi.characterization_case_id,
covariate_id,
count_value as case_count_value,
min_value as case_min_value,
max_value as case_max_value,
standard_deviation as case_standard_deviation,
median_value as case_median_value,
p10_value as case_p10_value,
p25_value as case_p25_value,
p75_value as case_p75_value,
p90_value as case_p90_value,
average_value as case_average_value
FROM @characterization_fe_table INNER JOIN char_counts counts
ON @characterization_fe_table.cohort_definition_id = counts.cohort_definition_id
INNER JOIN cohort_of_int coi
ON coi.case_id = counts.cohort_definition_id
) cases
ON non_cases.characterization_case_id = cases.characterization_case_id
AND non_cases.covariate_id = cases.covariate_id
) temp
WHERE  abs(CASE WHEN st_dev = 0 THEN mean_diff ELSE mean_diff/st_dev END) >= @smd_min
AND (COALESCE(non_case_count_value,0) + COALESCE(case_count_value,0) ) >= @min_count
;

-- ---- sql_server/TargetCohorts.sql ----
-- first entry in washout days and min prior obs
DROP TABLE IF EXISTS temp_target;
DROP TABLE IF EXISTS temp_target_first;
DROP TABLE IF EXISTS temp_target_prior;
DROP TABLE IF EXISTS temp_target_nest;
DROP TABLE IF EXISTS temp_target_age;
DROP TABLE IF EXISTS temp_target_gender;
DROP TABLE IF EXISTS temp_target_date;
-- =========================
CREATE TEMP TABLE temp_target
AS
SELECT
CAST(target_settings.characterization_target_id AS BIGINT) AS cohort_definition_id,
row_number() over(PARTITION BY CAST(target_settings.characterization_target_id AS BIGINT) ORDER BY temp_cohort.subject_id, temp_cohort.cohort_start_date ASC) AS row_id,
temp_cohort.subject_id,
temp_cohort.cohort_start_date,
temp_cohort.cohort_end_date,
op.observation_period_start_date,
op.observation_period_end_date,
temp_cohort.time_between,
'target' as char_type
FROM
(SELECT
      cohort_definition_id,
      subject_id,
      cohort_start_date,
      cohort_end_date,
      -- edited this so it works even when cohort period are not ordered nicely
      COALESCE((CAST(cohort_start_date AS DATE) - CAST(MAX(cohort_end_date) OVER (PARTITION BY subject_id, cohort_definition_id ORDER BY cohort_start_date ASC ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS DATE)),(@limit_to_first_in_n_days+1)) AS time_between
      FROM FALSE_schema.cohort WHERE cohort_definition_id IN (FALSE_ids)
) temp_cohort
INNER JOIN cdm.observation_period op
ON op.person_id = temp_cohort.subject_id
AND temp_cohort.cohort_start_date >= op.observation_period_start_date
AND temp_cohort.cohort_start_date <= op.observation_period_end_date
-- this is just to get the characterization_target_id
INNER JOIN
(SELECT distinct * FROM results.@target_settings_table
 WHERE limit_to_first_in_n_days = @limit_to_first_in_n_days
 AND min_prior_observation = @min_prior_observation
 -- added:
 AND min_age = @min_age
 AND max_age = @max_age
 AND study_start = '@study_start'
 AND study_end = '@study_end'
 AND gender_concept_ids = '@gender_concept_ids'
 AND nesting_cohort_id = @nesting_cohort_id
 -- add target_ids?
 --AND target_id IN (FALSE_ids)
) target_settings
ON temp_cohort.cohort_definition_id = target_settings.target_id;
ANALYZE temp_target
;
-- now do first in n
CREATE TEMP TABLE temp_target_first
AS
SELECT
*
FROM
temp_target temp_cohort
WHERE (temp_cohort.time_between >= @limit_to_first_in_n_days);
ANALYZE temp_target_first
;
-- now min prior obs
CREATE TEMP TABLE temp_target_prior
AS
SELECT
*
FROM
temp_target_first
WHERE (CAST(cohort_start_date AS DATE) - CAST(observation_period_start_date AS DATE)) >= @min_prior_observation;
ANALYZE temp_target_prior
;
-- now nesting
CREATE TEMP TABLE temp_target_nest
AS
SELECT
t.cohort_definition_id,
t.row_id,
t.subject_id,
t.cohort_start_date,
-- use the nesting end date if it is before the target end date
CASE WHEN t.cohort_end_date <= n.cohort_end_date THEN t.cohort_end_date
ELSE n.cohort_end_date END cohort_end_date,
t.observation_period_start_date,
t.observation_period_end_date,
t.char_type
FROM
temp_target_prior t
INNER JOIN
(SELECT * from results.cohort
WHERE cohort_definition_id = @nesting_cohort_id) n
ON n.subject_id = t.subject_id
-- cohort starts between nesting date
AND n.cohort_start_date <= t.cohort_start_date
AND n.cohort_end_date >= t.cohort_start_date;
ANALYZE temp_target_nest
;
-- now age at start
CREATE TEMP TABLE temp_target_age
AS
SELECT
*
FROM
temp_target_nest t
INNER JOIN cdm.person p
ON p.person_id = t.subject_id
WHERE EXTRACT(YEAR FROM t.cohort_start_date) - p.year_of_birth >= @min_age
AND EXTRACT(YEAR FROM t.cohort_start_date) - p.year_of_birth <= @max_age;
ANALYZE temp_target_age
;
-- now gender
CREATE TEMP TABLE temp_target_gender
AS
SELECT
*
FROM
temp_target_age t
INNER JOIN
cdm.person p
ON p.person_id = t.subject_id
WHERE p.gender_concept_id = '@gender_concept_ids';
ANALYZE temp_target_gender
;
-- finally date:
CREATE TEMP TABLE temp_target_date
AS
SELECT
cohort_definition_id,
row_id,
subject_id,
cohort_start_date,
-- edit the end date if after study end
CASE WHEN CAST('@study_end' AS DATE) < cohort_end_date THEN CAST('@study_end' AS DATE) ELSE cohort_end_date END as cohort_end_date,
observation_period_start_date,
observation_period_end_date,
time_between,
char_type
FROM
temp_target_gender
WHERE 1 = 1
AND cohort_start_date >= CAST('@study_start' AS DATE)
AND cohort_start_date <= CAST('@study_end' AS DATE)
;
ANALYZE temp_target_date
;
-- =========================
-- =========================
-- ADDING FINAL COHORT INTO TABLE
-- remove existing rows with cohort ids
DELETE FROM results.@characterization_table
WHERE char_type = 'target'
AND cohort_definition_id in (SELECT DISTINCT cohort_definition_id FROM temp_target_date)
;
-- insert the new rows
-- now determine the non-cases
  INSERT INTO results.@characterization_table(
    cohort_definition_id, row_id, subject_id, cohort_start_date, cohort_end_date,
    observation_period_start_date, observation_period_end_date, char_type
  )
  SELECT
  temp.cohort_definition_id,
  temp.row_id,
  temp.subject_id,
  temp.cohort_start_date,
  temp.cohort_end_date, -- TODO: update cohort_end_date to be study_end_date if study_end_date is before?
  temp.observation_period_start_date,
  temp.observation_period_end_date,
  'target' as char_type
  FROM temp_target_date temp;
-- =========================
-- =========================
-- DO ATTRITION - how to get 0 when there are no rows?
DELETE FROM results.@target_attrition_table
WHERE characterization_target_id in (SELECT DISTINCT cohort_definition_id FROM temp_target_date)
;
INSERT INTO results.@target_attrition_table(
characterization_target_id, attr_order, attr_reason,
n_events, n_people)
SELECT
cohort_definition_id,
1,
'Target Start',
count(*),
count(distinct subject_id)
FROM temp_target
GROUP BY cohort_definition_id
;
INSERT INTO results.@target_attrition_table(
characterization_target_id, attr_order, attr_reason,
n_events, n_people)
SELECT * FROM
(SELECT
cohort_definition_id as characterization_target_id,
2 as attr_order,
'First in @limit_to_first_in_n_days days' as attr_reason,
count(*) as n_events,
count(distinct subject_id) as n_people
FROM temp_target_first
GROUP BY cohort_definition_id) main
UNION
SELECT
cohort_definition_id,
2,
'First in @limit_to_first_in_n_days days',
0,
0
FROM temp_target -- preious
WHERE cohort_definition_id NOT IN
(SELECT distinct cohort_definition_id FROM temp_target_first)
;
INSERT INTO results.@target_attrition_table(
characterization_target_id, attr_order, attr_reason,
n_events, n_people)
SELECT * FROM
(SELECT
cohort_definition_id as characterization_target_id,
3 as attr_order,
'With @min_prior_observation prior obs' as attr_reason,
count(*) as n_events,
count(distinct subject_id) as n_people
FROM temp_target_prior
GROUP BY cohort_definition_id) main
UNION
SELECT
cohort_definition_id,
3,
'With @min_prior_observation prior obs',
0,
0
FROM temp_target_first -- preious
WHERE cohort_definition_id NOT IN
(SELECT distinct cohort_definition_id FROM temp_target_prior)
;
INSERT INTO results.@target_attrition_table(
characterization_target_id, attr_order, attr_reason,
n_events, n_people)
SELECT * FROM
(SELECT
cohort_definition_id as characterization_target_id,
4 as attr_order,
'Nested in @nesting_cohort_id' as attr_reason,
count(*) as n_events,
count(distinct subject_id) as n_people
FROM temp_target_nest
GROUP BY cohort_definition_id) main
UNION
SELECT
cohort_definition_id,
4,
'Nested in @nesting_cohort_id',
0,
0
FROM temp_target_prior -- preious
WHERE cohort_definition_id NOT IN
(SELECT distinct cohort_definition_id FROM temp_target_nest)
;
INSERT INTO results.@target_attrition_table(
characterization_target_id, attr_order, attr_reason,
n_events, n_people)
SELECT * FROM
(SELECT
cohort_definition_id as characterization_target_id,
5 as attr_order,
'Aged @min_age to @max_age' as attr_reason,
count(*) as n_events,
count(distinct subject_id) as n_people
FROM temp_target_age
GROUP BY cohort_definition_id) main
UNION
SELECT
cohort_definition_id,
5,
'Aged @min_age to @max_age',
0,
0
FROM temp_target_nest -- preious
WHERE cohort_definition_id NOT IN
(SELECT distinct cohort_definition_id FROM temp_target_age)
;
INSERT INTO results.@target_attrition_table(
characterization_target_id, attr_order, attr_reason,
n_events, n_people)
SELECT * FROM
(SELECT
cohort_definition_id as characterization_target_id,
6 as attr_order,
'Gender in @gender_concept_ids' as attr_reason,
count(*) as n_events,
count(distinct subject_id) as n_people
FROM temp_target_gender
GROUP BY cohort_definition_id) main
UNION
SELECT
cohort_definition_id,
6,
'Gender in @gender_concept_ids',
0,
0
FROM temp_target_age -- preious
WHERE cohort_definition_id NOT IN
(SELECT distinct cohort_definition_id FROM temp_target_gender);
INSERT INTO results.@target_attrition_table(
characterization_target_id, attr_order, attr_reason,
n_events, n_people
)
SELECT * FROM
(SELECT
cohort_definition_id as characterization_target_id,
7 as attr_order,
'Starting between @study_start to @study_end' as attr_reason,
count(*) as n_events,
count(distinct subject_id) as n_people
FROM temp_target_date
GROUP BY cohort_definition_id) main
UNION
SELECT
cohort_definition_id,
7,
'Starting between @study_start to @study_end',
0,
0
FROM temp_target_gender
WHERE cohort_definition_id NOT IN
(SELECT distinct cohort_definition_id FROM temp_target_date)
;
-- =========================
-- add final target count to table
DELETE FROM results.@target_count_table
WHERE characterization_target_id in (SELECT DISTINCT cohort_definition_id FROM temp_target_date)
;
INSERT INTO results.@target_count_table
SELECT
cohort_definition_id as characterization_target_id,
count(*) as n_events, -- new
count(distinct subject_id) as n_people -- new
FROM temp_target_date
GROUP BY
cohort_definition_id
;
-- =========================
-- clean up
DROP TABLE IF EXISTS temp_target;
DROP TABLE IF EXISTS temp_target_first;
DROP TABLE IF EXISTS temp_target_prior;
DROP TABLE IF EXISTS temp_target_nest;
DROP TABLE IF EXISTS temp_target_age;
DROP TABLE IF EXISTS temp_target_gender;
DROP TABLE IF EXISTS temp_target_date;
-- =========================

-- ---- sql_server/TimeToEvent.sql ----
--need to know indication/target/outcome tuples
drop table if exists targets;
CREATE TEMP TABLE targets
AS
SELECT
*, row_number() over (partition by cohort_definition_id, subject_id order by cohort_start_date asc) as era_number
FROM
results.@characterization_table
where cohort_definition_id in
(select distinct characterization_target_id from cohort_settings)
;
ANALYZE targets
;
drop table if exists outcomes;
CREATE TEMP TABLE outcomes
AS
SELECT
*, row_number() over (partition by cohort_definition_id, subject_id order by cohort_start_date asc) as era_number
FROM
results.cohort
where cohort_definition_id in (select distinct outcome_cohort_definition_id from cohort_settings)
;
ANALYZE outcomes
;
drop table if exists target_w_outcome;
CREATE TEMP TABLE target_w_outcome
AS
SELECT
t1.cohort_definition_id as target_cohort_definition_id,
o1.cohort_definition_id as outcome_cohort_definition_id,
t1.subject_id,
t1.first_start_date as target_first_start_date,
t1.last_end_date as target_last_end_date,
t1.num_eras as target_num_eras,
t1.total_duration as target_total_duration,
o1.first_start_date as outcome_first_start_date,
o1.last_end_date as outcome_last_end_date,
o1.num_eras as outcome_num_eras,
o1.total_duration as outcome_total_duration
FROM
(
  select cohort_definition_id, subject_id,
        min(cohort_start_date) as first_start_date,
        max(cohort_end_date) as last_end_date,
        count(subject_id) as num_eras,
        sum((CAST(cohort_end_date AS DATE) - CAST(cohort_start_date AS DATE))) as total_duration
  from targets
  group by cohort_definition_id, subject_id
  ) t1
inner join (
  select cohort_definition_id, subject_id,
        min(cohort_start_date) as first_start_date,
        max(cohort_end_date) as last_end_date,
        count(subject_id) as num_eras,
        sum((CAST(cohort_end_date AS DATE) - CAST(cohort_start_date AS DATE))) as total_duration
  from outcomes
  group by cohort_definition_id, subject_id
  ) o1
on t1.subject_id = o1.subject_id
inner join cohort_settings ito1
on t1.cohort_definition_id = ito1.characterization_target_id
and o1.cohort_definition_id = ito1.outcome_cohort_definition_id
;
ANALYZE target_w_outcome
;
/*follow-up time*/
drop table if exists two_fu_bounds;
CREATE TEMP TABLE two_fu_bounds
AS
SELECT
t1.cohort_definition_id,
  min((CAST(op1.observation_period_start_date AS DATE) - CAST(t1.first_date AS DATE))) as min_time,
  max((CAST(op1.observation_period_end_date AS DATE) - CAST(t1.first_date AS DATE))) as max_time
FROM
(
  select cohort_definition_id, subject_id, min(cohort_start_date) as first_date
  from targets
  group by cohort_definition_id, subject_id
  ) t1
inner join cdm.observation_period op1
on t1.subject_id = op1.person_id
and t1.first_date >= op1.observation_period_start_date
and t1.first_date <= op1.observation_period_end_date
group by
  t1.cohort_definition_id
;
ANALYZE two_fu_bounds
;
--select * from #two_fu_bounds;
/*time-to-event distribution*/
drop table if exists two_tte;
CREATE TEMP TABLE two_tte 
AS
SELECT
* 
FROM
(
select two1.target_cohort_definition_id, two1.outcome_cohort_definition_id,
  case when o1.era_number = 1 then 'first' else 'subsequent' end as outcome_type,
  'Before first target start' as target_outcome_type,
  (CAST(o1.cohort_start_date AS DATE) - CAST(two1.target_first_start_date AS DATE)) as time_to_event,
  count(o1.subject_id) as num_events
from target_w_outcome two1
inner join cdm.observation_period op1
on two1.subject_id = op1.person_id
and two1.target_first_start_date >= op1.observation_period_start_date
and two1.target_first_start_date <= op1.observation_period_end_date
inner join outcomes o1
on two1.outcome_cohort_definition_id = o1.cohort_definition_id
and two1.subject_id = o1.subject_id
and two1.target_first_start_date > o1.cohort_start_date
and o1.cohort_start_date >= op1.observation_period_start_date
and o1.cohort_start_date <= op1.observation_period_end_date
group by two1.target_cohort_definition_id, two1.outcome_cohort_definition_id,
  case when o1.era_number = 1 then 'first' else 'subsequent' end,
  (CAST(o1.cohort_start_date AS DATE) - CAST(two1.target_first_start_date AS DATE))
union all
select two1.target_cohort_definition_id, two1.outcome_cohort_definition_id,
  case when o1.era_number = 1 then 'first' else 'subsequent' end as outcome_type,
  'During first' as target_outcome_type,
  (CAST(o1.cohort_start_date AS DATE) - CAST(two1.target_first_start_date AS DATE)) as time_to_event,
  count(o1.subject_id) as num_events
from target_w_outcome two1
inner join cdm.observation_period op1
on two1.subject_id = op1.person_id
and two1.target_first_start_date >= op1.observation_period_start_date
and two1.target_first_start_date <= op1.observation_period_end_date
inner join (select * from targets where era_number=1) t1
on two1.target_cohort_definition_id = t1.cohort_definition_id
and two1.subject_id = t1.subject_id
inner join outcomes o1
on two1.outcome_cohort_definition_id = o1.cohort_definition_id
and two1.subject_id = o1.subject_id
and two1.target_first_start_date <= o1.cohort_start_date
and t1.cohort_start_date <= o1.cohort_start_date
and t1.cohort_end_date >= o1.cohort_start_date
and o1.cohort_start_date >= op1.observation_period_start_date
and o1.cohort_start_date <= op1.observation_period_end_date
group by two1.target_cohort_definition_id, two1.outcome_cohort_definition_id,
  case when o1.era_number = 1 then 'first' else 'subsequent' end,
  (CAST(o1.cohort_start_date AS DATE) - CAST(two1.target_first_start_date AS DATE))
union all
select two1.target_cohort_definition_id, two1.outcome_cohort_definition_id,
  case when o1.era_number = 1 then 'first' else 'subsequent' end as outcome_type,
  'During subsequent' as target_outcome_type,
  (CAST(o1.cohort_start_date AS DATE) - CAST(two1.target_first_start_date AS DATE)) as time_to_event,
  count(o1.subject_id) as num_events
from target_w_outcome two1
inner join cdm.observation_period op1
on two1.subject_id = op1.person_id
and two1.target_first_start_date >= op1.observation_period_start_date
and two1.target_first_start_date <= op1.observation_period_end_date
inner join (select * from targets where era_number>1) t1
on two1.target_cohort_definition_id = t1.cohort_definition_id
and two1.subject_id = t1.subject_id
inner join outcomes o1
on two1.outcome_cohort_definition_id = o1.cohort_definition_id
and two1.subject_id = o1.subject_id
and two1.target_first_start_date <= o1.cohort_start_date
and t1.cohort_start_date <= o1.cohort_start_date
and t1.cohort_end_date >= o1.cohort_start_date
and o1.cohort_start_date >= op1.observation_period_start_date
and o1.cohort_start_date <= op1.observation_period_end_date
group by two1.target_cohort_definition_id, two1.outcome_cohort_definition_id,
  case when o1.era_number = 1 then 'first' else 'subsequent' end,
  (CAST(o1.cohort_start_date AS DATE) - CAST(two1.target_first_start_date AS DATE))
union all
select two1.target_cohort_definition_id, two1.outcome_cohort_definition_id,
  case when o1.era_number = 1 then 'first' else 'subsequent' end as outcome_type,
  'Between target eras' as target_outcome_type,
  (CAST(o1.cohort_start_date AS DATE) - CAST(two1.target_first_start_date AS DATE)) as time_to_event,
  count(o1.subject_id) as num_events
from target_w_outcome two1
inner join cdm.observation_period op1
on two1.subject_id = op1.person_id
and two1.target_first_start_date >= op1.observation_period_start_date
and two1.target_first_start_date <= op1.observation_period_end_date
inner join outcomes o1
on two1.outcome_cohort_definition_id = o1.cohort_definition_id
and two1.subject_id = o1.subject_id
and two1.target_first_start_date <= o1.cohort_start_date
and two1.target_last_end_date >= o1.cohort_start_date
and o1.cohort_start_date >= op1.observation_period_start_date
and o1.cohort_start_date <= op1.observation_period_end_date
left join targets t1
on two1.target_cohort_definition_id = t1.cohort_definition_id
and two1.subject_id = t1.subject_id
and t1.cohort_start_date <= o1.cohort_start_date
and t1.cohort_end_date >= o1.cohort_start_date
where t1.subject_id is null
group by two1.target_cohort_definition_id, two1.outcome_cohort_definition_id,
  case when o1.era_number = 1 then 'first' else 'subsequent' end,
  (CAST(o1.cohort_start_date AS DATE) - CAST(two1.target_first_start_date AS DATE))
union all
select two1.target_cohort_definition_id, two1.outcome_cohort_definition_id,
  case when o1.era_number = 1 then 'first' else 'subsequent' end as outcome_type,
  'After last target end' as target_outcome_type,
  (CAST(o1.cohort_start_date AS DATE) - CAST(two1.target_first_start_date AS DATE)) as time_to_event,
  count(o1.subject_id) as num_events
from target_w_outcome two1
inner join cdm.observation_period op1
on two1.subject_id = op1.person_id
and two1.target_first_start_date >= op1.observation_period_start_date
and two1.target_first_start_date <= op1.observation_period_end_date
inner join outcomes o1
on two1.outcome_cohort_definition_id = o1.cohort_definition_id
and two1.subject_id = o1.subject_id
and two1.target_last_end_date < o1.cohort_start_date
and o1.cohort_start_date >= op1.observation_period_start_date
and o1.cohort_start_date <= op1.observation_period_end_date
group by two1.target_cohort_definition_id, two1.outcome_cohort_definition_id,
  case when o1.era_number = 1 then 'first' else 'subsequent' end,
  (CAST(o1.cohort_start_date AS DATE) - CAST(two1.target_first_start_date AS DATE))
  ) temp
;
ANALYZE two_tte ;
drop table if exists two_tte_summary;
CREATE TEMP TABLE two_tte_summary
AS
SELECT
'@database_id' as database_id, temp.*
FROM
(
--daily counting for +/- 100 days, jenna comment why 100
select
target_cohort_definition_id as characterization_target_id, -- renamed
outcome_cohort_definition_id,
outcome_type,
target_outcome_type,
time_to_event,
num_events,
'per 1-day' as time_scale
from two_tte
where abs(time_to_event) <= 100
union all
--30-day counting for +/- 1080 days (~ 3 years)
select
target_cohort_definition_id as characterization_target_id, -- renamed
outcome_cohort_definition_id,
outcome_type,
target_outcome_type,
case when time_to_event = 0 then 0
     when time_to_event < 0 then (floor(time_to_event/30)-1)*30
     when time_to_event > 0 then (floor(time_to_event/30)+1)*30
     end as time_to_event,
sum(num_events) as num_events,
'per 30-day' as time_scale
from two_tte
where abs(time_to_event) <= 1080
group by target_cohort_definition_id, outcome_cohort_definition_id, outcome_type, target_outcome_type,
  case when time_to_event = 0 then 0
       when time_to_event < 0 then (floor(time_to_event/30)-1)*30
       when time_to_event > 0 then (floor(time_to_event/30)+1)*30 end
union all
--365-day counting for +/- all days
select
target_cohort_definition_id as characterization_target_id, -- renamed
outcome_cohort_definition_id,
outcome_type,
target_outcome_type,
  case when time_to_event = 0 then 0
       when time_to_event < 0 then (floor(time_to_event/365)-1)*365
       when time_to_event > 0 then (floor(time_to_event/365)+1)*365 end as time_to_event,
sum(num_events) as num_events,
'per 365-day' as time_scale
from two_tte
group by target_cohort_definition_id, outcome_cohort_definition_id, outcome_type, target_outcome_type,
  case when time_to_event = 0 then 0
       when time_to_event < 0 then (floor(time_to_event/365)-1)*365
       when time_to_event > 0 then (floor(time_to_event/365)+1)*365 end
) temp
;
ANALYZE two_tte_summary
;

-- ---- sql_server/UpdateVersionNumber.sql ----
DELETE FROM results.package_version;
INSERT INTO results.package_version (version_number) VALUES ('4.0.0');

-- ---- sql_server/migrations/Migration_1-v3_0_0_store_version.sql ----
-- Database migrations for verion 0.3.0
-- This migration updates the schema:
 -- 1. to store the charcterization version
 -- 2. Add a migrations table for supporting database migrations
-- Create table indicating version number of ddl
DROP TABLE IF EXISTS results.package_version;
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE results.package_version (
    version_number VARCHAR(50) PRIMARY KEY
);

-- ---- sql_server/migrations/Migration_2-v4_0_0_table_change.sql ----
-- ===========================
-- 1) Create target_attrition table
-- ===========================
DROP TABLE IF EXISTS results.target_attrition;
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE results.target_attrition(
  characterization_target_id BIGINT,
  attr_order	INT,
  attr_reason	VARCHAR(100),
  n_events	BIGINT,
  n_people	BIGINT,
  database_id	VARCHAR(100),
  setting_id VARCHAR(50),
  PRIMARY KEY (setting_id, database_id, characterization_target_id, attr_order)
);
-- ===========================
-- ===========================
-- 2) Create case_attrition table
-- ===========================
DROP TABLE IF EXISTS results.case_attrition;
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE results.case_attrition(
  characterization_case_id BIGINT,
  attr_order	INT,
  attr_reason	VARCHAR(100),
  n_events	BIGINT,
  n_people	BIGINT,
  database_id	VARCHAR(100),
  setting_id VARCHAR(50),
  PRIMARY KEY (setting_id, database_id, characterization_case_id, attr_order)
);
-- ===========================
-- ===========================
-- 3) Create target_count table
-- ===========================
DROP TABLE IF EXISTS results.target_counts;
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE results.target_counts(
  characterization_target_id BIGINT,
  n_events BIGINT,
  n_people BIGINT,
  database_id VARCHAR(100),
  setting_id VARCHAR(50),
  PRIMARY KEY (setting_id, database_id, characterization_target_id)
);
-- ===========================
-- ===========================
-- 4) Create case_count table
-- ===========================
DROP TABLE IF EXISTS results.case_counts;
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE results.case_counts(
  characterization_case_id BIGINT,
  cohort_type VARCHAR(50),
  n_events BIGINT,
  n_people BIGINT,
  database_id VARCHAR(100),
  setting_id VARCHAR(50),
  PRIMARY KEY (setting_id, database_id, characterization_case_id, cohort_type)
);
-- ===========================
-- ===========================
-- 5) Rename target_cohort_definition_id to characterization_target_id
-- ===========================
-- dechallenge_rechallenge/rechallenge_fail_case_series/time_to_event
-- Change to target_cohort_definition_id characterization_target_id
ALTER TABLE  results.dechallenge_rechallenge
RENAME COLUMN target_cohort_definition_id to characterization_target_id;
ALTER TABLE  results.rechallenge_fail_case_series
RENAME COLUMN target_cohort_definition_id to characterization_target_id;
ALTER TABLE  results.time_to_event
RENAME COLUMN target_cohort_definition_id to characterization_target_id;
-- ===========================
-- 6) Add columns in target_settings
-- ===========================
-- target_settings: add
--    nesting_cohort_id bigint / min_age int / max_age int
--    study_start date / study_end date / gender_concept_ids varchar(100)
--    time_to_event_settings bit / dechallenge_rechallenge_settings bit
--    target_baseline_settings bit / risk_factor_settings bit / case_series_settings bit
ALTER TABLE results.target_settings
 ADD COLUMN nesting_cohort_id BIGINT;
ALTER TABLE results.target_settings
 ADD COLUMN min_age INT;
ALTER TABLE results.target_settings
 ADD COLUMN max_age INT;
ALTER TABLE results.target_settings
 ADD COLUMN study_start CHAR(8);
ALTER TABLE results.target_settings
 ADD COLUMN study_end CHAR(8);
ALTER TABLE results.target_settings
 ADD COLUMN gender_concept_ids VARCHAR(100);
ALTER TABLE results.target_settings
 ADD COLUMN time_to_event_settings CHAR(1);
ALTER TABLE results.target_settings
 ADD COLUMN dechallenge_rechallenge_settings CHAR(1);
ALTER TABLE results.target_settings
 ADD COLUMN target_baseline_settings CHAR(1);
ALTER TABLE results.target_settings
 ADD COLUMN risk_factor_settings CHAR(1);
ALTER TABLE results.target_settings
 ADD COLUMN case_series_settings CHAR(1);
-- ===========================
-- 7) Add/remove columns in case_settings
-- ===========================
-- case_settings:
--   remove: runtype
ALTER TABLE results.case_settings DROP COLUMN runtype;
--   add: risk_factor_settings varchar(50) / case_series_settings varchar(50)
ALTER TABLE results.case_settings
 ADD COLUMN risk_factor_settings CHAR(1);
ALTER TABLE results.case_settings
 ADD COLUMN case_series_settings CHAR(1);
-- ===========================
-- 8) Add included to rechallenge_fail_case_series
-- ===========================
ALTER TABLE results.rechallenge_fail_case_series
 ADD COLUMN included CHAR(1);
-- ===========================
-- 8) Add new settings tables
-- ===========================
CREATE TABLE results.time_to_event_settings(
  setting_id VARCHAR(50),
  database_id	VARCHAR(100),
  characterization_target_id BIGINT,
  outcome_id BIGINT,
  PRIMARY KEY (setting_id, database_id,characterization_target_id, outcome_id)
);
CREATE TABLE results.dechallenge_rechallenge_settings(
  setting_id VARCHAR(50),
  database_id	VARCHAR(100),
  characterization_target_id BIGINT,
  outcome_id BIGINT,
  PRIMARY KEY (setting_id, database_id,characterization_target_id, outcome_id)
);
