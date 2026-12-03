-- Combined DashboardExport SQL (55 files from rendered_pg/DashboardExport/inst/sql)

-- ---- sql_server/analyses/1342.sql ----
-- 2342 Number of records by visit_detail_concept_id by age decile
INSERT INTO results.achilles_results
SELECT
	242 AS analysis_id,
    vo.visit_detail_concept_id AS stratum_1,
    FLOOR((EXTRACT(YEAR FROM vo.visit_detail_start_date) - p.year_of_birth) / 10) AS stratum_2,
    CAST(NULL AS VARCHAR(255)) AS stratum_3,
    CAST(NULL AS VARCHAR(255)) AS stratum_4,
    CAST(NULL AS VARCHAR(255)) AS stratum_5,
    COUNT(*) AS count_value
FROM cdm.person p
JOIN cdm.visit_detail vo
    ON p.person_id = vo.person_id
JOIN cdm.observation_period op
    ON vo.person_id = op.person_id
    AND vo.visit_detail_start_date >= op.observation_period_start_date
    AND vo.visit_detail_start_date <= op.observation_period_end_date
WHERE visit_detail_concept_id != 0
GROUP BY
    vo.visit_detail_concept_id,
    FLOOR((EXTRACT(YEAR FROM vo.visit_detail_start_date) - p.year_of_birth) / 10)
;

-- ---- sql_server/analyses/1343.sql ----
-- 1343 Number of records by visit_detail_concept_id by ICH age group
-- If day and/or month of birth are not given, then these are set to 1.
WITH cte1 AS (
    SELECT
        person_id,
        TO_DATE(TO_CHAR(year_of_birth,'0000')||'-'||TO_CHAR(coalesce(month_of_birth, 1),'00')||'-'||TO_CHAR(coalesce(day_of_birth, 1)
        ,'00'), 'YYYY-MM-DD') as date_of_birth
    FROM cdm.person
), cte2 as (
    SELECT
        p.person_id,
        vo.visit_detail_concept_id,
        (CAST(vo.visit_detail_start_date AS DATE) - CAST(p.date_of_birth AS DATE)) AS age_days,
        (EXTRACT(YEAR FROM CAST(vo.visit_detail_start_date AS DATE)) - EXTRACT(YEAR FROM CAST(p.date_of_birth AS DATE))) AS age_years
    FROM cte1 p
    JOIN cdm.visit_detail vo
        ON p.person_id = vo.person_id
    JOIN cdm.observation_period op
        ON vo.person_id = op.person_id
        AND vo.visit_detail_start_date >= op.observation_period_start_date
        AND vo.visit_detail_start_date <= op.observation_period_end_date
    WHERE (EXTRACT(YEAR FROM CAST(vo.visit_detail_start_date AS DATE)) - EXTRACT(YEAR FROM CAST(p.date_of_birth AS DATE))) < 19
        AND visit_detail_concept_id != 0
), cte3 as (
    SELECT *,
        case
            when age_days < 0
                then 'Negative age'
            when age_days < 28
                then 'Term newborn infants (0 to 27 days)*'
            when age_years < 2
                then 'Infants and toddlers (28 days to 23 months)*'
            when age_years < 12
                then 'Children (2 to 11 years)'
            when age_years < 19
                then 'Adolescents (12 to 18 years)'
        end as age_group
    from cte2
)
INSERT INTO results.achilles_results
    select
        243 as analysis_id,
        visit_detail_concept_id as stratum_1,
        age_group as stratum_2,
        CAST(NULL AS VARCHAR(255)) AS stratum_3,
        CAST(NULL AS VARCHAR(255)) AS stratum_4,
        CAST(NULL AS VARCHAR(255)) AS stratum_5,
        COUNT(*) as count_value
    from cte3
    group by visit_detail_concept_id, age_group
;

-- ---- sql_server/analyses/1830.sql ----
-- 1830	Number of descendant measurement occurrence records, by measurement_concept_id
INSERT INTO results.achilles_results
SELECT
    1830 as analysis_id,
    CAST(co.measurement_concept_id AS VARCHAR(255)) AS stratum_1,
    cast(null as varchar(255)) AS stratum_2,
    cast(null as varchar(255)) as stratum_3,
    cast(null as varchar(255)) as stratum_4,
    cast(null as varchar(255)) as stratum_5,
    c.DRC as count_value
FROM cdm.measurement co
JOIN (
    SELECT ca.ancestor_concept_id AS concept_id, COUNT(*) AS DRC
    FROM cdm.measurement co
    JOIN cdm.concept_ancestor ca
        ON ca.descendant_concept_id = co.measurement_concept_id
    GROUP BY ca.ancestor_concept_id
) c
    ON c.concept_id = co.measurement_concept_id
GROUP BY co.measurement_concept_id, c.DRC
;

-- ---- sql_server/analyses/1842.sql ----
-- 1842 Number of records by measurement_concept_id by age decile
INSERT INTO results.achilles_results
SELECT
    1842 AS analysis_id,
    m.measurement_concept_id AS stratum_1,
    FLOOR((EXTRACT(YEAR FROM m.measurement_date) - p.year_of_birth) / 10) AS stratum_2,
    CAST(NULL AS VARCHAR(255)) AS stratum_3,
    CAST(NULL AS VARCHAR(255)) AS stratum_4,
    CAST(NULL AS VARCHAR(255)) AS stratum_5,
    COUNT(*) AS count_value
FROM cdm.person p
JOIN cdm.measurement m
    ON p.person_id = m.person_id
JOIN cdm.observation_period op
    ON m.person_id = op.person_id
    AND m.measurement_date >= op.observation_period_start_date
    AND m.measurement_date <= op.observation_period_end_date
WHERE measurement_concept_id != 0
GROUP BY
    m.measurement_concept_id,
    FLOOR((EXTRACT(YEAR FROM m.measurement_date) - p.year_of_birth) / 10)
;

-- ---- sql_server/analyses/1843.sql ----
-- 1843 Number of records by measurement_concept_id by ICH age group
-- If day and/or month of birth are not given, then these are set to 1.
WITH cte1 AS (
    SELECT
        person_id,
        TO_DATE(TO_CHAR(year_of_birth,'0000')||'-'||TO_CHAR(coalesce(month_of_birth, 1),'00')||'-'||TO_CHAR(coalesce(day_of_birth, 1)
        ,'00'), 'YYYY-MM-DD') as date_of_birth
    FROM cdm.person
), cte2 as (
    SELECT
        p.person_id,
        m.measurement_concept_id,
        (CAST(m.measurement_date AS DATE) - CAST(p.date_of_birth AS DATE)) AS age_days,
        (EXTRACT(YEAR FROM CAST(m.measurement_date AS DATE)) - EXTRACT(YEAR FROM CAST(p.date_of_birth AS DATE))) AS age_years
    FROM cte1 p
    JOIN cdm.measurement m
        ON p.person_id = m.person_id
    JOIN cdm.observation_period op
        ON m.person_id = op.person_id
        AND m.measurement_date >= op.observation_period_start_date
        AND m.measurement_date <= op.observation_period_end_date
    WHERE (EXTRACT(YEAR FROM CAST(m.measurement_date AS DATE)) - EXTRACT(YEAR FROM CAST(p.date_of_birth AS DATE))) < 19
        AND measurement_concept_id != 0
), cte3 as (
    SELECT *,
        case
            when age_days < 0
                then 'Negative age'
            when age_days < 28
                then 'Term newborn infants (0 to 27 days)*'
            when age_years < 2
                then 'Infants and toddlers (28 days to 23 months)*'
            when age_years < 12
                then 'Children (2 to 11 years)'
            when age_years < 19
                then 'Adolescents (12 to 18 years)'
        end as age_group
    from cte2
)
INSERT INTO results.achilles_results
    select
        1843 as analysis_id,
        measurement_concept_id as stratum_1,
        age_group as stratum_2,
        CAST(NULL AS VARCHAR(255)) AS stratum_3,
        CAST(NULL AS VARCHAR(255)) AS stratum_4,
        CAST(NULL AS VARCHAR(255)) AS stratum_5,
        COUNT(*) AS count_value
    from cte3
    group by measurement_concept_id, age_group
;

-- ---- sql_server/analyses/2130.sql ----
-- 2130	Number of descendant device exposure records, by device_concept_id
INSERT INTO results.achilles_results
SELECT
    2130 as analysis_id,
    CAST(co.device_concept_id AS VARCHAR(255)) AS stratum_1,
    cast(null as varchar(255)) AS stratum_2,
    cast(null as varchar(255)) as stratum_3,
    cast(null as varchar(255)) as stratum_4,
    cast(null as varchar(255)) as stratum_5,
    c.DRC as count_value
FROM cdm.device_exposure co
JOIN (
    SELECT ca.ancestor_concept_id AS concept_id, COUNT(*) AS DRC
    FROM cdm.device_exposure co
    JOIN cdm.concept_ancestor ca
        ON ca.descendant_concept_id = co.device_concept_id
    GROUP BY ca.ancestor_concept_id
) c
    ON c.concept_id = co.device_concept_id
