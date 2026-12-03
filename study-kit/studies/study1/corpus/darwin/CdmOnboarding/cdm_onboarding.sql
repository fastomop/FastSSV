-- Combined CdmOnboarding SQL (35 files from rendered_pg/CdmOnboarding/inst/sql)

-- ---- sql_server/checks/achilles_timing.sql ----
-- get the timings of all the queries of the catalogue_export
SELECT CA.analysis_id as id,
       CA.analysis_name as name,
       CR.stratum_1 as duration
FROM results.achilles_results CR
JOIN results.achilles_analysis CA
ON CA.analysis_id = (CR.analysis_id-2000000)

-- ---- sql_server/checks/active_persons.sql ----
select
    count(distinct person_id) AS count
from cdm.observation_period
cross join cdm.cdm_source
where observation_period_end_date >= (coalesce(source_release_date, cdm_release_date) + -6*INTERVAL'1 month')
;

-- ---- sql_server/checks/applied_indexes_postgres.sql ----
SELECT
  tablename as tablename,
  indexname as indexname
FROM
  pg_indexes
WHERE
  schemaname = 'cdm'
;

-- ---- sql_server/checks/applied_indexes_sql_server.sql ----
select
  tables.name as tablename,
  indexes.name as indexname
from sys.indexes
  join sys.index_columns ic ON indexes.object_id = ic.object_id and indexes.index_id = ic.index_id
  join sys.columns col ON ic.object_id = col.object_id and ic.column_id = col.column_id
  join sys.tables on indexes.object_id = tables.object_id
  join sys.schemas on tables.schema_id = schemas.schema_id
where
  schemas.name = 'cdm'
;

-- ---- sql_server/checks/concept_counts_by_vocabulary.sql ----
-- overview of vocabulary table
-- S=Standard concepts
-- C=Classification concepts
-- '-'=Non-standard and non-classification. Can be represented by empty string or null in the database.
select vocabulary.vocabulary_id                                  as id,
       vocabulary.vocabulary_name                                as name,
       vocabulary.vocabulary_version                             as version,
       sum(case standard_concept when 'S' then 1 else 0 end)     as n_standard_concepts,
       sum(case standard_concept when 'C' then 1 else 0 end)     as n_classification_concepts,
       sum(case when standard_concept = '' OR standard_concept IS NULL  then 1 else 0 end) as n_non_standard_concepts
from cdm.vocabulary
left join cdm.concept
    on concept.vocabulary_id = vocabulary.vocabulary_id
group by vocabulary.vocabulary_id, vocabulary.vocabulary_name, vocabulary.vocabulary_version
order by vocabulary.vocabulary_id
;

-- ---- sql_server/checks/conceptsperperson.sql ----
SELECT
  CASE analysis_id
    WHEN 203 THEN 'Visit Occurrence'
    WHEN 403 THEN 'Condition Occurrence'
    WHEN 603 THEN 'Procedure Occurrence'
    WHEN 703 THEN 'Drug exposure'
    WHEN 803 THEN 'Observation'
    WHEN 903 THEN 'Drug era'
    WHEN 1003 THEN 'Condition era'
    WHEN 1803 THEN 'Measurement'
    ELSE ''
  END                AS domain,
  count_value        AS n_persons,
  min_value          AS min,
  p10_value          AS p10,
  p25_value          AS p25,
  median_value       AS median,
  p75_value          AS p75,
  p90_value          AS p90,
  max_value          AS max
FROM results.achilles_results_dist
WHERE analysis_id IN (203, 403, 603, 703, 803, 903, 1003, 1803)
;

-- ---- sql_server/checks/data_tables_count.sql ----
-- Clinical data table counts
select 'person' as tablename, COUNT(*) as count, COUNT(distinct person_id) as n_persons from cdm.person
UNION ALL
select 'care_site' as tablename, COUNT(*) as count, NULL as n_persons from cdm.care_site
UNION ALL
select 'condition_era' as tablename, COUNT(*) as count, COUNT(distinct person_id) as n_persons from cdm.condition_era
UNION ALL
select 'condition_occurrence' as tablename, COUNT(*) as count, COUNT(distinct person_id) as n_persons from cdm.condition_occurrence
UNION ALL
select 'drug_exposure' as tablename, COUNT(*) as count, COUNT(distinct person_id) as n_persons from cdm.drug_exposure
UNION ALL
select 'cost' as tablename, COUNT(*) as count, NULL as n_persons from cdm.cost
UNION ALL
select 'death' as tablename, COUNT(*) as count, COUNT(distinct person_id) as n_persons from cdm.death
UNION ALL
select 'device_exposure' as tablename, COUNT(*) as count, COUNT(distinct person_id) as n_persons from cdm.device_exposure
UNION ALL
select 'dose_era' as tablename, COUNT(*) as count, COUNT(distinct person_id) as n_persons from cdm.dose_era
UNION ALL
select 'drug_era' as tablename, COUNT(*) as count, COUNT(distinct person_id) as n_persons from cdm.drug_era
UNION ALL
select 'location' as tablename, COUNT(*) as count, NULL as n_persons from cdm.location
UNION ALL
select 'measurement' as tablename, COUNT(*) as count, COUNT(distinct person_id) as n_persons from cdm.measurement
UNION ALL
select 'note' as tablename, COUNT(*) as count, COUNT(distinct person_id) as n_persons from cdm.note
UNION ALL
select 'note_nlp' as tablename, COUNT(*) as count, NULL as n_persons from cdm.note_nlp
UNION ALL
select 'observation' as tablename, COUNT(*) as count, COUNT(distinct person_id) as n_persons from cdm.observation
UNION ALL
select 'observation_period' as tablename, COUNT(*) as count, COUNT(distinct person_id) as n_persons from cdm.observation_period
UNION ALL
select 'payer_plan_period' as tablename, COUNT(*) as count, COUNT(distinct person_id) as n_persons from cdm.payer_plan_period
UNION ALL
select 'procedure_occurrence' as tablename, COUNT(*) as count, COUNT(distinct person_id) as n_persons from cdm.procedure_occurrence
UNION ALL
select 'provider' as tablename, COUNT(*) as count, NULL as n_persons from cdm.provider
UNION ALL
select 'specimen' as tablename, COUNT(*) as count, COUNT(distinct person_id) as n_persons from cdm.specimen
UNION ALL
select 'visit_detail' as tablename, COUNT(*) as count, COUNT(distinct person_id) as n_persons from cdm.visit_detail
UNION ALL
select 'visit_occurrence' as tablename, COUNT(*) as count, COUNT(distinct person_id) as n_persons from cdm.visit_occurrence
UNION ALL
select 'fact_relationship' as tablename, COUNT(*) as count, NULL as n_persons from cdm.fact_relationship
UNION ALL
select 'metadata' as tablename, COUNT(*) as count, NULL as n_persons from cdm.metadata
UNION ALL
select 'cdm_source' as tablename, COUNT(*) as count, NULL as n_persons from cdm.cdm_source
UNION ALL
select 'episode' as tablename, COUNT(*) as count, COUNT(distinct person_id) as n_persons from cdm.episode
UNION ALL
select 'episode_event' as tablename, COUNT(*) as count, NULL as n_persons from cdm.episode_event

