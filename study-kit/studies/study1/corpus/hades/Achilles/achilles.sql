-- Combined Achilles SQL (413 files from output/rendered_pg/Achilles/inst/sql/sql_server)

-- ============================================================
-- SECTION: analyses (301 files)
-- ============================================================

-- ---- analyses/0.sql ----
-- 0	cdm name, version of Achilles and date when pre-computations were executed
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_0
 AS
SELECT
0 as analysis_id,  CAST('synpuf' AS VARCHAR(255)) as stratum_1, CAST('1.7.2' AS VARCHAR(255)) as stratum_2, 
CAST(CURRENT_DATE AS VARCHAR(255)) as stratum_3,
cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
COUNT(distinct person_id) as count_value
FROM
cdm.person;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_0
 AS
SELECT
0 as analysis_id, CAST('synpuf' AS VARCHAR(255)) as stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
COUNT(distinct person_id) as count_value, 
  cast(null as NUMERIC) as min_value,
	cast(null as NUMERIC) as max_value,
	cast(null as NUMERIC) as avg_value,
	cast(null as NUMERIC) as stdev_value,
	cast(null as NUMERIC) as median_value,
	cast(null as NUMERIC) as p10_value,
	cast(null as NUMERIC) as p25_value,
	cast(null as NUMERIC) as p75_value,
	cast(null as NUMERIC) as p90_value
FROM
cdm.person;


-- ---- analyses/1.sql ----
-- 1	Number of persons
CREATE TABLE scratch.tmpach_1
 AS
SELECT
1 as analysis_id,  
cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
COUNT(distinct person_id) as count_value
FROM
cdm.person;


-- ---- analyses/2.sql ----
-- 2	Number of persons by gender
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_2
 AS
SELECT
2 as analysis_id, 
CAST(gender_concept_id AS VARCHAR(255)) as stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
COUNT(distinct person_id) as count_value
FROM
cdm.person
group by GENDER_CONCEPT_ID;


-- ---- analyses/3.sql ----
-- 3	Number of persons by year of birth
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_3
 AS
SELECT
3 as analysis_id,  CAST(year_of_birth AS VARCHAR(255)) as stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
COUNT(distinct person_id) as count_value
FROM
cdm.person
group by YEAR_OF_BIRTH;


-- ---- analyses/4.sql ----
-- 4	Number of persons by race
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_4
 AS
SELECT
4 as analysis_id,  CAST(RACE_CONCEPT_ID AS VARCHAR(255)) as stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
COUNT(distinct person_id) as count_value
FROM
cdm.person
group by RACE_CONCEPT_ID;


-- ---- analyses/5.sql ----
-- 5	Number of persons by ethnicity
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_5
 AS
SELECT
5 as analysis_id,  CAST(ETHNICITY_CONCEPT_ID AS VARCHAR(255)) as stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
COUNT(distinct person_id) as count_value
FROM
cdm.person
group by ETHNICITY_CONCEPT_ID;


-- ---- analyses/7.sql ----
-- 7	Number of persons with invalid provider_id
CREATE TABLE scratch.tmpach_7
 AS
SELECT
7 as analysis_id,  
cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
COUNT(p1.person_id) as count_value
FROM
cdm.person p1
	left join cdm.provider pr1
	on p1.provider_id = pr1.provider_id
where p1.provider_id is not null
	and pr1.provider_id is null
;


-- ---- analyses/8.sql ----
-- 8	Number of persons with invalid location_id
CREATE TABLE scratch.tmpach_8
 AS
SELECT
8 as analysis_id,  
cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
COUNT(p1.person_id) as count_value
FROM
cdm.person p1
	left join cdm.location l1
	on p1.location_id = l1.location_id
where p1.location_id is not null
	and l1.location_id is null
;


-- ---- analyses/9.sql ----
-- 9	Number of persons with invalid care_site_id
CREATE TABLE scratch.tmpach_9
 AS
SELECT
9 as analysis_id,  
cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
COUNT(p1.person_id) as count_value
FROM
cdm.person p1
	left join cdm.care_site cs1
	on p1.care_site_id = cs1.care_site_id
where p1.care_site_id is not null
	and cs1.care_site_id is null
;


-- ---- analyses/10.sql ----
-- 10	Number of all persons by year of birth and by gender
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_10
 AS
SELECT
10 as analysis_id,  CAST(year_of_birth AS VARCHAR(255)) as stratum_1,
  CAST(gender_concept_id AS VARCHAR(255)) as stratum_2,
  cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
  COUNT(distinct person_id) as count_value
FROM
cdm.person
group by YEAR_OF_BIRTH, gender_concept_id;


-- ---- analyses/11.sql ----
-- 11	Number of non-deceased persons by year of birth and by gender
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_11
 AS
SELECT
11 as analysis_id,  CAST(P.year_of_birth AS VARCHAR(255)) as stratum_1,
  CAST(P.gender_concept_id AS VARCHAR(255)) as stratum_2,
  cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
  COUNT(distinct P.person_id) as count_value
FROM
cdm.person P
where not exists
(
  select 1
  from cdm.death D
  where P.person_id = D.person_id
)
group by P.YEAR_OF_BIRTH, P.gender_concept_id;


-- ---- analyses/12.sql ----
-- 12	Number of persons by race and ethnicity
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_12
 AS
SELECT
12 as analysis_id, CAST(RACE_CONCEPT_ID AS VARCHAR(255)) as stratum_1, CAST(ETHNICITY_CONCEPT_ID AS VARCHAR(255)) as stratum_2, 
cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
COUNT(distinct person_id) as count_value
FROM
cdm.person
group by RACE_CONCEPT_ID,ETHNICITY_CONCEPT_ID;


-- ---- analyses/101.sql ----
-- 101	Number of persons by age, with age at first observation period
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_101
AS
WITH rawData  AS (
  select
    EXTRACT(YEAR FROM op1.index_date) - p1.YEAR_OF_BIRTH as stratum_1,
    COUNT(p1.person_id) as count_value
  from cdm.person p1
    inner join (select person_id, MIN(observation_period_start_date) as index_date from cdm.observation_period group by PERSON_ID) op1
    on p1.PERSON_ID = op1.PERSON_ID
  group by EXTRACT(YEAR FROM op1.index_date) - p1.YEAR_OF_BIRTH
)
 SELECT
101 as analysis_id,
  CAST(stratum_1 AS VARCHAR(255)) as stratum_1,
  cast(null as varchar(255)) as stratum_2,
  cast(null as varchar(255)) as stratum_3,
  cast(null as varchar(255)) as stratum_4,
  cast(null as varchar(255)) as stratum_5,
  count_value
FROM
rawData;


-- ---- analyses/102.sql ----
-- 102	Number of persons by gender by age, with age at first observation period
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_102
AS
WITH rawData  AS (
  select
    p1.gender_concept_id as stratum_1,
    EXTRACT(YEAR FROM op1.index_date) - p1.YEAR_OF_BIRTH as stratum_2,
    COUNT(p1.person_id) as count_value
  from cdm.person p1
    inner join (select person_id, MIN(observation_period_start_date) as index_date from cdm.observation_period group by PERSON_ID) op1
    on p1.PERSON_ID = op1.PERSON_ID
  group by p1.gender_concept_id, EXTRACT(YEAR FROM op1.index_date) - p1.YEAR_OF_BIRTH)
 SELECT
102 as analysis_id,
  CAST(stratum_1 AS VARCHAR(255)) as stratum_1,
  cast(stratum_2 as varchar(255)) as stratum_2,
  cast(null as varchar(255)) as stratum_3,
  cast(null as varchar(255)) as stratum_4,
  cast(null as varchar(255)) as stratum_5,
  count_value
FROM
rawData;


-- ---- analyses/103.sql ----
-- 103	Distribution of age at first observation period
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TABLE scratch.tmpach_dist_103
AS
WITH rawData (person_id, age_value)  AS (
select p.person_id, 
  MIN(EXTRACT(YEAR FROM observation_period_start_date)) - P.YEAR_OF_BIRTH as age_value
  from cdm.person p
  JOIN cdm.observation_period op on p.person_id = op.person_id
  group by p.person_id, p.year_of_birth
),
overallStats (avg_value, stdev_value, min_value, max_value, total) as
(
  select CAST(avg(1.0 * age_value) AS NUMERIC) as avg_value,
  CAST(STDDEV(age_value) AS NUMERIC) as stdev_value,
  min(age_value) as min_value,
  max(age_value) as max_value,
  COUNT(*) as total
  FROM rawData
),
ageStats (age_value, total, rn) as
(
  select age_value, COUNT(*) as total, row_number() over (order by age_value) as rn
  from rawData
  group by age_value
),
ageStatsPrior (age_value, total, accumulated) as
(
  select s.age_value, s.total, sum(p.total) as accumulated
  from ageStats s
  join ageStats p on p.rn <= s.rn
  group by s.age_value, s.total, s.rn
),
tempResults as
(
  select 103 as analysis_id,
    o.total as count_value,
  	o.min_value,
  	o.max_value,
  	o.avg_value,
  	o.stdev_value,
  	MIN(case when p.accumulated >= .50 * o.total then age_value end) as median_value,
  	MIN(case when p.accumulated >= .10 * o.total then age_value end) as p10_value,
  	MIN(case when p.accumulated >= .25 * o.total then age_value end) as p25_value,
  	MIN(case when p.accumulated >= .75 * o.total then age_value end) as p75_value,
  	MIN(case when p.accumulated >= .90 * o.total then age_value end) as p90_value
  --INTO #tempResults
  from ageStatsPrior p
  CROSS JOIN overallStats o
  GROUP BY o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
)
 SELECT
analysis_id, 
cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5, 
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults
;


-- ---- analyses/104.sql ----
-- 104	Distribution of age at first observation period by gender
--HINT DISTRIBUTE_ON_KEY(stratum_1) 
CREATE TEMP TABLE tempResults_104
AS
WITH rawData (gender_concept_id, age_value)  AS (
  select p.gender_concept_id, MIN(EXTRACT(YEAR FROM observation_period_start_date)) - P.YEAR_OF_BIRTH as age_value
	from cdm.person p
	JOIN cdm.observation_period op on p.person_id = op.person_id
	group by p.person_id,p.gender_concept_id, p.year_of_birth
),
overallStats (gender_concept_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select gender_concept_id,
  CAST(avg(1.0 * age_value) AS NUMERIC) as avg_value,
  CAST(STDDEV(age_value) AS NUMERIC) as stdev_value,
  min(age_value) as min_value,
  max(age_value) as max_value,
  COUNT(*) as total
  FROM rawData
  group by gender_concept_id
),
ageStats (gender_concept_id, age_value, total, rn) as
(
  select gender_concept_id, age_value, COUNT(*) as total, row_number() over (order by age_value) as rn
  FROM rawData
  group by gender_concept_id, age_value
),
ageStatsPrior (gender_concept_id, age_value, total, accumulated) as
(
  select s.gender_concept_id, s.age_value, s.total, sum(p.total) as accumulated
  from ageStats s
  join ageStats p on s.gender_concept_id = p.gender_concept_id and p.rn <= s.rn
  group by s.gender_concept_id, s.age_value, s.total, s.rn
)
 SELECT
104 as analysis_id,
  CAST(o.gender_concept_id AS VARCHAR(255)) as stratum_1,
  o.total as count_value,
  o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then age_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then age_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then age_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then age_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then age_value end) as p90_value
FROM
ageStatsPrior p
join overallStats o on p.gender_concept_id = o.gender_concept_id
GROUP BY o.gender_concept_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_104
;
--HINT DISTRIBUTE_ON_KEY(stratum_1) 
CREATE TABLE scratch.tmpach_dist_104
 AS
SELECT
analysis_id, stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_104
;
truncate table tempResults_104;
drop table tempResults_104;


-- ---- analyses/105.sql ----
-- 105	Length of observation (days) of first observation period
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TEMP TABLE tempObs_105
AS
SELECT
count_value, rn 
FROM
(
  select (CAST(op.observation_period_end_date AS DATE) - CAST(op.observation_period_start_date AS DATE)) as count_value,
	  ROW_NUMBER() over (PARTITION by op.person_id order by op.observation_period_start_date asc) as rn
  from cdm.observation_period op
) A
where rn = 1;
ANALYZE tempObs_105
;
CREATE TEMP TABLE statsView_105
AS
SELECT
count_value, COUNT(*) as total, row_number() over (order by count_value) as rn
FROM
tempObs_105
group by count_value;
ANALYZE statsView_105
;
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TEMP TABLE tempResults_105
AS
WITH overallStats (avg_value, stdev_value, min_value, max_value, total)  AS (
  select CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
  CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
  min(count_value) as min_value,
  max(count_value) as max_value,
  COUNT(*) as total
  from tempObs_105
),
priorStats (count_value, total, accumulated) as
(
  select s.count_value, s.total, sum(p.total) as accumulated
  from statsView_105 s
  join statsView_105 p on p.rn <= s.rn
  group by s.count_value, s.total, s.rn
)
 SELECT
105 as analysis_id,
  o.total as count_value,
  o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value end) as p90_value
FROM
priorStats p
CROSS JOIN overallStats o
GROUP BY o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_105
;
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TABLE scratch.tmpach_dist_105
 AS
SELECT
analysis_id,
cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5, count_value,
min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_105
;
truncate table tempObs_105;
drop table tempObs_105;
truncate table statsView_105;
drop table statsView_105;
truncate table tempResults_105;
drop table tempResults_105;


-- ---- analyses/106.sql ----
-- 106	Length of observation (days) of first observation period by gender
--HINT DISTRIBUTE_ON_KEY(gender_concept_id)
CREATE TEMP TABLE rawData_106
AS
SELECT
p.gender_concept_id, op.count_value
FROM
(
  select person_id, (CAST(op.observation_period_end_date AS DATE) - CAST(op.observation_period_start_date AS DATE)) as count_value,
    ROW_NUMBER() over (PARTITION by op.person_id order by op.observation_period_start_date asc) as rn
  from cdm.observation_period op
) op
JOIN cdm.person p on op.person_id = p.person_id
where op.rn = 1
;
ANALYZE rawData_106
;
--HINT DISTRIBUTE_ON_KEY(gender_concept_id)
CREATE TEMP TABLE tempResults_106
AS
WITH overallStats (gender_concept_id, avg_value, stdev_value, min_value, max_value, total)  AS (
  select gender_concept_id,
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  FROM rawData_106
  group by gender_concept_id
),
statsView (gender_concept_id, count_value, total, rn) as
(
  select gender_concept_id, count_value, COUNT(*) as total, row_number() over (order by count_value) as rn
  FROM rawData_106
  group by gender_concept_id, count_value
),
priorStats (gender_concept_id,count_value, total, accumulated) as
(
  select s.gender_concept_id, s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on s.gender_concept_id = p.gender_concept_id and p.rn <= s.rn
  group by s.gender_concept_id, s.count_value, s.total, s.rn
)
 SELECT
106 as analysis_id,
  CAST(o.gender_concept_id AS VARCHAR(255)) as gender_concept_id,
  o.total as count_value,
  o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value end) as p90_value
FROM
priorStats p
join overallStats o on p.gender_concept_id = o.gender_concept_id
GROUP BY o.gender_concept_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_106
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_106
 AS
SELECT
analysis_id, gender_concept_id as stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_106
;
truncate table rawData_106;
drop table rawData_106;
truncate table tempResults_106;
drop table tempResults_106;


-- ---- analyses/107.sql ----
-- 107	Length of observation (days) of first observation period by age decile
--HINT DISTRIBUTE_ON_KEY(age_decile)
CREATE TEMP TABLE tempResults_107
AS
WITH rawData (age_decile, count_value)  AS (
  select floor((EXTRACT(YEAR FROM op.OBSERVATION_PERIOD_START_DATE) - p.YEAR_OF_BIRTH)/10) as age_decile,
    (CAST(op.observation_period_end_date AS DATE) - CAST(op.observation_period_start_date AS DATE)) as count_value
  FROM
  (
    select person_id, 
  		op.observation_period_start_date,
  		op.observation_period_end_date,
      ROW_NUMBER() over (PARTITION by op.person_id order by op.observation_period_start_date asc) as rn
    from cdm.observation_period op
  ) op
  JOIN cdm.person p on op.person_id = p.person_id
  where op.rn = 1
),
overallStats (age_decile, avg_value, stdev_value, min_value, max_value, total) as
(
  select age_decile,
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
  group by age_decile
),
statsView (age_decile, count_value, total, rn) as
(
  select age_decile,
    count_value, 
		COUNT(*) as total, 
		row_number() over (order by count_value) as rn
  FROM rawData
  group by age_decile, count_value
),
priorStats (age_decile,count_value, total, accumulated) as
(
  select s.age_decile, s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on s.age_decile = p.age_decile and p.rn <= s.rn
  group by s.age_decile, s.count_value, s.total, s.rn
)
 SELECT
107 as analysis_id,
  CAST(o.age_decile AS VARCHAR(255)) as age_decile,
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
FROM
priorStats p
join overallStats o on p.age_decile = o.age_decile
GROUP BY o.age_decile, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_107
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_107
 AS
SELECT
analysis_id, age_decile as stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_107
;
truncate table tempResults_107;
drop table tempResults_107;


-- ---- analyses/108.sql ----
-- 108	Number of persons by length of observation period, in 30d increments
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_108
AS
WITH rawData  AS (
  select
    floor((CAST(op1.observation_period_end_date AS DATE) - CAST(op1.observation_period_start_date AS DATE))/30) as stratum_1,
    COUNT(distinct p1.person_id) as count_value
  from cdm.person p1
    inner join
    (select person_id,
      OBSERVATION_PERIOD_START_DATE,
      OBSERVATION_PERIOD_END_DATE,
      ROW_NUMBER() over (PARTITION by person_id order by observation_period_start_date asc) as rn1
       from cdm.observation_period
    ) op1
    on p1.PERSON_ID = op1.PERSON_ID
    where op1.rn1 = 1
  group by floor((CAST(op1.observation_period_end_date AS DATE) - CAST(op1.observation_period_start_date AS DATE))/30)
)
 SELECT
108 as analysis_id,
  CAST(stratum_1 AS VARCHAR(255)) as stratum_1,
  cast(null as varchar(255)) as stratum_2,
  cast(null as varchar(255)) as stratum_3,
  cast(null as varchar(255)) as stratum_4,
  cast(null as varchar(255)) as stratum_5,
  count_value
FROM
rawData;


-- ---- analyses/109.sql ----
-- 109	Number of persons with continuous observation in each year
--HINT DISTRIBUTE_ON_KEY(stratum_1)
-- generating date key sequences in a cross-dialect compatible fashion
CREATE TABLE scratch.tmpach_109
AS
WITH century   AS (SELECT  CAST('19' as TEXT) num union select '20' num), 
tens as (select '0' num union select '1' num union select '2' num union select '3' num union select '4' num union select '5' num union select '6' num union select '7' num union select '8' num union select '9' num),
ones as (select '0' num union select '1' num union select '2' num union select '3' num union select '4' num union select '5' num union select '6' num union select '7' num union select '8' num union select '9' num),
months as (select '01' as num union select '02' num union select '03' num union select '04' num union select '05' num union select '06' num union select '07' num union select '08' num union select '09' num union select '10' num union select '11' num union select '12' num),
date_keys as (select concat(century.num, tens.num, ones.num,months.num)  obs_month from century cross join tens cross join ones cross join months),
-- From date_keys, we just need each year and the first and last day of each year
ymd as (
select cast(left(obs_month,4) as integer)               as obs_year,
       min(cast(right(left(obs_month,6),2) as integer)) as month_start,
       1                                                as day_start,
       max(cast(right(left(obs_month,6),2) as integer)) as month_end,
       31                                               as day_end
  from date_keys
 where right(left(obs_month,6),2) in ('01','12')
 group by left(obs_month,4)
),
-- This gives us each year and the first and last day of the year 
year_ranges as (
select obs_year,
       TO_DATE(TO_CHAR(obs_year,'0000')||'-'||TO_CHAR(month_start,'00')||'-'||TO_CHAR(day_start,'00'), 'YYYY-MM-DD') obs_year_start,
       TO_DATE(TO_CHAR(obs_year,'0000')||'-'||TO_CHAR(month_end,'00')||'-'||TO_CHAR(day_end,'00'), 'YYYY-MM-DD') obs_year_end
  from ymd
 where obs_year >= (select min(EXTRACT(YEAR FROM observation_period_start_date)) from cdm.observation_period)
   and obs_year <= (select max(EXTRACT(YEAR FROM observation_period_start_date)) from cdm.observation_period)
) 
 SELECT
109                               AS analysis_id,  
	CAST(yr.obs_year AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255))        AS stratum_2, 
	CAST(NULL AS VARCHAR(255))        AS stratum_3, 
	CAST(NULL AS VARCHAR(255))        AS stratum_4, 
	CAST(NULL AS VARCHAR(255))        AS stratum_5,
	COUNT(DISTINCT op.person_id)  AS count_value
FROM
cdm.observation_period op
CROSS JOIN 
	year_ranges yr
WHERE
	op.observation_period_start_date <= yr.obs_year_start
AND
	op.observation_period_end_date   >= yr.obs_year_end
GROUP BY 
	yr.obs_year
;


-- ---- analyses/110.sql ----
-- 110	Number of persons with continuous observation in each month
-- Note: using temp table instead of nested query because this gives vastly improved performance in Oracle
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_110
 AS
SELECT
110 as analysis_id,  
	CAST(t1.obs_month AS VARCHAR(255)) as stratum_1,
	cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(distinct op1.PERSON_ID) as count_value
FROM
cdm.observation_period op1
join 
(
  SELECT DISTINCT 
    EXTRACT(YEAR FROM observation_period_start_date)*100 + EXTRACT(MONTH FROM observation_period_start_date) AS obs_month,
    TO_DATE(TO_CHAR(EXTRACT(YEAR FROM observation_period_start_date),'0000')||'-'||TO_CHAR(EXTRACT(MONTH FROM observation_period_start_date),'00')||'-'||TO_CHAR(1,'00'), 'YYYY-MM-DD')
    AS obs_month_start,
    (DATE_TRUNC('MONTH', observation_period_start_date) + INTERVAL '1 MONTH - 1 day')::DATE AS obs_month_end
  FROM cdm.observation_period
) t1 on	op1.observation_period_start_date <= t1.obs_month_start
	and	op1.observation_period_end_date >= t1.obs_month_end
group by t1.obs_month;


-- ---- analyses/111.sql ----
-- 111	Number of persons by observation period start month
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_111
AS
WITH rawData  AS (
  select
    EXTRACT(YEAR FROM observation_period_start_date)*100 + EXTRACT(MONTH FROM OBSERVATION_PERIOD_START_DATE) as stratum_1,
    COUNT(distinct op1.PERSON_ID) as count_value
  from
    cdm.observation_period op1
  group by EXTRACT(YEAR FROM observation_period_start_date)*100 + EXTRACT(MONTH FROM OBSERVATION_PERIOD_START_DATE)
)
 SELECT
111 as analysis_id,
  CAST(stratum_1 AS VARCHAR(255)) as stratum_1,
  cast(null as varchar(255)) as stratum_2,
  cast(null as varchar(255)) as stratum_3,
  cast(null as varchar(255)) as stratum_4,
  cast(null as varchar(255)) as stratum_5,
  count_value
FROM
rawData;


-- ---- analyses/112.sql ----
-- 112	Number of persons by observation period end month
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_112
AS
WITH rawData  AS (
  select
    EXTRACT(YEAR FROM observation_period_end_date)*100 + EXTRACT(MONTH FROM observation_period_end_date) as stratum_1,
    COUNT(distinct op1.PERSON_ID) as count_value
  from
    cdm.observation_period op1
  group by EXTRACT(YEAR FROM observation_period_end_date)*100 + EXTRACT(MONTH FROM observation_period_end_date)
)
 SELECT
112 as analysis_id,
  CAST(stratum_1 AS VARCHAR(255)) as stratum_1,
  cast(null as varchar(255)) as stratum_2,
  cast(null as varchar(255)) as stratum_3,
  cast(null as varchar(255)) as stratum_4,
  cast(null as varchar(255)) as stratum_5,
  count_value
FROM
rawData;


-- ---- analyses/113.sql ----
-- 113	Number of persons by number of observation periods
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_113
 AS
SELECT
113 as analysis_id,  
	CAST(op1.num_periods AS VARCHAR(255)) as stratum_1, 
	cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(distinct op1.PERSON_ID) as count_value
FROM
(select person_id, COUNT(OBSERVATION_period_start_date) as num_periods from cdm.observation_period group by PERSON_ID) op1
group by op1.num_periods
;


-- ---- analyses/114.sql ----
-- 114	Number of persons with observation period before year-of-birth
CREATE TABLE scratch.tmpach_114
 AS
SELECT
114 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(distinct p1.PERSON_ID) as count_value
FROM
cdm.person p1
	inner join (select person_id, MIN(EXTRACT(YEAR FROM OBSERVATION_period_start_date)) as first_obs_year from cdm.observation_period group by PERSON_ID) op1
	on p1.person_id = op1.person_id
where p1.year_of_birth > op1.first_obs_year
;


-- ---- analyses/115.sql ----
-- 115	Number of persons with observation period end < start
CREATE TABLE scratch.tmpach_115
 AS
SELECT
115 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(op1.PERSON_ID) as count_value
FROM
cdm.observation_period op1
where op1.observation_period_end_date < op1.observation_period_start_date
;


-- ---- analyses/116.sql ----
-- 116	Number of persons with at least one day of observation in each year by gender and age decile
-- Note: using temp table instead of nested query because this gives vastly improved performance in Oracle
CREATE TEMP TABLE temp_dates_116
AS
SELECT
distinct 
  EXTRACT(YEAR FROM observation_period_start_date) as obs_year 
FROM
cdm.observation_period
;
ANALYZE temp_dates_116
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_116
AS
WITH rawData  AS (
  select
    t1.obs_year as stratum_1,
    p1.gender_concept_id as stratum_2,
    floor((t1.obs_year - p1.year_of_birth)/10) as stratum_3,
    COUNT(distinct p1.PERSON_ID) as count_value
  from
    cdm.person p1
    inner join
    cdm.observation_period op1
    on p1.person_id = op1.person_id
    ,
    temp_dates_116 t1
  where EXTRACT(YEAR FROM op1.OBSERVATION_PERIOD_START_DATE) <= t1.obs_year
    and EXTRACT(YEAR FROM op1.OBSERVATION_PERIOD_END_DATE) >= t1.obs_year
  group by t1.obs_year,
    p1.gender_concept_id,
    floor((t1.obs_year - p1.year_of_birth)/10)
)
 SELECT
116 as analysis_id,
  CAST(stratum_1 AS VARCHAR(255)) as stratum_1,
  cast(stratum_2 as varchar(255)) as stratum_2,
  cast(stratum_3 as varchar(255)) as stratum_3,
  cast(null as varchar(255)) as stratum_4,
  cast(null as varchar(255)) as stratum_5,
  count_value
FROM
rawData;
TRUNCATE TABLE temp_dates_116;
DROP TABLE temp_dates_116;


-- ---- analyses/117.sql ----
-- 117	Number of persons with at least one day of observation in each month
--HINT DISTRIBUTE_ON_KEY(stratum_1)
-- generating date key sequences in a cross-dialect compatible fashion
CREATE TABLE scratch.tmpach_117
AS
WITH century   AS (SELECT  CAST('19' as TEXT) num union select '20' num),
tens as (select '0' num union select '1' num union select '2' num union select '3' num union select '4' num union select '5' num union select '6' num union select '7' num union select '8' num union select '9' num),
ones as (select '0' num union select '1' num union select '2' num union select '3' num union select '4' num union select '5' num union select '6' num union select '7' num union select '8' num union select '9' num),
months as (select '01' as num union select '02' num union select '03' num union select '04' num union select '05' num union select '06' num union select '07' num union select '08' num union select '09' num union select '10' num union select '11' num union select '12' num),
date_keys as (select cast(concat(century.num, tens.num, ones.num,months.num) as int) obs_month from century cross join tens cross join ones cross join months)
 SELECT
117 as analysis_id,
	CAST(t1.obs_month AS VARCHAR(255)) as stratum_1,
	cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COALESCE(COUNT(distinct op1.PERSON_ID),0) as count_value
FROM
cdm.observation_period op1
  inner join
  date_keys t1 on
    EXTRACT(YEAR FROM op1.observation_period_start_date)*100 + EXTRACT(MONTH FROM op1.observation_period_start_date) <= t1.obs_month
    and
    EXTRACT(YEAR FROM op1.observation_period_end_date)*100 + EXTRACT(MONTH FROM op1.observation_period_end_date) >= t1.obs_month
group by t1.obs_month
having COALESCE(COUNT(distinct op1.PERSON_ID),0) > 0;


-- ---- analyses/118.sql ----
-- 118  Number of observation period records with invalid person_id
CREATE TABLE scratch.tmpach_118
 AS
SELECT
118 as analysis_id,
  cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
  COUNT(op1.PERSON_ID) as count_value
FROM
cdm.observation_period op1
  left join cdm.person p1
  on p1.person_id = op1.person_id
where p1.person_id is null
;


-- ---- analyses/119.sql ----
-- 119  Number of observation period records by period_type_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_119
 AS
SELECT
119 as analysis_id,
  CAST(op1.period_type_concept_id AS VARCHAR(255)) as stratum_1,
  cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
  COUNT(*) as count_value
FROM
cdm.observation_period op1
group by op1.period_type_concept_id
;


-- ---- analyses/200.sql ----
-- 200	Number of persons with at least one visit occurrence, by visit_concept_id
-- restricted to visits overlapping with observation period
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_200
 AS
SELECT
200 AS analysis_id,
	CAST(vo.visit_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(DISTINCT vo.person_id) AS count_value
FROM
cdm.visit_occurrence vo
JOIN 
	cdm.observation_period op 
ON 
	vo.person_id = op.person_id
AND 
	vo.visit_start_date >= op.observation_period_start_date
AND 
	vo.visit_start_date <= op.observation_period_end_date
GROUP BY 
	vo.visit_concept_id;


-- ---- analyses/201.sql ----
-- 201	Number of visit occurrence records, by visit_concept_id
-- restricted to visits overlapping with observation period
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_201
 AS
SELECT
201 AS analysis_id,
	CAST(vo.visit_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(vo.person_id) AS count_value
FROM
cdm.visit_occurrence vo
JOIN 
	cdm.observation_period op 
ON 
	vo.person_id = op.person_id
AND 
	vo.visit_start_date >= op.observation_period_start_date
AND 
	vo.visit_start_date <= op.observation_period_end_date
GROUP BY 
	vo.visit_concept_id;


-- ---- analyses/202.sql ----
-- 202	Number of persons by visit occurrence start month, by visit_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_202
AS
WITH rawData  AS (
SELECT 
	vo.visit_concept_id AS stratum_1,
	EXTRACT(YEAR FROM vo.visit_start_date) * 100 + EXTRACT(MONTH FROM vo.visit_start_date) AS stratum_2,
	COUNT(DISTINCT vo.person_id) AS count_value
FROM 
	cdm.visit_occurrence vo
JOIN 
	cdm.observation_period op 
ON 
	vo.person_id = op.person_id
AND 
	vo.visit_start_date >= op.observation_period_start_date
AND 
	vo.visit_start_date <= op.observation_period_end_date
GROUP BY 
	vo.visit_concept_id,
	EXTRACT(YEAR FROM vo.visit_start_date) * 100 + EXTRACT(MONTH FROM vo.visit_start_date)
)
 SELECT
202 as analysis_id,
  CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
  CAST(stratum_2 AS VARCHAR(255)) AS stratum_2,
  CAST(NULL AS VARCHAR(255)) AS stratum_3,
  CAST(NULL AS VARCHAR(255)) AS stratum_4,
  CAST(NULL AS VARCHAR(255)) AS stratum_5,
  count_value
FROM
rawData;


-- ---- analyses/203.sql ----
-- 203	Number of distinct visit occurrence concepts per person
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TEMP TABLE tempResults_203
AS
WITH rawData(person_id, count_value)  AS (
SELECT 
	vo.person_id,
	COUNT(DISTINCT vo.visit_concept_id) AS count_value
FROM 
	cdm.visit_occurrence vo
JOIN 
	cdm.observation_period op 
ON 
	vo.person_id = op.person_id
AND 
	vo.visit_start_date >= op.observation_period_start_date
AND 
	vo.visit_start_date <= op.observation_period_end_date
GROUP BY 
	vo.person_id
),
overallStats (avg_value, stdev_value, min_value, max_value, total) as
(
  select CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
),
statsView (count_value, total, rn) as
(
  select count_value, 
  	COUNT(*) as total, 
		row_number() over (order by count_value) as rn
  FROM rawData
  group by count_value
),
priorStats (count_value, total, accumulated) as
(
  select s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on p.rn <= s.rn
  group by s.count_value, s.total, s.rn
)
 SELECT
203 as analysis_id,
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
FROM
priorStats p
CROSS JOIN overallStats o
GROUP BY o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_203
;
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TABLE scratch.tmpach_dist_203
 AS
SELECT
analysis_id, 
cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_203
;
truncate table tempResults_203;
drop table tempResults_203;


-- ---- analyses/204.sql ----
-- 204	Number of persons with at least one visit occurrence, by visit_concept_id by calendar year by gender by age decile
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_204
AS
WITH rawData  AS (
SELECT 
	vo.visit_concept_id AS stratum_1,
	EXTRACT(YEAR FROM vo.visit_start_date) AS stratum_2,
	p.gender_concept_id AS stratum_3,
	FLOOR((EXTRACT(YEAR FROM vo.visit_start_date) - p.year_of_birth) / 10) AS stratum_4,
	COUNT(DISTINCT p.person_id) AS count_value
FROM 
	cdm.person p
JOIN 
	cdm.visit_occurrence vo 
ON 
	p.person_id = vo.person_id
JOIN 
	cdm.observation_period op 
ON 
	vo.person_id = op.person_id
AND 
	vo.visit_start_date >= op.observation_period_start_date
AND 
	vo.visit_start_date <= op.observation_period_end_date
GROUP BY 
	vo.visit_concept_id,
	EXTRACT(YEAR FROM vo.visit_start_date),
	p.gender_concept_id,
	FLOOR((EXTRACT(YEAR FROM vo.visit_start_date) - p.year_of_birth) / 10)
)
 SELECT
204 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(stratum_2 as varchar(255)) AS stratum_2,
	CAST(stratum_3 as varchar(255)) AS stratum_3,
	CAST(stratum_4 as varchar(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/206.sql ----
-- 206	Distribution of age by visit_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TEMP TABLE tempResults_206
AS
WITH rawData (stratum1_id, stratum2_id, count_value)  AS (
SELECT 
	v.visit_concept_id AS stratum1_id,
	p.gender_concept_id AS stratum2_id,
	v.visit_start_year - p.year_of_birth AS count_value
FROM 
	cdm.person p
JOIN (
	SELECT 
		vo.person_id,
		vo.visit_concept_id,
		MIN(EXTRACT(YEAR FROM vo.visit_start_date)) AS visit_start_year
	FROM 
		cdm.visit_occurrence vo
	JOIN 
		cdm.observation_period op 
	ON 
		vo.person_id = op.person_id
	AND 
		vo.visit_start_date >= op.observation_period_start_date
	AND 
		vo.visit_start_date <= op.observation_period_end_date
	GROUP BY 
		vo.person_id,
		vo.visit_concept_id
	) v
ON 
	p.person_id = v.person_id
),
overallStats (stratum1_id, stratum2_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum1_id,
    stratum2_id,
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  FROM rawData
	group by stratum1_id, stratum2_id
),
statsView (stratum1_id, stratum2_id, count_value, total, rn) as
(
  select stratum1_id, stratum2_id, count_value, COUNT(*) as total, row_number() over (partition by stratum1_id, stratum2_id order by count_value) as rn
  FROM rawData
  group by stratum1_id, stratum2_id, count_value
),
priorStats (stratum1_id, stratum2_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.stratum2_id, s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on s.stratum1_id = p.stratum1_id and s.stratum2_id = p.stratum2_id and p.rn <= s.rn
  group by s.stratum1_id, s.stratum2_id, s.count_value, s.total, s.rn
)
 SELECT
206 as analysis_id,
  CAST(o.stratum1_id AS VARCHAR(255)) AS stratum1_id,
  CAST(o.stratum2_id AS VARCHAR(255)) AS stratum2_id,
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
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id and p.stratum2_id = o.stratum2_id 
GROUP BY o.stratum1_id, o.stratum2_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_206
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_206
 AS
SELECT
analysis_id, stratum1_id as stratum_1, stratum2_id as stratum_2, 
cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_206
;
truncate table tempResults_206;
drop table tempResults_206;


-- ---- analyses/207.sql ----
--207	Number of visit records with invalid person_id
CREATE TABLE scratch.tmpach_207
 AS
SELECT
207 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(vo1.PERSON_ID) as count_value
FROM
cdm.visit_occurrence vo1
	left join cdm.person p1
	on p1.person_id = vo1.person_id
where p1.person_id is null
;


-- ---- analyses/209.sql ----
-- 209	Number of visit records with invalid care_site_id
CREATE TABLE scratch.tmpach_209
 AS
SELECT
209 as analysis_id,
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(vo1.PERSON_ID) as count_value
FROM
cdm.visit_occurrence vo1
	left join cdm.care_site cs1
	on vo1.care_site_id = cs1.care_site_id
where vo1.care_site_id is not null
	and cs1.care_site_id is null
;


-- ---- analyses/210.sql ----
-- 210 Number of visit_occurrence records outside a valid observation period
CREATE TABLE scratch.tmpach_210
 AS
SELECT
210 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.visit_occurrence vo
LEFT JOIN 
	cdm.observation_period op 
ON 
	vo.person_id = op.person_id
AND 
	vo.visit_start_date >= op.observation_period_start_date
AND 
	vo.visit_start_date <= op.observation_period_end_date
WHERE 
	op.person_id IS NULL
;


-- ---- analyses/211.sql ----
-- 211	Number of visit records with end date < start date
CREATE TABLE scratch.tmpach_211
 AS
SELECT
211 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(vo1.PERSON_ID) as count_value
FROM
cdm.visit_occurrence vo1
where visit_end_date < visit_start_date
;


-- ---- analyses/212.sql ----
-- 212	Number of persons with at least one visit occurrence by calendar year by gender by age decile
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_212
AS
WITH rawData  AS (
  select
    EXTRACT(YEAR FROM visit_start_date) as stratum_1,
    p1.gender_concept_id as stratum_2,
    floor((EXTRACT(YEAR FROM visit_start_date) - p1.year_of_birth)/10) as stratum_3,
    COUNT(distinct p1.PERSON_ID) as count_value
  from cdm.person p1
  inner join
  cdm.visit_occurrence vo1
  on p1.person_id = vo1.person_id
  group by
    EXTRACT(YEAR FROM visit_start_date),
    p1.gender_concept_id,
    floor((EXTRACT(YEAR FROM visit_start_date) - p1.year_of_birth)/10)
)
 SELECT
212 as analysis_id,
  CAST(stratum_1 AS VARCHAR(255)) as stratum_1,
  cast(stratum_2 as varchar(255)) as stratum_2,
  cast(stratum_3 as varchar(255)) as stratum_3,
  cast(null as varchar(255)) as stratum_4,
  cast(null as varchar(255)) as stratum_5,
  count_value
FROM
rawData;


-- ---- analyses/213.sql ----
-- 213	Distribution of length of stay by visit_concept_id
-- restrict to visits inside observation period
--HINT DISTRIBUTE_ON_KEY(stratum_id) 
CREATE TEMP TABLE tempResults_213
AS
WITH rawData(stratum_id, count_value)  AS (
  select visit_concept_id AS stratum_id, (CAST(visit_end_date AS DATE) - CAST(visit_start_date AS DATE)) as count_value
  from cdm.visit_occurrence vo inner join 
  cdm.observation_period op on vo.person_id = op.person_id
  -- only include events that occur during observation period
  where vo.visit_start_date >= op.observation_period_start_date and
  COALESCE(vo.visit_end_date,vo.visit_start_date) <= op.observation_period_end_date
),
overallStats (stratum_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum_id,
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  FROM rawData
  group by stratum_id
),
statsView (stratum_id, count_value, total, rn) as
(
  select stratum_id, count_value, COUNT(*) as total, row_number() over (order by count_value) as rn
  FROM rawData
  group by stratum_id, count_value
),
priorStats (stratum_id, count_value, total, accumulated) as
(
  select s.stratum_id, s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on s.stratum_id = p.stratum_id and p.rn <= s.rn
  group by s.stratum_id, s.count_value, s.total, s.rn
)
 SELECT
213 as analysis_id,
  CAST(o.stratum_id AS VARCHAR(255)) AS stratum_id,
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
FROM
priorStats p
join overallStats o on p.stratum_id = o.stratum_id
GROUP BY o.stratum_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_213
;
--HINT DISTRIBUTE_ON_KEY(stratum_1) 
CREATE TABLE scratch.tmpach_dist_213
 AS
SELECT
analysis_id, stratum_id as stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_213
;
truncate table tempResults_213;
drop table tempResults_213;


-- ---- analyses/220.sql ----
-- 220	Number of visit occurrence records by condition occurrence start month
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_220
AS
WITH rawData  AS (
SELECT 
	EXTRACT(YEAR FROM vo.visit_start_date) * 100 + EXTRACT(MONTH FROM vo.visit_start_date) AS stratum_1,
	COUNT(vo.person_id) AS count_value
FROM 
	cdm.visit_occurrence vo
JOIN 
	cdm.observation_period op 
ON 
	vo.person_id = op.person_id
AND 
	vo.visit_start_date >= op.observation_period_start_date
AND 
	vo.visit_start_date <= op.observation_period_end_date
GROUP BY 
	EXTRACT(YEAR FROM vo.visit_start_date) * 100 + EXTRACT(MONTH FROM vo.visit_start_date)
)
 SELECT
220 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/221.sql ----
-- 221	Number of persons by visit start year 
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_221
AS
WITH rawData  AS (
SELECT 
	EXTRACT(YEAR FROM vo.visit_start_date) AS stratum_1,
	COUNT(DISTINCT vo.person_id) AS count_value
FROM 
	cdm.visit_occurrence vo
JOIN 
	cdm.observation_period op 
ON 
	vo.person_id = op.person_id
AND 
	vo.visit_start_date >= op.observation_period_start_date
AND 
	vo.visit_start_date <= op.observation_period_end_date
GROUP BY 
	EXTRACT(YEAR FROM vo.visit_start_date)
)
 SELECT
221 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/225.sql ----
-- 225	Number of visit_occurrence records, by visit_source_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_225
 AS
SELECT
225 AS analysis_id,
	CAST(vo.visit_source_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.visit_occurrence vo
JOIN 
	cdm.observation_period op 
ON 
	vo.person_id = op.person_id
AND 
	vo.visit_start_date >= op.observation_period_start_date
AND 
	vo.visit_start_date <= op.observation_period_end_date
GROUP BY 
	visit_source_concept_id;


-- ---- analyses/226.sql ----
-- 226	Number of records by domain by visit concept id
CREATE TABLE scratch.tmpach_226
 AS
SELECT
226 as analysis_id, 
	CAST(v.visit_concept_id AS VARCHAR(255)) as stratum_1,
	v.cdm_table as stratum_2,
	cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	v.record_count as count_value
FROM
(
  select 'drug_exposure' cdm_table, coalesce(visit_concept_id,0) visit_concept_id, count(*) record_count
  from cdm.drug_exposure t
  left join cdm.visit_occurrence v on t.visit_occurrence_id = v.visit_occurrence_id
  group by visit_concept_id
  union
  select 'condition_occurrence' cdm_table, coalesce(visit_concept_id,0) visit_concept_id, count(*) record_count
  from cdm.condition_occurrence t
  left join cdm.visit_occurrence v on t.visit_occurrence_id = v.visit_occurrence_id
  group by visit_concept_id
  union
  select 'device_exposure' cdm_table, coalesce(visit_concept_id,0) visit_concept_id, count(*) record_count
  from cdm.device_exposure t
  left join cdm.visit_occurrence v on t.visit_occurrence_id = v.visit_occurrence_id
  group by visit_concept_id
  union
  select 'procedure_occurrence' cdm_table, coalesce(visit_concept_id,0) visit_concept_id, count(*) record_count
  from cdm.procedure_occurrence t
  left join cdm.visit_occurrence v on t.visit_occurrence_id = v.visit_occurrence_id
  group by visit_concept_id
  union
  select 'measurement' cdm_table, coalesce(visit_concept_id,0) visit_concept_id, count(*) record_count
  from cdm.measurement t
  left join cdm.visit_occurrence v on t.visit_occurrence_id = v.visit_occurrence_id
  group by visit_concept_id
  union
  select 'observation' cdm_table, coalesce(visit_concept_id,0) visit_concept_id, count(*) record_count
  from cdm.observation t
  left join cdm.visit_occurrence v on t.visit_occurrence_id = v.visit_occurrence_id
  group by visit_concept_id
) v
;


-- ---- analyses/230.sql ----
-- 230 Number of visit_occurrence records inside a valid observation period
CREATE TABLE scratch.tmpach_230
 AS
SELECT
230 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.visit_occurrence vo
LEFT JOIN 
	cdm.observation_period op 
ON 
	vo.person_id = op.person_id
AND 
	vo.visit_start_date >= op.observation_period_start_date
AND 
	vo.visit_start_date <= op.observation_period_end_date
;


-- ---- analyses/231.sql ----
-- 231	Proportion of people with at least one visit_occurrence record outside a valid observation period
--
-- stratum_1:   Proportion
-- stratum_2:   Number of people with a record outside a valid observation period (numerator)
-- stratum_3:   Number of people in visit_occurrence (denominator)
-- count_value: Flag (0 or 1) indicating whether any such records exist
--
CREATE TABLE scratch.tmpach_231
AS
WITH op_outside  AS (
SELECT 
	COUNT(DISTINCT vo.person_id) AS person_count
FROM 
	cdm.visit_occurrence vo
LEFT JOIN 
	cdm.observation_period op 
ON 
	vo.person_id = op.person_id
AND 
	vo.visit_start_date >= op.observation_period_start_date
AND 
	vo.visit_start_date <= op.observation_period_end_date
WHERE
	op.person_id IS NULL
), vo_total AS (
SELECT
	COUNT(DISTINCT person_id) person_count
FROM
	cdm.visit_occurrence
)
 SELECT
231 AS analysis_id,
	CASE WHEN vo.person_count != 0 THEN 
		CAST(CAST(1.0*op.person_count/vo.person_count AS NUMERIC) AS VARCHAR(255)) 
	ELSE
		CAST(NULL AS VARCHAR(255)) 
	END AS stratum_1, 
	CAST(op.person_count AS VARCHAR(255)) AS stratum_2,
	CAST(vo.person_count AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SIGN(op.person_count) AS count_value
FROM
op_outside op
CROSS JOIN 
	vo_total vo
;


-- ---- analyses/232.sql ----
-- 232	Proportion of visit_occurrence records outside a valid observation period
--
-- stratum_1:   Proportion
-- stratum_2:   Number of visit_occurrence records outside a valid observation period (numerator)
-- stratum_3:   Number of visit_occurrence records (denominator)
-- count_value: Flag (0 or 1) indicating whether any such records exist
--
CREATE TABLE scratch.tmpach_232
AS
WITH op_outside  AS (
SELECT 
	COUNT(*) AS record_count
FROM 
	cdm.visit_occurrence vo
LEFT JOIN 
	cdm.observation_period op 
ON 
	vo.person_id = op.person_id
AND 
	vo.visit_start_date >= op.observation_period_start_date
AND 
	vo.visit_start_date <= op.observation_period_end_date
WHERE
	op.person_id IS NULL
), vo_total AS (
SELECT
	COUNT(*) record_count
FROM
	cdm.visit_occurrence
)
 SELECT
232 AS analysis_id,
	CASE WHEN vo.record_count != 0 THEN
		CAST(CAST(1.0*op.record_count/vo.record_count AS NUMERIC) AS VARCHAR(255)) 
	ELSE 
	    CAST(NULL AS VARCHAR(255))
	END AS stratum_1, 
	CAST(op.record_count AS VARCHAR(255)) AS stratum_2,
	CAST(vo.record_count AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SIGN(op.record_count) AS count_value
FROM
op_outside op
CROSS JOIN 
	vo_total vo
;


-- ---- analyses/300.sql ----
-- 300	Number of providers
CREATE TABLE scratch.tmpach_300
 AS
SELECT
300 as analysis_id,  
cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
COUNT(distinct provider_id) as count_value
FROM
cdm.provider;


-- ---- analyses/301.sql ----
-- 301	Number of providers by specialty concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_301
 AS
SELECT
301 as analysis_id,
CAST(specialty_concept_id AS VARCHAR(255)) as stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
COUNT(distinct provider_id) as count_value
FROM
cdm.provider
group by specialty_CONCEPT_ID;


-- ---- analyses/303.sql ----
-- 303	Number of provider records, by specialty_concept_id, visit_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_303 
   AS
SELECT
303 as analysis_id,
       cast(p.specialty_concept_id AS varchar(255)) AS stratum_1,
       cast(vo.visit_concept_id    AS varchar(255)) AS stratum_2,
       cast(null as varchar(255)) as stratum_3,
       cast(null as varchar(255)) as stratum_4,
       cast(null as varchar(255)) as stratum_5, 
       COUNT(*) AS count_value
FROM
cdm.provider p
  join cdm.visit_occurrence vo
    on vo.provider_id = p.provider_id
 group by p.specialty_concept_id, visit_concept_id;


-- ---- analyses/325.sql ----
-- 325	Number of provider records, by specialty_source_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_325 
   AS
SELECT
325 as analysis_id,
       cast(specialty_source_concept_id AS varchar(255)) AS stratum_1,
       cast(null AS varchar(255)) AS stratum_2,
       cast(null as varchar(255)) as stratum_3,
       cast(null as varchar(255)) as stratum_4,
       cast(null as varchar(255)) as stratum_5, 
       COUNT(*) AS count_value
FROM
cdm.provider
 group by specialty_source_concept_id;


-- ---- analyses/400.sql ----
-- 400	Number of persons with at least one condition occurrence, by condition_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_400
 AS
SELECT
400 AS analysis_id,
	CAST(co.condition_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(DISTINCT co.person_id) AS count_value
FROM
cdm.condition_occurrence co
JOIN 
	cdm.observation_period op 
ON 
	co.person_id = op.person_id
AND 
	co.condition_start_date >= op.observation_period_start_date
AND 
	co.condition_start_date <= op.observation_period_end_date
GROUP BY 
	co.condition_concept_id;


-- ---- analyses/401.sql ----
-- 401	Number of condition occurrence records, by condition_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_401
 AS
SELECT
401 AS analysis_id,
	CAST(co.condition_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(co.person_id) AS count_value
FROM
cdm.condition_occurrence co
JOIN 
	cdm.observation_period op 
ON 
	co.person_id = op.person_id
AND 
	co.condition_start_date >= op.observation_period_start_date
AND 
	co.condition_start_date <= op.observation_period_end_date
GROUP BY 
	co.condition_concept_id;


-- ---- analyses/402.sql ----
-- 402	Number of persons by condition occurrence start month, by condition_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_402
AS
WITH rawData  AS (
SELECT 
	co.condition_concept_id AS stratum_1,
	EXTRACT(YEAR FROM co.condition_start_date) * 100 + EXTRACT(MONTH FROM co.condition_start_date) AS stratum_2,
	COUNT(DISTINCT co.person_id) AS count_value
FROM 
	cdm.condition_occurrence co
JOIN 
	cdm.observation_period op 
ON 
	co.person_id = op.person_id
AND 
	co.condition_start_date >= op.observation_period_start_date
AND 
	co.condition_start_date <= op.observation_period_end_date
GROUP BY 
	co.condition_concept_id,
	EXTRACT(YEAR FROM co.condition_start_date) * 100 + EXTRACT(MONTH FROM co.condition_start_date)
)
 SELECT
402 AS analysis_id,
  CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
  CAST(stratum_2 AS VARCHAR(255)) AS stratum_2,
  CAST(NULL AS VARCHAR(255)) AS stratum_3,
  CAST(NULL AS VARCHAR(255)) AS stratum_4,
  CAST(NULL AS VARCHAR(255)) AS stratum_5,
  count_value
FROM
rawData;


-- ---- analyses/403.sql ----
-- 403	Number of distinct condition occurrence concepts per person
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TEMP TABLE tempResults_403
AS
WITH rawData(person_id, count_value)  AS (
SELECT 
	co.person_id,
	COUNT(DISTINCT co.condition_concept_id) AS count_value
FROM 
	cdm.condition_occurrence co
JOIN 
	cdm.observation_period op 
ON 
	co.person_id = op.person_id
AND 
	co.condition_start_date >= op.observation_period_start_date
AND 
	co.condition_start_date <= op.observation_period_end_date
GROUP BY 
	co.person_id
),
overallStats (avg_value, stdev_value, min_value, max_value, total) as
(
  select CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
),
statsView (count_value, total, rn) as
(
  select count_value, 
  	COUNT(*) as total, 
		row_number() over (order by count_value) as rn
  FROM rawData
  group by count_value
),
priorStats (count_value, total, accumulated) as
(
  select s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on p.rn <= s.rn
  group by s.count_value, s.total, s.rn
)
 SELECT
403 as analysis_id,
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
FROM
priorStats p
CROSS JOIN overallStats o
GROUP BY o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_403
;
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TABLE scratch.tmpach_dist_403
 AS
SELECT
analysis_id, 
cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_403
;
truncate table tempResults_403;
drop table tempResults_403;


-- ---- analyses/404.sql ----
-- 404	Number of persons with at least one condition occurrence, by condition_concept_id by calendar year by gender by age decile
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_404
AS
WITH rawData  AS (
SELECT 
	co.condition_concept_id AS stratum_1,
	EXTRACT(YEAR FROM co.condition_start_date) AS stratum_2,
	p.gender_concept_id AS stratum_3,
	FLOOR((EXTRACT(YEAR FROM co.condition_start_date) - p.year_of_birth) / 10) AS stratum_4,
	COUNT(DISTINCT p.person_id) AS count_value
FROM 
	cdm.person p
JOIN 
	cdm.condition_occurrence co 
ON 
	p.person_id = co.person_id
JOIN 
	cdm.observation_period op 
ON 
	co.person_id = op.person_id
AND 
	co.condition_start_date >= op.observation_period_start_date
AND 
	co.condition_start_date <= op.observation_period_end_date
GROUP BY 
	co.condition_concept_id,
	EXTRACT(YEAR FROM co.condition_start_date),
	p.gender_concept_id,
	FLOOR((EXTRACT(YEAR FROM co.condition_start_date) - p.year_of_birth) / 10)
)
 SELECT
404 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(stratum_2 AS VARCHAR(255)) AS stratum_2,
	CAST(stratum_3 AS VARCHAR(255)) AS stratum_3,
	CAST(stratum_4 AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/405.sql ----
-- 405	Number of condition occurrence records, by condition_concept_id by condition_type_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_405
 AS
SELECT
405 AS analysis_id,
	CAST(co.condition_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(co.condition_type_concept_id AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(co.person_id) AS count_value
FROM
cdm.condition_occurrence co
JOIN 
	cdm.observation_period op 
ON 
	co.person_id = op.person_id
AND 
	co.condition_start_date >= op.observation_period_start_date
AND 
	co.condition_start_date <= op.observation_period_end_date
GROUP BY 
	co.condition_CONCEPT_ID,
	co.condition_type_concept_id;


-- ---- analyses/406.sql ----
-- 406	Distribution of age by condition_concept_id
--HINT DISTRIBUTE_ON_KEY(subject_id)
CREATE TEMP TABLE rawData_406
AS
SELECT
c.condition_concept_id AS subject_id,
	p.gender_concept_id,
	(c.condition_start_year - p.year_of_birth) AS count_value
FROM
cdm.person p
JOIN (
	SELECT 
		co.person_id,
		co.condition_concept_id,
		MIN(EXTRACT(YEAR FROM co.condition_start_date)) AS condition_start_year
	FROM 
		cdm.condition_occurrence co
	JOIN 
		cdm.observation_period op 
	ON 
		co.person_id = op.person_id
	AND 
		co.condition_start_date >= op.observation_period_start_date
	AND 
		co.condition_start_date <= op.observation_period_end_date
	GROUP BY 
		co.person_id,
		co.condition_concept_id
	) c 
ON 
	p.person_id = c.person_id;
ANALYZE rawData_406
;
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TEMP TABLE tempResults_406
AS
WITH overallStats (stratum1_id, stratum2_id, avg_value, stdev_value, min_value, max_value, total)  AS (
  select subject_id as stratum1_id,
    gender_concept_id as stratum2_id,
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  FROM rawData_406
	group by subject_id, gender_concept_id
),
statsView (stratum1_id, stratum2_id, count_value, total, rn) as
(
  select subject_id as stratum1_id, gender_concept_id as stratum2_id, count_value, COUNT(*) as total, row_number() over (partition by subject_id, gender_concept_id order by count_value) as rn
  FROM rawData_406
  group by subject_id, gender_concept_id, count_value
),
priorStats (stratum1_id, stratum2_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.stratum2_id, s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on s.stratum1_id = p.stratum1_id and s.stratum2_id = p.stratum2_id and p.rn <= s.rn
  group by s.stratum1_id, s.stratum2_id, s.count_value, s.total, s.rn
)
 SELECT
406 as analysis_id,
  CAST(o.stratum1_id AS VARCHAR(255)) AS stratum1_id,
  CAST(o.stratum2_id AS VARCHAR(255)) AS stratum2_id,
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
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id and p.stratum2_id = o.stratum2_id 
GROUP BY o.stratum1_id, o.stratum2_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_406
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_406
 AS
SELECT
analysis_id, stratum1_id as stratum_1, stratum2_id as stratum_2, 
cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_406
;
truncate table tempResults_406;
drop table tempResults_406;
truncate Table rawData_406;
drop table rawData_406;


-- ---- analyses/409.sql ----
-- 409	Number of condition occurrence records with invalid person_id
CREATE TABLE scratch.tmpach_409
 AS
SELECT
409 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(co1.PERSON_ID) as count_value
FROM
cdm.condition_occurrence co1
	left join cdm.person p1
	on p1.person_id = co1.person_id
where p1.person_id is null
;


-- ---- analyses/410.sql ----
-- 410	Number of condition occurrence records outside valid observation period
CREATE TABLE scratch.tmpach_410
 AS
SELECT
410 as analysis_id,
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(co1.PERSON_ID) as count_value
FROM
cdm.condition_occurrence co1
	left join cdm.observation_period op1
	on op1.person_id = co1.person_id
	and co1.condition_start_date >= op1.observation_period_start_date
	and co1.condition_start_date <= op1.observation_period_end_date
where op1.person_id is null
;


-- ---- analyses/411.sql ----
-- 411	Number of condition occurrence records with end date < start date
CREATE TABLE scratch.tmpach_411
 AS
SELECT
411 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(co1.PERSON_ID) as count_value
FROM
cdm.condition_occurrence co1
where co1.condition_end_date < co1.condition_start_date
;


-- ---- analyses/412.sql ----
-- 412	Number of condition occurrence records with invalid provider_id
CREATE TABLE scratch.tmpach_412
 AS
SELECT
412 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(co1.PERSON_ID) as count_value
FROM
cdm.condition_occurrence co1
	left join cdm.provider p1
	on p1.provider_id = co1.provider_id
where co1.provider_id is not null
	and p1.provider_id is null
;


-- ---- analyses/413.sql ----
-- 413	Number of condition occurrence records with invalid visit_id
CREATE TABLE scratch.tmpach_413
 AS
SELECT
413 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(co1.PERSON_ID) as count_value
FROM
cdm.condition_occurrence co1
	left join cdm.visit_occurrence vo1
	on co1.visit_occurrence_id = vo1.visit_occurrence_id
where co1.visit_occurrence_id is not null
	and vo1.visit_occurrence_id is null
;


-- ---- analyses/414.sql ----
-- 414	Number of condition occurrence records, by condition_status_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_414
 AS
SELECT
414 AS analysis_id,
	CAST(co.condition_status_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.condition_occurrence co
JOIN 
	cdm.observation_period op 
ON 
	co.person_id = op.person_id
AND 
	co.condition_start_date >= op.observation_period_start_date
AND 
	co.condition_start_date <= op.observation_period_end_date
GROUP BY 
	co.condition_status_concept_id;


-- ---- analyses/415.sql ----
-- 415	Number of condition occurrence records, by condition_type_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_415
 AS
SELECT
415 AS analysis_id,
	CAST(co.condition_type_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.condition_occurrence co
JOIN 
	cdm.observation_period op 
ON 
	co.person_id = op.person_id
AND 
	co.condition_start_date >= op.observation_period_start_date
AND 
	co.condition_start_date <= op.observation_period_end_date
GROUP BY 
	co.condition_type_concept_id;


-- ---- analyses/416.sql ----
-- 416	Number of condition occurrence records, by condition_status_concept_id, condition_type_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_416
 AS
SELECT
416 AS analysis_id,
	CAST(co.condition_status_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(co.condition_type_concept_id AS VARCHAR(255))   AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.condition_occurrence co
JOIN 
	cdm.observation_period op 
ON 
	co.person_id = op.person_id
AND 
	co.condition_start_date >= op.observation_period_start_date
AND 
	co.condition_start_date <= op.observation_period_end_date
GROUP BY 
	co.condition_status_concept_id, co.condition_type_concept_id;


-- ---- analyses/420.sql ----
-- 420	Number of condition occurrence records by condition occurrence start month
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_420
AS
WITH rawData  AS (
SELECT 
	EXTRACT(YEAR FROM co.condition_start_date) * 100 + EXTRACT(MONTH FROM co.condition_start_date) AS stratum_1,
	COUNT(co.person_id) AS count_value
FROM 
	cdm.condition_occurrence co
JOIN 
	cdm.observation_period op 
ON 
	co.person_id = op.person_id
AND 
	co.condition_start_date >= op.observation_period_start_date
AND 
	co.condition_start_date <= op.observation_period_end_date
GROUP BY 
	EXTRACT(YEAR FROM co.condition_start_date) * 100 + EXTRACT(MONTH FROM co.condition_start_date)
)
 SELECT
420 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/424.sql ----
-- 424
-- For each condition concept, find and rank the top 10 co-occurring condition concepts.
--
-- HINT DISTRIBUTE_ON_KEY(stratum_1)
-- Find all condition_concept_id pairs, the number of people with these pairs, 
-- and the number of times these pairs occur.
CREATE TABLE scratch.tmpach_424 
AS
WITH pairs  AS (
select c1.condition_concept_id condition_concept_id_1,
       c2.condition_concept_id condition_concept_id_2,
       count(distinct c2.person_id) num_people,
       count(*) num_cases
  from cdm.condition_occurrence c1
  join cdm.condition_occurrence c2
    on c1.person_id = c2.person_id
 where c1.condition_concept_id != 0
   and c2.condition_concept_id != 0
   and c1.condition_concept_id != c2.condition_concept_id
 group by c1.condition_concept_id, c2.condition_concept_id
), ranks as (
-- Rank order the pairs by the number of people who have them and use
-- the number of cases as a tie breaker
select condition_concept_id_1, 
       condition_concept_id_2, 
	   num_people,
	   num_cases,
       row_number()over(partition by condition_concept_id_1 order by num_people desc, num_cases desc) ranking
  from pairs
) 
 SELECT
424 as analysis_id,
       cast(condition_concept_id_1 as varchar(255)) as stratum_1,
	   cast(condition_concept_id_2 as varchar(255)) as stratum_2,
	   cast(ranking                as varchar(255)) as stratum_3,
	   cast(num_people             as varchar(255)) as stratum_4,
       cast(num_cases              as varchar(255)) as stratum_5,
	   num_people                  as count_value		
FROM
ranks 
 where ranking <= 10
;


-- ---- analyses/425.sql ----
-- 425	Number of condition_occurrence records, by condition_source_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_425
 AS
SELECT
425 AS analysis_id,
	CAST(co.condition_source_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.condition_occurrence co
JOIN 
	cdm.observation_period op 
ON 
	co.person_id = op.person_id
AND 
	co.condition_start_date >= op.observation_period_start_date
AND 
	co.condition_start_date <= op.observation_period_end_date
GROUP BY 
	co.condition_source_concept_id;


-- ---- analyses/430.sql ----
-- 430	Number of condition occurrence records inside a valid observation period
CREATE TABLE scratch.tmpach_430
 AS
SELECT
430 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.condition_occurrence co
JOIN 
	cdm.observation_period op 
ON 
	op.person_id = co.person_id
AND 
	co.condition_start_date >= op.observation_period_start_date
AND 
	co.condition_start_date <= op.observation_period_end_date
;


-- ---- analyses/431.sql ----
-- 431	Proportion of people with at least one condition_occurrence record outside a valid observation period
--
-- stratum_1:   Proportion
-- stratum_2:   Number of people with a record outside a valid observation period (numerator)
-- stratum_3:   Number of people in condition_occurrence (denominator)
-- count_value: Flag (0 or 1) indicating whether any such records exist
--
CREATE TABLE scratch.tmpach_431
AS
WITH op_outside  AS (
SELECT 
	COUNT(DISTINCT co.person_id) AS person_count
FROM 
	cdm.condition_occurrence co
LEFT JOIN 
	cdm.observation_period op 
ON 
	co.person_id = op.person_id
AND 
	co.condition_start_date >= op.observation_period_start_date
AND 
	co.condition_start_date <= op.observation_period_end_date
WHERE
	op.person_id IS NULL
), co_total AS (
SELECT
	COUNT(DISTINCT person_id) person_count
FROM
	cdm.condition_occurrence
)
 SELECT
431 AS analysis_id,
	CASE WHEN co.person_count != 0 THEN
		CAST(CAST(1.0*op.person_count/co.person_count AS NUMERIC) AS VARCHAR(255)) 
	ELSE 
		CAST(NULL AS VARCHAR(255)) 
	END AS stratum_1, 
	CAST(op.person_count AS VARCHAR(255)) AS stratum_2,
	CAST(co.person_count AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SIGN(op.person_count) AS count_value
FROM
op_outside op
CROSS JOIN 
	co_total co
;


-- ---- analyses/432.sql ----
-- 432	Proportion of condition_occurrence records outside a valid observation period
--
-- stratum_1:   Proportion
-- stratum_2:   Number of condition_occurrence records outside a valid observation period (numerator)
-- stratum_3:   Number of condition_occurrence records (denominator)
-- count_value: Flag (0 or 1) indicating whether any such records exist
--
CREATE TABLE scratch.tmpach_432
AS
WITH op_outside  AS (
SELECT 
	COUNT(*) AS record_count
FROM 
	cdm.condition_occurrence co
LEFT JOIN 
	cdm.observation_period op 
ON 
	co.person_id = op.person_id
AND 
	co.condition_start_date >= op.observation_period_start_date
AND 
	co.condition_start_date <= op.observation_period_end_date
WHERE
	op.person_id IS NULL
), co_total AS (
SELECT
	COUNT(*) record_count
FROM
	cdm.condition_occurrence
)
 SELECT
432 AS analysis_id,
	CASE WHEN co.record_count != 0 THEN 
		CAST(CAST(1.0*op.record_count/co.record_count AS NUMERIC) AS VARCHAR(255)) 
	ELSE
		CAST(NULL AS VARCHAR(255))
	END AS stratum_1, 
	CAST(op.record_count AS VARCHAR(255)) AS stratum_2,
	CAST(co.record_count AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SIGN(op.record_count) AS count_value
FROM
op_outside op
CROSS JOIN 
	co_total co
;


-- ---- analyses/500.sql ----
-- 500	Number of persons with death, by cause_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_500
 AS
SELECT
500 AS analysis_id,
	CAST(d.cause_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(DISTINCT d.person_id) AS count_value
FROM
cdm.death d
JOIN 
	cdm.observation_period op 
ON 
	d.person_id = op.person_id
AND 
	d.death_date >= op.observation_period_start_date
AND 
	d.death_date <= op.observation_period_end_date	
GROUP BY 
	d.cause_concept_id;


-- ---- analyses/501.sql ----
-- 501	Number of records of death, by cause_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_501
 AS
SELECT
501 AS analysis_id,
	CAST(d.cause_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(d.person_id) AS count_value
FROM
cdm.death d
JOIN 
	cdm.observation_period op 
ON 
	d.person_id = op.person_id
AND 
	d.death_date >= op.observation_period_start_date
AND 
	d.death_date <= op.observation_period_end_date	
GROUP BY 
	d.cause_concept_id;


-- ---- analyses/502.sql ----
-- 502	Number of persons by death month
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_502
AS
WITH rawData  AS (
SELECT 
	EXTRACT(YEAR FROM d.death_date) * 100 + EXTRACT(MONTH FROM d.death_date) AS stratum_1,
	COUNT(DISTINCT d.person_id) AS count_value
FROM 
	cdm.death d
JOIN 
	cdm.observation_period op 
ON 
	d.person_id = op.person_id
AND 
	d.death_date >= op.observation_period_start_date
AND 
	d.death_date <= op.observation_period_end_date	
GROUP BY 
	EXTRACT(YEAR FROM d.death_date) * 100 + EXTRACT(MONTH FROM d.death_date)
)
 SELECT
502 AS analysis_id,
  CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
  CAST(NULL AS VARCHAR(255)) AS stratum_2,
  CAST(NULL AS VARCHAR(255)) AS stratum_3,
  CAST(NULL AS VARCHAR(255)) AS stratum_4,
  CAST(NULL AS VARCHAR(255)) AS stratum_5,
  count_value
FROM
rawData;


-- ---- analyses/504.sql ----
-- 504	Number of persons with a death, by calendar year by gender by age decile
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_504
AS
WITH rawData  AS (
SELECT 
	EXTRACT(YEAR FROM d.death_date) AS stratum_1,
	p.gender_concept_id AS stratum_2,
	FLOOR((EXTRACT(YEAR FROM d.death_date) - p.year_of_birth) / 10) AS stratum_3,
	COUNT(DISTINCT p.person_id) AS count_value
FROM 
	cdm.person p
JOIN 
	cdm.death d 
ON 
	p.person_id = d.person_id
JOIN 
	cdm.observation_period op 
ON 
	d.person_id = op.person_id
AND 
	d.death_date >= op.observation_period_start_date
AND 
	d.death_date <= op.observation_period_end_date	
GROUP BY 
	EXTRACT(YEAR FROM d.death_date),
	p.gender_concept_id,
	FLOOR((EXTRACT(YEAR FROM d.death_date) - p.year_of_birth) / 10)
)
 SELECT
504 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(stratum_2 AS VARCHAR(255)) AS stratum_2,
	CAST(stratum_3 AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/505.sql ----
-- 505	Number of death records, by death_type_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_505
 AS
SELECT
505 AS analysis_id,
	CAST(d.death_type_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(d.person_id) AS count_value
FROM
cdm.death d
JOIN 
	cdm.observation_period op 
ON 
	d.person_id = op.person_id
AND 
	d.death_date >= op.observation_period_start_date
AND 
	d.death_date <= op.observation_period_end_date	
GROUP BY 
	d.death_type_concept_id;


-- ---- analyses/506.sql ----
-- 506	Distribution of age at death by gender
--HINT DISTRIBUTE_ON_KEY(stratum_id)
CREATE TEMP TABLE tempResults_506
AS
WITH rawData(stratum_id, count_value)  AS (
SELECT 
	p.gender_concept_id AS stratum_id,
	d.death_year - p.year_of_birth AS count_value
FROM 
	cdm.person p
JOIN (
	SELECT 
		d.person_id,
		MIN(EXTRACT(YEAR FROM d.death_date)) AS death_year
	FROM 
		cdm.death d
	JOIN 
		cdm.observation_period op 
	ON 
		d.person_id = op.person_id
	AND 
		d.death_date >= op.observation_period_start_date
	AND 
		d.death_date <= op.observation_period_end_date	
	GROUP BY 
		d.person_id
  ) d
ON 
	p.person_id = d.person_id
),
overallStats (stratum_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum_id,
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  FROM rawData
  group by stratum_id
),
statsView (stratum_id, count_value, total, rn) as
(
  select stratum_id, count_value, COUNT(*) as total, row_number() over (order by count_value) as rn
  FROM rawData
  group by stratum_id, count_value
),
priorStats (stratum_id, count_value, total, accumulated) as
(
  select s.stratum_id, s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on s.stratum_id = p.stratum_id and p.rn <= s.rn
  group by s.stratum_id, s.count_value, s.total, s.rn
)
 SELECT
506 as analysis_id,
  CAST(o.stratum_id AS VARCHAR(255)) AS stratum_id,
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
FROM
priorStats p
join overallStats o on p.stratum_id = o.stratum_id
GROUP BY o.stratum_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_506
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_506
 AS
SELECT
analysis_id, stratum_id as stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_506
;
truncate table tempResults_506;
drop table tempResults_506;


-- ---- analyses/509.sql ----
-- 509	Number of death records with invalid person_id
CREATE TABLE scratch.tmpach_509
 AS
SELECT
509 as analysis_id, 
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(d1.PERSON_ID) as count_value
FROM
cdm.death d1
		left join cdm.person p1
		on d1.person_id = p1.person_id
where p1.person_id is null
;


-- ---- analyses/510.sql ----
-- 510	Number of death records outside valid observation period
CREATE TABLE scratch.tmpach_510
 AS
SELECT
510 as analysis_id, 
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(d1.PERSON_ID) as count_value
FROM
cdm.death d1
		left join cdm.observation_period op1
		on d1.person_id = op1.person_id
		and d1.death_date >= op1.observation_period_start_date
		and d1.death_date <= op1.observation_period_end_date
where op1.person_id is null
;


-- ---- analyses/511.sql ----
-- 511	Distribution of time from death to last condition
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TABLE scratch.tmpach_dist_511
 AS
SELECT
511 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(count_value) AS count_value,
	MIN(count_value) AS min_value,
	MAX(count_value) AS max_value,
	CAST(AVG(1.0 * count_value) AS NUMERIC) AS avg_value,
	CAST(STDDEV(count_value) AS NUMERIC) AS stdev_value,
	MAX(CASE WHEN p1 <= 0.50 THEN count_value ELSE - 9999 END) AS median_value,
	MAX(CASE WHEN p1 <= 0.10 THEN count_value ELSE - 9999 END) AS p10_value,
	MAX(CASE WHEN p1 <= 0.25 THEN count_value ELSE - 9999 END) AS p25_value,
	MAX(CASE WHEN p1 <= 0.75 THEN count_value ELSE - 9999 END) AS p75_value,
	MAX(CASE WHEN p1 <= 0.90 THEN count_value ELSE - 9999 END) AS p90_value
FROM
(
SELECT 
	(CAST(co.max_date AS DATE) - CAST(d.death_date AS DATE)) AS count_value,
	1.0 * (ROW_NUMBER() OVER (ORDER BY (CAST(co.max_date AS DATE) - CAST(d.death_date AS DATE)))) / (COUNT(*) OVER () + 1) AS p1
FROM 
	cdm.death d
JOIN (
	SELECT 
		co.person_id,
		MAX(co.condition_start_date) AS max_date
	FROM 
		cdm.condition_occurrence co
	JOIN 
		cdm.observation_period op 
	ON 
		co.person_id = op.person_id
	AND 
		co.condition_start_date >= op.observation_period_start_date
	AND 
		co.condition_start_date <= op.observation_period_end_date	
	GROUP BY 
		co.person_id
	) co 
ON d.person_id = co.person_id
	) t1;


-- ---- analyses/512.sql ----
-- 512	Distribution of time from death to last drug
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TEMP TABLE tempResults_512
AS
WITH rawData(count_value)  AS (
SELECT 
	(CAST(de.max_date AS DATE) - CAST(d.death_date AS DATE)) AS count_value
FROM 
	cdm.death d
JOIN (
	SELECT 
		de.person_id,
		MAX(de.drug_exposure_start_date) AS max_date
	FROM 
		cdm.drug_exposure de
	JOIN 
		cdm.observation_period op 
	ON 
		de.person_id = op.person_id
	AND 
		de.drug_exposure_start_date >= op.observation_period_start_date
	AND 
		de.drug_exposure_start_date <= op.observation_period_end_date	
	GROUP BY 
		de.person_id
	) de
ON 
	d.person_id = de.person_id
),
overallStats (avg_value, stdev_value, min_value, max_value, total) as
(
  select CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
),
statsView (count_value, total, rn) as
(
  select count_value, 
  	COUNT(*) as total, 
		row_number() over (order by count_value) as rn
  FROM rawData
  group by count_value
),
priorStats (count_value, total, accumulated) as
(
  select s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on p.rn <= s.rn
  group by s.count_value, s.total, s.rn
)
 SELECT
512 as analysis_id,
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
FROM
priorStats p
CROSS JOIN overallStats o
GROUP BY o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_512
;
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TABLE scratch.tmpach_dist_512
 AS
SELECT
analysis_id, 
cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_512
;
truncate table tempResults_512;
drop table tempResults_512;


-- ---- analyses/513.sql ----
-- 513	Distribution of time from death to last visit
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TEMP TABLE tempResults_513
AS
WITH rawData(count_value)  AS (
SELECT 
	(CAST(vo.max_date AS DATE) - CAST(d.death_date AS DATE)) AS count_value
FROM 
	cdm.death d
JOIN (
	SELECT 
		vo.person_id,
		MAX(vo.visit_start_date) AS max_date
	FROM 
		cdm.visit_occurrence vo
	JOIN 
		cdm.observation_period op 
	ON 
		vo.person_id = op.person_id
	AND 
		vo.visit_start_date >= op.observation_period_start_date
	AND 
		vo.visit_start_date <= op.observation_period_end_date	
	GROUP BY 
		vo.person_id
	) vo
ON 
	d.person_id = vo.person_id
),
overallStats (avg_value, stdev_value, min_value, max_value, total) as
(
  select CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
),
statsView (count_value, total, rn) as
(
  select count_value, 
  	COUNT(*) as total, 
		row_number() over (order by count_value) as rn
  FROM rawData
  group by count_value
),
priorStats (count_value, total, accumulated) as
(
  select s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on p.rn <= s.rn
  group by s.count_value, s.total, s.rn
)
 SELECT
513 as analysis_id,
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
FROM
priorStats p
CROSS JOIN overallStats o
GROUP BY o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_513
;
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TABLE scratch.tmpach_dist_513
 AS
SELECT
analysis_id, 
cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_513
;
truncate table tempResults_513;
drop table tempResults_513;


-- ---- analyses/514.sql ----
-- 514	Distribution of time from death to last procedure
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TEMP TABLE tempResults_514
AS
WITH rawData(count_value)  AS (
SELECT 
	(CAST(po.max_date AS DATE) - CAST(d.death_date AS DATE)) AS count_value
FROM 
	cdm.death d
JOIN (
	SELECT 
		po.person_id,
		MAX(po.procedure_date) AS max_date
	FROM 
		cdm.procedure_occurrence po
	JOIN 
		cdm.observation_period op 
	ON 
		po.person_id = op.person_id
	AND 
		po.procedure_date >= op.observation_period_start_date
	AND 
		po.procedure_date <= op.observation_period_end_date	
	GROUP BY 
		po.person_id
	) po
ON 
	d.person_id = po.person_id
),
overallStats (avg_value, stdev_value, min_value, max_value, total) as
(
  select CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
),
statsView (count_value, total, rn) as
(
  select count_value, 
  	COUNT(*) as total, 
		row_number() over (order by count_value) as rn
  FROM rawData
  group by count_value
),
priorStats (count_value, total, accumulated) as
(
  select s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on p.rn <= s.rn
  group by s.count_value, s.total, s.rn
)
 SELECT
514 as analysis_id,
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
FROM
priorStats p
CROSS JOIN overallStats o
GROUP BY o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_514
;
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TABLE scratch.tmpach_dist_514
 AS
SELECT
analysis_id, 
cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_514
;
truncate table tempResults_514;
drop table tempResults_514;


-- ---- analyses/515.sql ----
-- 515	Distribution of time from death to last observation
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TEMP TABLE tempResults_515
AS
WITH rawData(count_value)  AS (
SELECT 
	(CAST(o.max_date AS DATE) - CAST(d.death_date AS DATE)) AS count_value
FROM 
	cdm.death d
JOIN (
	SELECT 
		o.person_id,
		MAX(o.observation_date) AS max_date
	FROM 
		cdm.observation o
	JOIN 
		cdm.observation_period op 
	ON 
		o.person_id = op.person_id
	AND 
		o.observation_date >= op.observation_period_start_date
	AND 
		o.observation_date <= op.observation_period_end_date	
	GROUP BY 
		o.person_id
	) o
ON 
	d.person_id = o.person_id
),
overallStats (avg_value, stdev_value, min_value, max_value, total) as
(
  select CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
),
statsView (count_value, total, rn) as
(
  select count_value, 
  	COUNT(*) as total, 
		row_number() over (order by count_value) as rn
  FROM rawData
  group by count_value
),
priorStats (count_value, total, accumulated) as
(
  select s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on p.rn <= s.rn
  group by s.count_value, s.total, s.rn
)
 SELECT
515 as analysis_id,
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
FROM
priorStats p
CROSS JOIN overallStats o
GROUP BY o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_515
;
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TABLE scratch.tmpach_dist_515
 AS
SELECT
analysis_id, 
cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_515
;
truncate table tempResults_515;
drop table tempResults_515;


-- ---- analyses/525.sql ----
-- 525	Number of death records, by cause_source_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_525 
   AS
SELECT
525 as analysis_id,
       cast(cause_source_concept_id AS varchar(255)) AS stratum_1,
       cast(null AS varchar(255)) AS stratum_2,
       cast(null as varchar(255)) as stratum_3,
       cast(null as varchar(255)) as stratum_4,
       cast(null as varchar(255)) as stratum_5,
       COUNT(*) AS count_value
FROM
cdm.death
 group by cause_source_concept_id;


-- ---- analyses/530.sql ----
-- 530	Number of death records inside a valid observation period
CREATE TABLE scratch.tmpach_530
 AS
SELECT
530 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.death d
JOIN 
	cdm.observation_period op 
ON 
	d.person_id = op.person_id
AND 
	d.death_date >= op.observation_period_start_date
AND 
	d.death_date <= op.observation_period_end_date
;


-- ---- analyses/531.sql ----
-- 531	Proportion of people with at least one death record outside a valid observation period
--
-- stratum_1:   Proportion
-- stratum_2:   Number of people with a record outside a valid observation period (numerator)
-- stratum_3:   Number of people in death (denominator)
-- count_value: Flag (0 or 1) indicating whether any such records exist
--
CREATE TABLE scratch.tmpach_531
AS
WITH op_outside  AS (
SELECT 
	COUNT(DISTINCT d.person_id) AS person_count
FROM 
	cdm.death d
LEFT JOIN 
	cdm.observation_period op 
ON 
	d.person_id = op.person_id
AND 
	d.death_date >= op.observation_period_start_date
AND 
	d.death_date <= op.observation_period_end_date
WHERE
	op.person_id IS NULL
), death_total AS (
SELECT
	COUNT(DISTINCT person_id) person_count
FROM
	cdm.death
)
 SELECT
531 AS analysis_id,
	CASE WHEN dt.person_count != 0 THEN
		CAST(CAST(1.0*op.person_count/dt.person_count AS NUMERIC) AS VARCHAR(255))
	ELSE 
		CAST(NULL AS VARCHAR(255))
	END AS stratum_1, 
	CAST(op.person_count AS VARCHAR(255)) AS stratum_2,
	CAST(dt.person_count AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SIGN(op.person_count) AS count_value
FROM
op_outside op
CROSS JOIN 
	death_total dt
;


-- ---- analyses/532.sql ----
-- 532	Proportion of death records outside a valid observation period
--
-- stratum_1:   Proportion to 6 decimal places
-- stratum_2:   Number of death records outside a valid observation period (numerator)
-- stratum_3:   Number of death records (denominator)
-- count_value: Flag (0 or 1) indicating whether any such rceords exist
--
CREATE TABLE scratch.tmpach_532
AS
WITH op_outside  AS (
SELECT 
	COUNT(*) AS record_count
FROM 
	cdm.death d
LEFT JOIN 
	cdm.observation_period op 
ON 
	d.person_id = op.person_id
AND 
	d.death_date >= op.observation_period_start_date
AND 
	d.death_date <= op.observation_period_end_date
WHERE
	op.person_id IS NULL
), death_total AS (
SELECT
	COUNT(*) record_count
FROM
	cdm.death
)
 SELECT
532 AS analysis_id,
	CASE WHEN dt.record_count != 0 THEN
		CAST(CAST(1.0*op.record_count/dt.record_count AS NUMERIC) AS VARCHAR(255)) 
	ELSE 
		CAST(NULL AS VARCHAR(255))
	END AS stratum_1, 
	CAST(op.record_count AS VARCHAR(255)) AS stratum_2,
	CAST(dt.record_count AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SIGN(op.record_count) AS count_value
FROM
op_outside op
CROSS JOIN 
	death_total dt
;


-- ---- analyses/600.sql ----
-- 600	Number of persons with at least one procedure occurrence, by procedure_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_600
 AS
SELECT
600 AS analysis_id,
	CAST(po.procedure_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(DISTINCT po.person_id) AS count_value
FROM
cdm.procedure_occurrence po
JOIN 
	cdm.observation_period op 
ON 
	po.person_id = op.person_id
AND 
	po.procedure_date >= op.observation_period_start_date
AND 
	po.procedure_date <= op.observation_period_end_date
GROUP BY 
	po.procedure_concept_id;


-- ---- analyses/601.sql ----
-- 601	Number of procedure occurrence records, by procedure_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_601
 AS
SELECT
601 AS analysis_id,
	CAST(po.procedure_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(po.person_id) AS count_value
FROM
cdm.procedure_occurrence po
JOIN 
	cdm.observation_period op 
ON 
	po.person_id = op.person_id
AND 
	po.procedure_date >= op.observation_period_start_date
AND 
	po.procedure_date <= op.observation_period_end_date
GROUP BY 
	po.procedure_concept_id;


-- ---- analyses/602.sql ----
-- 602	Number of persons by procedure occurrence start month, by procedure_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_602
AS
WITH rawData  AS (
SELECT 
	po.procedure_concept_id AS stratum_1,
	EXTRACT(YEAR FROM po.procedure_date) * 100 + EXTRACT(MONTH FROM po.procedure_date) AS stratum_2,
	COUNT(DISTINCT po.person_id) AS count_value
FROM 
	cdm.procedure_occurrence po
JOIN 
	cdm.observation_period op 
ON 
	po.person_id = op.person_id
AND 
	po.procedure_date >= op.observation_period_start_date
AND 
	po.procedure_date <= op.observation_period_end_date
GROUP BY 
	po.procedure_concept_id,
	EXTRACT(YEAR FROM po.procedure_date) * 100 + EXTRACT(MONTH FROM po.procedure_date)
)
 SELECT
602 AS analysis_id,
  CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
  CAST(stratum_2 AS varchar(255)) AS stratum_2,
  CAST(NULL AS VARCHAR(255)) AS stratum_3,
  CAST(NULL AS VARCHAR(255)) AS stratum_4,
  CAST(NULL AS VARCHAR(255)) AS stratum_5,
  count_value
FROM
rawData;


-- ---- analyses/603.sql ----
-- 603	Number of distinct procedure occurrence concepts per person
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TEMP TABLE tempResults_603
AS
WITH rawData(count_value)  AS (
SELECT 
	COUNT(DISTINCT po.procedure_concept_id) AS count_value
FROM 
	cdm.procedure_occurrence po
JOIN 
	cdm.observation_period op 
ON 
	po.person_id = op.person_id
AND 
	po.procedure_date >= op.observation_period_start_date
AND 
	po.procedure_date <= op.observation_period_end_date
GROUP BY 
	po.person_id
),
overallStats (avg_value, stdev_value, min_value, max_value, total) as
(
  select CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
),
statsView (count_value, total, rn) as
(
  select count_value, 
  	COUNT(*) as total, 
		row_number() over (order by count_value) as rn
  FROM rawData
  group by count_value
),
priorStats (count_value, total, accumulated) as
(
  select s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on p.rn <= s.rn
  group by s.count_value, s.total, s.rn
)
 SELECT
603 as analysis_id,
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
FROM
priorStats p
CROSS JOIN overallStats o
GROUP BY o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_603
;
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TABLE scratch.tmpach_dist_603
 AS
SELECT
analysis_id, 
cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_603
;
truncate table tempResults_603;
drop table tempResults_603;


-- ---- analyses/604.sql ----
-- 604	Number of persons with at least one procedure occurrence, by procedure_concept_id by calendar year by gender by age decile
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_604
AS
WITH rawData  AS (
SELECT 
	po.procedure_concept_id AS stratum_1,
	EXTRACT(YEAR FROM po.procedure_date) AS stratum_2,
	p.gender_concept_id AS stratum_3,
	FLOOR((EXTRACT(YEAR FROM po.procedure_date) - p.year_of_birth) / 10) AS stratum_4,
	COUNT(DISTINCT p.person_id) AS count_value
FROM 
	cdm.person p
JOIN 
	cdm.procedure_occurrence po 
ON 
	p.person_id = po.person_id
JOIN 
	cdm.observation_period op 
ON 
	po.person_id = op.person_id
AND 
	po.procedure_date >= op.observation_period_start_date
AND 
	po.procedure_date <= op.observation_period_end_date
GROUP BY 
	po.procedure_concept_id,
	EXTRACT(YEAR FROM po.procedure_date),
	p.gender_concept_id,
	FLOOR((EXTRACT(YEAR FROM po.procedure_date) - p.year_of_birth) / 10)
)
 SELECT
604 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(stratum_2 AS VARCHAR(255)) AS stratum_2,
	CAST(stratum_3 AS VARCHAR(255)) AS stratum_3,
	CAST(stratum_4 AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/605.sql ----
-- 605	Number of procedure occurrence records, by procedure_concept_id by procedure_type_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_605
 AS
SELECT
605 AS analysis_id,
	CAST(po.procedure_CONCEPT_ID AS VARCHAR(255)) AS stratum_1,
	CAST(po.procedure_type_concept_id AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(po.person_id) AS count_value
FROM
cdm.procedure_occurrence po
JOIN 
	cdm.observation_period op 
ON 
	po.person_id = op.person_id
AND 
	po.procedure_date >= op.observation_period_start_date
AND 
	po.procedure_date <= op.observation_period_end_date
GROUP BY 
	po.procedure_CONCEPT_ID,
	po.procedure_type_concept_id;


-- ---- analyses/606.sql ----
-- 606	Distribution of age by procedure_concept_id
--HINT DISTRIBUTE_ON_KEY(subject_id)
CREATE TEMP TABLE rawData_606
AS
SELECT
po.procedure_concept_id AS subject_id,
	p.gender_concept_id,
	po.procedure_start_year - p.year_of_birth AS count_value
FROM
cdm.person p
JOIN (
	SELECT 
		po.person_id,
		po.procedure_concept_id,
		MIN(EXTRACT(YEAR FROM po.procedure_date)) AS procedure_start_year
	FROM 
		cdm.procedure_occurrence po
	JOIN 
		cdm.observation_period op 
	ON 
		po.person_id = op.person_id
	AND 
		po.procedure_date >= op.observation_period_start_date
	AND 
		po.procedure_date <= op.observation_period_end_date
	GROUP BY 
		po.person_id,
		po.procedure_concept_id
	) po 
ON 
	p.person_id = po.person_id
;
ANALYZE rawData_606
;
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TEMP TABLE tempResults_606
AS
WITH overallStats (stratum1_id, stratum2_id, avg_value, stdev_value, min_value, max_value, total)  AS (
  select subject_id as stratum1_id,
    gender_concept_id as stratum2_id,
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  FROM rawData_606
	group by subject_id, gender_concept_id
),
statsView (stratum1_id, stratum2_id, count_value, total, rn) as
(
  select subject_id as stratum1_id, gender_concept_id as stratum2_id, count_value, COUNT(*) as total, row_number() over (partition by subject_id, gender_concept_id order by count_value) as rn
  FROM rawData_606
  group by subject_id, gender_concept_id, count_value
),
priorStats (stratum1_id, stratum2_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.stratum2_id, s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on s.stratum1_id = p.stratum1_id and s.stratum2_id = p.stratum2_id and p.rn <= s.rn
  group by s.stratum1_id, s.stratum2_id, s.count_value, s.total, s.rn
)
 SELECT
606 as analysis_id,
  CAST(o.stratum1_id AS VARCHAR(255)) AS stratum1_id,
  CAST(o.stratum2_id AS VARCHAR(255)) AS stratum2_id,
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
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id and p.stratum2_id = o.stratum2_id 
GROUP BY o.stratum1_id, o.stratum2_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_606
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_606
 AS
SELECT
analysis_id, stratum1_id as stratum_1, stratum2_id as stratum_2, 
cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_606
;
truncate table tempResults_606;
drop table tempResults_606;
truncate table rawData_606;
drop table rawData_606;


-- ---- analyses/609.sql ----
-- 609	Number of procedure occurrence records with invalid person_id
CREATE TABLE scratch.tmpach_609
 AS
SELECT
609 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(po1.PERSON_ID) as count_value
FROM
cdm.procedure_occurrence po1
	left join cdm.person p1
	on p1.person_id = po1.person_id
where p1.person_id is null
;


-- ---- analyses/610.sql ----
-- 610	Number of procedure occurrence records outside valid observation period
CREATE TABLE scratch.tmpach_610
 AS
SELECT
610 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(po1.PERSON_ID) as count_value
FROM
cdm.procedure_occurrence po1
	left join cdm.observation_period op1
	on op1.person_id = po1.person_id
	and po1.procedure_date >= op1.observation_period_start_date
	and po1.procedure_date <= op1.observation_period_end_date
where op1.person_id is null
;


-- ---- analyses/612.sql ----
-- 612	Number of procedure occurrence records with invalid provider_id
CREATE TABLE scratch.tmpach_612
 AS
SELECT
612 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(po1.PERSON_ID) as count_value
FROM
cdm.procedure_occurrence po1
	left join cdm.provider p1
	on p1.provider_id = po1.provider_id
where po1.provider_id is not null
	and p1.provider_id is null
;


-- ---- analyses/613.sql ----
-- 613	Number of procedure occurrence records with invalid visit_id
CREATE TABLE scratch.tmpach_613
 AS
SELECT
613 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(po1.PERSON_ID) as count_value
FROM
cdm.procedure_occurrence po1
	left join cdm.visit_occurrence vo1
	on po1.visit_occurrence_id = vo1.visit_occurrence_id
where po1.visit_occurrence_id is not null
	and vo1.visit_occurrence_id is null
;


-- ---- analyses/620.sql ----
-- 620	Number of procedure occurrence records by condition occurrence start month
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_620
AS
WITH rawData  AS (
SELECT 
	EXTRACT(YEAR FROM po.procedure_date) * 100 + EXTRACT(MONTH FROM po.procedure_date) AS stratum_1,
	COUNT(po.person_id) AS count_value
FROM
	cdm.procedure_occurrence po
JOIN 
	cdm.observation_period op 
ON 
	po.person_id = op.person_id
AND 
	po.procedure_date >= op.observation_period_start_date
AND 
	po.procedure_date <= op.observation_period_end_date
GROUP BY 
	EXTRACT(YEAR FROM po.procedure_date)*100 + EXTRACT(MONTH FROM po.procedure_date)
)
 SELECT
620 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/624.sql ----
-- 624
-- For each procedure concept, find and rank the top 10 co-occurring procedure concepts.
--
-- HINT DISTRIBUTE_ON_KEY(stratum_1)
-- Find all procedure_concept_id pairs, the number of people with these pairs, 
-- and the number of times these pairs occur.
CREATE TABLE scratch.tmpach_624 
AS
WITH pairs  AS (
select p1.procedure_concept_id procedure_concept_id_1,
       p2.procedure_concept_id procedure_concept_id_2,
       count(distinct p2.person_id) num_people,
       count(*) num_cases
  from cdm.procedure_occurrence p1
  join cdm.procedure_occurrence p2
    on p1.person_id = p2.person_id
 where p1.procedure_concept_id != 0
   and p2.procedure_concept_id != 0
   and p1.procedure_concept_id != p2.procedure_concept_id
 group by p1.procedure_concept_id, p2.procedure_concept_id
), ranks as (
-- Rank order the pairs by the number of people who have them and use
-- the number of cases as a tie breaker
select procedure_concept_id_1, 
       procedure_concept_id_2, 
	   num_people,
	   num_cases,
       row_number()over(partition by procedure_concept_id_1 order by num_people desc, num_cases desc) ranking
  from pairs
) 
 SELECT
624 as analysis_id,
       cast(procedure_concept_id_1 as varchar(255)) as stratum_1,
	   cast(procedure_concept_id_2 as varchar(255)) as stratum_2,
	   cast(ranking                as varchar(255)) as stratum_3,
	   cast(num_people             as varchar(255)) as stratum_4,
       cast(num_cases              as varchar(255)) as stratum_5,
	   num_people                  as count_value		
FROM
ranks 
 where ranking <= 10
;


-- ---- analyses/625.sql ----
-- 625	Number of procedure_occurrence records, by procedure_source_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_625
 AS
SELECT
625 AS analysis_id,
	CAST(po.procedure_source_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.procedure_occurrence po
JOIN 
	cdm.observation_period op 
ON 
	po.person_id = op.person_id
AND 
	po.procedure_date >= op.observation_period_start_date
AND 
	po.procedure_date <= op.observation_period_end_date
GROUP BY 
	po.procedure_source_concept_id;


-- ---- analyses/630.sql ----
-- 630	Number of procedure_occurrence records inside a valid observation period
CREATE TABLE scratch.tmpach_630
 AS
SELECT
630 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.procedure_occurrence po
JOIN 
	cdm.observation_period op 
ON 
	po.person_id = op.person_id
AND 
	po.procedure_date >= op.observation_period_start_date
AND 
	po.procedure_date <= op.observation_period_end_date
;


-- ---- analyses/631.sql ----
-- 631	Proportion of people with at least one procedure_occurrence record outside a valid observation period
--
-- stratum_1:   Proportion
-- stratum_2:   Number of people with a record outside a valid observation period (numerator)
-- stratum_3:   Number of people in procedure_occurrence (denominator)
-- count_value: Flag (0 or 1) indicating whether any such records exist
--
CREATE TABLE scratch.tmpach_631
AS
WITH op_outside  AS (
SELECT 
	COUNT(DISTINCT po.person_id) AS person_count
FROM 
	cdm.procedure_occurrence po
LEFT JOIN 
	cdm.observation_period op 
ON 
	po.person_id = op.person_id
AND 
	po.procedure_date >= op.observation_period_start_date
AND 
	po.procedure_date <= op.observation_period_end_date
WHERE
	op.person_id IS NULL
), po_total AS (
SELECT
	COUNT(DISTINCT person_id) person_count
FROM
	cdm.procedure_occurrence
)
 SELECT
631 AS analysis_id,
	CASE WHEN po.person_count != 0 THEN 
		CAST(CAST(1.0*op.person_count/po.person_count AS NUMERIC) AS VARCHAR(255)) 
	ELSE 
		CAST(NULL AS VARCHAR(255)) 
	END AS stratum_1, 
	CAST(op.person_count AS VARCHAR(255)) AS stratum_2,
	CAST(po.person_count AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SIGN(op.person_count) AS count_value
FROM
op_outside op
CROSS JOIN 
	po_total po
;


-- ---- analyses/632.sql ----
-- 632	Proportion of procedure_occurrence records outside a valid observation period
--
-- stratum_1:   Proportion
-- stratum_2:   Number of procedure_occurrence records outside a valid observation period (numerator)
-- stratum_3:   Number of procedure_occurrence records (denominator)
-- count_value: Flag (0 or 1) indicating whether any such records exist
--
CREATE TABLE scratch.tmpach_632
AS
WITH op_outside  AS (
SELECT 
	COUNT(*) AS record_count
FROM 
	cdm.procedure_occurrence po
LEFT JOIN 
	cdm.observation_period op 
ON 
	po.person_id = op.person_id
AND 
	po.procedure_date >= op.observation_period_start_date
AND 
	po.procedure_date <= op.observation_period_end_date
WHERE
	op.person_id IS NULL
), po_total AS (
SELECT
	COUNT(*) record_count
FROM
	cdm.procedure_occurrence
)
 SELECT
632 AS analysis_id,
	CASE WHEN po.record_count != 0 THEN 
		CAST(CAST(1.0*op.record_count/po.record_count AS NUMERIC) AS VARCHAR(255)) 
	ELSE 
		CAST(NULL AS VARCHAR(255)) 
	END AS stratum_1, 
	CAST(op.record_count AS VARCHAR(255)) AS stratum_2,
	CAST(po.record_count AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SIGN(op.record_count) AS count_value
FROM
op_outside op
CROSS JOIN 
	po_total po
;


-- ---- analyses/691.sql ----
-- 691	Number of persons that have at least x procedures
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_691
 AS
SELECT
691 AS analysis_id,
	CAST(po.procedure_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(po.prc_cnt AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SUM(COUNT(po.person_id)) OVER (PARTITION BY po.procedure_concept_id ORDER BY po.prc_cnt DESC) AS count_value
FROM
(
	SELECT 
		po.procedure_concept_id,
		COUNT(po.procedure_occurrence_id) AS prc_cnt,
		po.person_id
	FROM 
		cdm.procedure_occurrence po
	JOIN 
		cdm.observation_period op 
	ON 
		po.person_id = op.person_id
	AND 
		po.procedure_date >= op.observation_period_start_date
	AND 
		po.procedure_date <= op.observation_period_end_date
	GROUP BY 
		po.person_id,
		po.procedure_concept_id
	) po
GROUP BY 
	po.procedure_concept_id,
	po.prc_cnt;


-- ---- analyses/700.sql ----
-- 700	Number of persons with at least one drug occurrence, by drug_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_700
 AS
SELECT
700 AS analysis_id,
	CAST(de.drug_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(DISTINCT de.person_id) AS count_value
FROM
cdm.drug_exposure de
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.drug_exposure_start_date >= op.observation_period_start_date
AND 
	de.drug_exposure_start_date <= op.observation_period_end_date
GROUP BY 
	de.drug_concept_id;


-- ---- analyses/701.sql ----
-- 701	Number of drug occurrence records, by drug_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_701
 AS
SELECT
701 AS analysis_id,
	CAST(de.drug_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(de.person_id) AS count_value
FROM
cdm.drug_exposure de
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.drug_exposure_start_date >= op.observation_period_start_date
AND 
	de.drug_exposure_start_date <= op.observation_period_end_date
GROUP BY 
	de.drug_concept_id;


-- ---- analyses/702.sql ----
-- 702	Number of persons by drug occurrence start month, by drug_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_702
AS
WITH rawData  AS (
SELECT 
	de.drug_concept_id AS stratum_1,
	EXTRACT(YEAR FROM de.drug_exposure_start_date) * 100 + EXTRACT(MONTH FROM de.drug_exposure_start_date) AS stratum_2,
	COUNT(DISTINCT de.person_id) AS count_value
FROM 
	cdm.drug_exposure de
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.drug_exposure_start_date >= op.observation_period_start_date
AND 
	de.drug_exposure_start_date <= op.observation_period_end_date
GROUP BY 
	de.drug_concept_id,
	EXTRACT(YEAR FROM de.drug_exposure_start_date) * 100 + EXTRACT(MONTH FROM de.drug_exposure_start_date)
)
 SELECT
702 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(stratum_2 AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/703.sql ----
-- 703	Number of distinct drug exposure concepts per person
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TEMP TABLE tempResults_703
AS
WITH rawData(count_value)  AS (
SELECT 
	COUNT(DISTINCT de.drug_concept_id) AS count_value
FROM 
	cdm.drug_exposure de
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.drug_exposure_start_date >= op.observation_period_start_date
AND 
	de.drug_exposure_start_date <= op.observation_period_end_date
GROUP BY 
	de.person_id
),
overallStats (avg_value, stdev_value, min_value, max_value, total) as
(
  select CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
),
statsView (count_value, total, rn) as
(
  select count_value, 
  	COUNT(*) as total, 
		row_number() over (order by count_value) as rn
  FROM rawData
  group by count_value
),
priorStats (count_value, total, accumulated) as
(
  select s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on p.rn <= s.rn
  group by s.count_value, s.total, s.rn
)
 SELECT
703 as analysis_id,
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
FROM
priorStats p
CROSS JOIN overallStats o
GROUP BY o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_703
;
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TABLE scratch.tmpach_dist_703
 AS
SELECT
analysis_id, 
cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_703
;
truncate table tempResults_703;
drop table tempResults_703;


-- ---- analyses/704.sql ----
-- 704	Number of persons with at least one drug occurrence, by drug_concept_id by calendar year by gender by age decile
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_704
AS
WITH rawData  AS (
SELECT 
	de.drug_concept_id AS stratum_1,
	EXTRACT(YEAR FROM de.drug_exposure_start_date) AS stratum_2,
	p.gender_concept_id AS stratum_3,
	FLOOR((EXTRACT(YEAR FROM de.drug_exposure_start_date) - p.year_of_birth) / 10) AS stratum_4,
	COUNT(DISTINCT p.person_id) AS count_value
FROM 
	cdm.person p
JOIN 
	cdm.drug_exposure de 
ON 
	p.person_id = de.person_id
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.drug_exposure_start_date >= op.observation_period_start_date
AND 
	de.drug_exposure_start_date <= op.observation_period_end_date
GROUP BY 
	de.drug_concept_id,
	EXTRACT(YEAR FROM de.drug_exposure_start_date),
	p.gender_concept_id,
	FLOOR((EXTRACT(YEAR FROM de.drug_exposure_start_date) - p.year_of_birth) / 10)
)
 SELECT
704 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(stratum_2 AS VARCHAR(255)) AS stratum_2,
	CAST(stratum_3 AS VARCHAR(255)) AS stratum_3,
	CAST(stratum_4 AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/705.sql ----
-- 705	Number of drug occurrence records, by drug_concept_id by drug_type_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_705
 AS
SELECT
705 AS analysis_id,
	CAST(de.drug_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(de.drug_type_concept_id AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(de.person_id) AS count_value
FROM
cdm.drug_exposure de
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.drug_exposure_start_date >= op.observation_period_start_date
AND 
	de.drug_exposure_start_date <= op.observation_period_end_date
GROUP BY 
	de.drug_CONCEPT_ID,
	de.drug_type_concept_id;


-- ---- analyses/706.sql ----
-- 706	Distribution of age by drug_concept_id
--HINT DISTRIBUTE_ON_KEY(subject_id)
CREATE TEMP TABLE rawData_706
AS
SELECT
de.drug_concept_id AS subject_id,
	p.gender_concept_id,
	de.drug_start_year - p.year_of_birth AS count_value
FROM
cdm.person p
JOIN (
	SELECT 
		de.person_id,
		de.drug_concept_id,
		MIN(EXTRACT(YEAR FROM de.drug_exposure_start_date)) AS drug_start_year
	FROM 
		cdm.drug_exposure de
	JOIN 
		cdm.observation_period op 
	ON 
		de.person_id = op.person_id
	AND 
		de.drug_exposure_start_date >= op.observation_period_start_date
	AND 
		de.drug_exposure_start_date <= op.observation_period_end_date
	GROUP BY 
		de.person_id,
		de.drug_concept_id
	) de 
ON 
	p.person_id = de.person_id
;
ANALYZE rawData_706
;
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TEMP TABLE tempResults_706
AS
WITH overallStats (stratum1_id, stratum2_id, avg_value, stdev_value, min_value, max_value, total)  AS (
  select subject_id as stratum1_id,
    gender_concept_id as stratum2_id,
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  FROM rawData_706
	group by subject_id, gender_concept_id
),
statsView (stratum1_id, stratum2_id, count_value, total, rn) as
(
  select subject_id as stratum1_id, gender_concept_id as stratum2_id, count_value, COUNT(*) as total, row_number() over (partition by subject_id, gender_concept_id order by count_value) as rn
  FROM rawData_706
  group by subject_id, gender_concept_id, count_value
),
priorStats (stratum1_id, stratum2_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.stratum2_id, s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on s.stratum1_id = p.stratum1_id and s.stratum2_id = p.stratum2_id and p.rn <= s.rn
  group by s.stratum1_id, s.stratum2_id, s.count_value, s.total, s.rn
)
 SELECT
706 as analysis_id,
  CAST(o.stratum1_id AS VARCHAR(255)) AS stratum1_id,
  CAST(o.stratum2_id AS VARCHAR(255)) AS stratum2_id,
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
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id and p.stratum2_id = o.stratum2_id 
GROUP BY o.stratum1_id, o.stratum2_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_706
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_706
 AS
SELECT
analysis_id, stratum1_id as stratum_1, stratum2_id as stratum_2, 
cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_706
;
truncate table rawData_706;
drop table rawData_706;
truncate table tempResults_706;
drop table tempResults_706;


-- ---- analyses/709.sql ----
-- 709	Number of drug exposure records with invalid person_id
CREATE TABLE scratch.tmpach_709
 AS
SELECT
709 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(de1.PERSON_ID) as count_value
FROM
cdm.drug_exposure de1
	left join cdm.person p1
	on p1.person_id = de1.person_id
where p1.person_id is null
;


-- ---- analyses/710.sql ----
-- 710	Number of drug exposure records outside valid observation period
CREATE TABLE scratch.tmpach_710
 AS
SELECT
710 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(de1.PERSON_ID) as count_value
FROM
cdm.drug_exposure de1
	left join cdm.observation_period op1
	on op1.person_id = de1.person_id
	and de1.drug_exposure_start_date >= op1.observation_period_start_date
	and de1.drug_exposure_start_date <= op1.observation_period_end_date
where op1.person_id is null
;


-- ---- analyses/711.sql ----
-- 711	Number of drug exposure records with end date < start date
CREATE TABLE scratch.tmpach_711
 AS
SELECT
711 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(de1.PERSON_ID) as count_value
FROM
cdm.drug_exposure de1
where de1.drug_exposure_end_date < de1.drug_exposure_start_date
;


-- ---- analyses/712.sql ----
-- 712	Number of drug exposure records with invalid provider_id
CREATE TABLE scratch.tmpach_712
 AS
SELECT
712 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(de1.PERSON_ID) as count_value
FROM
cdm.drug_exposure de1
	left join cdm.provider p1
	on p1.provider_id = de1.provider_id
where de1.provider_id is not null
	and p1.provider_id is null
;


-- ---- analyses/713.sql ----
-- 713	Number of drug exposure records with invalid visit_id
CREATE TABLE scratch.tmpach_713
 AS
SELECT
713 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(de1.PERSON_ID) as count_value
FROM
cdm.drug_exposure de1
	left join cdm.visit_occurrence vo1
	on de1.visit_occurrence_id = vo1.visit_occurrence_id
where de1.visit_occurrence_id is not null
	and vo1.visit_occurrence_id is null
;


-- ---- analyses/715.sql ----
-- 715	Distribution of days_supply by drug_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_id)
CREATE TEMP TABLE tempResults_715
AS
WITH rawData(stratum_id, count_value)  AS (
SELECT 
	de.drug_concept_id AS stratum_id,
	de.days_supply AS count_value
FROM 
	cdm.drug_exposure de
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.drug_exposure_start_date >= op.observation_period_start_date
AND 
	de.drug_exposure_start_date <= op.observation_period_end_date
WHERE 
	de.days_supply IS NOT NULL
),
overallStats (stratum_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum_id,
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  FROM rawData
	group by stratum_id
),
statsView (stratum_id, count_value, total, rn) as
(
  select stratum_id, count_value, COUNT(*) as total, row_number() over (partition by stratum_id order by count_value) as rn
  FROM rawData
  group by stratum_id, count_value
),
priorStats (stratum_id, count_value, total, accumulated) as
(
  select s.stratum_id, s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on s.stratum_id = p.stratum_id and p.rn <= s.rn
  group by s.stratum_id, s.count_value, s.total, s.rn
)
 SELECT
715 as analysis_id,
  CAST(o.stratum_id AS VARCHAR(255)) AS stratum_id,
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
FROM
priorStats p
join overallStats o on p.stratum_id = o.stratum_id
GROUP BY o.stratum_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_715
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_715
 AS
SELECT
analysis_id, stratum_id as stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_715
;
truncate table tempResults_715;
drop table tempResults_715;


-- ---- analyses/716.sql ----
-- 716	Distribution of refills by drug_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_id)
CREATE TEMP TABLE tempResults_716
AS
WITH rawData(stratum_id, count_value)  AS (
SELECT 
	de.drug_concept_id AS stratum_id,
	de.refills AS count_value
FROM 
	cdm.drug_exposure de
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.drug_exposure_start_date >= op.observation_period_start_date
AND 
	de.drug_exposure_start_date <= op.observation_period_end_date
WHERE 
	de.refills IS NOT NULL
),
overallStats (stratum_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum_id,
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  FROM rawData
	group by stratum_id
),
statsView (stratum_id, count_value, total, rn) as
(
  select stratum_id, count_value, COUNT(*) as total, row_number() over (partition by stratum_id order by count_value) as rn
  FROM rawData
  group by stratum_id, count_value
),
priorStats (stratum_id, count_value, total, accumulated) as
(
  select s.stratum_id, s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on s.stratum_id = p.stratum_id and p.rn <= s.rn
  group by s.stratum_id, s.count_value, s.total, s.rn
)
 SELECT
716 as analysis_id,
  CAST(o.stratum_id AS VARCHAR(255)) AS stratum_id,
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
FROM
priorStats p
join overallStats o on p.stratum_id = o.stratum_id
GROUP BY o.stratum_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_716
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_716
 AS
SELECT
analysis_id, stratum_id as stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_716
;
truncate table tempResults_716;
drop table tempResults_716;


-- ---- analyses/717.sql ----
-- 717	Distribution of quantity by drug_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_id)
CREATE TEMP TABLE tempResults_717
AS
WITH rawData(stratum_id, count_value)  AS (
SELECT 
	de.drug_concept_id AS stratum_id,
	CAST(de.quantity AS NUMERIC) AS count_value
FROM 
	cdm.drug_exposure de
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.drug_exposure_start_date >= op.observation_period_start_date
AND 
	de.drug_exposure_start_date <= op.observation_period_end_date
WHERE 
	de.quantity IS NOT NULL
),
overallStats (stratum_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum_id,
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  FROM rawData
	group by stratum_id
),
statsView (stratum_id, count_value, total, rn) as
(
  select stratum_id, count_value, COUNT(*) as total, row_number() over (order by count_value) as rn
  FROM rawData
  group by stratum_id, count_value
),
priorStats (stratum_id, count_value, total, accumulated) as
(
  select s.stratum_id, s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on s.stratum_id = p.stratum_id and p.rn <= s.rn
  group by s.stratum_id, s.count_value, s.total, s.rn
)
 SELECT
717 as analysis_id,
  CAST(o.stratum_id AS VARCHAR(255)) AS stratum_id,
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
FROM
priorStats p
join overallStats o on p.stratum_id = o.stratum_id
GROUP BY o.stratum_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_717
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_717
 AS
SELECT
analysis_id, stratum_id as stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_717
;
truncate table tempResults_717;
drop table tempResults_717;


-- ---- analyses/720.sql ----
-- 720	Number of drug exposure records by condition occurrence start month
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_720
AS
WITH rawData  AS (
SELECT 
	EXTRACT(YEAR FROM de.drug_exposure_start_date) * 100 + EXTRACT(MONTH FROM de.drug_exposure_start_date) AS stratum_1,
	COUNT(de.person_id) AS count_value
FROM 
	cdm.drug_exposure de
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.drug_exposure_start_date >= op.observation_period_start_date
AND 
	de.drug_exposure_start_date <= op.observation_period_end_date  
GROUP BY 
	EXTRACT(YEAR FROM de.drug_exposure_start_date)*100 + EXTRACT(MONTH FROM de.drug_exposure_start_date)
)
 SELECT
720 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/724.sql ----
-- 724
-- For each drug concept, find and rank the top 10 co-occurring drug concepts.
--
-- HINT DISTRIBUTE_ON_KEY(stratum_1)
-- Find all drug_concept_id pairs, the number of people with these pairs, 
-- and the number of times these pairs occur.
CREATE TABLE scratch.tmpach_724 
AS
WITH pairs  AS (
select d1.drug_concept_id drug_concept_id_1,
       d2.drug_concept_id drug_concept_id_2,
       count(distinct d2.person_id) num_people,
       count(*) num_cases
  from cdm.drug_exposure d1
  join cdm.drug_exposure d2
    on d1.person_id = d2.person_id
 where d1.drug_concept_id != 0
   and d2.drug_concept_id != 0
   and d1.drug_concept_id != d2.drug_concept_id
 group by d1.drug_concept_id, d2.drug_concept_id
), ranks as (
-- Rank order the pairs by the number of people who have them and use
-- the number of cases as a tie breaker
select drug_concept_id_1, 
       drug_concept_id_2, 
	   num_people,
	   num_cases,
       row_number()over(partition by drug_concept_id_1 order by num_people desc, num_cases desc) ranking
  from pairs
) 
 SELECT
724 as analysis_id,
       cast(drug_concept_id_1 as varchar(255)) as stratum_1,
	   cast(drug_concept_id_2 as varchar(255)) as stratum_2,
	   cast(ranking           as varchar(255)) as stratum_3,
	   cast(num_people        as varchar(255)) as stratum_4,
       cast(num_cases         as varchar(255)) as stratum_5,
	   num_people             as count_value		
FROM
ranks 
 where ranking <= 10
;


-- ---- analyses/725.sql ----
-- 725	Number of drug_exposure records, by drug_source_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_725
 AS
SELECT
725 AS analysis_id,
	CAST(de.drug_source_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.drug_exposure de
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.drug_exposure_start_date >= op.observation_period_start_date
AND 
	de.drug_exposure_start_date <= op.observation_period_end_date
GROUP BY 
	de.drug_source_concept_id;


-- ---- analyses/730.sql ----
-- 730	Number of drug_exposure records inside a valid observation period
CREATE TABLE scratch.tmpach_730
 AS
SELECT
730 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.drug_exposure de
JOIN 
	cdm.observation_period op
ON 
	de.person_id = op.person_id
AND 
	de.drug_exposure_start_date >= op.observation_period_start_date
AND 
	de.drug_exposure_start_date <= op.observation_period_end_date
;


-- ---- analyses/731.sql ----
-- 731	Proportion of people with at least one drug_exposure record outside a valid observation period
--
-- stratum_1:   Proportion
-- stratum_2:   Number of people with a record outside a valid observation period (numerator)
-- stratum_3:   Number of people in drug_exposure (denominator)
-- count_value: Flag (0 or 1) indicating whether any such records exist
--
CREATE TABLE scratch.tmpach_731
AS
WITH op_outside  AS (
SELECT 
	COUNT(DISTINCT de.person_id) AS person_count
FROM 
	cdm.drug_exposure de
LEFT JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.drug_exposure_start_date >= op.observation_period_start_date
AND 
	de.drug_exposure_start_date <= op.observation_period_end_date
WHERE
	op.person_id IS NULL
), de_total AS (
SELECT
	COUNT(DISTINCT person_id) person_count
FROM
	cdm.drug_exposure
)
 SELECT
731 AS analysis_id,
	CASE WHEN de.person_count != 0 THEN 
		CAST(CAST(1.0*op.person_count/de.person_count AS NUMERIC) AS VARCHAR(255)) 
	ELSE 
		CAST(NULL AS VARCHAR(255))
	END AS stratum_1, 
	CAST(op.person_count AS VARCHAR(255)) AS stratum_2,
	CAST(de.person_count AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SIGN(op.person_count) AS count_value
FROM
op_outside op
CROSS JOIN 
	de_total de
;


-- ---- analyses/732.sql ----
-- 732	Proportion of drug_exposure records outside a valid observation period
--
-- stratum_1:   Proportion
-- stratum_2:   Number of drug_exposure records outside a valid observation period (numerator)
-- stratum_3:   Number of drug_exposure records (denominator)
-- count_value: Flag (0 or 1) indicating whether any such records exist
--
CREATE TABLE scratch.tmpach_732
AS
WITH op_outside  AS (
SELECT 
	COUNT(*) AS record_count
FROM 
	cdm.drug_exposure de
LEFT JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.drug_exposure_start_date >= op.observation_period_start_date
AND 
	de.drug_exposure_start_date <= op.observation_period_end_date
WHERE
	op.person_id IS NULL
), de_total AS (
SELECT
	COUNT(*) record_count
FROM
	cdm.drug_exposure
)
 SELECT
732 AS analysis_id,
	CASE WHEN de.record_count != 0 THEN 
		CAST(CAST(1.0*op.record_count/de.record_count AS NUMERIC) AS VARCHAR(255)) 
	ELSE 
		CAST(NULL AS VARCHAR(255)) 
	END AS stratum_1, 
	CAST(op.record_count AS VARCHAR(255)) AS stratum_2,
	CAST(de.record_count AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SIGN(op.record_count) AS count_value
FROM
op_outside op
CROSS JOIN 
	de_total de
;


-- ---- analyses/791.sql ----
-- 791	Number of total persons that have at least x drug exposures
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_791
 AS
SELECT
791 AS analysis_id,
	CAST(de.drug_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(de.drg_cnt AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SUM(COUNT(de.person_id)) OVER (PARTITION BY de.drug_concept_id ORDER BY de.drg_cnt DESC) AS count_value
FROM
(
	SELECT 
		de.drug_concept_id,
		COUNT(de.drug_exposure_id) AS drg_cnt,
		de.person_id
	FROM 
		cdm.drug_exposure de
	JOIN 
		cdm.observation_period op 
	ON 
		de.person_id = op.person_id
	AND 
		de.drug_exposure_start_date >= op.observation_period_start_date
	AND 
		de.drug_exposure_start_date <= op.observation_period_end_date
	GROUP BY 
		de.person_id,
		de.drug_concept_id
	) de
GROUP BY 
	de.drug_concept_id, 
	de.drg_cnt
;


-- ---- analyses/800.sql ----
-- 800	Number of persons with at least one observation occurrence, by observation_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_800
 AS
SELECT
800 AS analysis_id,
	CAST(o.observation_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(DISTINCT o.person_id) AS count_value
FROM
cdm.observation o
JOIN 
	cdm.observation_period op 
ON 
	o.person_id = op.person_id
AND 
	o.observation_date >= op.observation_period_start_date
AND 
	o.observation_date <= op.observation_period_end_date
GROUP BY 
	o.observation_concept_id;


-- ---- analyses/801.sql ----
-- 801	Number of observation occurrence records, by observation_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_801
 AS
SELECT
801 AS analysis_id,
	CAST(o.observation_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(o.person_id) AS count_value
FROM
cdm.observation o
JOIN 
	cdm.observation_period op 
ON 
	o.person_id = op.person_id
AND 
	o.observation_date >= op.observation_period_start_date
AND 
	o.observation_date <= op.observation_period_end_date
GROUP BY 
	o.observation_concept_id;


-- ---- analyses/802.sql ----
-- 802	Number of persons by observation occurrence start month, by observation_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_802
AS
WITH rawData  AS (
SELECT 
	o.observation_concept_id AS stratum_1,
	EXTRACT(YEAR FROM o.observation_date) * 100 + EXTRACT(MONTH FROM o.observation_date) AS stratum_2,
	COUNT(DISTINCT o.person_id) AS count_value
FROM 
	cdm.observation o
JOIN 
	cdm.observation_period op 
ON 
	o.person_id = op.person_id
AND 
	o.observation_date >= op.observation_period_start_date
AND 
	o.observation_date <= op.observation_period_end_date
GROUP BY 
	o.observation_concept_id,
	EXTRACT(YEAR FROM o.observation_date) * 100 + EXTRACT(MONTH FROM o.observation_date)
)
 SELECT
802 AS analysis_id,
  CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
  CAST(stratum_2 AS VARCHAR(255)) AS stratum_2,
  CAST(NULL AS VARCHAR(255)) AS stratum_3,
  CAST(NULL AS VARCHAR(255)) AS stratum_4,
  CAST(NULL AS VARCHAR(255)) AS stratum_5,
  count_value
FROM
rawData;


-- ---- analyses/803.sql ----
-- 803	Number of distinct observation occurrence concepts per person
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TEMP TABLE tempResults_803
AS
WITH rawData(count_value)  AS (
SELECT 
	COUNT(DISTINCT o.observation_concept_id) AS count_value
FROM 
	cdm.observation o
JOIN 
	cdm.observation_period op 
ON 
	o.person_id = op.person_id
AND 
	o.observation_date >= op.observation_period_start_date
AND 
	o.observation_date <= op.observation_period_end_date
GROUP BY 
	o.person_id
),
overallStats (avg_value, stdev_value, min_value, max_value, total) as
(
  select CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
),
statsView (count_value, total, rn) as
(
  select count_value, 
  	COUNT(*) as total, 
		row_number() over (order by count_value) as rn
  FROM rawData
  group by count_value
),
priorStats (count_value, total, accumulated) as
(
  select s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on p.rn <= s.rn
  group by s.count_value, s.total, s.rn
)
 SELECT
803 as analysis_id,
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
FROM
priorStats p
CROSS JOIN overallStats o
GROUP BY o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_803
;
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TABLE scratch.tmpach_dist_803
 AS
SELECT
analysis_id, 
cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_803
;
truncate table tempResults_803;
drop table tempResults_803;


-- ---- analyses/804.sql ----
-- 804	Number of persons with at least one observation occurrence, by observation_concept_id by calendar year by gender by age decile
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_804
AS
WITH rawData  AS (
SELECT 
	o.observation_concept_id AS stratum_1,
	EXTRACT(YEAR FROM o.observation_date) AS stratum_2,
	p.gender_concept_id AS stratum_3,
	FLOOR((EXTRACT(YEAR FROM o.observation_date) - p.year_of_birth) / 10) AS stratum_4,
	COUNT(DISTINCT p.person_id) AS count_value
FROM 
	cdm.person p
JOIN 
	cdm.observation o 
ON 
	p.person_id = o.person_id
JOIN 
	cdm.observation_period op 
ON 
	o.person_id = op.person_id
AND 
	o.observation_date >= op.observation_period_start_date
AND 
	o.observation_date <= op.observation_period_end_date
GROUP BY 
	o.observation_concept_id,
	EXTRACT(YEAR FROM o.observation_date),
	p.gender_concept_id,
	FLOOR((EXTRACT(YEAR FROM o.observation_date) - p.year_of_birth) / 10)
)
 SELECT
804 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(stratum_2 AS VARCHAR(255)) AS stratum_2,
	CAST(stratum_3 AS VARCHAR(255)) AS stratum_3,
	CAST(stratum_4 AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/805.sql ----
-- 805	Number of observation occurrence records, by observation_concept_id by observation_type_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_805
 AS
SELECT
805 AS analysis_id,
	CAST(o.observation_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(o.observation_type_concept_id AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(o.person_id) AS count_value
FROM
cdm.observation o
JOIN 
	cdm.observation_period op 
ON 
	o.person_id = op.person_id
AND 
	o.observation_date >= op.observation_period_start_date
AND 
	o.observation_date <= op.observation_period_end_date
GROUP BY 
	o.observation_concept_id,
	o.observation_type_concept_id;


-- ---- analyses/806.sql ----
-- 806	Distribution of age by observation_concept_id
--HINT DISTRIBUTE_ON_KEY(subject_id)
CREATE TEMP TABLE rawData_806
AS
SELECT
o.observation_concept_id AS subject_id,
	p.gender_concept_id,
	o.observation_start_year - p.year_of_birth AS count_value
FROM
cdm.person p
JOIN (
	SELECT 
		o.person_id,
		o.observation_concept_id,
		MIN(EXTRACT(YEAR FROM o.observation_date)) AS observation_start_year
	FROM 
		cdm.observation o
	JOIN 
		cdm.observation_period op 
	ON 
		o.person_id = op.person_id
	AND 
		o.observation_date >= op.observation_period_start_date
	AND 
		o.observation_date <= op.observation_period_end_date
	GROUP BY 
		o.person_id,
		o.observation_concept_id
	) o
ON 
	p.person_id = o.person_id
;
ANALYZE rawData_806
;
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TEMP TABLE tempResults_806
AS
WITH overallStats (stratum1_id, stratum2_id, avg_value, stdev_value, min_value, max_value, total)  AS (
  select subject_id as stratum1_id,
    gender_concept_id as stratum2_id,
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  FROM rawData_806
	group by subject_id, gender_concept_id
),
statsView (stratum1_id, stratum2_id, count_value, total, rn) as
(
  select subject_id as stratum1_id, gender_concept_id as stratum2_id, count_value, COUNT(*) as total, row_number() over (partition by subject_id, gender_concept_id order by count_value) as rn
  FROM rawData_806
  group by subject_id, gender_concept_id, count_value
),
priorStats (stratum1_id, stratum2_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.stratum2_id, s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on s.stratum1_id = p.stratum1_id and s.stratum2_id = p.stratum2_id and p.rn <= s.rn
  group by s.stratum1_id, s.stratum2_id, s.count_value, s.total, s.rn
)
 SELECT
806 as analysis_id,
  CAST(o.stratum1_id AS VARCHAR(255)) AS stratum1_id,
  CAST(o.stratum2_id AS VARCHAR(255)) AS stratum2_id,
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
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id and p.stratum2_id = o.stratum2_id 
GROUP BY o.stratum1_id, o.stratum2_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_806
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_806
 AS
SELECT
analysis_id, stratum1_id as stratum_1, stratum2_id as stratum_2, 
cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_806
;
truncate table rawData_806;
drop table rawData_806;
truncate table tempResults_806;
drop table tempResults_806;


-- ---- analyses/807.sql ----
-- 807	Number of observation occurrence records, by observation_concept_id and unit_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_807
 AS
SELECT
807 AS analysis_id,
	CAST(o.observation_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(o.unit_concept_id AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(o.person_id) AS count_value
FROM
cdm.observation o
JOIN 
	cdm.observation_period op 
ON 
	o.person_id = op.person_id
AND 
	o.observation_date >= op.observation_period_start_date
AND 
	o.observation_date <= op.observation_period_end_date
GROUP BY 
	o.observation_CONCEPT_ID,
	o.unit_concept_id;


-- ---- analyses/809.sql ----
-- 809	Number of observation records with invalid person_id
CREATE TABLE scratch.tmpach_809
 AS
SELECT
809 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(o1.PERSON_ID) as count_value
FROM
cdm.observation o1
	left join cdm.person p1
	on p1.person_id = o1.person_id
where p1.person_id is null
;


-- ---- analyses/810.sql ----
-- 810	Number of observation records outside valid observation period
CREATE TABLE scratch.tmpach_810
 AS
SELECT
810 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(o1.PERSON_ID) as count_value
FROM
cdm.observation o1
	left join cdm.observation_period op1
	on op1.person_id = o1.person_id
	and o1.observation_date >= op1.observation_period_start_date
	and o1.observation_date <= op1.observation_period_end_date
where op1.person_id is null
;


-- ---- analyses/812.sql ----
-- 812	Number of observation records with invalid provider_id
CREATE TABLE scratch.tmpach_812
 AS
SELECT
812 as analysis_id,
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,  
	COUNT(o1.PERSON_ID) as count_value
FROM
cdm.observation o1
	left join cdm.provider p1
	on p1.provider_id = o1.provider_id
where o1.provider_id is not null
	and p1.provider_id is null
;


-- ---- analyses/813.sql ----
-- 813	Number of observation records with invalid visit_id
CREATE TABLE scratch.tmpach_813
 AS
SELECT
813 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(o1.PERSON_ID) as count_value
FROM
cdm.observation o1
	left join cdm.visit_occurrence vo1
	on o1.visit_occurrence_id = vo1.visit_occurrence_id
where o1.visit_occurrence_id is not null
	and vo1.visit_occurrence_id is null
;


-- ---- analyses/814.sql ----
-- 814	Number of observation records with no value (numeric, string, or concept)
CREATE TABLE scratch.tmpach_814
 AS
SELECT
814 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(o1.PERSON_ID) as count_value
FROM
cdm.observation o1
where o1.value_as_number is null
	and o1.value_as_string is null
	and o1.value_as_concept_id is null
;


-- ---- analyses/815.sql ----
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TEMP TABLE overallStats_815
AS
SELECT
o.subject_id AS stratum1_id,
	o.unit_concept_id AS stratum2_id,
	CAST(AVG(1.0 * o.count_value) AS NUMERIC) AS avg_value,
	CAST(STDDEV(count_value) AS NUMERIC) AS stdev_value,
	MIN(o.count_value) AS min_value,
	MAX(o.count_value) AS max_value,
	COUNT(*) AS total
FROM
(
	SELECT 
		o.observation_concept_id AS subject_id,
		o.unit_concept_id,
		CAST(o.value_as_number AS NUMERIC) AS count_value
	FROM 
		cdm.observation o
	JOIN 
		cdm.observation_period op 
	ON 
		o.person_id = op.person_id
	AND 
		o.observation_date >= op.observation_period_start_date
	AND 
		o.observation_date <= op.observation_period_end_date
	WHERE 
		o.unit_concept_id IS NOT NULL
	AND 
		o.value_as_number IS NOT NULL
	) o
GROUP BY 
	o.subject_id,
	o.unit_concept_id;
ANALYZE overallStats_815
;
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TEMP TABLE statsView_815
AS
SELECT
o.subject_id AS stratum1_id,
	o.unit_concept_id AS stratum2_id,
	o.count_value,
	COUNT(*) AS total,
	ROW_NUMBER() OVER (PARTITION BY o.subject_id,o.unit_concept_id ORDER BY o.count_value) AS rn
FROM
(
	SELECT 
		o.observation_concept_id AS subject_id,
		o.unit_concept_id,
		CAST(o.value_as_number AS NUMERIC) AS count_value
	FROM 
		cdm.observation o
	JOIN 
		cdm.observation_period op 
	ON 
		o.person_id = op.person_id
	AND 
		o.observation_date >= op.observation_period_start_date
	AND 
		o.observation_date <= op.observation_period_end_date
	WHERE 
		o.unit_concept_id IS NOT NULL
	AND 
		o.value_as_number IS NOT NULL
	) o
GROUP BY 
	o.subject_id,
	o.unit_concept_id,
	o.count_value;
ANALYZE statsView_815
;
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TEMP TABLE tempResults_815
AS
WITH priorStats (stratum1_id, stratum2_id, count_value, total, accumulated)  AS (
  select s.stratum1_id, s.stratum2_id, s.count_value, s.total, sum(p.total) as accumulated
  from statsView_815 s
  join statsView_815 p on s.stratum1_id = p.stratum1_id and s.stratum2_id = p.stratum2_id and p.rn <= s.rn
  group by s.stratum1_id, s.stratum2_id, s.count_value, s.total, s.rn
)
 SELECT
815 as analysis_id,
  CAST(o.stratum1_id AS VARCHAR(255)) AS stratum1_id,
  CAST(o.stratum2_id AS VARCHAR(255)) AS stratum2_id,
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
FROM
priorStats p
join overallStats_815 o on p.stratum1_id = o.stratum1_id and p.stratum2_id = o.stratum2_id 
GROUP BY o.stratum1_id, o.stratum2_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_815
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_815
 AS
SELECT
analysis_id, stratum1_id as stratum_1, stratum2_id as stratum_2, 
cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_815
;
truncate table overallStats_815;
drop table overallStats_815;
truncate table statsView_815;
drop table statsView_815;
truncate table tempResults_815;
drop table tempResults_815;


-- ---- analyses/820.sql ----
-- 820	Number of observation records by condition occurrence start month
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_820
AS
WITH rawData  AS (
SELECT 
	EXTRACT(YEAR FROM o.observation_date) * 100 + EXTRACT(MONTH FROM o.observation_date) AS stratum_1,
	COUNT(o.person_id) AS count_value
FROM 
	cdm.observation o
JOIN 
	cdm.observation_period op 
ON 
	o.person_id = op.person_id
AND 
	o.observation_date >= op.observation_period_start_date
AND 
	o.observation_date <= op.observation_period_end_date
GROUP BY 
	EXTRACT(YEAR FROM o.observation_date) * 100 + EXTRACT(MONTH FROM o.observation_date)
)
 SELECT
820 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/822.sql ----
-- 822	Number of observation records, by observation_concept_id and value_as_concept_id, observation_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_822
 AS
SELECT
822 AS analysis_id,
	CAST(o.observation_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(o.value_as_concept_id AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.observation o
JOIN 
	cdm.observation_period op 
ON 
	o.person_id = op.person_id
AND 
	o.observation_date >= op.observation_period_start_date
AND 
	o.observation_date <= op.observation_period_end_date
GROUP BY 
	o.observation_concept_id,
	o.value_as_concept_id;


-- ---- analyses/823.sql ----
-- 823	Number of observation records, by observation_concept_id and qualifier_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_823
 AS
SELECT
823 AS analysis_id,
	CAST(o.observation_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(o.qualifier_concept_id AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.observation o
JOIN 
	cdm.observation_period op 
ON 
	o.person_id = op.person_id
AND 
	o.observation_date >= op.observation_period_start_date
AND 
	o.observation_date <= op.observation_period_end_date
GROUP BY 
	o.observation_concept_id,
	o.qualifier_concept_id;


-- ---- analyses/824.sql ----
-- 824
-- For each observation concept, find and rank the top 10 co-occurring observation concepts.
--
-- HINT DISTRIBUTE_ON_KEY(stratum_1)
-- Find all observation_concept_id pairs, the number of people with these pairs, 
-- and the number of times these pairs occur.
CREATE TABLE scratch.tmpach_824 
AS
WITH pairs  AS (
select o1.observation_concept_id observation_concept_id_1,
       o2.observation_concept_id observation_concept_id_2,
       count(distinct o2.person_id) num_people,
       count(*) num_cases
  from cdm.observation o1
  join cdm.observation o2
    on o1.person_id = o2.person_id
 where o1.observation_concept_id != 0
   and o2.observation_concept_id != 0
   and o1.observation_concept_id != o2.observation_concept_id
 group by o1.observation_concept_id, o2.observation_concept_id
), ranks as (
-- Rank order the pairs by the number of people who have them and use
-- the number of cases as a tie breaker
select observation_concept_id_1, 
       observation_concept_id_2, 
	   num_people,
	   num_cases,
       row_number()over(partition by observation_concept_id_1 order by num_people desc, num_cases desc) ranking
  from pairs
) 
 SELECT
824 as analysis_id,
       cast(observation_concept_id_1 as varchar(255)) as stratum_1,
	   cast(observation_concept_id_2 as varchar(255)) as stratum_2,
	   cast(ranking                  as varchar(255)) as stratum_3,
	   cast(num_people               as varchar(255)) as stratum_4,
       cast(num_cases                as varchar(255)) as stratum_5,
	   num_people                    as count_value		
FROM
ranks 
 where ranking <= 10
;


-- ---- analyses/825.sql ----
-- 825	Number of observation records, by observation_source_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_825
 AS
SELECT
825 AS analysis_id,
	CAST(o.observation_source_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.observation o
JOIN 
	cdm.observation_period op 
ON 
	o.person_id = op.person_id
AND 
	o.observation_date >= op.observation_period_start_date
AND 
	o.observation_date <= op.observation_period_end_date
GROUP BY 
	o.observation_source_concept_id;


-- ---- analyses/826.sql ----
-- 826	Number of observation records, by value_as_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_826
 AS
SELECT
826 AS analysis_id,
	CAST(o.value_as_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.observation o
JOIN 
	cdm.observation_period op 
ON 
	o.person_id = op.person_id
AND 
	o.observation_date >= op.observation_period_start_date
AND 
	o.observation_date <= op.observation_period_end_date
GROUP BY 
	o.value_as_concept_id;


-- ---- analyses/827.sql ----
-- 827	Number of observation records, by unit_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_827
 AS
SELECT
827 AS analysis_id,
	CAST(o.unit_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.observation o
JOIN 
	cdm.observation_period op 
ON 
	o.person_id = op.person_id
AND 
	o.observation_date >= op.observation_period_start_date
AND 
	o.observation_date <= op.observation_period_end_date
GROUP BY 
	o.unit_concept_id;


-- ---- analyses/830.sql ----
-- 830	Number of observation records inside a valid observation period
CREATE TABLE scratch.tmpach_830
 AS
SELECT
830 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.observation o
JOIN 
	cdm.observation_period op 
ON 
	o.person_id = op.person_id
AND 
	o.observation_date >= op.observation_period_start_date
AND 
	o.observation_date <= op.observation_period_end_date
;


-- ---- analyses/831.sql ----
-- 831	Proportion of people with at least one observation record outside a valid observation period
--
-- stratum_1:   Proportion
-- stratum_2:   Number of people with a record outside a valid observation period (numerator)
-- stratum_3:   Number of people in observation (denominator)
-- count_value: Flag (0 or 1) indicating whether any such records exist
--
CREATE TABLE scratch.tmpach_831
AS
WITH op_outside  AS (
SELECT 
	COUNT(DISTINCT o.person_id) AS person_count
FROM 
	cdm.observation o
LEFT JOIN 
	cdm.observation_period op 
ON 
	o.person_id = op.person_id
AND 
	o.observation_date >= op.observation_period_start_date
AND 
	o.observation_date <= op.observation_period_end_date
WHERE
	op.person_id IS NULL
), o_total AS (
SELECT
	COUNT(DISTINCT person_id) person_count
FROM
	cdm.observation
)
 SELECT
831 AS analysis_id,
	CASE WHEN ot.person_count != 0 THEN 
		CAST(CAST(1.0*op.person_count/ot.person_count AS NUMERIC) AS VARCHAR(255)) 
	ELSE 
		CAST(NULL AS VARCHAR(255)) 
	END AS stratum_1, 
	CAST(op.person_count AS VARCHAR(255)) AS stratum_2,
	CAST(ot.person_count AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SIGN(op.person_count) AS count_value
FROM
op_outside op
CROSS JOIN 
	o_total ot
;


-- ---- analyses/832.sql ----
-- 832	Proportion of observation records outside a valid observation period
--
-- stratum_1:   Proportion
-- stratum_2:   Number of observation records outside a valid observation period (numerator)
-- stratum_3:   Number of observation records (denominator)
-- count_value: Flag (0 or 1) indicating whether any such records exist
--
CREATE TABLE scratch.tmpach_832
AS
WITH op_outside  AS (
SELECT 
	COUNT(*) AS record_count
FROM 
	cdm.observation o
LEFT JOIN 
	cdm.observation_period op 
ON 
	o.person_id = op.person_id
AND 
	o.observation_date >= op.observation_period_start_date
AND 
	o.observation_date <= op.observation_period_end_date
WHERE
	op.person_id IS NULL
), o_total AS (
SELECT
	COUNT(*) record_count
FROM
	cdm.observation
)
 SELECT
832 AS analysis_id,
	CASE WHEN ot.record_count != 0 THEN 
		CAST(CAST(1.0*op.record_count/ot.record_count AS NUMERIC) AS VARCHAR(255)) 
	ELSE 
		CAST(NULL AS VARCHAR(255)) 
	END AS stratum_1, 
	CAST(op.record_count AS VARCHAR(255)) AS stratum_2,
	CAST(ot.record_count AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SIGN(op.record_count) AS count_value
FROM
op_outside op
CROSS JOIN 
	o_total ot
;


-- ---- analyses/891.sql ----
-- 891	Number of total persons that have at least x observations
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_891
 AS
SELECT
891 AS analysis_id,
	CAST(o.observation_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(o.obs_cnt AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SUM(COUNT(o.person_id)) OVER (PARTITION BY o.observation_concept_id ORDER BY o.obs_cnt DESC) AS count_value
FROM
(
	SELECT 
		o.observation_concept_id,
		COUNT(o.observation_id) AS obs_cnt,
		o.person_id
	FROM 
		cdm.observation o
	JOIN 
		cdm.observation_period op 
	ON 
		o.person_id = op.person_id
	AND 
		o.observation_date >= op.observation_period_start_date
	AND 
		o.observation_date <= op.observation_period_end_date
	GROUP BY 
		o.person_id,
		o.observation_concept_id
	) o
GROUP BY 
	o.observation_concept_id, 
	o.obs_cnt
;


-- ---- analyses/900.sql ----
-- 900	Number of persons with at least one drug occurrence, by drug_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_900
 AS
SELECT
900 AS analysis_id,
	CAST(de.drug_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(DISTINCT de.person_id) AS count_value
FROM
cdm.drug_era de
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.drug_era_start_date >= op.observation_period_start_date
AND 
	de.drug_era_start_date <= op.observation_period_end_date
GROUP BY 
	de.drug_concept_id;


-- ---- analyses/901.sql ----
-- 901	Number of drug occurrence records, by drug_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_901
 AS
SELECT
901 AS analysis_id,
	CAST(de.drug_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(de.person_id) AS count_value
FROM
cdm.drug_era de
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.drug_era_start_date >= op.observation_period_start_date
AND 
	de.drug_era_start_date <= op.observation_period_end_date
GROUP BY 
	de.drug_concept_id;


-- ---- analyses/902.sql ----
-- 902	Number of persons by drug occurrence start month, by drug_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_902
AS
WITH rawData  AS (
SELECT 
	de.drug_concept_id AS stratum_1,
	EXTRACT(YEAR FROM de.drug_era_start_date) * 100 + EXTRACT(MONTH FROM de.drug_era_start_date) AS stratum_2,
	COUNT(DISTINCT de.person_id) AS count_value
FROM 
	cdm.drug_era de
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.drug_era_start_date >= op.observation_period_start_date
AND 
	de.drug_era_start_date <= op.observation_period_end_date
GROUP BY 
	de.drug_concept_id,
	EXTRACT(YEAR FROM de.drug_era_start_date) * 100 + EXTRACT(MONTH FROM de.drug_era_start_date)
)
 SELECT
902 AS analysis_id,
  CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
  CAST(stratum_2 AS VARCHAR(255)) AS stratum_2,
  CAST(NULL AS VARCHAR(255)) AS stratum_3,
  CAST(NULL AS VARCHAR(255)) AS stratum_4,
  CAST(NULL AS VARCHAR(255)) AS stratum_5,
  count_value
FROM
rawData;


-- ---- analyses/903.sql ----
-- 903	Number of distinct drug era concepts per person
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TEMP TABLE tempResults_903
AS
WITH rawData(count_value)  AS (
SELECT
	COUNT(DISTINCT de.drug_concept_id) AS count_value
FROM 
	cdm.drug_era de
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.drug_era_start_date >= op.observation_period_start_date
AND 
	de.drug_era_start_date <= op.observation_period_end_date
GROUP BY 
	de.person_id
),
overallStats (avg_value, stdev_value, min_value, max_value, total) as
(
  select CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
),
statsView (count_value, total, rn) as
(
  select count_value, 
  	COUNT(*) as total, 
		row_number() over (order by count_value) as rn
  FROM rawData
  group by count_value
),
priorStats (count_value, total, accumulated) as
(
  select s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on p.rn <= s.rn
  group by s.count_value, s.total, s.rn
)
 SELECT
903 as analysis_id,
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
FROM
priorStats p
CROSS JOIN overallStats o
GROUP BY o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_903
;
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TABLE scratch.tmpach_dist_903
 AS
SELECT
analysis_id, 
cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_903
;
truncate table tempResults_903;
drop table tempResults_903;


-- ---- analyses/904.sql ----
-- 904	Number of persons with at least one drug occurrence, by drug_concept_id by calendar year by gender by age decile
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_904
AS
WITH rawData  AS (
SELECT 
	de.drug_concept_id AS stratum_1,
	EXTRACT(YEAR FROM de.drug_era_start_date) AS stratum_2,
	p.gender_concept_id AS stratum_3,
	FLOOR((EXTRACT(YEAR FROM de.drug_era_start_date) - p.year_of_birth) / 10) AS stratum_4,
	COUNT(DISTINCT p.person_id) AS count_value
FROM 
	cdm.person p
JOIN 
	cdm.drug_era de 
ON 
	p.person_id = de.person_id
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.drug_era_start_date >= op.observation_period_start_date
AND 
	de.drug_era_start_date <= op.observation_period_end_date
GROUP BY 
	de.drug_concept_id,
	EXTRACT(YEAR FROM de.drug_era_start_date),
	p.gender_concept_id,
	FLOOR((EXTRACT(YEAR FROM de.drug_era_start_date) - p.year_of_birth) / 10)
)
 SELECT
904 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(stratum_2 AS VARCHAR(255)) AS stratum_2,
	CAST(stratum_3 AS VARCHAR(255)) AS stratum_3,
	CAST(stratum_4 AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/906.sql ----
-- 906	Distribution of age by drug_concept_id
--HINT DISTRIBUTE_ON_KEY(subject_id)
CREATE TEMP TABLE rawData_906
AS
SELECT
de.drug_concept_id AS subject_id,
	p.gender_concept_id,
	de.drug_start_year - p.year_of_birth AS count_value
FROM
cdm.person p
JOIN (
	SELECT 
		de.person_id,
		de.drug_concept_id,
		MIN(EXTRACT(YEAR FROM de.drug_era_start_date)) AS drug_start_year
	FROM 
		cdm.drug_era de
	JOIN 
		cdm.observation_period op 
	ON 
		de.person_id = op.person_id
	AND 
		de.drug_era_start_date >= op.observation_period_start_date
	AND 
		de.drug_era_start_date <= op.observation_period_end_date	
	GROUP BY 
		de.person_id,
		de.drug_concept_id
	) de 
ON 
	p.person_id = de.person_id
;
ANALYZE rawData_906
;
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TEMP TABLE tempResults_906
AS
WITH overallStats (stratum1_id, stratum2_id, avg_value, stdev_value, min_value, max_value, total)  AS (
  select subject_id as stratum1_id,
    gender_concept_id as stratum2_id,
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  FROM rawData_906
	group by subject_id, gender_concept_id
),
statsView (stratum1_id, stratum2_id, count_value, total, rn) as
(
  select subject_id as stratum1_id, gender_concept_id as stratum2_id, count_value, COUNT(*) as total, row_number() over (partition by subject_id, gender_concept_id order by count_value) as rn
  FROM rawData_906
  group by subject_id, gender_concept_id, count_value
),
priorStats (stratum1_id, stratum2_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.stratum2_id, s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on s.stratum1_id = p.stratum1_id and s.stratum2_id = p.stratum2_id and p.rn <= s.rn
  group by s.stratum1_id, s.stratum2_id, s.count_value, s.total, s.rn
)
 SELECT
906 as analysis_id,
  CAST(o.stratum1_id AS VARCHAR(255)) AS stratum1_id,
  CAST(o.stratum2_id AS VARCHAR(255)) AS stratum2_id,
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
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id and p.stratum2_id = o.stratum2_id 
GROUP BY o.stratum1_id, o.stratum2_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_906
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_906
 AS
SELECT
analysis_id, stratum1_id as stratum_1, stratum2_id as stratum_2, 
cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_906
;
truncate table rawData_906;
drop table rawData_906;
truncate table tempResults_906;
drop table tempResults_906;


-- ---- analyses/907.sql ----
-- 907	Distribution of drug era length, by drug_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TEMP TABLE tempResults_907
AS
WITH rawData(stratum1_id, count_value)  AS (
SELECT 
	de.drug_concept_id AS stratum1_id,
	(CAST(de.drug_era_end_date AS DATE) - CAST(de.drug_era_start_date AS DATE)) AS count_value
FROM 
	cdm.drug_era de
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.drug_era_start_date >= op.observation_period_start_date
AND 
	de.drug_era_start_date <= op.observation_period_end_date
),
overallStats (stratum1_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum1_id, 
  	CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
  group by stratum1_id
),
statsView (stratum1_id, count_value, total, rn) as
(
  select stratum1_id, 
		count_value, 
  	COUNT(*) as total, 
		row_number() over (partition by stratum1_id order by count_value) as rn
  FROM rawData
  group by stratum1_id, count_value
),
priorStats (stratum1_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on s.stratum1_id = p.stratum1_id and p.rn <= s.rn
  group by s.stratum1_id, s.count_value, s.total, s.rn
)
 SELECT
907 as analysis_id,
  CAST(p.stratum1_id AS VARCHAR(255)) as stratum_1,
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
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id
GROUP BY p.stratum1_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_907
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_907
 AS
SELECT
analysis_id, stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_907
;
truncate table tempResults_907;
drop table tempResults_907;


-- ---- analyses/908.sql ----
-- 908	Number of drug eras with invalid person
CREATE TABLE scratch.tmpach_908
 AS
SELECT
908 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(de1.PERSON_ID) as count_value
FROM
cdm.drug_era de1
	left join cdm.person p1
	on p1.person_id = de1.person_id
where p1.person_id is null
;


-- ---- analyses/910.sql ----
-- 910	Number of drug_era records outside a valid observation period
CREATE TABLE scratch.tmpach_910
 AS
SELECT
910 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.drug_era de
LEFT JOIN 
	cdm.observation_period op
ON 
	de.person_id = op.person_id
AND 
	de.drug_era_start_date >= op.observation_period_start_date
AND 
	de.drug_era_start_date <= op.observation_period_end_date
WHERE 
	op.person_id IS NULL
;


-- ---- analyses/911.sql ----
-- 911	Number of drug eras with end date < start date
CREATE TABLE scratch.tmpach_911
 AS
SELECT
911 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(de1.PERSON_ID) as count_value
FROM
cdm.drug_era de1
where de1.drug_era_end_date < de1.drug_era_start_date
;


-- ---- analyses/920.sql ----
-- 920	Number of drug era records by drug era start month
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_920
AS
WITH rawData  AS (
SELECT 
	EXTRACT(YEAR FROM de.drug_era_start_date) * 100 + EXTRACT(MONTH FROM de.drug_era_start_date) AS stratum_1,
	COUNT(de.person_id) AS count_value
FROM 
	cdm.drug_era de
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.drug_era_start_date >= op.observation_period_start_date
AND 
	de.drug_era_start_date <= op.observation_period_end_date
GROUP BY 
	EXTRACT(YEAR FROM de.drug_era_start_date)*100 + EXTRACT(MONTH FROM de.drug_era_start_date)
)
 SELECT
920 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/930.sql ----
-- 930	Number of drug_era records inside a valid observation period
CREATE TABLE scratch.tmpach_930
 AS
SELECT
930 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.drug_era de
JOIN 
	cdm.observation_period op
ON 
	de.person_id = op.person_id
AND 
	de.drug_era_start_date >= op.observation_period_start_date
AND 
	de.drug_era_start_date <= op.observation_period_end_date
;


-- ---- analyses/931.sql ----
-- 931	Proportion of people with at least one drug_era record outside a valid observation period
--
-- stratum_1:   Proportion
-- stratum_2:   Number of people with a record outside a valid observation period (numerator)
-- stratum_3:   Number of people in drug_era (denominator)
-- count_value: Flag (0 or 1) indicating whether any such records exist
--
CREATE TABLE scratch.tmpach_931
AS
WITH op_outside  AS (
SELECT 
	COUNT(DISTINCT de.person_id) AS person_count
FROM 
	cdm.drug_era de
LEFT JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.drug_era_start_date >= op.observation_period_start_date
AND 
	de.drug_era_start_date <= op.observation_period_end_date
WHERE
	op.person_id IS NULL
), de_total AS (
SELECT
	COUNT(DISTINCT person_id) person_count
FROM
	cdm.drug_era
)
 SELECT
931 AS analysis_id,
	CASE WHEN det.person_count != 0 THEN 
		CAST(CAST(1.0*op.person_count/det.person_count AS NUMERIC) AS VARCHAR(255)) 
	ELSE 
		CAST(NULL AS VARCHAR(255)) 
	END AS stratum_1, 
	CAST(op.person_count AS VARCHAR(255)) AS stratum_2,
	CAST(det.person_count AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SIGN(op.person_count) AS count_value
FROM
op_outside op
CROSS JOIN 
	de_total det
;


-- ---- analyses/932.sql ----
-- 932	Proportion of drug_era records outside a valid observation period
--
-- stratum_1:   Proportion
-- stratum_2:   Number of drug_era records outside a valid observation period (numerator)
-- stratum_3:   Number of drug_era records (denominator)
-- count_value: Flag (0 or 1) indicating whether any such records exist
--
CREATE TABLE scratch.tmpach_932
AS
WITH op_outside  AS (
SELECT 
	COUNT(*) AS record_count
FROM 
	cdm.drug_era de
LEFT JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.drug_era_start_date >= op.observation_period_start_date
AND 
	de.drug_era_start_date <= op.observation_period_end_date
WHERE
	op.person_id IS NULL
), de_total AS (
SELECT
	COUNT(*) record_count
FROM
	cdm.drug_era
)
 SELECT
932 AS analysis_id,
	CASE WHEN det.record_count != 0 THEN 
		CAST(CAST(1.0*op.record_count/det.record_count AS NUMERIC) AS VARCHAR(255)) 
	ELSE
		CAST(NULL AS VARCHAR(255))
	END AS stratum_1, 
	CAST(op.record_count AS VARCHAR(255)) AS stratum_2,
	CAST(det.record_count AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SIGN(op.record_count) AS count_value
FROM
op_outside op
CROSS JOIN 
	de_total det
;


-- ---- analyses/1000.sql ----
-- 1000	Number of persons with at least one condition occurrence, by condition_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1000
 AS
SELECT
1000 AS analysis_id,
	CAST(ce.condition_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(DISTINCT ce.person_id) AS count_value
FROM
cdm.condition_era ce
JOIN 
	cdm.observation_period op 
ON 
	ce.person_id = op.person_id
AND 
	ce.condition_era_start_date >= op.observation_period_start_date
AND 
	ce.condition_era_start_date <= op.observation_period_end_date	
GROUP BY 
	ce.condition_concept_id;


-- ---- analyses/1001.sql ----
-- 1001	Number of condition occurrence records, by condition_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1001
 AS
SELECT
1001 AS analysis_id,
	CAST(ce.condition_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(ce.person_id) AS count_value
FROM
cdm.condition_era ce
JOIN 
	cdm.observation_period op 
ON 
	ce.person_id = op.person_id
AND 
	ce.condition_era_start_date >= op.observation_period_start_date
AND 
	ce.condition_era_start_date <= op.observation_period_end_date	
GROUP BY 
	ce.condition_concept_id;


-- ---- analyses/1002.sql ----
-- 1002	Number of persons by condition occurrence start month, by condition_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1002
AS
WITH rawData  AS (
SELECT 
	ce.condition_concept_id AS stratum_1,
	EXTRACT(YEAR FROM ce.condition_era_start_date) * 100 + EXTRACT(MONTH FROM ce.condition_era_start_date) AS stratum_2,
	COUNT(DISTINCT ce.person_id) AS count_value
FROM 
	cdm.condition_era ce
JOIN 
	cdm.observation_period op 
ON 
	ce.person_id = op.person_id
AND 
	ce.condition_era_start_date >= op.observation_period_start_date
AND 
	ce.condition_era_start_date <= op.observation_period_end_date	
GROUP BY 
	ce.condition_concept_id,
	EXTRACT(YEAR FROM ce.condition_era_start_date) * 100 + EXTRACT(MONTH FROM ce.condition_era_start_date)
)
 SELECT
1002 as analysis_id,
  CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
  CAST(stratum_2 AS VARCHAR(255)) AS stratum_2,
  CAST(NULL AS VARCHAR(255)) AS stratum_3,
  CAST(NULL AS VARCHAR(255)) AS stratum_4,
  CAST(NULL AS VARCHAR(255)) AS stratum_5,
  count_value
FROM
rawData;


-- ---- analyses/1003.sql ----
-- 1003	Number of distinct condition era concepts per person
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TEMP TABLE tempResults_1003
AS
WITH rawData(count_value)  AS (
SELECT 
	COUNT(DISTINCT ce.condition_concept_id) AS count_value
FROM 
	cdm.condition_era ce
JOIN 
	cdm.observation_period op 
ON 
	ce.person_id = op.person_id
AND 
	ce.condition_era_start_date >= op.observation_period_start_date
AND 
	ce.condition_era_start_date <= op.observation_period_end_date	
GROUP BY 
	ce.person_id
),
overallStats (avg_value, stdev_value, min_value, max_value, total) as
(
  select CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
),
statsView (count_value, total, rn) as
(
  select count_value, 
  	COUNT(*) as total, 
		row_number() over (order by count_value) as rn
  FROM rawData
  group by count_value
),
priorStats (count_value, total, accumulated) as
(
  select s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on p.rn <= s.rn
  group by s.count_value, s.total, s.rn
)
 SELECT
1003 as analysis_id,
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
FROM
priorStats p
CROSS JOIN overallStats o
GROUP BY o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1003
;
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TABLE scratch.tmpach_dist_1003
 AS
SELECT
analysis_id, 
cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1003
;
truncate table tempResults_1003;
drop table tempResults_1003;


-- ---- analyses/1004.sql ----
-- 1004	Number of persons with at least one condition occurrence, by condition_concept_id by calendar year by gender by age decile
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1004
AS
WITH rawData  AS (
SELECT 
	ce.condition_concept_id AS stratum_1,
	EXTRACT(YEAR FROM ce.condition_era_start_date) AS stratum_2,
	p.gender_concept_id AS stratum_3,
	FLOOR((EXTRACT(YEAR FROM ce.condition_era_start_date) - p.year_of_birth) / 10) AS stratum_4,
	COUNT(DISTINCT p.person_id) AS count_value
FROM 
	cdm.person p
JOIN 
	cdm.condition_era ce 
ON 
	p.person_id = ce.person_id
JOIN 
	cdm.observation_period op 
ON 
	ce.person_id = op.person_id
AND 
	ce.condition_era_start_date >= op.observation_period_start_date
AND 
	ce.condition_era_start_date <= op.observation_period_end_date	
GROUP BY 
	ce.condition_concept_id,
	EXTRACT(YEAR FROM ce.condition_era_start_date),
	p.gender_concept_id,
	FLOOR((EXTRACT(YEAR FROM ce.condition_era_start_date) - p.year_of_birth) / 10)
)
 SELECT
1004 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(stratum_2 AS VARCHAR(255)) AS stratum_2,
	CAST(stratum_3 AS VARCHAR(255)) AS stratum_3,
	CAST(stratum_4 AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/1006.sql ----
-- 1006	Distribution of age by condition_concept_id
--HINT DISTRIBUTE_ON_KEY(subject_id)
CREATE TEMP TABLE rawData_1006
AS
SELECT
ce.condition_concept_id AS subject_id,
	p.gender_concept_id,
	ce.condition_start_year - p.year_of_birth AS count_value
FROM
cdm.person p
JOIN (
	SELECT 
		ce.person_id,
		ce.condition_concept_id,
		MIN(EXTRACT(YEAR FROM ce.condition_era_start_date)) AS condition_start_year
	FROM 
		cdm.condition_era ce
	JOIN 
		cdm.observation_period op 
	ON 
		ce.person_id = op.person_id
	AND 
		ce.condition_era_start_date >= op.observation_period_start_date
	AND 
		ce.condition_era_start_date <= op.observation_period_end_date			
	GROUP BY 
		ce.person_id,
		ce.condition_concept_id
	) ce 
ON 
	p.person_id = ce.person_id
;
ANALYZE rawData_1006
;
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TEMP TABLE tempResults_1006
AS
WITH overallStats (stratum1_id, stratum2_id, avg_value, stdev_value, min_value, max_value, total)  AS (
  select subject_id as stratum1_id,
    gender_concept_id as stratum2_id,
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  FROM rawData_1006
	group by subject_id, gender_concept_id
),
statsView (stratum1_id, stratum2_id, count_value, total, rn) as
(
  select subject_id as stratum1_id, gender_concept_id as stratum2_id, count_value, COUNT(*) as total, row_number() over (partition by subject_id, gender_concept_id order by count_value) as rn
  FROM rawData_1006
  group by subject_id, gender_concept_id, count_value
),
priorStats (stratum1_id, stratum2_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.stratum2_id, s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on s.stratum1_id = p.stratum1_id and s.stratum2_id = p.stratum2_id and p.rn <= s.rn
  group by s.stratum1_id, s.stratum2_id, s.count_value, s.total, s.rn
)
 SELECT
1006 as analysis_id,
  CAST(o.stratum1_id AS VARCHAR(255)) AS stratum1_id,
  CAST(o.stratum2_id AS VARCHAR(255)) AS stratum2_id,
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
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id and p.stratum2_id = o.stratum2_id 
GROUP BY o.stratum1_id, o.stratum2_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1006
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1006
 AS
SELECT
analysis_id, stratum1_id as stratum_1, stratum2_id as stratum_2, 
cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1006
;
truncate table rawData_1006;
drop table rawData_1006;
truncate table tempResults_1006;
drop table tempResults_1006;


-- ---- analyses/1007.sql ----
-- 1007	Distribution of condition era length, by condition_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TEMP TABLE tempResults_1007
AS
WITH rawData(stratum1_id, count_value)  AS (
SELECT 
	ce.condition_concept_id AS stratum1_id,
	(CAST(ce.condition_era_end_date AS DATE) - CAST(ce.condition_era_start_date AS DATE)) AS count_value
FROM 
	cdm.condition_era ce
JOIN 
	cdm.observation_period op 
ON 
	ce.person_id = op.person_id
AND 
	ce.condition_era_start_date >= op.observation_period_start_date
AND 
	ce.condition_era_start_date <= op.observation_period_end_date	
),
overallStats (stratum1_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum1_id, 
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
  group by stratum1_id
),
statsView (stratum1_id, count_value, total, rn) as
(
  select stratum1_id, 
		count_value, 
  	COUNT(*) as total, 
		row_number() over (partition by stratum1_id order by count_value) as rn
  FROM rawData
  group by stratum1_id, count_value
),
priorStats (stratum1_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on s.stratum1_id = p.stratum1_id and p.rn <= s.rn
  group by s.stratum1_id, s.count_value, s.total, s.rn
)
 SELECT
1007 as analysis_id,
  CAST(p.stratum1_id AS VARCHAR(255)) as stratum_1,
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
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id
GROUP BY p.stratum1_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1007
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1007
 AS
SELECT
analysis_id, stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1007
;
truncate table tempResults_1007;
drop table tempResults_1007;


-- ---- analyses/1008.sql ----
-- 1008	Number of condition eras with invalid person
CREATE TABLE scratch.tmpach_1008
 AS
SELECT
1008 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(ce1.PERSON_ID) as count_value
FROM
cdm.condition_era ce1
	left join cdm.person p1
	on p1.person_id = ce1.person_id
where p1.person_id is null
;


-- ---- analyses/1010.sql ----
-- 1010	Number of condition_era records outside a valid observation period
CREATE TABLE scratch.tmpach_1010
 AS
SELECT
1010 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.condition_era ce
LEFT JOIN 
	cdm.observation_period op 
ON 
	ce.person_id = op.person_id
AND 
	ce.condition_era_start_date >= op.observation_period_start_date
AND 
	ce.condition_era_start_date <= op.observation_period_end_date
WHERE 
	op.person_id IS NULL
;


-- ---- analyses/1011.sql ----
-- 1011	Number of condition eras with end date < start date
CREATE TABLE scratch.tmpach_1011
 AS
SELECT
1011 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(ce1.PERSON_ID) as count_value
FROM
cdm.condition_era ce1
where ce1.condition_era_end_date < ce1.condition_era_start_date
;


-- ---- analyses/1020.sql ----
-- 1020	Number of condition era records by condition era start month
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1020
AS
WITH rawData  AS (
SELECT 
	EXTRACT(YEAR FROM ce.condition_era_start_date) * 100 + EXTRACT(MONTH FROM ce.condition_era_start_date) AS stratum_1,
	COUNT(ce.person_id) AS count_value
FROM 
	cdm.condition_era ce
JOIN 
	cdm.observation_period op 
ON 
	ce.person_id = op.person_id
AND 
	ce.condition_era_start_date >= op.observation_period_start_date
AND 
	ce.condition_era_start_date <= op.observation_period_end_date	
GROUP BY 
	EXTRACT(YEAR FROM ce.condition_era_start_date)*100 + EXTRACT(MONTH FROM ce.condition_era_start_date)
)
 SELECT
1020 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/1030.sql ----
-- 1030	Number of condition_era records inside a valid observation period
CREATE TABLE scratch.tmpach_1030
 AS
SELECT
1030 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.condition_era ce
JOIN 
	cdm.observation_period op 
ON 
	ce.person_id = op.person_id
AND 
	ce.condition_era_start_date >= op.observation_period_start_date
AND 
	ce.condition_era_start_date <= op.observation_period_end_date
;


-- ---- analyses/1031.sql ----
-- 1031	Proportion of people with at least one condition_era record outside a valid observation period
--
-- stratum_1:   Proportion
-- stratum_2:   Number of people with a record outside a valid observation period (numerator)
-- stratum_3:   Number of people in condition_era (denominator)
-- count_value: Flag (0 or 1) indicating whether any such records exist
--
CREATE TABLE scratch.tmpach_1031
AS
WITH op_outside  AS (
SELECT 
	COUNT(DISTINCT ce.person_id) AS person_count
FROM 
	cdm.condition_era ce
LEFT JOIN 
	cdm.observation_period op 
ON 
	ce.person_id = op.person_id
AND 
	ce.condition_era_start_date >= op.observation_period_start_date
AND 
	ce.condition_era_start_date <= op.observation_period_end_date
WHERE
	op.person_id IS NULL
), ce_total AS (
SELECT
	COUNT(DISTINCT person_id) person_count
FROM
	cdm.condition_era
)
 SELECT
1031 AS analysis_id,
	CASE WHEN cet.person_count != 0 THEN 
		CAST(CAST(1.0*op.person_count/cet.person_count AS NUMERIC) AS VARCHAR(255)) 
	ELSE 
		CAST(NULL AS VARCHAR(255)) 
	END AS stratum_1, 
	CAST(op.person_count AS VARCHAR(255)) AS stratum_2,
	CAST(cet.person_count AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SIGN(op.person_count) AS count_value
FROM
op_outside op
CROSS JOIN 
	ce_total cet
;


-- ---- analyses/1032.sql ----
-- 1032	Proportion of condition_era records outside a valid observation period
--
-- stratum_1:   Proportion
-- stratum_2:   Number of condition_era records outside a valid observation period (numerator)
-- stratum_3:   Number of condition_era records (denominator)
-- count_value: Flag (0 or 1) indicating whether any such records exist
--
CREATE TABLE scratch.tmpach_1032
AS
WITH op_outside  AS (
SELECT 
	COUNT(*) AS record_count
FROM 
	cdm.condition_era ce
LEFT JOIN 
	cdm.observation_period op 
ON 
	ce.person_id = op.person_id
AND 
	ce.condition_era_start_date >= op.observation_period_start_date
AND 
	ce.condition_era_start_date <= op.observation_period_end_date
WHERE
	op.person_id IS NULL
), ce_total AS (
SELECT
	COUNT(*) record_count
FROM
	cdm.condition_era
)
 SELECT
1032 AS analysis_id,
	CASE WHEN cet.record_count != 0 THEN
		CAST(CAST(1.0*op.record_count/cet.record_count AS NUMERIC) AS VARCHAR(255)) 
	ELSE 
		CAST(NULL AS VARCHAR(255)) 
	END AS stratum_1, 
	CAST(op.record_count AS VARCHAR(255)) AS stratum_2,
	CAST(cet.record_count AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SIGN(op.record_count) AS count_value
FROM
op_outside op
CROSS JOIN 
	ce_total cet
;


-- ---- analyses/1100.sql ----
-- 1100	Number of persons by location 3-digit zip
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1100
AS
WITH rawData  AS (
  SELECT
    LEFT(l1.zip, 3) AS stratum_1,
    l1.location_id AS stratum_2,
    COUNT(DISTINCT p1.person_id) AS count_value
  FROM cdm.person p1
  INNER JOIN cdm.location l1
    ON p1.location_id = l1.location_id
  WHERE p1.location_id IS NOT NULL
    AND l1.zip IS NOT NULL
  GROUP BY LEFT(l1.zip, 3), l1.location_id
)
 SELECT
1100 AS analysis_id,
  CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
  CAST(stratum_2 AS VARCHAR(255)) AS stratum_2,
  CAST(NULL AS VARCHAR(255)) AS stratum_3,
  CAST(NULL AS VARCHAR(255)) AS stratum_4,
  CAST(NULL AS VARCHAR(255)) AS stratum_5,
  count_value
FROM
rawData;


-- ---- analyses/1101.sql ----
-- 1101	Number of persons by location state
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1101
 AS
SELECT
1101 AS analysis_id,
  CAST(l1.state AS VARCHAR(255)) AS stratum_1,
  CAST(l1.location_id AS VARCHAR(255)) AS stratum_2,
  CAST(NULL AS VARCHAR(255)) AS stratum_3,
  CAST(NULL AS VARCHAR(255)) AS stratum_4,
  CAST(NULL AS VARCHAR(255)) AS stratum_5,
  COUNT(DISTINCT p1.person_id) AS count_value
FROM
cdm.person p1
INNER JOIN cdm.location l1
  ON p1.location_id = l1.location_id
WHERE p1.location_id IS NOT NULL
  AND l1.state IS NOT NULL
GROUP BY l1.state, l1.location_id;

-- ---- analyses/1102.sql ----
-- 1102	Number of care sites by location 3-digit zip
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1102
AS
WITH rawData  AS (
  SELECT
    LEFT(l1.zip, 3) AS stratum_1,
    cs1.location_id AS stratum_2,
    COUNT(DISTINCT cs1.care_site_id) AS count_value
  FROM cdm.care_site cs1
  INNER JOIN cdm.location l1
    ON cs1.location_id = l1.location_id
  WHERE cs1.location_id IS NOT NULL
    AND l1.zip IS NOT NULL
  GROUP BY LEFT(l1.zip, 3), cs1.location_id
)
 SELECT
1102 AS analysis_id,
  CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
  CAST(stratum_2 AS VARCHAR(255)) AS stratum_2,
  CAST(NULL AS VARCHAR(255)) AS stratum_3,
  CAST(NULL AS VARCHAR(255)) AS stratum_4,
  CAST(NULL AS VARCHAR(255)) AS stratum_5,
  count_value
FROM
rawData;


-- ---- analyses/1103.sql ----
-- 1103	Number of care sites by location state
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1103
 AS
SELECT
1103 AS analysis_id,
  CAST(l1.state AS VARCHAR(255)) AS stratum_1,
  CAST(cs1.location_id AS VARCHAR(255)) AS stratum_2,
  CAST(NULL AS VARCHAR(255)) AS stratum_3,
  CAST(NULL AS VARCHAR(255)) AS stratum_4,
  CAST(NULL AS VARCHAR(255)) AS stratum_5,
  COUNT(DISTINCT cs1.care_site_id) AS count_value
FROM
cdm.care_site cs1
INNER JOIN cdm.location l1
  ON cs1.location_id = l1.location_id
WHERE cs1.location_id IS NOT NULL
  AND l1.state IS NOT NULL
GROUP BY l1.state, cs1.location_id;

-- ---- analyses/1200.sql ----
-- 1200	Number of persons by place of service
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1200
 AS
SELECT
1200 as analysis_id,  
	CAST(cs1.place_of_service_concept_id AS VARCHAR(255)) as stratum_1, 
	cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(person_id) as count_value
FROM
cdm.person p1
	inner join cdm.care_site cs1
	on p1.care_site_id = cs1.care_site_id
where p1.care_site_id is not null
	and cs1.place_of_service_concept_id is not null
group by cs1.place_of_service_concept_id;


-- ---- analyses/1201.sql ----
-- 1201	Number of visits by place of service
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1201
 AS
SELECT
1201 as analysis_id,  
	CAST(cs1.place_of_service_concept_id AS VARCHAR(255)) as stratum_1, 
	cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(visit_occurrence_id) as count_value
FROM
cdm.visit_occurrence vo1
	inner join cdm.care_site cs1
	on vo1.care_site_id = cs1.care_site_id
where vo1.care_site_id is not null
	and cs1.place_of_service_concept_id is not null
group by cs1.place_of_service_concept_id;


-- ---- analyses/1202.sql ----
-- 1202	Number of care sites by place of service
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1202
 AS
SELECT
1202 as analysis_id,  
	CAST(cs1.place_of_service_concept_id AS VARCHAR(255)) as stratum_1,
	cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(care_site_id) as count_value
FROM
cdm.care_site cs1
where cs1.place_of_service_concept_id is not null
group by cs1.place_of_service_concept_id;


-- ---- analyses/1203.sql ----
-- 1203	Number of visits by place of service discharge type
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1203
 AS
SELECT
1203 AS analysis_id,
	CAST(vo.discharged_to_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.visit_occurrence vo
JOIN 
	cdm.observation_period op 
ON 
	vo.person_id = op.person_id
AND 
	vo.visit_start_date >= op.observation_period_start_date
AND 
	vo.visit_start_date <= op.observation_period_end_date
WHERE 
	vo.discharged_to_concept_id != 0
GROUP BY 
	vo.discharged_to_concept_id;


-- ---- analyses/1300.sql ----
-- 1300	Number of persons with at least one visit detail, by visit_detail_concept_id
-- restricted to visits overlapping with observation period
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1300
 AS
SELECT
1300 AS analysis_id,
	CAST(vd.visit_detail_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(DISTINCT vd.person_id) AS count_value
FROM
cdm.visit_detail vd
JOIN 
    cdm.observation_period op 
ON 
	vd.person_id = op.person_id
AND	
	vd.visit_detail_start_date >= op.observation_period_start_date  
AND 
	vd.visit_detail_start_date <= op.observation_period_end_date
GROUP BY 
	vd.visit_detail_concept_id
;


-- ---- analyses/1301.sql ----
-- 1301	Number of visit detail records, by visit_detail_concept_id
-- restricted to visits overlapping with observation period
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1301
 AS
SELECT
1301 AS analysis_id,
	CAST(vd.visit_detail_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(vd.person_id) AS count_value
FROM
cdm.visit_detail vd
JOIN 
	cdm.observation_period op 
ON 
	vd.person_id = op.person_id
AND	
	vd.visit_detail_start_date >= op.observation_period_start_date  
AND 
	vd.visit_detail_start_date <= op.observation_period_end_date
GROUP BY 
	vd.visit_detail_concept_id;


-- ---- analyses/1302.sql ----
-- 1302	Number of persons by visit detail start month, by visit_detail_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1302
AS
WITH rawData  AS (
SELECT
	vd.visit_detail_concept_id AS stratum_1,
	EXTRACT(YEAR FROM vd.visit_detail_start_date)*100 + EXTRACT(MONTH FROM vd.visit_detail_start_date) AS stratum_2,
	COUNT(DISTINCT vd.person_id) AS count_value
FROM
	cdm.visit_detail vd 
JOIN 
	cdm.observation_period op 
ON 
	vd.person_id = op.person_id
AND	
	vd.visit_detail_start_date >= op.observation_period_start_date  
AND 
	vd.visit_detail_start_date <= op.observation_period_end_date
GROUP BY 
	vd.visit_detail_concept_id,
	EXTRACT(YEAR FROM vd.visit_detail_start_date)*100 + EXTRACT(MONTH FROM vd.visit_detail_start_date)
)
 SELECT
1302 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(stratum_2 AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/1303.sql ----
-- 1303	Number of distinct visit detail concepts per person
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TEMP TABLE tempResults_1303
AS
WITH rawData(person_id, count_value)  AS (
SELECT 
	vd.person_id,
	COUNT(DISTINCT vd.visit_detail_concept_id) AS count_value
FROM 
	cdm.visit_detail vd
JOIN 
	cdm.observation_period op 
ON 
	vd.person_id = op.person_id
AND	
	vd.visit_detail_start_date >= op.observation_period_start_date  
AND 
	vd.visit_detail_start_date <= op.observation_period_end_date
GROUP BY 
	vd.person_id
),
overallStats (avg_value, stdev_value, min_value, max_value, total) AS
(
SELECT 
	CAST(AVG(1.0 * count_value) AS NUMERIC) AS avg_value,
	CAST(STDDEV(count_value) AS NUMERIC) AS stdev_value,
	MIN(count_value) AS min_value,
	MAX(count_value) AS max_value,
	COUNT(*) AS total
FROM 
	rawData
),
statsView (count_value, total, rn) AS
(
SELECT 
	count_value,
	COUNT(*) AS total,
	ROW_NUMBER() OVER (ORDER BY count_value) AS rn
FROM 
	rawData
GROUP BY 
	count_value
),
priorStats (count_value, total, accumulated) AS
(
SELECT 
	s.count_value,
	s.total,
	SUM(p.total) AS accumulated
FROM 
	statsView s
JOIN 
	statsView p ON p.rn <= s.rn
GROUP BY 
	s.count_value,
	s.total,
	s.rn
)
 SELECT
1303 AS analysis_id,
	o.total AS count_value,
	o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(CASE WHEN p.accumulated >= .50 * o.total THEN count_value ELSE o.max_value END) AS median_value,
	MIN(CASE WHEN p.accumulated >= .10 * o.total THEN count_value ELSE o.max_value END) AS p10_value,
	MIN(CASE WHEN p.accumulated >= .25 * o.total THEN count_value ELSE o.max_value END) AS p25_value,
	MIN(CASE WHEN p.accumulated >= .75 * o.total THEN count_value ELSE o.max_value END) AS p75_value,
	MIN(CASE WHEN p.accumulated >= .90 * o.total THEN count_value ELSE o.max_value END) AS p90_value
FROM
priorStats p
CROSS JOIN 
	overallStats o
GROUP BY 
	o.total,
	o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value
;
ANALYZE tempResults_1303
;
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TABLE scratch.tmpach_dist_1303
 AS
SELECT
analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value,
	min_value,
	max_value,
	avg_value,
	stdev_value,
	median_value,
	p10_value,
	p25_value,
	p75_value,
	p90_value
FROM
tempResults_1303
;
TRUNCATE TABLE tempResults_1303;
DROP TABLE tempResults_1303;


-- ---- analyses/1304.sql ----
-- 1304	Number of persons with at least one visit detail, by visit_detail_concept_id by calendar year by gender by age decile
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1304
AS
WITH rawData  AS (
SELECT 
	vd.visit_detail_concept_id AS stratum_1,
	EXTRACT(YEAR FROM vd.visit_detail_start_date) AS stratum_2,
	p.gender_concept_id AS stratum_3,
	FLOOR((EXTRACT(YEAR FROM vd.visit_detail_start_date) - p.year_of_birth) / 10) AS stratum_4,
	COUNT(DISTINCT p.person_id) AS count_value
FROM 
	cdm.person p
JOIN 
	cdm.visit_detail vd 
ON 
	p.person_id = vd.person_id 
JOIN
	cdm.observation_period op 
ON 
	vd.person_id = op.person_id
AND	
	vd.visit_detail_start_date >= op.observation_period_start_date  
AND 
	vd.visit_detail_start_date <= op.observation_period_end_date
GROUP BY 
	vd.visit_detail_concept_id,
    EXTRACT(YEAR FROM vd.visit_detail_start_date),
    p.gender_concept_id,
    FLOOR((EXTRACT(YEAR FROM vd.visit_detail_start_date) - p.year_of_birth)/10)
)
 SELECT
1304 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(stratum_2 AS VARCHAR(255)) AS stratum_2,
	CAST(stratum_3 AS VARCHAR(255)) AS stratum_3,
	CAST(stratum_4 AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/1306.sql ----
-- 1306	Distribution of age by visit_detail_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TEMP TABLE tempResults_1306
AS
WITH rawData (stratum1_id, stratum2_id, count_value)  AS (
SELECT 
	vd.visit_detail_concept_id AS stratum1_id,
	p.gender_concept_id AS stratum2_id,
	vd.visit_detail_start_year - p.year_of_birth AS count_value
FROM 
	cdm.person p
JOIN (
	SELECT 
		vd.person_id,
		vd.visit_detail_concept_id,
		MIN(EXTRACT(YEAR FROM vd.visit_detail_start_date)) AS visit_detail_start_year
	FROM 
		cdm.visit_detail vd
	JOIN 
		cdm.observation_period op 
	ON 
		vd.person_id = op.person_id
	AND	
		vd.visit_detail_start_date >= op.observation_period_start_date  
	AND 
		vd.visit_detail_start_date <= op.observation_period_end_date
	GROUP BY 
		vd.person_id,
		vd.visit_detail_concept_id
	) vd 
ON 
	p.person_id = vd.person_id
),
overallStats (stratum1_id, stratum2_id, avg_value, stdev_value, min_value, max_value, total) AS
(
SELECT 
	stratum1_id,
	stratum2_id,
	CAST(AVG(1.0 * count_value) AS NUMERIC) AS avg_value,
	CAST(STDDEV(count_value) AS NUMERIC) AS stdev_value,
	MIN(count_value) AS min_value,
	MAX(count_value) AS max_value,
	COUNT(*) AS total
FROM 
	rawData
GROUP BY 
	stratum1_id,
	stratum2_id
),
statsView (stratum1_id, stratum2_id, count_value, total, rn) AS
(
SELECT 
	stratum1_id,
	stratum2_id,
	count_value,
	COUNT(*) AS total,
	ROW_NUMBER() OVER (PARTITION BY stratum1_id,stratum2_id ORDER BY count_value) AS rn
FROM 
	rawData
GROUP BY 
	stratum1_id,
	stratum2_id,
	count_value
),
priorStats (stratum1_id, stratum2_id, count_value, total, accumulated) AS
(
SELECT 
	s.stratum1_id,
	s.stratum2_id,
	s.count_value,
	s.total,
	SUM(p.total) AS accumulated
FROM 
	statsView s
JOIN 
	statsView p ON s.stratum1_id = p.stratum1_id 
				AND s.stratum2_id = p.stratum2_id 
				AND p.rn <= s.rn
GROUP BY 
	s.stratum1_id,
	s.stratum2_id,
	s.count_value,
	s.total,
	s.rn
)
 SELECT
1306 AS analysis_id,
	CAST(o.stratum1_id AS VARCHAR(255)) AS stratum1_id,
	CAST(o.stratum2_id AS VARCHAR(255)) AS stratum2_id,
	o.total as count_value,
	o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(CASE WHEN p.accumulated >= .50 * o.total THEN count_value ELSE o.max_value END) AS median_value,
	MIN(CASE WHEN p.accumulated >= .10 * o.total THEN count_value ELSE o.max_value END) AS p10_value,
	MIN(CASE WHEN p.accumulated >= .25 * o.total THEN count_value ELSE o.max_value END) AS p25_value,
	MIN(CASE WHEN p.accumulated >= .75 * o.total THEN count_value ELSE o.max_value END) AS p75_value,
	MIN(CASE WHEN p.accumulated >= .90 * o.total THEN count_value ELSE o.max_value END) AS p90_value
FROM
priorStats p
JOIN 
	overallStats o ON p.stratum1_id = o.stratum1_id AND p.stratum2_id = o.stratum2_id 
GROUP BY 
	o.stratum1_id, 
	o.stratum2_id, 
	o.total, 
	o.min_value, 
	o.max_value, 
	o.avg_value, 
	o.stdev_value
;
ANALYZE tempResults_1306
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1306
 AS
SELECT
analysis_id,
	stratum1_id AS stratum_1,
	stratum2_id AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value,
	min_value,
	max_value,
	avg_value,
	stdev_value,
	median_value,
	p10_value,
	p25_value,
	p75_value,
	p90_value
FROM
tempResults_1306
;
TRUNCATE TABLE tempResults_1306;
DROP TABLE tempResults_1306;


-- ---- analyses/1307.sql ----
-- 1307	Number of visit detail records with invalid person_id
CREATE TABLE scratch.tmpach_1307
 AS
SELECT
1307 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(vd.person_id) AS count_value
FROM
cdm.visit_detail vd
LEFT JOIN 
	cdm.person p 
ON 
	p.person_id = vd.person_id
WHERE 
	p.person_id IS NULL;


-- ---- analyses/1309.sql ----
-- 1309	Number of visit detail records with invalid care_site_id
CREATE TABLE scratch.tmpach_1309
 AS
SELECT
1309 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(vd.person_id) AS count_value
FROM
cdm.visit_detail vd
LEFT JOIN 
	cdm.care_site cs 
ON 
	vd.care_site_id = cs.care_site_id
WHERE 
	vd.care_site_id IS NOT NULL 
AND 
	cs.care_site_id IS NULL;


-- ---- analyses/1310.sql ----
-- 1310	Number of visit_detail records outside a valid observation period
CREATE TABLE scratch.tmpach_1310
 AS
SELECT
1310 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.visit_detail vd
LEFT JOIN 
	cdm.observation_period op
ON 
	op.person_id = vd.person_id
AND 
	vd.visit_detail_start_date >= op.observation_period_start_date
AND 
	vd.visit_detail_start_date <= op.observation_period_end_date
WHERE 
	op.person_id IS NULL
;


-- ---- analyses/1311.sql ----
-- 1311	Number of visit detail records with end date < start date
CREATE TABLE scratch.tmpach_1311
 AS
SELECT
1311 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(person_id) AS count_value
FROM
cdm.visit_detail
WHERE 
	visit_detail_end_date < visit_detail_start_date;


-- ---- analyses/1312.sql ----
-- 1312	Number of persons with at least one visit detail by calendar year by gender by age decile
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1312
AS
WITH rawData  AS (
SELECT 
	EXTRACT(YEAR FROM vd.visit_detail_start_date) AS stratum_1,
	p.gender_concept_id AS stratum_2,
	FLOOR((EXTRACT(YEAR FROM vd.visit_detail_start_date) - p.year_of_birth) / 10) AS stratum_3,
	COUNT(DISTINCT vd.person_id) AS count_value
FROM 
	cdm.person p
JOIN 
	cdm.visit_detail vd 
ON 
	vd.person_id = p.person_id
JOIN 
	cdm.observation_period op 
ON 
	vd.person_id = op.person_id
AND	
	vd.visit_detail_start_date >= op.observation_period_start_date  
AND 
	vd.visit_detail_start_date <= op.observation_period_end_date
GROUP BY 
	EXTRACT(YEAR FROM vd.visit_detail_start_date),
	p.gender_concept_id,
	FLOOR((EXTRACT(YEAR FROM vd.visit_detail_start_date) - p.year_of_birth) / 10)
)
 SELECT
1312 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(stratum_2 AS varchar(255)) AS stratum_2,
	CAST(stratum_3 AS varchar(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/1313.sql ----
-- 1313	Distribution of length of stay by visit_detail_concept_id
-- restrict to visits inside observation period
--HINT DISTRIBUTE_ON_KEY(stratum_id) 
CREATE TEMP TABLE tempResults_1313
AS
WITH rawData(stratum_id, count_value)  AS (
SELECT 
	vd.visit_detail_concept_id AS stratum_id,
	(CAST(vd.visit_detail_END_date AS DATE) - CAST(vd.visit_detail_start_date AS DATE)) AS count_value
FROM 
	cdm.visit_detail vd
JOIN 
	cdm.observation_period op 
ON 
	vd.person_id = op.person_id
AND	
	vd.visit_detail_start_date >= op.observation_period_start_date  
AND 
	vd.visit_detail_start_date <= op.observation_period_end_date
),
overallStats (stratum_id, avg_value, stdev_value, min_value, max_value, total) AS
(
SELECT 
	stratum_id,
	CAST(AVG(1.0 * count_value) AS NUMERIC) AS avg_value,
	CAST(STDDEV(count_value) AS NUMERIC) AS stdev_value,
	MIN(count_value) AS min_value,
	MAX(count_value) AS max_value,
	COUNT(*) AS total
FROM 
	rawData
GROUP BY 
	stratum_id
),
statsView (stratum_id, count_value, total, rn) AS
(
SELECT 
	stratum_id,
	count_value,
	COUNT(*) AS total,
	ROW_NUMBER() OVER (ORDER BY count_value) AS rn
FROM 
	rawData
GROUP BY 
	stratum_id,
	count_value
),
priorStats (stratum_id, count_value, total, accumulated) AS
(
SELECT 
	s.stratum_id,
	s.count_value,
	s.total,
	SUM(p.total) AS accumulated
FROM 
	statsView s
JOIN 
	statsView p 
ON 
	s.stratum_id = p.stratum_id
AND 
	p.rn <= s.rn
GROUP BY 
	s.stratum_id,
	s.count_value,
	s.total,
	s.rn
)
 SELECT
1313 AS analysis_id,
	CAST(o.stratum_id AS VARCHAR(255)) AS stratum_id,
	o.total as count_value,
	o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(CASE WHEN p.accumulated >= .50 * o.total THEN count_value ELSE o.max_value END) AS median_value,
	MIN(CASE WHEN p.accumulated >= .10 * o.total THEN count_value ELSE o.max_value END) AS p10_value,
	MIN(CASE WHEN p.accumulated >= .25 * o.total THEN count_value ELSE o.max_value END) AS p25_value,
	MIN(CASE WHEN p.accumulated >= .75 * o.total THEN count_value ELSE o.max_value END) AS p75_value,
	MIN(CASE WHEN p.accumulated >= .90 * o.total THEN count_value ELSE o.max_value END) AS p90_value
FROM
priorStats p
JOIN 
	overallStats o ON p.stratum_id = o.stratum_id
GROUP BY 
	o.stratum_id, 
	o.total, 
	o.min_value, 
	o.max_value, 
	o.avg_value, 
	o.stdev_value
;
ANALYZE tempResults_1313
;
--HINT DISTRIBUTE_ON_KEY(stratum_1) 
CREATE TABLE scratch.tmpach_dist_1313
 AS
SELECT
analysis_id,
	stratum_id AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value,
	min_value,
	max_value,
	avg_value,
	stdev_value,
	median_value,
	p10_value,
	p25_value,
	p75_value,
	p90_value
FROM
tempResults_1313;
TRUNCATE TABLE tempResults_1313;
DROP TABLE tempResults_1313;


-- ---- analyses/1320.sql ----
-- 1320	Number of visit detail records by visit detail start month
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1320
AS
WITH rawData  AS (
SELECT 
	EXTRACT(YEAR FROM vd.visit_detail_start_date) * 100 + EXTRACT(MONTH FROM vd.visit_detail_start_date) AS stratum_1,
	COUNT(vd.person_id) AS count_value
FROM 
	cdm.visit_detail vd
JOIN 
	cdm.observation_period op 
ON 
	vd.person_id = op.person_id
AND	
	vd.visit_detail_start_date >= op.observation_period_start_date  
AND 
	vd.visit_detail_start_date <= op.observation_period_end_date
GROUP BY 
	EXTRACT(YEAR FROM vd.visit_detail_start_date) * 100 + EXTRACT(MONTH FROM vd.visit_detail_start_date)
)
 SELECT
1320 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/1321.sql ----
-- 1321	Number of persons by visit start year 
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1321
AS
WITH rawData  AS (
SELECT 
	EXTRACT(YEAR FROM vd.visit_detail_start_date) AS stratum_1,
	COUNT(DISTINCT vd.person_id) AS count_value
FROM 
	cdm.visit_detail vd
JOIN 
	cdm.observation_period op 
ON 
	vd.person_id = op.person_id
AND	
	vd.visit_detail_start_date >= op.observation_period_start_date  
AND 
	vd.visit_detail_start_date <= op.observation_period_end_date
GROUP BY 
	EXTRACT(YEAR FROM vd.visit_detail_start_date)
)
 SELECT
1321 AS analysis_id,
  CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
  CAST(NULL AS VARCHAR(255)) AS stratum_2,
  CAST(NULL AS VARCHAR(255)) AS stratum_3,
  CAST(NULL AS VARCHAR(255)) AS stratum_4,
  CAST(NULL AS VARCHAR(255)) AS stratum_5,
  count_value
FROM
rawData;


-- ---- analyses/1325.sql ----
-- 1325	Number of visit_detail records, by visit_detail_source_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1325
 AS
SELECT
1325 AS analysis_id,
	CAST(vd.visit_detail_source_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.visit_detail vd
JOIN 
	cdm.observation_period op 
ON 
	vd.person_id = op.person_id
AND	
	vd.visit_detail_start_date >= op.observation_period_start_date  
AND 
	vd.visit_detail_start_date <= op.observation_period_end_date
GROUP BY 
	visit_detail_source_concept_id;


-- ---- analyses/1326.sql ----
-- 1326	Number of records by domain by visit detail concept id
CREATE TABLE scratch.tmpach_1326
 AS
SELECT
1326 AS analysis_id,
	CAST(v.visit_detail_concept_id AS VARCHAR(255)) AS stratum_1,
	v.cdm_table AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	v.record_count AS count_value
FROM
(
	SELECT 'drug_exposure' cdm_table,
		COALESCE(vd.visit_detail_concept_id, 0) visit_detail_concept_id,
		COUNT(*) record_count
	FROM 
		cdm.drug_exposure de
	LEFT JOIN 
		cdm.visit_detail vd 
	ON 
		de.visit_occurrence_id = vd.visit_occurrence_id
	GROUP BY 
		vd.visit_detail_concept_id
	UNION
	SELECT 
		'condition_occurrence' cdm_table,
		COALESCE(vd.visit_detail_concept_id, 0) visit_detail_concept_id,
		COUNT(*) record_count
	FROM 
		cdm.condition_occurrence co
	LEFT JOIN 
		cdm.visit_detail vd 
	ON 
		co.visit_occurrence_id = vd.visit_occurrence_id
	GROUP BY 
		vd.visit_detail_concept_id
	UNION
	SELECT 
		'device_exposure' cdm_table,
		COALESCE(visit_detail_concept_id, 0) visit_detail_concept_id,
		COUNT(*) record_count
	FROM 
		cdm.device_exposure de
	LEFT JOIN 
		cdm.visit_detail vd 
	ON 
		de.visit_occurrence_id = vd.visit_occurrence_id
	GROUP BY 
		vd.visit_detail_concept_id
	UNION
	SELECT 
		'procedure_occurrence' cdm_table,
		COALESCE(vd.visit_detail_concept_id, 0) visit_detail_concept_id,
		COUNT(*) record_count
	FROM 
		cdm.procedure_occurrence po
	LEFT JOIN 
		cdm.visit_detail vd 
	ON 
		po.visit_occurrence_id = vd.visit_occurrence_id
	GROUP BY 
		vd.visit_detail_concept_id
	UNION
	SELECT 
		'measurement' cdm_table,
		COALESCE(vd.visit_detail_concept_id, 0) visit_detail_concept_id,
		COUNT(*) record_count
	FROM 
		cdm.measurement m
	LEFT JOIN 
		cdm.visit_detail vd 
	ON 
		m.visit_occurrence_id = vd.visit_occurrence_id
	GROUP BY 
		vd.visit_detail_concept_id
	UNION
	SELECT 
		'observation' cdm_table,
		COALESCE(vd.visit_detail_concept_id, 0) visit_detail_concept_id,
		COUNT(*) record_count
	FROM 
		cdm.observation o
	LEFT JOIN 
		cdm.visit_detail vd 
	ON 
		o.visit_occurrence_id = vd.visit_occurrence_id
	GROUP BY 
		vd.visit_detail_concept_id
	) v;


-- ---- analyses/1330.sql ----
-- 1330	Number of visit_detail records inside a valid observation period
CREATE TABLE scratch.tmpach_1330
 AS
SELECT
1330 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.visit_detail vd
JOIN 
	cdm.observation_period op
ON 
	op.person_id = vd.person_id
AND 
	vd.visit_detail_start_date >= op.observation_period_start_date
AND 
	vd.visit_detail_start_date <= op.observation_period_end_date
;


-- ---- analyses/1331.sql ----
-- 1331	Proportion of people with at least one visit_detail record outside a valid observation period
--
-- stratum_1:   Proportion
-- stratum_2:   Number of people with a record outside a valid observation period (numerator)
-- stratum_3:   Number of people in visit_detail (denominator)
-- count_value: Flag (0 or 1) indicating whether any such records exist
--
CREATE TABLE scratch.tmpach_1331
AS
WITH op_outside  AS (
SELECT 
	COUNT(DISTINCT vd.person_id) AS person_count
FROM 
	cdm.visit_detail vd
LEFT JOIN 
	cdm.observation_period op 
ON 
	vd.person_id = op.person_id
AND 
	vd.visit_detail_start_date >= op.observation_period_start_date
AND 
	vd.visit_detail_start_date <= op.observation_period_end_date
WHERE
	op.person_id IS NULL
), vd_total AS (
SELECT
	COUNT(DISTINCT person_id) person_count
FROM
	cdm.visit_detail
)
 SELECT
1331 AS analysis_id,
	CASE WHEN vdt.person_count != 0 THEN 
		CAST(CAST(1.0*op.person_count/vdt.person_count AS NUMERIC) AS VARCHAR(255)) 
	ELSE 
		CAST(NULL AS VARCHAR(255))
	END AS stratum_1, 
	CAST(op.person_count AS VARCHAR(255)) AS stratum_2,
	CAST(vdt.person_count AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SIGN(op.person_count) AS count_value
FROM
op_outside op
CROSS JOIN 
	vd_total vdt
;


-- ---- analyses/1332.sql ----
-- 1332	Proportion of visit_detail records outside a valid observation period
--
-- stratum_1:   Proportion
-- stratum_2:   Number of visit_detail records outside a valid observation period (numerator)
-- stratum_3:   Number of visit_detail records (denominator)
-- count_value: Flag (0 or 1) indicating whether any such records exist
--
CREATE TABLE scratch.tmpach_1332
AS
WITH op_outside  AS (
SELECT 
	COUNT(*) AS record_count
FROM 
	cdm.visit_detail vd
LEFT JOIN 
	cdm.observation_period op 
ON 
	vd.person_id = op.person_id
AND 
	vd.visit_detail_start_date >= op.observation_period_start_date
AND 
	vd.visit_detail_start_date <= op.observation_period_end_date
WHERE
	op.person_id IS NULL
), vd_total AS (
SELECT
	COUNT(*) record_count
FROM
	cdm.visit_detail
)
 SELECT
1332 AS analysis_id,
	CASE WHEN vdt.record_count != 0 THEN 
		CAST(CAST(1.0*op.record_count/vdt.record_count AS NUMERIC) AS VARCHAR(255)) 
	ELSE 
		CAST(NULL AS VARCHAR(255)) 
	END AS stratum_1, 
	CAST(op.record_count AS VARCHAR(255)) AS stratum_2,
	CAST(vdt.record_count AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SIGN(op.record_count) AS count_value
FROM
op_outside op
CROSS JOIN 
	vd_total vdt
;


-- ---- analyses/1406.sql ----
-- 1406	Length of payer plan (days) of first payer plan period by gender
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TEMP TABLE tempResults_1406
AS
WITH rawData(stratum1_id, count_value)  AS (
  select p1.gender_concept_id as stratum1_id,
    (CAST(ppp1.payer_plan_period_end_date AS DATE) - CAST(ppp1.payer_plan_period_start_date AS DATE)) as count_value
  from cdm.person p1
	inner join 
	(select person_id, 
		payer_plan_period_START_DATE, 
		payer_plan_period_END_DATE, 
		ROW_NUMBER() over (PARTITION by person_id order by payer_plan_period_start_date asc) as rn1
		 from cdm.payer_plan_period
	) ppp1
	on p1.PERSON_ID = ppp1.PERSON_ID
	where ppp1.rn1 = 1
),
overallStats (stratum1_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum1_id, 
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
  group by stratum1_id
),
statsView (stratum1_id, count_value, total, rn) as
(
  select stratum1_id, 
  	count_value, 
  	COUNT(*) as total, 
		row_number() over (partition by stratum1_id order by count_value) as rn
  FROM rawData
  group by stratum1_id, count_value
),
priorStats (stratum1_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on s.stratum1_id = p.stratum1_id and p.rn <= s.rn
  group by s.stratum1_id, s.count_value, s.total, s.rn
)
 SELECT
1406 as analysis_id,
  CAST(p.stratum1_id AS VARCHAR(255)) as stratum_1,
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
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id
GROUP BY p.stratum1_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1406
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1406
 AS
SELECT
analysis_id, stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1406
;
truncate table tempResults_1406;
drop table tempResults_1406;


-- ---- analyses/1407.sql ----
-- 1407	Length of payer plan (days) of first payer plan period by age decile
--HINT DISTRIBUTE_ON_KEY(stratum_id)
CREATE TEMP TABLE tempResults_1407
AS
WITH rawData(stratum_id, count_value)  AS (
  select floor((EXTRACT(YEAR FROM ppp1.payer_plan_period_START_DATE) - p1.YEAR_OF_BIRTH)/10) as stratum_id,
    (CAST(ppp1.payer_plan_period_end_date AS DATE) - CAST(ppp1.payer_plan_period_start_date AS DATE)) as count_value
  from cdm.person p1
	inner join 
	(select person_id, 
		payer_plan_period_START_DATE, 
		payer_plan_period_END_DATE, 
		ROW_NUMBER() over (PARTITION by person_id order by payer_plan_period_start_date asc) as rn1
		 from cdm.payer_plan_period
	) ppp1
	on p1.PERSON_ID = ppp1.PERSON_ID
	where ppp1.rn1 = 1
),
overallStats (stratum_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum_id,
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  FROM rawData
  group by stratum_id
),
statsView (stratum_id, count_value, total, rn) as
(
  select stratum_id, count_value, COUNT(*) as total, row_number() over (order by count_value) as rn
  FROM rawData
  group by stratum_id, count_value
),
priorStats (stratum_id, count_value, total, accumulated) as
(
  select s.stratum_id, s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on s.stratum_id = p.stratum_id and p.rn <= s.rn
  group by s.stratum_id, s.count_value, s.total, s.rn
)
 SELECT
1407 as analysis_id,
  CAST(o.stratum_id AS VARCHAR(255)) AS stratum_id,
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
FROM
priorStats p
join overallStats o on p.stratum_id = o.stratum_id
GROUP BY o.stratum_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1407
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1407
 AS
SELECT
analysis_id, stratum_id as stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1407
;
truncate table tempResults_1407;
drop table tempResults_1407;


-- ---- analyses/1408.sql ----
-- 1408	Number of persons by length of payer plan period, in 30d increments
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1408
 AS
SELECT
1408 as analysis_id,  
	CAST(floor((CAST(ppp1.payer_plan_period_end_date AS DATE) - CAST(ppp1.payer_plan_period_start_date AS DATE))/30) AS VARCHAR(255)) as stratum_1,
	cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(distinct p1.person_id) as count_value
FROM
cdm.person p1
	inner join 
	(select person_id, 
		payer_plan_period_START_DATE, 
		payer_plan_period_END_DATE, 
		ROW_NUMBER() over (PARTITION by person_id order by payer_plan_period_start_date asc) as rn1
		 from cdm.payer_plan_period
	) ppp1
	on p1.PERSON_ID = ppp1.PERSON_ID
	where ppp1.rn1 = 1
group by CAST(floor((CAST(ppp1.payer_plan_period_end_date AS DATE) - CAST(ppp1.payer_plan_period_start_date AS DATE))/30) AS VARCHAR(255))
;


-- ---- analyses/1409.sql ----
-- 1409	Number of persons with continuous payer plan in each year
-- Note: using temp table instead of nested query because this gives vastly improved
CREATE TEMP TABLE temp_dates_1409
AS
SELECT
distinct 
  EXTRACT(YEAR FROM payer_plan_period_start_date) as obs_year 
FROM
cdm.payer_plan_period
;
ANALYZE temp_dates_1409
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1409
 AS
SELECT
1409 as analysis_id,  
	CAST(t1.obs_year AS VARCHAR(255)) as stratum_1, 
	cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(distinct p1.PERSON_ID) as count_value
FROM
cdm.person p1
	inner join 
    cdm.payer_plan_period ppp1
	on p1.person_id = ppp1.person_id
	,
	temp_dates_1409 t1 
where EXTRACT(YEAR FROM ppp1.payer_plan_period_START_DATE) <= t1.obs_year
	and EXTRACT(YEAR FROM ppp1.payer_plan_period_END_DATE) >= t1.obs_year
group by t1.obs_year
;
truncate table temp_dates_1409;
drop table temp_dates_1409;


-- ---- analyses/1410.sql ----
-- 1410	Number of persons with continuous payer plan in each month
-- Note: using temp table instead of nested query because this gives vastly improved performance in Oracle
--HINT DISTRIBUTE_ON_KEY(obs_month)
CREATE TEMP TABLE temp_dates_1410
AS
SELECT
DISTINCT 
  EXTRACT(YEAR FROM payer_plan_period_start_date)*100 + EXTRACT(MONTH FROM payer_plan_period_start_date) AS obs_month,
  TO_DATE(TO_CHAR(EXTRACT(YEAR FROM payer_plan_period_start_date),'0000')||'-'||TO_CHAR(EXTRACT(MONTH FROM payer_plan_period_start_date),'00')||'-'||TO_CHAR(1,'00'), 'YYYY-MM-DD') as obs_month_start,
  (DATE_TRUNC('MONTH', payer_plan_period_start_date) + INTERVAL '1 MONTH - 1 day')::DATE as obs_month_end
FROM
cdm.payer_plan_period
;
ANALYZE temp_dates_1410
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1410
 AS
SELECT
1410 as analysis_id, 
	CAST(obs_month AS VARCHAR(255)) as stratum_1,
	cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(distinct p1.PERSON_ID) as count_value
FROM
cdm.person p1
	inner join 
  cdm.payer_plan_period ppp1
	on p1.person_id = ppp1.person_id
	,
	temp_dates_1410
where ppp1.payer_plan_period_START_DATE <= obs_month_start
	and ppp1.payer_plan_period_END_DATE >= obs_month_end
group by obs_month
;
TRUNCATE TABLE temp_dates_1410;
DROP TABLE temp_dates_1410;


-- ---- analyses/1411.sql ----
-- 1411	Number of persons by payer plan period start month
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1411
 AS
SELECT
1411 as analysis_id, 
	TO_DATE(TO_CHAR(EXTRACT(YEAR FROM payer_plan_period_start_date),'0000')||'-'||TO_CHAR(EXTRACT(MONTH FROM payer_plan_period_start_date),'00')||'-'||TO_CHAR(1,'00'), 'YYYY-MM-DD') as stratum_1,
	cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(distinct p1.PERSON_ID) as count_value
FROM
cdm.person p1
	inner join cdm.payer_plan_period ppp1
	on p1.person_id = ppp1.person_id
group by TO_DATE(TO_CHAR(EXTRACT(YEAR FROM payer_plan_period_start_date),'0000')||'-'||TO_CHAR(EXTRACT(MONTH FROM payer_plan_period_start_date),'00')||'-'||TO_CHAR(1,'00'), 'YYYY-MM-DD')
;


-- ---- analyses/1412.sql ----
-- 1412	Number of persons by payer plan period end month
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1412
 AS
SELECT
1412 as analysis_id,  
	TO_DATE(TO_CHAR(EXTRACT(YEAR FROM payer_plan_period_start_date),'0000')||'-'||TO_CHAR(EXTRACT(MONTH FROM payer_plan_period_start_date),'00')||'-'||TO_CHAR(1,'00'), 'YYYY-MM-DD') as stratum_1,
	cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(distinct p1.PERSON_ID) as count_value
FROM
cdm.person p1
	inner join cdm.payer_plan_period ppp1
	on p1.person_id = ppp1.person_id
group by TO_DATE(TO_CHAR(EXTRACT(YEAR FROM payer_plan_period_start_date),'0000')||'-'||TO_CHAR(EXTRACT(MONTH FROM payer_plan_period_start_date),'00')||'-'||TO_CHAR(1,'00'), 'YYYY-MM-DD')
;


-- ---- analyses/1413.sql ----
-- 1413	Number of persons by number of payer plan periods
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1413
 AS
SELECT
1413 as analysis_id,  
	CAST(ppp1.num_periods AS VARCHAR(255)) as stratum_1,
	cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(distinct p1.PERSON_ID) as count_value
FROM
cdm.person p1
	inner join (select person_id, COUNT(payer_plan_period_start_date) as num_periods from cdm.payer_plan_period group by PERSON_ID) ppp1
	on p1.person_id = ppp1.person_id
group by ppp1.num_periods
;


-- ---- analyses/1414.sql ----
-- 1414	Number of persons with payer plan period before year-of-birth
CREATE TABLE scratch.tmpach_1414
 AS
SELECT
1414 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(distinct p1.PERSON_ID) as count_value
FROM
cdm.person p1
	inner join (select person_id, MIN(EXTRACT(YEAR FROM payer_plan_period_start_date)) as first_obs_year from cdm.payer_plan_period group by PERSON_ID) ppp1
	on p1.person_id = ppp1.person_id
where p1.year_of_birth > ppp1.first_obs_year
;


-- ---- analyses/1415.sql ----
-- 1415	Number of persons with payer plan period end < start
CREATE TABLE scratch.tmpach_1415
 AS
SELECT
1415 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(ppp1.PERSON_ID) as count_value
FROM
cdm.payer_plan_period ppp1
where ppp1.payer_plan_period_end_date < ppp1.payer_plan_period_start_date
;


-- ---- analyses/1425.sql ----
-- 1425	Number of payer_plan_period records, by payer_source_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1425 
   AS
SELECT
1425 as analysis_id,
       cast(payer_source_concept_id AS varchar(255)) AS stratum_1,
       cast(null AS varchar(255)) AS stratum_2,
       cast(null as varchar(255)) as stratum_3,
       cast(null as varchar(255)) as stratum_4,
       cast(null as varchar(255)) as stratum_5,
       COUNT(*) AS count_value
FROM
cdm.payer_plan_period
 group by payer_source_concept_id;


-- ---- analyses/1502.sql ----
-- 1502	Distribution of paid_patient_copay by drug_concept_id
CREATE TEMP TABLE tempResults_1502
AS
WITH rawData(stratum1_id, count_value)   AS (SELECT de.drug_concept_id    as stratum1_id,
        c.paid_patient_copay  as count_value
  from cdm.cost c
  join cdm.drug_exposure de
    on c.cost_event_id = de.drug_exposure_id
 where c.cost_domain_id =  CAST('Drug' as TEXT) and c.paid_patient_copay is not null
),
overallStats (stratum1_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum1_id, 
    avg(1.0 * count_value) as avg_value,
    STDDEV(count_value) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
  group by stratum1_id
),
stats (stratum1_id, count_value, total, rn) as
(
  select stratum1_id, 
		count_value, 
  	    COUNT(*) as total, 
		row_number() over (partition by stratum1_id order by count_value) as rn
  from rawData
  group by stratum1_id, count_value
),
priorStats (stratum1_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.count_value, s.total, sum(p.total) as accumulated
  from stats s
  join stats p on s.stratum1_id = p.stratum1_id and p.rn <= s.rn
  group by s.stratum1_id, s.count_value, s.total, s.rn
)
 SELECT
1502          as analysis_id,
	p.stratum1_id as stratum_1,
    o.total       as count_value,
    o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value else o.max_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value else o.max_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value else o.max_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value else o.max_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value else o.max_value end) as p90_value
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id
group by p.stratum1_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1502
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1502
 AS
SELECT
analysis_id, stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, 
cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1502
;
truncate table tempResults_1502;
drop table tempResults_1502;


-- ---- analyses/1503.sql ----
-- 1503	Distribution of paid_patient_coinsurance by drug_concept_id
CREATE TEMP TABLE tempResults_1503
AS
WITH rawData(stratum1_id, count_value)   AS (SELECT de.drug_concept_id          as stratum1_id,
        c.paid_patient_coinsurance  as count_value
  from cdm.cost c
  join cdm.drug_exposure de
    on c.cost_event_id = de.drug_exposure_id
 where c.cost_domain_id =  CAST('Drug' as TEXT) and c.paid_patient_coinsurance is not null
),
overallStats (stratum1_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum1_id, 
    avg(1.0 * count_value) as avg_value,
    STDDEV(count_value) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
  group by stratum1_id
),
stats (stratum1_id, count_value, total, rn) as
(
  select stratum1_id, 
		count_value, 
  	    COUNT(*) as total, 
		row_number() over (partition by stratum1_id order by count_value) as rn
  from rawData
  group by stratum1_id, count_value
),
priorStats (stratum1_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.count_value, s.total, sum(p.total) as accumulated
  from stats s
  join stats p on s.stratum1_id = p.stratum1_id and p.rn <= s.rn
  group by s.stratum1_id, s.count_value, s.total, s.rn
)
 SELECT
1503          as analysis_id,
	p.stratum1_id as stratum_1,
    o.total       as count_value,
    o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value else o.max_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value else o.max_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value else o.max_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value else o.max_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value else o.max_value end) as p90_value
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id
group by p.stratum1_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1503
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1503
 AS
SELECT
analysis_id, stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, 
cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1503
;
truncate table tempResults_1503;
drop table tempResults_1503;


-- ---- analyses/1504.sql ----
-- 1504	Distribution of paid_patient_deductible by drug_concept_id
CREATE TEMP TABLE tempResults_1504
AS
WITH rawData(stratum1_id, count_value)   AS (SELECT de.drug_concept_id         as stratum1_id,
        c.paid_patient_deductible  as count_value
  from cdm.cost c
  join cdm.drug_exposure de
    on c.cost_event_id = de.drug_exposure_id
 where c.cost_domain_id =  CAST('Drug' as TEXT) and c.paid_patient_deductible is not null
),
overallStats (stratum1_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum1_id, 
    avg(1.0 * count_value) as avg_value,
    STDDEV(count_value) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
  group by stratum1_id
),
stats (stratum1_id, count_value, total, rn) as
(
  select stratum1_id, 
		count_value, 
  	    COUNT(*) as total, 
		row_number() over (partition by stratum1_id order by count_value) as rn
  from rawData
  group by stratum1_id, count_value
),
priorStats (stratum1_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.count_value, s.total, sum(p.total) as accumulated
  from stats s
  join stats p on s.stratum1_id = p.stratum1_id and p.rn <= s.rn
  group by s.stratum1_id, s.count_value, s.total, s.rn
)
 SELECT
1504          as analysis_id,
	p.stratum1_id as stratum_1,
    o.total       as count_value,
    o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value else o.max_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value else o.max_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value else o.max_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value else o.max_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value else o.max_value end) as p90_value
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id
group by p.stratum1_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1504
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1504
 AS
SELECT
analysis_id, stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, 
cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1504
;
truncate table tempResults_1504;
drop table tempResults_1504;


-- ---- analyses/1505.sql ----
-- 1505	Distribution of paid_by_payer by drug_concept_id
CREATE TEMP TABLE tempResults_1505
AS
WITH rawData(stratum1_id, count_value)   AS (SELECT de.drug_concept_id  as stratum1_id,
        c.paid_by_payer     as count_value
  from cdm.cost c
  join cdm.drug_exposure de
    on c.cost_event_id = de.drug_exposure_id
 where c.cost_domain_id =  CAST('Drug' as TEXT) and c.paid_by_payer is not null
),
overallStats (stratum1_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum1_id, 
    avg(1.0 * count_value) as avg_value,
    STDDEV(count_value) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
  group by stratum1_id
),
stats (stratum1_id, count_value, total, rn) as
(
  select stratum1_id, 
		count_value, 
  	    COUNT(*) as total, 
		row_number() over (partition by stratum1_id order by count_value) as rn
  from rawData
  group by stratum1_id, count_value
),
priorStats (stratum1_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.count_value, s.total, sum(p.total) as accumulated
  from stats s
  join stats p on s.stratum1_id = p.stratum1_id and p.rn <= s.rn
  group by s.stratum1_id, s.count_value, s.total, s.rn
)
 SELECT
1505          as analysis_id,
	p.stratum1_id as stratum_1,
    o.total       as count_value,
    o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value else o.max_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value else o.max_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value else o.max_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value else o.max_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value else o.max_value end) as p90_value
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id
group by p.stratum1_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1505
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1505
 AS
SELECT
analysis_id, stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, 
cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1505
;
truncate table tempResults_1505;
drop table tempResults_1505;


-- ---- analyses/1506.sql ----
-- 1506	Distribution of paid_by_primary by drug_concept_id
CREATE TEMP TABLE tempResults_1506
AS
WITH rawData(stratum1_id, count_value)   AS (SELECT de.drug_concept_id  as stratum1_id,
        c.paid_by_primary   as count_value
  from cdm.cost c
  join cdm.drug_exposure de
    on c.cost_event_id = de.drug_exposure_id
 where c.cost_domain_id =  CAST('Drug' as TEXT) and c.paid_by_primary is not null
),
overallStats (stratum1_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum1_id, 
    avg(1.0 * count_value) as avg_value,
    STDDEV(count_value) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
  group by stratum1_id
),
stats (stratum1_id, count_value, total, rn) as
(
  select stratum1_id, 
		count_value, 
  	    COUNT(*) as total, 
		row_number() over (partition by stratum1_id order by count_value) as rn
  from rawData
  group by stratum1_id, count_value
),
priorStats (stratum1_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.count_value, s.total, sum(p.total) as accumulated
  from stats s
  join stats p on s.stratum1_id = p.stratum1_id and p.rn <= s.rn
  group by s.stratum1_id, s.count_value, s.total, s.rn
)
 SELECT
1506          as analysis_id,
	p.stratum1_id as stratum_1,
    o.total       as count_value,
    o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value else o.max_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value else o.max_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value else o.max_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value else o.max_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value else o.max_value end) as p90_value
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id
group by p.stratum1_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1506
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1506
 AS
SELECT
analysis_id, stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, 
cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1506
;
truncate table tempResults_1506;
drop table tempResults_1506;


-- ---- analyses/1507.sql ----
-- 1507	Distribution of paid_by_patient by drug_concept_id
CREATE TEMP TABLE tempResults_1507
AS
WITH rawData(stratum1_id, count_value)   AS (SELECT de.drug_concept_id  as stratum1_id,
        c.paid_by_patient   as count_value
  from cdm.cost c
  join cdm.drug_exposure de
    on c.cost_event_id = de.drug_exposure_id
 where c.cost_domain_id =  CAST('Drug' as TEXT) and c.paid_by_patient is not null
),
overallStats (stratum1_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum1_id, 
    avg(1.0 * count_value) as avg_value,
    STDDEV(count_value) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
  group by stratum1_id
),
stats (stratum1_id, count_value, total, rn) as
(
  select stratum1_id, 
		count_value, 
  	    COUNT(*) as total, 
		row_number() over (partition by stratum1_id order by count_value) as rn
  from rawData
  group by stratum1_id, count_value
),
priorStats (stratum1_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.count_value, s.total, sum(p.total) as accumulated
  from stats s
  join stats p on s.stratum1_id = p.stratum1_id and p.rn <= s.rn
  group by s.stratum1_id, s.count_value, s.total, s.rn
)
 SELECT
1507          as analysis_id,
	p.stratum1_id as stratum_1,
    o.total       as count_value,
    o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value else o.max_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value else o.max_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value else o.max_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value else o.max_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value else o.max_value end) as p90_value
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id
group by p.stratum1_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1507
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1507
 AS
SELECT
analysis_id, stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, 
cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1507
;
truncate table tempResults_1507;
drop table tempResults_1507;


-- ---- analyses/1508.sql ----
-- 1508	Distribution of total_paid by drug_concept_id
CREATE TEMP TABLE tempResults_1508
AS
WITH rawData(stratum1_id, count_value)   AS (SELECT de.drug_concept_id  as stratum1_id,
        c.total_paid   as count_value
  from cdm.cost c
  join cdm.drug_exposure de
    on c.cost_event_id = de.drug_exposure_id
 where c.cost_domain_id =  CAST('Drug' as TEXT) and c.total_paid is not null
),
overallStats (stratum1_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum1_id, 
    avg(1.0 * count_value) as avg_value,
    STDDEV(count_value) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
  group by stratum1_id
),
stats (stratum1_id, count_value, total, rn) as
(
  select stratum1_id, 
		count_value, 
  	    COUNT(*) as total, 
		row_number() over (partition by stratum1_id order by count_value) as rn
  from rawData
  group by stratum1_id, count_value
),
priorStats (stratum1_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.count_value, s.total, sum(p.total) as accumulated
  from stats s
  join stats p on s.stratum1_id = p.stratum1_id and p.rn <= s.rn
  group by s.stratum1_id, s.count_value, s.total, s.rn
)
 SELECT
1508          as analysis_id,
	p.stratum1_id as stratum_1,
    o.total       as count_value,
    o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value else o.max_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value else o.max_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value else o.max_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value else o.max_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value else o.max_value end) as p90_value
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id
group by p.stratum1_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1508
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1508
 AS
SELECT
analysis_id, stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, 
cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1508
;
truncate table tempResults_1508;
drop table tempResults_1508;


-- ---- analyses/1509.sql ----
-- 1509	Distribution of paid_ingredient_cost by drug_concept_id
CREATE TEMP TABLE tempResults_1509
AS
WITH rawData(stratum1_id, count_value)   AS (SELECT de.drug_concept_id  as stratum1_id,
        c.paid_ingredient_cost   as count_value
  from cdm.cost c
  join cdm.drug_exposure de
    on c.cost_event_id = de.drug_exposure_id
 where c.cost_domain_id =  CAST('Drug' as TEXT) and c.paid_ingredient_cost is not null
),
overallStats (stratum1_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum1_id, 
    avg(1.0 * count_value) as avg_value,
    STDDEV(count_value) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
  group by stratum1_id
),
stats (stratum1_id, count_value, total, rn) as
(
  select stratum1_id, 
		count_value, 
  	    COUNT(*) as total, 
		row_number() over (partition by stratum1_id order by count_value) as rn
  from rawData
  group by stratum1_id, count_value
),
priorStats (stratum1_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.count_value, s.total, sum(p.total) as accumulated
  from stats s
  join stats p on s.stratum1_id = p.stratum1_id and p.rn <= s.rn
  group by s.stratum1_id, s.count_value, s.total, s.rn
)
 SELECT
1509          as analysis_id,
	p.stratum1_id as stratum_1,
    o.total       as count_value,
    o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value else o.max_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value else o.max_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value else o.max_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value else o.max_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value else o.max_value end) as p90_value
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id
group by p.stratum1_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1509
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1509
 AS
SELECT
analysis_id, stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, 
cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1509
;
truncate table tempResults_1509;
drop table tempResults_1509;


-- ---- analyses/1510.sql ----
-- 1510	Distribution of paid_dispensing_fee by drug_concept_id
CREATE TEMP TABLE tempResults_1510
AS
WITH rawData(stratum1_id, count_value)   AS (SELECT de.drug_concept_id      as stratum1_id,
        c.paid_dispensing_fee   as count_value
  from cdm.cost c
  join cdm.drug_exposure de
    on c.cost_event_id = de.drug_exposure_id
 where c.cost_domain_id =  CAST('Drug' as TEXT) and c.paid_dispensing_fee is not null
),
overallStats (stratum1_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum1_id, 
    avg(1.0 * count_value) as avg_value,
    STDDEV(count_value) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
  group by stratum1_id
),
stats (stratum1_id, count_value, total, rn) as
(
  select stratum1_id, 
		count_value, 
  	    COUNT(*) as total, 
		row_number() over (partition by stratum1_id order by count_value) as rn
  from rawData
  group by stratum1_id, count_value
),
priorStats (stratum1_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.count_value, s.total, sum(p.total) as accumulated
  from stats s
  join stats p on s.stratum1_id = p.stratum1_id and p.rn <= s.rn
  group by s.stratum1_id, s.count_value, s.total, s.rn
)
 SELECT
1510          as analysis_id,
	p.stratum1_id as stratum_1,
    o.total       as count_value,
    o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value else o.max_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value else o.max_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value else o.max_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value else o.max_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value else o.max_value end) as p90_value
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id
group by p.stratum1_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1510
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1510
 AS
SELECT
analysis_id, stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, 
cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1510
;
truncate table tempResults_1510;
drop table tempResults_1510;


-- ---- analyses/1511.sql ----
-- 1511	Distribution of total_cost by drug_concept_id
CREATE TEMP TABLE tempResults_1511
AS
WITH rawData(stratum1_id, count_value)   AS (SELECT de.drug_concept_id  as stratum1_id,
        c.total_cost        as count_value
  from cdm.cost c
  join cdm.drug_exposure de
    on c.cost_event_id = de.drug_exposure_id
 where c.cost_domain_id =  CAST('Drug' as TEXT) and c.total_cost is not null
),
overallStats (stratum1_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum1_id, 
    avg(1.0 * count_value) as avg_value,
    STDDEV(count_value) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
  group by stratum1_id
),
stats (stratum1_id, count_value, total, rn) as
(
  select stratum1_id, 
		count_value, 
  	    COUNT(*) as total, 
		row_number() over (partition by stratum1_id order by count_value) as rn
  from rawData
  group by stratum1_id, count_value
),
priorStats (stratum1_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.count_value, s.total, sum(p.total) as accumulated
  from stats s
  join stats p on s.stratum1_id = p.stratum1_id and p.rn <= s.rn
  group by s.stratum1_id, s.count_value, s.total, s.rn
)
 SELECT
1511          as analysis_id,
	p.stratum1_id as stratum_1,
    o.total       as count_value,
    o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value else o.max_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value else o.max_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value else o.max_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value else o.max_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value else o.max_value end) as p90_value
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id
group by p.stratum1_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1511
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1511
 AS
SELECT
analysis_id, stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, 
cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1511
;
truncate table tempResults_1511;
drop table tempResults_1511;


-- ---- analyses/1602.sql ----
-- 1602	Distribution of paid_patient_copay by procedure_concept_id
CREATE TEMP TABLE tempResults_1602
AS
WITH rawData(stratum1_id, count_value)   AS (SELECT po.procedure_concept_id   as stratum1_id,
        c.paid_patient_copay      as count_value
  from cdm.cost c
  join cdm.procedure_occurrence po
    on c.cost_event_id = po.procedure_occurrence_id
 where c.cost_domain_id =  CAST('Procedure' as TEXT) and c.paid_patient_copay is not null
),
overallStats (stratum1_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum1_id, 
    avg(1.0 * count_value) as avg_value,
    STDDEV(count_value) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
  group by stratum1_id
),
stats (stratum1_id, count_value, total, rn) as
(
  select stratum1_id, 
		count_value, 
  	    COUNT(*) as total, 
		row_number() over (partition by stratum1_id order by count_value) as rn
  from rawData
  group by stratum1_id, count_value
),
priorStats (stratum1_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.count_value, s.total, sum(p.total) as accumulated
  from stats s
  join stats p on s.stratum1_id = p.stratum1_id and p.rn <= s.rn
  group by s.stratum1_id, s.count_value, s.total, s.rn
)
 SELECT
1602          as analysis_id,
	p.stratum1_id as stratum_1,
    o.total       as count_value,
    o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value else o.max_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value else o.max_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value else o.max_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value else o.max_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value else o.max_value end) as p90_value
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id
group by p.stratum1_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1602
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1602
 AS
SELECT
analysis_id, stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, 
cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1602
;
truncate table tempResults_1602;
drop table tempResults_1602;


-- ---- analyses/1603.sql ----
-- 1603	Distribution of paid_patient_coinsurance by procedure_concept_id
CREATE TEMP TABLE tempResults_1603
AS
WITH rawData(stratum1_id, count_value)   AS (SELECT po.procedure_concept_id     as stratum1_id,
        c.paid_patient_coinsurance  as count_value
  from cdm.cost c
  join cdm.procedure_occurrence po
    on c.cost_event_id = po.procedure_occurrence_id
 where c.cost_domain_id =  CAST('Procedure' as TEXT) and c.paid_patient_coinsurance is not null
),
overallStats (stratum1_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum1_id, 
    avg(1.0 * count_value) as avg_value,
    STDDEV(count_value) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
  group by stratum1_id
),
stats (stratum1_id, count_value, total, rn) as
(
  select stratum1_id, 
		count_value, 
  	    COUNT(*) as total, 
		row_number() over (partition by stratum1_id order by count_value) as rn
  from rawData
  group by stratum1_id, count_value
),
priorStats (stratum1_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.count_value, s.total, sum(p.total) as accumulated
  from stats s
  join stats p on s.stratum1_id = p.stratum1_id and p.rn <= s.rn
  group by s.stratum1_id, s.count_value, s.total, s.rn
)
 SELECT
1603          as analysis_id,
	p.stratum1_id as stratum_1,
    o.total       as count_value,
    o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value else o.max_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value else o.max_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value else o.max_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value else o.max_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value else o.max_value end) as p90_value
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id
group by p.stratum1_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1603
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1603
 AS
SELECT
analysis_id, stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, 
cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1603
;
truncate table tempResults_1603;
drop table tempResults_1603;


-- ---- analyses/1604.sql ----
-- 1604	Distribution of paid_patient_deductible by procedure_concept_id
CREATE TEMP TABLE tempResults_1604
AS
WITH rawData(stratum1_id, count_value)   AS (SELECT po.procedure_concept_id     as stratum1_id,
        c.paid_patient_deductible  as count_value
  from cdm.cost c
  join cdm.procedure_occurrence po
    on c.cost_event_id = po.procedure_occurrence_id
 where c.cost_domain_id =  CAST('Procedure' as TEXT) and c.paid_patient_deductible is not null
),
overallStats (stratum1_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum1_id, 
    avg(1.0 * count_value) as avg_value,
    STDDEV(count_value) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
  group by stratum1_id
),
stats (stratum1_id, count_value, total, rn) as
(
  select stratum1_id, 
		count_value, 
  	    COUNT(*) as total, 
		row_number() over (partition by stratum1_id order by count_value) as rn
  from rawData
  group by stratum1_id, count_value
),
priorStats (stratum1_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.count_value, s.total, sum(p.total) as accumulated
  from stats s
  join stats p on s.stratum1_id = p.stratum1_id and p.rn <= s.rn
  group by s.stratum1_id, s.count_value, s.total, s.rn
)
 SELECT
1604          as analysis_id,
	p.stratum1_id as stratum_1,
    o.total       as count_value,
    o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value else o.max_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value else o.max_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value else o.max_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value else o.max_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value else o.max_value end) as p90_value
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id
group by p.stratum1_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1604
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1604
 AS
SELECT
analysis_id, stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, 
cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1604
;
truncate table tempResults_1604;
drop table tempResults_1604;


-- ---- analyses/1605.sql ----
-- 1605	Distribution of paid_by_payer by procedure_concept_id
CREATE TEMP TABLE tempResults_1605
AS
WITH rawData(stratum1_id, count_value)   AS (SELECT po.procedure_concept_id     as stratum1_id,
        c.paid_by_payer             as count_value
  from cdm.cost c
  join cdm.procedure_occurrence po
    on c.cost_event_id = po.procedure_occurrence_id
 where c.cost_domain_id =  CAST('Procedure' as TEXT) and c.paid_by_payer is not null
),
overallStats (stratum1_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum1_id, 
    avg(1.0 * count_value) as avg_value,
    STDDEV(count_value) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
  group by stratum1_id
),
stats (stratum1_id, count_value, total, rn) as
(
  select stratum1_id, 
		count_value, 
  	    COUNT(*) as total, 
		row_number() over (partition by stratum1_id order by count_value) as rn
  from rawData
  group by stratum1_id, count_value
),
priorStats (stratum1_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.count_value, s.total, sum(p.total) as accumulated
  from stats s
  join stats p on s.stratum1_id = p.stratum1_id and p.rn <= s.rn
  group by s.stratum1_id, s.count_value, s.total, s.rn
)
 SELECT
1605          as analysis_id,
	p.stratum1_id as stratum_1,
    o.total       as count_value,
    o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value else o.max_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value else o.max_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value else o.max_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value else o.max_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value else o.max_value end) as p90_value
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id
group by p.stratum1_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1605
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1605
 AS
SELECT
analysis_id, stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, 
cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1605
;
truncate table tempResults_1605;
drop table tempResults_1605;


-- ---- analyses/1606.sql ----
-- 1606	Distribution of paid_by_primary by procedure_concept_id
CREATE TEMP TABLE tempResults_1606
AS
WITH rawData(stratum1_id, count_value)   AS (SELECT po.procedure_concept_id     as stratum1_id,
        c.paid_by_primary           as count_value
  from cdm.cost c
  join cdm.procedure_occurrence po
    on c.cost_event_id = po.procedure_occurrence_id
 where c.cost_domain_id =  CAST('Procedure' as TEXT) and c.paid_by_primary is not null
),
overallStats (stratum1_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum1_id, 
    avg(1.0 * count_value) as avg_value,
    STDDEV(count_value) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
  group by stratum1_id
),
stats (stratum1_id, count_value, total, rn) as
(
  select stratum1_id, 
		count_value, 
  	    COUNT(*) as total, 
		row_number() over (partition by stratum1_id order by count_value) as rn
  from rawData
  group by stratum1_id, count_value
),
priorStats (stratum1_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.count_value, s.total, sum(p.total) as accumulated
  from stats s
  join stats p on s.stratum1_id = p.stratum1_id and p.rn <= s.rn
  group by s.stratum1_id, s.count_value, s.total, s.rn
)
 SELECT
1606          as analysis_id,
	p.stratum1_id as stratum_1,
    o.total       as count_value,
    o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value else o.max_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value else o.max_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value else o.max_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value else o.max_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value else o.max_value end) as p90_value
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id
group by p.stratum1_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1606
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1606
 AS
SELECT
analysis_id, stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, 
cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1606
;
truncate table tempResults_1606;
drop table tempResults_1606;


-- ---- analyses/1607.sql ----
-- 1607	Distribution of paid_by_patient by procedure_concept_id
CREATE TEMP TABLE tempResults_1607
AS
WITH rawData(stratum1_id, count_value)   AS (SELECT po.procedure_concept_id     as stratum1_id,
        c.paid_by_patient           as count_value
  from cdm.cost c
  join cdm.procedure_occurrence po
    on c.cost_event_id = po.procedure_occurrence_id
 where c.cost_domain_id =  CAST('Procedure' as TEXT) and c.paid_by_patient is not null
),
overallStats (stratum1_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum1_id, 
    avg(1.0 * count_value) as avg_value,
    STDDEV(count_value) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
  group by stratum1_id
),
stats (stratum1_id, count_value, total, rn) as
(
  select stratum1_id, 
		count_value, 
  	    COUNT(*) as total, 
		row_number() over (partition by stratum1_id order by count_value) as rn
  from rawData
  group by stratum1_id, count_value
),
priorStats (stratum1_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.count_value, s.total, sum(p.total) as accumulated
  from stats s
  join stats p on s.stratum1_id = p.stratum1_id and p.rn <= s.rn
  group by s.stratum1_id, s.count_value, s.total, s.rn
)
 SELECT
1607          as analysis_id,
	p.stratum1_id as stratum_1,
    o.total       as count_value,
    o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value else o.max_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value else o.max_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value else o.max_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value else o.max_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value else o.max_value end) as p90_value
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id
group by p.stratum1_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1607
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1607
 AS
SELECT
analysis_id, stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, 
cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1607
;
truncate table tempResults_1607;
drop table tempResults_1607;


-- ---- analyses/1608.sql ----
-- 1608	Distribution of total_paid by procedure_concept_id
CREATE TEMP TABLE tempResults_1608
AS
WITH rawData(stratum1_id, count_value)   AS (SELECT po.procedure_concept_id     as stratum1_id,
        c.total_paid           as count_value
  from cdm.cost c
  join cdm.procedure_occurrence po
    on c.cost_event_id = po.procedure_occurrence_id
 where c.cost_domain_id =  CAST('Procedure' as TEXT) and c.total_paid is not null
),
overallStats (stratum1_id, avg_value, stdev_value, min_value, max_value, total) as
(
  select stratum1_id, 
    avg(1.0 * count_value) as avg_value,
    STDDEV(count_value) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
  group by stratum1_id
),
stats (stratum1_id, count_value, total, rn) as
(
  select stratum1_id, 
		count_value, 
  	    COUNT(*) as total, 
		row_number() over (partition by stratum1_id order by count_value) as rn
  from rawData
  group by stratum1_id, count_value
),
priorStats (stratum1_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.count_value, s.total, sum(p.total) as accumulated
  from stats s
  join stats p on s.stratum1_id = p.stratum1_id and p.rn <= s.rn
  group by s.stratum1_id, s.count_value, s.total, s.rn
)
 SELECT
1608          as analysis_id,
	p.stratum1_id as stratum_1,
    o.total       as count_value,
    o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value,
	MIN(case when p.accumulated >= .50 * o.total then count_value else o.max_value end) as median_value,
	MIN(case when p.accumulated >= .10 * o.total then count_value else o.max_value end) as p10_value,
	MIN(case when p.accumulated >= .25 * o.total then count_value else o.max_value end) as p25_value,
	MIN(case when p.accumulated >= .75 * o.total then count_value else o.max_value end) as p75_value,
	MIN(case when p.accumulated >= .90 * o.total then count_value else o.max_value end) as p90_value
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id
group by p.stratum1_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1608
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1608
 AS
SELECT
analysis_id, stratum_1, 
cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, 
cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1608
;
truncate table tempResults_1608;
drop table tempResults_1608;


-- ---- analyses/1610.sql ----
-- 1610	Number of records by revenue_code_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1610
 AS
SELECT
1610 as analysis_id, 
	cast(revenue_code_concept_id as varchar(255)) as stratum_1,
	cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, 
	cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(cost_id) as count_value
FROM
cdm.cost
where revenue_code_concept_id is not null
and cost_domain_id = 'Procedure'
group by revenue_code_concept_id
;


-- ---- analyses/1800.sql ----
-- 1800	Number of persons with at least one measurement occurrence, by measurement_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1800
 AS
SELECT
1800 AS analysis_id,
	CAST(m.measurement_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(DISTINCT m.person_id) AS count_value
FROM
cdm.measurement m
JOIN 
	cdm.observation_period op 
ON 
	m.person_id = op.person_id
AND 
	m.measurement_date >= op.observation_period_start_date
AND 
	m.measurement_date <= op.observation_period_end_date	
GROUP BY 
	m.measurement_concept_id;


-- ---- analyses/1801.sql ----
-- 1801	Number of measurement occurrence records, by measurement_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1801
 AS
SELECT
1801 AS analysis_id,
	CAST(m.measurement_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(m.person_id) AS count_value
FROM
cdm.measurement m
JOIN 
	cdm.observation_period op 
ON 
	m.person_id = op.person_id
AND 
	m.measurement_date >= op.observation_period_start_date
AND 
	m.measurement_date <= op.observation_period_end_date	
GROUP BY 
	m.measurement_concept_id;


-- ---- analyses/1802.sql ----
-- 1802	Number of persons by measurement occurrence start month, by measurement_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1802
AS
WITH rawData  AS (
SELECT 
	m.measurement_concept_id AS stratum_1,
	EXTRACT(YEAR FROM m.measurement_date) * 100 + EXTRACT(MONTH FROM m.measurement_date) AS stratum_2,
	COUNT(DISTINCT m.person_id) AS count_value
FROM 
	cdm.measurement m
JOIN 
	cdm.observation_period op 
ON 
	m.person_id = op.person_id
AND 
	m.measurement_date >= op.observation_period_start_date
AND 
	m.measurement_date <= op.observation_period_end_date	
GROUP BY 
	m.measurement_concept_id,
	EXTRACT(YEAR FROM m.measurement_date) * 100 + EXTRACT(MONTH FROM m.measurement_date)
)
 SELECT
1802 AS analysis_id,
  CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
  CAST(stratum_2 AS VARCHAR(255)) AS stratum_2,
  CAST(NULL AS VARCHAR(255)) AS stratum_3,
  CAST(NULL AS VARCHAR(255)) AS stratum_4,
  CAST(NULL AS VARCHAR(255)) AS stratum_5,
  count_value
FROM
rawData;


-- ---- analyses/1803.sql ----
-- 1803	Number of distinct measurement occurrence concepts per person
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TEMP TABLE tempResults_1803
AS
WITH rawData(count_value)  AS (
SELECT 
	COUNT(DISTINCT m.measurement_concept_id) AS count_value
FROM 
	cdm.measurement m
JOIN 
	cdm.observation_period op 
ON 
	m.person_id = op.person_id
AND 
	m.measurement_date >= op.observation_period_start_date
AND 
	m.measurement_date <= op.observation_period_end_date		
GROUP BY 
	m.person_id
),
overallStats (avg_value, stdev_value, min_value, max_value, total) as
(
  select CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  from rawData
),
statsView (count_value, total, rn) as
(
  select count_value, 
  	COUNT(*) as total, 
		row_number() over (order by count_value) as rn
  FROM rawData
  group by count_value
),
priorStats (count_value, total, accumulated) as
(
  select s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on p.rn <= s.rn
  group by s.count_value, s.total, s.rn
)
 SELECT
1803 as analysis_id,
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
FROM
priorStats p
CROSS JOIN overallStats o
GROUP BY o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1803
;
--HINT DISTRIBUTE_ON_KEY(count_value)
CREATE TABLE scratch.tmpach_dist_1803
 AS
SELECT
analysis_id, 
cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1803
;
truncate table tempResults_1803;
drop table tempResults_1803;


-- ---- analyses/1804.sql ----
-- 1804	Number of persons with at least one measurement occurrence, by measurement_concept_id by calendar year by gender by age decile
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1804
AS
WITH rawData  AS (
SELECT 
	m.measurement_concept_id AS stratum_1,
	EXTRACT(YEAR FROM m.measurement_date) AS stratum_2,
	p.gender_concept_id AS stratum_3,
	FLOOR((EXTRACT(YEAR FROM m.measurement_date) - p.year_of_birth) / 10) AS stratum_4,
	COUNT(DISTINCT p.person_id) AS count_value
FROM 
	cdm.person p
JOIN 
	cdm.measurement m 
ON 
	p.person_id = m.person_id
JOIN 
	cdm.observation_period op 
ON 
	m.person_id = op.person_id
AND 
	m.measurement_date >= op.observation_period_start_date
AND 
	m.measurement_date <= op.observation_period_end_date		
GROUP BY 
	m.measurement_concept_id,
	EXTRACT(YEAR FROM m.measurement_date),
	p.gender_concept_id,
	FLOOR((EXTRACT(YEAR FROM m.measurement_date) - p.year_of_birth) / 10)
)
 SELECT
1804 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(stratum_2 AS VARCHAR(255)) AS stratum_2,
	CAST(stratum_3 AS VARCHAR(255)) AS stratum_3,
	CAST(stratum_4 AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/1805.sql ----
-- 1805	Number of measurement records, by measurement_concept_id by measurement_type_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1805
 AS
SELECT
1805 AS analysis_id,
	CAST(m.measurement_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(m.measurement_type_concept_id AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(m.person_id) AS count_value
FROM
cdm.measurement m
	JOIN 
		cdm.observation_period op 
	ON 
		m.person_id = op.person_id
	AND 
		m.measurement_date >= op.observation_period_start_date
	AND 
		m.measurement_date <= op.observation_period_end_date		
GROUP BY 
	m.measurement_concept_id,
	m.measurement_type_concept_id;


-- ---- analyses/1806.sql ----
-- 1806	Distribution of age by measurement_concept_id
--HINT DISTRIBUTE_ON_KEY(subject_id)
CREATE TEMP TABLE rawData_1806
AS
SELECT
o.measurement_concept_id AS subject_id,
	p.gender_concept_id,
	o.measurement_start_year - p.year_of_birth AS count_value
FROM
cdm.person p
JOIN (
	SELECT 
		m.person_id,
		m.measurement_concept_id,
		MIN(EXTRACT(YEAR FROM m.measurement_date)) AS measurement_start_year
	FROM 
		cdm.measurement m
	JOIN 
		cdm.observation_period op 
	ON 
		m.person_id = op.person_id
	AND 
		m.measurement_date >= op.observation_period_start_date
	AND 
		m.measurement_date <= op.observation_period_end_date		
	GROUP BY 
		m.person_id,
		m.measurement_concept_id
	) o
ON 
	p.person_id = o.person_id
;
ANALYZE rawData_1806
;
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TEMP TABLE tempResults_1806
AS
WITH overallStats (stratum1_id, stratum2_id, avg_value, stdev_value, min_value, max_value, total)  AS (
  select subject_id as stratum1_id,
    gender_concept_id as stratum2_id,
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  FROM rawData_1806
	group by subject_id, gender_concept_id
),
statsView (stratum1_id, stratum2_id, count_value, total, rn) as
(
  select subject_id as stratum1_id, gender_concept_id as stratum2_id, count_value, COUNT(*) as total, row_number() over (partition by subject_id, gender_concept_id order by count_value) as rn
  FROM rawData_1806
  group by subject_id, gender_concept_id, count_value
),
priorStats (stratum1_id, stratum2_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.stratum2_id, s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on s.stratum1_id = p.stratum1_id and s.stratum2_id = p.stratum2_id and p.rn <= s.rn
  group by s.stratum1_id, s.stratum2_id, s.count_value, s.total, s.rn
)
 SELECT
1806 as analysis_id,
  CAST(o.stratum1_id AS VARCHAR(255)) AS stratum1_id,
  CAST(o.stratum2_id AS VARCHAR(255)) AS stratum2_id,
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
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id and p.stratum2_id = o.stratum2_id 
GROUP BY o.stratum1_id, o.stratum2_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1806
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1806
 AS
SELECT
analysis_id, stratum1_id as stratum_1, stratum2_id as stratum_2, 
cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1806
;
truncate table rawData_1806;
drop table rawData_1806;
truncate table tempResults_1806;
drop table tempResults_1806;


-- ---- analyses/1807.sql ----
-- 1807	Number of measurement occurrence records, by measurement_concept_id and unit_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1807
 AS
SELECT
1807 AS analysis_id,
	CAST(m.measurement_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(m.unit_concept_id AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(m.person_id) AS count_value
FROM
cdm.measurement m
JOIN 
	cdm.observation_period op 
ON 
	m.person_id = op.person_id
AND 
	m.measurement_date >= op.observation_period_start_date
AND 
	m.measurement_date <= op.observation_period_end_date		
GROUP BY 
	m.measurement_concept_id,
	m.unit_concept_id;


-- ---- analyses/1809.sql ----
-- 1809	Number of measurement records with invalid person_id
CREATE TABLE scratch.tmpach_1809
 AS
SELECT
1809 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(m.PERSON_ID) as count_value
FROM
cdm.measurement m
	left join cdm.person p1 on p1.person_id = m.person_id
where p1.person_id is null
;


-- ---- analyses/1810.sql ----
-- 1810	Number of measurement records outside valid observation period
CREATE TABLE scratch.tmpach_1810
 AS
SELECT
1810 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(m.PERSON_ID) as count_value
FROM
cdm.measurement m
	left join cdm.observation_period op on op.person_id = m.person_id
	and m.measurement_date >= op.observation_period_start_date
	and m.measurement_date <= op.observation_period_end_date
where op.person_id is null
;


-- ---- analyses/1811.sql ----
-- 1811	Number of measurement records with a value (with a mapped, non-null value_as_number)
CREATE TABLE scratch.tmpach_1811
 AS
SELECT
1811 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(m.person_id) AS count_value
FROM
cdm.measurement m
JOIN 
	cdm.observation_period op 
ON 
	m.person_id = op.person_id
AND 
	m.measurement_date >= op.observation_period_start_date
AND 
	m.measurement_date <= op.observation_period_end_date		
WHERE 
	m.value_as_number IS NOT NULL
OR 
	m.value_as_concept_id != 0;


-- ---- analyses/1812.sql ----
-- 1812	Number of measurement records with invalid provider_id
CREATE TABLE scratch.tmpach_1812
 AS
SELECT
1812 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(m.PERSON_ID) as count_value
FROM
cdm.measurement m
	left join cdm.provider p on p.provider_id = m.provider_id
where m.provider_id is not null
	and p.provider_id is null
;


-- ---- analyses/1813.sql ----
-- 1813	Number of observation records with invalid visit_id
CREATE TABLE scratch.tmpach_1813
 AS
SELECT
1813 as analysis_id, 
cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
COUNT(m.PERSON_ID) as count_value
FROM
cdm.measurement m
	left join cdm.visit_occurrence vo on m.visit_occurrence_id = vo.visit_occurrence_id
where m.visit_occurrence_id is not null
	and vo.visit_occurrence_id is null
;


-- ---- analyses/1814.sql ----
-- 1814	Number of measurement records with no value (numeric or concept)
CREATE TABLE scratch.tmpach_1814
 AS
SELECT
1814 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(m.person_id) AS count_value
FROM
cdm.measurement m
JOIN 
	cdm.observation_period op 
ON 
	m.person_id = op.person_id
AND 
	m.measurement_date >= op.observation_period_start_date
AND 
	m.measurement_date <= op.observation_period_end_date		
WHERE 
	m.value_as_number IS NULL
AND 
	(m.value_as_concept_id IS NULL OR m.value_as_concept_id = 0);


-- ---- analyses/1815.sql ----
-- 1815  Distribution of numeric values, by measurement_concept_id and unit_concept_id
--HINT DISTRIBUTE_ON_KEY(subject_id)
CREATE TEMP TABLE measurementView_1815
AS
SELECT
m.measurement_concept_id AS subject_id,
	m.unit_concept_id,
	CAST(m.value_as_number AS NUMERIC) AS count_value
FROM
cdm.measurement m
JOIN
	cdm.observation_period op ON
		m.person_id = op.person_id
		AND
		m.measurement_date >= op.observation_period_start_date
		AND
		m.measurement_date <= op.observation_period_end_date
WHERE
	m.value_as_number IS NOT NULL
;
ANALYZE measurementView_1815
;
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TEMP TABLE statsView_1815
AS
SELECT
m.subject_id AS stratum1_id,
	m.unit_concept_id AS stratum2_id,
	m.count_value,
	COUNT(*) AS total,
	ROW_NUMBER() OVER (PARTITION BY m.subject_id,m.unit_concept_id ORDER BY m.count_value) AS rn
FROM
measurementView_1815 m
GROUP BY
	m.subject_id,
	m.unit_concept_id,
	m.count_value
;
ANALYZE statsView_1815
;
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TEMP TABLE tempResults_1815
AS
WITH view_cte  AS (
	select
		s.stratum1_id,
		s.stratum2_id,
		s.count_value,
		s.total,
		sum(p.total) as accumulated
	from
		statsView_1815 s
		join
		statsView_1815 p on
			s.stratum1_id = p.stratum1_id
			and
			s.stratum2_id = p.stratum2_id
			and
			p.rn <= s.rn
	group by
		s.stratum1_id,
		s.stratum2_id,
		s.count_value,
		s.total,
		s.rn
),
measurement_cte as (
	SELECT
		m.subject_id,
		m.unit_concept_id,
		m.count_value
	FROM
		measurementView_1815 m
	WHERE
		m.unit_concept_id IS NOT NULL
		-- AND
		-- m.value_as_number IS NOT NULL
),
measurement_agg_cte as (
	SELECT
		m.subject_id AS stratum1_id,
		m.unit_concept_id AS stratum2_id,
		CAST(AVG(1.0 * m.count_value) AS NUMERIC) AS avg_value,
		CAST(STDDEV(m.count_value) AS NUMERIC) AS stdev_value,
		MIN(m.count_value) AS min_value,
		MAX(m.count_value) AS max_value,
		COUNT(*) AS total
	FROM
		measurement_cte m
	GROUP BY
		m.subject_id,
		m.unit_concept_id
)
 SELECT
1815 as analysis_id,
	CAST(o.stratum1_id AS VARCHAR(255)) AS stratum1_id,
	CAST(o.stratum2_id AS VARCHAR(255)) AS stratum2_id,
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
FROM
view_cte p
	join
	measurement_agg_cte o on
		p.stratum1_id = o.stratum1_id
		and
		p.stratum2_id = o.stratum2_id
GROUP BY
	o.stratum1_id,
	o.stratum2_id,
	o.total,
	o.min_value,
	o.max_value,
	o.avg_value,
	o.stdev_value
;
ANALYZE tempResults_1815
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1815
 AS
SELECT
analysis_id, stratum1_id as stratum_1, stratum2_id as stratum_2,
cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1815
;
truncate table measurementView_1815;
drop table measurementView_1815;
truncate table statsView_1815;
drop table statsView_1815;
truncate table tempResults_1815;
drop table tempResults_1815;


-- ---- analyses/1816.sql ----
-- 1816	Distribution of low range, by measurement_concept_id and unit_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TEMP TABLE overallStats_1816
AS
SELECT
m.subject_id AS stratum1_id,
	m.unit_concept_id AS stratum2_id,
	CAST(AVG(1.0 * m.count_value) AS NUMERIC) AS avg_value,
	CAST(STDDEV(m.count_value) AS NUMERIC) AS stdev_value,
	MIN(m.count_value) AS min_value,
	MAX(m.count_value) AS max_value,
	COUNT(*) AS total
FROM
(
	SELECT 
		m.measurement_concept_id AS subject_id,
		m.unit_concept_id,
		CAST(m.range_low AS NUMERIC) AS count_value
	FROM 
		cdm.measurement m
	JOIN 
		cdm.observation_period op 
	ON 
		m.person_id = op.person_id
	AND 
		m.measurement_date >= op.observation_period_start_date
	AND 
		m.measurement_date <= op.observation_period_end_date		
	WHERE 
		m.unit_concept_id IS NOT NULL
	AND 
		m.value_as_number IS NOT NULL
	AND 
		m.range_low IS NOT NULL
	AND 
		m.range_high IS NOT NULL
	) m
GROUP BY 
	m.subject_id, 
	m.unit_concept_id
;
ANALYZE overallStats_1816
;
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TEMP TABLE statsView_1816
AS
SELECT
m.subject_id AS stratum1_id,
	m.unit_concept_id AS stratum2_id,
	m.count_value,
	COUNT(*) AS total,
	ROW_NUMBER() OVER (PARTITION BY m.subject_id,m.unit_concept_id ORDER BY m.count_value) AS rn
FROM
(
	SELECT 
		m.measurement_concept_id AS subject_id,
		m.unit_concept_id,
		CAST(m.range_low AS NUMERIC) AS count_value
	FROM 
		cdm.measurement m
  	JOIN 
		cdm.observation_period op 
	ON 
		m.person_id = op.person_id
	AND 
		m.measurement_date >= op.observation_period_start_date
	AND 
		m.measurement_date <= op.observation_period_end_date		
	WHERE 
		m.unit_concept_id IS NOT NULL
	AND 
		m.value_as_number IS NOT NULL
	AND 
		m.range_low IS NOT NULL
	AND 
		m.range_high IS NOT NULL
	) m
GROUP BY 
	m.subject_id, 
	m.unit_concept_id, 
	m.count_value
;
ANALYZE statsView_1816
;
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TEMP TABLE tempResults_1816
AS
SELECT
1816 as analysis_id,
  CAST(o.stratum1_id AS VARCHAR(255)) AS stratum1_id,
  CAST(o.stratum2_id AS VARCHAR(255)) AS stratum2_id,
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
FROM
(
  select s.stratum1_id, s.stratum2_id, s.count_value, s.total, sum(p.total) as accumulated
  from statsView_1816 s
  join statsView_1816 p on s.stratum1_id = p.stratum1_id and s.stratum2_id = p.stratum2_id and p.rn <= s.rn
  group by s.stratum1_id, s.stratum2_id, s.count_value, s.total, s.rn
) p
join overallStats_1816 o on p.stratum1_id = o.stratum1_id and p.stratum2_id = o.stratum2_id 
GROUP BY o.stratum1_id, o.stratum2_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1816
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1816
 AS
SELECT
analysis_id, stratum1_id as stratum_1, stratum2_id as stratum_2, 
  cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
  count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1816
;
truncate table overallStats_1816;
drop table overallStats_1816;
truncate table statsView_1816;
drop table statsView_1816;
truncate table tempResults_1816;
drop table tempResults_1816;


-- ---- analyses/1817.sql ----
-- 1817	Distribution of high range, by observation_concept_id and unit_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TEMP TABLE overallStats_1817
AS
SELECT
m.subject_id AS stratum1_id,
	m.unit_concept_id AS stratum2_id,
	CAST(AVG(1.0 * m.count_value) AS NUMERIC) AS avg_value,
	CAST(STDDEV(m.count_value) AS NUMERIC) AS stdev_value,
	MIN(m.count_value) AS min_value,
	MAX(m.count_value) AS max_value,
	COUNT(*) AS total
FROM
(
	SELECT 
		measurement_concept_id AS subject_id,
		unit_concept_id,
		CAST(range_high AS NUMERIC) AS count_value
	FROM 
		cdm.measurement m
	JOIN 
		cdm.observation_period op 
	ON 
		m.person_id = op.person_id
	AND 
		m.measurement_date >= op.observation_period_start_date
	AND 
		m.measurement_date <= op.observation_period_end_date		
	WHERE 
		m.unit_concept_id IS NOT NULL
	AND 
		m.value_as_number IS NOT NULL
	AND 
		m.range_low IS NOT NULL
	AND 
		m.range_high IS NOT NULL
	) m
GROUP BY 
	m.subject_id, 
	m.unit_concept_id
;
ANALYZE overallStats_1817
;
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TEMP TABLE statsView_1817
AS
SELECT
m.subject_id AS stratum1_id,
	m.unit_concept_id AS stratum2_id,
	m.count_value,
	COUNT(*) AS total,
	ROW_NUMBER() OVER (PARTITION BY m.subject_id,m.unit_concept_id ORDER BY m.count_value) AS rn
FROM
(
	SELECT 
		m.measurement_concept_id AS subject_id,
		m.unit_concept_id,
		CAST(m.range_high AS NUMERIC) AS count_value
	FROM 
		cdm.measurement m
	JOIN 
		cdm.observation_period op 
	ON 
		m.person_id = op.person_id
	AND 
		m.measurement_date >= op.observation_period_start_date
	AND 
		m.measurement_date <= op.observation_period_end_date		
	WHERE 
		m.unit_concept_id IS NOT NULL
	AND 
		m.value_as_number IS NOT NULL
	AND 
		m.range_low IS NOT NULL
	AND 
		m.range_high IS NOT NULL
	) m
GROUP BY 
	m.subject_id, 
	m.unit_concept_id, 
	m.count_value
;
ANALYZE statsView_1817
;
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TEMP TABLE tempResults_1817
AS
SELECT
1817 as analysis_id,
  CAST(o.stratum1_id AS VARCHAR(255)) AS stratum1_id,
  CAST(o.stratum2_id AS VARCHAR(255)) AS stratum2_id,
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
FROM
(
  select s.stratum1_id, s.stratum2_id, s.count_value, s.total, sum(p.total) as accumulated
  from statsView_1817 s
  join statsView_1817 p on s.stratum1_id = p.stratum1_id and s.stratum2_id = p.stratum2_id and p.rn <= s.rn
  group by s.stratum1_id, s.stratum2_id, s.count_value, s.total, s.rn
) p
join overallStats_1817 o on p.stratum1_id = o.stratum1_id and p.stratum2_id = o.stratum2_id
GROUP BY o.stratum1_id, o.stratum2_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_1817
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1817
 AS
SELECT
analysis_id, stratum1_id as stratum_1, stratum2_id as stratum_2, 
  cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
  count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_1817
;
truncate table overallStats_1817;
drop table overallStats_1817;
truncate table statsView_1817;
drop table statsView_1817;
truncate table tempResults_1817;
drop table tempResults_1817;


-- ---- analyses/1818.sql ----
-- 1818	Number of observation records below/within/above normal range, by observation_concept_id and unit_concept_id
--HINT DISTRIBUTE_ON_KEY(person_id)
CREATE TEMP TABLE rawData_1818
AS
SELECT
m.person_id,
	m.measurement_concept_id,
	m.unit_concept_id,
	CAST(CASE 
			WHEN m.value_as_number < m.range_low
				THEN 'Below Range Low'
			WHEN m.value_as_number >= m.range_low AND m.value_as_number <= m.range_high
				THEN 'Within Range'
			WHEN m.value_as_number > m.range_high
				THEN 'Above Range High'
			ELSE 'Other'
			END AS VARCHAR(255)) AS stratum_3
FROM
cdm.measurement m
JOIN 
	cdm.observation_period op 
ON 
	m.person_id = op.person_id
AND 
	m.measurement_date >= op.observation_period_start_date
AND 
	m.measurement_date <= op.observation_period_end_date		
WHERE 
	m.value_as_number IS NOT NULL
AND 
	m.unit_concept_id IS NOT NULL
AND 
	m.range_low IS NOT NULL
AND 
	m.range_high IS NOT NULL;
ANALYZE rawData_1818
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1818
 AS
SELECT
1818 AS analysis_id,
	CAST(measurement_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(unit_concept_id AS VARCHAR(255)) AS stratum_2,
	CAST(stratum_3 AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(person_id) AS count_value
FROM
rawData_1818
GROUP BY 
	measurement_concept_id,
	unit_concept_id,
	stratum_3;
TRUNCATE TABLE rawData_1818;
DROP TABLE rawData_1818;


-- ---- analyses/1819.sql ----
-- 1819	Number of measurement records, by concept_id, with a value (with a mapped, non-null value_as_number)
CREATE TABLE scratch.tmpach_1819
 AS
SELECT
1819 AS analysis_id,
	CAST(m.measurement_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(m.person_id) AS count_value
FROM
cdm.measurement m
JOIN 
	cdm.observation_period op 
ON 
	m.person_id = op.person_id
AND 
	m.measurement_date >= op.observation_period_start_date
AND 
	m.measurement_date <= op.observation_period_end_date		
WHERE 
	m.value_as_number IS NOT NULL
OR 
	m.value_as_concept_id != 0
GROUP BY 
	m.measurement_concept_id;


-- ---- analyses/1820.sql ----
-- 1820	Number of measurement records  by measurement start month
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1820
AS
WITH rawData  AS (
SELECT 
	EXTRACT(YEAR FROM m.measurement_date) * 100 + EXTRACT(MONTH FROM m.measurement_date) AS stratum_1,
	COUNT(m.person_id) AS count_value
FROM 
	cdm.measurement m
JOIN 
	cdm.observation_period op 
ON 
	m.person_id = op.person_id
AND 
	m.measurement_date >= op.observation_period_start_date
AND 
	m.measurement_date <= op.observation_period_end_date		
GROUP BY 
	EXTRACT(YEAR FROM m.measurement_date) * 100 + EXTRACT(MONTH FROM m.measurement_date)
)
 SELECT
1820 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/1821.sql ----
-- 1821	Number of measurement records with no numeric value
CREATE TABLE scratch.tmpach_1821
 AS
SELECT
1821 as analysis_id,  
	cast(null as varchar(255)) as stratum_1, cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(m.PERSON_ID) as count_value
FROM
cdm.measurement m
where m.value_as_number is null
;


-- ---- analyses/1822.sql ----
-- 1822	Number of measurement records, by measurement_concept_id and value_as_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1822
 AS
SELECT
1822 AS analysis_id,
	CAST(m.measurement_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(m.value_as_concept_id AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.measurement m
JOIN 
	cdm.observation_period op 
ON 
	m.person_id = op.person_id
AND 
	m.measurement_date >= op.observation_period_start_date
AND 
	m.measurement_date <= op.observation_period_end_date		
GROUP BY 
	m.measurement_concept_id,
	m.value_as_concept_id;


-- ---- analyses/1823.sql ----
-- 1823	Number of measurement records, by measurement_concept_id and operator_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1823
 AS
SELECT
1823 AS analysis_id,
	CAST(m.measurement_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(m.operator_concept_id AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.measurement m
JOIN 
	cdm.observation_period op 
ON 
	m.person_id = op.person_id
AND 
	m.measurement_date >= op.observation_period_start_date
AND 
	m.measurement_date <= op.observation_period_end_date		
GROUP BY 
	m.measurement_concept_id,
	m.operator_concept_id;


-- ---- analyses/1824.sql ----
-- 1824	
-- For each measurement concept, find and rank the top 10 co-occurring measurement concepts.
--
-- HINT DISTRIBUTE_ON_KEY(stratum_1)
-- Find all measurement_concept_id pairs, the number of people with these pairs, 
-- and the number of times these pairs occur.
CREATE TABLE scratch.tmpach_1824 
AS
WITH pairs  AS (
select m1.measurement_concept_id measurement_concept_id_1,
       m2.measurement_concept_id measurement_concept_id_2,
       count(distinct m2.person_id) num_people,
       count(*) num_cases
  from cdm.measurement m1
  join cdm.measurement m2
    on m1.person_id = m2.person_id
 where m1.measurement_concept_id != 0
   and m2.measurement_concept_id != 0
   and m1.measurement_concept_id != m2.measurement_concept_id
 group by m1.measurement_concept_id, m2.measurement_concept_id
), ranks as (
-- Rank order the pairs by the number of people who have them and use
-- the number of cases as a tie breaker
select measurement_concept_id_1, 
       measurement_concept_id_2, 
	   num_people,
	   num_cases,
       row_number()over(partition by measurement_concept_id_1 order by num_people desc, num_cases desc) ranking
  from pairs
) 
 SELECT
1824 as analysis_id,
       cast(measurement_concept_id_1 as varchar(255)) as stratum_1,
	   cast(measurement_concept_id_2 as varchar(255)) as stratum_2,
	   cast(ranking                  as varchar(255)) as stratum_3,
	   cast(num_people               as varchar(255)) as stratum_4,
       cast(num_cases                as varchar(255)) as stratum_5,
	   num_people                    as count_value		
FROM
ranks 
 where ranking <= 10
;


-- ---- analyses/1825.sql ----
-- 1825	Number of measurement records, by measurement_source_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1825
 AS
SELECT
1825 AS analysis_id,
	CAST(m.measurement_source_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.measurement m
JOIN 
	cdm.observation_period op 
ON 
	m.person_id = op.person_id
AND 
	m.measurement_date >= op.observation_period_start_date
AND 
	m.measurement_date <= op.observation_period_end_date		
GROUP BY 
	m.measurement_source_concept_id;


-- ---- analyses/1826.sql ----
-- 1826	Number of measurement records, by value_as_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1826
 AS
SELECT
1826 AS analysis_id,
	CAST(m.value_as_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.measurement m
JOIN 
	cdm.observation_period op 
ON 
	m.person_id = op.person_id
AND 
	m.measurement_date >= op.observation_period_start_date
AND 
	m.measurement_date <= op.observation_period_end_date		
GROUP BY 
	m.value_as_concept_id;


-- ---- analyses/1827.sql ----
-- 1827	Number of measurement records, by unit_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1827
 AS
SELECT
1827 AS analysis_id,
	CAST(m.unit_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.measurement m
JOIN 
	cdm.observation_period op 
ON 
	m.person_id = op.person_id
AND 
	m.measurement_date >= op.observation_period_start_date
AND 
	m.measurement_date <= op.observation_period_end_date		
GROUP BY 
	m.unit_concept_id;


-- ---- analyses/1830.sql ----
-- 1830	Number of measurement records inside a valid observation period
CREATE TABLE scratch.tmpach_1830
 AS
SELECT
1830 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.measurement m
JOIN 
	cdm.observation_period op 
ON 
	m.person_id = op.person_id
AND 
	m.measurement_date >= op.observation_period_start_date
AND 
	m.measurement_date <= op.observation_period_end_date
;


-- ---- analyses/1831.sql ----
-- 1831	Proportion of people with at least one measurement record outside a valid observation period
--
-- stratum_1:   Proportion
-- stratum_2:   Number of people with a record outside a valid observation period (numerator)
-- stratum_3:   Number of people in measurement (denominator)
-- count_value: Flag (0 or 1) indicating whether any such records exist
--
CREATE TABLE scratch.tmpach_1831
AS
WITH op_outside  AS (
SELECT 
	COUNT(DISTINCT m.person_id) AS person_count
FROM 
	cdm.measurement m
LEFT JOIN 
	cdm.observation_period op 
ON 
	m.person_id = op.person_id
AND 
	m.measurement_date >= op.observation_period_start_date
AND 
	m.measurement_date <= op.observation_period_end_date
WHERE
	op.person_id IS NULL
), m_total AS (
SELECT
	COUNT(DISTINCT person_id) person_count
FROM
	cdm.measurement
)
 SELECT
1831 AS analysis_id,
	CASE WHEN mt.person_count != 0 THEN 
		CAST(CAST(1.0*op.person_count/mt.person_count AS NUMERIC) AS VARCHAR(255)) 
	ELSE 
		CAST(NULL AS VARCHAR(255)) 
	END AS stratum_1, 
	CAST(op.person_count AS VARCHAR(255)) AS stratum_2,
	CAST(mt.person_count AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SIGN(op.person_count) AS count_value
FROM
op_outside op
CROSS JOIN 
	m_total mt
;


-- ---- analyses/1832.sql ----
-- 1832	Proportion of measurement records outside a valid observation period
--
-- stratum_1:   Proportion
-- stratum_2:   Number of measurement records outside a valid observation period (numerator)
-- stratum_3:   Number of measurement records (denominator)
-- count_value: Flag (0 or 1) indicating whether any such records exist
--
CREATE TABLE scratch.tmpach_1832
AS
WITH op_outside  AS (
SELECT 
	COUNT(*) AS record_count
FROM 
	cdm.measurement m
LEFT JOIN 
	cdm.observation_period op 
ON 
	m.person_id = op.person_id
AND 
	m.measurement_date >= op.observation_period_start_date
AND 
	m.measurement_date <= op.observation_period_end_date
WHERE
	op.person_id IS NULL
), m_total AS (
SELECT
	COUNT(*) record_count
FROM
	cdm.measurement
)
 SELECT
1832 AS analysis_id,
	CASE WHEN mt.record_count != 0 THEN 
		CAST(CAST(1.0*op.record_count/mt.record_count AS NUMERIC) AS VARCHAR(255)) 
	ELSE 
		CAST(NULL AS VARCHAR(255)) 
	END AS stratum_1, 
	CAST(op.record_count AS VARCHAR(255)) AS stratum_2,
	CAST(mt.record_count AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SIGN(op.record_count) AS count_value
FROM
op_outside op
CROSS JOIN 
	m_total mt
;


-- ---- analyses/1833.sql ----
-- 1833	Proportion of measurement records with a valid observation period, but no value; stratified by measurement_concept_id
--
-- stratum_1:   measurement_concept_id
-- stratum_2:   Number of measurement records with no value for the given measurement_concept_id
-- stratum_3:   Proportion == stratum_2/count_value
-- count_value: Number of measurement records for the given measurement_concept_id
--
CREATE TABLE scratch.tmpach_1833
 AS
SELECT
1833 AS analysis_id,
	m.measurement_concept_id AS stratum_1,
	CAST(SUM(CASE WHEN m.value_as_number IS NULL 
	          AND COALESCE(m.value_as_concept_id,0) = 0 
	    THEN 1 ELSE 0 END) AS VARCHAR(255))  AS stratum_2,
	CAST(CAST(1.0*SUM(CASE WHEN m.value_as_number IS NULL AND COALESCE(m.value_as_concept_id,0) = 0 
	                  THEN 1 ELSE 0 END)/(CASE WHEN COUNT(*)=0 THEN 1 ELSE COUNT(*) END) AS NUMERIC) AS VARCHAR(255)) AS stratum_3, 
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.measurement m
JOIN 
	cdm.observation_period op 
ON 
	m.person_id = op.person_id
AND 
	m.measurement_date >= op.observation_period_start_date
AND 
	m.measurement_date <= op.observation_period_end_date
GROUP BY 
	m.measurement_concept_id
;


-- ---- analyses/1891.sql ----
-- 1891	Number of total persons that have at least x measurements
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1891
 AS
SELECT
1891 AS analysis_id,
	CAST(m.measurement_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(m.meas_cnt AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SUM(COUNT(m.person_id)) OVER (PARTITION BY m.measurement_concept_id ORDER BY m.meas_cnt DESC) AS count_value
FROM
(
	SELECT 
		m.measurement_concept_id,
		COUNT(m.measurement_id) AS meas_cnt,
		m.person_id
	FROM 
		cdm.measurement m
	JOIN 
		cdm.observation_period op 
	ON 
		m.person_id = op.person_id
	AND 
		m.measurement_date >= op.observation_period_start_date
	AND 
		m.measurement_date <= op.observation_period_end_date		
	GROUP BY 
		m.person_id,
		m.measurement_concept_id
	) m
GROUP BY 
	m.measurement_concept_id,
	m.meas_cnt;


-- ---- analyses/1900.sql ----
-- 1900	completeness report
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_1900
  AS
SELECT
1900 as analysis_id, 
  cast(table_name as varchar(255)) as stratum_1, 
  cast(column_name as varchar(255)) as stratum_2, 
  source_value as stratum_3, 
  cast(null as varchar(255)) as stratum_4, 
  cast(null as varchar(255)) as stratum_5,
cnt as count_value
FROM
(
  select 'measurement' as table_name, 'measurement_source_value' as column_name, measurement_source_value as source_value, COUNT(*) as cnt from cdm.measurement where measurement_concept_id = 0 group by measurement_source_value 
  union
  select 'measurement' as table_name, 'unit_source_value' as column_name, unit_source_value as source_value, COUNT(*) as cnt from cdm.measurement where unit_concept_id = 0 group by unit_source_value 
  union
  select 'procedure_occurrence' as table_name,'procedure_source_value' as column_name, procedure_source_value as source_value, COUNT(*) as cnt from cdm.procedure_occurrence where procedure_concept_id = 0 group by procedure_source_value 
  union
  select 'procedure_occurrence' as table_name,'modifier_source_value' as column_name, modifier_source_value as source_value, COUNT(*) as cnt from cdm.procedure_occurrence where modifier_concept_id = 0 group by modifier_source_value 
  union
  select 'drug_exposure' as table_name, 'drug_source_value' as column_name, drug_source_value as source_value, COUNT(*) as cnt from cdm.drug_exposure where drug_concept_id = 0 group by drug_source_value 
  union
  select 'drug_exposure' as table_name, 'route_source_value' as column_name, route_source_value as source_value, COUNT(*) as cnt from cdm.drug_exposure where route_concept_id = 0 group by route_source_value 
  union
  select 'condition_occurrence' as table_name, 'condition_source_value' as column_name, condition_source_value as source_value, COUNT(*) as cnt from cdm.condition_occurrence where condition_concept_id = 0 group by condition_source_value 
  union
  select 'condition_occurrence' as table_name, 'condition_status_source_value' as column_name, condition_status_source_value as source_value, COUNT(*) as cnt from cdm.condition_occurrence where condition_status_concept_id = 0 group by condition_status_source_value 
  union
  select 'observation' as table_name, 'observation_source_value' as column_name, observation_source_value as source_value, COUNT(*) as cnt from cdm.observation where observation_concept_id = 0 group by observation_source_value                  
  union
  select 'observation' as table_name, 'unit_source_value' as column_name, unit_source_value as source_value, COUNT(*) as cnt from cdm.observation where unit_concept_id = 0 group by unit_source_value                  
  union
  select 'observation' as table_name, 'qualifier_source_value' as column_name, qualifier_source_value as source_value, COUNT(*) as cnt from cdm.observation where qualifier_concept_id = 0 group by qualifier_source_value
  union
  select 'payer_plan_period' as table_name, 'payer_source_value' as column_name, payer_source_value as source_value, COUNT(*) as cnt from cdm.payer_plan_period where payer_concept_id = 0 group by payer_source_value                    
  union
  select 'payer_plan_period' as table_name, 'plan_source_value' as column_name, plan_source_value as source_value, COUNT(*) as cnt from cdm.payer_plan_period where plan_concept_id = 0 group by plan_source_value                    
  union
  select 'payer_plan_period' as table_name, 'sponsor_source_value' as column_name, sponsor_source_value as source_value, COUNT(*) as cnt from cdm.payer_plan_period where sponsor_concept_id = 0 group by sponsor_source_value                    
  union
  select 'payer_plan_period' as table_name, 'stop_reason_source_value' as column_name, stop_reason_source_value as source_value, COUNT(*) as cnt from cdm.payer_plan_period where stop_reason_concept_id = 0 group by stop_reason_source_value                    
  union
  select 'provider' as table_name, 'specialty_source_value' as column_name, specialty_source_value as source_value, COUNT(*) as cnt from cdm.provider where specialty_concept_id = 0 group by specialty_source_value
  union  
  select 'provider' as table_name, 'gender_source_value' as column_name, gender_source_value as source_value, COUNT(*) as cnt from cdm.provider where gender_concept_id = 0 group by gender_source_value
  union  
  select 'person' as table_name, 'gender_source_value' as column_name, gender_source_value as source_value, COUNT(*) as cnt from cdm.person where gender_concept_id = 0 group by gender_source_value                    
  union
  select 'person' as table_name, 'race_source_value' as column_name, race_source_value as source_value, COUNT(*) as cnt from cdm.person where race_concept_id = 0 group by race_source_value                    
  union
  select 'person' as table_name, 'ethnicity_source_value' as column_name, ethnicity_source_value as source_value, COUNT(*) as cnt from cdm.person where ethnicity_concept_id = 0 group by ethnicity_source_value                    
  union
  select 'specimen' as table_name, 'specimen_source_value' as column_name, specimen_source_value as source_value, COUNT(*) as cnt from cdm.specimen where specimen_concept_id = 0 group by specimen_source_value                    
  union
  select 'specimen' as table_name, 'unit_source_value' as column_name, unit_source_value as source_value, COUNT(*) as cnt from cdm.specimen where unit_concept_id = 0 group by unit_source_value                    
  union
  select 'specimen' as table_name, 'anatomic_site_source_value' as column_name, anatomic_site_source_value as source_value, COUNT(*) as cnt from cdm.specimen where anatomic_site_concept_id = 0 group by anatomic_site_source_value                    
  union
  select 'specimen' as table_name, 'disease_status_source_value' as column_name, disease_status_source_value as source_value, COUNT(*) as cnt from cdm.specimen where disease_status_concept_id = 0 group by disease_status_source_value                    
  union
  select 'visit_occurrence' as table_name, 'visit_source_value' as column_name, visit_source_value as source_value, COUNT(*) as cnt from cdm.visit_occurrence where visit_concept_id = 0 group by visit_source_value
  union
	select 'visit_occurrence' as table_name, 'admitted_from_source_value' as column_name, admitted_from_source_value as source_value, COUNT(*) as cnt from cdm.visit_occurrence where  admitted_from_concept_id = 0 group by admitted_from_source_value
  union
  select 'visit_occurrence' as table_name, 'discharged_to_source_value' as column_name, discharged_to_source_value as source_value, COUNT(*) as cnt from cdm.visit_occurrence where discharged_to_concept_id = 0 group by discharged_to_source_value
  union
  select 'device_exposure' as table_name, 'device_source_value' as column_name, device_source_value as source_value, COUNT(*) as cnt from cdm.device_exposure where device_concept_id = 0 group by device_source_value
  union
  select 'death' as table_name, 'cause_source_value' as column_name, cause_source_value as source_value, COUNT(*) as cnt from cdm.death where cause_concept_id = 0 group by cause_source_value
) a
where cnt >= 1 
;


-- ---- analyses/2000.sql ----
-- 2000	patients with at least 1 Dx and 1 Rx
CREATE TABLE scratch.tmpach_2000
 AS
SELECT
2000 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	CAST(d.cnt AS BIGINT) AS count_value
FROM
(
SELECT COUNT(*) cnt
FROM (
  SELECT DISTINCT person_id
  FROM (
    SELECT
      co.person_id
    FROM
      cdm.condition_occurrence co
    JOIN
      cdm.observation_period op
    ON
      co.person_id = op.person_id
    AND
      co.condition_start_date >= op.observation_period_start_date
    AND
      co.condition_start_date <= op.observation_period_end_date
    ) a
	INTERSECT
	SELECT DISTINCT person_id
  FROM (
    SELECT
      de.person_id
    FROM
      cdm.drug_exposure de
    JOIN
      cdm.observation_period op
    ON
      de.person_id = op.person_id
    AND
      de.drug_exposure_start_date >= op.observation_period_start_date
    AND
      de.drug_exposure_start_date <= op.observation_period_end_date
    ) b
	) c
) d;


-- ---- analyses/2001.sql ----
-- 2001	patients with at least 1 Dx and 1 Proc
CREATE TABLE scratch.tmpach_2001
 AS
SELECT
2001 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	CAST(d.cnt AS BIGINT) AS count_value
FROM
(
SELECT COUNT(*) cnt
FROM (
  SELECT DISTINCT person_id
	FROM (
    SELECT
      co.person_id
    FROM
      cdm.condition_occurrence co
    JOIN
      cdm.observation_period op
    ON
      co.person_id = op.person_id
    AND
      co.condition_start_date >= op.observation_period_start_date
    AND
      co.condition_start_date <= op.observation_period_end_date
  ) a
	INTERSECT
	SELECT DISTINCT person_id
	FROM (
    SELECT
      po.person_id
    FROM
      cdm.procedure_occurrence po
    JOIN
      cdm.observation_period op
    ON
      po.person_id = op.person_id
    AND
      po.procedure_date >= op.observation_period_start_date
    AND
      po.procedure_date <= op.observation_period_end_date
    ) b
	) c
) d;


-- ---- analyses/2002.sql ----
-- 2002	patients with at least 1 Mes and 1 Dx and 1 Rx
CREATE TABLE scratch.tmpach_2002
 AS
SELECT
2002 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	CAST(e.cnt AS BIGINT) AS count_value
FROM
(
SELECT COUNT(*) cnt
FROM (
	SELECT DISTINCT person_id
	FROM (
    SELECT
      m.person_id
    FROM
      cdm.measurement m
    JOIN
      cdm.observation_period op
    ON
      m.person_id = op.person_id
    AND
      m.measurement_date >= op.observation_period_start_date
    AND
      m.measurement_date <= op.observation_period_end_date
    ) a
	INTERSECT
	SELECT DISTINCT person_id
	FROM (
    SELECT
      co.person_id
    FROM
      cdm.condition_occurrence co
    JOIN
      cdm.observation_period op
    ON
      co.person_id = op.person_id
    AND
      co.condition_start_date >= op.observation_period_start_date
    AND
      co.condition_start_date <= op.observation_period_end_date
    ) b
	INTERSECT
	SELECT DISTINCT person_id
	FROM (
    SELECT
      de.person_id
    FROM
      cdm.drug_exposure de
    JOIN
      cdm.observation_period op
    ON
      de.person_id = op.person_id
    AND
      de.drug_exposure_start_date >= op.observation_period_start_date
    AND
      de.drug_exposure_start_date <= op.observation_period_end_date
    ) c
	) d
) e;


-- ---- analyses/2003.sql ----
-- 2003	Patients with at least one visit
-- this analysis is in fact redundant, since it is possible to get it via
-- dist analysis 203 and query select count_value from achilles_results_dist where analysis_id = 203;
CREATE TABLE scratch.tmpach_2003
 AS
SELECT
2003 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(DISTINCT vo.person_id) AS count_value
FROM
cdm.visit_occurrence vo
JOIN 
	cdm.observation_period op 
ON 
	vo.person_id = op.person_id
AND 
	vo.visit_start_date >= op.observation_period_start_date
AND 
	vo.visit_start_date <= op.observation_period_end_date;


-- ---- analyses/2004.sql ----
-- Analysis 2004: Number of distinct patients that overlap between specific domains
-- Bit String Breakdown:   1) Condition Occurrence 2) Drug Exposure 3) Device Exposure 4) Measurement 5) Death 6) Procedure Occurrence 7) Observation
CREATE TEMP TABLE conoc 
AS
SELECT
distinct person_id 
FROM
cdm.condition_occurrence;
ANALYZE conoc ;
CREATE TEMP TABLE drexp 
AS
SELECT
distinct person_id 
FROM
cdm.drug_exposure;
ANALYZE drexp ;
CREATE TEMP TABLE dvexp 
AS
SELECT
distinct person_id 
FROM
cdm.device_exposure;
ANALYZE dvexp ;
CREATE TEMP TABLE msmt 
AS
SELECT
distinct person_id 
FROM
cdm.measurement;
ANALYZE msmt ;
CREATE TEMP TABLE death 
AS
SELECT
distinct person_id 
FROM
cdm.death;
ANALYZE death ;
CREATE TEMP TABLE prococ 
AS
SELECT
distinct person_id 
FROM
cdm.procedure_occurrence;
ANALYZE prococ ;
CREATE TEMP TABLE obs 
AS
SELECT
distinct person_id 
FROM
cdm.observation;
ANALYZE obs ;
CREATE TABLE scratch.tmpach_2004 
AS
WITH rawData  AS (
select 2004 as analysis_id,
       CAST('0000001' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0000010' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0000011' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0000100' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from death) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0000101' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from death intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0000110' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from death intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0000111' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from death intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0001000' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from msmt) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0001001' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from msmt intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0001010' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from msmt intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0001011' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from msmt intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0001100' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from msmt intersect select person_id from death) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0001101' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from msmt intersect select person_id from death intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0001110' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from msmt intersect select person_id from death intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0001111' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from msmt intersect select person_id from death intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0010000' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from dvexp) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0010001' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from dvexp intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0010010' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from dvexp intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0010011' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from dvexp intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0010100' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from dvexp intersect select person_id from death) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0010101' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from dvexp intersect select person_id from death intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0010110' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from dvexp intersect select person_id from death intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0010111' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from dvexp intersect select person_id from death intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0011000' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from dvexp intersect select person_id from msmt) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0011001' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from dvexp intersect select person_id from msmt intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0011010' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from dvexp intersect select person_id from msmt intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0011011' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from dvexp intersect select person_id from msmt intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0011100' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from dvexp intersect select person_id from msmt intersect select person_id from death) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0011101' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from dvexp intersect select person_id from msmt intersect select person_id from death intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0011110' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from dvexp intersect select person_id from msmt intersect select person_id from death intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0011111' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from dvexp intersect select person_id from msmt intersect select person_id from death intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0100000' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0100001' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0100010' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0100011' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0100100' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from death) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0100101' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from death intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0100110' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from death intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0100111' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from death intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0101000' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from msmt) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0101001' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from msmt intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0101010' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from msmt intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0101011' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from msmt intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0101100' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from msmt intersect select person_id from death) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0101101' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from msmt intersect select person_id from death intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0101110' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from msmt intersect select person_id from death intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0101111' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from msmt intersect select person_id from death intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0110000' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from dvexp) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0110001' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from dvexp intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0110010' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from dvexp intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0110011' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from dvexp intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0110100' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from dvexp intersect select person_id from death) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0110101' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from dvexp intersect select person_id from death intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0110110' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from dvexp intersect select person_id from death intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0110111' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from dvexp intersect select person_id from death intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0111000' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from dvexp intersect select person_id from msmt) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0111001' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from dvexp intersect select person_id from msmt intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0111010' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from dvexp intersect select person_id from msmt intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0111011' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from dvexp intersect select person_id from msmt intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0111100' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from dvexp intersect select person_id from msmt intersect select person_id from death) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0111101' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from dvexp intersect select person_id from msmt intersect select person_id from death intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0111110' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from dvexp intersect select person_id from msmt intersect select person_id from death intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('0111111' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from drexp intersect select person_id from dvexp intersect select person_id from msmt intersect select person_id from death intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1000000' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1000001' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1000010' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1000011' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1000100' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from death) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1000101' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from death intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1000110' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from death intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1000111' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from death intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1001000' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from msmt) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1001001' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from msmt intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1001010' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from msmt intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1001011' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from msmt intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1001100' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from msmt intersect select person_id from death) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1001101' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from msmt intersect select person_id from death intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1001110' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from msmt intersect select person_id from death intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1001111' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from msmt intersect select person_id from death intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1010000' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from dvexp) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1010001' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from dvexp intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1010010' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from dvexp intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1010011' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from dvexp intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1010100' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from dvexp intersect select person_id from death) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1010101' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from dvexp intersect select person_id from death intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1010110' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from dvexp intersect select person_id from death intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1010111' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from dvexp intersect select person_id from death intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1011000' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from dvexp intersect select person_id from msmt) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1011001' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from dvexp intersect select person_id from msmt intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1011010' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from dvexp intersect select person_id from msmt intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1011011' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from dvexp intersect select person_id from msmt intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1011100' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from dvexp intersect select person_id from msmt intersect select person_id from death) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1011101' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from dvexp intersect select person_id from msmt intersect select person_id from death intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1011110' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from dvexp intersect select person_id from msmt intersect select person_id from death intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1011111' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from dvexp intersect select person_id from msmt intersect select person_id from death intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1100000' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1100001' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1100010' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1100011' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1100100' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from death) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1100101' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from death intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1100110' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from death intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1100111' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from death intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1101000' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from msmt) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1101001' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from msmt intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1101010' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from msmt intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1101011' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from msmt intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1101100' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from msmt intersect select person_id from death) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1101101' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from msmt intersect select person_id from death intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1101110' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from msmt intersect select person_id from death intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1101111' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from msmt intersect select person_id from death intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1110000' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from dvexp) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1110001' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from dvexp intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1110010' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from dvexp intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1110011' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from dvexp intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1110100' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from dvexp intersect select person_id from death) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1110101' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from dvexp intersect select person_id from death intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1110110' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from dvexp intersect select person_id from death intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1110111' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from dvexp intersect select person_id from death intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1111000' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from dvexp intersect select person_id from msmt) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1111001' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from dvexp intersect select person_id from msmt intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1111010' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from dvexp intersect select person_id from msmt intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1111011' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from dvexp intersect select person_id from msmt intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1111100' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from dvexp intersect select person_id from msmt intersect select person_id from death) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1111101' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from dvexp intersect select person_id from msmt intersect select person_id from death intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1111110' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from dvexp intersect select person_id from msmt intersect select person_id from death intersect select person_id from prococ) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) totalPersonsDb UNION ALL
select 2004 as analysis_id,
       CAST('1111111' AS VARCHAR(255)) as stratum_1,
       cast((1.0 * personIntersection.count_value / totalPersonsDb.totalPersons) as varchar(255)) as stratum_2,
       CAST(NULL AS VARCHAR(255)) as stratum_3,
       CAST(NULL AS VARCHAR(255)) as stratum_4,
       CAST(NULL AS VARCHAR(255)) as stratum_5,
       personIntersection.count_value
      from
      (select count(*) as count_value from(select person_id from conoc intersect select person_id from drexp intersect select person_id from dvexp intersect select person_id from msmt intersect select person_id from death intersect select person_id from prococ intersect select person_id from obs) subquery) personIntersection,
  (select count(distinct(person_id)) as totalPersons from cdm.person) as totalPersonsDb)  SELECT
* 
FROM
rawData;
drop table conoc;
drop table drexp;
drop table dvexp;
drop table msmt;
drop table death;
drop table prococ;
drop table obs;


-- ---- analyses/2100.sql ----
-- 2100	Number of persons with at least one device exposure , by device_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_2100
 AS
SELECT
2100 AS analysis_id,
	CAST(de.device_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(DISTINCT de.person_id) AS count_value
FROM
cdm.device_exposure de
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.device_exposure_start_date >= op.observation_period_start_date
AND 
	de.device_exposure_start_date <= op.observation_period_end_date		
GROUP BY 
	de.device_concept_id;


-- ---- analyses/2101.sql ----
-- 2101	Number of device exposure  records, by device_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_2101
 AS
SELECT
2101 AS analysis_id,
	CAST(de.device_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(de.person_id) AS count_value
FROM
cdm.device_exposure de
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.device_exposure_start_date >= op.observation_period_start_date
AND 
	de.device_exposure_start_date <= op.observation_period_end_date		
GROUP BY 
	de.device_concept_id;


-- ---- analyses/2102.sql ----
-- 2102	Number of persons by device by  start month, by device_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_2102
AS
WITH rawData  AS (
SELECT 
	de.device_concept_id AS stratum_1,
	EXTRACT(YEAR FROM de.device_exposure_start_date) * 100 + EXTRACT(MONTH FROM de.device_exposure_start_date) AS stratum_2,
	COUNT(DISTINCT de.person_id) AS count_value
FROM 
	cdm.device_exposure de
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.device_exposure_start_date >= op.observation_period_start_date
AND 
	de.device_exposure_start_date <= op.observation_period_end_date		
GROUP BY 
	de.device_concept_id,
	EXTRACT(YEAR FROM de.device_exposure_start_date) * 100 + EXTRACT(MONTH FROM de.device_exposure_start_date)
)
 SELECT
2102 AS analysis_id,
  CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
  CAST(stratum_2 AS VARCHAR(255)) AS stratum_2,
  CAST(NULL AS VARCHAR(255)) AS stratum_3,
  CAST(NULL AS VARCHAR(255)) AS stratum_4,
  CAST(NULL AS VARCHAR(255)) AS stratum_5,
  count_value
FROM
rawData;


-- ---- analyses/2104.sql ----
-- 2104	Number of persons with at least one device occurrence, by device_concept_id by calendar year by gender by age decile
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_2104
AS
WITH rawData  AS (
SELECT 
	de.device_concept_id AS stratum_1,
	EXTRACT(YEAR FROM de.device_exposure_start_date) AS stratum_2,
	p.gender_concept_id AS stratum_3,
	FLOOR((EXTRACT(YEAR FROM de.device_exposure_start_date) - p.year_of_birth) / 10) AS stratum_4,
	COUNT(DISTINCT p.person_id) AS count_value
FROM 
	cdm.person p
JOIN 
	cdm.device_exposure de 
ON 
	p.person_id = de.person_id
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.device_exposure_start_date >= op.observation_period_start_date
AND 
	de.device_exposure_start_date <= op.observation_period_end_date		
GROUP BY 
	de.device_concept_id,
	EXTRACT(YEAR FROM de.device_exposure_start_date),
	p.gender_concept_id,
	FLOOR((EXTRACT(YEAR FROM de.device_exposure_start_date) - p.year_of_birth) / 10)
)
 SELECT
2104 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(stratum_2 AS VARCHAR(255)) AS stratum_2,
	CAST(stratum_3 AS VARCHAR(255)) AS stratum_3,
	CAST(stratum_4 AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/2105.sql ----
-- 2105	Number of exposure records by device_concept_id by device_type_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_2105
 AS
SELECT
2105 AS analysis_id,
	CAST(de.device_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(de.device_type_concept_id AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(de.person_id) AS count_value
FROM
cdm.device_exposure de
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.device_exposure_start_date >= op.observation_period_start_date
AND 
	de.device_exposure_start_date <= op.observation_period_end_date		
GROUP BY 
	de.device_concept_id,
	de.device_type_concept_id;


-- ---- analyses/2106.sql ----
-- 2106	Distribution of age by device_concept_id
--HINT DISTRIBUTE_ON_KEY(subject_id)
CREATE TEMP TABLE rawData_2106
AS
SELECT
o.device_concept_id AS subject_id,
	p.gender_concept_id,
	o.device_exposure_start_year - p.year_of_birth AS count_value
FROM
cdm.person p
JOIN (
	SELECT 
		d.person_id,
		d.device_concept_id,
		MIN(EXTRACT(YEAR FROM d.device_exposure_start_date)) AS device_exposure_start_year
	FROM 
		cdm.device_exposure d
	JOIN 
		cdm.observation_period op 
	ON 
		d.person_id = op.person_id
	AND 
		d.device_exposure_start_date >= op.observation_period_start_date
	AND 
		d.device_exposure_start_date <= op.observation_period_end_date		
	GROUP BY 
		d.person_id,
		d.device_concept_id
	) o
ON 
	p.person_id = o.person_id
;
ANALYZE rawData_2106
;
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TEMP TABLE tempResults_2106
AS
WITH overallStats (stratum1_id, stratum2_id, avg_value, stdev_value, min_value, max_value, total)  AS (
  select subject_id as stratum1_id,
    gender_concept_id as stratum2_id,
    CAST(avg(1.0 * count_value) AS NUMERIC) as avg_value,
    CAST(STDDEV(count_value) AS NUMERIC) as stdev_value,
    min(count_value) as min_value,
    max(count_value) as max_value,
    COUNT(*) as total
  FROM rawData_2106
	group by subject_id, gender_concept_id
),
statsView (stratum1_id, stratum2_id, count_value, total, rn) as
(
  select subject_id as stratum1_id, gender_concept_id as stratum2_id, count_value, COUNT(*) as total, row_number() over (partition by subject_id, gender_concept_id order by count_value) as rn
  FROM rawData_2106
  group by subject_id, gender_concept_id, count_value
),
priorStats (stratum1_id, stratum2_id, count_value, total, accumulated) as
(
  select s.stratum1_id, s.stratum2_id, s.count_value, s.total, sum(p.total) as accumulated
  from statsView s
  join statsView p on s.stratum1_id = p.stratum1_id and s.stratum2_id = p.stratum2_id and p.rn <= s.rn
  group by s.stratum1_id, s.stratum2_id, s.count_value, s.total, s.rn
)
 SELECT
2106 as analysis_id,
  CAST(o.stratum1_id AS VARCHAR(255)) AS stratum1_id,
  CAST(o.stratum2_id AS VARCHAR(255)) AS stratum2_id,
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
FROM
priorStats p
join overallStats o on p.stratum1_id = o.stratum1_id and p.stratum2_id = o.stratum2_id 
GROUP BY o.stratum1_id, o.stratum2_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
ANALYZE tempResults_2106
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_2106
 AS
SELECT
analysis_id, stratum1_id as stratum_1, stratum2_id as stratum_2, 
cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
count_value, min_value, max_value, avg_value, stdev_value, median_value, p10_value, p25_value, p75_value, p90_value
FROM
tempResults_2106
;
truncate table rawData_2106;
drop table rawData_2106;
truncate table tempResults_2106;
drop table tempResults_2106;


-- ---- analyses/2110.sql ----
-- 2110	Number of device exposure records outside a valid observation period
CREATE TABLE scratch.tmpach_2110
 AS
SELECT
2110 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.device_exposure de
LEFT JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.device_exposure_start_date >= op.observation_period_start_date
AND 
	de.device_exposure_start_date <= op.observation_period_end_date		
WHERE
	op.person_id IS NULL
;


-- ---- analyses/2120.sql ----
-- 2120	Number of device exposure records by device exposure start month
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_2120
AS
WITH rawData  AS (
SELECT 
	EXTRACT(YEAR FROM de.device_exposure_start_date) * 100 + EXTRACT(MONTH FROM de.device_exposure_start_date) AS stratum_1,
	COUNT(de.person_id) AS count_value
FROM 
	cdm.device_exposure de
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.device_exposure_start_date >= op.observation_period_start_date
AND 
	de.device_exposure_start_date <= op.observation_period_end_date	
GROUP BY 
	EXTRACT(YEAR FROM de.device_exposure_start_date)*100 + EXTRACT(MONTH FROM de.device_exposure_start_date)
)
 SELECT
2120 AS analysis_id,
	CAST(stratum_1 AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	count_value
FROM
rawData;


-- ---- analyses/2125.sql ----
-- 2125	Number of device_exposure records, by device_source_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_2125
 AS
SELECT
2125 AS analysis_id,
	CAST(de.device_source_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.device_exposure de
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.device_exposure_start_date >= op.observation_period_start_date
AND 
	de.device_exposure_start_date <= op.observation_period_end_date		
GROUP BY 
	de.device_source_concept_id;


-- ---- analyses/2130.sql ----
-- 2130	Number of device exposure records inside a valid observation period
CREATE TABLE scratch.tmpach_2130
 AS
SELECT
2130 AS analysis_id,
	CAST(NULL AS VARCHAR(255)) AS stratum_1,
	CAST(NULL AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	COUNT(*) AS count_value
FROM
cdm.device_exposure de
JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.device_exposure_start_date >= op.observation_period_start_date
AND 
	de.device_exposure_start_date <= op.observation_period_end_date		
;


-- ---- analyses/2131.sql ----
-- 2131	Proportion of people with at least one device_exposure record outside a valid observation period
--
-- stratum_1:   Proportion
-- stratum_2:   Number of people with a record outside a valid observation period (numerator)
-- stratum_3:   Number of people in device_exposure (denominator)
-- count_value: Flag (0 or 1) indicating whether any such records exist
--
CREATE TABLE scratch.tmpach_2131
AS
WITH op_outside  AS (
SELECT 
	COUNT(DISTINCT de.person_id) AS person_count
FROM 
	cdm.device_exposure de
LEFT JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.device_exposure_start_date >= op.observation_period_start_date
AND 
	de.device_exposure_start_date <= op.observation_period_end_date
WHERE
	op.person_id IS NULL
), de_total AS (
SELECT
	COUNT(DISTINCT person_id) person_count
FROM
	cdm.device_exposure
)
 SELECT
2131 AS analysis_id,
	CASE WHEN det.person_count != 0 THEN
		CAST(CAST(1.0*op.person_count/det.person_count AS NUMERIC) AS VARCHAR(255)) 
	ELSE
		CAST(NULL AS VARCHAR(255)) 
	END AS stratum_1, 
	CAST(op.person_count AS VARCHAR(255)) AS stratum_2,
	CAST(det.person_count AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SIGN(op.person_count) AS count_value
FROM
op_outside op
CROSS JOIN 
	de_total det
;


-- ---- analyses/2132.sql ----
-- 2132	Proportion of device_exposure records outside a valid observation period
--
-- stratum_1:   Proportion
-- stratum_2:   Number of device_exposure records outside a valid observation period (numerator)
-- stratum_3:   Number of device_exposure records (denominator)
-- count_value: Flag (0 or 1) indicating whether any such records exist
--
CREATE TABLE scratch.tmpach_2132
AS
WITH op_outside  AS (
SELECT 
	COUNT(*) AS record_count
FROM 
	cdm.device_exposure de
LEFT JOIN 
	cdm.observation_period op 
ON 
	de.person_id = op.person_id
AND 
	de.device_exposure_start_date >= op.observation_period_start_date
AND 
	de.device_exposure_start_date <= op.observation_period_end_date
WHERE
	op.person_id IS NULL
), de_total AS (
SELECT
	COUNT(*) record_count
FROM
	cdm.device_exposure
)
 SELECT
2132 AS analysis_id,
	CASE WHEN det.record_count != 0 THEN
		CAST(CAST(1.0*op.record_count/det.record_count AS NUMERIC) AS VARCHAR(255)) 
	ELSE 
		CAST(NULL AS VARCHAR(255))
	END AS stratum_1, 
	CAST(op.record_count AS VARCHAR(255)) AS stratum_2,
	CAST(det.record_count AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SIGN(op.record_count) AS count_value
FROM
op_outside op
CROSS JOIN 
	de_total det
;


-- ---- analyses/2191.sql ----
-- 2191	Number of total persons that have at least x measurements
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_2191
 AS
SELECT
2191 AS analysis_id,
	CAST(d.device_concept_id AS VARCHAR(255)) AS stratum_1,
	CAST(d.device_count AS VARCHAR(255)) AS stratum_2,
	CAST(NULL AS VARCHAR(255)) AS stratum_3,
	CAST(NULL AS VARCHAR(255)) AS stratum_4,
	CAST(NULL AS VARCHAR(255)) AS stratum_5,
	SUM(COUNT(d.person_id)) OVER (PARTITION BY d.device_concept_id ORDER BY d.device_count DESC) AS count_value
FROM
(
	SELECT 
		d.device_concept_id,
		COUNT(d.device_exposure_id) AS device_count,
		d.person_id
	FROM 
		cdm.device_exposure d
	JOIN 
		cdm.observation_period op 
	ON 
		d.person_id = op.person_id
	AND 
		d.device_exposure_start_date >= op.observation_period_start_date
	AND 
		d.device_exposure_start_date <= op.observation_period_end_date		
	GROUP BY 
		d.person_id,
		d.device_concept_id
	) d
GROUP BY 
	d.device_concept_id,
	d.device_count;


-- ---- analyses/2200.sql ----
-- 2200	Number of persons with at least one note , by note_type_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_2200
 AS
SELECT
2200 as analysis_id, 
	CAST(m.note_type_CONCEPT_ID AS VARCHAR(255)) as stratum_1,
	cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(distinct m.PERSON_ID) as count_value
FROM
cdm.note m
group by m.note_type_CONCEPT_ID
;


-- ---- analyses/2201.sql ----
-- 2201	Number of note records, by note_type_concept_id
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_2201
 AS
SELECT
2201 as analysis_id, 
    CAST(m.note_type_CONCEPT_ID AS VARCHAR(255)) as stratum_1,
	cast(null as varchar(255)) as stratum_2, cast(null as varchar(255)) as stratum_3, cast(null as varchar(255)) as stratum_4, cast(null as varchar(255)) as stratum_5,
	COUNT(m.PERSON_ID) as count_value
FROM
cdm.note m
group by m.note_type_CONCEPT_ID
;


-- ---- analyses/achilles_analysis_ddl.sql ----
-- DDL FOR THE ACHILLES_ANALYSIS TABLE
DROP TABLE IF EXISTS results.achilles_analysis;
CREATE TABLE results.achilles_analysis (
	analysis_id     INTEGER,
	analysis_name   VARCHAR(255),
	stratum_1_name  VARCHAR(255),
	stratum_2_name  VARCHAR(255),
	stratum_3_name  VARCHAR(255),
	stratum_4_name  VARCHAR(255),
	stratum_5_name  VARCHAR(255),
	is_default      INTEGER,
	category        VARCHAR(255)
);


-- ---- analyses/achilles_performance_ddl.sql ----
-- DDL FOR THE ACHILLES_ANALYSIS TABLE
DROP TABLE IF EXISTS results.achilles_performance;
CREATE TABLE results.achilles_performance (
	analysis_id     INTEGER,
	elapsed_seconds   NUMERIC,
	start_time   NUMERIC,
	end_time  NUMERIC
);

-- ---- analyses/cost_distribution_template.sql ----
-- overallStats
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TABLE scratch.tmpach_overallStats_1
 AS
SELECT
subject_id as stratum1_id, 
  CAST(avg(1.0 * @costColumn) AS NUMERIC) as avg_value,
  CAST(STDDEV(@costColumn) AS NUMERIC) as stdev_value,
  min(@costColumn) as min_value,
  max(@costColumn) as max_value,
  COUNT(*) as total
FROM
scratch.tmpach_@domainId_cost_raw
where @costColumn is not null
group by subject_id
;
-- statsView
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TABLE scratch.tmpach_statsView_1
 AS
SELECT
subject_id as stratum1_id, 
	@costColumn as count_value, 
  COUNT(*) as total, 
	row_number() over (partition by subject_id order by @costColumn) as rn
FROM
scratch.tmpach_@domainId_cost_raw
group by subject_id, @costColumn
;
-- priorStats
--HINT DISTRIBUTE_ON_KEY(stratum1_id)
CREATE TABLE scratch.tmpach_priorStats_1
 AS
SELECT
s.stratum1_id, 
  s.count_value, 
  s.total, 
  sum(p.total) as accumulated
FROM
scratch.tmpach_statsView_1 s 
join scratch.tmpach_statsView_1 p
  on s.stratum1_id = p.stratum1_id and p.rn <= s.rn
group by s.stratum1_id, s.count_value, s.total, s.rn
;
--HINT DISTRIBUTE_ON_KEY(stratum_1)
CREATE TABLE scratch.tmpach_dist_1
 AS
SELECT
1 as analysis_id,
	CAST(p.stratum1_id AS VARCHAR(255)) as stratum_1,
	cast(null as varchar(255)) as stratum_2,
	cast(null as varchar(255)) as stratum_3,
	cast(null as varchar(255)) as stratum_4,
	cast(null as varchar(255)) as stratum_5,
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
FROM
scratch.tmpach_priorStats_1 p 
join scratch.tmpach_overallStats_1 o on p.stratum1_id = o.stratum1_id
group by p.stratum1_id, o.total, o.min_value, o.max_value, o.avg_value, o.stdev_value
;
truncate table scratch.tmpach_overallStats_1;
drop table scratch.tmpach_overallStats_1;
truncate table scratch.tmpach_statsView_1;
drop table scratch.tmpach_statsView_1;
truncate table scratch.tmpach_priorStats_1;
drop table scratch.tmpach_priorStats_1;


-- ---- analyses/create_analysis_table.sql ----
DROP TABLE IF EXISTS results.achilles_analysis;
CREATE TABLE results.achilles_analysis
AS
WITH cte_analyses
 AS (
  @analysesSqls
)
 SELECT
analysis_id,
	analysis_name,
	stratum_1_name,
	stratum_2_name,
	stratum_3_name,
	stratum_4_name,
	stratum_5_name,
	is_default,
	category
FROM
cte_analyses;


-- ---- analyses/create_result_concept_table.sql ----
DROP TABLE IF EXISTS results.achilles_result_concept_count;
CREATE TABLE results.achilles_result_concept_count
AS
WITH concepts  AS (
      SELECT
        CAST(ancestor_concept_id AS VARCHAR)   ancestor_id,
        CAST(descendant_concept_id AS VARCHAR) descendant_id
      FROM @vocabDatabaseSchema.concept_ancestor ca
      UNION
      SELECT
        CAST(concept_id AS VARCHAR) ancestor_id,
        CAST(concept_id AS VARCHAR) descendant_id
      FROM @vocabDatabaseSchema.concept c
  ), counts AS (
  SELECT stratum_1 concept_id, MAX (count_value) agg_count_value
  FROM results.achilles_results
  WHERE analysis_id IN (2, 4, 5, 201, 225, 301, 325, 401, 425, 501, 505, 525, 601, 625, 701, 725, 801, 825,
  826, 827, 901, 1001, 1201, 1425, 1801, 1825, 1826, 1827, 2101, 2125, 2301)
  GROUP BY stratum_1
  UNION
  SELECT stratum_2 AS concept_id, SUM (count_value) AS agg_count_value
  FROM results.achilles_results
  WHERE analysis_id IN (405, 605, 705, 805, 807, 1805, 1807, 2105)
  GROUP BY stratum_2
  )
 SELECT
@fieldNames
FROM
(
  SELECT
    concepts.ancestor_id               concept_id,
    COALESCE(max(c1.agg_count_value),0) record_count,
    COALESCE(sum(c2.agg_count_value),0) descendant_record_count
  FROM concepts
    LEFT JOIN counts c1 ON concepts.ancestor_id = c1.concept_id
    LEFT JOIN counts c2 ON concepts.descendant_id = c2.concept_id
  GROUP BY concepts.ancestor_id
) Q
;


-- ---- analyses/merge_achilles_tables.sql ----
  DROP TABLE IF EXISTS results.achilles_@detailType;
--HINT DISTRIBUTE_ON_KEY(analysis_id)
CREATE TABLE results.achilles_@detailType
 AS
SELECT
@fieldNames
FROM
(
  @detailSqls
) Q
  where count_value > @smallCellCount
;


-- ---- analyses/raw_cost_template.sql ----
DROP TABLE IF EXISTS scratch.tmpach_@domainId_cost_raw;
  --HINT DISTRIBUTE_ON_KEY(cost_event_id) 
  CREATE TABLE scratch.tmpach_@domainId_rawCost
   AS
SELECT
cost_event_id,
    @costColumns
FROM
cdm.cost
  where cost_domain_id = '@domainId'
  ;
--HINT DISTRIBUTE_ON_KEY(subject_id) 
CREATE TABLE scratch.tmpach_@domainId_cost_raw
 AS
SELECT
B.@domainId_concept_id as subject_id,
  @costColumns
FROM
scratch.tmpach_@domainId_rawCost A
join cdm.@domainTable B 
  on A.cost_event_id = B.@domainTable_id and B.@domainId_concept_id <> 0
;
truncate table scratch.tmpach_@domainId_rawCost;
drop table scratch.tmpach_@domainId_rawCost;


-- ============================================================
-- SECTION: export (109 files)
-- ============================================================

-- ---- export/condition/sqlAgeAtFirstDiagnosis.sql ----
  select c1.concept_id as concept_id,
    c2.concept_name as category,
  	ard1.min_value as min_value,
  	ard1.p10_value as p10_value,
  	ard1.p25_value as p25_value,
  	ard1.median_value as median_value,
  	ard1.p75_value as p75_value,
  	ard1.p90_value as p90_value,
  	ard1.max_value as max_value
  from (
    select cast(stratum_1 as bigint) stratum_1, cast(stratum_2 as bigint) stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value
    FROM results.achilles_results_dist
    where analysis_id = 406
    GROUP BY analysis_id, stratum_1, stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value 
  ) ard1
	inner join @vocab_database_schema.concept c1 on ard1.stratum_1 = c1.concept_id
	inner join @vocab_database_schema.concept c2 on ard1.stratum_2 = c2.concept_id


-- ---- export/condition/sqlConditionTable.sql ----
select concept.concept_id,
	concept.concept_name,
  	ar1.count_value as num_persons, 
	ROUND(CAST(1.0*ar1.count_value / denom.count_value AS NUMERIC),5) as percent_persons,
	ROUND(CAST(1.0*ar2.count_value / ar1.count_value AS NUMERIC),5) as records_per_person
from 
	(select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 400 GROUP BY analysis_id, stratum_1, count_value) ar1
	inner join
	(select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 401 GROUP BY analysis_id, stratum_1, count_value) ar2
	on ar1.stratum_1 = ar2.stratum_1
	inner join
	(
		select concept_id, concept_name
		from @vocab_database_schema.concept
		where domain_id = 'Condition'
	) concept
	on concept.concept_id = ar1.stratum_1 and concept.concept_id = ar2.stratum_1,
	(select count_value from results.achilles_results where analysis_id = 1) denom
order by ar1.count_value desc


-- ---- export/condition/sqlConditionTreemap.sql ----
select   concept_hierarchy.concept_id,
  concat(COALESCE(concept_hierarchy.soc_concept_name,'NA'), 
  '||', COALESCE(concept_hierarchy.hlgt_concept_name,'NA'),
  '||', COALESCE(concept_hierarchy.hlt_concept_name,'NA'),
  '||', COALESCE(concept_hierarchy.pt_concept_name,'NA'),
  '||', COALESCE(concept_hierarchy.snomed_concept_name,'NA')) as concept_path,
  ar1.count_value as num_persons, 
	ROUND(CAST(1.0*ar1.count_value / denom.count_value AS NUMERIC),5) as percent_persons,
	ROUND(CAST(1.0*ar2.count_value / ar1.count_value AS NUMERIC),5) as records_per_person
from (select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 400 GROUP BY analysis_id, stratum_1, count_value) ar1
	inner join
	(select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 401 GROUP BY analysis_id, stratum_1, count_value) ar2
	on ar1.stratum_1 = ar2.stratum_1
	inner join
	(
		select snomed.concept_id, 
			snomed.concept_name as snomed_concept_name,
			pt_to_hlt.pt_concept_name,
			hlt_to_hlgt.hlt_concept_name,
			hlgt_to_soc.hlgt_concept_name,
			soc.concept_name as soc_concept_name
		from	
		(
			select concept_id, concept_name
			from @vocab_database_schema.concept
			where domain_id = 'Condition'
		) snomed
		left join
			(select c1.concept_id as snomed_concept_id, max(c2.concept_id) as pt_concept_id
			from
			@vocab_database_schema.concept c1
			inner join 
			@vocab_database_schema.concept_ancestor ca1
			on c1.concept_id = ca1.descendant_concept_id
			and c1.domain_id = 'Condition'
			and ca1.min_levels_of_separation = 1
			inner join 
			@vocab_database_schema.concept c2
			on ca1.ancestor_concept_id = c2.concept_id
			and c2.vocabulary_id = 'MedDRA'
			group by c1.concept_id
			) snomed_to_pt
		on snomed.concept_id = snomed_to_pt.snomed_concept_id
		left join
			(select c1.concept_id as pt_concept_id, c1.concept_name as pt_concept_name, max(c2.concept_id) as hlt_concept_id
			from
			@vocab_database_schema.concept c1
			inner join 
			@vocab_database_schema.concept_ancestor ca1
			on c1.concept_id = ca1.descendant_concept_id
			and c1.vocabulary_id = 'MedDRA'
			and ca1.min_levels_of_separation = 1
			inner join 
		  @vocab_database_schema.concept c2
			on ca1.ancestor_concept_id = c2.concept_id
			and c2.vocabulary_id = 'MedDRA'
			group by c1.concept_id, c1.concept_name
			) pt_to_hlt
		on snomed_to_pt.pt_concept_id = pt_to_hlt.pt_concept_id
		left join
			(select c1.concept_id as hlt_concept_id, c1.concept_name as hlt_concept_name, max(c2.concept_id) as hlgt_concept_id
			from
			@vocab_database_schema.concept c1
			inner join 
			@vocab_database_schema.concept_ancestor ca1
			on c1.concept_id = ca1.descendant_concept_id
			and c1.vocabulary_id = 'MedDRA'
			and ca1.min_levels_of_separation = 1
			inner join 
			@vocab_database_schema.concept c2
			on ca1.ancestor_concept_id = c2.concept_id
			and c2.vocabulary_id = 'MedDRA'
			group by c1.concept_id, c1.concept_name
			) hlt_to_hlgt
		on pt_to_hlt.hlt_concept_id = hlt_to_hlgt.hlt_concept_id
		left join
			(select c1.concept_id as hlgt_concept_id, c1.concept_name as hlgt_concept_name, max(c2.concept_id) as soc_concept_id
			from
			@vocab_database_schema.concept c1
			inner join 
			@vocab_database_schema.concept_ancestor ca1
			on c1.concept_id = ca1.descendant_concept_id
			and c1.vocabulary_id = 'MedDRA'
			and ca1.min_levels_of_separation = 1
			inner join 
			@vocab_database_schema.concept c2
			on ca1.ancestor_concept_id = c2.concept_id
			and c2.vocabulary_id = 'MedDRA'
			group by c1.concept_id, c1.concept_name
			) hlgt_to_soc on hlt_to_hlgt.hlgt_concept_id = hlgt_to_soc.hlgt_concept_id
		left join @vocab_database_schema.concept soc
		 on hlgt_to_soc.soc_concept_id = soc.concept_id
	) concept_hierarchy on ar1.stratum_1 = concept_hierarchy.concept_id
	, (select count_value from results.achilles_results where analysis_id = 1) denom
order by ar1.count_value desc


-- ---- export/condition/sqlConditionsByType.sql ----
with summary as (
  select cast(stratum_1 as bigint) condition_concept_id, cast(stratum_2 as bigint) condition_type_concept_id, count_value, sum(count_value) s_count_value
  FROM  results.achilles_results
  where analysis_id = 405
  GROUP BY stratum_1, stratum_2, count_value
)
select s.condition_concept_id, c.concept_name, s.s_count_value as count_value
from summary s
join @vocab_database_schema.concept c on s.condition_type_concept_id = c.concept_id


-- ---- export/condition/sqlPrevalenceByGenderAgeYear.sql ----
SELECT c1.concept_id AS concept_id,
  c1.concept_name as concept_name,
  concat(cast(num_stratum_4 * 10 AS VARCHAR), '-', cast((num_stratum_4 + 1) * 10 - 1 AS VARCHAR)) AS trellis_name, --age decile
	c2.concept_name AS series_name,  --gender
	num_stratum_2 AS x_calendar_year, -- calendar year, note, there could be blanks
	ROUND(CAST(1000 * (1.0 * num_count_value / denom_count_value) AS NUMERIC),5) AS y_prevalence_1000pp --prevalence, per 1000 persons
FROM (
	SELECT num.stratum_1 AS num_stratum_1,
		num.stratum_2 AS num_stratum_2,
		num.stratum_3 AS num_stratum_3,
		num.stratum_4 AS num_stratum_4,
		num.count_value AS num_count_value,
		denom.count_value AS denom_count_value
	FROM (
    SELECT CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, CAST(stratum_3 as bigint) stratum_3, cast(stratum_4 as bigint) stratum_4, count_value
		FROM results.achilles_results
		WHERE analysis_id = 404
			AND stratum_3 IN ('8507', '8532')
		group by stratum_1, stratum_2, stratum_3, stratum_4, count_value
		) num
	INNER JOIN (
    SELECT CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, CAST(stratum_3 as bigint) stratum_3, cast(stratum_4 as bigint) stratum_4, count_value
		FROM results.achilles_results
		WHERE analysis_id = 116
			AND stratum_2 IN ('8507', '8532')
		group by stratum_1, stratum_2, stratum_3, stratum_4, count_value
		) denom
		ON num.stratum_2 = denom.stratum_1
			AND num.stratum_3 = denom.stratum_2
			AND num.stratum_4 = denom.stratum_3
	) tmp
INNER JOIN @vocab_database_schema.concept c1
	ON num_stratum_1 = c1.concept_id
INNER JOIN @vocab_database_schema.concept c2
	ON num_stratum_3 = c2.concept_id
ORDER BY c1.concept_id,
	num_stratum_2


-- ---- export/condition/sqlPrevalenceByMonth.sql ----
  select c1.concept_id as concept_id,  
    c1.concept_name as concept_name,
  	num.stratum_2 as x_calendar_month,   -- calendar year, note, there could be blanks
  	ROUND(CAST(1000*(1.0*num.count_value/denom.count_value) AS NUMERIC),5) as y_prevalence_1000pp  --prevalence, per 1000 persons
  from 
  	(select CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, count_value from results.achilles_results where analysis_id = 402 GROUP BY analysis_id, stratum_1, stratum_2, count_value) num
  	inner join
  	(select CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 117 GROUP BY analysis_id, stratum_1, count_value) denom
  	on num.stratum_2 = denom.stratum_1  --calendar year
  	inner join @vocab_database_schema.concept c1 on num.stratum_1 = c1.concept_id
ORDER BY CAST(num.stratum_2 as BIGINT)


-- ---- export/conditionera/sqlAgeAtFirstDiagnosis.sql ----
select c1.concept_id as concept_id,
	c2.concept_name as category,
	ard1.min_value as min_value,
	ard1.p10_value as p10_value,
	ard1.p25_value as p25_value,
	ard1.median_value as median_value,
	ard1.p75_value as p75_value,
	ard1.p90_value as p90_value,
	ard1.max_value as max_value
from (
  select cast(stratum_1 as bigint) stratum_1, cast(stratum_2 as bigint) stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value
  FROM results.achilles_results_dist
  where analysis_id = 1006 and count_value > 0
  GROUP BY analysis_id, stratum_1, stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value 
) ard1
inner join @vocab_database_schema.concept c1 on ard1.stratum_1 = c1.concept_id
inner join @vocab_database_schema.concept c2 on ard1.stratum_2 = c2.concept_id


-- ---- export/conditionera/sqlConditionEraTable.sql ----
select concept.concept_id,
	concept.concept_name,
  	ar1.count_value as num_persons, 
	ROUND(CAST(1.0*ar1.count_value / denom.count_value AS NUMERIC),5) as percent_persons,
	ROUND(CAST(1.0*ar2.count_value / ar1.count_value AS NUMERIC),5) as records_per_person,
	era.p25_value, era.median_value, era.p75_value
from 
	(select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 1000 GROUP BY analysis_id, stratum_1, count_value) ar1
	join
	(select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 1001 GROUP BY analysis_id, stratum_1, count_value) ar2
	on ar1.stratum_1 = ar2.stratum_1
	join
	(select concept_id, concept_name from @vocab_database_schema.concept) concept 
	on concept.concept_id = ar1.stratum_1
	join 
	(select cast(stratum_1 as bigint) concept_id, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value FROM results.achilles_results_dist where analysis_id = 1007) era
	on era.concept_id = ar1.stratum_1,
	(select count_value from results.achilles_results where analysis_id = 1) denom
order by ar1.count_value desc


-- ---- export/conditionera/sqlConditionEraTreemap.sql ----
select 	concept_hierarchy.concept_id,
	concat(COALESCE(concept_hierarchy.soc_concept_name,'NA'), 
	'||', COALESCE(concept_hierarchy.hlgt_concept_name,'NA'),
	'||', COALESCE(concept_hierarchy.hlt_concept_name,'NA'),
	'||', COALESCE(concept_hierarchy.pt_concept_name,'NA'), 
	'||', COALESCE(concept_hierarchy.snomed_concept_name,'NA')) as concept_path, 
	ar1.count_value as num_persons, 
	ROUND(CAST(1.0*ar1.count_value / denom.count_value AS NUMERIC),5) as percent_persons,
	ROUND(CAST(ar2.avg_value AS NUMERIC),5) as length_of_era
from (select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 1000 GROUP BY analysis_id, stratum_1, count_value) ar1
	inner join
	(select cast(stratum_1 as bigint) stratum_1, avg_value from results.achilles_results_dist where analysis_id = 1007 GROUP BY analysis_id, stratum_1, avg_value) ar2
	on ar1.stratum_1 = ar2.stratum_1
	inner join
  (
		select snomed.concept_id, 
			snomed.concept_name as snomed_concept_name,
			pt_to_hlt.pt_concept_name,
			hlt_to_hlgt.hlt_concept_name,
			hlgt_to_soc.hlgt_concept_name,
			soc.concept_name as soc_concept_name
		from	
		(
			select concept_id, concept_name
			from @vocab_database_schema.concept
			where domain_id = 'Condition'
		) snomed
		left join
			(select c1.concept_id as snomed_concept_id, max(c2.concept_id) as pt_concept_id
			from
			@vocab_database_schema.concept c1
			inner join 
			@vocab_database_schema.concept_ancestor ca1
			on c1.concept_id = ca1.descendant_concept_id
			and c1.domain_id = 'Condition'
			and ca1.min_levels_of_separation = 1
			inner join 
			@vocab_database_schema.concept c2
			on ca1.ancestor_concept_id = c2.concept_id
			and c2.vocabulary_id = 'MedDRA'
			group by c1.concept_id
			) snomed_to_pt
		on snomed.concept_id = snomed_to_pt.snomed_concept_id
		left join
			(select c1.concept_id as pt_concept_id, c1.concept_name as pt_concept_name, max(c2.concept_id) as hlt_concept_id
			from
			@vocab_database_schema.concept c1
			inner join 
			@vocab_database_schema.concept_ancestor ca1
			on c1.concept_id = ca1.descendant_concept_id
			and c1.vocabulary_id = 'MedDRA'
			and ca1.min_levels_of_separation = 1
			inner join 
			@vocab_database_schema.concept c2
			on ca1.ancestor_concept_id = c2.concept_id
			and c2.vocabulary_id = 'MedDRA'
			group by c1.concept_id, c1.concept_name
			) pt_to_hlt
		on snomed_to_pt.pt_concept_id = pt_to_hlt.pt_concept_id
		left join
			(select c1.concept_id as hlt_concept_id, c1.concept_name as hlt_concept_name, max(c2.concept_id) as hlgt_concept_id
			from
			@vocab_database_schema.concept c1
			inner join 
			@vocab_database_schema.concept_ancestor ca1
			on c1.concept_id = ca1.descendant_concept_id
			and c1.vocabulary_id = 'MedDRA'
			and ca1.min_levels_of_separation = 1
			inner join 
			@vocab_database_schema.concept c2
			on ca1.ancestor_concept_id = c2.concept_id
			and c2.vocabulary_id = 'MedDRA'
			group by c1.concept_id, c1.concept_name
			) hlt_to_hlgt
		on pt_to_hlt.hlt_concept_id = hlt_to_hlgt.hlt_concept_id
		left join
			(select c1.concept_id as hlgt_concept_id, c1.concept_name as hlgt_concept_name, max(c2.concept_id) as soc_concept_id
			from
			@vocab_database_schema.concept c1
			inner join 
			@vocab_database_schema.concept_ancestor ca1
			on c1.concept_id = ca1.descendant_concept_id
			and c1.vocabulary_id = 'MedDRA'
			and ca1.min_levels_of_separation = 1
			inner join 
			@vocab_database_schema.concept c2
			on ca1.ancestor_concept_id = c2.concept_id
			and c2.vocabulary_id = 'MedDRA'
			group by c1.concept_id, c1.concept_name
			) hlgt_to_soc on hlt_to_hlgt.hlgt_concept_id = hlgt_to_soc.hlgt_concept_id
		left join @vocab_database_schema.concept soc
		 on hlgt_to_soc.soc_concept_id = soc.concept_id
	) concept_hierarchy on ar1.stratum_1 = concept_hierarchy.concept_id
	, (select count_value from results.achilles_results where analysis_id = 1) denom
order by ar1.count_value desc


-- ---- export/conditionera/sqlLengthOfEra.sql ----
select c1.concept_id as concept_id,
	'Length of era' as category,
	ard1.min_value as min_value,
	ard1.p10_value as p10_value,
	ard1.p25_value as p25_value,
	ard1.median_value as median_value,
	ard1.p75_value as p75_value,
	ard1.p90_value as p90_value,
	ard1.max_value as max_value
from (
  select cast(stratum_1 as bigint) stratum_1, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value
  FROM results.achilles_results_dist
  where analysis_id = 1007 and count_value > 0
  GROUP BY analysis_id, stratum_1, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value 
) ard1
inner join @vocab_database_schema.concept c1 on ard1.stratum_1 = c1.concept_id


-- ---- export/conditionera/sqlPrevalenceByGenderAgeYear.sql ----
SELECT c1.concept_id AS concept_id,
  concat(cast(num_stratum_4 * 10 AS VARCHAR), '-', cast((num_stratum_4 + 1) * 10 - 1 AS VARCHAR)) AS trellis_name, --age decile
	c2.concept_name AS series_name,  --gender
	num_stratum_2 AS x_calendar_year, -- calendar year, note, there could be blanks
	ROUND(CAST(1000 * (1.0 * num_count_value / denom_count_value) AS NUMERIC),5) AS y_prevalence_1000pp --prevalence, per 1000 persons
FROM (
	SELECT num.stratum_1 AS num_stratum_1,
		num.stratum_2 AS num_stratum_2,
		num.stratum_3 AS num_stratum_3,
		num.stratum_4 AS num_stratum_4,
		num.count_value AS num_count_value,
		denom.count_value AS denom_count_value
	FROM (
    SELECT CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, CAST(stratum_3 as bigint) stratum_3, cast(stratum_4 as bigint) stratum_4, count_value
		FROM results.achilles_results
		WHERE analysis_id = 1004
			AND stratum_3 IN ('8507', '8532')
		group by stratum_1, stratum_2, stratum_3, stratum_4, count_value
		) num
	INNER JOIN (
    SELECT CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, CAST(stratum_3 as bigint) stratum_3, cast(stratum_4 as bigint) stratum_4, count_value
		FROM results.achilles_results
		WHERE analysis_id = 116
			AND stratum_2 IN ('8507', '8532')
		group by stratum_1, stratum_2, stratum_3, stratum_4, count_value
		) denom
		ON num.stratum_2 = denom.stratum_1
			AND num.stratum_3 = denom.stratum_2
			AND num.stratum_4 = denom.stratum_3
	) tmp
INNER JOIN @vocab_database_schema.concept c1
	ON num_stratum_1 = c1.concept_id
INNER JOIN @vocab_database_schema.concept c2
	ON num_stratum_3 = c2.concept_id
ORDER BY c1.concept_id,
	num_stratum_2


-- ---- export/conditionera/sqlPrevalenceByMonth.sql ----
select c1.concept_id as concept_id,
	num.stratum_2 as x_calendar_month,
	ROUND(CAST(1000*(1.0*num.count_value/denom.count_value) AS NUMERIC),5) as y_prevalence_1000pp
from 
	(select CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, count_value from results.achilles_results where analysis_id = 1002 GROUP BY analysis_id, stratum_1, stratum_2, count_value) num
	inner join
	(select CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 117 GROUP BY analysis_id, stratum_1, count_value) denom
	on num.stratum_2 = denom.stratum_1  --calendar year
	inner join @vocab_database_schema.concept c1 on num.stratum_1 = c1.concept_id


-- ---- export/datadensity/conceptsperperson.sql ----
select 'Condition occurrence' as Category,
	ard1.min_value as min_value,
	ard1.p10_value as p10_value,
	ard1.p25_value as p25_value,
	ard1.median_value as median_value,
	ard1.p75_value as p75_value,
	ard1.p90_value as p90_value,
	ard1.max_value as max_value
from results.achilles_results_dist ard1
where ard1.analysis_id = 403
union
select 'Procedure occurrence' as Category,
	ard1.min_value as min_value,
	ard1.p10_value as p10_value,
	ard1.p25_value as p25_value,
	ard1.median_value as median_value,
	ard1.p75_value as p75_value,
	ard1.p90_value as p90_value,
	ard1.max_value as max_value
from results.achilles_results_dist ard1
where ard1.analysis_id = 603
union
select 'Drug exposure' as Category,
	ard1.min_value as min_value,
	ard1.p10_value as p10_value,
	ard1.p25_value as p25_value,
	ard1.median_value as median_value,
	ard1.p75_value as p75_value,
	ard1.p90_value as p90_value,
	ard1.max_value as max_value
from results.achilles_results_dist ard1
where ard1.analysis_id = 703
union
select 'Observation' as Category,
	ard1.min_value as min_value,
	ard1.p10_value as p10_value,
	ard1.p25_value as p25_value,
	ard1.median_value as median_value,
	ard1.p75_value as p75_value,
	ard1.p90_value as p90_value,
	ard1.max_value as max_value
from results.achilles_results_dist ard1
where ard1.analysis_id = 803
union
select 'Drug era' as Category,
	ard1.min_value as min_value,
	ard1.p10_value as p10_value,
	ard1.p25_value as p25_value,
	ard1.median_value as median_value,
	ard1.p75_value as p75_value,
	ard1.p90_value as p90_value,
	ard1.max_value as max_value
from results.achilles_results_dist ard1
where ard1.analysis_id = 903
union
select 'Condition era' as Category,
	ard1.min_value as min_value,
	ard1.p10_value as p10_value,
	ard1.p25_value as p25_value,
	ard1.median_value as median_value,
	ard1.p75_value as p75_value,
	ard1.p90_value as p90_value,
	ard1.max_value as max_value
from results.achilles_results_dist ard1
where ard1.analysis_id = 1003
union
select 'Measurement' as Category,
	ard1.min_value as min_value,
	ard1.p10_value as p10_value,
	ard1.p25_value as p25_value,
	ard1.median_value as median_value,
	ard1.p75_value as p75_value,
	ard1.p90_value as p90_value,
	ard1.max_value as max_value
from results.achilles_results_dist ard1
where ard1.analysis_id = 1803


-- ---- export/datadensity/domainsperperson.sql ----
select stratum_1 DOMAIN_BITS,stratum_2 PERCENT_VALUE, count_value COUNT_VALUE 
from results.achilles_results 
where analysis_id = 2004;


-- ---- export/datadensity/recordsperperson.sql ----
select t1.table_name as SERIES_NAME,
	t1.stratum_1 as X_CALENDAR_MONTH,
	ROUND(CAST(1.0*t1.count_value/denom.count_value AS NUMERIC),5) as Y_RECORD_COUNT
from
(
	select 'Visit occurrence' as table_name, CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 220 GROUP BY analysis_id, stratum_1, count_value
	union all
	select 'Condition occurrence' as table_name, CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 420 GROUP BY analysis_id, stratum_1, count_value
	union all
	select 'Death' as table_name, CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 502 GROUP BY analysis_id, stratum_1, count_value
	union all
	select 'Procedure occurrence' as table_name, CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 620 GROUP BY analysis_id, stratum_1, count_value
	union all
	select 'Drug exposure' as table_name, CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 720 GROUP BY analysis_id, stratum_1, count_value
	union all
	select 'Observation' as table_name, CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 820 GROUP BY analysis_id, stratum_1, count_value
	union all
	select 'Drug era' as table_name, CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 920 GROUP BY analysis_id, stratum_1, count_value
	union all
	select 'Condition era' as table_name, CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 1020 GROUP BY analysis_id, stratum_1, count_value
	union all
	select 'Observation period' as table_name, CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 111 GROUP BY analysis_id, stratum_1, count_value
	union all
	select 'Measurement' as table_name, CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 1820 GROUP BY analysis_id, stratum_1, count_value
) t1
inner join
(select CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 117 GROUP BY analysis_id, stratum_1, count_value) denom
on t1.stratum_1 = denom.stratum_1
ORDER BY SERIES_NAME, t1.stratum_1


-- ---- export/datadensity/totalrecords.sql ----
select table_name as SERIES_NAME,
	stratum_1 as X_CALENDAR_MONTH,
	count_value as Y_RECORD_COUNT
from
(
	select 'Visit occurrence' as table_name, CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 220 GROUP BY analysis_id, stratum_1, count_value
	union all
	select 'Condition occurrence' as table_name, CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 420 GROUP BY analysis_id, stratum_1, count_value
	union all
	select 'Death' as table_name, CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 502 GROUP BY analysis_id, stratum_1, count_value
	union all
	select 'Procedure occurrence' as table_name, CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 620 GROUP BY analysis_id, stratum_1, count_value
	union all
	select 'Drug exposure' as table_name, CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 720 GROUP BY analysis_id, stratum_1, count_value
	union all
	select 'Observation' as table_name, CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 820 GROUP BY analysis_id, stratum_1, count_value
	union all
	select 'Drug era' as table_name, CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 920 GROUP BY analysis_id, stratum_1, count_value
	union all
	select 'Condition era' as table_name, CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 1020 GROUP BY analysis_id, stratum_1, count_value
	union all
	select 'Person' as table_name, CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 111 GROUP BY analysis_id, stratum_1, count_value
	union all
	select 'Measurement' as table_name, CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 1820 GROUP BY analysis_id, stratum_1, count_value
	union all
	select 'Device' as table_name, CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 2120 GROUP BY analysis_id, stratum_1, count_value	
) t1
ORDER BY SERIES_NAME, stratum_1


-- ---- export/death/sqlAgeAtDeath.sql ----
select c2.concept_name as category,
	ard1.min_value as min_value,
	ard1.p10_value as P10_value,
	ard1.p25_value as P25_value,
	ard1.median_value as median_value,
	ard1.p75_value as P75_value,
	ard1.p90_value as P90_value,
	ard1.max_value as max_value
  from (
    select cast(stratum_1 as bigint) stratum_1, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value
    FROM results.achilles_results_dist
    where analysis_id = 506
    GROUP BY analysis_id, stratum_1, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value 
  ) ard1
	inner join
	@vocab_database_schema.concept c2 on ard1.stratum_1 = c2.concept_id


-- ---- export/death/sqlDeathByType.sql ----
select c2.concept_id as concept_id,
	c2.concept_name as concept_name, 
	ar1.count_value as count_value
from (
  select cast(stratum_1 as bigint) stratum_1, count_value
  from results.achilles_results
  where analysis_id = 505
  GROUP BY analysis_id, stratum_1, count_value
)  ar1
inner join  @vocab_database_schema.concept c2 on ar1.stratum_1 = c2.concept_id


-- ---- export/death/sqlPrevalenceByGenderAgeYear.sql ----
select concat(cast(num.stratum_3 * 10 as varchar), 
  '-', 
  cast( ( (num.stratum_3 + 1) * 10 ) - 1 as varchar)) as trellis_name, --age decile
	c2.concept_name as series_name,  --gender
	num.stratum_1 as x_calendar_year,   -- calendar year, note, there could be blanks
	ROUND(CAST(1000*(1.0*num.count_value/denom.count_value) AS NUMERIC),5) as y_prevalence_1000pp  --prevalence, per 1000 persons
from 
	(select CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, CAST(stratum_3 as bigint) stratum_3, count_value from results.achilles_results where analysis_id = 504 GROUP BY analysis_id, stratum_1, stratum_2, stratum_3, count_value) num
	inner join
	(select CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, CAST(stratum_3 as bigint) stratum_3, count_value from results.achilles_results where analysis_id = 116 GROUP BY analysis_id, stratum_1, stratum_2, stratum_3, count_value) denom on num.stratum_1 = denom.stratum_1  --calendar year
		and num.stratum_2 = denom.stratum_2 --gender
		and num.stratum_3 = denom.stratum_3 --age decile
	inner join @vocab_database_schema.concept c2 on num.stratum_2 = c2.concept_id
where c2.concept_id in (8507, 8532)


-- ---- export/death/sqlPrevalenceByMonth.sql ----
select num.stratum_1 as x_calendar_month,   -- calendar year, note, there could be blanks
	1000*(1.0*num.count_value/denom.count_value) as y_prevalence_1000pp  --prevalence, per 1000 persons
from 
	(select CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 502 GROUP BY analysis_id, stratum_1, count_value) num
	inner join
	(select CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 117 GROUP BY analysis_id, stratum_1, count_value) denom on num.stratum_1 = denom.stratum_1  --calendar year


-- ---- export/device/sqlAgeAtFirstExposure.sql ----
select c1.concept_id as CONCEPT_ID,
	c2.concept_name as CATEGORY,
	ard1.min_value as MIN_VALUE,
	ard1.p10_value as P10_VALUE,
	ard1.p25_value as P25_VALUE,
	ard1.median_value as MEDIAN_VALUE,
	ard1.p75_value as P75_VALUE,
	ard1.p90_value as P90_VALUE,
	ard1.max_value as MAX_VALUE
from (
  select cast(stratum_1 as bigint) stratum_1, cast(stratum_2 as bigint) stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value
  FROM results.achilles_results_dist
  where analysis_id = 2106
  GROUP BY analysis_id, stratum_1, stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value 
) ard1
inner join @vocab_database_schema.concept c1 on ard1.stratum_1 = c1.concept_id
inner join @vocab_database_schema.concept c2 on ard1.stratum_2 = c2.concept_id


-- ---- export/device/sqlDeviceTable.sql ----
select concept.concept_id,
	concept.concept_name,
  	ar1.count_value as num_persons, 
	ROUND(CAST(1.0*ar1.count_value / denom.count_value AS NUMERIC),5) as percent_persons,
	ROUND(CAST(1.0*ar2.count_value / ar1.count_value AS NUMERIC),5) as records_per_person
from 
	(select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 2100 GROUP BY analysis_id, stratum_1, count_value) ar1
	inner join
	(select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 2101 GROUP BY analysis_id, stratum_1, count_value) ar2
	on ar1.stratum_1 = ar2.stratum_1
	inner join
	(
		select concept_id, concept_name
		from @vocab_database_schema.concept
		where domain_id = 'Device'
	) concept
	on concept.concept_id = ar1.stratum_1 and concept.concept_id = ar2.stratum_1,
	(select count_value from results.achilles_results where analysis_id = 1) denom
order by ar1.count_value desc


-- ---- export/device/sqlDevicesByType.sql ----
select c1.concept_id as DEVICE_CONCEPT_ID,
  c1.concept_name as DEVICE_CONCEPT_NAME,
	c2.concept_id as CONCEPT_ID,
	c2.concept_name as CONCEPT_NAME, 
	ar1.count_value as COUNT_VALUE
from (
  select cast(stratum_1 as bigint) stratum_1, cast(stratum_2 as bigint) stratum_2, count_value
  from results.achilles_results
  where analysis_id = 2105
  GROUP BY analysis_id, stratum_1, stratum_2, count_value
) ar1
inner join @vocab_database_schema.concept c1 on ar1.stratum_1 = c1.concept_id
inner join @vocab_database_schema.concept c2 on ar1.stratum_2 = c2.concept_id


-- ---- export/device/sqlFrequencyDistribution.sql ----
select c1.concept_id as CONCEPT_ID, 
	c1.concept_name as CONCEPT_NAME,
	cast(ROUND(CAST((100.0*num.count_value / denom.count_value) AS NUMERIC),0) as bigint) as Y_NUM_PERSONS,
	num.stratum_2 as X_COUNT
from 
	(select count_value from results.achilles_results where analysis_id = 1) denom,
	(select CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, count_value 
	from results.achilles_results
	where analysis_id = 2191) num
	inner join @vocab_database_schema.concept c1 on num.stratum_1 = c1.concept_id
	order by num.stratum_2


-- ---- export/device/sqlPrevalenceByGenderAgeYear.sql ----
SELECT c1.concept_id AS concept_id,
	c1.concept_name as concept_name,
  concat(cast(num_stratum_4 * 10 AS VARCHAR), '-', cast((num_stratum_4 + 1) * 10 - 1 AS VARCHAR)) AS trellis_name, --age decile
	c2.concept_name AS series_name,  --gender
	num_stratum_2 AS x_calendar_year, -- calendar year, note, there could be blanks
	ROUND(CAST(1000 * (1.0 * num_count_value / denom_count_value) AS NUMERIC),5) AS y_prevalence_1000pp --prevalence, per 1000 persons
FROM (
	SELECT num.stratum_1 AS num_stratum_1,
		num.stratum_2 AS num_stratum_2,
		num.stratum_3 AS num_stratum_3,
		num.stratum_4 AS num_stratum_4,
		num.count_value AS num_count_value,
		denom.count_value AS denom_count_value
	FROM (
    SELECT CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, CAST(stratum_3 as bigint) stratum_3, cast(stratum_4 as bigint) stratum_4, count_value
		FROM results.achilles_results
		WHERE analysis_id = 2104
			AND stratum_3 IN ('8507', '8532')
		group by stratum_1, stratum_2, stratum_3, stratum_4, count_value
		) num
	INNER JOIN (
    SELECT CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, CAST(stratum_3 as bigint) stratum_3, cast(stratum_4 as bigint) stratum_4, count_value
		FROM results.achilles_results
		WHERE analysis_id = 116
			AND stratum_2 IN ('8507', '8532')
		group by stratum_1, stratum_2, stratum_3, stratum_4, count_value
		) denom
		ON num.stratum_2 = denom.stratum_1
			AND num.stratum_3 = denom.stratum_2
			AND num.stratum_4 = denom.stratum_3
	) tmp
INNER JOIN @vocab_database_schema.concept c1
	ON num_stratum_1 = c1.concept_id
INNER JOIN @vocab_database_schema.concept c2
	ON num_stratum_3 = c2.concept_id
ORDER BY c1.concept_id,
	num_stratum_2


-- ---- export/device/sqlPrevalenceByMonth.sql ----
select c1.concept_id as CONCEPT_ID,  --all rows for all concepts, but you may split by conceptid
	c1.concept_name as CONCEPT_NAME,
	num.stratum_2 as X_CALENDAR_MONTH,   -- calendar year, note, there could be blanks
	ROUND(CAST(1000*(1.0*num.count_value/denom.count_value) AS NUMERIC),5) as Y_PREVALENCE_1000PP  --prevalence, per 1000 persons
from 
	(select CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, count_value from results.achilles_results where analysis_id = 2102 GROUP BY analysis_id, stratum_1, stratum_2, count_value) num
	inner join
	(select CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 117 GROUP BY analysis_id, stratum_1, count_value) denom on num.stratum_2 = denom.stratum_1  --calendar year
	inner join @vocab_database_schema.concept c1 on num.stratum_1 = c1.concept_id


-- ---- export/drug/sqlAgeAtFirstExposure.sql ----
select c1.concept_id as drug_concept_id,
	c2.concept_name as category,
	ard1.min_value as min_value,
	ard1.p10_value as p10_value,
	ard1.p25_value as p25_value,
	ard1.median_value as median_value,
	ard1.p75_value as p75_value,
	ard1.p90_value as p90_value,
	ard1.max_value as max_value
from (
    select cast(stratum_1 as bigint) stratum_1, cast(stratum_2 as bigint) stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value
    FROM results.achilles_results_dist
    where analysis_id = 706 and count_value > 0
    GROUP BY analysis_id, stratum_1, stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value 
) ard1
inner join @vocab_database_schema.concept c1 on ard1.stratum_1 = c1.concept_id
inner join @vocab_database_schema.concept c2 on ard1.stratum_2 = c2.concept_id


-- ---- export/drug/sqlDaysSupplyDistribution.sql ----
select c1.concept_id as drug_concept_id,
	'Days supply' as category,
	ard1.min_value as min_value,
	ard1.p10_value as p10_value,
	ard1.p25_value as p25_value,
	ard1.median_value as median_value,
	ard1.p75_value as p75_value,
	ard1.p90_value as p90_value,
	ard1.max_value as max_value
from (
  select cast(stratum_1 as bigint) stratum_1, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value
  FROM results.achilles_results_dist
  where analysis_id = 715 and count_value > 0
  GROUP BY analysis_id, stratum_1, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value 
) ard1
inner join @vocab_database_schema.concept c1 on ard1.stratum_1 = c1.concept_id


-- ---- export/drug/sqlDomainDrugStratification.sql ----
select stratum_2 concept_id, concept_name, sum(count_value) record_count 
from results.achilles_results ar
join @vocab_database_schema.concept c on c.concept_id = cast(ar.stratum_2 as bigint)
where analysis_id = 705
group by stratum_2,concept_name;


-- ---- export/drug/sqlDrugTable.sql ----
select concept.concept_id,
	concept.concept_name,
  	ar1.count_value as num_persons, 
	ROUND(CAST(1.0*ar1.count_value / denom.count_value AS NUMERIC),5) as percent_persons,
	ROUND(CAST(1.0*ar2.count_value / ar1.count_value AS NUMERIC),5) as records_per_person
from 
	(select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 700 GROUP BY analysis_id, stratum_1, count_value) ar1
	inner join
	(select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 701 GROUP BY analysis_id, stratum_1, count_value) ar2
	on ar1.stratum_1 = ar2.stratum_1
	inner join
	(
		select concept_id, concept_name
		from @vocab_database_schema.concept
		where domain_id = 'Drug'
	) concept
	on concept.concept_id = ar1.stratum_1 and concept.concept_id = ar2.stratum_1,
	(select count_value from results.achilles_results where analysis_id = 1) denom
order by ar1.count_value desc


-- ---- export/drug/sqlDrugTreemap.sql ----
select 	concept_hierarchy.concept_id,
	concat(COALESCE(concept_hierarchy.atc1_concept_name,'NA'),
	'||',	COALESCE(concept_hierarchy.atc3_concept_name,'NA'),
	'||',	COALESCE(concept_hierarchy.atc5_concept_name,'NA'),
	'||', COALESCE(concept_hierarchy.rxnorm_ingredient_concept_name,'NA'),
	'||',	concept_hierarchy.rxnorm_concept_name) as concept_path, 
	ar1.count_value as num_persons, 
	ROUND(CAST(1.0*ar1.count_value / denom.count_value AS NUMERIC),5) as percent_persons,
	ROUND(CAST(1.0*ar2.count_value / ar1.count_value AS NUMERIC),5) as records_per_person
from (select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 700 GROUP BY analysis_id, stratum_1, count_value) ar1
	inner join
	(select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 701 GROUP BY analysis_id, stratum_1, count_value) ar2
	on ar1.stratum_1 = ar2.stratum_1
	inner join
	(
		select rxnorm.concept_id, 
			rxnorm.concept_name as rxnorm_concept_name,
			rxnorm.rxnorm_ingredient_concept_name, 
			atc5_to_atc3.atc5_concept_name,
			atc3_to_atc1.atc3_concept_name,
			atc1.concept_name as atc1_concept_name
		from	
		(
		select c1.concept_id, 
			c1.concept_name, 
			c2.concept_id as rxnorm_ingredient_concept_id, 
			c2.concept_name as RxNorm_ingredient_concept_name
		from @vocab_database_schema.concept c1
			inner join @vocab_database_schema.concept_ancestor ca1
			on c1.concept_id = ca1.descendant_concept_id
			and c1.domain_id = 'Drug'
			inner join @vocab_database_schema.concept c2
			on ca1.ancestor_concept_id = c2.concept_id
			and c2.domain_id = 'Drug'
			and c2.concept_class_id in ('Ingredient','CVX')
		) rxnorm
		left join
			(select c1.concept_id as rxnorm_ingredient_concept_id, max(c2.concept_id) as atc5_concept_id
			from
			@vocab_database_schema.concept c1
			inner join 
			@vocab_database_schema.concept_ancestor ca1
			on c1.concept_id = ca1.descendant_concept_id
			and c1.domain_id = 'Drug'
			and c1.concept_class_id = 'Ingredient'
			inner join 
			@vocab_database_schema.concept c2
			on ca1.ancestor_concept_id = c2.concept_id
			and c2.vocabulary_id = 'ATC'
			and c2.concept_class_id = 'ATC 4th'
			group by c1.concept_id
			) rxnorm_to_atc5 on rxnorm.rxnorm_ingredient_concept_id = rxnorm_to_atc5.rxnorm_ingredient_concept_id
		left join
			(select c1.concept_id as atc5_concept_id, c1.concept_name as atc5_concept_name, max(c2.concept_id) as atc3_concept_id
			from
			@vocab_database_schema.concept c1
			inner join 
			@vocab_database_schema.concept_ancestor ca1
			on c1.concept_id = ca1.descendant_concept_id
			and c1.vocabulary_id = 'ATC'
			and c1.concept_class_id = 'ATC 4th'
			inner join 
			@vocab_database_schema.concept c2
			on ca1.ancestor_concept_id = c2.concept_id
			and c2.vocabulary_id = 'ATC'
			and c2.concept_class_id = 'ATC 2nd'
			group by c1.concept_id, c1.concept_name
			) atc5_to_atc3 on rxnorm_to_atc5.atc5_concept_id = atc5_to_atc3.atc5_concept_id
		left join
			(select c1.concept_id as atc3_concept_id, c1.concept_name as atc3_concept_name, max(c2.concept_id) as atc1_concept_id
			from
			@vocab_database_schema.concept c1
			inner join 
			@vocab_database_schema.concept_ancestor ca1
			on c1.concept_id = ca1.descendant_concept_id
			and c1.vocabulary_id = 'ATC'
			and c1.concept_class_id = 'ATC 2nd'
			inner join 
			@vocab_database_schema.concept c2
			on ca1.ancestor_concept_id = c2.concept_id
			and c2.vocabulary_id = 'ATC'
  		and c2.concept_class_id = 'ATC 1st'
			group by c1.concept_id, c1.concept_name
			) atc3_to_atc1 on atc5_to_atc3.atc3_concept_id = atc3_to_atc1.atc3_concept_id
		left join @vocab_database_schema.concept atc1 on atc3_to_atc1.atc1_concept_id = atc1.concept_id
	) concept_hierarchy on ar1.stratum_1 = concept_hierarchy.concept_id
	, (select count_value from results.achilles_results where analysis_id = 1) denom
order by ar1.count_value desc


-- ---- export/drug/sqlDrugsByType.sql ----
select c1.concept_id as drug_concept_id, 
	c2.concept_id as concept_id,
	c2.concept_name as concept_name, 
	ar1.count_value as count_value
from (
  select cast(stratum_1 as bigint) stratum_1, cast(stratum_2 as bigint) stratum_2, count_value
  FROM results.achilles_results
  where analysis_id = 705
  GROUP BY analysis_id, stratum_1, stratum_2, count_value
) ar1
inner join @vocab_database_schema.concept c1 on ar1.stratum_1 = c1.concept_id
inner join @vocab_database_schema.concept c2 on ar1.stratum_2  = c2.concept_id


-- ---- export/drug/sqlFrequencyDistribution.sql ----
select c1.concept_id as CONCEPT_ID, 
	c1.concept_name as CONCEPT_NAME,
	cast(ROUND(CAST((100.0*num.count_value / denom.count_value) AS NUMERIC),0) as bigint) as Y_NUM_PERSONS,
	num.stratum_2 as X_COUNT
from 
	(select count_value from results.achilles_results where analysis_id = 1) denom,
	(select CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, count_value 
	from results.achilles_results
	where analysis_id = 791) num
	inner join @vocab_database_schema.concept c1 on num.stratum_1 = c1.concept_id
	order by num.stratum_2


-- ---- export/drug/sqlPrevalenceByGenderAgeYear.sql ----
SELECT c1.concept_id AS concept_id,
	c1.concept_name as concept_name,
  concat(cast(num_stratum_4 * 10 AS VARCHAR), '-', cast((num_stratum_4 + 1) * 10 - 1 AS VARCHAR)) AS trellis_name, --age decile
	c2.concept_name AS series_name,  --gender
	num_stratum_2 AS x_calendar_year, -- calendar year, note, there could be blanks
	ROUND(CAST(1000 * (1.0 * num_count_value / denom_count_value) AS NUMERIC),5) AS y_prevalence_1000pp --prevalence, per 1000 persons
FROM (
	SELECT num.stratum_1 AS num_stratum_1,
		num.stratum_2 AS num_stratum_2,
		num.stratum_3 AS num_stratum_3,
		num.stratum_4 AS num_stratum_4,
		num.count_value AS num_count_value,
		denom.count_value AS denom_count_value
	FROM (
    SELECT CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, CAST(stratum_3 as bigint) stratum_3, cast(stratum_4 as bigint) stratum_4, count_value
		FROM results.achilles_results
		WHERE analysis_id = 704
			AND stratum_3 IN ('8507', '8532')
		group by stratum_1, stratum_2, stratum_3, stratum_4, count_value
		) num
	INNER JOIN (
    SELECT CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, CAST(stratum_3 as bigint) stratum_3, cast(stratum_4 as bigint) stratum_4, count_value
		FROM results.achilles_results
		WHERE analysis_id = 116
			AND stratum_2 IN ('8507', '8532')
		group by stratum_1, stratum_2, stratum_3, stratum_4, count_value
		) denom
		ON num.stratum_2 = denom.stratum_1
			AND num.stratum_3 = denom.stratum_2
			AND num.stratum_4 = denom.stratum_3
	) tmp
INNER JOIN @vocab_database_schema.concept c1
	ON num_stratum_1 = c1.concept_id
INNER JOIN @vocab_database_schema.concept c2
	ON num_stratum_3 = c2.concept_id
ORDER BY c1.concept_id,
	num_stratum_2


-- ---- export/drug/sqlPrevalenceByMonth.sql ----
select c1.concept_id as concept_id,
	c1.concept_name as concept_name,
	num.stratum_2 as x_calendar_month,
	ROUND(CAST(1000*(1.0*num.count_value/denom.count_value) AS NUMERIC),5) as y_prevalence_1000pp
from 
	(select CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, count_value from results.achilles_results where analysis_id = 702 GROUP BY analysis_id, stratum_1, stratum_2, count_value) num
	inner join
	(select CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 117 GROUP BY analysis_id, stratum_1, count_value) denom
	  on num.stratum_2 = denom.stratum_1  --calendar year
	inner join @vocab_database_schema.concept c1 on num.stratum_1 = c1.concept_id


-- ---- export/drug/sqlQuantityDistribution.sql ----
select c1.concept_id as drug_concept_id,
	'Quantity' as category,
	ard1.min_value as min_value,
	ard1.p10_value as p10_value,
	ard1.p25_value as p25_value,
	ard1.median_value as median_value,
	ard1.p75_value as p75_value,
	ard1.p90_value as p90_value,
	ard1.max_value as max_value
from (
  select cast(stratum_1 as bigint) stratum_1, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value
  FROM results.achilles_results_dist
  where analysis_id = 717 and count_value > 0
  GROUP BY analysis_id, stratum_1, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value 
) ard1
inner join @vocab_database_schema.concept c1 on ard1.stratum_1 = c1.concept_id


-- ---- export/drug/sqlRefillsDistribution.sql ----
select c1.concept_id as drug_concept_id,
	'Refills' as category,
	ard1.min_value as min_value,
	ard1.p10_value as p10_value,
	ard1.p25_value as p25_value,
	ard1.median_value as median_value,
	ard1.p75_value as p75_value,
	ard1.p90_value as p90_value,
	ard1.max_value as max_value
from (
  select cast(stratum_1 as bigint) stratum_1, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value
  FROM results.achilles_results_dist
  where analysis_id = 716 and count_value > 0
  GROUP BY analysis_id, stratum_1, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value 
) ard1
inner join @vocab_database_schema.concept c1 on ard1.stratum_1 = c1.concept_id


-- ---- export/drugera/sqlAgeAtFirstExposure.sql ----
select c1.concept_id as concept_id,
	c2.concept_name as category,
	ard1.min_value as min_value,
	ard1.p10_value as p10_value,
	ard1.p25_value as p25_value,
	ard1.median_value as median_value,
	ard1.p75_value as p75_value,
	ard1.p90_value as p90_value,
	ard1.max_value as max_value
from (
  select cast(stratum_1 as bigint) stratum_1, cast(stratum_2 as bigint) stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value
  FROM results.achilles_results_dist
  where analysis_id = 906 and count_value > 0
  GROUP BY analysis_id, stratum_1, stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value 
) ard1
inner join @vocab_database_schema.concept c1 on ard1.stratum_1 = c1.concept_id
inner join @vocab_database_schema.concept c2 on ard1.stratum_2 = c2.concept_id


-- ---- export/drugera/sqlDrugEraTable.sql ----
select concept.concept_id,
	concept.concept_name,
  	ar1.count_value as num_persons, 
	ROUND(CAST(1.0*ar1.count_value / denom.count_value AS NUMERIC),5) as percent_persons,
	ROUND(CAST(1.0*ar2.count_value / ar1.count_value AS NUMERIC),5) as records_per_person,
	era.p25_value, era.median_value, era.p75_value
from 
	(select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 900 GROUP BY analysis_id, stratum_1, count_value) ar1
	join
	(select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 901 GROUP BY analysis_id, stratum_1, count_value) ar2
	on ar1.stratum_1 = ar2.stratum_1
	join
	(select concept_id, concept_name from @vocab_database_schema.concept) concept 
	on concept.concept_id = ar1.stratum_1
	join 
	(select cast(stratum_1 as bigint) concept_id, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value FROM results.achilles_results_dist where analysis_id = 907) era
	on era.concept_id = ar1.stratum_1,
	(select count_value from results.achilles_results where analysis_id = 1) denom
order by ar1.count_value desc


-- ---- export/drugera/sqlDrugEraTreemap.sql ----
select concept_hierarchy.rxnorm_ingredient_concept_id concept_id, 
	concat(COALESCE(concept_hierarchy.atc1_concept_name,'NA'), '||',
	COALESCE(concept_hierarchy.atc3_concept_name,'NA'), '||',
	COALESCE(concept_hierarchy.atc5_concept_name,'NA'), '||',
	COALESCE(concept_hierarchy.rxnorm_ingredient_concept_name,'||')) as concept_path,
	ar1.count_value as num_persons, 
	1.0*ar1.count_value / denom.count_value as percent_persons,
	ar2.avg_value as length_of_era
from (select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 900 GROUP BY analysis_id, stratum_1, count_value) ar1
	inner join
	(select cast(stratum_1 as bigint) stratum_1, avg_value from results.achilles_results_dist where analysis_id = 907 GROUP BY analysis_id, stratum_1, avg_value) ar2
	on ar1.stratum_1 = ar2.stratum_1
	inner join
	(
  	select rxnorm.rxnorm_ingredient_concept_id,
			rxnorm.rxnorm_ingredient_concept_name, 
			atc5_to_atc3.atc5_concept_name,
			atc3_to_atc1.atc3_concept_name,
			atc1.concept_name as atc1_concept_name
		from	
		(
		select c2.concept_id as rxnorm_ingredient_concept_id, 
			c2.concept_name as RxNorm_ingredient_concept_name
		from 
			@vocab_database_schema.concept c2
			where
			c2.domain_id = 'Drug'
			and c2.concept_class_id in ('Ingredient','CVX')
		) rxnorm
		left join
			(select c1.concept_id as rxnorm_ingredient_concept_id, max(c2.concept_id) as atc5_concept_id
			from
			@vocab_database_schema.concept c1
			inner join 
			@vocab_database_schema.concept_ancestor ca1
			on c1.concept_id = ca1.descendant_concept_id
			and c1.domain_id = 'Drug'
			and c1.concept_class_id = 'Ingredient'
			inner join 
			@vocab_database_schema.concept c2
			on ca1.ancestor_concept_id = c2.concept_id
			and c2.vocabulary_id = 'ATC'
			and c2.concept_class_id = 'ATC 4th'
			group by c1.concept_id
			) rxnorm_to_atc5
		on rxnorm.rxnorm_ingredient_concept_id = rxnorm_to_atc5.rxnorm_ingredient_concept_id
		left join
			(select c1.concept_id as atc5_concept_id, c1.concept_name as atc5_concept_name, max(c2.concept_id) as atc3_concept_id
			from
			@vocab_database_schema.concept c1
			inner join 
			@vocab_database_schema.concept_ancestor ca1
			on c1.concept_id = ca1.descendant_concept_id
			and c1.vocabulary_id = 'ATC'
			and c1.concept_class_id = 'ATC 4th'
			inner join 
			@vocab_database_schema.concept c2
			on ca1.ancestor_concept_id = c2.concept_id
			and c2.vocabulary_id = 'ATC'
			and c2.concept_class_id = 'ATC 2nd'
			group by c1.concept_id, c1.concept_name
			) atc5_to_atc3
		on rxnorm_to_atc5.atc5_concept_id = atc5_to_atc3.atc5_concept_id
		left join
			(select c1.concept_id as atc3_concept_id, c1.concept_name as atc3_concept_name, max(c2.concept_id) as atc1_concept_id
			from
			@vocab_database_schema.concept c1
			inner join 
			@vocab_database_schema.concept_ancestor ca1
			on c1.concept_id = ca1.descendant_concept_id
			and c1.vocabulary_id = 'ATC'
			and c1.concept_class_id = 'ATC 2nd'
			inner join 
			@vocab_database_schema.concept c2
			on ca1.ancestor_concept_id = c2.concept_id
			and c2.vocabulary_id = 'ATC'
  		and c2.concept_class_id = 'ATC 1st'
			group by c1.concept_id, c1.concept_name
			) atc3_to_atc1
		on atc5_to_atc3.atc3_concept_id = atc3_to_atc1.atc3_concept_id
		left join @vocab_database_schema.concept atc1
		 on atc3_to_atc1.atc1_concept_id = atc1.concept_id
	) concept_hierarchy
	on ar1.stratum_1 = concept_hierarchy.rxnorm_ingredient_concept_id
	, (select count_value from results.achilles_results where analysis_id = 1) denom


-- ---- export/drugera/sqlLengthOfEra.sql ----
select c1.concept_id as concept_id,
  'Length of Era' as category,
	ard1.min_value as min_value,
	ard1.p10_value as p10_value,
	ard1.p25_value as p25_value,
	ard1.median_value as median_value,
	ard1.p75_value as p75_value,
	ard1.p90_value as p90_value,
	ard1.max_value as max_value
from (
  select cast(stratum_1 as bigint) stratum_1, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value
  FROM results.achilles_results_dist
  where analysis_id = 907 and count_value > 0
  GROUP BY analysis_id, stratum_1, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value 
) ard1
inner join @vocab_database_schema.concept c1 on ard1.stratum_1 = c1.concept_id


-- ---- export/drugera/sqlPrevalenceByGenderAgeYear.sql ----
SELECT c1.concept_id AS concept_id,
  concat(cast(num_stratum_4 * 10 AS VARCHAR), '-', cast((num_stratum_4 + 1) * 10 - 1 AS VARCHAR)) AS trellis_name, --age decile
	c2.concept_name AS series_name,  --gender
	num_stratum_2 AS x_calendar_year, -- calendar year, note, there could be blanks
	ROUND(CAST(1000 * (1.0 * num_count_value / denom_count_value) AS NUMERIC),5) AS y_prevalence_1000pp --prevalence, per 1000 persons
FROM (
	SELECT num.stratum_1 AS num_stratum_1,
		num.stratum_2 AS num_stratum_2,
		num.stratum_3 AS num_stratum_3,
		num.stratum_4 AS num_stratum_4,
		num.count_value AS num_count_value,
		denom.count_value AS denom_count_value
	FROM (
    SELECT CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, CAST(stratum_3 as bigint) stratum_3, cast(stratum_4 as bigint) stratum_4, count_value
		FROM results.achilles_results
		WHERE analysis_id = 904
			AND stratum_3 IN ('8507', '8532')
		group by stratum_1, stratum_2, stratum_3, stratum_4, count_value
		) num
	INNER JOIN (
    SELECT CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, CAST(stratum_3 as bigint) stratum_3, cast(stratum_4 as bigint) stratum_4, count_value
		FROM results.achilles_results
		WHERE analysis_id = 116
			AND stratum_2 IN ('8507', '8532')
		group by stratum_1, stratum_2, stratum_3, stratum_4, count_value
		) denom
		ON num.stratum_2 = denom.stratum_1
			AND num.stratum_3 = denom.stratum_2
			AND num.stratum_4 = denom.stratum_3
	) tmp
INNER JOIN @vocab_database_schema.concept c1
	ON num_stratum_1 = c1.concept_id
INNER JOIN @vocab_database_schema.concept c2
	ON num_stratum_3 = c2.concept_id
ORDER BY c1.concept_id,
	num_stratum_2


-- ---- export/drugera/sqlPrevalenceByMonth.sql ----
select c1.concept_id as concept_id,
	num.stratum_2 as x_calendar_month,
	ROUND(CAST(1000*(1.0*num.count_value/denom.count_value) AS NUMERIC),5) as y_prevalence_1000pp
from 
	(select CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, count_value from results.achilles_results where analysis_id = 902 GROUP BY analysis_id, stratum_1, stratum_2, count_value) num
	inner join
	(select CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 117 GROUP BY analysis_id, stratum_1, count_value) denom
	on num.stratum_2 = denom.stratum_1  
	inner join @vocab_database_schema.concept c1 on num.stratum_1 = c1.concept_id


-- ---- export/location/sqlLocationTable.sql ----
WITH denom AS (
    SELECT 
        count_value 
    FROM 
        results.achilles_results 
    WHERE 
        analysis_id = 1
)
SELECT 
    c.analysis_id AS analysis_id,
    c.stratum_1 AS location_name,
    c.stratum_2 AS location_id,
    c.count_value AS count_persons,
    1.0 * c.count_value / denom.count_value AS percent_persons
FROM 
    results.achilles_results c,
    denom
WHERE 
    c.analysis_id BETWEEN 1100 AND 1103;

-- ---- export/measurement/sqlAgeAtFirstOccurrence.sql ----
select c1.concept_id as CONCEPT_ID,
	c2.concept_name as CATEGORY,
	ard1.min_value as MIN_VALUE,
	ard1.p10_value as P10_VALUE,
	ard1.p25_value as P25_VALUE,
	ard1.median_value as MEDIAN_VALUE,
	ard1.p75_value as P75_VALUE,
	ard1.p90_value as P90_VALUE,
	ard1.max_value as MAX_VALUE
from (
  select cast(stratum_1 as bigint) stratum_1, cast(stratum_2 as bigint) stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value
  FROM results.achilles_results_dist
  where analysis_id = 1806
  GROUP BY analysis_id, stratum_1, stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value 
) ard1
inner join @vocab_database_schema.concept c1 on ard1.stratum_1 = c1.concept_id
inner join @vocab_database_schema.concept c2 on ard1.stratum_2 = c2.concept_id


-- ---- export/measurement/sqlFrequencyDistribution.sql ----
select c1.concept_id as CONCEPT_ID, 
	c1.concept_name as CONCEPT_NAME,
	cast(ROUND(CAST((100.0*num.count_value / denom.count_value) AS NUMERIC),0) as bigint) as Y_NUM_PERSONS,
	num.stratum_2 as X_COUNT
from 
	(select count_value from results.achilles_results where analysis_id = 1) denom,
	(select CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, count_value 
	from results.achilles_results
	where analysis_id = 1891) num
	inner join @vocab_database_schema.concept c1 on num.stratum_1 = c1.concept_id
	order by num.stratum_2


-- ---- export/measurement/sqlLowerLimitDistribution.sql ----
select c1.concept_id as concept_id,
	c2.concept_name as category,
	ard1.min_value as min_value,
	ard1.p10_value as P10_value,
	ard1.p25_value as P25_value,
	ard1.median_value as median_value,
	ard1.p75_value as P75_value,
	ard1.p90_value as P90_value,
	ard1.max_value as max_value
from (
  select cast(stratum_1 as bigint) stratum_1, cast(stratum_2 as bigint) stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value
  FROM results.achilles_results_dist
  where analysis_id = 1816 and count_value > 0
  GROUP BY analysis_id, stratum_1, stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value 
) ard1
inner join @vocab_database_schema.concept c1 on ard1.stratum_1 = c1.concept_id
inner join @vocab_database_schema.concept c2 on ard1.stratum_2 = c2.concept_id


-- ---- export/measurement/sqlMeasurementTable.sql ----
select concept.concept_id,
	concept.concept_name,
  	ar1.count_value as num_persons, 
	ROUND(CAST(1.0*ar1.count_value / denom.count_value AS NUMERIC),5) as percent_persons,
	ROUND(CAST(1.0*ar2.count_value / ar1.count_value AS NUMERIC),5) as records_per_person,
	ar3.stratum_3 as percent_missing_values
from 
	(select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 1800 GROUP BY analysis_id, stratum_1, count_value) ar1
	inner join
	(select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 1801 GROUP BY analysis_id, stratum_1, count_value) ar2
	on ar1.stratum_1 = ar2.stratum_1
	left join
	(select cast(stratum_1 as bigint) stratum_1, ROUND(CAST(cast(stratum_3 as NUMERIC) AS NUMERIC),4) as stratum_3 from results.achilles_results where analysis_id = 1833) ar3
	on ar2.stratum_1 = ar3.stratum_1
	inner join
	(
		select concept_id, concept_name
		from @vocab_database_schema.concept
		where domain_id = 'Measurement'
	) concept
	on concept.concept_id = ar1.stratum_1 and concept.concept_id = ar2.stratum_1,
	(select count_value from results.achilles_results where analysis_id = 1) denom
order by ar1.count_value desc


-- ---- export/measurement/sqlMeasurementTreemap.sql ----
select 	concept_hierarchy.concept_id,
	concat(COALESCE(concept_hierarchy.level3_concept_name,'NA'), 
	'||', COALESCE(concept_hierarchy.level2_concept_name,'NA'),
	'||', COALESCE(concept_hierarchy.level1_concept_name,'NA'),
	'||', COALESCE(concept_hierarchy.concept_name,'NA')) as concept_path,
	ar1.count_value as num_persons, 
	1.0*ar1.count_value / denom.count_value as percent_persons,
	1.0*ar2.count_value / ar1.count_value as records_per_person
from (select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 1800 GROUP BY analysis_id, stratum_1, count_value) ar1
	inner join
	(select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 1801 GROUP BY analysis_id, stratum_1, count_value) ar2
	on ar1.stratum_1 = ar2.stratum_1
	inner join
	(
		select m.concept_id, m.concept_name, max(c1.concept_name) as level1_concept_name, max(c2.concept_name) as level2_concept_name, max(c3.concept_name) as level3_concept_name
		from
		(
		select distinct concept_id, concept_name
		from @vocab_database_schema.concept c
		join cdm.measurement m on c.concept_id = m.measurement_concept_id
		) m left join @vocab_database_schema.concept_ancestor ca1 on m.concept_id = ca1.DESCENDANT_CONCEPT_ID and ca1.min_levels_of_separation = 1
		left join @vocab_database_schema.concept c1 on ca1.ANCESTOR_CONCEPT_ID = c1.concept_id
		left join @vocab_database_schema.concept_ancestor ca2 on c1.concept_id = ca2.DESCENDANT_CONCEPT_ID and ca2.min_levels_of_separation = 1
		left join @vocab_database_schema.concept c2 on ca2.ANCESTOR_CONCEPT_ID = c2.concept_id
		left join @vocab_database_schema.concept_ancestor ca3 on c2.concept_id = ca3.DESCENDANT_CONCEPT_ID and ca3.min_levels_of_separation = 1
		left join @vocab_database_schema.concept c3 on ca3.ANCESTOR_CONCEPT_ID = c3.concept_id
		group by m.concept_id, m.concept_name
	) concept_hierarchy on ar1.stratum_1 = concept_hierarchy.concept_id
	, (select count_value from results.achilles_results where analysis_id = 1) denom
order by ar1.count_value desc


-- ---- export/measurement/sqlMeasurementValueDistribution.sql ----
select c1.concept_id as concept_id,
	c2.concept_name as category,
	ard1.min_value as min_value,
	ard1.p10_value as P10_value,
	ard1.p25_value as P25_value,
	ard1.median_value as median_value,
	ard1.p75_value as P75_value,
	ard1.p90_value as P90_value,
	ard1.max_value as max_value,
	ard1.stratum_2 as unit_concept_id
from (
  select cast(stratum_1 as bigint) stratum_1, cast(stratum_2 as bigint) stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value
  FROM results.achilles_results_dist
  where analysis_id = 1815 and count_value > 0
  GROUP BY analysis_id, stratum_1, stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value 
) ard1
inner join @vocab_database_schema.concept c1 on ard1.stratum_1 = c1.concept_id
inner join @vocab_database_schema.concept c2 on ard1.stratum_2 = c2.concept_id


-- ---- export/measurement/sqlMeasurementsByType.sql ----
select c1.concept_id as MEASUREMENT_CONCEPT_ID, 
  c1.concept_name as MEASUREMENT_CONCEPT_NAME, 
	c2.concept_id as CONCEPT_ID,
	c2.concept_name as CONCEPT_NAME, 
	ar1.count_value as COUNT_VALUE
from (
  select cast(stratum_1 as bigint) stratum_1, cast(stratum_2 as bigint) stratum_2, count_value
  FROM results.achilles_results
  where analysis_id = 1805
  GROUP BY analysis_id, stratum_1, stratum_2, count_value 
) ar1
inner join @vocab_database_schema.concept c1 on ar1.stratum_1 = c1.concept_id
inner join @vocab_database_schema.concept c2 on ar1.stratum_2 = c2.concept_id


-- ---- export/measurement/sqlPrevalenceByGenderAgeYear.sql ----
SELECT c1.concept_id AS concept_id,
	c1.concept_name as concept_name,
  concat(cast(num_stratum_4 * 10 AS VARCHAR), '-', cast((num_stratum_4 + 1) * 10 - 1 AS VARCHAR)) AS trellis_name, --age decile
	c2.concept_name AS series_name,  --gender
	num_stratum_2 AS x_calendar_year, -- calendar year, note, there could be blanks
	ROUND(CAST(1000 * (1.0 * num_count_value / denom_count_value) AS NUMERIC),5) AS y_prevalence_1000pp --prevalence, per 1000 persons
FROM (
	SELECT num.stratum_1 AS num_stratum_1,
		num.stratum_2 AS num_stratum_2,
		num.stratum_3 AS num_stratum_3,
		num.stratum_4 AS num_stratum_4,
		num.count_value AS num_count_value,
		denom.count_value AS denom_count_value
	FROM (
    SELECT CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, CAST(stratum_3 as bigint) stratum_3, cast(stratum_4 as bigint) stratum_4, count_value
		FROM results.achilles_results
		WHERE analysis_id = 1804
			AND stratum_3 IN ('8507', '8532')
		group by stratum_1, stratum_2, stratum_3, stratum_4, count_value
		) num
	INNER JOIN (
    SELECT CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, CAST(stratum_3 as bigint) stratum_3, cast(stratum_4 as bigint) stratum_4, count_value
		FROM results.achilles_results
		WHERE analysis_id = 116
			AND stratum_2 IN ('8507', '8532')
		group by stratum_1, stratum_2, stratum_3, stratum_4, count_value
		) denom
		ON num.stratum_2 = denom.stratum_1
			AND num.stratum_3 = denom.stratum_2
			AND num.stratum_4 = denom.stratum_3
	) tmp
INNER JOIN @vocab_database_schema.concept c1
	ON num_stratum_1 = c1.concept_id
INNER JOIN @vocab_database_schema.concept c2
	ON num_stratum_3 = c2.concept_id
ORDER BY c1.concept_id,
	num_stratum_2


-- ---- export/measurement/sqlPrevalenceByMonth.sql ----
select c1.concept_id as CONCEPT_ID,  --all rows for all concepts, but you may split by conceptid
	c1.concept_name as CONCEPT_NAME,
	num.stratum_2 as X_CALENDAR_MONTH,   -- calendar year, note, there could be blanks
	ROUND(CAST(1000*(1.0*num.count_value/denom.count_value) AS NUMERIC),5) as Y_PREVALENCE_1000PP  --prevalence, per 1000 persons
from 
	(select CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, count_value from results.achilles_results where analysis_id = 1802 GROUP BY analysis_id, stratum_1, stratum_2, count_value) num
	inner join
	(select CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 117 GROUP BY analysis_id, stratum_1, count_value) denom on num.stratum_2 = denom.stratum_1  --calendar year
	inner join @vocab_database_schema.concept c1 on num.stratum_1 = c1.concept_id


-- ---- export/measurement/sqlRecordsByUnit.sql ----
select c1.concept_id as MEASUREMENT_CONCEPT_ID, 
	c1.concept_name as MEASUREMENT_CONCEPT_NAME,
	c2.concept_id as concept_id,
	c2.concept_name as concept_name, 
	ar1.count_value as count_value,
	ar1.stratum_2 as unit_concept_id
from (
  select cast(stratum_1 as bigint) stratum_1, cast(stratum_2 as bigint) stratum_2, count_value
  FROM results.achilles_results
  where analysis_id = 1807
  GROUP BY analysis_id, stratum_1, stratum_2, count_value
) ar1
inner join @vocab_database_schema.concept c1 on ar1.stratum_1 = c1.concept_id
inner join @vocab_database_schema.concept c2 on ar1.stratum_2 = c2.concept_id

-- ---- export/measurement/sqlUpperLimitDistribution.sql ----
select c1.concept_id as concept_id,
	c2.concept_name as category,
	ard1.min_value as min_value,
	ard1.p10_value as P10_value,
	ard1.p25_value as P25_value,
	ard1.median_value as median_value,
	ard1.p75_value as P75_value,
	ard1.p90_value as P90_value,
	ard1.max_value as max_value
from (
  select cast(stratum_1 as bigint) stratum_1, cast(stratum_2 as bigint) stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value
  FROM results.achilles_results_dist
  where analysis_id = 1817 and count_value > 0
  GROUP BY analysis_id, stratum_1, stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value 
) ard1
inner join @vocab_database_schema.concept c1 on ard1.stratum_1 = c1.concept_id
inner join @vocab_database_schema.concept c2 on ard1.stratum_2 = c2.concept_id


-- ---- export/measurement/sqlValuesRelativeToNorm.sql ----
select c1.concept_id as MEASUREMENT_CONCEPT_ID, 
	c1.concept_name as MEASUREMENT_CONCEPT_NAME,
	c2.concept_id as concept_id,
	concat(c2.concept_name, ': ', ar1.stratum_3) as concept_name, 
	ar1.count_value as count_value
from (
  select cast(stratum_1 as bigint) stratum_1, cast(stratum_2 as bigint) stratum_2, stratum_3, count_value
  FROM results.achilles_results
  where analysis_id = 1818
  GROUP BY analysis_id, stratum_1, stratum_2, stratum_3, count_value
) ar1
inner join @vocab_database_schema.concept c1 on ar1.stratum_1 = c1.concept_id
inner join @vocab_database_schema.concept c2 on ar1.stratum_2 = c2.concept_id


-- ---- export/metadata/sqlCdmSource.sql ----
select *
from cdm.cdm_source


-- ---- export/metadata/sqlMetadata.sql ----
select *
from cdm.metadata


-- ---- export/observation/sqlAgeAtFirstOccurrence.sql ----
select c1.concept_id as CONCEPT_ID,
	c2.concept_name as CATEGORY,
	ard1.min_value as MIN_VALUE,
	ard1.p10_value as P10_VALUE,
	ard1.p25_value as P25_VALUE,
	ard1.median_value as MEDIAN_VALUE,
	ard1.p75_value as P75_VALUE,
	ard1.p90_value as P90_VALUE,
	ard1.max_value as MAX_VALUE
from (
  select cast(stratum_1 as bigint) stratum_1, cast(stratum_2 as bigint) stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value
  FROM results.achilles_results_dist
  where analysis_id = 806
  GROUP BY analysis_id, stratum_1, stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value 
) ard1
inner join @vocab_database_schema.concept c1 on ard1.stratum_1 = c1.concept_id
inner join @vocab_database_schema.concept c2 on ard1.stratum_2 = c2.concept_id


-- ---- export/observation/sqlFrequencyDistribution.sql ----
select c1.concept_id as CONCEPT_ID, 
	c1.concept_name as CONCEPT_NAME,
	cast(ROUND(CAST((100.0*num.count_value / denom.count_value) AS NUMERIC),0) as bigint) as Y_NUM_PERSONS,
	num.stratum_2 as X_COUNT
from 
	(select count_value from results.achilles_results where analysis_id = 1) denom,
	(select CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, count_value 
	from results.achilles_results
	where analysis_id = 891) num
	inner join @vocab_database_schema.concept c1 on num.stratum_1 = c1.concept_id
	order by num.stratum_2


-- ---- export/observation/sqlObservationTable.sql ----
select concept.concept_id,
	concept.concept_name,
  	ar1.count_value as num_persons, 
	ROUND(CAST(1.0*ar1.count_value / denom.count_value AS NUMERIC),5) as percent_persons,
	ROUND(CAST(1.0*ar2.count_value / ar1.count_value AS NUMERIC),5) as records_per_person
from 
	(select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 800 GROUP BY analysis_id, stratum_1, count_value) ar1
	inner join
	(select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 801 GROUP BY analysis_id, stratum_1, count_value) ar2
	on ar1.stratum_1 = ar2.stratum_1
	inner join
	(
		select concept_id, concept_name
		from @vocab_database_schema.concept
		where domain_id = 'Observation'
	) concept
	on concept.concept_id = ar1.stratum_1 and concept.concept_id = ar2.stratum_1,
	(select count_value from results.achilles_results where analysis_id = 1) denom
order by ar1.count_value desc


-- ---- export/observation/sqlObservationTreemap.sql ----
select 	concept_hierarchy.concept_id,
	concat(COALESCE(concept_hierarchy.level3_concept_name,'NA'),
	'||', COALESCE(concept_hierarchy.level2_concept_name,'NA'),
	'||', COALESCE(concept_hierarchy.level1_concept_name,'NA'),
	'||', COALESCE(concept_hierarchy.concept_name,'NA')) as concept_path,
	ar1.count_value as num_persons, 
	1.0*ar1.count_value / denom.count_value as percent_persons,
	1.0*ar2.count_value / ar1.count_value as records_per_person
from (select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 800 GROUP BY analysis_id, stratum_1, count_value) ar1
	inner join
	(select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 801 GROUP BY analysis_id, stratum_1, count_value) ar2
	on ar1.stratum_1 = ar2.stratum_1
	inner join
	(
		select obs.concept_id, obs.concept_name, max(c1.concept_name) as level1_concept_name, max(c2.concept_name) as level2_concept_name, max(c3.concept_name) as level3_concept_name
		from
		(
			select concept_id, concept_name
			from @vocab_database_schema.concept
			where domain_id = 'Observation'
		) obs left join @vocab_database_schema.concept_ancestor ca1 on obs.concept_id = ca1.DESCENDANT_CONCEPT_ID and ca1.min_levels_of_separation = 1
		left join @vocab_database_schema.concept c1 on ca1.ANCESTOR_CONCEPT_ID = c1.concept_id
		left join @vocab_database_schema.concept_ancestor ca2 on c1.concept_id = ca2.DESCENDANT_CONCEPT_ID and ca2.min_levels_of_separation = 1
		left join @vocab_database_schema.concept c2 on ca2.ANCESTOR_CONCEPT_ID = c2.concept_id
		left join @vocab_database_schema.concept_ancestor ca3 on c2.concept_id = ca3.DESCENDANT_CONCEPT_ID and ca3.min_levels_of_separation = 1
		left join @vocab_database_schema.concept c3 on ca3.ANCESTOR_CONCEPT_ID = c3.concept_id
		group by obs.concept_id, obs.concept_name
	) concept_hierarchy on ar1.stratum_1 = concept_hierarchy.concept_id
	, (select count_value from results.achilles_results where analysis_id = 1) denom
order by ar1.count_value desc


-- ---- export/observation/sqlObservationsByType.sql ----
select c1.concept_id as OBSERVATION_CONCEPT_ID, 
  c1.concept_name as OBSERVATION_CONCEPT_NAME, 
	c2.concept_id as CONCEPT_ID,
	c2.concept_name as CONCEPT_NAME, 
	ar1.count_value as COUNT_VALUE
from (
  select cast(stratum_1 as bigint) stratum_1, cast(stratum_2 as bigint) stratum_2, count_value
  from results.achilles_results
  where analysis_id = 805
  GROUP BY analysis_id, stratum_1, stratum_2, count_value
) ar1
inner join @vocab_database_schema.concept c1 on ar1.stratum_1 = c1.concept_id
inner join @vocab_database_schema.concept c2 on ar1.stratum_2 = c2.concept_id


-- ---- export/observation/sqlPrevalenceByGenderAgeYear.sql ----
SELECT c1.concept_id AS concept_id,
	c1.concept_name as concept_name,
  concat(cast(num_stratum_4 * 10 AS VARCHAR), '-', cast((num_stratum_4 + 1) * 10 - 1 AS VARCHAR)) AS trellis_name, --age decile
	c2.concept_name AS series_name,  --gender
	num_stratum_2 AS x_calendar_year, -- calendar year, note, there could be blanks
	ROUND(CAST(1000 * (1.0 * num_count_value / denom_count_value) AS NUMERIC),5) AS y_prevalence_1000pp --prevalence, per 1000 persons
FROM (
	SELECT num.stratum_1 AS num_stratum_1,
		num.stratum_2 AS num_stratum_2,
		num.stratum_3 AS num_stratum_3,
		num.stratum_4 AS num_stratum_4,
		num.count_value AS num_count_value,
		denom.count_value AS denom_count_value
	FROM (
    SELECT CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, CAST(stratum_3 as bigint) stratum_3, cast(stratum_4 as bigint) stratum_4, count_value
		FROM results.achilles_results
		WHERE analysis_id = 804
			AND stratum_3 IN ('8507', '8532')
		group by stratum_1, stratum_2, stratum_3, stratum_4, count_value
		) num
	INNER JOIN (
    SELECT CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, CAST(stratum_3 as bigint) stratum_3, cast(stratum_4 as bigint) stratum_4, count_value
		FROM results.achilles_results
		WHERE analysis_id = 116
			AND stratum_2 IN ('8507', '8532')
		group by stratum_1, stratum_2, stratum_3, stratum_4, count_value
		) denom
		ON num.stratum_2 = denom.stratum_1
			AND num.stratum_3 = denom.stratum_2
			AND num.stratum_4 = denom.stratum_3
	) tmp
INNER JOIN @vocab_database_schema.concept c1
	ON num_stratum_1 = c1.concept_id
INNER JOIN @vocab_database_schema.concept c2
	ON num_stratum_3 = c2.concept_id
ORDER BY c1.concept_id,
	num_stratum_2


-- ---- export/observation/sqlPrevalenceByMonth.sql ----
select c1.concept_id as CONCEPT_ID,  --all rows for all concepts, but you may split by conceptid
	c1.concept_name as CONCEPT_NAME,
	num.stratum_2 as X_CALENDAR_MONTH,   -- calendar year, note, there could be blanks
	ROUND(CAST(1000*(1.0*num.count_value/denom.count_value) AS NUMERIC),5) as Y_PREVALENCE_1000PP  --prevalence, per 1000 persons
from 
	(select CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, count_value from results.achilles_results where analysis_id = 802 GROUP BY analysis_id, stratum_1, stratum_2, count_value) num
	inner join
	(select CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 117 GROUP BY analysis_id, stratum_1, count_value) denom on num.stratum_2 = denom.stratum_1  --calendar year
	inner join @vocab_database_schema.concept c1 on num.stratum_1 = c1.concept_id


-- ---- export/observationperiod/ageatfirst.sql ----
select cast(ar1.stratum_1 as bigint) as interval_index, 
	ar1.count_value as count_value, 
	ROUND(CAST(1.0*ar1.count_value / denom.count_value AS NUMERIC),5) as percent_value
from 
(
	select * from results.achilles_results where analysis_id = 101
) ar1,
(
	select count_value from results.achilles_results where analysis_id = 1
) denom


-- ---- export/observationperiod/agebygender.sql ----
select c1.concept_name as Category,
	ard1.min_value as min_value,
	ard1.p10_value as p10_value,
	ard1.p25_value as p25_value,
	ard1.median_value as median_value,
	ard1.p75_value as p75_value,
	ard1.p90_value as p90_value,
	ard1.max_value as max_value
from (
  select cast(stratum_1 as bigint) stratum_1, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value
  FROM results.achilles_results_dist
  where analysis_id = 104
  GROUP BY analysis_id, stratum_1, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value 
) ard1
inner join @vocab_database_schema.concept c1 on ard1.stratum_1 = c1.concept_id


-- ---- export/observationperiod/cumulativeduration.sql ----
select 'Length of observation' as series_name, 
	ar1.stratum_1*30 as x_length_of_observation, 
	ROUND(CAST(1.0*sum(ar2.count_value) / denom.count_value AS NUMERIC),5) as y_percent_persons
from (select analysis_id, cast(stratum_1 as bigint) stratum_1 from results.achilles_results where analysis_id = 108 GROUP BY analysis_id, stratum_1) ar1
inner join
(
	select analysis_id, cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 108 GROUP BY analysis_id, stratum_1, count_value
) ar2 on ar1.analysis_id = ar2.analysis_id and ar1.stratum_1 <= ar2.stratum_1,
(
	select count_value from results.achilles_results where analysis_id = 1
) denom
group by ar1.stratum_1, denom.count_value
order by ar1.stratum_1*30 asc


-- ---- export/observationperiod/observationlength_data.sql ----
select cast(ar1.stratum_1 as bigint) as interval_index, 
	ar1.count_value as count_value, 
	ROUND(CAST(1.0*ar1.count_value / denom.count_value AS NUMERIC),5) as percent_value
from results.ACHILLES_analysis aa1
inner join results.achilles_results ar1 on aa1.analysis_id = ar1.analysis_id,
(
	select count_value from results.achilles_results where analysis_id = 1
) denom
where aa1.analysis_id = 108


-- ---- export/observationperiod/observationlength_stats.sql ----
select  min(cast(ar1.stratum_1 as bigint)) * 30 as min_value, 
	max(cast(ar1.stratum_1 as bigint)) * 30 as max_value, 
	30 as interval_size
from results.ACHILLES_analysis aa1
inner join results.achilles_results ar1 on aa1.analysis_id = ar1.analysis_id,
(
	select count_value from results.achilles_results where analysis_id = 1
) denom
where aa1.analysis_id = 108


-- ---- export/observationperiod/observationlengthbyage.sql ----
 select concat(cast(cast(ard1.stratum_1 as bigint)*10 as varchar), '-', cast((cast(ard1.stratum_1 as bigint)+1)*10-1 as varchar))  as category,
  ard1.min_value as min_value,
  ard1.p10_value as p10_value,
  ard1.p25_value as p25_value,
  ard1.median_value as median_value,
  ard1.p75_value as p75_value,
  ard1.p90_value as p90_value,
  ard1.max_value as max_value
from results.achilles_results_dist ard1
where ard1.analysis_id = 107


-- ---- export/observationperiod/observationlengthbygender.sql ----
select c1.concept_name as category,
  ard1.min_value as min_value,
  ard1.p10_value as p10_value,
  ard1.p25_value as p25_value,
  ard1.median_value as median_value,
  ard1.p75_value as p75_value,
  ard1.p90_value as p90_value,
  ard1.max_value as max_value
from (
  select cast(stratum_1 as bigint) stratum_1, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value
  FROM results.achilles_results_dist
  where analysis_id = 106
  GROUP BY analysis_id, stratum_1, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value 
) ard1
inner join @vocab_database_schema.concept c1 on ard1.stratum_1 = c1.concept_id


-- ---- export/observationperiod/observedbymonth.sql ----
select ar1.stratum_1 as month_year, 
  ar1.count_value as count_value, 
	ROUND(CAST(1.0*ar1.count_value / denom.count_value AS NUMERIC),5) as percent_value
from (select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 110 GROUP BY analysis_id, stratum_1, count_value) ar1,
	(select count_value from results.achilles_results where analysis_id = 1) denom


-- ---- export/observationperiod/observedbyyear_data.sql ----
select cast(ar1.stratum_1 as bigint) - MinValue.MinValue as interval_index, 
  ar1.count_value as count_value, 
  ROUND(CAST(1.0*ar1.count_value / denom.count_value AS NUMERIC),5) as percent_value
from 
(
	select * from results.achilles_results where analysis_id = 109
) ar1,
(
	select min(cast(stratum_1 as bigint)) as MinValue 
	from results.achilles_results where analysis_id = 109
) MinValue,
(
	select count_value from results.achilles_results where analysis_id = 1
) denom


-- ---- export/observationperiod/observedbyyear_stats.sql ----
select min(cast(ar1.stratum_1 as bigint)) as min_value,
  max(cast(ar1.stratum_1 as bigint)) as max_value,
  1 as interval_size
from results.achilles_results ar1
where ar1.analysis_id = 109


-- ---- export/observationperiod/periodsperperson.sql ----
select row_number() over (order by ar1.stratum_1) as concept_id, 
	ar1.stratum_1 as concept_name, 
	ar1.count_value as count_value
from results.achilles_results ar1
where ar1.analysis_id = 113


-- ---- export/performance/sqlAchillesPerformance.sql ----
select ap.analysis_id, aa.analysis_name, aa.category, ap.elapsed_seconds elapsed_seconds
from results.ACHILLES_ANALYSIS aa
join results.ACHILLES_RESULTS ar on aa.analysis_id + 2000000 = ar.analysis_id
join results.ACHILLES_PERFORMANCE ap on ap.analysis_id = aa.analysis_id
union
select ap.analysis_id, aa.analysis_name, aa.category, ap.elapsed_seconds elapsed_seconds
from results.ACHILLES_ANALYSIS aa
join results.ACHILLES_RESULTS_DIST ar on aa.analysis_id + 2000000 = ar.analysis_id
join results.ACHILLES_PERFORMANCE ap on ap.analysis_id = aa.analysis_id


-- ---- export/person/ethnicity.sql ----
select c1.concept_id as concept_id, 
  c1.concept_name as concept_name, 
	ar1.count_value as count_value
from (
  select cast(stratum_1 as bigint) stratum_1, count_value
  from results.achilles_results
  where analysis_id = 5
  GROUP BY analysis_id, stratum_1, count_value
) ar1
inner join @vocab_database_schema.concept c1 on ar1.stratum_1 = c1.concept_id


-- ---- export/person/gender.sql ----
select c1.concept_id as concept_id, 
  c1.concept_name as concept_name, 
	ar1.count_value as count_value
from (
  select cast(stratum_1 as bigint) stratum_1, count_value
  from results.achilles_results
  where analysis_id = 2 
  GROUP BY analysis_id, stratum_1, count_value
) ar1 
inner join @vocab_database_schema.concept c1 on ar1.stratum_1 = c1.concept_id
where c1.concept_id in (8507, 8532)


-- ---- export/person/population.sql ----
select * from (
  select aa1.analysis_name as attribute_name, 
  ar1.stratum_1 as attribute_value
  from results.ACHILLES_analysis aa1
  inner join
  results.achilles_results ar1
  on aa1.analysis_id = ar1.analysis_id
  where aa1.analysis_id = 0
  union
  select aa1.analysis_name as attribute_name, 
  cast(ar1.count_value as varchar) as attribute_value
  from results.ACHILLES_analysis aa1
  inner join
  results.achilles_results ar1
  on aa1.analysis_id = ar1.analysis_id
  where aa1.analysis_id = 1
) sq
order by attribute_name desc


-- ---- export/person/population_age_gender.sql ----
select c1.concept_id as concept_id, 
  	c1.concept_name as concept_name, 
  	ar1.stratum_2 as age,
	  ar1.count_value as count_value
from (
  select cast(stratum_1 as bigint) stratum_1,
	cast(stratum_2 as bigint) stratum_2, 
	count_value
  from results.achilles_results
  where analysis_id = 102
) ar1
inner join @vocab_database_schema.concept c1 on ar1.stratum_1 = c1.concept_id


-- ---- export/person/race.sql ----
select c1.concept_id as concept_id, 
  c1.concept_name as concept_name, 
	ar1.count_value as count_value
from (
  select cast(stratum_1 as bigint) stratum_1, count_value
  from results.achilles_results
  where analysis_id = 4
  GROUP BY analysis_id, stratum_1, count_value
) ar1
inner join @vocab_database_schema.concept c1 on ar1.stratum_1 = c1.concept_id


-- ---- export/person/yearofbirth.sql ----
select cast(ar.stratum_1 as bigint) as year, count_value as count_person
from results.achilles_results ar
where ar.analysis_id = 3


-- ---- export/person/yearofbirth_data.sql ----
select ar1.stratum_1 - MinValue.MinValue as interval_index, 
  ar1.count_value as count_value, 
	ROUND(CAST(1.0*ar1.count_value / denom.count_value AS NUMERIC),5) as percent_value
from (select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 3 GROUP BY analysis_id, stratum_1, count_value) ar1,
	(select min(cast(stratum_1 as bigint)) as MinValue from results.achilles_results where analysis_id = 3) MinValue,
	(select count_value from results.achilles_results where analysis_id = 1) denom
order by ar1.stratum_1 asc


-- ---- export/person/yearofbirth_stats.sql ----
select min(cast(ar1.stratum_1 as bigint)) as min_value,
  max(cast(ar1.stratum_1 as bigint)) as max_value,
	1 as interval_size
from results.achilles_results ar1
where ar1.analysis_id = 3


-- ---- export/procedure/sqlAgeAtFirstOccurrence.sql ----
  select c1.concept_id as concept_id,
    c2.concept_name as category,
  	ard1.min_value as min_value,
  	ard1.p10_value as p10_value,
  	ard1.p25_value as p25_value,
  	ard1.median_value as median_value,
  	ard1.p75_value as p75_value,
  	ard1.p90_value as p90_value,
  	ard1.max_value as max_value
from (
  select cast(stratum_1 as bigint) stratum_1, cast(stratum_2 as bigint) stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value
  FROM results.achilles_results_dist
  where analysis_id = 606
  GROUP BY analysis_id, stratum_1, stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value 
) ard1
inner join @vocab_database_schema.concept c1 on ard1.stratum_1 = c1.concept_id
inner join @vocab_database_schema.concept c2 on ard1.stratum_2 = c2.concept_id


-- ---- export/procedure/sqlFrequencyDistribution.sql ----
select c1.concept_id as CONCEPT_ID, 
	c1.concept_name as CONCEPT_NAME,
	cast(ROUND(CAST((100.0*num.count_value / denom.count_value) AS NUMERIC),0) as bigint) as Y_NUM_PERSONS,
	num.stratum_2 as X_COUNT
from 
	(select count_value from results.achilles_results where analysis_id = 1) denom,
	(select CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, count_value 
	from results.achilles_results
	where analysis_id = 691) num
	inner join @vocab_database_schema.concept c1 on num.stratum_1 = c1.concept_id
	order by num.stratum_2


-- ---- export/procedure/sqlPrevalenceByGenderAgeYear.sql ----
SELECT c1.concept_id AS concept_id,
	c1.concept_name as concept_name,
  concat(cast(num_stratum_4 * 10 AS VARCHAR), '-', cast((num_stratum_4 + 1) * 10 - 1 AS VARCHAR)) AS trellis_name, --age decile
	c2.concept_name AS series_name,  --gender
	num_stratum_2 AS x_calendar_year, -- calendar year, note, there could be blanks
	ROUND(CAST(1000 * (1.0 * num_count_value / denom_count_value) AS NUMERIC),5) AS y_prevalence_1000pp --prevalence, per 1000 persons
FROM (
	SELECT num.stratum_1 AS num_stratum_1,
		num.stratum_2 AS num_stratum_2,
		num.stratum_3 AS num_stratum_3,
		num.stratum_4 AS num_stratum_4,
		num.count_value AS num_count_value,
		denom.count_value AS denom_count_value
	FROM (
    SELECT CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, CAST(stratum_3 as bigint) stratum_3, cast(stratum_4 as bigint) stratum_4, count_value
		FROM results.achilles_results
		WHERE analysis_id = 604
			AND stratum_3 IN ('8507', '8532')
		group by stratum_1, stratum_2, stratum_3, stratum_4, count_value
		) num
	INNER JOIN (
    SELECT CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, CAST(stratum_3 as bigint) stratum_3, cast(stratum_4 as bigint) stratum_4, count_value
		FROM results.achilles_results
		WHERE analysis_id = 116
			AND stratum_2 IN ('8507', '8532')
		group by stratum_1, stratum_2, stratum_3, stratum_4, count_value
		) denom
		ON num.stratum_2 = denom.stratum_1
			AND num.stratum_3 = denom.stratum_2
			AND num.stratum_4 = denom.stratum_3
	) tmp
INNER JOIN @vocab_database_schema.concept c1
	ON num_stratum_1 = c1.concept_id
INNER JOIN @vocab_database_schema.concept c2
	ON num_stratum_3 = c2.concept_id
ORDER BY c1.concept_id,
	num_stratum_2


-- ---- export/procedure/sqlPrevalenceByMonth.sql ----
  select c1.concept_id as concept_id,  
    c1.concept_name as concept_name,
  	num.stratum_2 as x_calendar_month,   -- calendar year, note, there could be blanks
  	ROUND(CAST(1000*(1.0*num.count_value/denom.count_value) AS NUMERIC),5) as y_prevalence_1000pp  --prevalence, per 1000 persons
from 
	(select CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, count_value from results.achilles_results where analysis_id = 602 GROUP BY analysis_id, stratum_1, stratum_2, count_value) num
	inner join
	(select CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 117 GROUP BY analysis_id, stratum_1, count_value)
	denom on num.stratum_2 = denom.stratum_1  --calendar year
	inner join @vocab_database_schema.concept c1 on num.stratum_1 = c1.concept_id
ORDER BY num.stratum_2


-- ---- export/procedure/sqlProcedureTable.sql ----
select concept.concept_id,
	concept.concept_name,
  	ar1.count_value as num_persons, 
	ROUND(CAST(1.0*ar1.count_value / denom.count_value AS NUMERIC),5) as percent_persons,
	ROUND(CAST(1.0*ar2.count_value / ar1.count_value AS NUMERIC),5) as records_per_person
from 
	(select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 600 GROUP BY analysis_id, stratum_1, count_value) ar1
	inner join
	(select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 601 GROUP BY analysis_id, stratum_1, count_value) ar2
	on ar1.stratum_1 = ar2.stratum_1
	inner join
	(
		select concept_id, concept_name
		from @vocab_database_schema.concept
		where domain_id = 'Procedure'
	) concept
	on concept.concept_id = ar1.stratum_1 and concept.concept_id = ar2.stratum_1,
	(select count_value from results.achilles_results where analysis_id = 1) denom
order by ar1.count_value desc


-- ---- export/procedure/sqlProcedureTreemap.sql ----
select 	concept_hierarchy.concept_id,
	concat(COALESCE(concept_hierarchy.level4_concept_name,'NA'), 
	'||', COALESCE(concept_hierarchy.level3_concept_name,'NA'), 
	'||', COALESCE(concept_hierarchy.level2_concept_name,'NA'), 
	'||', COALESCE(concept_hierarchy.proc_concept_name,'NA')) as concept_path,
	ar1.count_value as num_persons, 
	1.0*ar1.count_value / denom.count_value as percent_persons,
	1.0*ar2.count_value / ar1.count_value as records_per_person
from (select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 600 GROUP BY analysis_id, stratum_1, count_value) ar1
	inner join
	(select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 601 GROUP BY analysis_id, stratum_1, count_value) ar2
	on ar1.stratum_1 = ar2.stratum_1
	inner join
	(
		select procs.concept_id,
		procs.proc_concept_name,
		max(proc_hierarchy.os3_concept_name) as level2_concept_name,
		max(proc_hierarchy.os2_concept_name) as level3_concept_name,
		max(proc_hierarchy.os1_concept_name) as level4_concept_name
	 from
		(
			select c1.concept_id, 
				CONCAT(v1.vocabulary_name, ' ', c1.concept_code, ': ', c1.concept_name) as proc_concept_name
			from @vocab_database_schema.concept c1
				inner join @vocab_database_schema.vocabulary v1
				on c1.vocabulary_id = v1.vocabulary_id
			WHERE c1.domain_id = 'Procedure'
		) procs
	left join
		(select ca0.DESCENDANT_CONCEPT_ID, max(ca0.ancestor_concept_id) as ancestor_concept_id
		from @vocab_database_schema.concept_ancestor ca0
		inner join
		(select distinct c2.concept_id as os3_concept_id
		 from @vocab_database_schema.concept_ancestor ca1
			inner join
			@vocab_database_schema.concept c1
			on ca1.DESCENDANT_CONCEPT_ID = c1.concept_id
			inner join
			@vocab_database_schema.concept_ancestor ca2
			on c1.concept_id = ca2.ANCESTOR_CONCEPT_ID
			inner join
			@vocab_database_schema.concept c2
			on ca2.DESCENDANT_CONCEPT_ID = c2.concept_id
		 where ca1.ancestor_concept_id = 4040390
		 and ca1.Min_LEVELS_OF_SEPARATION = 2
		 and ca2.MIN_LEVELS_OF_SEPARATION = 1
	  ) t1
		on ca0.ANCESTOR_CONCEPT_ID = t1.os3_concept_id
		group by ca0.descendant_concept_id
		) ca1
		on procs.concept_id = ca1.DESCENDANT_CONCEPT_ID
	left join
	(
	 select proc_by_os1.os1_concept_name,
		proc_by_os2.os2_concept_name,
		proc_by_os3.os3_concept_name,
		proc_by_os3.os3_concept_id
	from
	 (select DESCENDANT_CONCEPT_ID as os1_concept_id, concept_name as os1_concept_name
	 from @vocab_database_schema.concept_ancestor ca1
		inner join
		@vocab_database_schema.concept c1
		on ca1.DESCENDANT_CONCEPT_ID = c1.concept_id
	 where ancestor_concept_id = 4040390
	 and Min_LEVELS_OF_SEPARATION = 1
	 ) proc_by_os1
	 inner join
	 (select max(c1.CONCEPT_ID) as os1_concept_id, c2.concept_id as os2_concept_id, c2.concept_name as os2_concept_name
	 from @vocab_database_schema.concept_ancestor ca1
		inner join
		@vocab_database_schema.concept c1
		on ca1.DESCENDANT_CONCEPT_ID = c1.concept_id
		inner join
		@vocab_database_schema.concept_ancestor ca2
		on c1.concept_id = ca2.ANCESTOR_CONCEPT_ID
		inner join
		@vocab_database_schema.concept c2
		on ca2.DESCENDANT_CONCEPT_ID = c2.concept_id
	 where ca1.ancestor_concept_id = 4040390
	 and ca1.Min_LEVELS_OF_SEPARATION = 1
	 and ca2.MIN_LEVELS_OF_SEPARATION = 1
	 group by c2.concept_id, c2.concept_name
	 ) proc_by_os2
	 on proc_by_os1.os1_concept_id = proc_by_os2.os1_concept_id
	 inner join
	 (select max(c1.CONCEPT_ID) as os2_concept_id, c2.concept_id as os3_concept_id, c2.concept_name as os3_concept_name
    from @vocab_database_schema.concept_ancestor ca1
    inner join @vocab_database_schema.concept c1 on ca1.DESCENDANT_CONCEPT_ID = c1.concept_id
    inner join @vocab_database_schema.concept_ancestor ca2 on c1.concept_id = ca2.ANCESTOR_CONCEPT_ID
    inner join @vocab_database_schema.concept c2 on ca2.DESCENDANT_CONCEPT_ID = c2.concept_id
    where ca1.ancestor_concept_id = 4040390
      and ca1.Min_LEVELS_OF_SEPARATION = 2
      and ca2.MIN_LEVELS_OF_SEPARATION = 1
	  group by c2.concept_id, c2.concept_name
	 ) proc_by_os3 on proc_by_os2.os2_concept_id = proc_by_os3.os2_concept_id
	) proc_hierarchy on ca1.ancestor_concept_id = proc_hierarchy.os3_concept_id
	group by procs.concept_id, procs.proc_concept_name
	) concept_hierarchy on ar1.stratum_1 = concept_hierarchy.concept_id
	, (select count_value from results.achilles_results where analysis_id = 1) denom


-- ---- export/procedure/sqlProceduresByType.sql ----
select c1.concept_id as procedure_concept_id, 
	c1.concept_name as procedure_concept_name,
	c2.concept_id as concept_id,
	c2.concept_name as concept_name, 
	ar1.count_value as count_value
from (
  select cast(stratum_1 as bigint) stratum_1, cast(stratum_2 as bigint) stratum_2, count_value
  from results.achilles_results
  where analysis_id = 605
  GROUP BY analysis_id, stratum_1, stratum_2, count_value
) ar1 
inner join @vocab_database_schema.concept c1 on ar1.stratum_1 = c1.concept_id
inner join @vocab_database_schema.concept c2 on ar1.stratum_2 = c2.concept_id


-- ---- export/provider/sqlProviderSpecialty.sql ----
select c.concept_id     as concept_id,
       c.concept_name   as concept_name,
       ar.count_value   as num_persons,
       1.0*count_value/sum(count_value)over() as percent_persons
 from results.achilles_results ar
 join @vocab_database_schema.concept c
   on ar.stratum_1 = cast(c.concept_id as varchar) 
where ar.analysis_id = 301
  and c.concept_id != 0; 


-- ---- export/quality/sqlCompletenessTable.sql ----
select stratum_1 cdm_table_name, stratum_2 cdm_field_name, stratum_3 source_value, count_value record_count
from results.achilles_results 
where analysis_id = 1900;


-- ---- export/raw/export_raw_achilles_results.sql ----
SELECT 
  analysis_id,
  stratum_1,
  stratum_2,
  stratum_3,
  stratum_4,
  stratum_5,
  count_value
FROM results.achilles_results
WHERE count_value > @min_cell_count
AND analysis_id IN (1s)
;


-- ---- export/visit/sqlAgeAtFirstOccurrence.sql ----
select c1.concept_id as concept_id,
	c2.concept_name as category,
	ard1.min_value as min_value,
	ard1.p10_value as p10_value,
	ard1.p25_value as p25_value,
	ard1.median_value as median_value,
	ard1.p75_value as p75_value,
	ard1.p90_value as p90_value,
	ard1.max_value as max_value
from (
  select cast(stratum_1 as bigint) stratum_1, cast(stratum_2 as bigint) stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value
  FROM results.achilles_results_dist
  where analysis_id = 206
  GROUP BY analysis_id, stratum_1, stratum_2, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value 
) ard1
inner join @vocab_database_schema.concept c1 on ard1.stratum_1 = c1.concept_id
inner join @vocab_database_schema.concept c2 on ard1.stratum_2 = c2.concept_id


-- ---- export/visit/sqlDomainVisitStratification.sql ----
select stratum_1 concept_id, concept_name, stratum_2 cdm_table_name, count_value record_count 
from results.achilles_results ar
join @vocab_database_schema.concept c on c.concept_id = cast(ar.stratum_1 as bigint)
where analysis_id = 226


-- ---- export/visit/sqlPrevalenceByGenderAgeYear.sql ----
SELECT c1.concept_id AS concept_id,
	c1.concept_name as concept_name,
  concat(cast(num_stratum_4 * 10 AS VARCHAR), '-', cast((num_stratum_4 + 1) * 10 - 1 AS VARCHAR)) AS trellis_name, --age decile
	c2.concept_name AS series_name,  --gender
	num_stratum_2 AS x_calendar_year, -- calendar year, note, there could be blanks
	ROUND(CAST(1000 * (1.0 * num_count_value / denom_count_value) AS NUMERIC),5) AS y_prevalence_1000pp --prevalence, per 1000 persons
FROM (
	SELECT num.stratum_1 AS num_stratum_1,
		num.stratum_2 AS num_stratum_2,
		num.stratum_3 AS num_stratum_3,
		num.stratum_4 AS num_stratum_4,
		num.count_value AS num_count_value,
		denom.count_value AS denom_count_value
	FROM (
    SELECT CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, CAST(stratum_3 as bigint) stratum_3, cast(stratum_4 as bigint) stratum_4, count_value
		FROM results.achilles_results
		WHERE analysis_id = 204
			AND stratum_3 IN ('8507', '8532')
		group by stratum_1, stratum_2, stratum_3, stratum_4, count_value
		) num
	INNER JOIN (
    SELECT CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, CAST(stratum_3 as bigint) stratum_3, cast(stratum_4 as bigint) stratum_4, count_value
		FROM results.achilles_results
		WHERE analysis_id = 116
			AND stratum_2 IN ('8507', '8532')
		group by stratum_1, stratum_2, stratum_3, stratum_4, count_value
		) denom
		ON num.stratum_2 = denom.stratum_1
			AND num.stratum_3 = denom.stratum_2
			AND num.stratum_4 = denom.stratum_3
	) tmp
INNER JOIN @vocab_database_schema.concept c1
	ON num_stratum_1 = c1.concept_id
INNER JOIN @vocab_database_schema.concept c2
	ON num_stratum_3 = c2.concept_id
ORDER BY c1.concept_id,
	num_stratum_2


-- ---- export/visit/sqlPrevalenceByMonth.sql ----
select c1.concept_id as concept_id,  --all rows for all concepts, but you may split by conceptid
	c1.concept_name as concept_name,
	num.stratum_2 as x_calendar_month,   -- calendar year, note, there could be blanks
	1000*(1.0*num.count_value/denom.count_value) as y_prevalence_1000pp  --prevalence, per 1000 persons
from 
	(select CAST(stratum_1 as bigint) stratum_1, CAST(stratum_2 as bigint) stratum_2, count_value from results.achilles_results where analysis_id = 202 GROUP BY analysis_id, stratum_1, stratum_2, count_value) num
	inner join
		(select CAST(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 117 GROUP BY analysis_id, stratum_1, count_value) denom on num.stratum_2 = denom.stratum_1  --calendar year
	inner join @vocab_database_schema.concept c1 on num.stratum_1 = c1.concept_id


-- ---- export/visit/sqlVisitDurationByType.sql ----
select c1.concept_id as concept_id,
	'Length of stay' as category,
	ard1.min_value as min_value,
	ard1.p10_value as p10_value,
	ard1.p25_value as p25_value,
	ard1.median_value as median_value,
	ard1.p75_value as p75_value,
	ard1.p90_value as p90_value,
	ard1.max_value as max_value
from (
  select cast(stratum_1 as bigint) stratum_1, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value
  FROM results.achilles_results_dist
  where analysis_id = 213
  GROUP BY analysis_id, stratum_1, min_value, p10_value, p25_value, median_value, p75_value, p90_value, max_value 
) ard1
inner join @vocab_database_schema.concept c1 on ard1.stratum_1 = c1.concept_id


-- ---- export/visit/sqlVisitTreemap.sql ----
select 	c1.concept_id,
	c1.concept_name as concept_path, 
	ar1.count_value as num_persons, 
	1.0*ar1.count_value / denom.count_value as percent_persons,
	1.0*ar2.count_value / ar1.count_value as records_per_person
from (select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 200 GROUP BY analysis_id, stratum_1, count_value) ar1
	inner join
	(select cast(stratum_1 as bigint) stratum_1, count_value from results.achilles_results where analysis_id = 201 GROUP BY analysis_id, stratum_1, count_value) ar2 on ar1.stratum_1 = ar2.stratum_1
	inner join @vocab_database_schema.concept c1 on ar1.stratum_1 = c1.concept_id,
	(select count_value from results.achilles_results where analysis_id = 1) denom


-- ---- export/visit/sqlVisitTreemapAO.sql ----
SELECT c1.concept_id,
       c1.concept_name AS concept_path,
       ar1.count_value AS num_persons,
       1.0 *ar1.count_value / denom.count_value AS percent_persons,
       1.0 *ar2.count_value / ar1.count_value AS records_per_person,
       1.0 *ar3.avg_value AS average_duration
FROM (SELECT CAST(stratum_1 AS BIGINT) stratum_1,
             count_value
      FROM results.achilles_results
      WHERE analysis_id = 200
      GROUP BY analysis_id,
               stratum_1,
               count_value) ar1
  INNER JOIN (SELECT CAST(stratum_1 AS BIGINT) stratum_1,
                     count_value
              FROM results.achilles_results
              WHERE analysis_id = 201
              GROUP BY analysis_id,
                       stratum_1,
                       count_value) ar2 ON ar1.stratum_1 = ar2.stratum_1
  INNER JOIN (SELECT CAST(stratum_1 AS BIGINT) stratum_1,avg_value
              FROM results.achilles_results_dist
              WHERE analysis_id = 213
              GROUP BY analysis_id,
                       stratum_1,
                       avg_value) ar3 on ar1.stratum_1 = ar3.stratum_1
  INNER JOIN @vocab_database_schema.concept c1 ON ar1.stratum_1 = c1.concept_id, (SELECT count_value
                                                                       FROM results.achilles_results
                                                                       WHERE analysis_id = 1) denom


-- ---- export/visitdetail/sqlAgeAtFirstOccurrence.sql ----
SELECT 
	c1.concept_id AS concept_id,
	c2.concept_name AS category,
	ard.min_value AS min_value,
	ard.p10_value AS p10_value,
	ard.p25_value AS p25_value,
	ard.median_value AS median_value,
	ard.p75_value AS p75_value,
	ard.p90_value AS p90_value,
	ard.max_value AS max_value
FROM (
	SELECT 
		CAST(stratum_1 AS BIGINT) stratum_1,
		CAST(stratum_2 AS BIGINT) stratum_2,
		min_value,
		p10_value,
		p25_value,
		median_value,
		p75_value,
		p90_value,
		max_value
	FROM 
		results.achilles_results_dist
	WHERE 
		analysis_id = 1306
	GROUP BY 
		analysis_id,
		stratum_1,
		stratum_2,
		min_value,
		p10_value,
		p25_value,
		median_value,
		p75_value,
		p90_value,
		max_value
	) ard
JOIN 
	@vocab_database_schema.concept c1 ON ard.stratum_1 = c1.concept_id
JOIN 
	@vocab_database_schema.concept c2 ON ard.stratum_2 = c2.concept_id


-- ---- export/visitdetail/sqlDomainVisitDetailStratification.sql ----
SELECT 
	ar.stratum_1 concept_id,
	c.concept_name,
	ar.stratum_2 cdm_table_name,
	ar.count_value record_count
FROM 
	results.achilles_results ar
JOIN 
	@vocab_database_schema.concept c ON c.concept_id = CAST(ar.stratum_1 AS BIGINT)
WHERE 
	ar.analysis_id = 1326


-- ---- export/visitdetail/sqlPrevalenceByGenderAgeYear.sql ----
SELECT 
	c1.concept_id AS concept_id,
	c1.concept_name AS concept_name,
	CONCAT (
		CAST(num_stratum_4 * 10 AS VARCHAR),
		'-',
		CAST((num_stratum_4 + 1) * 10 - 1 AS VARCHAR)
		) AS trellis_name, --age decile
	c2.concept_name AS series_name, --gender
	num_stratum_2 AS x_calendar_year, -- calendar year, note, there could be blanks
	ROUND(CAST(1000 * (1.0 * num_count_value / denom_count_value) AS NUMERIC),5) AS y_prevalence_1000pp --prevalence, per 1000 persons
FROM (
	SELECT 
		num.stratum_1 AS num_stratum_1,
		num.stratum_2 AS num_stratum_2,
		num.stratum_3 AS num_stratum_3,
		num.stratum_4 AS num_stratum_4,
		num.count_value AS num_count_value,
		denom.count_value AS denom_count_value
	FROM (
		SELECT 
			CAST(stratum_1 AS BIGINT) stratum_1,
			CAST(stratum_2 AS BIGINT) stratum_2,
			CAST(stratum_3 AS BIGINT) stratum_3,
			CAST(stratum_4 AS BIGINT) stratum_4,
			count_value
		FROM 
			results.achilles_results
		WHERE 
			analysis_id = 1304
		AND stratum_3 IN ('8507','8532')
		GROUP BY 
			stratum_1,
			stratum_2,
			stratum_3,
			stratum_4,
			count_value
		) num
	JOIN (
		SELECT 
			CAST(stratum_1 AS BIGINT) stratum_1,
			CAST(stratum_2 AS BIGINT) stratum_2,
			CAST(stratum_3 AS BIGINT) stratum_3,
			CAST(stratum_4 AS BIGINT) stratum_4,
			count_value
		FROM 
			results.achilles_results
		WHERE 
			analysis_id = 116
			AND stratum_2 IN ('8507','8532')
		GROUP BY 
			stratum_1,
			stratum_2,
			stratum_3,
			stratum_4,
			count_value
		) denom ON num.stratum_2 = denom.stratum_1
				AND num.stratum_3 = denom.stratum_2
				AND num.stratum_4 = denom.stratum_3
	) tmp
JOIN 
	@vocab_database_schema.concept c1 ON num_stratum_1 = c1.concept_id
JOIN 
	@vocab_database_schema.concept c2 ON num_stratum_3 = c2.concept_id
ORDER BY 
	c1.concept_id,
	num_stratum_2


-- ---- export/visitdetail/sqlPrevalenceByMonth.sql ----
SELECT 
	c1.concept_id AS concept_id, --all rows for all concepts, but you may split by conceptid
	c1.concept_name AS concept_name,
	num.stratum_2 AS x_calendar_month, -- calendar year, note, there could be blanks
	1000 * (1.0 * num.count_value / denom.count_value) AS y_prevalence_1000pp --prevalence, per 1000 persons
FROM (
	SELECT 
		CAST(stratum_1 AS BIGINT) stratum_1,
		CAST(stratum_2 AS BIGINT) stratum_2,
		count_value
	FROM 
		results.achilles_results
	WHERE 
		analysis_id = 1302
	GROUP BY 
		analysis_id,
		stratum_1,
		stratum_2,
		count_value
	) num
JOIN (
	SELECT 
		CAST(stratum_1 AS BIGINT) stratum_1,
		count_value
	FROM 
		results.achilles_results
	WHERE 
		analysis_id = 117
	GROUP BY 
		analysis_id,
		stratum_1,
		count_value
	) denom ON num.stratum_2 = denom.stratum_1 --calendar year
JOIN 
	@vocab_database_schema.concept c1 ON num.stratum_1 = c1.concept_id


-- ---- export/visitdetail/sqlVisitDetailDurationByType.sql ----
SELECT 
	c1.concept_id AS concept_id,
	'Length of stay' AS category,
	ard1.min_value AS min_value,
	ard1.p10_value AS p10_value,
	ard1.p25_value AS p25_value,
	ard1.median_value AS median_value,
	ard1.p75_value AS p75_value,
	ard1.p90_value AS p90_value,
	ard1.max_value AS max_value
FROM (
	SELECT 
		CAST(stratum_1 AS BIGINT) stratum_1,
		min_value,
		p10_value,
		p25_value,
		median_value,
		p75_value,
		p90_value,
		max_value
	FROM 
		results.achilles_results_dist
	WHERE 
		analysis_id = 1313
	GROUP BY 
		analysis_id,
		stratum_1,
		min_value,
		p10_value,
		p25_value,
		median_value,
		p75_value,
		p90_value,
		max_value
	) ard1
JOIN 
	@vocab_database_schema.concept c1 ON ard1.stratum_1 = c1.concept_id


-- ---- export/visitdetail/sqlVisitDetailTreemap.sql ----
SELECT 
	c1.concept_id,
	c1.concept_name AS concept_path,
	ar1.count_value AS num_persons,
	1.0 * ar1.count_value / denom.count_value AS percent_persons,
	1.0 * ar2.count_value / ar1.count_value AS records_per_person
FROM (
	SELECT 
		CAST(stratum_1 AS BIGINT) stratum_1,
		count_value
	FROM 
		results.achilles_results
	WHERE 
		analysis_id = 1300
	GROUP BY 
		analysis_id,
		stratum_1,
		count_value
	) ar1
JOIN (
	SELECT 
		CAST(stratum_1 AS BIGINT) stratum_1,
		count_value
	FROM 
		results.achilles_results
	WHERE 
		analysis_id = 1301
	GROUP BY 
		analysis_id,
		stratum_1,
		count_value
	) ar2 ON ar1.stratum_1 = ar2.stratum_1
JOIN 
	@vocab_database_schema.concept c1 ON ar1.stratum_1 = c1.concept_id,
	(
		SELECT count_value
		FROM results.achilles_results
		WHERE analysis_id = 1
	) denom


-- ---- export/visitdetail/sqlVisitDetailTreemapAO.sql ----
SELECT c1.concept_id,
       c1.concept_name AS concept_path,
       ar1.count_value AS num_persons,
       1.0 *ar1.count_value / denom.count_value AS percent_persons,
       1.0 *ar2.count_value / ar1.count_value AS records_per_person,
       1.0 *ar3.avg_value AS average_duration
FROM (SELECT CAST(stratum_1 AS BIGINT) stratum_1,
             count_value
      FROM results.achilles_results
      WHERE analysis_id = 1300
      GROUP BY analysis_id,
               stratum_1,
               count_value) ar1
  JOIN (SELECT CAST(stratum_1 AS BIGINT) stratum_1,
               count_value
        FROM results.achilles_results
        WHERE analysis_id = 1301
        GROUP BY analysis_id,
                 stratum_1,
                 count_value) ar2 ON ar1.stratum_1 = ar2.stratum_1
                   INNER JOIN (SELECT CAST(stratum_1 AS BIGINT) stratum_1,avg_value
              FROM results.achilles_results_dist
              WHERE analysis_id = 1313
              GROUP BY analysis_id,
                       stratum_1,
                       avg_value) ar3 on ar1.stratum_1 = ar3.stratum_1
  JOIN @vocab_database_schema.concept c1 ON ar1.stratum_1 = c1.concept_id, (SELECT count_value
                                                                            FROM results.achilles_results
                                                                            WHERE analysis_id = 1) denom;


-- ============================================================
-- SECTION: summary (3 files)
-- ============================================================

-- ---- summary/dbSourceVocabs.sql ----
-- Gets a list of the source vocabularies present in an OMOP CDM instance
select c.cdm_source_name,
       c.cdm_source_abbreviation,
       t1.vocabulary_id,
       sum(t1.count_value) as count_value
from cdm.cdm_source c,
(
    select vocabulary_id, count(*) as count_value
    from cdm.condition_occurrence a
    join cdm.concept c
      on a.condition_source_concept_id = c.concept_id
    group by vocabulary_id
    union all
    select vocabulary_id, count(*) as count_value
    from cdm.procedure_occurrence a
    join cdm.concept c
      on a.procedure_source_concept_id = c.concept_id
    group by vocabulary_id
    union all
    select distinct vocabulary_id, count(*) as count_value
    from cdm.drug_exposure a
    join cdm.concept c
      on a.drug_source_concept_id = c.concept_id
    group by vocabulary_id
    union all
    select distinct vocabulary_id, count(*) as count_value
    from cdm.measurement a
    join cdm.concept c
      on a.measurement_source_concept_id = c.concept_id
    group by vocabulary_id
    union all
    select distinct vocabulary_id, count(*) as count_value
    from cdm.device_exposure a
    join cdm.concept c
      on a.device_source_concept_id = c.concept_id
    group by vocabulary_id
    union all
    select distinct vocabulary_id, count(*) as count_value
    from cdm.observation a
    join cdm.concept c
      on a.observation_source_concept_id = c.concept_id
    group by vocabulary_id
  ) t1
group by c.cdm_source_name, c.cdm_source_abbreviation, t1.vocabulary_id
;


-- ---- summary/dbVisitDist.sql ----
-- gets the distribution of visits by visit_concept_id in a database
/*Find terminal ancestors in the Visit domain*/
WITH top_level  AS (SELECT concept_id, concept_name
  FROM cdm.concept 
  LEFT JOIN cdm.concept_ancestor 
 	ON concept_id=descendant_concept_id 
    AND ancestor_concept_id!=descendant_concept_id
  WHERE domain_id= CAST('Visit' as TEXT) AND standard_concept='S'
    AND ancestor_concept_id IS NULL
),
/*Find all descendants of those ancestors*/
visit_roll_up as (
  SELECT top_level.concept_id as terminal_ancestor_concept_id, 
  	   top_level.concept_name as terminal_ancestor_concept_name, 
  	   descendant.concept_id as descendant_concept_id, 
  	   descendant.concept_name as descendant_concept_name
  FROM cdm.concept_ancestor
  JOIN top_level  
  	ON top_level.concept_id = ancestor_concept_id
  JOIN cdm.concept descendant 
  	ON descendant.concept_id = descendant_concept_id
  WHERE descendant.domain_id = 'Visit'
)
select c.cdm_source_name,
       c.cdm_source_abbreviation,
       t1.analysis_name,
       t1.terminal_ancestor_concept_id,
       t1.terminal_ancestor_concept_name,
       sum(t1.count_value) as count_value
from cdm.cdm_source c,
(
  select aa.analysis_name, 
         a.visit_concept_id,
         c.descendant_concept_name,
         c.terminal_ancestor_concept_id,
         c.terminal_ancestor_concept_name,
         a.count_value
  from (
          select analysis_id,
                 cast(stratum_1 as numeric) as visit_concept_id,
                 count_value
          from results.achilles_results
          where analysis_id = '201'
        ) a
  join results.achilles_analysis aa
    on a.analysis_id = aa.analysis_id
  join visit_roll_up c
    on a.visit_concept_id = c.descendant_concept_id
) t1
group by c.cdm_source_name,
       c.cdm_source_abbreviation,
       t1.analysis_name,
       t1.terminal_ancestor_concept_id,
       t1.terminal_ancestor_concept_name;


-- ---- summary/generateDbSummary.sql ----
-- Generates a one-line database summary table
select c.cdm_source_name,
       c.cdm_source_abbreviation,
       '@country' as country,
       '@provenance' as provenance,
	     t3.attribute_name,
	     ROUND(CAST(t3.attribute_value AS NUMERIC),2) as attribute_value,
	     rank_order
from cdm.cdm_source c,
(
  select 'Earliest date available' as attribute_name,
         min(cast(stratum_1 as numeric))*1 as attribute_value,
         1 as rank_order
  from results.achilles_results
  where analysis_id = 110
  union
  select 'Latest date available' as attribute_name,
         max(cast(stratum_1 as numeric))*1 as attribute_value,
         2 as rank_order
  from results.achilles_results
  where analysis_id = 110
  union
  select 'Number of persons' as attribute_name,
  	count_value as attribute_value,
  	3 as rank_order
  from results.achilles_results a
  where analysis_id = 1
  union
  select 'Median age at first Observation Period' as attribute_name,
         median_value as attribute_value,
         4 as rank_order
  from results.achilles_results_dist
  where analysis_id = 103
  union
  select 'Proportion of female Persons' as attribute_name,
  	     1.0*(sum(count_value)) / 
         (select count_value from results.achilles_results a where analysis_id = 1) as attribute_value,
         5 as rank_order
  from results.achilles_results a
  where analysis_id = 2 and stratum_1 = '8532'
  union
  select 'Length of first Observation Period (median years)' as attribute_name,
         1.0*(median_value)/365.25 as attribute_value,
         6 as rank_order
  from results.achilles_results_dist a
  where analysis_id = 105
  union
  select 'Condition Records per Person' as attribute_name,
  	     1.0*(sum(count_value)) / 
         (select count_value from results.achilles_results a where analysis_id = 1) as attribute_value,
         7 as rank_order
  from results.achilles_results a
  where analysis_id = 401
  union
  select 'Drug Records per Person' as attribute_name,
  	     1.0*(sum(count_value)) / 
         (select count_value from results.achilles_results a where analysis_id = 1) as attribute_value,
         8 as rank_order
  from results.achilles_results a
  where analysis_id = 701
  union
  select 'Procedure Records per Person' as attribute_name,
  	     1.0*(sum(count_value)) / 
         (select count_value from results.achilles_results a where analysis_id = 1) as attribute_value,
         9 as rank_order
  from results.achilles_results a
  where analysis_id = 601
  union
  select 'Visits per Person' as attribute_name,
  	     1.0*(sum(count_value)) / 
         (select count_value from results.achilles_results a where analysis_id = 1) as attribute_value,
         10 as rank_order
  from results.achilles_results a
  where analysis_id = 201
  union
  select 'Inpatient Visits per Person' as attribute_name,
  	     1.0*(sum(count_value)) / 
         (select count_value from results.achilles_results a where analysis_id = 1) as attribute_value,
         11 as rank_order
  from results.achilles_results a
  where analysis_id = 201 and stratum_1 = '9201'
  union
  select 'Device Records per Person' as attribute_name,
  	     1.0*(sum(count_value)) / 
         (select count_value from results.achilles_results a where analysis_id = 1) as attribute_value,
         12 as rank_order
  from results.achilles_results a
  where analysis_id = 2101
  union
  select 'Observation Records per Person' as attribute_name,
  	     1.0*(sum(count_value)) / 
         (select count_value from results.achilles_results a where analysis_id = 1) as attribute_value,
         13 as rank_order
  from results.achilles_results a
  where analysis_id = 801
  union
  select 'Measurement Records per Person' as attribute_name,
  	     1.0*(sum(count_value)) / 
         (select count_value from results.achilles_results a where analysis_id = 1) as attribute_value,
         14 as rank_order
  from results.achilles_results a
  where analysis_id = 1801
  union
  select 'Measurement records with values per person' as attribute_name,
	       1.0*t1.num_records / 
	       (select count_value from results.achilles_results a where analysis_id = 1) as attribute_value,
         15 as rank_order
  from
  (
    select count(m.measurement_id) as num_records
    from cdm.measurement m
    where value_as_number > 0 or value_as_concept_id > 0
  ) t1
)t3
order by rank_order
;