GROUP BY co.device_concept_id, c.DRC
;

-- ---- sql_server/analyses/2142.sql ----
-- 2142 Number of records by device_concept_id by age decile
INSERT INTO results.achilles_results
SELECT 
	2142 AS analysis_id,
    de.device_concept_id AS stratum_1,
    FLOOR((EXTRACT(YEAR FROM de.device_exposure_start_date) - p.year_of_birth) / 10) AS stratum_2,
    CAST(NULL AS VARCHAR(255)) AS stratum_3,
    CAST(NULL AS VARCHAR(255)) AS stratum_4,
    CAST(NULL AS VARCHAR(255)) AS stratum_5,
    COUNT(*) AS count_value
FROM cdm.person p
JOIN cdm.device_exposure de
    ON p.person_id = de.person_id
JOIN cdm.observation_period op
    ON de.person_id = op.person_id
    AND de.device_exposure_start_date >= op.observation_period_start_date
    AND de.device_exposure_start_date <= op.observation_period_end_date
WHERE device_concept_id != 0
GROUP BY 
    de.device_concept_id,
    FLOOR((EXTRACT(YEAR FROM de.device_exposure_start_date) - p.year_of_birth) / 10)
;

-- ---- sql_server/analyses/2143.sql ----
-- 2143 Number of records by device_concept_id by ICH age group
-- If day and/or month of birth are not given, then these are set to 1.
WITH cte1 AS (
    SELECT 
        person_id,
        TO_DATE(TO_CHAR(year_of_birth,'0000')||'-'||TO_CHAR(coalesce(month_of_birth, 1),'00')||'-'||TO_CHAR(coalesce(day_of_birth, 1)
        ,'00'), 'YYYY-MM-DD') as date_of_birth
    FROM cdm.person
), cte2 as (
    SELECT 
        p.person_id,
        de.device_concept_id,
        (CAST(de.device_exposure_start_date AS DATE) - CAST(p.date_of_birth AS DATE)) AS age_days,
        (EXTRACT(YEAR FROM CAST(de.device_exposure_start_date AS DATE)) - EXTRACT(YEAR FROM CAST(p.date_of_birth AS DATE))) AS age_years
    FROM cte1 p
    JOIN cdm.device_exposure de
        ON p.person_id = de.person_id
    JOIN cdm.observation_period op
        ON de.person_id = op.person_id
        AND de.device_exposure_start_date >= op.observation_period_start_date
        AND de.device_exposure_start_date <= op.observation_period_end_date
    WHERE (EXTRACT(YEAR FROM CAST(de.device_exposure_start_date AS DATE)) - EXTRACT(YEAR FROM CAST(p.date_of_birth AS DATE))) < 19
        AND device_concept_id != 0
), cte3 as (
    SELECT *,
        case
            when age_days < 0
                then 'Negative age'
            when age_days < 28
                then 'Term newborn infants (0 to 27 days)*'
            when age_years < 2
                then 'Infants and toddlers (28 days to 23 months)*'
            when age_years < 12
                then 'Children (2 to 11 years)'
            when age_years < 19
                then 'Adolescents (12 to 18 years)'
        end as age_group
    from cte2
)
INSERT INTO results.achilles_results
    select 
        2143 as analysis_id,
        device_concept_id as stratum_1,
        age_group as stratum_2,
        CAST(NULL AS VARCHAR(255)) AS stratum_3,
        CAST(NULL AS VARCHAR(255)) AS stratum_4,
        CAST(NULL AS VARCHAR(255)) AS stratum_5,
        COUNT(*) as count_value
    from cte3
    group by device_concept_id, age_group
;