-- ---- sql_server/checks/data_tables_count_no_person_count.sql ----
-- Clinical data table counts
select 'person' as tablename, COUNT(*), NULL as n_persons from cdm.person
UNION ALL
select 'care_site' as tablename, COUNT(*), NULL as n_persons from cdm.care_site
UNION ALL
select 'condition_era' as tablename, COUNT(*), NULL as n_persons from cdm.condition_era
UNION ALL
select 'condition_occurrence' as tablename, COUNT(*), NULL as n_persons from cdm.condition_occurrence
UNION ALL
select 'drug_exposure' as tablename, COUNT(*), NULL as n_persons from cdm.drug_exposure
UNION ALL
select 'cost' as tablename, COUNT(*), NULL as n_persons from cdm.cost
UNION ALL
select 'death' as tablename, COUNT(*), NULL as n_persons from cdm.death
UNION ALL
select 'device_exposure' as tablename, COUNT(*), NULL as n_persons from cdm.device_exposure
UNION ALL
select 'dose_era' as tablename, COUNT(*), NULL as n_persons from cdm.dose_era
UNION ALL
select 'drug_era' as tablename, COUNT(*), NULL as n_persons from cdm.drug_era
UNION ALL
select 'location' as tablename, COUNT(*), NULL as n_persons from cdm.location
UNION ALL
select 'measurement' as tablename, COUNT(*), NULL as n_persons from cdm.measurement
UNION ALL
select 'note' as tablename, COUNT(*), NULL as n_persons from cdm.note
UNION ALL
select 'observation' as tablename, COUNT(*), NULL as n_persons from cdm.observation
UNION ALL
select 'observation_period' as tablename, COUNT(*), NULL as n_persons from cdm.observation_period
UNION ALL
select 'payer_plan_period' as tablename, COUNT(*), NULL as n_persons from cdm.payer_plan_period
UNION ALL
select 'procedure_occurrence' as tablename, COUNT(*), NULL as n_persons from cdm.procedure_occurrence
UNION ALL
select 'provider' as tablename, COUNT(*), NULL as n_persons from cdm.provider
UNION ALL
select 'specimen' as tablename, COUNT(*), NULL as n_persons from cdm.specimen
UNION ALL
select 'visit_detail' as tablename, COUNT(*), NULL as n_persons from cdm.visit_detail
UNION ALL
select 'visit_occurrence' as tablename, COUNT(*), NULL as n_persons from cdm.visit_occurrence
UNION ALL
select 'episode' as tablename, COUNT(*), NULL as n_persons from cdm.episode
UNION ALL
select 'episode_event' as tablename, COUNT(*), NULL as n_persons from cdm.episode_event

-- ---- sql_server/checks/data_tables_count_postgres.sql ----
-- Estimate of cdm table counts
SELECT
    c.relname AS tablename,
    c.reltuples::bigint as count,
    NULL as n_persons
FROM pg_class c
LEFT JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE relkind = 'r'
  and nspname = 'cdm'
  and upper(relname) in (
  'CARE_SITE', 'CDM_SOURCE', 'COHORT', 'COHORT_ATTRIBUTE', 'CONDITION_ERA', 'CONDITION_OCCURRENCE', 'COST', 'DEATH', 'DEVICE_EXPOSURE',
  'DOSE_ERA', 'DRUG_ERA', 'DRUG_EXPOSURE', 'FACT_RELATIONSHIP', 'LOCATION', 'MEASUREMENT', 'METADATA', 'NOTE', 'NOTE_NLP', 'OBSERVATION',
  'OBSERVATION_PERIOD', 'PAYER_PLAN_PERIOD', 'PERSON', 'PROCEDURE_OCCURRENCE', 'PROVIDER', 'SPECIMEN', 'VISIT_DETAIL', 'VISIT_OCCURRENCE',
  'EPISODE', 'EPISODE_EVENT')
ORDER BY c.reltuples DESC
;

-- ---- sql_server/checks/data_tables_count_sql_server.sql ----
-- Estimate of cdm table counts
SELECT
  t.[name] as tablename,
  SUM(p.rows) as count,
  NULL as n_persons
FROM sys.partitions AS p
INNER JOIN sys.tables AS t ON p.[object_id] = t.[object_id]
INNER JOIN sys.schemas AS s ON s.[schema_id] = t.[schema_id]
WHERE s.name = N'cdm'
AND p.index_id IN (0,1)
and upper(t.[name]) in (
  'CARE_SITE', 'CDM_SOURCE', 'COHORT', 'COHORT_ATTRIBUTE', 'CONDITION_ERA', 'CONDITION_OCCURRENCE', 'COST', 'DEATH', 'DEVICE_EXPOSURE',
  'DOSE_ERA', 'DRUG_ERA', 'DRUG_EXPOSURE', 'FACT_RELATIONSHIP', 'LOCATION', 'MEASUREMENT', 'METADATA', 'NOTE', 'NOTE_NLP', 'OBSERVATION',
  'OBSERVATION_PERIOD', 'PAYER_PLAN_PERIOD', 'PERSON', 'PROCEDURE_OCCURRENCE', 'PROVIDER', 'SPECIMEN', 'VISIT_DETAIL', 'VISIT_OCCURRENCE',
  'EPISODE', 'EPISODE_EVENT')
GROUP BY t.[name]
ORDER BY SUM(p.rows) DESC
;

-- ---- sql_server/checks/date_range_by_type_concept.sql ----
select
	domain as domain,
  type_concept_id as type_concept_id,
  concept_name as type_concept_name,
  standard_concept as type_standard_concept,
  count_value as count_value,
	first_start_date as first_start_date,
  last_start_date as last_start_date,
	first_end_date as first_end_date,
  last_end_date as last_end_date
