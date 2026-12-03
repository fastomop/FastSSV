-- Combined SelfControlledCohort SQL (5 files from output/rendered_pg/SelfControlledCohort/inst/sql)

-- ---- sql_server/CleanupTables.sql ----
/************************************************************************
Copyright 2026 Observational Health Data Sciences and Informatics
This file is part of SelfControlledCohort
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
TRUNCATE TABLE scc_outcome_ids;
DROP TABLE IF EXISTS scc_outcome_ids;
TRUNCATE TABLE scc_exposure_ids;
DROP TABLE IF EXISTS scc_exposure_ids;
TRUNCATE TABLE scc_exposure_summary;
DROP TABLE IF EXISTS scc_exposure_summary;
TRUNCATE TABLE scc_outcome_summary;
DROP TABLE IF EXISTS scc_outcome_summary;

-- ---- sql_server/ComputeSccRiskWindows.sql ----
CREATE TABLE IF NOT EXISTS @risk_windows_table (
  person_id BIGINT,
  exposure_id BIGINT,
  analysis_id BIGINT,
  exposure_start_date DATE,
  risk_window_start_exposed DATE,
  risk_window_end_exposed DATE,
  risk_window_start_unexposed DATE,
  risk_window_end_unexposed DATE
);
DELETE FROM @risk_windows_table
WHERE EXISTS (
    SELECT 1
    FROM cdm.drug_era
    WHERE cdm.drug_era.@exposure_id = @risk_windows_table.exposure_id
    AND @risk_windows_table.analysis_id = 1
);
-- Create risk windows
INSERT INTO @risk_windows_table
(
    person_id,
    exposure_id,
    analysis_id,
    exposure_start_date,
    risk_window_start_exposed,
    risk_window_end_exposed,
    risk_window_start_unexposed,
    risk_window_end_unexposed
)
SELECT
    person_id,
    exposure_id,
    1 as analysis_id,
    exposure_start_date,
    risk_window_start_exposed,
    risk_window_end_exposed,
    risk_window_start_unexposed,
    risk_window_end_unexposed
FROM (
	SELECT t1.person_id,
		exposure_id,
		exposure_start_date,
		CASE WHEN
			(exposure_start_date + @risk_window_start_exposed*INTERVAL'1 day') <= op1.observation_period_end_date
		THEN
			(exposure_start_date + @risk_window_start_exposed*INTERVAL'1 day')
	    ELSE
			op1.observation_period_end_date
		END AS risk_window_start_exposed,
		CASE WHEN
			(exposure_start_date + 0 + @risk_window_end_exposed*INTERVAL'1 day') <= op1.observation_period_end_date
		THEN
			(exposure_start_date + 0 + @risk_window_end_exposed*INTERVAL'1 day')
	    ELSE
			op1.observation_period_end_date
		END AS risk_window_end_exposed,
		CASE WHEN
			(exposure_start_date + 0 + @risk_window_start_unexposed*INTERVAL'1 day') >= op1.observation_period_start_date
		THEN
			(exposure_start_date + 0 + @risk_window_start_unexposed*INTERVAL'1 day')
	    ELSE
			op1.observation_period_start_date
		END AS risk_window_start_unexposed,
		CASE WHEN
			(exposure_start_date + @risk_window_end_unexposed*INTERVAL'1 day') >= op1.observation_period_start_date
		THEN
			(exposure_start_date + @risk_window_end_unexposed*INTERVAL'1 day')
	    ELSE
			op1.observation_period_start_date
		END AS risk_window_end_unexposed
	FROM (
		SELECT person_id,
			exposure_id,
			exposure_start_date,
			exposure_end_date
		FROM (
			SELECT et.@exposure_person_id AS person_id,
				et.@exposure_id AS exposure_id,
				et.@exposure_start_date AS exposure_start_date,
				et.@exposure_end_date AS exposure_end_date
			FROM
				cdm.drug_era et
			INNER JOIN scc_exposure_ids sei ON sei.exposure_id = et.@exposure_id 
		) raw_exposures
	) t1
	INNER JOIN cdm.person p1
		ON t1.person_id = p1.person_id
	INNER JOIN cdm.observation_period op1
		ON t1.person_id = op1.person_id
	WHERE t1.exposure_start_date >= op1.observation_period_start_date
		AND t1.exposure_start_date <= op1.observation_period_end_date
		AND exposure_start_date >= TO_DATE('@study_start_date', 'yyyymmdd')
		AND exposure_start_date <= TO_DATE('@study_end_date', 'yyyymmdd')
		AND EXTRACT(YEAR FROM exposure_start_date) - p1.year_of_birth  >= @min_age
		AND EXTRACT(YEAR FROM exposure_start_date) - p1.year_of_birth  <= @max_age
		AND (CAST(exposure_start_date AS DATE) - CAST(op1.observation_period_start_date AS DATE)) >= @washout_window
		AND (CAST(op1.observation_period_end_date AS DATE) - CAST(exposure_start_date AS DATE)) >= @followup_window
) t2
WHERE risk_window_end_exposed >= risk_window_start_exposed
	AND risk_window_end_unexposed >= risk_window_start_unexposed;

-- ---- sql_server/Scc.sql ----
DROP TABLE IF EXISTS scc_exposure_summary;
DROP TABLE IF EXISTS scc_outcome_summary;
CREATE TEMP TABLE scc_exposure_summary
AS
SELECT
exposure_id,
    1 as analysis_id,
	COUNT(DISTINCT person_id) AS num_persons,
	COUNT(*) AS num_exposures,
	SUM(time_at_risk_exposed) / 365.25 AS time_at_risk_exposed,
	SUM(time_at_risk_unexposed) / 365.25 AS time_at_risk_unexposed
FROM
(
	SELECT person_id,
		exposure_id,
		(CAST(risk_window_end_exposed AS DATE) - CAST(risk_window_start_exposed AS DATE)) + 1 AS time_at_risk_exposed,
		(CAST(risk_window_end_unexposed AS DATE) - CAST(risk_window_start_unexposed AS DATE)) + 1 AS time_at_risk_unexposed
	FROM @risk_windows_table
) t1
GROUP BY exposure_id;
ANALYZE scc_exposure_summary
;
CREATE TEMP TABLE scc_outcome_summary
AS
SELECT
1 as analysis_id,
    exposure_id,
	outcome_id,
	SUM(
		CASE WHEN
				outcome_date >= risk_window_start_exposed
			AND
				outcome_date <= risk_window_end_exposed
		THEN
			1
		ELSE
			0
		END
	) AS num_outcomes_exposed,
	SUM(
		CASE WHEN
				outcome_date >= risk_window_start_unexposed
			AND
				outcome_date <= risk_window_end_unexposed
		THEN
			1
		ELSE
			0
		END	) AS num_outcomes_unexposed
FROM
@risk_windows_table risk_windows
INNER JOIN (
	SELECT person_id,
		outcome_id,
		outcome_date
	FROM (
		SELECT ot.@outcome_person_id AS person_id,
			ot.@outcome_id AS outcome_id,
			ot.@outcome_start_date AS outcome_date
		FROM
			results.cohort ot
		INNER JOIN scc_outcome_ids soi ON soi.outcome_id = ot.@outcome_id
	) raw_outcomes
) outcomes
ON risk_windows.person_id = outcomes.person_id
GROUP BY exposure_id,
	outcome_id;
ANALYZE scc_outcome_summary
;
DROP TABLE IF EXISTS full_grid;
CREATE TEMP TABLE full_grid
AS
SELECT
exposure_id,
		num_persons,
		num_exposures,
		time_at_risk_exposed,
		time_at_risk_unexposed,
		outcome_id
FROM
scc_exposure_summary,
(
    SELECT DISTINCT outcome_id
    FROM scc_outcome_summary
    UNION
    SELECT outcome_id
    FROM scc_outcome_ids
) o1;
ANALYZE full_grid
;
CREATE TABLE IF NOT EXISTS @results_table (
    target_cohort_id BIGINT,
    outcome_cohort_id BIGINT,
    analysis_id BIGINT,
    num_persons BIGINT,
    num_exposures BIGINT,
    num_outcomes_exposed BIGINT,
    num_outcomes_unexposed BIGINT,
    time_at_risk_exposed BIGINT,
    time_at_risk_unexposed BIGINT
);
DELETE FROM @results_table
WHERE EXISTS (
    SELECT 1
    FROM full_grid
    WHERE  @results_table.target_cohort_id = full_grid.exposure_id
      AND  @results_table.outcome_cohort_id = full_grid.outcome_id
      AND  @results_table.analysis_id = 1
);
INSERT INTO @results_table (target_cohort_id, outcome_cohort_id, analysis_id, num_persons, num_exposures,
                            num_outcomes_exposed, num_outcomes_unexposed, time_at_risk_exposed, time_at_risk_unexposed)
SELECT
    fg.exposure_id as target_cohort_id,
	fg.outcome_id as outcome_cohort_id,
	1 as analysis_id,
	num_persons,
	num_exposures,
	CASE WHEN outcome_summary.num_outcomes_exposed IS NULL THEN 0 ELSE outcome_summary.num_outcomes_exposed END AS num_outcomes_exposed,
	CASE WHEN outcome_summary.num_outcomes_unexposed IS NULL THEN 0 ELSE outcome_summary.num_outcomes_unexposed END AS num_outcomes_unexposed,
	time_at_risk_exposed,
	time_at_risk_unexposed
FROM full_grid fg
LEFT JOIN scc_outcome_summary outcome_summary
	ON fg.exposure_id = outcome_summary.exposure_id
		AND fg.outcome_id = outcome_summary.outcome_id;

-- ---- sql_server/SccRiskWindowStats.sql ----
--Copyright 2026 Observational Health Data Sciences and Informatics
--
--This file is part of SelfControlledCohort
--
--Licensed under the Apache License, Version 2.0 (the "License");
--you may not use this file except in compliance with the License.
--You may obtain a copy of the License at
--
--    http://www.apache.org/licenses/LICENSE-2.0
--
--Unless required by applicable law or agreed to in writing, software
--distributed under the License is distributed on an "AS IS" BASIS,
--WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
--See the License for the specific language governing permissions and
--limitations under the License.
DROP TABLE IF EXISTS tx_distribution;
DROP TABLE IF EXISTS treatment_times;
DROP TABLE IF EXISTS time_to_dist;
DROP TABLE IF EXISTS time_to_dist_exposed;
DROP TABLE IF EXISTS time_to_dist_unex;
CREATE TEMP TABLE treatment_times
AS
SELECT
exposure_id,
    outcome_id,
    CASE WHEN outcome_date >= risk_window_start_exposed AND outcome_date <= risk_window_end_exposed
        THEN 1
        ELSE 0
    END AS is_exposed_outcome,
    CASE WHEN outcome_date >= risk_window_start_unexposed AND outcome_date <= risk_window_end_unexposed
        THEN 1
        ELSE 0
    END AS is_unexposed_outcome,
    (CAST(risk_window_end_exposed AS DATE) - CAST(risk_window_start_exposed AS DATE)) + 1 AS time_at_risk_exposed,
    abs((CAST(outcome_date AS DATE) - CAST(exposure_start_date AS DATE))) AS time_to_outcome
FROM
@risk_windows_table risk_windows
INNER JOIN (
    SELECT person_id,
        outcome_id,
        outcome_date
    FROM (
        SELECT ot.@outcome_person_id AS person_id,
            ot.@outcome_id AS outcome_id,
            ot.@outcome_start_date AS outcome_date
        FROM
            results.cohort ot
		INNER JOIN scc_outcome_ids soi ON soi.outcome_id = ot.@outcome_id
    ) raw_outcomes
) outcomes ON risk_windows.person_id = outcomes.person_id;
ANALYZE treatment_times
;
CREATE TEMP TABLE tx_distribution 
AS
WITH tx_distribution   AS (SELECT o.exposure_id,
          o.outcome_id,
          o.mean_tx_time as mean,
          coalesce(o.sd_tx_time, 0) AS sd,
          o.min_tx_time as min,
          MIN(CASE WHEN s.accumulated >= .10 * o.total THEN time_at_risk_exposed ELSE o.max_tx_time END) AS p10,
          MIN(CASE WHEN s.accumulated >= .25 * o.total THEN time_at_risk_exposed ELSE o.max_tx_time END) AS p25,
          MIN(CASE WHEN s.accumulated >= .50 * o.total THEN time_at_risk_exposed ELSE o.max_tx_time END) AS median,
          MIN(CASE WHEN s.accumulated >= .75 * o.total THEN time_at_risk_exposed ELSE o.max_tx_time END) AS p75,
          MIN(CASE WHEN s.accumulated >= .90 * o.total THEN time_at_risk_exposed ELSE o.max_tx_time END) AS p90,
          o.max_tx_time as max,
          o.total,
           CAST('time_exposed' as TEXT) as stat_type
   FROM (
          SELECT
                 exposure_id,
                 outcome_id,
                 avg(1.0 * time_at_risk_exposed) AS mean_tx_time,
                 STDDEV(time_at_risk_exposed) AS sd_tx_time,
                 min(time_at_risk_exposed) AS min_tx_time,
                 max(time_at_risk_exposed) AS max_tx_time,
                 COUNT(*) AS total
          FROM treatment_times q
          WHERE q.is_exposed_outcome = 1 OR q.is_unexposed_outcome = 1
          GROUP BY exposure_id, outcome_id
   ) o
   JOIN (
          SELECT exposure_id, outcome_id, time_at_risk_exposed, COUNT(*) AS total,
                 sum(COUNT(*)) OVER (PARTITION BY exposure_id, outcome_id ORDER BY time_at_risk_exposed) AS accumulated
          FROM treatment_times q
          WHERE q.is_exposed_outcome = 1 OR q.is_unexposed_outcome = 1
          GROUP BY exposure_id, outcome_id, time_at_risk_exposed
   ) s on (o.exposure_id = s.exposure_id and o.outcome_id = s.outcome_id)
   GROUP BY o.exposure_id, o.outcome_id, o.total, o.min_tx_time, o.max_tx_time, o.mean_tx_time, o.sd_tx_time
)
 SELECT
* 
FROM
tx_distribution;
ANALYZE tx_distribution ;
CREATE TEMP TABLE time_to_dist 
AS
WITH time_to_dist   AS (SELECT o.exposure_id,
          o.outcome_id,
          o.mean_time_to_outcome as mean,
          coalesce(o.sd_time_to_outcome, 0) AS sd,
          o.min_time_to_outcome as min,
          MIN(CASE WHEN s.accumulated >= .10 * o.total THEN time_to_outcome ELSE o.max_time_to_outcome END) AS p10,
          MIN(CASE WHEN s.accumulated >= .25 * o.total THEN time_to_outcome ELSE o.max_time_to_outcome END) AS p25,
          MIN(CASE WHEN s.accumulated >= .50 * o.total THEN time_to_outcome ELSE o.max_time_to_outcome END) AS median,
          MIN(CASE WHEN s.accumulated >= .75 * o.total THEN time_to_outcome ELSE o.max_time_to_outcome END) AS p75,
          MIN(CASE WHEN s.accumulated >= .90 * o.total THEN time_to_outcome ELSE o.max_time_to_outcome END) AS p90,
          o.max_time_to_outcome as max,
          o.total,
           CAST('time_to_outcome' as TEXT) as stat_type
   FROM (
          SELECT
                 exposure_id,
                 outcome_id,
                 avg(1.0 * time_to_outcome) AS mean_time_to_outcome,
                 STDDEV(time_to_outcome) AS sd_time_to_outcome,
                 min(time_to_outcome) AS min_time_to_outcome,
                 max(time_to_outcome) AS max_time_to_outcome,
                 COUNT(*) AS total
          FROM treatment_times q
          WHERE q.is_exposed_outcome = 1 OR q.is_unexposed_outcome = 1
          GROUP BY exposure_id, outcome_id
   ) o
   JOIN (
          SELECT exposure_id, outcome_id, time_to_outcome, COUNT(*) AS total,
                 sum(COUNT(*)) OVER (PARTITION BY exposure_id, outcome_id ORDER BY time_to_outcome) AS accumulated
          FROM treatment_times q
          WHERE q.is_exposed_outcome = 1 OR q.is_unexposed_outcome = 1
          GROUP BY exposure_id, outcome_id, time_to_outcome
   ) s on (o.exposure_id = s.exposure_id and o.outcome_id = s.outcome_id)
   GROUP BY o.exposure_id, o.outcome_id, o.total, o.min_time_to_outcome, o.max_time_to_outcome, o.mean_time_to_outcome, o.sd_time_to_outcome
)
 SELECT
*, 1 as analysis_id 
FROM
time_to_dist;
ANALYZE time_to_dist ;
CREATE TEMP TABLE time_to_dist_exposed 
AS
WITH time_to_dist_exposed   AS (SELECT o.exposure_id,
          o.outcome_id,
          o.mean_time_to_outcome_exp as mean,
          coalesce(o.sd_time_to_outcome_exp, 0) as sd,
          o.min_time_to_outcome_exp as min,
          MIN(CASE WHEN s.accumulated >= .10 * o.total THEN time_to_outcome ELSE o.max_time_to_outcome_exp END) AS p10,
          MIN(CASE WHEN s.accumulated >= .25 * o.total THEN time_to_outcome ELSE o.max_time_to_outcome_exp END) AS p25,
          MIN(CASE WHEN s.accumulated >= .50 * o.total THEN time_to_outcome ELSE o.max_time_to_outcome_exp END) AS median,
          MIN(CASE WHEN s.accumulated >= .75 * o.total THEN time_to_outcome ELSE o.max_time_to_outcome_exp END) AS p75,
          MIN(CASE WHEN s.accumulated >= .90 * o.total THEN time_to_outcome ELSE o.max_time_to_outcome_exp END) AS p90,
          o.max_time_to_outcome_exp as max,
          o.total,
           CAST('time_to_outcome_exposed' as TEXT) as stat_type
   FROM (
          SELECT
                 exposure_id,
                 outcome_id,
                 avg(1.0 * time_to_outcome) AS mean_time_to_outcome_exp,
                 STDDEV(time_to_outcome) AS sd_time_to_outcome_exp,
                 min(time_to_outcome) AS min_time_to_outcome_exp,
                 max(time_to_outcome) AS max_time_to_outcome_exp,
                 COUNT(*) AS total
          FROM treatment_times q
          WHERE q.is_exposed_outcome = 1
          GROUP BY exposure_id, outcome_id
   ) o
   JOIN (
          SELECT exposure_id, outcome_id, time_to_outcome, COUNT(*) AS total,
                 sum(COUNT(*)) OVER (PARTITION BY exposure_id, outcome_id ORDER BY time_to_outcome) AS accumulated
          FROM treatment_times q
          WHERE q.is_exposed_outcome = 1
          GROUP BY exposure_id, outcome_id, time_to_outcome
   ) s on (o.exposure_id = s.exposure_id and o.outcome_id = s.outcome_id)
   GROUP BY o.exposure_id, o.outcome_id, o.total, o.min_time_to_outcome_exp, o.max_time_to_outcome_exp, o.mean_time_to_outcome_exp, o.sd_time_to_outcome_exp
)
 SELECT
*, 1 as analysis_id  
FROM
time_to_dist_exposed;
ANALYZE time_to_dist_exposed ;
CREATE TEMP TABLE time_to_dist_unex 
AS
WITH time_to_dist_unex   AS (SELECT o.exposure_id,
          o.outcome_id,
          o.mean_time_to_outcome_exp as mean,
          coalesce(o.sd_time_to_outcome_exp, 0) AS sd,
          o.min_time_to_outcome_exp as min,
          MIN(CASE WHEN s.accumulated >= .10 * o.total THEN time_to_outcome ELSE o.max_time_to_outcome_exp END) AS p10,
          MIN(CASE WHEN s.accumulated >= .25 * o.total THEN time_to_outcome ELSE o.max_time_to_outcome_exp END) AS p25,
          MIN(CASE WHEN s.accumulated >= .50 * o.total THEN time_to_outcome ELSE o.max_time_to_outcome_exp END) AS median,
          MIN(CASE WHEN s.accumulated >= .75 * o.total THEN time_to_outcome ELSE o.max_time_to_outcome_exp END) AS p75,
          MIN(CASE WHEN s.accumulated >= .90 * o.total THEN time_to_outcome ELSE o.max_time_to_outcome_exp END) AS p90,
          o.max_time_to_outcome_exp as max,
          o.total,
           CAST('time_to_outcome_unexposed' as TEXT) as stat_type
   FROM (
          SELECT
                 exposure_id,
                 outcome_id,
                 avg(1.0 * time_to_outcome) AS mean_time_to_outcome_exp,
                 STDDEV(time_to_outcome) AS sd_time_to_outcome_exp,
                 min(time_to_outcome) AS min_time_to_outcome_exp,
                 max(time_to_outcome) AS max_time_to_outcome_exp,
                 COUNT(*) AS total
          FROM treatment_times q
          WHERE q.is_unexposed_outcome = 1
          GROUP BY exposure_id, outcome_id
   ) o
   JOIN (
          SELECT exposure_id, outcome_id, time_to_outcome, COUNT(*) AS total,
                 sum(COUNT(*)) OVER (PARTITION BY exposure_id, outcome_id ORDER BY time_to_outcome) AS accumulated
          FROM treatment_times q
          WHERE q.is_unexposed_outcome = 1
          GROUP BY exposure_id, outcome_id, time_to_outcome
   ) s on (o.exposure_id = s.exposure_id and o.outcome_id = s.outcome_id)
   GROUP BY o.exposure_id, o.outcome_id, o.total, o.min_time_to_outcome_exp, o.max_time_to_outcome_exp, o.mean_time_to_outcome_exp, o.sd_time_to_outcome_exp
)
 SELECT
*, 1 as analysis_id 
FROM
time_to_dist_unex;
ANALYZE time_to_dist_unex ;
TRUNCATE TABLE treatment_times;
DROP TABLE treatment_times;

-- ---- sql_server/migrations/Migration_1-2.0.0.sql ----
create table results.scc_analysis_setting (
   analysis_id INT PRIMARY KEY,
   description VARCHAR,
   settings VARCHAR
);
create table results.scc_result (
    database_id VARCHAR NOT NULL,
    analysis_id INT NOT NULL,
    outcome_cohort_id BIGINT NOT NULL,
    target_cohort_id BIGINT NOT NULL,
    rr NUMERIC,
    se_log_rr NUMERIC,
    log_rr NUMERIC,
    lb_95 NUMERIC,
    ub_95 NUMERIC,
    p_value NUMERIC,
    -- calibrated results
    calibrated_rr NUMERIC,
    calibrated_se_log_rr NUMERIC,
    calibrated_log_rr NUMERIC,
    calibrated_lb_95 NUMERIC,
    calibrated_ub_95 NUMERIC,
    calibrated_p_value NUMERIC,
    exposure_calibrated INT,
    c_pt NUMERIC,
    t_pt NUMERIC,
    t_at_risk NUMERIC,
    c_at_risk NUMERIC,
    t_cases NUMERIC,
    c_cases NUMERIC,
    num_exposures NUMERIC,
    num_persons NUMERIC,
    time_at_risk_exposed NUMERIC,
    time_at_risk_unexposed NUMERIC,
    num_outcomes_exposed NUMERIC,
    num_outcomes_unexposed NUMERIC,
    i2 NUMERIC,
    PRIMARY KEY (database_id, analysis_id, outcome_cohort_id, target_cohort_id)
);
create TABLE results.scc_stat (
    database_id VARCHAR NOT NULL,
    analysis_id INT NOT NULL,
    outcome_cohort_id BIGINT NOT NULL,
    target_cohort_id BIGINT NOT NULL,
    stat_type varchar(100),
    mean NUMERIC,
    sd NUMERIC,
    minimum NUMERIC,
    p10 NUMERIC,
    p25 NUMERIC,
    median NUMERIC,
    p75 NUMERIC,
    p90 NUMERIC,
    maximum NUMERIC,
    total NUMERIC,
    PRIMARY KEY (database_id, analysis_id, outcome_cohort_id, target_cohort_id, stat_type)
);
create TABLE results.scc_diagnostics_summary (
    database_id VARCHAR NOT NULL,
    analysis_id INT NOT NULL,
    outcome_cohort_id BIGINT NOT NULL,
    target_cohort_id BIGINT NOT NULL,
    diagnostic_value NUMERIC,
    pass INT,
    diagnostic_name TEXT NOT NULL,
    PRIMARY KEY (database_id, analysis_id, outcome_cohort_id, target_cohort_id, diagnostic_name)
);
create TABLE results.scc_outcome_exposure (
    outcome_cohort_id BIGINT NOT NULL,
    target_cohort_id BIGINT NOT NULL,
    true_effect_size NUMERIC,
    PRIMARY KEY (outcome_cohort_id, target_cohort_id)
);
