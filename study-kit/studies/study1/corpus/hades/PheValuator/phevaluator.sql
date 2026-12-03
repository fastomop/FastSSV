-- Combined PheValuator SQL (11 files from output/rendered_pg/PheValuator/inst/sql)

-- ---- sql_server/CreateCohortsAcuteEvaluation.sql ----
DROP TABLE IF EXISTS finalCohort;
DROP TABLE IF EXISTS adjustedCaseCohort;
DROP TABLE IF EXISTS persons;
--if using first occurrence only, subset the cohort to the first occurrence per subject
{@caseFirstOccurrenceOnly == TRUE} ?
{CREATE TEMP TABLE adjustedCaseCohort
AS
SELECT
cohort_definition_id, subject_id, cohort_start_date, cohort_end_date
FROM
(
    select *, row_number() over (PARTITION BY subject_id order by cohort_start_date) rn
    from results.cohort'
{DEFAULT scratch = 'CDM_SIM
    where cohort_definition_id = 0) a
    where rn = 1;
ANALYZE adjustedCaseCohort
 ;}
--else allow all occurrences to go through to main sql
{@caseFirstOccurrenceOnly == FALSE} ?
{CREATE TEMP TABLE adjustedCaseCohort
AS
SELECT
*
FROM
results.cohort'
{DEFAULT scratch = 'CDM_SIM
 where cohort_definition_id = 0;
ANALYZE adjustedCaseCohort
 ;}
--subset a random set of subjects
  CREATE TEMP TABLE persons
AS
SELECT
*
FROM
(
    select person_id, row_number() over (order by MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)) rn
    from cdm.person p
{0 != 0} ? { --subjects must be from inclusion evaluation cohort if specified
    join results.cohort'
{DEFAULT scratch = 'CDM_SIM co
      on co.cohort_definition_id = 0
        and co.subject_id = p.person_id}) a
  where rn <= 20000000
  order by rn;
ANALYZE persons
  ;
-- create cohort using prevalence cohort and visit table
CREATE TEMP TABLE finalCohort
AS
WITH visits   AS (SELECT distinct v.person_id, first_value(visit_start_date)
  over (partition by v.person_id ORDER BY MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)) visit_start_date
FROM cdm.visit_occurrence v
join cdm.observation_period o
  on v.person_id = o.person_id
    AND v.visit_start_date >= (o.observation_period_start_date + 365*INTERVAL'1 day')
    and (v.visit_start_date + 365*INTERVAL'1 day') <= o.observation_period_end_date
{0 != 0} ? { --visits must be within designated period from inclusion evaluation cohort if specified
join results.cohort CAST('{DEFAULT scratch = ' as TEXT) CDM_SIM co
  on co.cohort_definition_id = 0
    and co.subject_id = v.person_id
    and v.visit_start_date >= (co.cohort_start_date + 0*INTERVAL'1 day')
    }
where v.person_id in (
  select person_id
  from persons)
  and v.visit_concept_id in (c(9201))
  and v.visit_start_date >= cast('19000101' AS DATE)
	and v.visit_start_date <= cast('21000101' AS DATE)
{0 != 0} ? { --visits must NOT be within designated period from exclusion evaluation cohort if specified
minus
select distinct v.person_id, visit_start_date
from cdm.visit_occurrence v
join results.cohort'
{DEFAULT scratch = 'CDM_SIM coExcl
  on coExcl.cohort_definition_id = 0
    and coExcl.subject_id = v.person_id
    and v.visit_start_date >= (coExcl.cohort_start_date + 0*INTERVAL'1 day')
    and v.visit_start_date <= (coExcl.cohort_start_date + 0*INTERVAL'1 day')
where v.person_id in (
  select person_id
  from persons)
  }
	)
 SELECT
*
FROM
(
  select 0 as cohort_definition_id, person_id as subject_id, visit_start_date as cohort_start_date,
    (visit_start_date + 1*INTERVAL'1 day') as cohort_end_date
  from visits
  where person_id not in ( --noncases from those not in case cohort
    select subject_id
    from results.cohort'
{DEFAULT scratch = 'CDM_SIM
    where cohort_definition_id = 0)
  union
  select c.* --cases from those also in case cohort - use adjusted case cohort, i.e., only using first occurrence if specified
  from visits v
  join adjustedCaseCohort c
    on v.person_id = c.subject_id
{0 != 0} ? { --cases must be within designated period from inclusion evaluation cohort if specified
  join results.cohort'
{DEFAULT scratch = 'CDM_SIM co
    on co.cohort_definition_id = 0
      and co.subject_id = c.subject_id
      and c.cohort_start_date >= (co.cohort_start_date + 0*INTERVAL'1 day')
      }
) a
;
ANALYZE finalCohort
;
DROP TABLE IF EXISTS cohort_person;
CREATE TEMP TABLE cohort_person
AS
SELECT
*
FROM
(
	SELECT co.*,
		p.*,
		row_number() OVER (
			ORDER BY MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)
			) rn
	from results.cohort'
{DEFAULT scratch = 'CDM_SIM co
	JOIN cdm.person p
		ON co.subject_id = p.person_id
			AND EXTRACT(YEAR FROM COHORT_START_DATE) - year_of_birth >= 0
			AND EXTRACT(YEAR FROM COHORT_START_DATE) - year_of_birth <= 120
			AND gender_concept_id IN (c(8507, 8532))
	WHERE cohort_definition_id = 0
		AND co.COHORT_START_DATE >= cast('19000101' AS DATE)
		AND co.COHORT_START_DATE <= cast('21000101' AS DATE)
	) pos;
ANALYZE cohort_person
;
DROP TABLE IF EXISTS scratch.test_cohort;
CREATE TABLE scratch.test_cohort
AS
WITH negs   AS (SELECT co.subject_id as person_id, FIRST_VALUE(v.visit_start_date) OVER (PARTITION BY v.person_id ORDER BY MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)) visit_start_date
    	from finalCohort co
			join cdm.visit_occurrence v
				  on v.person_id = co.subject_id
					and v.visit_concept_id in (c(9201))
					and v.visit_start_date >= (co.COHORT_START_DATE + 0*INTERVAL'1 day')
					and v.visit_start_date <= (co.COHORT_START_DATE + 0*INTERVAL'1 day')
					and v.visit_start_date >= cast('19000101' AS DATE)
			    and v.visit_start_date <= cast('21000101' AS DATE)
		   join (
		  select person_id,
			(CAST(min(observation_period_end_date) AS DATE) - CAST(min(observation_period_start_date) AS DATE)) lenPd,
			min(observation_period_start_date) observation_period_start_date,
			min(observation_period_end_date) observation_period_end_date,
			count(observation_period_id) cntPd
		  from cdm.observation_period
		  group by person_id) obs2
		  on v.person_id = obs2.person_id
			AND v.visit_start_date >= (obs2.observation_period_start_date + 365*INTERVAL'1 day')
			and (v.visit_start_date + 365*INTERVAL'1 day') <= obs2.observation_period_end_date
			and cntPd = 1
				join cdm.person p
				  on co.subject_id = p.person_id
					and  EXTRACT(YEAR FROM co.COHORT_START_DATE) - year_of_birth >= 0
					and EXTRACT(YEAR FROM co.COHORT_START_DATE) - year_of_birth <= 120
					and gender_concept_id in (c(8507, 8532))
					{0 != 0} ? {
	  left join results.cohort CAST('{DEFAULT scratch = ' as TEXT) CDM_SIM excl
		on v.person_id = excl.subject_id
		  and v.visit_start_date = excl.COHORT_START_DATE
	  }
				where co.cohort_definition_id = 0
  order by MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT) LIMIT 150000)
 SELECT
distinct CAST(0 AS BIGINT) as COHORT_DEFINITION_ID, person_id as SUBJECT_ID,
	(visit_start_date + 0*INTERVAL'1 day') COHORT_START_DATE,
	(visit_start_date + 1*INTERVAL'1 day') COHORT_END_DATE
FROM
(SELECT *
	  from negs) negs
union --add in some xSpec subjects due to PLP constraint - will be ignored in analysis
  select 0 as COHORT_DEFINITION_ID, SUBJECT_ID, cp.COHORT_START_DATE COHORT_START_DATE,
	(cp.COHORT_START_DATE + 1*INTERVAL'1 day') COHORT_END_DATE
  from cohort_person cp
  join cdm.observation_period o
	on cp.SUBJECT_ID = o.person_id
	  AND cp.COHORT_START_DATE >= (o.observation_period_start_date + 365*INTERVAL'1 day')
	  and cp.COHORT_START_DATE <= o.observation_period_end_date
  where rn <= 1500
  union
  select 0 as COHORT_DEFINITION_ID, SUBJECT_ID, cp.COHORT_START_DATE COHORT_START_DATE,
	(cp.COHORT_START_DATE + 1*INTERVAL'1 day') COHORT_END_DATE
  from cohort_person cp
  join cdm.observation_period o
	on cp.SUBJECT_ID = o.person_id
	  AND cp.COHORT_START_DATE >= (o.observation_period_start_date + 365*INTERVAL'1 day')
	  and (cp.COHORT_START_DATE + 365*INTERVAL'1 day') <= o.observation_period_end_date
  where rn <= 1500
  ;
TRUNCATE TABLE cohort_person;
DROP TABLE cohort_person;
TRUNCATE TABLE finalCohort;
DROP TABLE finalCohort;
TRUNCATE TABLE adjustedCaseCohort;
DROP TABLE adjustedCaseCohort;
TRUNCATE TABLE persons;
DROP TABLE persons;

-- ---- sql_server/CreateCohortsAcuteEvaluation_db.sql ----
DROP TABLE IF EXISTS finalCohort;
DROP TABLE IF EXISTS adjustedCaseCohort;
DROP TABLE IF EXISTS persons;
--if using first occurrence only, subset the cohort to the first occurrence per subject
{@caseFirstOccurrenceOnly == TRUE} ?
{CREATE TEMP TABLE adjustedCaseCohort
AS
SELECT
cohort_definition_id, subject_id, cohort_start_date, cohort_end_date
FROM
(
    select *, row_number() over (PARTITION BY subject_id order by cohort_start_date) rn
    from results.cohort'
{DEFAULT scratch = 'CDM_SIM
    where cohort_definition_id = 0) a
    where rn = 1;
ANALYZE adjustedCaseCohort
 ;}
--else allow all occurrences to go through to main sql
{@caseFirstOccurrenceOnly == FALSE} ?
{CREATE TEMP TABLE adjustedCaseCohort
AS
SELECT
*
FROM
results.cohort'
{DEFAULT scratch = 'CDM_SIM
 where cohort_definition_id = 0;
ANALYZE adjustedCaseCohort
 ;}
--subset a random set of subjects
  CREATE TEMP TABLE persons
AS
SELECT
*
FROM
(
    select person_id, row_number() over (order by MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)) rn
    from cdm.person p
{0 != 0} ? { --subjects must be from inclusion evaluation cohort if specified
    join results.cohort'
{DEFAULT scratch = 'CDM_SIM co
      on co.cohort_definition_id = 0
        and co.subject_id = p.person_id}) a
  where rn <= 20000000
  order by rn;
ANALYZE persons
  ;
-- create cohort using prevalence cohort and visit table
CREATE TEMP TABLE finalCohort
AS
WITH visits   AS (SELECT distinct v.person_id, first_value(visit_start_date)
  over (partition by v.person_id ORDER BY MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)) visit_start_date
FROM cdm.visit_occurrence v
join cdm.observation_period o
  on v.person_id = o.person_id
    AND v.visit_start_date >= (o.observation_period_start_date + 365*INTERVAL'1 day')
    and (v.visit_start_date + 365*INTERVAL'1 day') <= o.observation_period_end_date
{0 != 0} ? { --visits must be within designated period from inclusion evaluation cohort if specified
join results.cohort CAST('{DEFAULT scratch = ' as TEXT) CDM_SIM co
  on co.cohort_definition_id = 0
    and co.subject_id = v.person_id
    and v.visit_start_date >= (co.cohort_start_date + 0*INTERVAL'1 day')
    }
where v.person_id in (
  select person_id
  from persons)
  and v.visit_concept_id in (c(9201))
  and v.visit_start_date >= cast('19000101' AS DATE)
	and v.visit_start_date <= cast('21000101' AS DATE)
{0 != 0} ? { --visits must NOT be within designated period from exclusion evaluation cohort if specified
minus
select distinct v.person_id, visit_start_date
from cdm.visit_occurrence v
join results.cohort'
{DEFAULT scratch = 'CDM_SIM coExcl
  on coExcl.cohort_definition_id = 0
    and coExcl.subject_id = v.person_id
    and v.visit_start_date >= (coExcl.cohort_start_date + 0*INTERVAL'1 day')
    and v.visit_start_date <= (coExcl.cohort_start_date + 0*INTERVAL'1 day')
where v.person_id in (
  select person_id
  from persons)
  }
	)
 SELECT
*
FROM
(
  select 0 as cohort_definition_id, person_id as subject_id, visit_start_date as cohort_start_date,
    (visit_start_date + 1*INTERVAL'1 day') as cohort_end_date
  from visits
  where not exists ( --noncases from those not in case cohort
    select subject_id
    from results.cohort'
{DEFAULT scratch = 'CDM_SIM
    where cohort_definition_id = 0
		and subject_id = person_id)
  union
  select c.* --cases from those also in case cohort - use adjusted case cohort, i.e., only using first occurrence if specified
  from visits v
  join adjustedCaseCohort c
    on v.person_id = c.subject_id
{0 != 0} ? { --cases must be within designated period from inclusion evaluation cohort if specified
  join results.cohort'
{DEFAULT scratch = 'CDM_SIM co
    on co.cohort_definition_id = 0
      and co.subject_id = c.subject_id
      and c.cohort_start_date >= (co.cohort_start_date + 0*INTERVAL'1 day')
      }
) a
;
ANALYZE finalCohort
;
DROP TABLE IF EXISTS cohort_person;
CREATE TEMP TABLE cohort_person
AS
SELECT
*
FROM
(
	SELECT co.*,
		p.*,
		row_number() OVER (
			ORDER BY MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)
			) rn
	from results.cohort'
{DEFAULT scratch = 'CDM_SIM co
	JOIN cdm.person p
		ON co.subject_id = p.person_id
			AND EXTRACT(YEAR FROM COHORT_START_DATE) - year_of_birth >= 0
			AND EXTRACT(YEAR FROM COHORT_START_DATE) - year_of_birth <= 120
			AND gender_concept_id IN (c(8507, 8532))
	WHERE cohort_definition_id = 0
		AND co.COHORT_START_DATE >= cast('19000101' AS DATE)
		AND co.COHORT_START_DATE <= cast('21000101' AS DATE)
	) pos;
ANALYZE cohort_person
;
DROP TABLE IF EXISTS scratch.test_cohort;
CREATE TABLE scratch.test_cohort
AS
WITH negs   AS (SELECT co.subject_id as person_id, FIRST_VALUE(v.visit_start_date) OVER (PARTITION BY v.person_id ORDER BY MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)) visit_start_date
    	from finalCohort co
			join cdm.visit_occurrence v
				  on v.person_id = co.subject_id
					and v.visit_concept_id in (c(9201))
					and v.visit_start_date >= (co.COHORT_START_DATE + 0*INTERVAL'1 day')
					and v.visit_start_date <= (co.COHORT_START_DATE + 0*INTERVAL'1 day')
					and v.visit_start_date >= cast('19000101' AS DATE)
			    and v.visit_start_date <= cast('21000101' AS DATE)
		   join (
		  select person_id,
			(CAST(min(observation_period_end_date) AS DATE) - CAST(min(observation_period_start_date) AS DATE)) lenPd,
			min(observation_period_start_date) observation_period_start_date,
			min(observation_period_end_date) observation_period_end_date,
			count(observation_period_id) cntPd
		  from cdm.observation_period
		  group by person_id) obs2
		  on v.person_id = obs2.person_id
			AND v.visit_start_date >= (obs2.observation_period_start_date + 365*INTERVAL'1 day')
			and (v.visit_start_date + 365*INTERVAL'1 day') <= obs2.observation_period_end_date
			and cntPd = 1
				join cdm.person p
				  on co.subject_id = p.person_id
					and  EXTRACT(YEAR FROM co.COHORT_START_DATE) - year_of_birth >= 0
					and EXTRACT(YEAR FROM co.COHORT_START_DATE) - year_of_birth <= 120
					and gender_concept_id in (c(8507, 8532))
					{0 != 0} ? {
	  left join results.cohort CAST('{DEFAULT scratch = ' as TEXT) CDM_SIM excl
		on v.person_id = excl.subject_id
		  and v.visit_start_date = excl.COHORT_START_DATE
	  }
				where co.cohort_definition_id = 0
  order by MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT) LIMIT 150000)
 SELECT
distinct CAST(0 AS BIGINT) as COHORT_DEFINITION_ID, person_id as SUBJECT_ID,
	(visit_start_date + 0*INTERVAL'1 day') COHORT_START_DATE,
	(visit_start_date + 1*INTERVAL'1 day') COHORT_END_DATE
FROM
(SELECT *
	  from negs) negs
union --add in some xSpec subjects due to PLP constraint - will be ignored in analysis
  select 0 as COHORT_DEFINITION_ID, SUBJECT_ID, cp.COHORT_START_DATE COHORT_START_DATE,
	(cp.COHORT_START_DATE + 1*INTERVAL'1 day') COHORT_END_DATE
  from cohort_person cp
  join cdm.observation_period o
	on cp.SUBJECT_ID = o.person_id
	  AND cp.COHORT_START_DATE >= (o.observation_period_start_date + 365*INTERVAL'1 day')
	  and cp.COHORT_START_DATE <= o.observation_period_end_date
  where rn <= 1500
  union
  select 0 as COHORT_DEFINITION_ID, SUBJECT_ID, cp.COHORT_START_DATE COHORT_START_DATE,
	(cp.COHORT_START_DATE + 1*INTERVAL'1 day') COHORT_END_DATE
  from cohort_person cp
  join cdm.observation_period o
	on cp.SUBJECT_ID = o.person_id
	  AND cp.COHORT_START_DATE >= (o.observation_period_start_date + 365*INTERVAL'1 day')
	  and (cp.COHORT_START_DATE + 365*INTERVAL'1 day') <= o.observation_period_end_date
  where rn <= 1500
  ;
TRUNCATE TABLE cohort_person;
DROP TABLE cohort_person;
TRUNCATE TABLE finalCohort;
DROP TABLE finalCohort;
TRUNCATE TABLE adjustedCaseCohort;
DROP TABLE adjustedCaseCohort;
TRUNCATE TABLE persons;
DROP TABLE persons;

-- ---- sql_server/CreateCohortsAcuteEvaluation_db_new.sql ----
DROP TABLE IF EXISTS finalCohort;
DROP TABLE IF EXISTS adjustedCaseCohort;
DROP TABLE IF EXISTS persons;
--if using first occurrence only, subset the cohort to the first occurrence per subject
{@caseFirstOccurrenceOnly == TRUE} ?
{CREATE TEMP TABLE adjustedCaseCohort
AS
SELECT
cohort_definition_id, subject_id, cohort_start_date, cohort_end_date
FROM
(
    select *, row_number() over (PARTITION BY subject_id order by cohort_start_date) rn
    from results.cohort'
{DEFAULT scratch = 'CDM_SIM
    where cohort_definition_id = 0) a
    where rn = 1;
ANALYZE adjustedCaseCohort
 ;}
--else allow all occurrences to go through to main sql
{@caseFirstOccurrenceOnly == FALSE} ?
{CREATE TEMP TABLE adjustedCaseCohort
AS
SELECT
*
FROM
results.cohort'
{DEFAULT scratch = 'CDM_SIM
 where cohort_definition_id = 0;
ANALYZE adjustedCaseCohort
 ;}
--subset a random set of subjects
  CREATE TEMP TABLE persons
AS
SELECT
*
FROM
(
    select person_id, row_number() over (order by MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)) rn
    from cdm.person p
{0 != 0} ? { --subjects must be from inclusion evaluation cohort if specified
    join results.cohort'
{DEFAULT scratch = 'CDM_SIM co
      on co.cohort_definition_id = 0
        and co.subject_id = p.person_id}) a
  where rn <= 20000000
  order by rn;
ANALYZE persons
  ;
-- create cohort using prevalence cohort and visit table
CREATE TEMP TABLE finalCohort
AS
WITH visits   AS (SELECT distinct v.person_id, first_value(visit_start_date)
  over (partition by v.person_id ORDER BY MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)) visit_start_date
FROM cdm.visit_occurrence v
join cdm.observation_period o
  on v.person_id = o.person_id
    AND v.visit_start_date >= (o.observation_period_start_date + 365*INTERVAL'1 day')
    and (v.visit_start_date + 365*INTERVAL'1 day') <= o.observation_period_end_date
{0 != 0} ? { --visits must be within designated period from inclusion evaluation cohort if specified
join results.cohort CAST('{DEFAULT scratch = ' as TEXT) CDM_SIM co
  on co.cohort_definition_id = 0
    and co.subject_id = v.person_id
    and v.visit_start_date >= (co.cohort_start_date + 0*INTERVAL'1 day')
    }
where v.person_id in (
  select person_id
  from persons)
  and v.visit_concept_id in (c(9201))
  and v.visit_start_date >= cast('19000101' AS DATE)
	and v.visit_start_date <= cast('21000101' AS DATE)
{0 != 0} ? { --visits must NOT be within designated period from exclusion evaluation cohort if specified
minus
select distinct v.person_id, visit_start_date
from cdm.visit_occurrence v
join results.cohort'
{DEFAULT scratch = 'CDM_SIM coExcl
  on coExcl.cohort_definition_id = 0
    and coExcl.subject_id = v.person_id
    and v.visit_start_date >= (coExcl.cohort_start_date + 0*INTERVAL'1 day')
    and v.visit_start_date <= (coExcl.cohort_start_date + 0*INTERVAL'1 day')
where v.person_id in (
  select person_id
  from persons)
  }
	)
 SELECT
*
FROM
(
  select 0 as cohort_definition_id, person_id as subject_id, visit_start_date as cohort_start_date,
    (visit_start_date + 1*INTERVAL'1 day') as cohort_end_date
  from visits
  where person_id not in ( --noncases from those not in case cohort
    select subject_id
    from results.cohort'
{DEFAULT scratch = 'CDM_SIM
    where cohort_definition_id = 0)
  union
  select c.* --cases from those also in case cohort - use adjusted case cohort, i.e., only using first occurrence if specified
  from visits v
  join adjustedCaseCohort c
    on v.person_id = c.subject_id
{0 != 0} ? { --cases must be within designated period from inclusion evaluation cohort if specified
  join results.cohort'
{DEFAULT scratch = 'CDM_SIM co
    on co.cohort_definition_id = 0
      and co.subject_id = c.subject_id
      and c.cohort_start_date >= (co.cohort_start_date + 0*INTERVAL'1 day')
      }
) a
;
ANALYZE finalCohort
;
DROP TABLE IF EXISTS cohort_person;
CREATE TEMP TABLE cohort_person
AS
SELECT
*
FROM
(
	SELECT co.*,
		p.*,
		row_number() OVER (
			ORDER BY MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)
			) rn
	from results.cohort'
{DEFAULT scratch = 'CDM_SIM co
	JOIN cdm.person p
		ON co.subject_id = p.person_id
			AND EXTRACT(YEAR FROM COHORT_START_DATE) - year_of_birth >= 0
			AND EXTRACT(YEAR FROM COHORT_START_DATE) - year_of_birth <= 120
			AND gender_concept_id IN (c(8507, 8532))
	WHERE cohort_definition_id = 0
		AND co.COHORT_START_DATE >= cast('19000101' AS DATE)
		AND co.COHORT_START_DATE <= cast('21000101' AS DATE)
	) pos;
ANALYZE cohort_person
;
DROP TABLE IF EXISTS scratch.test_cohort;
CREATE TABLE scratch.test_cohort
AS
WITH negs   AS (SELECT co.subject_id as person_id, FIRST_VALUE(v.visit_start_date) OVER (PARTITION BY v.person_id ORDER BY MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)) visit_start_date
    	from finalCohort co
			join cdm.visit_occurrence v
				  on v.person_id = co.subject_id
					and v.visit_concept_id in (c(9201))
					and v.visit_start_date >= (co.COHORT_START_DATE + 0*INTERVAL'1 day')
					and v.visit_start_date <= (co.COHORT_START_DATE + 0*INTERVAL'1 day')
					and v.visit_start_date >= cast('19000101' AS DATE)
			    and v.visit_start_date <= cast('21000101' AS DATE)
		   join (
		  select person_id,
			(CAST(min(observation_period_end_date) AS DATE) - CAST(min(observation_period_start_date) AS DATE)) lenPd,
			min(observation_period_start_date) observation_period_start_date,
			min(observation_period_end_date) observation_period_end_date,
			count(observation_period_id) cntPd
		  from cdm.observation_period
		  group by person_id) obs2
		  on v.person_id = obs2.person_id
			AND v.visit_start_date >= (obs2.observation_period_start_date + 365*INTERVAL'1 day')
			and (v.visit_start_date + 365*INTERVAL'1 day') <= obs2.observation_period_end_date
			and cntPd = 1
				join cdm.person p
				  on co.subject_id = p.person_id
					and  EXTRACT(YEAR FROM co.COHORT_START_DATE) - year_of_birth >= 0
					and EXTRACT(YEAR FROM co.COHORT_START_DATE) - year_of_birth <= 120
					and gender_concept_id in (c(8507, 8532))
					{0 != 0} ? {
	  left join results.cohort CAST('{DEFAULT scratch = ' as TEXT) CDM_SIM excl
		on v.person_id = excl.subject_id
		  and v.visit_start_date = excl.COHORT_START_DATE
	  }
				where co.cohort_definition_id = 0
  order by MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT) LIMIT 150000)
 SELECT
distinct CAST(0 AS BIGINT) as COHORT_DEFINITION_ID, person_id as SUBJECT_ID,
	(visit_start_date + 0*INTERVAL'1 day') COHORT_START_DATE,
	(visit_start_date + 1*INTERVAL'1 day') COHORT_END_DATE
FROM
(SELECT *
	  from negs) negs
union --add in some xSpec subjects due to PLP constraint - will be ignored in analysis
  select 0 as COHORT_DEFINITION_ID, SUBJECT_ID, cp.COHORT_START_DATE COHORT_START_DATE,
	(cp.COHORT_START_DATE + 1*INTERVAL'1 day') COHORT_END_DATE
  from cohort_person cp
  join cdm.observation_period o
	on cp.SUBJECT_ID = o.person_id
	  AND cp.COHORT_START_DATE >= (o.observation_period_start_date + 365*INTERVAL'1 day')
	  and cp.COHORT_START_DATE <= o.observation_period_end_date
  where rn <= 1500
  union
  select 0 as COHORT_DEFINITION_ID, SUBJECT_ID, cp.COHORT_START_DATE COHORT_START_DATE,
	(cp.COHORT_START_DATE + 1*INTERVAL'1 day') COHORT_END_DATE
  from cohort_person cp
  join cdm.observation_period o
	on cp.SUBJECT_ID = o.person_id
	  AND cp.COHORT_START_DATE >= (o.observation_period_start_date + 365*INTERVAL'1 day')
	  and (cp.COHORT_START_DATE + 365*INTERVAL'1 day') <= o.observation_period_end_date
  where rn <= 1500
  ;
TRUNCATE TABLE cohort_person;
DROP TABLE cohort_person;
TRUNCATE TABLE finalCohort;
DROP TABLE finalCohort;
TRUNCATE TABLE adjustedCaseCohort;
DROP TABLE adjustedCaseCohort;
TRUNCATE TABLE persons;
DROP TABLE persons;

-- ---- sql_server/CreateCohortsAcuteEvaluation_old.sql ----
DROP TABLE IF EXISTS finalCohort;
DROP TABLE IF EXISTS adjustedCaseCohort;
--if using first occurrence only, subset the cohort to the first occurrence per subject
{@caseFirstOccurrenceOnly == TRUE} ?
{CREATE TEMP TABLE adjustedCaseCohort
AS
SELECT
cohort_definition_id, subject_id, cohort_start_date, cohort_end_date
FROM
(
    select *, row_number() over (PARTITION BY subject_id order by cohort_start_date) rn
    from results.cohort'
{DEFAULT scratch = 'CDM_SIM
    where cohort_definition_id = 0) a
    where rn = 1;
ANALYZE adjustedCaseCohort
 ;}
--else allow all occurrences to go through to main sql
{@caseFirstOccurrenceOnly == FALSE} ?
{CREATE TEMP TABLE adjustedCaseCohort
AS
SELECT
*
FROM
results.cohort'
{DEFAULT scratch = 'CDM_SIM
 where cohort_definition_id = 0;
ANALYZE adjustedCaseCohort
 ;}
-- create cohort using prevalence cohort and visit table
CREATE TEMP TABLE finalCohort
AS
WITH persons  AS (SELECT  *
  from (
    select person_id, row_number() over (order by MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)) rn
    from cdm.person p
{0 != 0} ? { --subjects must be from inclusion evaluation cohort if specified
    join results.cohort'
{DEFAULT scratch = 'CDM_SIM co
      on co.cohort_definition_id = 0
        and co.subject_id = p.person_id}) a
  order by rn LIMIT 20000000),
visits as ( --and a random visit from each subject selected
select distinct v.person_id, first_value(visit_start_date)
  over (partition by v.person_id ORDER BY MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)) visit_start_date
FROM cdm.visit_occurrence v
join cdm.observation_period o
  on v.person_id = o.person_id
    AND v.visit_start_date >= (o.observation_period_start_date + 365*INTERVAL'1 day')
    and (v.visit_start_date + 365*INTERVAL'1 day') <= o.observation_period_end_date
{0 != 0} ? { --visits must be within designated period from inclusion evaluation cohort if specified
join results.cohort'
{DEFAULT scratch = 'CDM_SIM co
  on co.cohort_definition_id = 0
    and co.subject_id = v.person_id
    and v.visit_start_date >= (co.cohort_start_date + 0*INTERVAL'1 day')
    }
where v.person_id in (
  select person_id
  from persons)
  and v.visit_concept_id in (c(9201))
  and v.visit_start_date >= cast('19000101' AS DATE)
	and v.visit_start_date <= cast('21000101' AS DATE)
{0 != 0} ? { --visits must NOT be within designated period from exclusion evaluation cohort if specified
minus
select distinct v.person_id, visit_start_date
from cdm.visit_occurrence v
join results.cohort'
{DEFAULT scratch = 'CDM_SIM coExcl
  on coExcl.cohort_definition_id = 0
    and coExcl.subject_id = v.person_id
    and v.visit_start_date >= (coExcl.cohort_start_date + 0*INTERVAL'1 day')
    and v.visit_start_date <= (coExcl.cohort_start_date + 0*INTERVAL'1 day')
where v.person_id in (
  select person_id
  from persons)
  }
	)
 SELECT
*
FROM
(
  select 0 as cohort_definition_id, person_id as subject_id, visit_start_date as cohort_start_date,
    (visit_start_date + 1*INTERVAL'1 day') as cohort_end_date
  from visits
  where person_id not in ( --noncases from those not in case cohort
    select subject_id
    from results.cohort'
{DEFAULT scratch = 'CDM_SIM
    where cohort_definition_id = 0)
  union
  select c.* --cases from those also in case cohort - use adjusted case cohort, i.e., only using first occurrence if specified
  from visits v
  join adjustedCaseCohort c
    on v.person_id = c.subject_id
{0 != 0} ? { --cases must be within designated period from inclusion evaluation cohort if specified
  join results.cohort'
{DEFAULT scratch = 'CDM_SIM co
    on co.cohort_definition_id = 0
      and co.subject_id = c.subject_id
      and c.cohort_start_date >= (co.cohort_start_date + 0*INTERVAL'1 day')
      }
) a
;
ANALYZE finalCohort
;
DROP TABLE IF EXISTS cohort_person;
CREATE TEMP TABLE cohort_person
AS
SELECT
*
FROM
(
	SELECT co.*,
		p.*,
		row_number() OVER (
			ORDER BY MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)
			) rn
	from results.cohort'
{DEFAULT scratch = 'CDM_SIM co
	JOIN cdm.person p
		ON co.subject_id = p.person_id
			AND EXTRACT(YEAR FROM COHORT_START_DATE) - year_of_birth >= 0
			AND EXTRACT(YEAR FROM COHORT_START_DATE) - year_of_birth <= 120
			AND gender_concept_id IN (c(8507, 8532))
	WHERE cohort_definition_id = 0
		AND co.COHORT_START_DATE >= cast('19000101' AS DATE)
		AND co.COHORT_START_DATE <= cast('21000101' AS DATE)
	) pos;
ANALYZE cohort_person
;
DROP TABLE IF EXISTS scratch.test_cohort;
CREATE TABLE scratch.test_cohort
 AS
SELECT
distinct CAST(0 AS BIGINT) as COHORT_DEFINITION_ID, person_id as SUBJECT_ID,
	(visit_start_date + 0*INTERVAL'1 day') COHORT_START_DATE,
	(visit_start_date + 1*INTERVAL'1 day') COHORT_END_DATE
FROM
(select co.subject_id as person_id, FIRST_VALUE(v.visit_start_date) OVER (PARTITION BY v.person_id ORDER BY MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)) visit_start_date,
					row_number() over (order by MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)) rn
    	from finalCohort co
			join cdm.visit_occurrence v
				  on v.person_id = co.subject_id
					and v.visit_concept_id in (c(9201))
					and v.visit_start_date >= (co.COHORT_START_DATE + 0*INTERVAL'1 day')
					and v.visit_start_date <= (co.COHORT_START_DATE + 0*INTERVAL'1 day')
					and v.visit_start_date >= cast('19000101' AS DATE)
			    and v.visit_start_date <= cast('21000101' AS DATE)
		   join (
		  select person_id,
			(CAST(min(observation_period_end_date) AS DATE) - CAST(min(observation_period_start_date) AS DATE)) lenPd,
			min(observation_period_start_date) observation_period_start_date,
			min(observation_period_end_date) observation_period_end_date,
			count(observation_period_id) cntPd
		  from cdm.observation_period
		  group by person_id) obs2
		  on v.person_id = obs2.person_id
			AND v.visit_start_date >= (obs2.observation_period_start_date + 365*INTERVAL'1 day')
			and (v.visit_start_date + 365*INTERVAL'1 day') <= obs2.observation_period_end_date
			and cntPd = 1
				join cdm.person p
				  on co.subject_id = p.person_id
					and  EXTRACT(YEAR FROM co.COHORT_START_DATE) - year_of_birth >= 0
					and EXTRACT(YEAR FROM co.COHORT_START_DATE) - year_of_birth <= 120
					and gender_concept_id in (c(8507, 8532))
					{0 != 0} ? {
	  left join results.cohort'
{DEFAULT scratch = 'CDM_SIM excl
		on v.person_id = excl.subject_id
		  and v.visit_start_date = excl.COHORT_START_DATE
	  }
				where co.cohort_definition_id = 0
) negs
  where rn <= cast('150000' as bigint)
union --add in some xSpec subjects due to PLP constraint - will be ignored in analysis
  select 0 as COHORT_DEFINITION_ID, SUBJECT_ID, cp.COHORT_START_DATE COHORT_START_DATE,
	(cp.COHORT_START_DATE + 1*INTERVAL'1 day') COHORT_END_DATE
  from cohort_person cp
  join cdm.observation_period o
	on cp.SUBJECT_ID = o.person_id
	  AND cp.COHORT_START_DATE >= (o.observation_period_start_date + 365*INTERVAL'1 day')
	  and cp.COHORT_START_DATE <= o.observation_period_end_date
  where rn <= 1500
  union
  select 0 as COHORT_DEFINITION_ID, SUBJECT_ID, cp.COHORT_START_DATE COHORT_START_DATE,
	(cp.COHORT_START_DATE + 1*INTERVAL'1 day') COHORT_END_DATE
  from cohort_person cp
  join cdm.observation_period o
	on cp.SUBJECT_ID = o.person_id
	  AND cp.COHORT_START_DATE >= (o.observation_period_start_date + 365*INTERVAL'1 day')
	  and (cp.COHORT_START_DATE + 365*INTERVAL'1 day') <= o.observation_period_end_date
  where rn <= 1500
  ;
TRUNCATE TABLE cohort_person;
DROP TABLE cohort_person;
TRUNCATE TABLE finalCohort;
DROP TABLE finalCohort;
TRUNCATE TABLE adjustedCaseCohort;
DROP TABLE adjustedCaseCohort;

-- ---- sql_server/CreateCohortsAcuteModel.sql ----
{0 != 0} ? {
DROP TABLE IF EXISTS new_xspec;
CREATE TEMP TABLE new_xspec
AS
SELECT
0 as cohort_definition_id, subject_id, minVisit as cohort_start_date, (minVisit + 1*INTERVAL'1 day') cohort_end_date
FROM
(select distinct cohort_definition_id, subject_id, cohort_start_date, minVisit
    from (
      SELECT co.cohort_definition_id, co.subject_id, co.cohort_start_date,
        min(v.condition_start_date) OVER (partition by co.subject_id, co.cohort_start_date) minVisit
    	FROM results.cohort'
{DEFAULT scratch = 'CDM_SIM co
    	JOIN cdm.observation_period o
    	  on co.subject_id = o.person_id
    		AND COHORT_START_DATE >= (o.observation_period_start_date + 0*INTERVAL'1 day')
		    AND COHORT_START_DATE <= (o.observation_period_end_date + -365*INTERVAL'1 day')
    	join cdm.condition_occurrence v
    	 on co.subject_id = v.person_id
        and v.condition_start_date >= (co.cohort_start_date + 1*INTERVAL'1 day')
        and v.condition_start_date <= (co.cohort_start_date + 0*INTERVAL'1 day')
    	WHERE cohort_definition_id = 0) pos) a;
ANALYZE new_xspec
;
}
DROP TABLE IF EXISTS cohort_person;
CREATE TEMP TABLE cohort_person
AS
SELECT
*
FROM
(SELECT co.*, p.*,
	  row_number() over (order by MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)) rn
{0 == 0} ? {FROM results.cohort'
{DEFAULT scratch = 'CDM_SIM co}
	JOIN cdm.person p
	  on co.subject_id = p.person_id
		AND  EXTRACT(YEAR FROM COHORT_START_DATE) - year_of_birth >= 0
		AND EXTRACT(YEAR FROM COHORT_START_DATE) - year_of_birth <= 120
		AND gender_concept_id in (c(8507, 8532))
	WHERE cohort_definition_id = 0
	  AND co.COHORT_START_DATE >= cast('19000101' AS DATE)
	  AND co.COHORT_START_DATE <= cast('21000101' AS DATE)) pos
;
ANALYZE cohort_person
;
DROP TABLE IF EXISTS scratch.@test_cohort;
CREATE TABLE scratch.@test_cohort
AS
WITH negs   AS (SELECT {0 == 0} ? {
					v.person_id, visit_start_date
					FROM cdm.visit_occurrence v
	        JOIN cdm.observation_period obs
	          on v.person_id = obs.person_id
	            AND v.visit_start_date >= (obs.observation_period_start_date + 0*INTERVAL'1 day')
		          AND v.visit_start_date <= (obs.observation_period_end_date + -365*INTERVAL'1 day')
          join (
                select person_id,
                  (CAST(min(observation_period_end_date) AS DATE) - CAST(min(observation_period_start_date) AS DATE)) lenPd,
                  min(observation_period_start_date) observation_period_start_date,
                  min(observation_period_end_date) observation_period_end_date,
                  count(observation_period_id) cntPd
                from cdm.observation_period
                group by person_id) obs2
                on v.person_id = obs2.person_id
                  and v.visit_start_date >= obs2.observation_period_start_date
                  and v.visit_start_date <= obs2.observation_period_end_date
                  --and lenPd >= 730
                  and cntPd = 1
          JOIN cdm.person p
					  on v.person_id = p.person_id
						AND EXTRACT(YEAR FROM visit_start_date) - year_of_birth >= 0
						AND EXTRACT(YEAR FROM visit_start_date) - year_of_birth <= 120
						AND gender_concept_id in (c(8507, 8532))
					WHERE visit_start_date >= cast('19000101' AS DATE)
						AND visit_start_date <= cast('21000101' AS DATE)
						AND visit_concept_id IN (c(9201))
		        AND (CAST(visit_end_date AS DATE) - CAST(visit_start_date AS DATE)) >= 0
				{0 != 0} ? {
					co.subject_id as person_id, v.visit_start_date,
						row_number() over (order by MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)) rn
					FROM results.cohort CAST('{DEFAULT scratch = ' as TEXT) CDM_SIM co
					JOIN cdm.visit_occurrence v
					  on v.person_id = co.subject_id
					    AND v.visit_concept_id in (c(9201))
		          AND (CAST(visit_end_date AS DATE) - CAST(visit_start_date AS DATE)) >= 0
					    AND v.visit_start_date >= (co.COHORT_START_DATE + 0*INTERVAL'1 day')
					    AND v.visit_start_date <= (co.COHORT_START_DATE + 0*INTERVAL'1 day')
					    AND v.visit_start_date >= cast('19000101' AS DATE)
		          AND v.visit_start_date <= cast('21000101' AS DATE)
					JOIN cdm.person p
					  on co.subject_id = p.person_id
						AND  EXTRACT(YEAR FROM co.COHORT_START_DATE) - year_of_birth >= 0
						AND EXTRACT(YEAR FROM co.COHORT_START_DATE) - year_of_birth <= 120
						AND gender_concept_id in (c(8507, 8532))
		      join (
              select person_id,
                (CAST(min(observation_period_end_date) AS DATE) - CAST(min(observation_period_start_date) AS DATE)) lenPd,
                min(observation_period_start_date) observation_period_start_date,
                min(observation_period_end_date) observation_period_end_date,
                count(observation_period_id) cntPd
              from cdm.observation_period
              group by person_id) obs2
              on v.person_id = obs2.person_id
                and v.visit_start_date >= obs2.observation_period_start_date
                and v.visit_start_date <= obs2.observation_period_end_date
                --and lenPd >= 730
                and cntPd = 1
					WHERE co.cohort_definition_id = 0
      order by MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT) LIMIT 150000)
 SELECT
CAST(0 AS BIGINT) as COHORT_DEFINITION_ID,
	person_id as SUBJECT_ID,
	(visit_start_date + 0*INTERVAL'1 day') COHORT_START_DATE,
	(visit_start_date + 1*INTERVAL'1 day') COHORT_END_DATE
FROM
(SELECT *
	  from negs) negs
    UNION
      SELECT 0 as COHORT_DEFINITION_ID, SUBJECT_ID, cp.COHORT_START_DATE COHORT_START_DATE,
        (cp.COHORT_START_DATE + 1*INTERVAL'1 day') COHORT_END_DATE
      FROM cohort_person cp
      JOIN cdm.observation_period o
        on cp.SUBJECT_ID = o.person_id
          AND cp.COHORT_START_DATE >= o.observation_period_start_date
          AND cp.COHORT_START_DATE <= o.observation_period_end_date
      WHERE rn <= 1500
      UNION
      SELECT 0 as COHORT_DEFINITION_ID, SUBJECT_ID, cp.COHORT_START_DATE COHORT_START_DATE,
        (cp.COHORT_START_DATE + 1*INTERVAL'1 day') COHORT_END_DATE
      FROM cohort_person cp
      JOIN cdm.observation_period o
        on cp.SUBJECT_ID = o.person_id
          AND cp.COHORT_START_DATE >= o.observation_period_start_date
          AND cp.COHORT_START_DATE <= o.observation_period_end_date
      WHERE rn <= 1500
      ;
TRUNCATE TABLE cohort_person;
DROP TABLE cohort_person;

-- ---- sql_server/CreateCohortsAcuteModel_orig.sql ----
{0 != 0} ? {
DROP TABLE IF EXISTS new_xspec;
CREATE TEMP TABLE new_xspec
AS
SELECT
0 as cohort_definition_id, subject_id, minVisit as cohort_start_date, (minVisit + 1*INTERVAL'1 day') cohort_end_date
FROM
(select distinct cohort_definition_id, subject_id, cohort_start_date, minVisit
    from (
      SELECT co.cohort_definition_id, co.subject_id, co.cohort_start_date,
        min(v.condition_start_date) OVER (partition by co.subject_id, co.cohort_start_date) minVisit
    	FROM results.cohort'
{DEFAULT scratch = 'CDM_SIM co
    	JOIN cdm.observation_period o
    	  on co.subject_id = o.person_id
    		AND COHORT_START_DATE >= (o.observation_period_start_date + 0*INTERVAL'1 day')
		    AND COHORT_START_DATE <= (o.observation_period_end_date + -365*INTERVAL'1 day')
    	join cdm.condition_occurrence v
    	 on co.subject_id = v.person_id
        and v.condition_start_date >= (co.cohort_start_date + 1*INTERVAL'1 day')
        and v.condition_start_date <= (co.cohort_start_date + 0*INTERVAL'1 day')
    	WHERE cohort_definition_id = 0) pos) a;
ANALYZE new_xspec
;
}
DROP TABLE IF EXISTS cohort_person;
CREATE TEMP TABLE cohort_person
AS
SELECT
*
FROM
(SELECT co.*, p.*,
	  row_number() over (order by MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)) rn
{0 == 0} ? {FROM results.cohort'
{DEFAULT scratch = 'CDM_SIM co}
	JOIN cdm.person p
	  on co.subject_id = p.person_id
		AND  EXTRACT(YEAR FROM COHORT_START_DATE) - year_of_birth >= 0
		AND EXTRACT(YEAR FROM COHORT_START_DATE) - year_of_birth <= 120
		AND gender_concept_id in (c(8507, 8532))
	WHERE cohort_definition_id = 0
	  AND co.COHORT_START_DATE >= cast('19000101' AS DATE)
	  AND co.COHORT_START_DATE <= cast('21000101' AS DATE)) pos
;
ANALYZE cohort_person
;
DROP TABLE IF EXISTS scratch.@test_cohort;
SELECT CAST(0 AS BIGINT) as COHORT_DEFINITION_ID,
	person_id as SUBJECT_ID,
	(visit_start_date + 0*INTERVAL'1 day') COHORT_START_DATE,
	(visit_start_date + 1*INTERVAL'1 day') COHORT_END_DATE
INTO scratch.@test_cohort
      FROM (SELECT
				{0 == 0} ? {
					v.person_id, visit_start_date,
						row_number() over (order by MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)) rn
					FROM cdm.visit_occurrence v
	        JOIN cdm.observation_period obs
	          on v.person_id = obs.person_id
	            AND v.visit_start_date >= (obs.observation_period_start_date + 0*INTERVAL'1 day')
		          AND v.visit_start_date <= (obs.observation_period_end_date + -365*INTERVAL'1 day')
          join (
                select person_id,
                  (CAST(min(observation_period_end_date) AS DATE) - CAST(min(observation_period_start_date) AS DATE)) lenPd,
                  min(observation_period_start_date) observation_period_start_date,
                  min(observation_period_end_date) observation_period_end_date,
                  count(observation_period_id) cntPd
                from cdm.observation_period
                group by person_id) obs2
                on v.person_id = obs2.person_id
                  and v.visit_start_date >= obs2.observation_period_start_date
                  and v.visit_start_date <= obs2.observation_period_end_date
                  --and lenPd >= 730
                  and cntPd = 1
          JOIN cdm.person p
					  on v.person_id = p.person_id
						AND EXTRACT(YEAR FROM visit_start_date) - year_of_birth >= 0
						AND EXTRACT(YEAR FROM visit_start_date) - year_of_birth <= 120
						AND gender_concept_id in (c(8507, 8532))
					WHERE visit_start_date >= cast('19000101' AS DATE)
						AND visit_start_date <= cast('21000101' AS DATE)
						AND visit_concept_id IN (c(9201))
		        AND (CAST(visit_end_date AS DATE) - CAST(visit_start_date AS DATE)) >= 0
				{0 != 0} ? {
					co.subject_id as person_id, v.visit_start_date,
						row_number() over (order by MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)) rn
					FROM results.cohort'
{DEFAULT scratch = 'CDM_SIM co
					JOIN cdm.visit_occurrence v
					  on v.person_id = co.subject_id
					    AND v.visit_concept_id in (c(9201))
		          AND (CAST(visit_end_date AS DATE) - CAST(visit_start_date AS DATE)) >= 0
					    AND v.visit_start_date >= (co.COHORT_START_DATE + 0*INTERVAL'1 day')
					    AND v.visit_start_date <= (co.COHORT_START_DATE + 0*INTERVAL'1 day')
					    AND v.visit_start_date >= cast('19000101' AS DATE)
		          AND v.visit_start_date <= cast('21000101' AS DATE)
					JOIN cdm.person p
					  on co.subject_id = p.person_id
						AND  EXTRACT(YEAR FROM co.COHORT_START_DATE) - year_of_birth >= 0
						AND EXTRACT(YEAR FROM co.COHORT_START_DATE) - year_of_birth <= 120
						AND gender_concept_id in (c(8507, 8532))
		      join (
              select person_id,
                (CAST(min(observation_period_end_date) AS DATE) - CAST(min(observation_period_start_date) AS DATE)) lenPd,
                min(observation_period_start_date) observation_period_start_date,
                min(observation_period_end_date) observation_period_end_date,
                count(observation_period_id) cntPd
              from cdm.observation_period
              group by person_id) obs2
              on v.person_id = obs2.person_id
                and v.visit_start_date >= obs2.observation_period_start_date
                and v.visit_start_date <= obs2.observation_period_end_date
                --and lenPd >= 730
                and cntPd = 1
					WHERE co.cohort_definition_id = 0
						 negs
      WHERE rn <= cast('150000' as bigint)
    UNION
      SELECT 0 as COHORT_DEFINITION_ID, SUBJECT_ID, cp.COHORT_START_DATE COHORT_START_DATE,
        (cp.COHORT_START_DATE + 1*INTERVAL'1 day') COHORT_END_DATE
      FROM cohort_person cp
      JOIN cdm.observation_period o
        on cp.SUBJECT_ID = o.person_id
          AND cp.COHORT_START_DATE >= o.observation_period_start_date
          AND cp.COHORT_START_DATE <= o.observation_period_end_date
      WHERE rn <= 1500
      UNION
      SELECT 0 as COHORT_DEFINITION_ID, SUBJECT_ID, cp.COHORT_START_DATE COHORT_START_DATE,
        (cp.COHORT_START_DATE + 1*INTERVAL'1 day') COHORT_END_DATE
      FROM cohort_person cp
      JOIN cdm.observation_period o
        on cp.SUBJECT_ID = o.person_id
          AND cp.COHORT_START_DATE >= o.observation_period_start_date
          AND cp.COHORT_START_DATE <= o.observation_period_end_date
      WHERE rn <= 1500
      ;
TRUNCATE TABLE cohort_person;
DROP TABLE cohort_person;

-- ---- sql_server/DropTempTable.sql ----
TRUNCATE TABLE scratch.@test_cohort;
DROP TABLE scratch.@test_cohort;

-- ---- sql_server/GetComparisonCohort.sql ----
--SELECT subject_id,
--	cohort_start_date comparison_cohort_start_date, cohort_end_date comparison_cohort_end_date
--FROM results.cohort
--WHERE cohort_definition_id = 0;
--if using first occurrence only subset the cohort to the first occurrence per subject
with tempCohort as (
  select cohort_definition_id, subject_id, cohort_start_date, cohort_end_date
  from (
    select *, row_number() over (PARTITION BY subject_id order by cohort_start_date) rn
    from results.cohort
    where cohort_definition_id = 0) a
    where rn = 1)
--else allow all occurrences to go through to main sql
SELECT subject_id, cohort_start_date comparison_cohort_start_date, cohort_end_date comparison_cohort_end_date
  FROM (
    select c1.*, row_number() over (PARTITION BY c1.subject_id order by c1.cohort_start_date) rn
    from tempCohort c1
--if using an inclusion cohort only select the rows that match within the specified cohort start/end dates and then take the first row of the remaining
    ) a;
--where rn = 1;

-- ---- sql_server/GetNumberOfEligibleVisits.sql ----
SELECT COUNT(*)
FROM cdm.visit_occurrence v
JOIN cdm.observation_period obs
	ON v.person_id = obs.person_id
		AND v.visit_start_date >= (obs.observation_period_start_date + 365*INTERVAL'1 day')
		AND v.visit_start_date <= (obs.observation_period_end_date + - 30*INTERVAL'1 day')
JOIN cdm.person p
	ON v.person_id = p.person_id
		AND EXTRACT(YEAR FROM visit_start_date) - year_of_birth >= @ageLimit
		AND EXTRACT(YEAR FROM visit_start_date) - year_of_birth <= @upperAgeLimit
		AND gender_concept_id IN (@gender)
		AND race_concept_id in (@race)
    AND ethnicity_concept_id in (@ethnicity)
WHERE visit_start_date >= cast('@startDate' AS DATE)
	AND visit_start_date <= cast('@endDate' AS DATE)
	AND visit_concept_id IN (@visitType)
	AND (CAST(visit_end_date AS DATE) - CAST(visit_start_date AS DATE)) >= @visitLength
	AND v.person_id NOT IN (
		SELECT subject_id
		FROM results.FALSE_database_table
		WHERE COHORT_DEFINITION_ID = @exclCohort
		)
;

-- ---- sql_server/GetxSpecCount.sql ----
select count(distinct subject_id)
from (select co.*, p.*,
	  row_number() over (order by MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT)) rn
	from results.'cohort'
{DEFAULT @x_spec_cohort = 0 co
	join cdm.person p
	  on co.subject_id = p.person_id
		and  EXTRACT(YEAR FROM COHORT_START_DATE) - year_of_birth >= 0
		and EXTRACT(YEAR FROM COHORT_START_DATE) - year_of_birth <= 120
		and gender_concept_id in (c(8507, 8532))
	join cdm.observation_period o
	  on co.subject_id = o.person_id
	    and co.COHORT_START_DATE >= o.observation_period_start_date
		  and co.COHORT_START_DATE <= o.observation_period_end_date
	    and (CAST(co.COHORT_START_DATE AS DATE) - CAST(o.observation_period_start_date AS DATE)) >= 30
	where cohort_definition_id = @x_spec_cohort
	  and co.COHORT_START_DATE >= cast('19000101' AS DATE)
	  and co.COHORT_START_DATE <= cast('21000101' AS DATE)) pos
;

-- ---- sql_server/getPopnPrev.sql ----
with init_popn as (
select p.person_id, p.gender_concept_id, p.race_concept_id, p.ethnicity_concept_id, p.year_of_birth, min(EXTRACT(YEAR FROM o.observation_period_start_date)) startYear,
			  case
			  when max(EXTRACT(YEAR FROM o.observation_period_end_date)) > EXTRACT(YEAR FROM CURRENT_DATE) then 1900 --year in future, person will not be used
			  else max(EXTRACT(YEAR FROM o.observation_period_end_date))
			  end as endYear
        from cdm.person p
        join cdm.observation_period o
          on p.person_id = o.person_id
--
        group by p.person_id, p.gender_concept_id, p.race_concept_id, p.ethnicity_concept_id, p.year_of_birth
),
midYear as ( --get the middle year of the cohort - will only include subjects in population who were observed during mid-year
select minYear + ((maxYear-minYear)/2) as midYear
from (
  select max(EXTRACT(YEAR FROM cohort_end_date)) as maxYear,  min(EXTRACT(YEAR FROM cohort_start_date)) as minYear
  from results.cohort co
  where cohort_definition_id = 0
    and cohort_start_date >= CAST('19000101' AS DATE) --cohort subjects must be within analysis period
    and cohort_start_date <= CAST('21000101' AS DATE)) a),
popn as (
  select distinct person_id
  from init_popn
  join midYear
    on 1 = 1
  where endYear >=  midYear.midYear --denominator - subjects observed during middle year of cohort population
    and startYear <= midYear.midYear
	and startYear - year_of_birth >=  20
		and startYear - year_of_birth <=  120
    and gender_concept_id in (8507, 8532)
	and ((startYear >= EXTRACT(YEAR FROM CAST('19000101' AS DATE))
			and startYear <= EXTRACT(YEAR FROM CAST('21000101' AS DATE)))
		or (endYear >= EXTRACT(YEAR FROM CAST('19000101' AS DATE))
				and endYear <= EXTRACT(YEAR FROM CAST('21000101' AS DATE)))))
select cohCount*1.0/totCount popPrev
from (
      select  (select count(person_id)
                from popn) totCount,
              (select count(person_id)
                from popn p
                join results.cohort co
                  on p.person_id = co.subject_id
                    and cohort_definition_id = 0) cohCount) a
;