from (
	select
		'Obs. Period' as domain,
    period_type_concept_id as type_concept_id,
    COUNT(*) as count_value,
		min(observation_period_start_date) as first_start_date,
		max(observation_period_start_date) as last_start_date,
		min(observation_period_end_date) as first_end_date,
		max(observation_period_end_date) as last_end_date
	from cdm.observation_period
  group by period_type_concept_id
  union all
	select
  	'Condition' as domain,
    condition_type_concept_id,
    COUNT(*) as count_value,
		min(condition_start_date) as first_start_date,
		max(condition_start_date) as last_start_date,
		min(condition_end_date) as first_end_date,
		max(condition_end_date) as last_end_date
  from cdm.condition_occurrence
  group by condition_type_concept_id
  union all
	select
    'Drug' as domain,
    drug_type_concept_id,
    COUNT(*) as count_value,
		min(drug_exposure_start_date) as first_start_date,
		max(drug_exposure_start_date) as last_start_date,
		min(drug_exposure_end_date) as first_end_date,
		max(drug_exposure_end_date) as last_end_date
 	from cdm.drug_exposure
  group by drug_type_concept_id
  union all
	select
  	'Death' as domain,
    death_type_concept_id,
    COUNT(*) as count_value,
		min(death_date) as first_start_date,
		max(death_date) as last_start_date,
    NULL,
    NULL
  from cdm.death
  group by death_type_concept_id
  union all
	select
  	'Device' as domain,
    device_type_concept_id,
    COUNT(*) as count_value,
		min(device_exposure_start_date) as first_start_date,
		max(device_exposure_start_date) as last_start_date,
		min(device_exposure_end_date) as first_end_date,
		max(device_exposure_end_date) as last_end_date
  from cdm.device_exposure
  group by device_type_concept_id
  union all
	select
  	'Measurement' as domain,
    measurement_type_concept_id,
    COUNT(*) as count_value,
		min(measurement_date) as first_start_date,
		max(measurement_date) as last_start_date,
    NULL,
    NULL
  from cdm.measurement
  group by measurement_type_concept_id
  UNION
	select
  	'Observation' as domain,
    observation_type_concept_id,
    COUNT(*) as count_value,
		min(observation_date) as first_start_date,
		max(observation_date) as last_start_date,
    NULL,
    NULL
  from cdm.observation
  group by observation_type_concept_id
  union all
	select
  	'Procedure' as domain,
    procedure_type_concept_id,
    COUNT(*) as count_value,
		min(procedure_date) as first_start_date,
		max(procedure_date) as last_start_date,
		min(procedure_end_date) as first_end_date,
		max(procedure_end_date) as last_end_date
  from cdm.procedure_occurrence
  group by procedure_type_concept_id
  union all
  select
  	'Specimen' as domain,
    specimen_type_concept_id,
    COUNT(*) as count_value,
		min(specimen_date) as first_start_date,
		max(specimen_date) as last_start_date,
    NULL,
    NULL
  from cdm.specimen
  group by specimen_type_concept_id
  union all
  select
  	'Visit' as domain,
    visit_type_concept_id,
    COUNT(*) as count_value,
		min(visit_start_date) as first_start_date,
		max(visit_start_date) as last_start_date,
		min(visit_end_date) as first_end_date,
		max(visit_end_date) as last_end_date
  from cdm.visit_occurrence
  group by visit_type_concept_id
  union all
  select
  	'Visit Detail' as domain,
    visit_detail_type_concept_id,
    COUNT(*) as count_value,
		min(visit_detail_start_date) as first_start_date,
		max(visit_detail_start_date) as last_start_date,
		min(visit_detail_end_date) as first_end_date,
		max(visit_detail_end_date) as last_end_date
  from cdm.visit_detail
  group by visit_detail_type_concept_id
  union all
  select
  	'Note' as domain,
    note_type_concept_id,
    COUNT(*) as count_value,
		min(note_date) as first_start_date,
		max(note_date) as last_start_date,
    NULL,
    NULL
	from cdm.note
  group by note_type_concept_id
  union all
  select
    'Episode' as domain,
    episode_type_concept_id,
    COUNT(*) as count_value,
  	min(episode_start_date) as first_start_date,
  	max(episode_start_date) as last_start_date,
    min(episode_end_date) as first_end_date,
    max(episode_end_date) as last_end_date
  from cdm.episode
  group by episode_type_concept_id
) cte
left join cdm.concept 
  on cte.type_concept_id = concept_id
;

-- ---- sql_server/checks/day_month_year_of_birth.sql ----
WITH cte1  AS (SELECT  CAST('Year' as TEXT) as variable,
        year_of_birth as count_value
    from cdm.person
    union all
    select 
        'Month' as variable,
        month_of_birth as count_value
    from cdm.person
    union all
    select 
        'Day' as variable,
        day_of_birth as count_value
    from cdm.person
), overallStats as (
    select 
        variable,
        COUNT(*) as total,
        min(count_value) as min_value,
        max(count_value) as max_value,
        sum(CASE WHEN count_value IS NULL THEN 1 ELSE 0 END) as missing_value
    from cte1
    group by variable
), statsView as (
    select
        variable,
        count_value,
        COUNT(*) as total,
        row_number() over (partition by variable order by count_value) as rn
    from cte1
    group by variable, count_value
), priorStats as (
  select
    s.variable,
    s.count_value,
    sum(p.total) as accumulated
  from statsView s
  join statsView p on s.variable = p.variable and p.rn <= s.rn
  group by s.variable, s.count_value, s.total, s.rn
)
select
    o.variable,
    100.0 * o.missing_value / o.total as p_missing,
    o.min_value,
	o.max_value,
    min(case when p.accumulated >= .10 * o.total then p.count_value else o.max_value end) as p10_value,
    min(case when p.accumulated >= .25 * o.total then p.count_value else o.max_value end) as p25_value,
    min(case when p.accumulated >= .50 * o.total then p.count_value else o.max_value end) as median_value,
    min(case when p.accumulated >= .75 * o.total then p.count_value else o.max_value end) as p75_value,
    min(case when p.accumulated >= .90 * o.total then p.count_value else o.max_value end) as p90_value
from priorStats p
join overallStats o on p.variable = o.variable
GROUP BY o.variable, o.min_value, o.max_value, o.missing_value, o.total
;

-- ---- sql_server/checks/day_of_the_month.sql ----
SELECT
    'Condition' AS domain,
    day_of_the_month,
    COUNT(*) AS n_records