-- ---- sql_server/analyses/2300.sql ----
-- 2300	Number of persons with at least one episode occurrence, by episode_concept_id
INSERT INTO results.achilles_results
SELECT 
	2300 AS analysis_id,
	CAST(ep.episode_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(DISTINCT ep.person_id) AS count_value
FROM 
	cdm.episode ep
JOIN 
	cdm.observation_period op 
ON 
	ep.person_id = op.person_id
AND 
	ep.episode_start_date >= op.observation_period_start_date
AND 
	ep.episode_start_date <= op.observation_period_end_date
GROUP BY 
	ep.episode_concept_id;

-- ---- sql_server/analyses/2301.sql ----
-- 2301 Number of episode records, by episode_concept_id
INSERT INTO results.achilles_results
SELECT 
	2301 AS analysis_id,
	CAST(ep.episode_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(ep.person_id) AS count_value
FROM 
	cdm.episode ep
JOIN 
	cdm.observation_period op 
ON 
	ep.person_id = op.person_id
AND 
	ep.episode_start_date >= op.observation_period_start_date
AND 
	ep.episode_start_date <= op.observation_period_end_date
GROUP BY 
	ep.episode_concept_id;

-- ---- sql_server/analyses/2305.sql ----
-- 2305 Number of episode records, by episode_concept_id by episode_type_concept_id
INSERT INTO results.achilles_results
SELECT 
	2305 AS analysis_id,
	CAST(ep.episode_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(ep.episode_type_concept_id AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(ep.person_id) AS count_value
FROM 
	cdm.episode ep
JOIN 
	cdm.observation_period op
ON 
	ep.person_id = op.person_id
AND 
	ep.episode_start_date >= op.observation_period_start_date
AND 
	ep.episode_start_date <= op.observation_period_end_date
GROUP BY 
	ep.episode_concept_id,
	ep.episode_type_concept_id
;

-- ---- sql_server/analyses/2306.sql ----
-- 2306 Distribution of age by episode_concept_id (by gender_concept_id)
with cte as (
  SELECT 
    ep.episode_concept_id AS subject_id,
    p.gender_concept_id,
    ep.episode_start_year - p.year_of_birth AS count_value
  FROM 
    cdm.person p
  JOIN (
    SELECT 
      ep.person_id,
      ep.episode_concept_id,
      MIN(EXTRACT(YEAR FROM ep.episode_start_date)) AS episode_start_year
    FROM 
      cdm.episode ep
    JOIN 
      cdm.observation_period op 
    ON 
      ep.person_id = op.person_id
    AND 
      ep.episode_start_date >= op.observation_period_start_date
    AND 
      ep.episode_start_date <= op.observation_period_end_date
    GROUP BY 
      ep.person_id,
      ep.episode_concept_id
    ) ep 
  ON 
    p.person_id = ep.person_id
), overallStats as
(
  SELECT
    subject_id as stratum1_id,
    gender_concept_id as stratum2_id,
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  FROM cte
	GROUP BY subject_id, gender_concept_id
),
statsView (stratum1_id, stratum2_id, count_value, total, rn) as
(
  SELECT
    subject_id as stratum1_id,
    gender_concept_id as stratum2_id,
    count_value,
    COUNT(*) as total,
    row_number() over (partition by subject_id, gender_concept_id order by count_value) as rn
  FROM cte
  GROUP BY subject_id, gender_concept_id, count_value
),
priorStats (stratum1_id, stratum2_id, count_value, total, accumulated) as
(
  SELECT
    s.stratum1_id,
    s.stratum2_id,
    s.count_value,
    s.total,
    sum(p.total) as accumulated
  FROM statsView s
  JOIN statsView p on s.stratum1_id = p.stratum1_id and s.stratum2_id = p.stratum2_id and p.rn <= s.rn
  GROUP BY s.stratum1_id, s.stratum2_id, s.count_value, s.total, s.rn
)
INSERT INTO results.achilles_results_dist
SELECT 
  2306 as analysis_id,
  CAST(o.stratum1_id AS VARCHAR(255)) AS stratum_1,
  CAST(o.stratum2_id AS VARCHAR(255)) AS stratum_2,
  CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
  o.total as count_value,
  o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value else o.max_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value else o.max_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value else o.max_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value else o.max_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value else o.max_value end) as p90_value
FROM priorStats p
JOIN overallStats o on p.stratum1_id = o.stratum1_id and p.stratum2_id = o.stratum2_id 
GROUP BY o.stratum1_id, o.stratum2_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;

-- ---- sql_server/analyses/2320.sql ----
-- 2320	Number of episode records by episode start month
WITH rawData AS (
  SELECT 
    EXTRACT(YEAR FROM ep.episode_start_date) * 100 + EXTRACT(MONTH FROM ep.episode_start_date) AS stratum_1,
    COUNT(ep.person_id) AS count_value
  FROM cdm.episode ep
  JOIN cdm.observation_period op 
    ON ep.person_id = op.person_id
    AND ep.episode_start_date >= op.observation_period_start_date
    AND ep.episode_start_date <= op.observation_period_end_date
  GROUP BY 
    EXTRACT(YEAR FROM ep.episode_start_date) * 100 + EXTRACT(MONTH FROM ep.episode_start_date)
)
INSERT INTO results.achilles_results
SELECT
	2320 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM 
	rawData;

-- ---- sql_server/analyses/2322.sql ----
-- 2322	Number of episode records, by episode_concept_id and episode_object_concept_id
INSERT INTO results.achilles_results
SELECT
	2322 AS analysis_id,
	CAST(ep.episode_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(ep.episode_object_concept_id AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM 
	cdm.episode ep
JOIN 
	cdm.observation_period op 
ON 
	ep.person_id = op.person_id
AND 
	ep.episode_start_date >= op.observation_period_start_date
AND 
	ep.episode_start_date <= op.observation_period_end_date		
GROUP BY 
	ep.episode_concept_id,
	ep.episode_object_concept_id
;

-- ---- sql_server/analyses/2330.sql ----
-- 2330	Number of descendant episode records, by episode_concept_id
INSERT INTO results.achilles_results
SELECT
    2330 as analysis_id,
    CAST(ep.episode_concept_id AS VARCHAR(255)) AS stratum_1,
    cast(null as varchar(255)) AS stratum_2,
    cast(null as varchar(255)) as stratum_3,
    cast(null as varchar(255)) as stratum_4,
    cast(null as varchar(255)) as stratum_5,
    c.DRC as count_value
FROM cdm.episode ep
    JOIN (
    SELECT ca.ancestor_concept_id AS concept_id, COUNT(*) AS DRC
    FROM cdm.episode ep
    JOIN cdm.concept_ancestor ca
    ON ca.descendant_concept_id = ep.episode_concept_id
    GROUP BY ca.ancestor_concept_id
    ) c
ON c.concept_id = ep.episode_concept_id
GROUP BY ep.episode_concept_id, c.DRC
;

-- ---- sql_server/analyses/2342.sql ----
-- 2342 Number of records by episode_concept_id by age decile
INSERT INTO results.achilles_results
SELECT
  2342 AS analysis_id,
  ep.episode_concept_id AS stratum_1,
  FLOOR((EXTRACT(YEAR FROM ep.episode_start_date) - p.year_of_birth) / 10) AS stratum_2,
  CAST(NULL AS VARCHAR(255)) AS stratum_3,
  CAST(NULL AS VARCHAR(255)) AS stratum_4,
  CAST(NULL AS VARCHAR(255)) AS stratum_5,
  COUNT(*) AS count_value
FROM cdm.person p
JOIN cdm.episode ep
  ON p.person_id = ep.person_id
JOIN cdm.observation_period op
  ON ep.person_id = op.person_id
  AND ep.episode_start_date >= op.observation_period_start_date
  AND ep.episode_start_date <= op.observation_period_end_date
WHERE episode_concept_id != 0
GROUP BY
  ep.episode_concept_id,
  FLOOR((EXTRACT(YEAR FROM ep.episode_start_date) - p.year_of_birth) / 10)
;

-- ---- sql_server/analyses/2343.sql ----
-- 2343 Number of records by episode_concept_id by ICH age group
-- If day and/or month of birth are not given, then these are set to 1.
WITH cte1 AS (
  SELECT
    person_id,
    TO_DATE(TO_CHAR(year_of_birth,'0000')||'-'||TO_CHAR(coalesce(month_of_birth, 1),'00')||'-'||TO_CHAR(coalesce(day_of_birth, 1)
    ,'00'), 'YYYY-MM-DD') as date_of_birth
  FROM cdm.person
), cte2 as (
  SELECT
    p.person_id,
    ep.episode_concept_id,
    (CAST(ep.episode_start_date AS DATE) - CAST(p.date_of_birth AS DATE)) AS age_days,
    (EXTRACT(YEAR FROM CAST(ep.episode_start_date AS DATE)) - EXTRACT(YEAR FROM CAST(p.date_of_birth AS DATE))) AS age_years
  FROM cte1 p
  JOIN cdm.episode ep
    ON p.person_id = ep.person_id
  JOIN cdm.observation_period op
    ON ep.person_id = op.person_id
    AND ep.episode_start_date >= op.observation_period_start_date
    AND ep.episode_start_date <= op.observation_period_end_date
  WHERE (EXTRACT(YEAR FROM CAST(ep.episode_start_date AS DATE)) - EXTRACT(YEAR FROM CAST(p.date_of_birth AS DATE))) < 19
    AND episode_concept_id != 0
), cte3 as (
  SELECT *,
    case
      when age_days < 0
          then 'Negative age'
      when age_days < 28
          then 'Term newborn infants (0 to 27 days)*'
      when age_years < 2
          then 'Infants and toddlers (28 days to 23 months)*'
      when age_years < 12
          then 'Children (2 to 11 years)'
      when age_years < 19
          then 'Adolescents (12 to 18 years)'
    end as age_group
  from cte2
)
INSERT INTO results.achilles_results
select
  2343 as analysis_id,
  episode_concept_id as stratum_1,
  age_group as stratum_2,
  CAST(NULL AS VARCHAR(255)) AS stratum_3,
  CAST(NULL AS VARCHAR(255)) AS stratum_4,
  CAST(NULL AS VARCHAR(255)) AS stratum_5,
  COUNT(*) as count_value
from cte3
group by episode_concept_id, age_group
;

-- ---- sql_server/analyses/242.sql ----
-- 242 Number of records by visit_concept_id by age decile
INSERT INTO results.achilles_results
SELECT
	242 AS analysis_id,
    vo.visit_concept_id AS stratum_1,
    FLOOR((EXTRACT(YEAR FROM vo.visit_start_date) - p.year_of_birth) / 10) AS stratum_2,
    CAST(NULL AS VARCHAR(255)) AS stratum_3,
    CAST(NULL AS VARCHAR(255)) AS stratum_4,
    CAST(NULL AS VARCHAR(255)) AS stratum_5,
    COUNT(*) AS count_value
FROM cdm.person p
JOIN cdm.visit_occurrence vo
    ON p.person_id = vo.person_id
JOIN cdm.observation_period op
    ON vo.person_id = op.person_id
    AND vo.visit_start_date >= op.observation_period_start_date
    AND vo.visit_start_date <= op.observation_period_end_date
WHERE visit_concept_id != 0
GROUP BY
    vo.visit_concept_id,
    FLOOR((EXTRACT(YEAR FROM vo.visit_start_date) - p.year_of_birth) / 10)
;

-- ---- sql_server/analyses/243.sql ----
-- 243 Number of records by visit_concept_id by ICH age group
-- If day and/or month of birth are not given, then these are set to 1.
WITH cte1 AS (
    SELECT
        person_id,
        TO_DATE(TO_CHAR(year_of_birth,'0000')||'-'||TO_CHAR(coalesce(month_of_birth, 1),'00')||'-'||TO_CHAR(coalesce(day_of_birth, 1)
        ,'00'), 'YYYY-MM-DD') as date_of_birth
    FROM cdm.person
), cte2 as (
    SELECT
        p.person_id,
        vo.visit_concept_id,
        (CAST(vo.visit_start_date AS DATE) - CAST(p.date_of_birth AS DATE)) AS age_days,
        (EXTRACT(YEAR FROM CAST(vo.visit_start_date AS DATE)) - EXTRACT(YEAR FROM CAST(p.date_of_birth AS DATE))) AS age_years
    FROM cte1 p
    JOIN cdm.visit_occurrence vo
        ON p.person_id = vo.person_id
    JOIN cdm.observation_period op
        ON vo.person_id = op.person_id
        AND vo.visit_start_date >= op.observation_period_start_date
        AND vo.visit_start_date <= op.observation_period_end_date
    WHERE (EXTRACT(YEAR FROM CAST(vo.visit_start_date AS DATE)) - EXTRACT(YEAR FROM CAST(p.date_of_birth AS DATE))) < 19
        AND visit_concept_id != 0
), cte3 as (
    SELECT *,
        case
            when age_days < 0
                then 'Negative age'
            when age_days < 28
                then 'Term newborn infants (0 to 27 days)*'
            when age_years < 2
                then 'Infants and toddlers (28 days to 23 months)*'
            when age_years < 12
                then 'Children (2 to 11 years)'
            when age_years < 19
                then 'Adolescents (12 to 18 years)'
        end as age_group
    from cte2
)
INSERT INTO results.achilles_results
    select
        243 as analysis_id,
        visit_concept_id as stratum_1,
        age_group as stratum_2,
        CAST(NULL AS VARCHAR(255)) AS stratum_3,
        CAST(NULL AS VARCHAR(255)) AS stratum_4,
        CAST(NULL AS VARCHAR(255)) AS stratum_5,
        COUNT(*) as count_value
    from cte3
    group by visit_concept_id, age_group
;

-- ---- sql_server/analyses/3001.sql ----
-- Number of records per fact_relationship.relationship_concept_id
INSERT INTO results.achilles_results
SELECT 
	3001 AS analysis_id,
	fr.relationship_concept_id AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM cdm.fact_relationship fr
GROUP BY fr.relationship_concept_id;

-- ---- sql_server/analyses/3100.sql ----
-- 3100	Number of persons by pregnancy outcome
INSERT INTO results.achilles_results
SELECT 
	3100 AS analysis_id,
	CAST(pet.pregnancy_outcome AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(DISTINCT pet.person_id) AS count_value
FROM 
	cdm.pregnancy pet
-- JOIN 
-- 	cdm.observation_period op 
-- ON 
-- 	pet.person_id = op.person_id
-- AND 
-- 	pet.pregnancy_start_date >= op.observation_period_start_date
-- AND 
-- 	pet.pregnancy_start_date <= op.observation_period_end_date
GROUP BY 
	pet.pregnancy_outcome;

-- ---- sql_server/analyses/3101.sql ----
-- 3101 Number of records by pregnancy outcome
INSERT INTO results.achilles_results
SELECT 
	3101 AS analysis_id,
	CAST(pet.pregnancy_outcome AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(pet.person_id) AS count_value
FROM 
	cdm.pregnancy pet
-- JOIN 
-- 	cdm.observation_period op 
-- ON 
-- 	pet.person_id = op.person_id
-- AND 
-- 	pet.pregnancy_start_date >= op.observation_period_start_date
-- AND 
-- 	pet.pregnancy_start_date <= op.observation_period_end_date
GROUP BY 
	pet.pregnancy_outcome;

-- ---- sql_server/analyses/3106.sql ----
-- 3106 Distribution of age at pregnancy start
with cte as (
  SELECT 
    pet.person_id,
    (EXTRACT(YEAR FROM CAST(COALESCE(
        CAST(p.birth_datetime AS DATE), 
        CAST(CONCAT(
            p.year_of_birth,
            COALESCE(
                RIGHT('0' || CAST(p.month_of_birth AS VARCHAR), 2),
                '01'
            ),
            COALESCE(
                RIGHT('0' || CAST(p.day_of_birth AS VARCHAR), 2),
                '01'
            )
        ) AS DATE)
      )
     AS DATE)) - EXTRACT(YEAR FROM CAST(pet.pregnancy_start_date AS DATE))) AS count_value
  FROM
    cdm.pregnancy pet
  JOIN cdm.person p on pet.person_id = p.person_id
  -- JOIN 
  --   cdm.observation_period op 
  -- ON 
  --   pet.person_id = op.person_id
  -- AND 
  --   pet.pregnancy_start_date >= op.observation_period_start_date
  -- AND 
  --   pet.pregnancy_start_date <= op.observation_period_end_date
), overallStats as
(
  SELECT
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  FROM cte
),
statsView (count_value, total, rn) as
(
  SELECT
    count_value,
    COUNT(*) as total,
    row_number() over (order by count_value) as rn
  FROM cte
  GROUP BY count_value
),
priorStats (count_value, total, accumulated) as
(
  SELECT
    s.count_value,
    s.total,
    sum(p.total) as accumulated
  FROM statsView s
  JOIN statsView p on p.rn <= s.rn
  GROUP BY s.count_value, s.total, s.rn
)
INSERT INTO results.achilles_results_dist
SELECT 
  3106 as analysis_id,
  CAST(NULL AS VARCHAR(255)) AS stratum_1,
  CAST(NULL AS VARCHAR(255)) AS stratum_2,
  CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
  o.total as count_value,
  o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value else o.max_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value else o.max_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value else o.max_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value else o.max_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value else o.max_value end) as p90_value
FROM priorStats p
CROSS JOIN overallStats o
GROUP BY o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;

-- ---- sql_server/analyses/3111.sql ----
-- 3111 Distribution of length of pregnancy in days
with cte as (
  SELECT 
    pet.gestational_length_in_day AS count_value
  FROM 
    cdm.pregnancy pet
  -- JOIN 
  --   cdm.observation_period op 
  -- ON 
  --   pet.person_id = op.person_id
  -- AND 
  --   pet.pregnancy_start_date >= op.observation_period_start_date
  -- AND 
  --   pet.pregnancy_start_date <= op.observation_period_end_date
), overallStats as
(
  SELECT
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  FROM cte
),
statsView (count_value, total, rn) as
(
  SELECT
    count_value,
    COUNT(*) as total,
    row_number() over (order by count_value) as rn
  FROM cte
  GROUP BY count_value
),
priorStats (count_value, total, accumulated) as
(
  SELECT
    s.count_value,
    s.total,
    sum(p.total) as accumulated
  FROM statsView s
  JOIN statsView p on p.rn <= s.rn
  GROUP BY s.count_value, s.total, s.rn
)
INSERT INTO results.achilles_results_dist
SELECT 
  3111 as analysis_id,
  CAST(NULL AS VARCHAR(255)) AS stratum_1,
  CAST(NULL AS VARCHAR(255)) AS stratum_2,
  CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
  o.total as count_value,
  o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value else o.max_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value else o.max_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value else o.max_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value else o.max_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value else o.max_value end) as p90_value
FROM priorStats p
CROSS JOIN overallStats o
GROUP BY o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;

-- ---- sql_server/analyses/3120.sql ----
-- 3120	Number of pregnancy records by start month
WITH rawData AS (
  SELECT 
    EXTRACT(YEAR FROM pet.pregnancy_start_date) * 100 + EXTRACT(MONTH FROM pet.pregnancy_start_date) AS stratum_1,
    COUNT(pet.person_id) AS count_value
  FROM cdm.pregnancy pet
  -- JOIN cdm.observation_period op 
  --   ON pet.person_id = op.person_id
  --   AND pet.pregnancy_start_date >= op.observation_period_start_date
  --   AND pet.pregnancy_start_date <= op.observation_period_end_date
  GROUP BY 
    EXTRACT(YEAR FROM pet.pregnancy_start_date) * 100 + EXTRACT(MONTH FROM pet.pregnancy_start_date)
)
INSERT INTO results.achilles_results
SELECT
	3120 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM 
	rawData;

-- ---- sql_server/analyses/3143.sql ----
-- 3143 Number of pregnancy records by age decile
WITH cte AS (
  SELECT
    pet.pregnancy_id,
    (EXTRACT(YEAR FROM CAST(COALESCE(
        CAST(p.birth_datetime AS DATE), 
        CAST(CONCAT(
            p.year_of_birth,
            COALESCE(
                RIGHT('0' || CAST(p.month_of_birth AS VARCHAR), 2),
                '01'
            ),
            COALESCE(
                RIGHT('0' || CAST(p.day_of_birth AS VARCHAR), 2),
                '01'
            )
        ) AS DATE)
      )
     AS DATE)) - EXTRACT(YEAR FROM CAST(pet.pregnancy_start_date AS DATE))) AS age_at_pregnancy_start
  FROM cdm.person p
  JOIN cdm.pregnancy pet
    ON p.person_id = pet.person_id
-- JOIN cdm.observation_period op
--   ON pet.person_id = op.person_id
--   AND pet.pregnancy_start_date >= op.observation_period_start_date
--   AND pet.pregnancy_start_date <= op.observation_period_end_date
)
INSERT INTO results.achilles_results
SELECT
  3143 AS analysis_id,
  FLOOR(age_at_pregnancy_start / 10) AS stratum_1,
  CAST(NULL AS VARCHAR(255)) AS stratum_2,
  CAST(NULL AS VARCHAR(255)) AS stratum_3,
  CAST(NULL AS VARCHAR(255)) AS stratum_4,
  CAST(NULL AS VARCHAR(255)) AS stratum_5,
  COUNT(*) AS count_value
FROM cte
GROUP BY
  age_at_pregnancy_start
;

-- ---- sql_server/analyses/3150.sql ----
-- 3150 Number of persons by pregnancy mode delivery
INSERT INTO results.achilles_results
SELECT 
	3150 AS analysis_id,
	CAST(pet.pregnancy_mode_delivery AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(DISTINCT pet.person_id) AS count_value
FROM 
	cdm.pregnancy pet
-- JOIN 
-- 	cdm.observation_period op 
-- ON 
-- 	pet.person_id = op.person_id
-- AND 
-- 	pet.pregnancy_start_date >= op.observation_period_start_date
-- AND 
-- 	pet.pregnancy_start_date <= op.observation_period_end_date
GROUP BY 
	pet.pregnancy_mode_delivery;

-- ---- sql_server/analyses/3151.sql ----
-- 3151 Number of records by pregnancy mode delivery
INSERT INTO results.achilles_results
SELECT 
	3151 AS analysis_id,
	CAST(pet.pregnancy_mode_delivery AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(pet.person_id) AS count_value
FROM 
	cdm.pregnancy pet
-- JOIN 
-- 	cdm.observation_period op 
-- ON 
-- 	pet.person_id = op.person_id
-- AND 
-- 	pet.pregnancy_start_date >= op.observation_period_start_date
-- AND 
-- 	pet.pregnancy_start_date <= op.observation_period_end_date
GROUP BY 
	pet.pregnancy_mode_delivery;

-- ---- sql_server/analyses/3152.sql ----
-- 3152 Number of persons by pregnancy single
INSERT INTO results.achilles_results
SELECT 
	3152 AS analysis_id,
	CAST(pet.pregnancy_single AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(DISTINCT pet.person_id) AS count_value
FROM 
	cdm.pregnancy pet
-- JOIN 
-- 	cdm.observation_period op 
-- ON 
-- 	pet.person_id = op.person_id
-- AND 
-- 	pet.pregnancy_start_date >= op.observation_period_start_date
-- AND 
-- 	pet.pregnancy_start_date <= op.observation_period_end_date
GROUP BY 
	pet.pregnancy_single;

-- ---- sql_server/analyses/3153.sql ----
-- 3153 Number of records by pregnancy mode delivery
INSERT INTO results.achilles_results
SELECT 
	3153 AS analysis_id,
	CAST(pet.pregnancy_single AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(pet.person_id) AS count_value
FROM 
	cdm.pregnancy pet
-- JOIN 
-- 	cdm.observation_period op 
-- ON 
-- 	pet.person_id = op.person_id
-- AND 
-- 	pet.pregnancy_start_date >= op.observation_period_start_date
-- AND 
-- 	pet.pregnancy_start_date <= op.observation_period_end_date
GROUP BY 
	pet.pregnancy_single;

-- ---- sql_server/analyses/3154.sql ----
-- 3154 Number of pregnancies with linked children
INSERT INTO results.achilles_results
SELECT 
	3154 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(DISTINCT pregnancy_id) AS count_value
FROM
	cdm.infant
;

-- ---- sql_server/analyses/3155.sql ----
-- 3155 Distribution of length of observation period among children linked to pregnancy
with cte as (
  SELECT 
    (CAST(op.observation_period_end_date AS DATE) - CAST(op.observation_period_start_date AS DATE)) as count_value
  FROM 
    cdm.infant
  JOIN 
    cdm.observation_period op 
  ON 
    infant.person_id = op.person_id
-- AND 
--   pet.pregnancy_start_date >= op.observation_period_start_date
-- AND 
--   pet.pregnancy_start_date <= op.observation_period_end_date
), overallStats as
(
  SELECT
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  FROM cte
),
statsView (count_value, total, rn) as
(
  SELECT
    count_value,
    COUNT(*) as total,
    row_number() over (order by count_value) as rn
  FROM cte
  GROUP BY count_value
),
priorStats (count_value, total, accumulated) as
(
  SELECT
    s.count_value,
    s.total,
    sum(p.total) as accumulated
  FROM statsView s
  JOIN statsView p on p.rn <= s.rn
  GROUP BY s.count_value, s.total, s.rn
)
INSERT INTO results.achilles_results_dist
SELECT 
  3155 as analysis_id,
  CAST(NULL AS VARCHAR(255)) AS stratum_1,
  CAST(NULL AS VARCHAR(255)) AS stratum_2,
  CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
  o.total as count_value,
  o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value else o.max_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value else o.max_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value else o.max_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value else o.max_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value else o.max_value end) as p90_value
FROM priorStats p
CROSS JOIN overallStats o
GROUP BY o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;

-- ---- sql_server/analyses/3156.sql ----
-- 3156 Number of pregnancies per person
with cte as (
  SELECT
    pet.person_id,
    COUNT(*) AS count_value
  FROM 
    cdm.pregnancy pet
  -- JOIN 
  --   cdm.observation_period op 
  -- ON 
  --   pet.person_id = op.person_id
  -- AND 
  --   pet.pregnancy_start_date >= op.observation_period_start_date
  -- AND 
  --   pet.pregnancy_start_date <= op.observation_period_end_date
  GROUP BY 
    pet.person_id
), overallStats as
(
  SELECT
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  FROM cte
),
statsView (count_value, total, rn) as
(
  SELECT
    count_value,
    COUNT(*) as total,
    row_number() over (order by count_value) as rn
  FROM cte
  GROUP BY count_value
),
priorStats (count_value, total, accumulated) as
(
  SELECT
    s.count_value,
    s.total,
    sum(p.total) as accumulated
  FROM statsView s
  JOIN statsView p on p.rn <= s.rn
  GROUP BY s.count_value, s.total, s.rn
)
INSERT INTO results.achilles_results_dist
SELECT 
  3156 as analysis_id,
  CAST(NULL AS VARCHAR(255)) AS stratum_1,
  CAST(NULL AS VARCHAR(255)) AS stratum_2,
  CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
  o.total as count_value,
  o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value else o.max_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value else o.max_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value else o.max_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value else o.max_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value else o.max_value end) as p90_value
FROM priorStats p
CROSS JOIN overallStats o
GROUP BY o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;

-- ---- sql_server/analyses/430.sql ----
-- 430	Number of descendant condition occurrence records,by condition_concept_id
INSERT INTO results.achilles_results
SELECT
    430 as analysis_id,
    CAST(co.CONDITION_CONCEPT_ID AS VARCHAR(255)) AS stratum_1,
    cast(null as varchar(255)) AS stratum_2,
    cast(null as varchar(255)) as stratum_3,
    cast(null as varchar(255)) as stratum_4,
    cast(null as varchar(255)) as stratum_5,
    c.DRC as count_value
FROM cdm.CONDITION_OCCURRENCE co
JOIN (
    SELECT ca.ANCESTOR_CONCEPT_ID AS CONCEPT_ID, COUNT(*) AS DRC
    FROM cdm.CONDITION_OCCURRENCE co
    JOIN cdm.CONCEPT_ANCESTOR ca
        ON ca.DESCENDANT_CONCEPT_ID = co.CONDITION_CONCEPT_ID
    GROUP BY ca.ANCESTOR_CONCEPT_ID
) c
    ON c.CONCEPT_ID = co.CONDITION_CONCEPT_ID
GROUP BY co.CONDITION_CONCEPT_ID, c.DRC
;

-- ---- sql_server/analyses/442.sql ----
-- 442 Number of records by condition_concept_id by age decile
INSERT INTO results.achilles_results
SELECT 
	442 AS analysis_id,
    co.condition_concept_id AS stratum_1,
    FLOOR((EXTRACT(YEAR FROM co.condition_start_date) - p.year_of_birth) / 10) AS stratum_2,
    CAST(NULL AS VARCHAR(255)) AS stratum_3,
    CAST(NULL AS VARCHAR(255)) AS stratum_4,
    CAST(NULL AS VARCHAR(255)) AS stratum_5,
    COUNT(*) AS count_value
FROM cdm.person p
JOIN cdm.condition_occurrence co
    ON p.person_id = co.person_id
JOIN cdm.observation_period op
    ON co.person_id = op.person_id
    AND co.condition_start_date >= op.observation_period_start_date
    AND co.condition_start_date <= op.observation_period_end_date
WHERE condition_concept_id != 0
GROUP BY 
    co.condition_concept_id,
    FLOOR((EXTRACT(YEAR FROM co.condition_start_date) - p.year_of_birth) / 10)
;

-- ---- sql_server/analyses/443.sql ----
-- 443 Number of records by condition_concept_id by ICH age group
-- If day and/or month of birth are not given, then these are set to 1.
WITH cte1 AS (
    SELECT 
        person_id,
        TO_DATE(TO_CHAR(year_of_birth,'0000')||'-'||TO_CHAR(coalesce(month_of_birth, 1),'00')||'-'||TO_CHAR(coalesce(day_of_birth, 1)
        ,'00'), 'YYYY-MM-DD') as date_of_birth
    FROM cdm.person
), cte2 as (
    SELECT 
        p.person_id,
        co.condition_concept_id,
        (CAST(co.condition_start_date AS DATE) - CAST(p.date_of_birth AS DATE)) AS age_days,
        (EXTRACT(YEAR FROM CAST(co.condition_start_date AS DATE)) - EXTRACT(YEAR FROM CAST(p.date_of_birth AS DATE))) AS age_years
    FROM cte1 p
    JOIN cdm.condition_occurrence co
        ON p.person_id = co.person_id
    JOIN cdm.observation_period op
        ON co.person_id = op.person_id
        AND co.condition_start_date >= op.observation_period_start_date
        AND co.condition_start_date <= op.observation_period_end_date
    WHERE (EXTRACT(YEAR FROM CAST(co.condition_start_date AS DATE)) - EXTRACT(YEAR FROM CAST(p.date_of_birth AS DATE))) < 19 
        AND condition_concept_id != 0
), cte3 as (
    SELECT *,
        case
            when age_days < 0
                then 'Negative age'
            when age_days < 28
                then 'Term newborn infants (0 to 27 days)*'
            when age_years < 2
                then 'Infants and toddlers (28 days to 23 months)*'
            when age_years < 12
                then 'Children (2 to 11 years)'
            when age_years < 19
                then 'Adolescents (12 to 18 years)'
        end as age_group
    from cte2
)
INSERT INTO results.achilles_results
    select 
        443 as analysis_id,
        condition_concept_id as stratum_1,
        age_group as stratum_2,
        CAST(NULL AS VARCHAR(255)) AS stratum_3,
        CAST(NULL AS VARCHAR(255)) AS stratum_4,
        CAST(NULL AS VARCHAR(255)) AS stratum_5,
        COUNT(*) as count_value
    from cte3
    group by condition_concept_id, age_group
;

-- ---- sql_server/analyses/444.sql ----
-- 444 Descendant Person Count (DPC) of condition occurrence records, by condition_concept_id
-- This is more accurate than summing person counts of individual concepts (401), because that potentially double counts persons.
INSERT INTO results.achilles_results
SELECT
    444 as analysis_id,
    CAST(ancestor_concept_id AS VARCHAR(255)) AS stratum_1,
    CAST(NULL AS VARCHAR(255)) AS stratum_2,
    CAST(NULL AS VARCHAR(255)) AS stratum_3,
    CAST(NULL AS VARCHAR(255)) AS stratum_4,
    CAST(NULL AS VARCHAR(255)) AS stratum_5,
    COUNT(DISTINCT person_id)  AS count_value -- dpc
FROM cdm.concept_ancestor
JOIN cdm.condition_occurrence
    ON descendant_concept_id = condition_concept_id
GROUP BY ancestor_concept_id
;

-- ---- sql_server/analyses/5000.sql ----
-- CDM Source
WITH ranked_cdm_source AS (
    SELECT *,
       ROW_NUMBER() OVER (ORDER BY cdm_release_date DESC) AS rn
    FROM cdm.cdm_source
)
INSERT INTO results.achilles_results
    SELECT
        5000 as analysis_id,
        cdm_source_name as stratum_1,
        CONCAT(EXTRACT(YEAR FROM source_release_date), '-', RIGHT('0' || EXTRACT(MONTH FROM source_release_date), 2), '-', RIGHT('0' || EXTRACT(DAY FROM source_release_date), 2)) as stratum_2,
        CONCAT(EXTRACT(YEAR FROM cdm_release_date), '-', RIGHT('0' || EXTRACT(MONTH FROM cdm_release_date), 2), '-', RIGHT('0' || EXTRACT(DAY FROM cdm_release_date), 2)) as stratum_3,
        cdm_version as stratum_4,
        vocabulary.vocabulary_version as stratum_5,
        999 as count_value -- needs to be > min_cell_count to pass export
    FROM ranked_cdm_source
    cross join (
        select vocabulary_version 
        from cdm.vocabulary
        where vocabulary_id = 'None'
    ) vocabulary
    WHERE rn = 1
;

-- ---- sql_server/analyses/630.sql ----
-- 630	Number of descendant procedure occurrence records, by procedure_concept_id
INSERT INTO results.achilles_results
SELECT
    630 as analysis_id,
    CAST(co.procedure_concept_id AS VARCHAR(255)) AS stratum_1,
    cast(null as varchar(255)) AS stratum_2,
    cast(null as varchar(255)) as stratum_3,
    cast(null as varchar(255)) as stratum_4,
    cast(null as varchar(255)) as stratum_5,
    c.DRC as count_value
FROM cdm.procedure_occurrence co
JOIN (
    SELECT ca.ancestor_concept_id AS concept_id, COUNT(*) AS DRC
    FROM cdm.procedure_occurrence co
    JOIN cdm.concept_ancestor ca
        ON ca.descendant_concept_id = co.procedure_concept_id
    GROUP BY ca.ancestor_concept_id
) c
    ON c.concept_id = co.procedure_concept_id
GROUP BY co.procedure_concept_id, c.DRC
;

-- ---- sql_server/analyses/642.sql ----
-- 642 Number of records by procedure_concept_id by age decile
INSERT INTO results.achilles_results
SELECT
    642 AS analysis_id,
    po.procedure_concept_id AS stratum_1,
    FLOOR((EXTRACT(YEAR FROM po.procedure_date) - p.year_of_birth) / 10) AS stratum_2,
    CAST(NULL AS VARCHAR(255)) AS stratum_3,
    CAST(NULL AS VARCHAR(255)) AS stratum_4,
    CAST(NULL AS VARCHAR(255)) AS stratum_5,
    COUNT(*) AS count_value
FROM cdm.person p
JOIN cdm.procedure_occurrence po
    ON p.person_id = po.person_id
JOIN cdm.observation_period op
    ON po.person_id = op.person_id
    AND po.procedure_date >= op.observation_period_start_date
    AND po.procedure_date <= op.observation_period_end_date
WHERE procedure_concept_id != 0
GROUP BY
    po.procedure_concept_id,
    FLOOR((EXTRACT(YEAR FROM po.procedure_date) - p.year_of_birth) / 10)
;

-- ---- sql_server/analyses/643.sql ----
-- 643 Number of records by procedure_concept_id by ICH age group
-- If day and/or month of birth are not given, then these are set to 1.
WITH cte1 AS (
    SELECT
        person_id,
        TO_DATE(TO_CHAR(year_of_birth,'0000')||'-'||TO_CHAR(coalesce(month_of_birth, 1),'00')||'-'||TO_CHAR(coalesce(day_of_birth, 1)
        ,'00'), 'YYYY-MM-DD') as date_of_birth
    FROM cdm.person
), cte2 AS (
    SELECT
        p.person_id,
        po.procedure_concept_id,
        (CAST(po.procedure_date AS DATE) - CAST(p.date_of_birth AS DATE)) AS age_days,
        (EXTRACT(YEAR FROM CAST(po.procedure_date AS DATE)) - EXTRACT(YEAR FROM CAST(p.date_of_birth AS DATE))) AS age_years
    FROM cte1 p
    JOIN cdm.procedure_occurrence po
        ON p.person_id = po.person_id
    JOIN cdm.observation_period op
        ON po.person_id = op.person_id
        AND po.procedure_date >= op.observation_period_start_date
        AND po.procedure_date <= op.observation_period_end_date
    WHERE (EXTRACT(YEAR FROM CAST(po.procedure_date AS DATE)) - EXTRACT(YEAR FROM CAST(p.date_of_birth AS DATE))) < 19
        AND procedure_concept_id != 0
), cte3 AS (
    SELECT *,
        case
            when age_days < 0
                then 'Negative age'
            when age_days < 28
                then 'Term newborn infants (0 to 27 days)*'
            when age_years < 2
                then 'Infants and toddlers (28 days to 23 months)*'
            when age_years < 12
                then 'Children (2 to 11 years)'
            when age_years < 19
                then 'Adolescents (12 to 18 years)'
        end as age_group
    from cte2
)
INSERT INTO results.achilles_results
    select
        643 as analysis_id,
        procedure_concept_id as stratum_1,
        age_group as stratum_2,
        CAST(NULL AS VARCHAR(255)) AS stratum_3,
        CAST(NULL AS VARCHAR(255)) AS stratum_4,
        CAST(NULL AS VARCHAR(255)) AS stratum_5,
        COUNT(*) AS count_value
    from cte3
    group by procedure_concept_id, age_group
;

-- ---- sql_server/analyses/730.sql ----
-- 730	Number of descendant drug exposure records, by drug_concept_id
INSERT INTO results.achilles_results
SELECT
    730 as analysis_id,
    CAST(co.drug_concept_id AS VARCHAR(255)) AS stratum_1,
    cast(null as varchar(255)) AS stratum_2,
    cast(null as varchar(255)) as stratum_3,
    cast(null as varchar(255)) as stratum_4,
    cast(null as varchar(255)) as stratum_5,
    c.DRC as count_value
FROM cdm.drug_exposure co
JOIN (
    SELECT ca.ancestor_concept_id AS concept_id, COUNT(*) AS DRC
    FROM cdm.drug_exposure co
    JOIN cdm.concept_ancestor ca
        ON ca.descendant_concept_id = co.drug_concept_id
    GROUP BY ca.ancestor_concept_id
) c
    ON c.concept_id = co.drug_concept_id
GROUP BY co.drug_concept_id, c.DRC
;

-- ---- sql_server/analyses/740.sql ----
-- 740	Number of drug occurrence records, by route_concept_id
INSERT INTO results.achilles_results
SELECT 
    740 AS analysis_id,
    CAST(de.route_concept_id AS VARCHAR(255)) AS stratum_1,
    CAST(NULL AS VARCHAR(255)) AS stratum_2,
    CAST(NULL AS VARCHAR(255)) AS stratum_3,
    CAST(NULL AS VARCHAR(255)) AS stratum_4,
    CAST(NULL AS VARCHAR(255)) AS stratum_5,
    COUNT(*) AS count_value
FROM 
    cdm.drug_exposure de
JOIN cdm.observation_period op 
    ON de.person_id = op.person_id
    AND de.drug_exposure_start_date >= op.observation_period_start_date
    AND de.drug_exposure_start_date <= op.observation_period_end_date
GROUP BY de.route_concept_id
;

-- ---- sql_server/analyses/741.sql ----
-- 741 Number of drug exposure records, by drug_concept_id by route_concept_id
INSERT INTO results.achilles_results
SELECT 
    741 AS analysis_id,
    CAST(de.drug_concept_id AS VARCHAR(255)) AS stratum_1,
    CAST(de.route_concept_id AS VARCHAR(255)) AS stratum_2,
    CAST(NULL AS VARCHAR(255)) AS stratum_3,
    CAST(NULL AS VARCHAR(255)) AS stratum_4,
    CAST(NULL AS VARCHAR(255)) AS stratum_5,
    COUNT(*) AS count_value
FROM 
    cdm.drug_exposure de
JOIN 
    cdm.observation_period op 
    ON de.person_id = op.person_id
    AND de.drug_exposure_start_date >= op.observation_period_start_date
    AND de.drug_exposure_start_date <= op.observation_period_end_date
WHERE route_concept_id IS NOT NULL AND route_concept_id != 0 -- no need to run if no route_concept_id, analysis_id 700 already gives total counts per drug_concept_id
GROUP BY 
    de.drug_concept_id,
    de.route_concept_id
;

-- ---- sql_server/analyses/742.sql ----
-- 742 Number of records by drug_concept_id by age decile
INSERT INTO results.achilles_results
SELECT
    742 AS analysis_id,
    de.drug_concept_id AS stratum_1,
    FLOOR((EXTRACT(YEAR FROM de.drug_exposure_start_date) - p.year_of_birth) / 10) AS stratum_2,
    CAST(NULL AS VARCHAR(255)) AS stratum_3,
    CAST(NULL AS VARCHAR(255)) AS stratum_4,
    CAST(NULL AS VARCHAR(255)) AS stratum_5,
    COUNT(*) AS count_value
FROM cdm.person p
JOIN cdm.drug_exposure de
    ON p.person_id = de.person_id
JOIN cdm.observation_period op
    ON de.person_id = op.person_id
    AND de.drug_exposure_start_date >= op.observation_period_start_date
    AND de.drug_exposure_start_date <= op.observation_period_end_date
WHERE drug_concept_id != 0
GROUP BY
    de.drug_concept_id,
    FLOOR((EXTRACT(YEAR FROM de.drug_exposure_start_date) - p.year_of_birth) / 10)
;

-- ---- sql_server/analyses/743.sql ----
-- 743 Number of records by drug_concept_id by ICH age group
-- If day and/or month of birth are not given, then these are set to 1.
WITH cte1 AS (
    SELECT
        person_id,
        TO_DATE(TO_CHAR(year_of_birth,'0000')||'-'||TO_CHAR(coalesce(month_of_birth, 1),'00')||'-'||TO_CHAR(coalesce(day_of_birth, 1)
        ,'00'), 'YYYY-MM-DD') as date_of_birth
    FROM cdm.person
), cte2 AS (
    SELECT
        p.person_id,
        de.drug_concept_id,
        (CAST(de.drug_exposure_start_date AS DATE) - CAST(p.date_of_birth AS DATE)) AS age_days,
        (EXTRACT(YEAR FROM CAST(de.drug_exposure_start_date AS DATE)) - EXTRACT(YEAR FROM CAST(p.date_of_birth AS DATE))) AS age_years
    FROM cte1 p
    JOIN cdm.drug_exposure de
        ON p.person_id = de.person_id
    JOIN cdm.observation_period op
        ON de.person_id = op.person_id
        AND de.drug_exposure_start_date >= op.observation_period_start_date
        AND de.drug_exposure_start_date <= op.observation_period_end_date
    WHERE (EXTRACT(YEAR FROM CAST(de.drug_exposure_start_date AS DATE)) - EXTRACT(YEAR FROM CAST(p.date_of_birth AS DATE))) < 19
        AND drug_concept_id != 0
), cte3 AS (
    SELECT *,
        case
            when age_days < 0
                then 'Negative age'
            when age_days < 28
                then 'Term newborn infants (0 to 27 days)*'
            when age_years < 2
                then 'Infants and toddlers (28 days to 23 months)*'
            when age_years < 12
                then 'Children (2 to 11 years)'
            when age_years < 19
                then 'Adolescents (12 to 18 years)'
        end as age_group
    from cte2
)
INSERT INTO results.achilles_results
    select
        743 as analysis_id,
        drug_concept_id as stratum_1,
        age_group as stratum_2,
        CAST(NULL AS VARCHAR(255)) AS stratum_3,
        CAST(NULL AS VARCHAR(255)) AS stratum_4,
        CAST(NULL AS VARCHAR(255)) AS stratum_5,
        COUNT(*) AS count_value
    from cte3
    group by drug_concept_id, age_group
;

-- ---- sql_server/analyses/830.sql ----
-- 830	Number of descendant observation occurrence records, by observation_concept_id
INSERT INTO results.achilles_results
SELECT
    830 as analysis_id,
    CAST(co.observation_concept_id AS VARCHAR(255)) AS stratum_1,
    cast(null as varchar(255)) AS stratum_2,
    cast(null as varchar(255)) as stratum_3,
    cast(null as varchar(255)) as stratum_4,
    cast(null as varchar(255)) as stratum_5,
    c.DRC as count_value
FROM cdm.observation co
JOIN (
    SELECT ca.ancestor_concept_id AS concept_id, COUNT(*) AS DRC
    FROM cdm.observation co
    JOIN cdm.concept_ancestor ca
        ON ca.descendant_concept_id = co.observation_concept_id
    GROUP BY ca.ancestor_concept_id
) c
    ON c.concept_id = co.observation_concept_id
GROUP BY co.observation_concept_id, c.DRC
;

-- ---- sql_server/analyses/842.sql ----
-- 842 Number of records by observation_concept_id by age decile
INSERT INTO results.achilles_results
SELECT
    842 AS analysis_id,
    o.observation_concept_id AS stratum_1,
    FLOOR((EXTRACT(YEAR FROM o.observation_date) - p.year_of_birth) / 10) AS stratum_2,
    CAST(NULL AS VARCHAR(255)) AS stratum_3,
    CAST(NULL AS VARCHAR(255)) AS stratum_4,
    CAST(NULL AS VARCHAR(255)) AS stratum_5,
    COUNT(*) AS count_value
FROM cdm.person p
    JOIN cdm.observation o
ON p.person_id = o.person_id
    JOIN cdm.observation_period op
    ON o.person_id = op.person_id
    AND o.observation_date >= op.observation_period_start_date
    AND o.observation_date <= op.observation_period_end_date
WHERE observation_concept_id != 0
GROUP BY
    o.observation_concept_id,
    FLOOR((EXTRACT(YEAR FROM o.observation_date) - p.year_of_birth) / 10)
;

-- ---- sql_server/analyses/843.sql ----
-- 843 Number of records by observation_concept_id by ICH age group
-- If day and/or month of birth are not given, then these are set to 1.
WITH cte1 AS (
    SELECT 
        person_id,
        TO_DATE(TO_CHAR(year_of_birth,'0000')||'-'||TO_CHAR(coalesce(month_of_birth, 1),'00')||'-'||TO_CHAR(coalesce(day_of_birth, 1)
        ,'00'), 'YYYY-MM-DD') as date_of_birth
    FROM cdm.person
), cte2 as (
    SELECT 
        p.person_id,
        o.observation_concept_id,
        (CAST(o.observation_date AS DATE) - CAST(p.date_of_birth AS DATE)) AS age_days,
        (EXTRACT(YEAR FROM CAST(o.observation_date AS DATE)) - EXTRACT(YEAR FROM CAST(p.date_of_birth AS DATE))) AS age_years
    FROM cte1 p
    JOIN cdm.observation o
        ON p.person_id = o.person_id
    JOIN cdm.observation_period op
        ON o.person_id = op.person_id
        AND o.observation_date >= op.observation_period_start_date
        AND o.observation_date <= op.observation_period_end_date
    WHERE (EXTRACT(YEAR FROM CAST(o.observation_date AS DATE)) - EXTRACT(YEAR FROM CAST(p.date_of_birth AS DATE))) < 19
        AND observation_concept_id != 0
), cte3 as (
    SELECT *,
        case
            when age_days < 0
                then 'Negative age'
            when age_days < 28
                then 'Term newborn infants (0 to 27 days)*'
            when age_years < 2
                then 'Infants and toddlers (28 days to 23 months)*'
            when age_years < 12
                then 'Children (2 to 11 years)'
            when age_years < 19
                then 'Adolescents (12 to 18 years)'
        end as age_group
    from cte2
)
INSERT INTO results.achilles_results
    select 
        843 as analysis_id,
        observation_concept_id as stratum_1,
        age_group as stratum_2,
        CAST(NULL AS VARCHAR(255)) AS stratum_3,
        CAST(NULL AS VARCHAR(255)) AS stratum_4,
        CAST(NULL AS VARCHAR(255)) AS stratum_5,
        COUNT(*) as count_value
    from cte3
    group by observation_concept_id, age_group
;

-- ---- sql_server/analyses/942.sql ----
-- 942 Number of records by drug_concept_id by age decile
INSERT INTO results.achilles_results
SELECT
	942 AS analysis_id,
    de.drug_concept_id AS stratum_1,
    FLOOR((EXTRACT(YEAR FROM de.drug_era_start_date) - p.year_of_birth) / 10) AS stratum_2,
    CAST(NULL AS VARCHAR(255)) AS stratum_3,
    CAST(NULL AS VARCHAR(255)) AS stratum_4,
    CAST(NULL AS VARCHAR(255)) AS stratum_5,
    COUNT(*) AS count_value
FROM cdm.person p
JOIN cdm.drug_era de
    ON p.person_id = de.person_id
JOIN cdm.observation_period op
    ON de.person_id = op.person_id
    AND de.drug_era_start_date >= op.observation_period_start_date
    AND de.drug_era_start_date <= op.observation_period_end_date
WHERE drug_concept_id != 0
GROUP BY
    de.drug_concept_id,
    FLOOR((EXTRACT(YEAR FROM de.drug_era_start_date) - p.year_of_birth) / 10)
;

-- ---- sql_server/analyses/943.sql ----
-- 943 Number of records by drug_concept_id by ICH age group
-- If day and/or month of birth are not given, then these are set to 1.
WITH cte1 AS (
    SELECT
        person_id,
        TO_DATE(TO_CHAR(year_of_birth,'0000')||'-'||TO_CHAR(coalesce(month_of_birth, 1),'00')||'-'||TO_CHAR(coalesce(day_of_birth, 1)
        ,'00'), 'YYYY-MM-DD') as date_of_birth
    FROM cdm.person
), cte2 as (
    SELECT
        p.person_id,
        de.drug_concept_id,
        (CAST(de.drug_era_start_date AS DATE) - CAST(p.date_of_birth AS DATE)) AS age_days,
        (EXTRACT(YEAR FROM CAST(de.drug_era_start_date AS DATE)) - EXTRACT(YEAR FROM CAST(p.date_of_birth AS DATE))) AS age_years
    FROM cte1 p
    JOIN cdm.drug_era de
        ON p.person_id = de.person_id
    JOIN cdm.observation_period op
        ON de.person_id = op.person_id
        AND de.drug_era_start_date >= op.observation_period_start_date
        AND de.drug_era_start_date <= op.observation_period_end_date
    WHERE (EXTRACT(YEAR FROM CAST(de.drug_era_start_date AS DATE)) - EXTRACT(YEAR FROM CAST(p.date_of_birth AS DATE))) < 19
        AND drug_concept_id != 0
), cte3 as (
    SELECT *,
        case
            when age_days < 0
                then 'Negative age'
            when age_days < 28
                then 'Term newborn infants (0 to 27 days)*'
            when age_years < 2
                then 'Infants and toddlers (28 days to 23 months)*'
            when age_years < 12
                then 'Children (2 to 11 years)'
            when age_years < 19
                then 'Adolescents (12 to 18 years)'
        end as age_group
    from cte2
)
INSERT INTO results.achilles_results
    select
        943 as analysis_id,
        drug_concept_id as stratum_1,
        age_group as stratum_2,
        CAST(NULL AS VARCHAR(255)) AS stratum_3,
        CAST(NULL AS VARCHAR(255)) AS stratum_4,
        CAST(NULL AS VARCHAR(255)) AS stratum_5,
        COUNT(*) as count_value
    from cte3
    group by drug_concept_id, age_group
;

-- ---- sql_server/dashboardExportResults_DDL.sql ----
-- DDLs FOR THE RESULTS Table
DROP TABLE IF EXISTS results.achilles_results;
CREATE TABLE results.achilles_results (
	analysis_id     BIGINT,
	stratum_1_name  VARCHAR(255),
	stratum_2_name  VARCHAR(255),
	stratum_3_name  VARCHAR(255),
	stratum_4_name  VARCHAR(255),
	stratum_5_name  VARCHAR(255),
	count_value     BIGINT
);
DROP TABLE IF EXISTS results.achilles_results_dist;
CREATE TABLE results.achilles_results_dist (
	analysis_id     BIGINT,
	stratum_1_name  VARCHAR(255),
	stratum_2_name  VARCHAR(255),
	stratum_3_name  VARCHAR(255),
	stratum_4_name  VARCHAR(255),
	stratum_5_name  VARCHAR(255),
	count_value     BIGINT,
  min_value       NUMERIC,
  max_value       NUMERIC,
  avg_value       NUMERIC,
  stdev_value     NUMERIC,
  p10_value       NUMERIC,
  p25_value       NUMERIC,
  median_value    NUMERIC,
  p75_value       NUMERIC,
  p90_value       NUMERIC
);

-- ---- sql_server/export.sql ----
-- Export achilles results
-- Combines regular and _dist results into one output and adds custom analyses
-- Analysis 0 with run info, expected as first row in output
SELECT 
  0 as analysis_id,  
  stratum_1 as stratum_1, -- Achilles source name
  CAST('1.0.0' AS VARCHAR(255)) as stratum_2, -- DashboardExport version
  TO_CHAR(CURRENT_DATE, 'YYYYMMDD') as stratum_3, -- Date of export
  stratum_2 as stratum_4, -- Achilles version
  stratum_3 as stratum_5, -- Achilles execution date
  count_value as count_value, -- Achilles distinct person count
  cast(null as NUMERIC) min_value,
  cast(null as NUMERIC) max_value,
  cast(null as NUMERIC) avg_value,
  cast(null as NUMERIC) stdev_value,
  cast(null as NUMERIC) median_value,
  cast(null as NUMERIC) p10_value,
  cast(null as NUMERIC) p25_value,
  cast(null as NUMERIC) P75_value,
  cast(null as NUMERIC) p90_value
FROM results.achilles_results
WHERE analysis_id = 0
UNION
-- Analysis 5000 with CDM source info, for convenience as first row in output
SELECT *,
  cast(null as NUMERIC) min_value,
  cast(null as NUMERIC) max_value,
  cast(null as NUMERIC) avg_value,
  cast(null as NUMERIC) stdev_value,
  cast(null as NUMERIC) median_value,
  cast(null as NUMERIC) p10_value,
  cast(null as NUMERIC) p25_value,
  cast(null as NUMERIC) P75_value,
  cast(null as NUMERIC) p90_value
FROM results.de_results
WHERE analysis_id = 5000
UNION
-- Combine Achilles and DashboardExport analysis results,
-- applying rounding and min cell count.
SELECT
  -- Re-id Achilles analysis_id xx30 to prevent clashes
  CASE 
    WHEN analysis_id in (430,630,730,830,1830,2130) THEN analysis_id + 10
    ELSE analysis_id 
  END as analysis_id,
  stratum_1,
  stratum_2,
  stratum_3,
  stratum_4,
  stratum_5,
  CASE
    -- Round up to nearest 10 in cases of total records by month, or persons in observation period by month
    WHEN analysis_id % 100 = 20 OR analysis_id IN (110, 111, 112) THEN floor((count_value+9)/10)*10
    -- Round up to nearest upper 100 value otherwise
    ELSE floor((count_value+99)/100)*100
  END AS count_value,
  min_value,
  max_value,
  ROUND(CAST(avg_value AS NUMERIC),5) as avg_value,
  ROUND(CAST(stdev_value AS NUMERIC),5) as stdev_value,
  median_value,
  p10_value,
  p25_value,
  P75_value,
  p90_value
FROM (
  -- Regular achilles_results
  SELECT *,
    cast(null as NUMERIC) min_value,
    cast(null as NUMERIC) max_value,
    cast(null as NUMERIC) avg_value,
    cast(null as NUMERIC) stdev_value,
    cast(null as NUMERIC) median_value,
    cast(null as NUMERIC) p10_value,
    cast(null as NUMERIC) p25_value,
    cast(null as NUMERIC) P75_value,
    cast(null as NUMERIC) p90_value
  FROM results.achilles_results
  UNION ALL
  -- Regular achilles_results_dist
  SELECT *
  FROM results.achilles_results_dist
  UNION ALL
  -- DashboardExport-specific analyses
  SELECT *,
    cast(null as NUMERIC) min_value,
    cast(null as NUMERIC) max_value,
    cast(null as NUMERIC) avg_value,
    cast(null as NUMERIC) stdev_value,
    cast(null as NUMERIC) median_value,
    cast(null as NUMERIC) p10_value,
    cast(null as NUMERIC) p25_value,
    cast(null as NUMERIC) P75_value,
    cast(null as NUMERIC) p90_value
  FROM results.de_results
  UNION ALL
  -- DashboardExport-specific dist analyses
  SELECT *
  FROM results.de_results_dist
) ar
WHERE count_value > @min_cell_count
  AND analysis_id NOT IN (0, 5000) -- already exported separately 
  AND analysis_id < 2000000 -- exclude timings
  AND analysis_id IN (0, 1)
;

-- ---- sql_server/getAchillesAnalyses.sql ----
select distinct analysis_id
from results.achilles_results
where analysis_id < 2000000
UNION
select distinct analysis_id
from results.achilles_results_dist
where analysis_id < 2000000

-- ---- sql_server/getAchillesMetadata.sql ----
select
    stratum_1 as achilles_source_name,
    stratum_2 as achilles_version,
    stratum_3 as achilles_execution_date,
    CAST(count_value/1000 as INT) as person_count_thousands
from results.achilles_results
where analysis_id = 0
;