FROM (
    SELECT EXTRACT(DAY FROM condition_start_date) AS day_of_the_month
    FROM cdm.condition_occurrence
) condition
GROUP BY day_of_the_month
UNION
SELECT
    'Drug' AS domain,
    day_of_the_month,
    COUNT(*) AS n_records
FROM (
    SELECT EXTRACT(DAY FROM drug_exposure_start_date) AS day_of_the_month
    FROM cdm.drug_exposure 
) drug
GROUP BY day_of_the_month
UNION
SELECT
    'Procedure' AS domain,
    day_of_the_month,
    COUNT(*) AS n_records
FROM (
    SELECT EXTRACT(DAY FROM procedure_date) AS day_of_the_month
    FROM cdm.procedure_occurrence 
) t_procedure
GROUP BY day_of_the_month
UNION
SELECT
    'Measurement' AS domain,
    day_of_the_month,
    COUNT(*) AS n_records
FROM (
    SELECT EXTRACT(DAY FROM measurement_date) AS day_of_the_month
    FROM cdm.measurement 
) measurement
GROUP BY day_of_the_month
UNION
SELECT
    'Observation' AS domain,
    day_of_the_month,
    COUNT(*) AS n_records
FROM (
    SELECT EXTRACT(DAY FROM observation_date) AS day_of_the_month
    FROM cdm.observation 
) observation
GROUP BY day_of_the_month
UNION
SELECT
    'Device' AS domain,
    day_of_the_month,
    COUNT(*) AS n_records
FROM (
    SELECT EXTRACT(DAY FROM device_exposure_start_date) AS day_of_the_month
    FROM cdm.device_exposure 
) device
GROUP BY day_of_the_month
UNION
SELECT
    'Visit' AS domain,
    day_of_the_month,
    COUNT(*) AS n_records
FROM (
    SELECT EXTRACT(DAY FROM visit_start_date) AS day_of_the_month
    FROM cdm.visit_occurrence
) visit
GROUP BY day_of_the_month
UNION
SELECT
    'Visit Detail' AS domain,
    day_of_the_month,
    COUNT(*) AS n_records
FROM (
    SELECT EXTRACT(DAY FROM visit_detail_start_date) AS day_of_the_month
    FROM cdm.visit_detail
) visit_detail
GROUP BY day_of_the_month
UNION
SELECT
    'Death' AS domain,
    day_of_the_month,
    COUNT(*) AS n_records
FROM (
    SELECT EXTRACT(DAY FROM death_date) AS day_of_the_month
    FROM cdm.death
) death
GROUP BY day_of_the_month
;

-- ---- sql_server/checks/day_of_the_week.sql ----
-- Cross-database solution to get day of the week:
-- * Days after 1900-01-01, which is a Monday
-- * Take modulo 7, add 1
-- * 1 = Monday, 2 = Tuesday, ..., 7 = Sunday
-- * Does not work for dates earlier than 19000101, hence a filter is applied.
SELECT
    'Condition' AS domain,
    day_of_the_week,
    COUNT(*) AS n_records
FROM (
    SELECT ((CAST(condition_start_date AS DATE) - CAST('19000101' AS DATE))) % 7 + 1 AS day_of_the_week
    FROM cdm.condition_occurrence
    WHERE condition_start_date >= CAST('19000101' AS DATE)
) condition
GROUP BY day_of_the_week
UNION
SELECT
    'Drug' AS domain,
    day_of_the_week,
    COUNT(*) AS n_records
FROM (
    SELECT ((CAST(drug_exposure_start_date AS DATE) - CAST('19000101' AS DATE))) % 7 + 1 AS day_of_the_week
    FROM cdm.drug_exposure
    WHERE drug_exposure_start_date >= CAST('19000101' AS DATE)
) drug
GROUP BY day_of_the_week
UNION
SELECT
    'Procedure' AS domain,
    day_of_the_week,
    COUNT(*) AS n_records
FROM (
    SELECT ((CAST(procedure_date AS DATE) - CAST('19000101' AS DATE))) % 7 + 1 AS day_of_the_week
    FROM cdm.procedure_occurrence
    WHERE procedure_date >= CAST('19000101' AS DATE)
) t_procedure
GROUP BY day_of_the_week
UNION
SELECT
    'Measurement' AS domain,
    day_of_the_week,
    COUNT(*) AS n_records
FROM (
    SELECT ((CAST(measurement_date AS DATE) - CAST('19000101' AS DATE))) % 7 + 1 AS day_of_the_week
    FROM cdm.measurement
    WHERE measurement_date >= CAST('19000101' AS DATE)
) measurement
GROUP BY day_of_the_week
UNION
SELECT
    'Observation' AS domain,
    day_of_the_week,
    COUNT(*) AS n_records
FROM (
    SELECT ((CAST(observation_date AS DATE) - CAST('19000101' AS DATE))) % 7 + 1 AS day_of_the_week
    FROM cdm.observation
    WHERE observation_date >= CAST('19000101' AS DATE)
) observation
GROUP BY day_of_the_week
UNION
SELECT
    'Device' AS domain,
    day_of_the_week,
    COUNT(*) AS n_records
FROM (
    SELECT ((CAST(device_exposure_start_date AS DATE) - CAST('19000101' AS DATE))) % 7 + 1 AS day_of_the_week
    FROM cdm.device_exposure
    WHERE device_exposure_start_date >= CAST('19000101' AS DATE)
) device
GROUP BY day_of_the_week
UNION
SELECT
    'Visit' AS domain,
    day_of_the_week,
    COUNT(*) AS n_records
FROM (
    SELECT ((CAST(visit_start_date AS DATE) - CAST('19000101' AS DATE))) % 7 + 1 AS day_of_the_week
    FROM cdm.visit_occurrence
    WHERE visit_start_date >= CAST('19000101' AS DATE)
) visit
GROUP BY day_of_the_week
UNION
SELECT
    'Visit Detail' AS domain,
    day_of_the_week,
    COUNT(*) AS n_records
FROM (
    SELECT ((CAST(visit_detail_start_date AS DATE) - CAST('19000101' AS DATE))) % 7 + 1 AS day_of_the_week
    FROM cdm.visit_detail
    WHERE visit_detail_start_date >= CAST('19000101' AS DATE)
) visit_detail
GROUP BY day_of_the_week
UNION
SELECT
    'Death' AS domain,
    day_of_the_week,
    COUNT(*) AS n_records
FROM (
    SELECT ((CAST(death_date AS DATE) - CAST('19000101' AS DATE))) % 7 + 1 AS day_of_the_week
    FROM cdm.death
    WHERE death_date >= CAST('19000101' AS DATE)
) death
GROUP BY day_of_the_week
;

-- ---- sql_server/checks/get_achilles_metadata.sql ----
SELECT
  stratum_2 as achilles_version,
  stratum_3 as achilles_execution_date
FROM results.achilles_results
WHERE analysis_id = 0
;

-- ---- sql_server/checks/get_cdm_source_table.sql ----
-- Extraction of cdm_source table
select *
from cdm.cdm_source

-- ---- sql_server/checks/get_source_to_concept_map.sql ----
-- source_to_concept_map
select * from cdm.source_to_concept_map

-- ---- sql_server/checks/mapped_concepts_templated.sql ----
-- top 25 mapped
SELECT 
  ROW_NUMBER() OVER(ORDER BY num_records desc) as ROW_NUM,
  CAST(cte.concept_id AS varchar) as concept_id,
  concept.concept_name as concept_name,
  floor((num_records+99)/100)*100 as n_records,
  100.0 * num_records/t.total_records as p_records
  -- ,num_source_codes as "#Source Codes"
from (
  select
    concept_id,
    sum(num_records) as num_records,
    COUNT(distinct source_value) as num_source_codes
  from drug
  where is_mapped = 1
  group by concept_id
) as cte
cross join (select sum(num_records) as total_records from drug) as t
left join cdm.concept as concept on cte.concept_id = concept.concept_id
where num_records > 5
order by num_records desc
 LIMIT 25;

-- ---- sql_server/checks/mapping_completeness.sql ----
select  'Condition' as domain,
        COUNT(source_value) as n_codes_source,
        sum(is_mapped) as n_codes_mapped,
        100.0*sum(is_mapped) / COUNT(source_value) as p_codes_mapped,
        sum(num_records) as n_records_source,
        sum(is_mapped * num_records) as n_records_mapped,
        100.0*sum(is_mapped * num_records)/sum(num_records) as p_records_mapped
from condition
union all
select  'Procedure',
        COUNT(source_value),
        sum(is_mapped),
        100.0*sum(is_mapped) / COUNT(source_value),
        sum(num_records),
        sum(is_mapped * num_records),
        100.0*sum(is_mapped * num_records)/sum(num_records)
from procedure
union all
select  'Drug',
        COUNT(source_value),
        sum(is_mapped),
        100.0*sum(is_mapped) / COUNT(source_value),
        sum(num_records),
        sum(is_mapped * num_records),
        100.0*sum(is_mapped * num_records)/sum(num_records)
from drug
union all
select  'Device',
        COUNT(source_value),
        sum(is_mapped),
        100.0*sum(is_mapped) / COUNT(source_value),
        sum(num_records),
        sum(is_mapped * num_records),
        100.0*sum(is_mapped * num_records)/sum(num_records)
from device
union all
select  'Observation',
        COUNT(source_value),
        sum(is_mapped),
        100.0*sum(is_mapped) / COUNT(source_value),
        sum(num_records),
        sum(is_mapped * num_records),
        100.0*sum(is_mapped * num_records)/sum(num_records)
from obs
union all
select  'Measurement',
        COUNT(source_value),
        sum(is_mapped),
        100.0*sum(is_mapped) / COUNT(source_value),
        sum(num_records),
        sum(is_mapped * num_records),
        100.0*sum(is_mapped * num_records)/sum(num_records)
from meas
union all
select  'Specimen',
        COUNT(source_value),
        sum(is_mapped),
        100.0*sum(is_mapped) / COUNT(source_value),
        sum(num_records),
        sum(is_mapped * num_records),
        100.0*sum(is_mapped * num_records)/sum(num_records)
from specimen
union all
select  'Visit',
        COUNT(source_value),
        sum(is_mapped),
        100.0*sum(is_mapped) / COUNT(source_value),
        sum(num_records),
        sum(is_mapped * num_records),
        100.0*sum(is_mapped * num_records)/sum(num_records)
from visit
union all
select  'Visit detail',
        COUNT(source_value),
        sum(is_mapped),
        100.0*sum(is_mapped) / COUNT(source_value),
        sum(num_records),
        sum(is_mapped * num_records),
        100.0*sum(is_mapped * num_records)/sum(num_records)
from visit_detail
union all
select  'Measurement Unit',
        COUNT(source_value),
        sum(is_mapped),
        100.0*sum(is_mapped) / COUNT(source_value),
        sum(num_records),
        sum(is_mapped * num_records),
        100.0*sum(is_mapped * num_records)/sum(num_records)
from meas_unit
union all
select  'Observation Unit',
        COUNT(source_value),
        sum(is_mapped),
        100.0*sum(is_mapped) / COUNT(source_value),
        sum(num_records),
        sum(is_mapped * num_records),
        100.0*sum(is_mapped * num_records)/sum(num_records)
from obs_unit
union all
select  'Measurement value',
        COUNT(source_value),
        sum(is_mapped),
        100.0*sum(is_mapped) / COUNT(source_value),
        sum(num_records),
        sum(is_mapped * num_records),
        100.0*sum(is_mapped * num_records)/sum(num_records)
from meas_value
union all
select  'Observation value',
        cast(NULL as BIGINT),
        cast(NULL as BIGINT),
        cast(NULL as NUMERIC),
        sum(num_records),
        sum(is_mapped * num_records),
        100.0*sum(is_mapped * num_records)/sum(num_records)
from obs_value
union all
select  'Provider Specialty' ,
        COUNT(source_value),
        sum(is_mapped),
        100.0*sum(is_mapped) / COUNT(source_value),
        sum(num_records),
        sum(is_mapped * num_records),
        100.0*sum(is_mapped * num_records)/sum(num_records)
from specialty
union all
select  'Condition status',
        COUNT(source_value),
        sum(is_mapped),
        100.0*sum(is_mapped) / COUNT(source_value),
        sum(num_records),
        sum(is_mapped * num_records),
        100.0*sum(is_mapped * num_records)/sum(num_records)
from cond_status
union all
select  'Death cause' ,
        COUNT(source_value),
        sum(is_mapped),
        100.0*sum(is_mapped) / COUNT(source_value),
        sum(num_records),
        sum(is_mapped * num_records),
        100.0*sum(is_mapped * num_records)/sum(num_records)
from death_cause
union all
select  'Drug Route' ,
        COUNT(source_value),
        sum(is_mapped),
        100.0*sum(is_mapped) / COUNT(source_value),
        sum(num_records),
        sum(is_mapped * num_records),
        100.0*sum(is_mapped * num_records)/sum(num_records)
from drug_route
union all
select  'Episode',
        COUNT(source_value),
        sum(is_mapped),
        100.0*sum(is_mapped) / COUNT(source_value),
        sum(num_records),
        sum(is_mapped * num_records),
        100.0*sum(is_mapped * num_records)/sum(num_records)
from eps
;

-- ---- sql_server/checks/mapping_levels_drugs.sql ----
-- Levels at which drugs are mapped
select concept_class_id as class,
       sum(num_records) as n_records,
       sum(num_patients) as n_patients,
       COUNT(distinct source_value) as n_source_codes,
       100.0 * sum(num_records)/t.total_records as p_records
from drug as cte
cross join (select sum(num_records) as total_records from drug) t
join cdm.concept on cte.concept_id=concept.concept_id
group by concept_class_id, t.total_records
order by n_records DESC
;

-- ---- sql_server/checks/mapping_temp_tables.sql ----
-- Preprocessing tables for mapping completeness, mapped and unmapped per domain.
-- Considered unmapped when concept_id is 0 or larger than 2Billion
CREATE TEMP TABLE visit
AS
SELECT
COALESCE(visit_source_value,'') as source_value,
  visit_concept_id as concept_id,
  visit_source_concept_id as source_concept_id,
  case when visit_concept_id = 0 or visit_concept_id > 2000000000 then 0 else 1 end as is_mapped,
  COUNT(*) as num_records
FROM
cdm.visit_occurrence
group by visit_concept_id, visit_source_value, visit_source_concept_id
;
ANALYZE visit
;
CREATE TEMP TABLE visit_detail
AS
SELECT
COALESCE(visit_detail_source_value,'') as source_value,
  visit_detail_concept_id as concept_id,
  visit_detail_source_concept_id as source_concept_id,
  case when visit_detail_concept_id = 0 or visit_detail_concept_id > 2000000000 then 0 else 1 end as is_mapped,
  COUNT(*) as num_records
FROM
cdm.visit_detail
group by visit_detail_concept_id, visit_detail_source_value, visit_detail_source_concept_id
;
ANALYZE visit_detail
;
CREATE TEMP TABLE condition
AS
SELECT
COALESCE(condition_source_value,'') as source_value,
  condition_concept_id as concept_id,
  condition_source_concept_id as source_concept_id,
  case when condition_concept_id = 0 or condition_concept_id > 2000000000 then 0 else 1 end as is_mapped,
  COUNT(*) as num_records
FROM
cdm.condition_occurrence
group by condition_concept_id, condition_source_value, condition_source_concept_id
;
ANALYZE condition
;
CREATE TEMP TABLE procedure
AS
SELECT
COALESCE(procedure_source_value,'') as source_value,
  procedure_concept_id as concept_id,
  procedure_source_concept_id as source_concept_id,
  case when procedure_concept_id = 0 or procedure_concept_id > 2000000000 then 0 else 1 end as is_mapped,
  COUNT(*) as num_records
FROM
cdm.procedure_occurrence
group by procedure_concept_id, procedure_source_value, procedure_source_concept_id
;
ANALYZE procedure
;
-- Drug has num_patients column for the mapping levels table
CREATE TEMP TABLE drug
AS
SELECT
COALESCE(drug_source_value,'') as source_value,
  drug_concept_id as concept_id,
  drug_source_concept_id as source_concept_id,
  case when drug_concept_id = 0 or drug_concept_id > 2000000000 then 0 else 1 end as is_mapped,
  COUNT(*) as num_records,
  COUNT(distinct person_id) as num_patients
FROM
cdm.drug_exposure
group by drug_concept_id, drug_source_value, drug_source_concept_id
;
ANALYZE drug
;
CREATE TEMP TABLE obs
AS
SELECT
COALESCE(observation_source_value,'') as source_value,
  observation_concept_id as concept_id,
  observation_source_concept_id as source_concept_id,
  case when observation_concept_id = 0 or observation_concept_id > 2000000000 then 0 else 1 end as is_mapped,
  COUNT(*) as num_records
FROM
cdm.observation
group by observation_concept_id, observation_source_value, observation_source_concept_id
;
ANALYZE obs
;
CREATE TEMP TABLE meas
AS
SELECT
COALESCE(measurement_source_value,'') as source_value,
  measurement_concept_id as concept_id,
  measurement_source_concept_id as source_concept_id,
  case when measurement_concept_id = 0 or measurement_concept_id > 2000000000 then 0 else 1 end as is_mapped,
  COUNT(*) as num_records
FROM
cdm.measurement
group by measurement_concept_id, measurement_source_value, measurement_source_concept_id
;
ANALYZE meas
;
CREATE TEMP TABLE device
AS
SELECT
COALESCE(device_source_value,'') as source_value,
  device_concept_id as concept_id,
  device_source_concept_id as source_concept_id,
  case when device_concept_id = 0 or device_concept_id > 2000000000 then 0 else 1 end as is_mapped,
  COUNT(*) as num_records
FROM
cdm.device_exposure
group by device_concept_id, device_source_value, device_source_concept_id
;
ANALYZE device
;
CREATE TEMP TABLE meas_unit
AS
SELECT
COALESCE(unit_source_value,'') as source_value,
  unit_concept_id as concept_id,
  unit_source_concept_id as source_concept_id,
  case when unit_concept_id = 0 or unit_concept_id > 2000000000 then 0 else 1 end as is_mapped,
  COUNT(*) as num_records
FROM
cdm.measurement
where unit_concept_id IS NOT NULL
group by unit_concept_id, unit_source_value, unit_source_concept_id
;
ANALYZE meas_unit
;
CREATE TEMP TABLE obs_unit
AS
SELECT
COALESCE(unit_source_value,'') as source_value,
  unit_concept_id as concept_id,
  CAST(NULL AS integer) as source_concept_id,
  case when unit_concept_id = 0 or unit_concept_id > 2000000000 then 0 else 1 end as is_mapped,
  COUNT(*) as num_records
FROM
cdm.observation
where unit_concept_id IS NOT NULL
group by unit_concept_id, unit_source_value
;
ANALYZE obs_unit
;
CREATE TEMP TABLE meas_value
AS
SELECT
COALESCE(value_source_value,'') as source_value,
  value_as_concept_id as concept_id,
  CAST(NULL AS integer) as source_concept_id,
  case when value_as_concept_id = 0 or value_as_concept_id > 2000000000 then 0 else 1 end as is_mapped,
  COUNT(*) as num_records
FROM
cdm.measurement
where value_as_concept_id IS NOT NULL
group by value_as_concept_id, value_source_value
;
ANALYZE meas_value
;
CREATE TEMP TABLE obs_value
AS
SELECT
COALESCE(value_source_value,'') as source_value,
  value_as_concept_id as concept_id,
  CAST(NULL AS integer) as source_concept_id,
  case when value_as_concept_id = 0 or value_as_concept_id > 2000000000 then 0 else 1 end as is_mapped,
  COUNT(*) as num_records
FROM
cdm.observation
where value_as_concept_id IS NOT NULL
group by value_as_concept_id , value_source_value
;
ANALYZE obs_value
;
CREATE TEMP TABLE specialty
AS
SELECT
COALESCE(specialty_source_value,'') as source_value,
  specialty_concept_id as concept_id,
  specialty_source_concept_id as source_concept_id,
  case when specialty_concept_id = 0 or specialty_concept_id > 2000000000 then 0 else 1 end as is_mapped,
  COUNT(*) as num_records
FROM
cdm.provider
where specialty_concept_id IS NOT NULL
group by specialty_concept_id, specialty_source_value, specialty_source_concept_id
;
ANALYZE specialty
;
CREATE TEMP TABLE specimen
AS
SELECT
COALESCE(specimen_source_value,'') as source_value,
  specimen_concept_id as concept_id,
  CAST(NULL AS integer) as source_concept_id,
  case when specimen_concept_id = 0 or specimen_concept_id > 2000000000 then 0 else 1 end as is_mapped,
  COUNT(*) as num_records
FROM
cdm.specimen
where specimen_concept_id IS NOT NULL
group by specimen_concept_id, specimen_source_value
;
ANALYZE specimen
;
CREATE TEMP TABLE death_cause
AS
SELECT
COALESCE(cause_source_value,'') as source_value,
  cause_concept_id as concept_id,
  cause_source_concept_id as source_concept_id,
  case when cause_concept_id = 0 or cause_concept_id > 2000000000 then 0 else 1 end as is_mapped,
  COUNT(*) as num_records
FROM
cdm.death
where cause_concept_id IS NOT NULL
group by cause_concept_id, cause_source_value, cause_source_concept_id
;
ANALYZE death_cause
;
CREATE TEMP TABLE cond_status
AS
SELECT
COALESCE(condition_status_source_value,'') as source_value,
  condition_status_concept_id as concept_id,
  CAST(NULL AS integer) as source_concept_id,
  case when condition_status_concept_id = 0 or condition_status_concept_id > 2000000000 then 0 else 1 end as is_mapped,
  COUNT(*) as num_records
FROM
cdm.condition_occurrence
where condition_status_concept_id IS NOT NULL
group by condition_status_concept_id, condition_status_source_value
;
ANALYZE cond_status
;
CREATE TEMP TABLE drug_route
AS
SELECT
COALESCE(route_source_value,'') as source_value,
  route_concept_id as concept_id,
  CAST(NULL AS integer) as source_concept_id,
  case when route_concept_id = 0 or route_concept_id > 2000000000 then 0 else 1 end as is_mapped,
  COUNT(*) as num_records
FROM
cdm.drug_exposure
where route_concept_id IS NOT NULL
group by route_concept_id, route_source_value
;
ANALYZE drug_route
;
CREATE TEMP TABLE eps
AS
SELECT
COALESCE(episode_source_value,'') as source_value,
  episode_concept_id as concept_id,
  episode_source_concept_id as source_concept_id,
  case when episode_concept_id = 0 or episode_concept_id > 2000000000 then 0 else 1 end as is_mapped,
  COUNT(*) as num_records
FROM
cdm.episode
group by episode_concept_id, episode_source_value, episode_source_concept_id
;
ANALYZE eps
;

-- ---- sql_server/checks/observation_period_length.sql ----
select
  avg_value,
  stdev_value,
  min_value,
  p10_value,
  p25_value,
  median_value,
  p75_value,
  p90_value,
  max_value
from results.achilles_results_dist
where analysis_id = 105;

-- ---- sql_server/checks/observation_period_overlap.sql ----
-- Count pairs of overlapping OR back-to-back observation periods per person.
-- Observation periods overlap if, for the same person, the start date of one observation period is 
-- before the end date of another observation period AND the end date is after the start date.
-- Both periods are captured as overlapping, so the count has to be divided by 2 to get number of 
-- overlapping pairs of observation periods.
SELECT 
  a.person_id,
  COUNT(*)/2 AS n_overlapping_pairs
FROM cdm.observation_period AS a
JOIN cdm.observation_period AS b ON
      a.person_id = b.person_id 
  AND (a.observation_period_end_date + 1*INTERVAL'1 day') >= b.observation_period_start_date
  AND (b.observation_period_end_date + 1*INTERVAL'1 day') >= a.observation_period_start_date
  AND a.observation_period_id <> b.observation_period_id
GROUP BY a.person_id
;

-- ---- sql_server/checks/observation_periods_per_person.sql ----
select
    stratum_1 AS n_observation_periods,
    count_value AS n_persons
from results.achilles_results
where analysis_id = 113
;

-- ---- sql_server/checks/observed_by_month.sql ----
select
  stratum_1 as x_calendar_month,
  count_value as y_record_count,
  'Observation Period' as series_name
from results.achilles_results
where analysis_id = 110
;

-- ---- sql_server/checks/performance_benchmark.sql ----
-- Query benchmark check
SELECT
  COUNT(*) AS count
FROM cdm.concept AS c1
JOIN cdm.concept_relationship AS cr
  ON c1.concept_id = concept_id_1
  AND cr.invalid_reason IS NULL
  AND cr.relationship_id = 'Maps to'
JOIN cdm.concept c2
  ON cr.concept_id_2 = c2.concept_id
  AND c2.invalid_reason IS NULL
;

-- ---- sql_server/checks/recordsperperson.sql ----
SELECT
    CASE ar.analysis_id
      WHEN 111 THEN 'Observation Period'
      WHEN 220 THEN 'Visit Occurrence'
      WHEN 420 THEN 'Condition Occurrence'
      WHEN 502 THEN 'Death'
      WHEN 620 THEN 'Procedure Occurrence'
      WHEN 720 THEN 'Drug Exposure'
      WHEN 820 THEN 'Observation'
      WHEN 920 THEN 'Drug Era'
      WHEN 1020 THEN 'Condition Era'
      WHEN 1820 THEN 'Measurement'
      WHEN 2120 THEN 'Device Exposure'
      ELSE ''
    END                                                AS series_name,
    ar.stratum_1                                       AS x_calendar_month,
    ROUND(CAST(1.0 * ar.count_value / denom.count_value AS NUMERIC),5) AS y_record_count
FROM results.achilles_results AS ar
INNER JOIN results.achilles_results AS denom
  ON ar.stratum_1 = denom.stratum_1 AND denom.analysis_id = 110
WHERE ar.analysis_id IN (111, 220, 420, 502, 620, 720, 820, 920, 1020, 1820, 2120)
ORDER BY series_Name, CAST(CASE WHEN CASE WHEN (CAST(ar.stratum_1 AS VARCHAR) ~ '^([0-9]+\.?[0-9]*|\.[0-9]+)$') THEN 1 ELSE 0 END = 1 THEN ar.stratum_1 ELSE null END AS INT)
;

-- ---- sql_server/checks/source_to_concept_map_frequency.sql ----
-- source_to_concept_map
select source_vocabulary_id, target_vocabulary_id, COUNT(*) as count 
from cdm.source_to_concept_map
group by source_vocabulary_id, target_vocabulary_id
order by source_vocabulary_id, target_vocabulary_id

-- ---- sql_server/checks/totalrecords.sql ----
SELECT
    CASE analysis_id
      WHEN 111 THEN 'Observation Period'
      WHEN 220 THEN 'Visit Occurrence'
      WHEN 420 THEN 'Condition Occurrence'
      WHEN 502 THEN 'Death'
      WHEN 620 THEN 'Procedure Occurrence'
      WHEN 720 THEN 'Drug Exposure'
      WHEN 820 THEN 'Observation'
      WHEN 920 THEN 'Drug Era'
      WHEN 1020 THEN 'Condition Era'
      WHEN 1820 THEN 'Measurement'
      WHEN 2120 THEN 'Device Exposure'
      ELSE ''
    END                AS series_name,
    stratum_1          AS x_calendar_month,
    count_value        AS y_record_count
FROM results.achilles_results
WHERE analysis_id IN (111, 220, 420, 502, 620, 720, 820, 920, 1020, 1820, 2120)
ORDER BY series_Name, CAST(CASE WHEN CASE WHEN (CAST(stratum_1 AS VARCHAR) ~ '^([0-9]+\.?[0-9]*|\.[0-9]+)$') THEN 1 ELSE 0 END = 1 THEN stratum_1 ELSE null END AS INT)
;

-- ---- sql_server/checks/unmapped_concepts_templated.sql ----
-- top 25 unmapped
SELECT 
	ROW_NUMBER() OVER(ORDER BY num_records desc) as row_num,
	source_value as source_value,
  CAST(source_concept_id AS VARCHAR) as source_concept_id,
  concept.concept_name as source_concept_name,
	floor((num_records+99)/100)*100 as n_records,
	100.0 * num_records/t.total_records as p_records
from drug as cte
cross join (select sum(num_records) as total_records from drug) t
left join cdm.concept as concept on cte.source_concept_id = concept.concept_id
where is_mapped = 0 and num_records > 5
order by num_records desc
 LIMIT 25;

-- ---- sql_server/checks/visit_length.sql ----
select
    CASE analysis_id
        WHEN 213 THEN 'Visit'
        WHEN 1313 THEN 'Visit Detail'
    END as domain,
    concept_id,
    concept_name,
    count_value,
    avg_value,
    stdev_value,
    min_value,
    p10_value,
    p25_value,
    median_value,
    p75_value,
    p90_value,
    max_value
from results.achilles_results_dist
left join cdm.concept on stratum_1 = cast(concept_id as VARCHAR)
where analysis_id IN (213, 1313)
;

-- ---- sql_server/checks/vocabulary_tables_count.sql ----
-- count on vocabulary tables check
select 'concept' as tablename, count(*) as count from cdm.concept
UNION ALL
select 'concept_ancestor' as tablename, count(*) as count from cdm.concept_ancestor
UNION ALL
select 'concept_class' as tablename, count(*) as count from cdm.concept_class
UNION ALL
select 'concept_relationship' as tablename, count(*) as count from cdm.concept_relationship
UNION ALL
select 'concept_synonym' as tablename, count(*) as count from cdm.concept_synonym
UNION ALL
select 'domain' as tablename, count(*) as count from cdm.domain
UNION ALL
select 'drug_strength' as tablename, count(*) as count from cdm.drug_strength
UNION ALL
select 'vocabulary' as tablename, count(*) as count from cdm.vocabulary
UNION ALL
select 'relationship' as tablename, count(*) as count from cdm.relationship

-- ---- sql_server/checks/vocabulary_tables_count_postgres.sql ----
-- Estimate of vocabulary table counts
SELECT
    c.relname AS tablename,
    c.reltuples::bigint as count
FROM pg_class c
LEFT JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE relkind = 'r'
  and nspname = 'cdm'
  and upper(relname) in (
  'CONCEPT', 'CONCEPT_ANCESTOR', 'CONCEPT_CLASS', 'CONCEPT_RELATIONSHIP',
  'CONCEPT_SYNONYM', 'DOMAIN', 'DRUG_STRENGTH', 'VOCABULARY', 'RELATIONSHIP')
ORDER BY c.reltuples DESC
;

-- ---- sql_server/checks/vocabulary_tables_count_sql_server.sql ----
-- Estimate of vocabulary table counts
SELECT
  t.[name] as tablename,
  SUM(p.rows) as count
FROM sys.partitions AS p
INNER JOIN sys.tables AS t ON p.[object_id] = t.[object_id]
INNER JOIN sys.schemas AS s ON s.[schema_id] = t.[schema_id]
WHERE s.name = N'cdm'
AND p.index_id IN (0,1)
and upper(t.[name]) in (
  'CONCEPT', 'CONCEPT_ANCESTOR', 'CONCEPT_CLASS', 'CONCEPT_RELATIONSHIP',
  'CONCEPT_SYNONYM', 'DOMAIN', 'DRUG_STRENGTH', 'VOCABULARY', 'RELATIONSHIP')
GROUP BY t.[name]
ORDER BY SUM(p.rows) DESC
;

-- ---- sql_server/getAchillesAnalyses.sql ----
select distinct analysis_id
from results.achilles_results
where analysis_id < 2000000
UNION
select distinct analysis_id
from results.achilles_results_dist
where analysis_id < 2000000
