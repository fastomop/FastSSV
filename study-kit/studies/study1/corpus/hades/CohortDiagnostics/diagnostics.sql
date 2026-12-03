-- Combined CohortDiagnostics SQL (40 files from output/rendered_pg/CohortDiagnostics/inst/sql)

-- ============================================================
-- SECTION: postgresql (2 files)
-- ============================================================

-- ---- postgresql/migrations/Migration_2-v3_1_0_ir_person_years.sql ----
-- changes incidence_rate.person_years from bigint to float
ALTER TABLE @database_schema.incidence_rate  ALTER COLUMN person_years TYPE  TYPE NUMERIC;


-- ---- postgresql/migrations/Migration_4-v3_2_1_cohort_name_field.sql ----
-- Set cohort name to larger field value
ALTER TABLE @database_schema.FALSE  ALTER COLUMN cohort_name TYPE  TYPE VARCHAR;


-- ============================================================
-- SECTION: sql_server (35 files)
-- ============================================================

-- ---- sql_server/14909.sql ----
CREATE TEMP TABLE Codesets  (codeset_id int NOT NULL,
  concept_id bigint NOT NULL
)
;
INSERT INTO Codesets (codeset_id, concept_id)
SELECT 0 as codeset_id, c.concept_id FROM (select distinct I.concept_id FROM
( 
  select concept_id from cdm.CONCEPT where concept_id in (192671)
UNION  select c.concept_id
  from cdm.CONCEPT c
  join cdm.CONCEPT_ANCESTOR ca on c.concept_id = ca.descendant_concept_id
  and ca.ancestor_concept_id in (192671)
  and c.invalid_reason is null
) I
) C
;
CREATE TEMP TABLE qualified_events
AS
WITH primary_events (event_id, person_id, start_date, end_date, op_start_date, op_end_date, visit_occurrence_id)  AS (
-- Begin Primary Events
select P.ordinal as event_id, P.person_id, P.start_date, P.end_date, op_start_date, op_end_date, cast(P.visit_occurrence_id as bigint) as visit_occurrence_id
FROM
(
  select E.person_id, E.start_date, E.end_date,
         row_number() OVER (PARTITION BY E.person_id ORDER BY E.sort_date ASC) ordinal,
         OP.observation_period_start_date as op_start_date, OP.observation_period_end_date as op_end_date, cast(E.visit_occurrence_id as bigint) as visit_occurrence_id
  FROM 
  (
  -- Begin Condition Occurrence Criteria
SELECT C.person_id, C.condition_occurrence_id as event_id, C.condition_start_date as start_date, COALESCE(C.condition_end_date, (C.condition_start_date + 1*INTERVAL'1 day')) as end_date,
  C.visit_occurrence_id, C.condition_start_date as sort_date
FROM 
(
  SELECT co.* 
  FROM cdm.CONDITION_OCCURRENCE co
  JOIN Codesets codesets on ((co.condition_concept_id = codesets.concept_id and codesets.codeset_id = 0))
) C
-- End Condition Occurrence Criteria
  ) E
	JOIN cdm.observation_period OP on E.person_id = OP.person_id and E.start_date >=  OP.observation_period_start_date and E.start_date <= op.observation_period_end_date
  WHERE (OP.OBSERVATION_PERIOD_START_DATE + 0*INTERVAL'1 day') <= E.START_DATE AND (E.START_DATE + 0*INTERVAL'1 day') <= OP.OBSERVATION_PERIOD_END_DATE
) P
-- End Primary Events
)
 SELECT
event_id, person_id, start_date, end_date, op_start_date, op_end_date, visit_occurrence_id
FROM
(
  select pe.event_id, pe.person_id, pe.start_date, pe.end_date, pe.op_start_date, pe.op_end_date, row_number() over (partition by pe.person_id order by pe.start_date ASC) as ordinal, cast(pe.visit_occurrence_id as bigint) as visit_occurrence_id
  FROM primary_events pe
) QE
;
ANALYZE qualified_events
;
--- Inclusion Rule Inserts
CREATE TEMP TABLE inclusion_events  (inclusion_rule_id bigint,
	person_id bigint,
	event_id bigint
);
CREATE TEMP TABLE included_events
AS
WITH cteIncludedEvents(event_id, person_id, start_date, end_date, op_start_date, op_end_date, ordinal)  AS (
  SELECT event_id, person_id, start_date, end_date, op_start_date, op_end_date, row_number() over (partition by person_id order by start_date ASC) as ordinal
  from
  (
    select Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date, SUM(coalesce(POWER(cast(2 as bigint), I.inclusion_rule_id), 0)) as inclusion_rule_mask
    from qualified_events Q
    LEFT JOIN inclusion_events I on I.person_id = Q.person_id and I.event_id = Q.event_id
    GROUP BY Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date
  ) MG -- matching groups
)
 SELECT
event_id, person_id, start_date, end_date, op_start_date, op_end_date
FROM
cteIncludedEvents Results
;
ANALYZE included_events
;
-- generate cohort periods into #final_cohort
CREATE TEMP TABLE cohort_rows
AS
WITH cohort_ends (event_id, person_id, end_date)  AS (
	-- cohort exit dates
  -- By default, cohort exit at the events op end date
select event_id, person_id, op_end_date as end_date from included_events
),
first_ends (person_id, start_date, end_date) as
(
	select F.person_id, F.start_date, F.end_date
	FROM (
	  select I.event_id, I.person_id, I.start_date, E.end_date, row_number() over (partition by I.person_id, I.event_id order by E.end_date) as ordinal 
	  from included_events I
	  join cohort_ends E on I.event_id = E.event_id and I.person_id = E.person_id and E.end_date >= I.start_date
	) F
	WHERE F.ordinal = 1
)
 SELECT
person_id, start_date, end_date
FROM
first_ends;
ANALYZE cohort_rows
;
CREATE TEMP TABLE final_cohort
AS
WITH cteEndDates (person_id, end_date)  AS (	
	SELECT
		person_id
		, (event_date + -1 * 0*INTERVAL'1 day')  as end_date
	FROM
	(
		SELECT
			person_id
			, event_date
			, event_type
			, MAX(start_ordinal) OVER (PARTITION BY person_id ORDER BY event_date, event_type ROWS UNBOUNDED PRECEDING) AS start_ordinal 
			, ROW_NUMBER() OVER (PARTITION BY person_id ORDER BY event_date, event_type) AS overall_ord
		FROM
		(
			SELECT
				person_id
				, start_date AS event_date
				, -1 AS event_type
				, ROW_NUMBER() OVER (PARTITION BY person_id ORDER BY start_date) AS start_ordinal
			FROM cohort_rows
			UNION ALL
			SELECT
				person_id
				, (end_date + 0*INTERVAL'1 day') as end_date
				, 1 AS event_type
				, NULL
			FROM cohort_rows
		) RAWDATA
	) e
	WHERE (2 * e.start_ordinal) - e.overall_ord = 0
),
cteEnds (person_id, start_date, end_date) AS
(
	SELECT
		 c.person_id
		, c.start_date
		, MIN(e.end_date) AS end_date
	FROM cohort_rows c
	JOIN cteEndDates e ON c.person_id = e.person_id AND e.end_date >= c.start_date
	GROUP BY c.person_id, c.start_date
)
 SELECT
person_id, min(start_date) as start_date, end_date
FROM
cteEnds
group by person_id, end_date
;
ANALYZE final_cohort
;
DELETE FROM results.cohort where cohort_definition_id = 1;
INSERT INTO results.cohort (cohort_definition_id, subject_id, cohort_start_date, cohort_end_date)
select 1 as cohort_definition_id, person_id, start_date, end_date 
FROM final_cohort CO
;
-- Find the event that is the 'best match' per person.  
-- the 'best match' is defined as the event that satisfies the most inclusion rules.
-- ties are solved by choosing the event that matches the earliest inclusion rule, and then earliest.
CREATE TEMP TABLE best_events
AS
SELECT
q.person_id, q.event_id
FROM
qualified_events Q
join (
	SELECT R.person_id, R.event_id, ROW_NUMBER() OVER (PARTITION BY R.person_id ORDER BY R.rule_count DESC,R.min_rule_id ASC, R.start_date ASC) AS rank_value
	FROM (
		SELECT Q.person_id, Q.event_id, COALESCE(COUNT(DISTINCT I.inclusion_rule_id), 0) AS rule_count, COALESCE(MIN(I.inclusion_rule_id), 0) AS min_rule_id, Q.start_date
		FROM qualified_events Q
		LEFT JOIN inclusion_events I ON q.person_id = i.person_id AND q.event_id = i.event_id
		GROUP BY Q.person_id, Q.event_id, Q.start_date
	) R
) ranked on Q.person_id = ranked.person_id and Q.event_id = ranked.event_id
WHERE ranked.rank_value = 1
;
ANALYZE best_events
;
-- modes of generation: (the same tables store the results for the different modes, identified by the mode_id column)
-- 0: all events
-- 1: best event
-- BEGIN: Inclusion Impact Analysis - event
-- calculte matching group counts
delete from results.cohort_inclusion_result where cohort_definition_id = 1 and mode_id = 0;
insert into results.cohort_inclusion_result (cohort_definition_id, inclusion_rule_mask, person_count, mode_id)
select 1 as cohort_definition_id, inclusion_rule_mask, COUNT(*) as person_count, 0 as mode_id
from
(
  select Q.person_id, Q.event_id, CAST(SUM(coalesce(POWER(cast(2 as bigint), I.inclusion_rule_id), 0)) AS bigint) as inclusion_rule_mask
  from qualified_events Q
  LEFT JOIN inclusion_events I on q.person_id = i.person_id and q.event_id = i.event_id
  GROUP BY Q.person_id, Q.event_id
) MG -- matching groups
group by inclusion_rule_mask
;
-- calculate gain counts 
delete from results.cohort_inclusion_stats where cohort_definition_id = 1 and mode_id = 0;
insert into results.cohort_inclusion_stats (cohort_definition_id, rule_sequence, person_count, gain_count, person_total, mode_id)
select ir.cohort_definition_id, ir.rule_sequence, coalesce(T.person_count, 0) as person_count, coalesce(SR.person_count, 0) gain_count, EventTotal.total, 0 as mode_id
from results.cohort_inclusion ir
left join
(
  select i.inclusion_rule_id, COUNT(i.event_id) as person_count
  from qualified_events Q
  JOIN inclusion_events i on Q.person_id = I.person_id and Q.event_id = i.event_id
  group by i.inclusion_rule_id
) T on ir.rule_sequence = T.inclusion_rule_id
CROSS JOIN (select count(*) as total_rules from results.cohort_inclusion where cohort_definition_id = 1) RuleTotal
CROSS JOIN (select COUNT(event_id) as total from qualified_events) EventTotal
LEFT JOIN results.cohort_inclusion_result SR on SR.mode_id = 0 AND SR.cohort_definition_id = 1 AND (POWER(cast(2 as bigint),RuleTotal.total_rules) - POWER(cast(2 as bigint),ir.rule_sequence) - 1) = SR.inclusion_rule_mask -- POWER(2,rule count) - POWER(2,rule sequence) - 1 is the mask for 'all except this rule'
WHERE ir.cohort_definition_id = 1
;
-- calculate totals
delete from results.cohort_summary_stats where cohort_definition_id = 1 and mode_id = 0;
insert into results.cohort_summary_stats (cohort_definition_id, base_count, final_count, mode_id)
select 1 as cohort_definition_id, PC.total as person_count, coalesce(FC.total, 0) as final_count, 0 as mode_id
FROM
(select COUNT(event_id) as total from qualified_events) PC,
(select sum(sr.person_count) as total
  from results.cohort_inclusion_result sr
  CROSS JOIN (select count(*) as total_rules from results.cohort_inclusion where cohort_definition_id = 1) RuleTotal
  where sr.mode_id = 0 and sr.cohort_definition_id = 1 and sr.inclusion_rule_mask = POWER(cast(2 as bigint),RuleTotal.total_rules)-1
) FC
;
-- END: Inclusion Impact Analysis - event
-- BEGIN: Inclusion Impact Analysis - person
-- calculte matching group counts
delete from results.cohort_inclusion_result where cohort_definition_id = 1 and mode_id = 1;
insert into results.cohort_inclusion_result (cohort_definition_id, inclusion_rule_mask, person_count, mode_id)
select 1 as cohort_definition_id, inclusion_rule_mask, COUNT(*) as person_count, 1 as mode_id
from
(
  select Q.person_id, Q.event_id, CAST(SUM(coalesce(POWER(cast(2 as bigint), I.inclusion_rule_id), 0)) AS bigint) as inclusion_rule_mask
  from best_events Q
  LEFT JOIN inclusion_events I on q.person_id = i.person_id and q.event_id = i.event_id
  GROUP BY Q.person_id, Q.event_id
) MG -- matching groups
group by inclusion_rule_mask
;
-- calculate gain counts 
delete from results.cohort_inclusion_stats where cohort_definition_id = 1 and mode_id = 1;
insert into results.cohort_inclusion_stats (cohort_definition_id, rule_sequence, person_count, gain_count, person_total, mode_id)
select ir.cohort_definition_id, ir.rule_sequence, coalesce(T.person_count, 0) as person_count, coalesce(SR.person_count, 0) gain_count, EventTotal.total, 1 as mode_id
from results.cohort_inclusion ir
left join
(
  select i.inclusion_rule_id, COUNT(i.event_id) as person_count
  from best_events Q
  JOIN inclusion_events i on Q.person_id = I.person_id and Q.event_id = i.event_id
  group by i.inclusion_rule_id
) T on ir.rule_sequence = T.inclusion_rule_id
CROSS JOIN (select count(*) as total_rules from results.cohort_inclusion where cohort_definition_id = 1) RuleTotal
CROSS JOIN (select COUNT(event_id) as total from best_events) EventTotal
LEFT JOIN results.cohort_inclusion_result SR on SR.mode_id = 1 AND SR.cohort_definition_id = 1 AND (POWER(cast(2 as bigint),RuleTotal.total_rules) - POWER(cast(2 as bigint),ir.rule_sequence) - 1) = SR.inclusion_rule_mask -- POWER(2,rule count) - POWER(2,rule sequence) - 1 is the mask for 'all except this rule'
WHERE ir.cohort_definition_id = 1
;
-- calculate totals
delete from results.cohort_summary_stats where cohort_definition_id = 1 and mode_id = 1;
insert into results.cohort_summary_stats (cohort_definition_id, base_count, final_count, mode_id)
select 1 as cohort_definition_id, PC.total as person_count, coalesce(FC.total, 0) as final_count, 1 as mode_id
FROM
(select COUNT(event_id) as total from best_events) PC,
(select sum(sr.person_count) as total
  from results.cohort_inclusion_result sr
  CROSS JOIN (select count(*) as total_rules from results.cohort_inclusion where cohort_definition_id = 1) RuleTotal
  where sr.mode_id = 1 and sr.cohort_definition_id = 1 and sr.inclusion_rule_mask = POWER(cast(2 as bigint),RuleTotal.total_rules)-1
) FC
;
-- END: Inclusion Impact Analysis - person
-- BEGIN: Censored Stats
-- END: Censored Stats
TRUNCATE TABLE best_events;
DROP TABLE best_events;
TRUNCATE TABLE cohort_rows;
DROP TABLE cohort_rows;
TRUNCATE TABLE final_cohort;
DROP TABLE final_cohort;
TRUNCATE TABLE inclusion_events;
DROP TABLE inclusion_events;
TRUNCATE TABLE qualified_events;
DROP TABLE qualified_events;
TRUNCATE TABLE included_events;
DROP TABLE included_events;
TRUNCATE TABLE Codesets;
DROP TABLE Codesets;


-- ---- sql_server/17492.sql ----
CREATE TEMP TABLE Codesets  (codeset_id int NOT NULL,
  concept_id bigint NOT NULL
)
;
INSERT INTO Codesets (codeset_id, concept_id)
SELECT 0 as codeset_id, c.concept_id FROM (select distinct I.concept_id FROM
( 
  select concept_id from cdm.CONCEPT where concept_id in (192671)
UNION  select c.concept_id
  from cdm.CONCEPT c
  join cdm.CONCEPT_ANCESTOR ca on c.concept_id = ca.descendant_concept_id
  and ca.ancestor_concept_id in (192671)
  and c.invalid_reason is null
) I
) C
;
CREATE TEMP TABLE qualified_events
AS
WITH primary_events (event_id, person_id, start_date, end_date, op_start_date, op_end_date, visit_occurrence_id)  AS (
-- Begin Primary Events
select P.ordinal as event_id, P.person_id, P.start_date, P.end_date, op_start_date, op_end_date, cast(P.visit_occurrence_id as bigint) as visit_occurrence_id
FROM
(
  select E.person_id, E.start_date, E.end_date,
         row_number() OVER (PARTITION BY E.person_id ORDER BY E.sort_date ASC) ordinal,
         OP.observation_period_start_date as op_start_date, OP.observation_period_end_date as op_end_date, cast(E.visit_occurrence_id as bigint) as visit_occurrence_id
  FROM 
  (
  -- Begin Condition Occurrence Criteria
SELECT C.person_id, C.condition_occurrence_id as event_id, C.condition_start_date as start_date, COALESCE(C.condition_end_date, (C.condition_start_date + 1*INTERVAL'1 day')) as end_date,
  C.visit_occurrence_id, C.condition_start_date as sort_date
FROM 
(
  SELECT co.* , row_number() over (PARTITION BY co.person_id ORDER BY co.condition_start_date, co.condition_occurrence_id) as ordinal
  FROM cdm.CONDITION_OCCURRENCE co
  JOIN Codesets codesets on ((co.condition_concept_id = codesets.concept_id and codesets.codeset_id = 0))
) C
WHERE C.ordinal = 1
-- End Condition Occurrence Criteria
  ) E
	JOIN cdm.observation_period OP on E.person_id = OP.person_id and E.start_date >=  OP.observation_period_start_date and E.start_date <= op.observation_period_end_date
  WHERE (OP.OBSERVATION_PERIOD_START_DATE + 0*INTERVAL'1 day') <= E.START_DATE AND (E.START_DATE + 0*INTERVAL'1 day') <= OP.OBSERVATION_PERIOD_END_DATE
) P
WHERE P.ordinal = 1
-- End Primary Events
)
 SELECT
event_id, person_id, start_date, end_date, op_start_date, op_end_date, visit_occurrence_id
FROM
(
  select pe.event_id, pe.person_id, pe.start_date, pe.end_date, pe.op_start_date, pe.op_end_date, row_number() over (partition by pe.person_id order by pe.start_date ASC) as ordinal, cast(pe.visit_occurrence_id as bigint) as visit_occurrence_id
  FROM primary_events pe
) QE
;
ANALYZE qualified_events
;
--- Inclusion Rule Inserts
CREATE TEMP TABLE inclusion_events  (inclusion_rule_id bigint,
	person_id bigint,
	event_id bigint
);
CREATE TEMP TABLE included_events
AS
WITH cteIncludedEvents(event_id, person_id, start_date, end_date, op_start_date, op_end_date, ordinal)  AS (
  SELECT event_id, person_id, start_date, end_date, op_start_date, op_end_date, row_number() over (partition by person_id order by start_date ASC) as ordinal
  from
  (
    select Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date, SUM(coalesce(POWER(cast(2 as bigint), I.inclusion_rule_id), 0)) as inclusion_rule_mask
    from qualified_events Q
    LEFT JOIN inclusion_events I on I.person_id = Q.person_id and I.event_id = Q.event_id
    GROUP BY Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date
  ) MG -- matching groups
)
 SELECT
event_id, person_id, start_date, end_date, op_start_date, op_end_date
FROM
cteIncludedEvents Results
WHERE Results.ordinal = 1
;
ANALYZE included_events
;
-- generate cohort periods into #final_cohort
CREATE TEMP TABLE cohort_rows
AS
WITH cohort_ends (event_id, person_id, end_date)  AS (
	-- cohort exit dates
  -- By default, cohort exit at the event's op end date
select event_id, person_id, op_end_date as end_date from included_events
),
first_ends (person_id, start_date, end_date) as
(
	select F.person_id, F.start_date, F.end_date
	FROM (
	  select I.event_id, I.person_id, I.start_date, E.end_date, row_number() over (partition by I.person_id, I.event_id order by E.end_date) as ordinal 
	  from included_events I
	  join cohort_ends E on I.event_id = E.event_id and I.person_id = E.person_id and E.end_date >= I.start_date
	) F
	WHERE F.ordinal = 1
)
 SELECT
person_id, start_date, end_date
FROM
first_ends;
ANALYZE cohort_rows
;
CREATE TEMP TABLE final_cohort
AS
WITH cteEndDates (person_id, end_date)  AS (	
	SELECT
		person_id
		, (event_date + -1 * 0*INTERVAL'1 day')  as end_date
	FROM
	(
		SELECT
			person_id
			, event_date
			, event_type
			, MAX(start_ordinal) OVER (PARTITION BY person_id ORDER BY event_date, event_type ROWS UNBOUNDED PRECEDING) AS start_ordinal 
			, ROW_NUMBER() OVER (PARTITION BY person_id ORDER BY event_date, event_type) AS overall_ord
		FROM
		(
			SELECT
				person_id
				, start_date AS event_date
				, -1 AS event_type
				, ROW_NUMBER() OVER (PARTITION BY person_id ORDER BY start_date) AS start_ordinal
			FROM cohort_rows
			UNION ALL
			SELECT
				person_id
				, (end_date + 0*INTERVAL'1 day') as end_date
				, 1 AS event_type
				, NULL
			FROM cohort_rows
		) RAWDATA
	) e
	WHERE (2 * e.start_ordinal) - e.overall_ord = 0
),
cteEnds (person_id, start_date, end_date) AS
(
	SELECT
		 c.person_id
		, c.start_date
		, MIN(e.end_date) AS end_date
	FROM cohort_rows c
	JOIN cteEndDates e ON c.person_id = e.person_id AND e.end_date >= c.start_date
	GROUP BY c.person_id, c.start_date
)
 SELECT
person_id, min(start_date) as start_date, end_date
FROM
cteEnds
group by person_id, end_date
;
ANALYZE final_cohort
;
DELETE FROM results.cohort where cohort_definition_id = 1;
INSERT INTO results.cohort (cohort_definition_id, subject_id, cohort_start_date, cohort_end_date)
select 1 as cohort_definition_id, person_id, start_date, end_date 
FROM final_cohort CO
;
-- Find the event that is the 'best match' per person.  
-- the 'best match' is defined as the event that satisfies the most inclusion rules.
-- ties are solved by choosing the event that matches the earliest inclusion rule, and then earliest.
CREATE TEMP TABLE best_events
AS
SELECT
q.person_id, q.event_id
FROM
qualified_events Q
join (
	SELECT R.person_id, R.event_id, ROW_NUMBER() OVER (PARTITION BY R.person_id ORDER BY R.rule_count DESC,R.min_rule_id ASC, R.start_date ASC) AS rank_value
	FROM (
		SELECT Q.person_id, Q.event_id, COALESCE(COUNT(DISTINCT I.inclusion_rule_id), 0) AS rule_count, COALESCE(MIN(I.inclusion_rule_id), 0) AS min_rule_id, Q.start_date
		FROM qualified_events Q
		LEFT JOIN inclusion_events I ON q.person_id = i.person_id AND q.event_id = i.event_id
		GROUP BY Q.person_id, Q.event_id, Q.start_date
	) R
) ranked on Q.person_id = ranked.person_id and Q.event_id = ranked.event_id
WHERE ranked.rank_value = 1
;
ANALYZE best_events
;
-- modes of generation: (the same tables store the results for the different modes, identified by the mode_id column)
-- 0: all events
-- 1: best event
-- BEGIN: Inclusion Impact Analysis - event
-- calculte matching group counts
delete from results.cohort_inclusion_result where cohort_definition_id = 1 and mode_id = 0;
insert into results.cohort_inclusion_result (cohort_definition_id, inclusion_rule_mask, person_count, mode_id)
select 1 as cohort_definition_id, inclusion_rule_mask, COUNT(*) as person_count, 0 as mode_id
from
(
  select Q.person_id, Q.event_id, CAST(SUM(coalesce(POWER(cast(2 as bigint), I.inclusion_rule_id), 0)) AS bigint) as inclusion_rule_mask
  from qualified_events Q
  LEFT JOIN inclusion_events I on q.person_id = i.person_id and q.event_id = i.event_id
  GROUP BY Q.person_id, Q.event_id
) MG -- matching groups
group by inclusion_rule_mask
;
-- calculate gain counts 
delete from results.cohort_inclusion_stats where cohort_definition_id = 1 and mode_id = 0;
insert into results.cohort_inclusion_stats (cohort_definition_id, rule_sequence, person_count, gain_count, person_total, mode_id)
select ir.cohort_definition_id, ir.rule_sequence, coalesce(T.person_count, 0) as person_count, coalesce(SR.person_count, 0) gain_count, EventTotal.total, 0 as mode_id
from results.cohort_inclusion ir
left join
(
  select i.inclusion_rule_id, COUNT(i.event_id) as person_count
  from qualified_events Q
  JOIN inclusion_events i on Q.person_id = I.person_id and Q.event_id = i.event_id
  group by i.inclusion_rule_id
) T on ir.rule_sequence = T.inclusion_rule_id
CROSS JOIN (select count(*) as total_rules from results.cohort_inclusion where cohort_definition_id = 1) RuleTotal
CROSS JOIN (select COUNT(event_id) as total from qualified_events) EventTotal
LEFT JOIN results.cohort_inclusion_result SR on SR.mode_id = 0 AND SR.cohort_definition_id = 1 AND (POWER(cast(2 as bigint),RuleTotal.total_rules) - POWER(cast(2 as bigint),ir.rule_sequence) - 1) = SR.inclusion_rule_mask -- POWER(2,rule count) - POWER(2,rule sequence) - 1 is the mask for 'all except this rule'
WHERE ir.cohort_definition_id = 1
;
-- calculate totals
delete from results.cohort_summary_stats where cohort_definition_id = 1 and mode_id = 0;
insert into results.cohort_summary_stats (cohort_definition_id, base_count, final_count, mode_id)
select 1 as cohort_definition_id, PC.total as person_count, coalesce(FC.total, 0) as final_count, 0 as mode_id
FROM
(select COUNT(event_id) as total from qualified_events) PC,
(select sum(sr.person_count) as total
  from results.cohort_inclusion_result sr
  CROSS JOIN (select count(*) as total_rules from results.cohort_inclusion where cohort_definition_id = 1) RuleTotal
  where sr.mode_id = 0 and sr.cohort_definition_id = 1 and sr.inclusion_rule_mask = POWER(cast(2 as bigint),RuleTotal.total_rules)-1
) FC
;
-- END: Inclusion Impact Analysis - event
-- BEGIN: Inclusion Impact Analysis - person
-- calculte matching group counts
delete from results.cohort_inclusion_result where cohort_definition_id = 1 and mode_id = 1;
insert into results.cohort_inclusion_result (cohort_definition_id, inclusion_rule_mask, person_count, mode_id)
select 1 as cohort_definition_id, inclusion_rule_mask, COUNT(*) as person_count, 1 as mode_id
from
(
  select Q.person_id, Q.event_id, CAST(SUM(coalesce(POWER(cast(2 as bigint), I.inclusion_rule_id), 0)) AS bigint) as inclusion_rule_mask
  from best_events Q
  LEFT JOIN inclusion_events I on q.person_id = i.person_id and q.event_id = i.event_id
  GROUP BY Q.person_id, Q.event_id
) MG -- matching groups
group by inclusion_rule_mask
;
-- calculate gain counts 
delete from results.cohort_inclusion_stats where cohort_definition_id = 1 and mode_id = 1;
insert into results.cohort_inclusion_stats (cohort_definition_id, rule_sequence, person_count, gain_count, person_total, mode_id)
select ir.cohort_definition_id, ir.rule_sequence, coalesce(T.person_count, 0) as person_count, coalesce(SR.person_count, 0) gain_count, EventTotal.total, 1 as mode_id
from results.cohort_inclusion ir
left join
(
  select i.inclusion_rule_id, COUNT(i.event_id) as person_count
  from best_events Q
  JOIN inclusion_events i on Q.person_id = I.person_id and Q.event_id = i.event_id
  group by i.inclusion_rule_id
) T on ir.rule_sequence = T.inclusion_rule_id
CROSS JOIN (select count(*) as total_rules from results.cohort_inclusion where cohort_definition_id = 1) RuleTotal
CROSS JOIN (select COUNT(event_id) as total from best_events) EventTotal
LEFT JOIN results.cohort_inclusion_result SR on SR.mode_id = 1 AND SR.cohort_definition_id = 1 AND (POWER(cast(2 as bigint),RuleTotal.total_rules) - POWER(cast(2 as bigint),ir.rule_sequence) - 1) = SR.inclusion_rule_mask -- POWER(2,rule count) - POWER(2,rule sequence) - 1 is the mask for 'all except this rule'
WHERE ir.cohort_definition_id = 1
;
-- calculate totals
delete from results.cohort_summary_stats where cohort_definition_id = 1 and mode_id = 1;
insert into results.cohort_summary_stats (cohort_definition_id, base_count, final_count, mode_id)
select 1 as cohort_definition_id, PC.total as person_count, coalesce(FC.total, 0) as final_count, 1 as mode_id
FROM
(select COUNT(event_id) as total from best_events) PC,
(select sum(sr.person_count) as total
  from results.cohort_inclusion_result sr
  CROSS JOIN (select count(*) as total_rules from results.cohort_inclusion where cohort_definition_id = 1) RuleTotal
  where sr.mode_id = 1 and sr.cohort_definition_id = 1 and sr.inclusion_rule_mask = POWER(cast(2 as bigint),RuleTotal.total_rules)-1
) FC
;
-- END: Inclusion Impact Analysis - person
-- BEGIN: Censored Stats
-- END: Censored Stats
TRUNCATE TABLE best_events;
DROP TABLE best_events;
TRUNCATE TABLE cohort_rows;
DROP TABLE cohort_rows;
TRUNCATE TABLE final_cohort;
DROP TABLE final_cohort;
TRUNCATE TABLE inclusion_events;
DROP TABLE inclusion_events;
TRUNCATE TABLE qualified_events;
DROP TABLE qualified_events;
TRUNCATE TABLE included_events;
DROP TABLE included_events;
TRUNCATE TABLE Codesets;
DROP TABLE Codesets;


-- ---- sql_server/17493.sql ----
CREATE TEMP TABLE Codesets  (codeset_id int NOT NULL,
  concept_id bigint NOT NULL
)
;
INSERT INTO Codesets (codeset_id, concept_id)
SELECT 0 as codeset_id, c.concept_id FROM (select distinct I.concept_id FROM
( 
  select concept_id from cdm.CONCEPT where concept_id in (192671)
UNION  select c.concept_id
  from cdm.CONCEPT c
  join cdm.CONCEPT_ANCESTOR ca on c.concept_id = ca.descendant_concept_id
  and ca.ancestor_concept_id in (192671)
  and c.invalid_reason is null
) I
) C
;
CREATE TEMP TABLE qualified_events
AS
WITH primary_events (event_id, person_id, start_date, end_date, op_start_date, op_end_date, visit_occurrence_id)  AS (
-- Begin Primary Events
select P.ordinal as event_id, P.person_id, P.start_date, P.end_date, op_start_date, op_end_date, cast(P.visit_occurrence_id as bigint) as visit_occurrence_id
FROM
(
  select E.person_id, E.start_date, E.end_date,
         row_number() OVER (PARTITION BY E.person_id ORDER BY E.sort_date ASC) ordinal,
         OP.observation_period_start_date as op_start_date, OP.observation_period_end_date as op_end_date, cast(E.visit_occurrence_id as bigint) as visit_occurrence_id
  FROM 
  (
  -- Begin Condition Occurrence Criteria
SELECT C.person_id, C.condition_occurrence_id as event_id, C.condition_start_date as start_date, COALESCE(C.condition_end_date, (C.condition_start_date + 1*INTERVAL'1 day')) as end_date,
  C.visit_occurrence_id, C.condition_start_date as sort_date
FROM 
(
  SELECT co.* , row_number() over (PARTITION BY co.person_id ORDER BY co.condition_start_date, co.condition_occurrence_id) as ordinal
  FROM cdm.CONDITION_OCCURRENCE co
  JOIN Codesets codesets on ((co.condition_concept_id = codesets.concept_id and codesets.codeset_id = 0))
) C
WHERE C.ordinal = 1
-- End Condition Occurrence Criteria
  ) E
	JOIN cdm.observation_period OP on E.person_id = OP.person_id and E.start_date >=  OP.observation_period_start_date and E.start_date <= op.observation_period_end_date
  WHERE (OP.OBSERVATION_PERIOD_START_DATE + 365*INTERVAL'1 day') <= E.START_DATE AND (E.START_DATE + 0*INTERVAL'1 day') <= OP.OBSERVATION_PERIOD_END_DATE
) P
WHERE P.ordinal = 1
-- End Primary Events
)
 SELECT
event_id, person_id, start_date, end_date, op_start_date, op_end_date, visit_occurrence_id
FROM
(
  select pe.event_id, pe.person_id, pe.start_date, pe.end_date, pe.op_start_date, pe.op_end_date, row_number() over (partition by pe.person_id order by pe.start_date ASC) as ordinal, cast(pe.visit_occurrence_id as bigint) as visit_occurrence_id
  FROM primary_events pe
) QE
;
ANALYZE qualified_events
;
--- Inclusion Rule Inserts
CREATE TEMP TABLE inclusion_events  (inclusion_rule_id bigint,
	person_id bigint,
	event_id bigint
);
CREATE TEMP TABLE included_events
AS
WITH cteIncludedEvents(event_id, person_id, start_date, end_date, op_start_date, op_end_date, ordinal)  AS (
  SELECT event_id, person_id, start_date, end_date, op_start_date, op_end_date, row_number() over (partition by person_id order by start_date ASC) as ordinal
  from
  (
    select Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date, SUM(coalesce(POWER(cast(2 as bigint), I.inclusion_rule_id), 0)) as inclusion_rule_mask
    from qualified_events Q
    LEFT JOIN inclusion_events I on I.person_id = Q.person_id and I.event_id = Q.event_id
    GROUP BY Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date
  ) MG -- matching groups
)
 SELECT
event_id, person_id, start_date, end_date, op_start_date, op_end_date
FROM
cteIncludedEvents Results
WHERE Results.ordinal = 1
;
ANALYZE included_events
;
-- generate cohort periods into #final_cohort
CREATE TEMP TABLE cohort_rows
AS
WITH cohort_ends (event_id, person_id, end_date)  AS (
	-- cohort exit dates
  -- By default, cohort exit at the event's op end date
select event_id, person_id, op_end_date as end_date from included_events
),
first_ends (person_id, start_date, end_date) as
(
	select F.person_id, F.start_date, F.end_date
	FROM (
	  select I.event_id, I.person_id, I.start_date, E.end_date, row_number() over (partition by I.person_id, I.event_id order by E.end_date) as ordinal 
	  from included_events I
	  join cohort_ends E on I.event_id = E.event_id and I.person_id = E.person_id and E.end_date >= I.start_date
	) F
	WHERE F.ordinal = 1
)
 SELECT
person_id, start_date, end_date
FROM
first_ends;
ANALYZE cohort_rows
;
CREATE TEMP TABLE final_cohort
AS
WITH cteEndDates (person_id, end_date)  AS (	
	SELECT
		person_id
		, (event_date + -1 * 0*INTERVAL'1 day')  as end_date
	FROM
	(
		SELECT
			person_id
			, event_date
			, event_type
			, MAX(start_ordinal) OVER (PARTITION BY person_id ORDER BY event_date, event_type ROWS UNBOUNDED PRECEDING) AS start_ordinal 
			, ROW_NUMBER() OVER (PARTITION BY person_id ORDER BY event_date, event_type) AS overall_ord
		FROM
		(
			SELECT
				person_id
				, start_date AS event_date
				, -1 AS event_type
				, ROW_NUMBER() OVER (PARTITION BY person_id ORDER BY start_date) AS start_ordinal
			FROM cohort_rows
			UNION ALL
			SELECT
				person_id
				, (end_date + 0*INTERVAL'1 day') as end_date
				, 1 AS event_type
				, NULL
			FROM cohort_rows
		) RAWDATA
	) e
	WHERE (2 * e.start_ordinal) - e.overall_ord = 0
),
cteEnds (person_id, start_date, end_date) AS
(
	SELECT
		 c.person_id
		, c.start_date
		, MIN(e.end_date) AS end_date
	FROM cohort_rows c
	JOIN cteEndDates e ON c.person_id = e.person_id AND e.end_date >= c.start_date
	GROUP BY c.person_id, c.start_date
)
 SELECT
person_id, min(start_date) as start_date, end_date
FROM
cteEnds
group by person_id, end_date
;
ANALYZE final_cohort
;
DELETE FROM results.cohort where cohort_definition_id = 1;
INSERT INTO results.cohort (cohort_definition_id, subject_id, cohort_start_date, cohort_end_date)
select 1 as cohort_definition_id, person_id, start_date, end_date 
FROM final_cohort CO
;
-- Find the event that is the 'best match' per person.  
-- the 'best match' is defined as the event that satisfies the most inclusion rules.
-- ties are solved by choosing the event that matches the earliest inclusion rule, and then earliest.
CREATE TEMP TABLE best_events
AS
SELECT
q.person_id, q.event_id
FROM
qualified_events Q
join (
	SELECT R.person_id, R.event_id, ROW_NUMBER() OVER (PARTITION BY R.person_id ORDER BY R.rule_count DESC,R.min_rule_id ASC, R.start_date ASC) AS rank_value
	FROM (
		SELECT Q.person_id, Q.event_id, COALESCE(COUNT(DISTINCT I.inclusion_rule_id), 0) AS rule_count, COALESCE(MIN(I.inclusion_rule_id), 0) AS min_rule_id, Q.start_date
		FROM qualified_events Q
		LEFT JOIN inclusion_events I ON q.person_id = i.person_id AND q.event_id = i.event_id
		GROUP BY Q.person_id, Q.event_id, Q.start_date
	) R
) ranked on Q.person_id = ranked.person_id and Q.event_id = ranked.event_id
WHERE ranked.rank_value = 1
;
ANALYZE best_events
;
-- modes of generation: (the same tables store the results for the different modes, identified by the mode_id column)
-- 0: all events
-- 1: best event
-- BEGIN: Inclusion Impact Analysis - event
-- calculte matching group counts
delete from results.cohort_inclusion_result where cohort_definition_id = 1 and mode_id = 0;
insert into results.cohort_inclusion_result (cohort_definition_id, inclusion_rule_mask, person_count, mode_id)
select 1 as cohort_definition_id, inclusion_rule_mask, COUNT(*) as person_count, 0 as mode_id
from
(
  select Q.person_id, Q.event_id, CAST(SUM(coalesce(POWER(cast(2 as bigint), I.inclusion_rule_id), 0)) AS bigint) as inclusion_rule_mask
  from qualified_events Q
  LEFT JOIN inclusion_events I on q.person_id = i.person_id and q.event_id = i.event_id
  GROUP BY Q.person_id, Q.event_id
) MG -- matching groups
group by inclusion_rule_mask
;
-- calculate gain counts 
delete from results.cohort_inclusion_stats where cohort_definition_id = 1 and mode_id = 0;
insert into results.cohort_inclusion_stats (cohort_definition_id, rule_sequence, person_count, gain_count, person_total, mode_id)
select ir.cohort_definition_id, ir.rule_sequence, coalesce(T.person_count, 0) as person_count, coalesce(SR.person_count, 0) gain_count, EventTotal.total, 0 as mode_id
from results.cohort_inclusion ir
left join
(
  select i.inclusion_rule_id, COUNT(i.event_id) as person_count
  from qualified_events Q
  JOIN inclusion_events i on Q.person_id = I.person_id and Q.event_id = i.event_id
  group by i.inclusion_rule_id
) T on ir.rule_sequence = T.inclusion_rule_id
CROSS JOIN (select count(*) as total_rules from results.cohort_inclusion where cohort_definition_id = 1) RuleTotal
CROSS JOIN (select COUNT(event_id) as total from qualified_events) EventTotal
LEFT JOIN results.cohort_inclusion_result SR on SR.mode_id = 0 AND SR.cohort_definition_id = 1 AND (POWER(cast(2 as bigint),RuleTotal.total_rules) - POWER(cast(2 as bigint),ir.rule_sequence) - 1) = SR.inclusion_rule_mask -- POWER(2,rule count) - POWER(2,rule sequence) - 1 is the mask for 'all except this rule'
WHERE ir.cohort_definition_id = 1
;
-- calculate totals
delete from results.cohort_summary_stats where cohort_definition_id = 1 and mode_id = 0;
insert into results.cohort_summary_stats (cohort_definition_id, base_count, final_count, mode_id)
select 1 as cohort_definition_id, PC.total as person_count, coalesce(FC.total, 0) as final_count, 0 as mode_id
FROM
(select COUNT(event_id) as total from qualified_events) PC,
(select sum(sr.person_count) as total
  from results.cohort_inclusion_result sr
  CROSS JOIN (select count(*) as total_rules from results.cohort_inclusion where cohort_definition_id = 1) RuleTotal
  where sr.mode_id = 0 and sr.cohort_definition_id = 1 and sr.inclusion_rule_mask = POWER(cast(2 as bigint),RuleTotal.total_rules)-1
) FC
;
-- END: Inclusion Impact Analysis - event
-- BEGIN: Inclusion Impact Analysis - person
-- calculte matching group counts
delete from results.cohort_inclusion_result where cohort_definition_id = 1 and mode_id = 1;
insert into results.cohort_inclusion_result (cohort_definition_id, inclusion_rule_mask, person_count, mode_id)
select 1 as cohort_definition_id, inclusion_rule_mask, COUNT(*) as person_count, 1 as mode_id
from
(
  select Q.person_id, Q.event_id, CAST(SUM(coalesce(POWER(cast(2 as bigint), I.inclusion_rule_id), 0)) AS bigint) as inclusion_rule_mask
  from best_events Q
  LEFT JOIN inclusion_events I on q.person_id = i.person_id and q.event_id = i.event_id
  GROUP BY Q.person_id, Q.event_id
) MG -- matching groups
group by inclusion_rule_mask
;
-- calculate gain counts 
delete from results.cohort_inclusion_stats where cohort_definition_id = 1 and mode_id = 1;
insert into results.cohort_inclusion_stats (cohort_definition_id, rule_sequence, person_count, gain_count, person_total, mode_id)
select ir.cohort_definition_id, ir.rule_sequence, coalesce(T.person_count, 0) as person_count, coalesce(SR.person_count, 0) gain_count, EventTotal.total, 1 as mode_id
from results.cohort_inclusion ir
left join
(
  select i.inclusion_rule_id, COUNT(i.event_id) as person_count
  from best_events Q
  JOIN inclusion_events i on Q.person_id = I.person_id and Q.event_id = i.event_id
  group by i.inclusion_rule_id
) T on ir.rule_sequence = T.inclusion_rule_id
CROSS JOIN (select count(*) as total_rules from results.cohort_inclusion where cohort_definition_id = 1) RuleTotal
CROSS JOIN (select COUNT(event_id) as total from best_events) EventTotal
LEFT JOIN results.cohort_inclusion_result SR on SR.mode_id = 1 AND SR.cohort_definition_id = 1 AND (POWER(cast(2 as bigint),RuleTotal.total_rules) - POWER(cast(2 as bigint),ir.rule_sequence) - 1) = SR.inclusion_rule_mask -- POWER(2,rule count) - POWER(2,rule sequence) - 1 is the mask for 'all except this rule'
WHERE ir.cohort_definition_id = 1
;
-- calculate totals
delete from results.cohort_summary_stats where cohort_definition_id = 1 and mode_id = 1;
insert into results.cohort_summary_stats (cohort_definition_id, base_count, final_count, mode_id)
select 1 as cohort_definition_id, PC.total as person_count, coalesce(FC.total, 0) as final_count, 1 as mode_id
FROM
(select COUNT(event_id) as total from best_events) PC,
(select sum(sr.person_count) as total
  from results.cohort_inclusion_result sr
  CROSS JOIN (select count(*) as total_rules from results.cohort_inclusion where cohort_definition_id = 1) RuleTotal
  where sr.mode_id = 1 and sr.cohort_definition_id = 1 and sr.inclusion_rule_mask = POWER(cast(2 as bigint),RuleTotal.total_rules)-1
) FC
;
-- END: Inclusion Impact Analysis - person
-- BEGIN: Censored Stats
-- END: Censored Stats
TRUNCATE TABLE best_events;
DROP TABLE best_events;
TRUNCATE TABLE cohort_rows;
DROP TABLE cohort_rows;
TRUNCATE TABLE final_cohort;
DROP TABLE final_cohort;
TRUNCATE TABLE inclusion_events;
DROP TABLE inclusion_events;
TRUNCATE TABLE qualified_events;
DROP TABLE qualified_events;
TRUNCATE TABLE included_events;
DROP TABLE included_events;
TRUNCATE TABLE Codesets;
DROP TABLE Codesets;


-- ---- sql_server/17720.sql ----
CREATE TEMP TABLE Codesets  (codeset_id int NOT NULL,
  concept_id bigint NOT NULL
)
;
INSERT INTO Codesets (codeset_id, concept_id)
SELECT 0 as codeset_id, c.concept_id FROM (select distinct I.concept_id FROM
( 
  select concept_id from cdm.CONCEPT where concept_id in (201820,442793,443238)
UNION  select c.concept_id
  from cdm.CONCEPT c
  join cdm.CONCEPT_ANCESTOR ca on c.concept_id = ca.descendant_concept_id
  and ca.ancestor_concept_id in (201820,442793,443238)
  and c.invalid_reason is null
) I
LEFT JOIN
(
  select concept_id from cdm.CONCEPT where concept_id in (201254,4058243,435216,40484648)
UNION  select c.concept_id
  from cdm.CONCEPT c
  join cdm.CONCEPT_ANCESTOR ca on c.concept_id = ca.descendant_concept_id
  and ca.ancestor_concept_id in (201254,4058243,435216,40484648)
  and c.invalid_reason is null
) E ON I.concept_id = E.concept_id
WHERE E.concept_id is null
) C UNION ALL 
SELECT 1 as codeset_id, c.concept_id FROM (select distinct I.concept_id FROM
( 
  select concept_id from cdm.CONCEPT where concept_id in (40769338,43021173,42539022,46270562)
UNION  select c.concept_id
  from cdm.CONCEPT c
  join cdm.CONCEPT_ANCESTOR ca on c.concept_id = ca.descendant_concept_id
  and ca.ancestor_concept_id in (40769338,43021173,42539022,46270562)
  and c.invalid_reason is null
) I
) C
;
CREATE TEMP TABLE qualified_events
AS
WITH primary_events (event_id, person_id, start_date, end_date, op_start_date, op_end_date, visit_occurrence_id)  AS (
-- Begin Primary Events
select P.ordinal as event_id, P.person_id, P.start_date, P.end_date, op_start_date, op_end_date, cast(P.visit_occurrence_id as bigint) as visit_occurrence_id
FROM
(
  select E.person_id, E.start_date, E.end_date,
         row_number() OVER (PARTITION BY E.person_id ORDER BY E.sort_date ASC) ordinal,
         OP.observation_period_start_date as op_start_date, OP.observation_period_end_date as op_end_date, cast(E.visit_occurrence_id as bigint) as visit_occurrence_id
  FROM 
  (
  -- Begin Condition Occurrence Criteria
SELECT C.person_id, C.condition_occurrence_id as event_id, C.condition_start_date as start_date, COALESCE(C.condition_end_date, (C.condition_start_date + 1*INTERVAL'1 day')) as end_date,
  C.visit_occurrence_id, C.condition_start_date as sort_date
FROM 
(
  SELECT co.* 
  FROM cdm.CONDITION_OCCURRENCE co
  JOIN Codesets codesets on ((co.condition_concept_id = codesets.concept_id and codesets.codeset_id = 0))
) C
-- End Condition Occurrence Criteria
UNION ALL
-- Begin Observation Criteria
select C.person_id, C.observation_id as event_id, C.observation_date as start_date, (C.observation_date + 1*INTERVAL'1 day') as END_DATE,
       C.visit_occurrence_id, C.observation_date as sort_date
from 
(
  select o.* 
  FROM cdm.OBSERVATION o
JOIN Codesets codesets on ((o.observation_concept_id = codesets.concept_id and codesets.codeset_id = 1))
) C
-- End Observation Criteria
  ) E
	JOIN cdm.observation_period OP on E.person_id = OP.person_id and E.start_date >=  OP.observation_period_start_date and E.start_date <= op.observation_period_end_date
  WHERE (OP.OBSERVATION_PERIOD_START_DATE + 0*INTERVAL'1 day') <= E.START_DATE AND (E.START_DATE + 0*INTERVAL'1 day') <= OP.OBSERVATION_PERIOD_END_DATE
) P
WHERE P.ordinal = 1
-- End Primary Events
)
 SELECT
event_id, person_id, start_date, end_date, op_start_date, op_end_date, visit_occurrence_id
FROM
(
  select pe.event_id, pe.person_id, pe.start_date, pe.end_date, pe.op_start_date, pe.op_end_date, row_number() over (partition by pe.person_id order by pe.start_date ASC) as ordinal, cast(pe.visit_occurrence_id as bigint) as visit_occurrence_id
  FROM primary_events pe
) QE
;
ANALYZE qualified_events
;
--- Inclusion Rule Inserts
CREATE TEMP TABLE inclusion_events  (inclusion_rule_id bigint,
	person_id bigint,
	event_id bigint
);
CREATE TEMP TABLE included_events
AS
WITH cteIncludedEvents(event_id, person_id, start_date, end_date, op_start_date, op_end_date, ordinal)  AS (
  SELECT event_id, person_id, start_date, end_date, op_start_date, op_end_date, row_number() over (partition by person_id order by start_date ASC) as ordinal
  from
  (
    select Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date, SUM(coalesce(POWER(cast(2 as bigint), I.inclusion_rule_id), 0)) as inclusion_rule_mask
    from qualified_events Q
    LEFT JOIN inclusion_events I on I.person_id = Q.person_id and I.event_id = Q.event_id
    GROUP BY Q.event_id, Q.person_id, Q.start_date, Q.end_date, Q.op_start_date, Q.op_end_date
  ) MG -- matching groups
)
 SELECT
event_id, person_id, start_date, end_date, op_start_date, op_end_date
FROM
cteIncludedEvents Results
WHERE Results.ordinal = 1
;
ANALYZE included_events
;
-- generate cohort periods into #final_cohort
CREATE TEMP TABLE cohort_rows
AS
WITH cohort_ends (event_id, person_id, end_date)  AS (
	-- cohort exit dates
  -- By default, cohort exit at the event's op end date
select event_id, person_id, op_end_date as end_date from included_events
),
first_ends (person_id, start_date, end_date) as
(
	select F.person_id, F.start_date, F.end_date
	FROM (
	  select I.event_id, I.person_id, I.start_date, E.end_date, row_number() over (partition by I.person_id, I.event_id order by E.end_date) as ordinal 
	  from included_events I
	  join cohort_ends E on I.event_id = E.event_id and I.person_id = E.person_id and E.end_date >= I.start_date
	) F
	WHERE F.ordinal = 1
)
 SELECT
person_id, start_date, end_date
FROM
first_ends;
ANALYZE cohort_rows
;
CREATE TEMP TABLE final_cohort
AS
WITH cteEndDates (person_id, end_date)  AS (	
	SELECT
		person_id
		, (event_date + -1 * 0*INTERVAL'1 day')  as end_date
	FROM
	(
		SELECT
			person_id
			, event_date
			, event_type
			, MAX(start_ordinal) OVER (PARTITION BY person_id ORDER BY event_date, event_type ROWS UNBOUNDED PRECEDING) AS start_ordinal 
			, ROW_NUMBER() OVER (PARTITION BY person_id ORDER BY event_date, event_type) AS overall_ord
		FROM
		(
			SELECT
				person_id
				, start_date AS event_date
				, -1 AS event_type
				, ROW_NUMBER() OVER (PARTITION BY person_id ORDER BY start_date) AS start_ordinal
			FROM cohort_rows
			UNION ALL
			SELECT
				person_id
				, (end_date + 0*INTERVAL'1 day') as end_date
				, 1 AS event_type
				, NULL
			FROM cohort_rows
		) RAWDATA
	) e
	WHERE (2 * e.start_ordinal) - e.overall_ord = 0
),
cteEnds (person_id, start_date, end_date) AS
(
	SELECT
		 c.person_id
		, c.start_date
		, MIN(e.end_date) AS end_date
	FROM cohort_rows c
	JOIN cteEndDates e ON c.person_id = e.person_id AND e.end_date >= c.start_date
	GROUP BY c.person_id, c.start_date
)
 SELECT
person_id, min(start_date) as start_date, end_date
FROM
cteEnds
group by person_id, end_date
;
ANALYZE final_cohort
;
DELETE FROM results.cohort where cohort_definition_id = 1;
INSERT INTO results.cohort (cohort_definition_id, subject_id, cohort_start_date, cohort_end_date)
select 1 as cohort_definition_id, person_id, start_date, end_date 
FROM final_cohort CO
;
-- Find the event that is the 'best match' per person.  
-- the 'best match' is defined as the event that satisfies the most inclusion rules.
-- ties are solved by choosing the event that matches the earliest inclusion rule, and then earliest.
CREATE TEMP TABLE best_events
AS
SELECT
q.person_id, q.event_id
FROM
qualified_events Q
join (
	SELECT R.person_id, R.event_id, ROW_NUMBER() OVER (PARTITION BY R.person_id ORDER BY R.rule_count DESC,R.min_rule_id ASC, R.start_date ASC) AS rank_value
	FROM (
		SELECT Q.person_id, Q.event_id, COALESCE(COUNT(DISTINCT I.inclusion_rule_id), 0) AS rule_count, COALESCE(MIN(I.inclusion_rule_id), 0) AS min_rule_id, Q.start_date
		FROM qualified_events Q
		LEFT JOIN inclusion_events I ON q.person_id = i.person_id AND q.event_id = i.event_id
		GROUP BY Q.person_id, Q.event_id, Q.start_date
	) R
) ranked on Q.person_id = ranked.person_id and Q.event_id = ranked.event_id
WHERE ranked.rank_value = 1
;
ANALYZE best_events
;
-- modes of generation: (the same tables store the results for the different modes, identified by the mode_id column)
-- 0: all events
-- 1: best event
-- BEGIN: Inclusion Impact Analysis - event
-- calculte matching group counts
delete from results.cohort_inclusion_result where cohort_definition_id = 1 and mode_id = 0;
insert into results.cohort_inclusion_result (cohort_definition_id, inclusion_rule_mask, person_count, mode_id)
select 1 as cohort_definition_id, inclusion_rule_mask, COUNT(*) as person_count, 0 as mode_id
from
(
  select Q.person_id, Q.event_id, CAST(SUM(coalesce(POWER(cast(2 as bigint), I.inclusion_rule_id), 0)) AS bigint) as inclusion_rule_mask
  from qualified_events Q
  LEFT JOIN inclusion_events I on q.person_id = i.person_id and q.event_id = i.event_id
  GROUP BY Q.person_id, Q.event_id
) MG -- matching groups
group by inclusion_rule_mask
;
-- calculate gain counts 
delete from results.cohort_inclusion_stats where cohort_definition_id = 1 and mode_id = 0;
insert into results.cohort_inclusion_stats (cohort_definition_id, rule_sequence, person_count, gain_count, person_total, mode_id)
select ir.cohort_definition_id, ir.rule_sequence, coalesce(T.person_count, 0) as person_count, coalesce(SR.person_count, 0) gain_count, EventTotal.total, 0 as mode_id
from results.cohort_inclusion ir
left join
(
  select i.inclusion_rule_id, COUNT(i.event_id) as person_count
  from qualified_events Q
  JOIN inclusion_events i on Q.person_id = I.person_id and Q.event_id = i.event_id
  group by i.inclusion_rule_id
) T on ir.rule_sequence = T.inclusion_rule_id
CROSS JOIN (select count(*) as total_rules from results.cohort_inclusion where cohort_definition_id = 1) RuleTotal
CROSS JOIN (select COUNT(event_id) as total from qualified_events) EventTotal
LEFT JOIN results.cohort_inclusion_result SR on SR.mode_id = 0 AND SR.cohort_definition_id = 1 AND (POWER(cast(2 as bigint),RuleTotal.total_rules) - POWER(cast(2 as bigint),ir.rule_sequence) - 1) = SR.inclusion_rule_mask -- POWER(2,rule count) - POWER(2,rule sequence) - 1 is the mask for 'all except this rule'
WHERE ir.cohort_definition_id = 1
;
-- calculate totals
delete from results.cohort_summary_stats where cohort_definition_id = 1 and mode_id = 0;
insert into results.cohort_summary_stats (cohort_definition_id, base_count, final_count, mode_id)
select 1 as cohort_definition_id, PC.total as person_count, coalesce(FC.total, 0) as final_count, 0 as mode_id
FROM
(select COUNT(event_id) as total from qualified_events) PC,
(select sum(sr.person_count) as total
  from results.cohort_inclusion_result sr
  CROSS JOIN (select count(*) as total_rules from results.cohort_inclusion where cohort_definition_id = 1) RuleTotal
  where sr.mode_id = 0 and sr.cohort_definition_id = 1 and sr.inclusion_rule_mask = POWER(cast(2 as bigint),RuleTotal.total_rules)-1
) FC
;
-- END: Inclusion Impact Analysis - event
-- BEGIN: Inclusion Impact Analysis - person
-- calculte matching group counts
delete from results.cohort_inclusion_result where cohort_definition_id = 1 and mode_id = 1;
insert into results.cohort_inclusion_result (cohort_definition_id, inclusion_rule_mask, person_count, mode_id)
select 1 as cohort_definition_id, inclusion_rule_mask, COUNT(*) as person_count, 1 as mode_id
from
(
  select Q.person_id, Q.event_id, CAST(SUM(coalesce(POWER(cast(2 as bigint), I.inclusion_rule_id), 0)) AS bigint) as inclusion_rule_mask
  from best_events Q
  LEFT JOIN inclusion_events I on q.person_id = i.person_id and q.event_id = i.event_id
  GROUP BY Q.person_id, Q.event_id
) MG -- matching groups
group by inclusion_rule_mask
;
-- calculate gain counts 
delete from results.cohort_inclusion_stats where cohort_definition_id = 1 and mode_id = 1;
insert into results.cohort_inclusion_stats (cohort_definition_id, rule_sequence, person_count, gain_count, person_total, mode_id)
select ir.cohort_definition_id, ir.rule_sequence, coalesce(T.person_count, 0) as person_count, coalesce(SR.person_count, 0) gain_count, EventTotal.total, 1 as mode_id
from results.cohort_inclusion ir
left join
(
  select i.inclusion_rule_id, COUNT(i.event_id) as person_count
  from best_events Q
  JOIN inclusion_events i on Q.person_id = I.person_id and Q.event_id = i.event_id
  group by i.inclusion_rule_id
) T on ir.rule_sequence = T.inclusion_rule_id
CROSS JOIN (select count(*) as total_rules from results.cohort_inclusion where cohort_definition_id = 1) RuleTotal
CROSS JOIN (select COUNT(event_id) as total from best_events) EventTotal
LEFT JOIN results.cohort_inclusion_result SR on SR.mode_id = 1 AND SR.cohort_definition_id = 1 AND (POWER(cast(2 as bigint),RuleTotal.total_rules) - POWER(cast(2 as bigint),ir.rule_sequence) - 1) = SR.inclusion_rule_mask -- POWER(2,rule count) - POWER(2,rule sequence) - 1 is the mask for 'all except this rule'
WHERE ir.cohort_definition_id = 1
;
-- calculate totals
delete from results.cohort_summary_stats where cohort_definition_id = 1 and mode_id = 1;
insert into results.cohort_summary_stats (cohort_definition_id, base_count, final_count, mode_id)
select 1 as cohort_definition_id, PC.total as person_count, coalesce(FC.total, 0) as final_count, 1 as mode_id
FROM
(select COUNT(event_id) as total from best_events) PC,
(select sum(sr.person_count) as total
  from results.cohort_inclusion_result sr
  CROSS JOIN (select count(*) as total_rules from results.cohort_inclusion where cohort_definition_id = 1) RuleTotal
  where sr.mode_id = 1 and sr.cohort_definition_id = 1 and sr.inclusion_rule_mask = POWER(cast(2 as bigint),RuleTotal.total_rules)-1
) FC
;
-- END: Inclusion Impact Analysis - person
-- BEGIN: Censored Stats
-- END: Censored Stats
TRUNCATE TABLE best_events;
DROP TABLE best_events;
TRUNCATE TABLE cohort_rows;
DROP TABLE cohort_rows;
TRUNCATE TABLE final_cohort;
DROP TABLE final_cohort;
TRUNCATE TABLE inclusion_events;
DROP TABLE inclusion_events;
TRUNCATE TABLE qualified_events;
DROP TABLE qualified_events;
TRUNCATE TABLE included_events;
DROP TABLE included_events;
TRUNCATE TABLE Codesets;
DROP TABLE Codesets;


-- ---- sql_server/CohortCounts.sql ----
SELECT cohort_definition_id AS cohort_id,
    COUNT(*) AS cohort_entries,
    COUNT(DISTINCT subject_id) AS cohort_subjects
FROM results.cohort 
WHERE cohort_definition_id IN (FALSE_ids)
GROUP BY cohort_definition_id;


-- ---- sql_server/CohortEntryBreakdown.sql ----
SELECT domain_table,
  domain_field,
  concept.concept_id,
	sum(concept_count) as concept_count,
	max(subject_count) as subject_count
	,concept_name
FROM (
	SELECT '@domain_table' AS domain_table,
	  '@domain_concept_id' AS domain_field,
	  @domain_concept_id AS concept_id,
		COUNT(*) AS concept_count,
		COUNT(distinct subject_id) AS subject_count
	FROM results.cohort
	INNER JOIN cdm.@domain_table
		ON subject_id = person_id
			AND cohort_start_date = @domain_start_date
	INNER JOIN @concept_set_table
		ON @domain_concept_id = concept_id
	WHERE cohort_definition_id = FALSE_id
		AND codeset_id IN (@primary_codeset_ids)
	GROUP BY @domain_concept_id
	) concept_counts
INNER JOIN cdm.concept
	ON concept_counts.concept_id = concept.concept_id
GROUP BY domain_table, domain_field, concept.concept_id;


-- ---- sql_server/CohortSourceCodes.sql ----
DROP TABLE IF EXISTS all_concept_ids;
CREATE TEMP TABLE all_concept_ids
AS
SELECT
DISTINCT concept_id
FROM
@instantiated_concept_sets;
ANALYZE all_concept_ids
;
DROP TABLE IF EXISTS @include_source_concept_table;
CREATE TABLE @include_source_concept_table
 AS
SELECT
DISTINCT
    codeset_id AS concept_set_id,
	concept_sets.concept_id,
	COALESCE(source_concept_id, concept_sets.concept_id) as source_concept_id,
	concept_subjects,
	concept_count
FROM
@instantiated_concept_sets concept_sets
INNER JOIN (
-- condition_occurrence
	SELECT condition_concept_id AS concept_id,
		condition_source_concept_id AS source_concept_id,
		COUNT(DISTINCT observation_period.person_id) AS concept_subjects,
		COUNT(*) AS concept_count
	FROM cdm.condition_occurrence
	INNER JOIN cdm.observation_period
		ON condition_occurrence.person_id = observation_period.person_id
			AND condition_start_date >= observation_period_start_date
			AND condition_start_date <= observation_period_end_date
	WHERE condition_concept_id IN (SELECT concept_id FROM all_concept_ids)
	GROUP BY condition_concept_id,
		condition_source_concept_id
	UNION ALL
-- drug_exposure
	SELECT drug_concept_id AS concept_id,
		drug_source_concept_id AS source_concept_id,
		COUNT(DISTINCT observation_period.person_id) AS concept_subjects,
		COUNT(*) AS concept_count
	FROM cdm.drug_exposure
	INNER JOIN cdm.observation_period
		ON drug_exposure.person_id = observation_period.person_id
			AND drug_exposure_start_date >= observation_period_start_date
			AND drug_exposure_start_date <= observation_period_end_date
	WHERE drug_concept_id IN (SELECT concept_id FROM all_concept_ids)
	GROUP BY drug_concept_id,
		drug_source_concept_id
	UNION ALL
-- procedure_occurrence
	SELECT procedure_concept_id AS concept_id,
		procedure_source_concept_id AS source_concept_id,
		COUNT(DISTINCT observation_period.person_id) AS concept_subjects,
		COUNT(*) AS concept_count
	FROM cdm.procedure_occurrence
	INNER JOIN cdm.observation_period
		ON procedure_occurrence.person_id = observation_period.person_id
			AND procedure_date >= observation_period_start_date
			AND procedure_date <= observation_period_end_date
	GROUP BY procedure_concept_id,
		procedure_source_concept_id
	UNION ALL
-- measurement
	SELECT measurement_concept_id AS concept_id,
		measurement_source_concept_id AS source_concept_id,
		COUNT(DISTINCT observation_period.person_id) AS concept_subjects,
		COUNT(*) AS concept_count
	FROM cdm.measurement
	INNER JOIN cdm.observation_period
		ON measurement.person_id = observation_period.person_id
			AND measurement_date >= observation_period_start_date
			AND measurement_date <= observation_period_end_date
	GROUP BY measurement_concept_id,
		measurement_source_concept_id
	UNION ALL
-- observation
	SELECT observation_concept_id AS concept_id,
		observation_source_concept_id AS source_concept_id,
		COUNT(DISTINCT observation_period.person_id) AS concept_subjects,
		COUNT(*) AS concept_count
	FROM cdm.observation
	INNER JOIN cdm.observation_period
		ON observation.person_id = observation_period.person_id
			AND observation_date >= observation_period_start_date
			AND observation_date <= observation_period_end_date
	GROUP BY observation_concept_id,
		observation_source_concept_id
	UNION ALL
-- visit_occurrence
	SELECT visit_concept_id AS concept_id,
		visit_source_concept_id AS source_concept_id,
		COUNT(DISTINCT observation_period.person_id) AS concept_subjects,
		COUNT(*) AS concept_count
	FROM cdm.visit_occurrence
	INNER JOIN cdm.observation_period
		ON visit_occurrence.person_id = observation_period.person_id
			AND visit_start_date >= observation_period_start_date
			AND visit_start_date <= observation_period_end_date
	GROUP BY visit_concept_id,
		visit_source_concept_id
	) concept_counts
	ON concept_sets.concept_id = concept_counts.concept_id;
TRUNCATE TABLE all_concept_ids;
DROP TABLE all_concept_ids;


-- ---- sql_server/CohortSourceConceptsFromCcTable.sql ----
SELECT codeset_id AS concept_set_id,
	standard_concept.concept_id,
	standard_concept.concept_name,
	source_concept.concept_code,
	source_concept.vocabulary_id AS source_vocabulary_id,
	source_concept.concept_id AS source_concept_id,
	source_concept.concept_name AS source_concept_name,
	source_concept.concept_count,
	source_concept.concept_subjects
FROM Codesets codesets
INNER JOIN cdm.concept standard_concept
	ON standard_concept.concept_id = codesets.concept_id
INNER JOIN (
  SELECT concept_id_2 AS standard_concept_id,
    concept.concept_id,
    concept.concept_name,
    concept.concept_code,
    concept.vocabulary_id,
	concept_count,
	concept_subjects
  FROM cdm.concept_relationship
  INNER JOIN cdm.concept
  	ON concept.concept_id = concept_id_1
  INNER JOIN concept_counts concept_counts
	 ON concept_counts.concept_id = concept.concept_id  	
  WHERE relationship_id = 'Maps to'
    AND (standard_concept IS NULL OR standard_concept != 'S')
 ) source_concept
 	ON source_concept.standard_concept_id = standard_concept.concept_id
WHERE standard_concept.standard_concept = 'S';


-- ---- sql_server/CohortStandardConceptsFromCcTable.sql ----
SELECT codeset_id AS concept_set_id,
	standard_concept.concept_id,
	standard_concept.concept_name,
	concept_counts.concept_count,
	concept_counts.concept_subjects
FROM Codesets codesets
INNER JOIN concept_counts concept_counts
	ON concept_counts.concept_id = codesets.concept_id
INNER JOIN cdm.concept standard_concept
	ON standard_concept.concept_id = codesets.concept_id
WHERE standard_concept.standard_concept = 'S';


-- ---- sql_server/ComputeIncidenceRates.sql ----
DROP TABLE IF EXISTS numerator;
CREATE TEMP TABLE numerator 
AS
SELECT
EXTRACT(YEAR FROM cohort_start_date) AS calendar_year,
	FLOOR((EXTRACT(YEAR FROM cohort_start_date) - year_of_birth) / 10) AS age_group,
	gender_concept_id,
	COUNT(*) AS cohort_count
FROM
(
	SELECT subject_id,
		MIN(cohort_start_date) AS cohort_start_date,
		MIN(cohort_end_date) AS cohort_end_date
	FROM results.cohort
	WHERE cohort_definition_id = 5665
	GROUP BY subject_id
	) cohort
INNER JOIN cdm.person
	ON subject_id = person.person_id
INNER JOIN cdm.observation_period
	ON observation_period.person_id = person.person_id
		AND (observation_period_start_date + 365*INTERVAL'1 day') <= cohort_start_date
		AND observation_period_end_date >= cohort_start_date
GROUP BY EXTRACT(YEAR FROM cohort_start_date),
	FLOOR((EXTRACT(YEAR FROM cohort_start_date) - year_of_birth) / 10),
	gender_concept_id;
ANALYZE numerator 
;
DROP TABLE IF EXISTS denominator;
CREATE TEMP TABLE denominator
AS
SELECT
calendar_year,
	age_group,
	gender_concept_id,
	SUM(CAST((CAST(end_date AS DATE) - CAST(start_date AS DATE)) AS BIGINT)) / 365.25 AS person_years
FROM
(
	SELECT calendar_year,
		age_group,
		gender_concept_id,
		CASE
			WHEN cohort_start_date IS NOT NULL THEN 
				CASE
					WHEN cohort_start_date < start_date THEN end_date
					ELSE cohort_start_date
				END
			ELSE start_date
		END AS start_date,
		end_date
	FROM (
		SELECT person.person_id,
			calendar_year,
			FLOOR((calendar_year - year_of_birth) / 10) AS age_group,
			gender_concept_id,
			CASE 
				WHEN observation_period_start_date > TO_DATE(TO_CHAR(calendar_year,'0000')||'-'||TO_CHAR(1,'00')||'-'||TO_CHAR(1,'00'), 'YYYY-MM-DD') THEN observation_period_start_date
				ELSE TO_DATE(TO_CHAR(calendar_year,'0000')||'-'||TO_CHAR(1,'00')||'-'||TO_CHAR(1,'00'), 'YYYY-MM-DD')
			END AS start_date,
			CASE 
				WHEN observation_period_end_date < TO_DATE(TO_CHAR(calendar_year + 1,'0000')||'-'||TO_CHAR(1,'00')||'-'||TO_CHAR(1,'00'), 'YYYY-MM-DD') THEN observation_period_end_date
				ELSE TO_DATE(TO_CHAR(calendar_year + 1,'0000')||'-'||TO_CHAR(1,'00')||'-'||TO_CHAR(1,'00'), 'YYYY-MM-DD')
			END AS end_date
		FROM (
			SELECT person_id,
				(observation_period_start_date + 365*INTERVAL'1 day') AS observation_period_start_date,
				observation_period_end_date
			FROM cdm.observation_period
			WHERE (observation_period_start_date + 365*INTERVAL'1 day') < observation_period_end_date
		) trunc_op
		INNER JOIN 	calendar_years
			ON EXTRACT(YEAR FROM observation_period_start_date) <= calendar_year
				AND EXTRACT(YEAR FROM observation_period_end_date) >= calendar_year
		INNER JOIN cdm.person
			ON trunc_op.person_id = person.person_id
		) time_spans_1
	LEFT JOIN (
		SELECT subject_id,
			MIN(cohort_start_date) AS cohort_start_date
		FROM results.cohort
		WHERE cohort_definition_id = 5665
		GROUP BY subject_id
		) cohort
	ON subject_id = person_id
		AND cohort_start_date < end_date
	) time_spans_2
GROUP BY calendar_year,
	age_group,
	gender_concept_id;
ANALYZE denominator
;
DROP TABLE IF EXISTS rates_summary;
CREATE TEMP TABLE rates_summary
AS
SELECT
denominator.calendar_year,
	denominator.age_group,
	concept_name AS gender,
	CASE 
		WHEN numerator.cohort_count IS NOT NULL THEN CAST(numerator.cohort_count as NUMERIC)
		ELSE CAST(0 AS NUMERIC)
	END AS cohort_count,
	CAST (person_years as NUMERIC) as person_years
FROM
denominator denominator
INNER JOIN cdm.concept
	ON denominator.gender_concept_id = concept_id
LEFT JOIN numerator numerator
	ON denominator.calendar_year = numerator.calendar_year
		AND denominator.age_group = numerator.age_group
		AND denominator.gender_concept_id = numerator.gender_concept_id;
ANALYZE rates_summary
;
TRUNCATE TABLE calendar_years;
DROP TABLE calendar_years;
TRUNCATE TABLE numerator;
DROP TABLE numerator;
TRUNCATE TABLE denominator;
DROP TABLE denominator;


-- ---- sql_server/ComputeTimeSeries1.sql ----
-- cohort time series T1: subjects in the cohort who have atleast one cohort day in calendar period
--- (i.e. cohort start or cohort end is between (inclusive) calendar period, or 
--- (cohort start is on/before calendar start AND cohort end is on/after calendar end))
SELECT cohort_definition_id cohort_id,
	time_id,
	'NULL' gender,
	CAST(NULL AS INT) age_group, 
	COUNT(DISTINCT CONCAT(cast(subject_id AS VARCHAR(30)), '_', cast(cohort_start_date AS VARCHAR(30)))) records,
	-- records in calendar period
	COUNT(DISTINCT subject_id) subjects,
	-- unique subjects in calendar period
	SUM(
	    CAST(
	        (CAST(CASE 
				WHEN cohort_end_date >= period_end
					THEN period_end
				ELSE cohort_end_date
				END AS DATE) - CAST(CASE
				WHEN cohort_start_date >= period_begin
					THEN cohort_start_date
				ELSE period_begin
				END AS DATE))
		    AS BIGINT
		)
	) + 1 person_days,
	-- person days within period
	SUM(CASE WHEN first_occurrence = 'Y' -- incident
	    THEN CAST(
	        (CAST(CASE 
                				WHEN cohort_end_date >= period_end
                					THEN period_end
                				ELSE cohort_end_date
                				END
                		 AS DATE) - CAST(CASE
                				WHEN cohort_start_date >= period_begin
					                THEN cohort_start_date
                				ELSE period_begin
                				END AS DATE)) AS BIGINT) + 1
      ELSE 0 
      END) person_days_in,
	-- person days within period - incident
	COUNT(CASE 
			WHEN cohort_start_date >= period_begin
				AND cohort_start_date <= period_end
				THEN CONCAT(cast(subject_id AS VARCHAR(30)), '_', cast(cohort_start_date AS VARCHAR(30)))
			ELSE NULL
			END) records_start,
	-- records start within period
	COUNT(DISTINCT CASE 
			WHEN cohort_start_date >= period_begin
				AND cohort_start_date <= period_end
				THEN subject_id
			ELSE NULL
			END) subjects_start,
	-- subjects start within period
	COUNT(DISTINCT CASE 
			WHEN first_occurrence = 'Y' -- incident
				AND cohort_start_date >= period_begin
				AND cohort_start_date <= period_end
				THEN subject_id
			ELSE NULL
			END) subjects_start_in,
	-- subjects start within period - incidence
	COUNT(CASE 
			WHEN cohort_end_date >= period_begin
				AND cohort_end_date <= period_end
				THEN CONCAT(cast(subject_id AS VARCHAR(30)), '_', cast(cohort_start_date AS VARCHAR(30)))
			ELSE NULL
			END) records_end,
	-- records end within period
	COUNT(DISTINCT CASE 
			WHEN cohort_end_date >= period_begin
				AND cohort_end_date <= period_end
				THEN subject_id
			ELSE NULL
			END) subjects_end, -- subjects end within period
	COUNT(DISTINCT CASE 
			WHEN first_occurrence = 'Y' -- incident
				AND cohort_end_date >= period_begin
				AND cohort_end_date <= period_end
				THEN subject_id
			ELSE NULL
			END) subjects_end_in -- subjects end within period
FROM cohort_ts
INNER JOIN calendar_periods cp ON cp.period_end >= cohort_start_date
	AND cp.period_begin <= cohort_end_date
GROUP BY time_id,
	cohort_definition_id
	;


-- ---- sql_server/ComputeTimeSeries2.sql ----
-- cohort time series T2: subjects in the cohort who have atleast one observation day in calendar period
--- (i.e. observation start or observation end is between (inclusive) calendar period, or 
--- (observation start is on/before calendar start AND observation end is on/after calendar end))
-- subjects in the cohort whose observation period overlaps calendar period
SELECT cohort_definition_id as cohort_id,
	time_id,
	'NULL' gender,
	CAST(NULL AS INT) age_group, 
	COUNT(DISTINCT CONCAT(cast(subject_id AS VARCHAR(30)), '_', cast(observation_period_start_date AS VARCHAR(30)))) records, -- records in calendar month
	COUNT(DISTINCT subject_id) subjects, -- unique subjects
	SUM(
	    CAST(
	    (CAST(CASE 
				WHEN observation_period_end_date >= period_end
					THEN period_end
				ELSE observation_period_end_date
				END
			     AS DATE) - CAST(CASE
				WHEN observation_period_start_date >= period_begin
					THEN observation_period_start_date
				ELSE period_begin
				END AS DATE))
		 AS BIGINT)
	) + 1 person_days, -- person days within period
	0 person_days_in, -- person days within period - incident
	COUNT(CASE 
			WHEN observation_period_start_date >= period_begin
				AND observation_period_start_date <= period_end
				THEN CONCAT(cast(subject_id AS VARCHAR(30)), '_', cast(observation_period_start_date AS VARCHAR(30)))
			ELSE NULL
			END) records_start,
	COUNT(DISTINCT CASE 
			WHEN observation_period_start_date >= period_begin
				AND observation_period_start_date <= period_end
				THEN subject_id
			ELSE NULL
			END) subjects_start,
	0 subjects_start_in,
	COUNT(CASE 
			WHEN observation_period_end_date >= period_begin
				AND observation_period_end_date <= period_end
				THEN CONCAT(cast(subject_id AS VARCHAR(30)), '_', cast(observation_period_start_date AS VARCHAR(30)))
			ELSE NULL
			END) records_end, -- records end within period
	COUNT(DISTINCT CASE 
			WHEN observation_period_end_date >= period_begin
				AND observation_period_end_date <= period_end
				THEN subject_id
			ELSE NULL
			END) subjects_end, -- persons end within period
	0 subjects_end_in
FROM cdm.observation_period o
INNER JOIN (
	-- limiting to the cohort
	SELECT DISTINCT cohort_definition_id,
		subject_id
	FROM cohort_ts
	) c ON o.person_id = c.subject_id
INNER JOIN calendar_periods cp ON cp.period_end >= observation_period_start_date
	AND cp.period_begin <= observation_period_end_date
WHERE cohort_definition_id >=0
GROUP BY time_id,
	cohort_definition_id
	;


-- ---- sql_server/ComputeTimeSeries3.sql ----
-- database time series T3: persons in the data source who have atleast one observation day in calendar period
--- (i.e. observation start or observation end is between (inclusive) calendar period, or 
--- (observation start is on/before calendar start AND observation end is on/after calendar end))
SELECT -44819062 cohort_id,
	time_id,
	'NULL' gender,
	CAST(NULL AS INT) age_group, 
	COUNT(DISTINCT CONCAT(cast(o.person_id AS VARCHAR(30)), '_', cast(observation_period_start_date AS VARCHAR(30)))) records, -- records in calendar month
	COUNT(DISTINCT o.person_id) subjects, -- unique subjects
	SUM(
	    CAST(
	        (CAST(CASE 
				WHEN observation_period_end_date >= period_end
					THEN period_end
				ELSE observation_period_end_date
				END AS DATE) - CAST(CASE
				WHEN observation_period_start_date >= period_begin
					THEN observation_period_start_date
				ELSE period_begin
				END AS DATE))
		    AS BIGINT
		)
	) + 1 person_days,
	0 person_days_in,
	COUNT(CASE 
			WHEN observation_period_start_date >= period_begin
				AND observation_period_start_date <= period_end
				THEN CONCAT(cast(o.person_id AS VARCHAR(30)), '_', cast(observation_period_start_date AS VARCHAR(30)))
			ELSE NULL
			END) records_start,
	COUNT(DISTINCT CASE 
			WHEN observation_period_start_date >= period_begin
				AND observation_period_start_date <= period_end
				THEN o.person_id
			ELSE NULL
			END) subjects_start,
	0 subjects_start_in,
	COUNT(CASE 
			WHEN observation_period_end_date >= period_begin
				AND observation_period_end_date <= period_end
				THEN CONCAT(cast(o.person_id AS VARCHAR(30)), '_', cast(observation_period_start_date AS VARCHAR(30)))
			ELSE NULL
			END) records_end, -- records end within period
	COUNT(DISTINCT CASE 
			WHEN observation_period_end_date >= period_begin
				AND observation_period_end_date <= period_end
				THEN o.person_id
			ELSE NULL
			END) subjects_end, -- subjects end within period
	0 subjects_end_in
FROM cdm.observation_period o
INNER JOIN calendar_periods cp ON cp.period_end >= observation_period_start_date
	AND cp.period_begin <= observation_period_end_date
GROUP BY time_id
	;


-- ---- sql_server/ComputeTimeSeries4.sql ----
-- cohort time series T4: subjects in the cohorts whose cohort period are embedded within calendar period
--- (cohort start is between (inclusive) calendar period, AND 
--- (cohort end is between (inclusive) calendar period)
SELECT cohort_definition_id cohort_id,
	time_id,
	COUNT(DISTINCT CONCAT(cast(subject_id AS VARCHAR(30)), '_', cast(cohort_start_date AS VARCHAR(30)))) records, -- records in calendar month
	COUNT(DISTINCT subject_id) subjects, -- unique subjects
	SUM(CAST((CAST(CASE 
				WHEN cohort_end_date >= period_end
					THEN period_end
				ELSE cohort_end_date
				END AS DATE) - CAST(CASE
				WHEN cohort_start_date >= period_begin
					THEN cohort_start_date
				ELSE period_begin
				END AS DATE)) AS BIGINT) + 1) person_days,
	SUM(CASE WHEN first_occurrence = 'Y' -- incident
	    THEN CAST((CAST(CASE 
                				WHEN cohort_end_date >= period_end
                					THEN period_end
                				ELSE cohort_end_date
                				END
                		 AS DATE) - CAST(CASE
                				WHEN cohort_start_date >= period_begin
					                THEN cohort_start_date
                				ELSE period_begin
                				END AS DATE)) AS BIGINT) + 1
      ELSE 0 
      END) person_days_in,
	COUNT(CASE 
			WHEN cohort_start_date >= period_begin
				AND cohort_start_date <= period_end
				THEN CONCAT(cast(subject_id AS VARCHAR(30)), '_', cast(cohort_start_date AS VARCHAR(30)))
			ELSE NULL
			END) records_start,
	COUNT(DISTINCT CASE 
			WHEN cohort_start_date >= period_begin
				AND cohort_start_date <= period_end
				THEN subject_id
			ELSE NULL
			END) subjects_start,
	COUNT(DISTINCT CASE 
			WHEN first_occurrence = 'Y' -- incident
				AND cohort_start_date >= period_begin
				AND cohort_start_date <= period_end
				THEN subject_id
			ELSE NULL
			END) subjects_start_in,
	-- subjects start within period - incidence
	COUNT(CASE 
			WHEN cohort_end_date >= period_begin
				AND cohort_end_date <= period_end
				THEN CONCAT(cast(subject_id AS VARCHAR(30)), '_', cast(cohort_start_date AS VARCHAR(30)))
			ELSE NULL
			END) records_end, -- records end within period
	COUNT(DISTINCT CASE 
			WHEN cohort_end_date >= period_begin
				AND cohort_end_date <= period_end
				THEN subject_id
			ELSE NULL
			END) subjects_end, -- subjects end within period
	COUNT(DISTINCT CASE 
			WHEN first_occurrence = 'Y' -- incident
				AND cohort_end_date >= period_begin
				AND cohort_end_date <= period_end
				THEN subject_id
			ELSE NULL
			END) subjects_end_in -- subjects end within period
FROM cohort_ts
INNER JOIN calendar_periods cp ON (
		cohort_start_date <= period_end -- calendar period start on or before calendar period end, AND
		AND cohort_end_date >= period_begin -- calendar period end on or after calendar period begins
		)
GROUP BY time_id,
	cohort_definition_id;


-- ---- sql_server/ComputeTimeSeries5.sql ----
-- cohort time series T5: subjects in the cohorts whose observation period is embedded within calendar period
--- (cohort start is between (inclusive) calendar period, AND 
--- (cohort end is between (inclusive) calendar period)
SELECT cohort_definition_id cohort_id,
	time_id,
	COUNT(DISTINCT CONCAT(cast(subject_id AS VARCHAR(30)), '_', cast(observation_period_start_date AS VARCHAR(30)))) records, -- records in calendar month
	COUNT(DISTINCT subject_id) subjects, -- unique subjects
	SUM(CAST((CAST(CASE 
				WHEN observation_period_end_date >= period_end
					THEN period_end
				ELSE observation_period_end_date
				END AS DATE) - CAST(CASE
				WHEN observation_period_start_date >= period_begin
					THEN observation_period_start_date
				ELSE period_begin
				END AS DATE)) AS BIGINT) + 1) person_days,
	0 person_days_in, -- person days within period - incident
	COUNT(CASE 
			WHEN observation_period_start_date >= period_begin
				AND observation_period_start_date <= period_end
				THEN subject_id
			ELSE NULL
			END) records_start,
	COUNT(DISTINCT CASE 
			WHEN observation_period_start_date >= period_begin
				AND observation_period_start_date <= period_end
				THEN subject_id
			ELSE NULL
			END) subjects_start,
	0 subjects_start_in,
	COUNT(CASE 
			WHEN observation_period_end_date >= period_begin
				AND observation_period_end_date <= period_end
				THEN subject_id
			ELSE NULL
			END) records_end, -- records end within period
	COUNT(DISTINCT CASE 
			WHEN observation_period_end_date >= period_begin
				AND observation_period_end_date <= period_end
				THEN subject_id
			ELSE NULL
			END) subjects_end, -- subjects end within period
	0 subjects_end_in
FROM cdm.observation_period o
INNER JOIN (
	SELECT DISTINCT cohort_definition_id,
		subject_id
	FROM cohort_ts
	) c ON o.person_id = c.subject_id
INNER JOIN calendar_periods cp ON (
		observation_period_start_date <= period_end -- observation period start on or before calendar period end, AND
		AND observation_period_end_date >= period_begin -- observation period end on or before calendar period end
		)
GROUP BY time_id,
	cohort_definition_id;


-- ---- sql_server/ComputeTimeSeries6.sql ----
-- datasource time series T6: persons in the observation table whose observation period is embedded within calendar period
--- (observation start is between (inclusive) calendar period, AND 
--- (observation end is between (inclusive) calendar period)
SELECT -44819062 cohort_id,
	time_id,
	COUNT(DISTINCT CONCAT(cast(person_id AS VARCHAR(30)), '_', cast(observation_period_start_date AS VARCHAR(30)))) records, -- records in calendar month
	COUNT(DISTINCT person_id) subjects, -- unique subjects
	SUM(CAST((CAST(CASE 
				WHEN observation_period_end_date >= period_end
					THEN period_end
				ELSE observation_period_end_date
				END AS DATE) - CAST(CASE
				WHEN observation_period_start_date >= period_begin
					THEN observation_period_start_date
				ELSE period_begin
				END AS DATE)) AS BIGINT) + 1) person_days,
	0 person_days_in,
	COUNT(CASE 
			WHEN observation_period_start_date >= period_begin
				AND observation_period_start_date <= period_end
				THEN person_id
			ELSE NULL
			END) records_start,
	COUNT(DISTINCT CASE 
			WHEN observation_period_start_date >= period_begin
				AND observation_period_start_date <= period_end
				THEN person_id
			ELSE NULL
			END) subjects_start,
	0 subjects_start_in,
	COUNT(CASE 
			WHEN observation_period_end_date >= period_begin
				AND observation_period_end_date <= period_end
				THEN person_id
			ELSE NULL
			END) records_end, -- records end within period
	COUNT(DISTINCT CASE 
			WHEN observation_period_end_date >= period_begin
				AND observation_period_end_date <= period_end
				THEN person_id
			ELSE NULL
			END) subjects_end, -- subjects end within period
	0 subjects_end_in
FROM cdm.observation_period o
INNER JOIN calendar_periods cp ON (
		observation_period_start_date <= period_end
		AND observation_period_end_date >= period_begin
		)
GROUP BY time_id;


-- ---- sql_server/CreateCohortTable.sql ----
DROP TABLE IF EXISTS results.cohort;
CREATE TABLE results.cohort (
	cohort_definition_id BIGINT,
	subject_id BIGINT,
	cohort_start_date DATE,
	cohort_end_date DATE
	);


-- ---- sql_server/CreateConceptCountTable.sql ----
DROP TABLE IF EXISTS @work_database_schema.@concept_counts_table;
CREATE TABLE @work_database_schema.@concept_counts_table
 AS
SELECT
concept_id,
	concept_count,
	concept_subjects
FROM
(
	SELECT condition_concept_id AS concept_id,
		COUNT(*) AS concept_count,
		COUNT(DISTINCT person_id) AS concept_subjects
	FROM cdm.condition_occurrence
	GROUP BY condition_concept_id
	UNION ALL
	SELECT condition_source_concept_id AS concept_id,
		COUNT(*) AS concept_count,
		COUNT(DISTINCT person_id) AS concept_subjects
	FROM cdm.condition_occurrence
	GROUP BY condition_source_concept_id
	UNION ALL
	SELECT drug_concept_id AS concept_id,
		COUNT(*) AS concept_count,
		COUNT(DISTINCT person_id) AS concept_subjects
	FROM cdm.drug_exposure
	GROUP BY drug_concept_id
	UNION ALL
	SELECT drug_source_concept_id AS concept_id,
		COUNT(*) AS concept_count,
		COUNT(DISTINCT person_id) AS concept_subjects
	FROM cdm.drug_exposure
	GROUP BY drug_source_concept_id
	UNION ALL
	SELECT procedure_concept_id AS concept_id,
		COUNT(*) AS concept_count,
		COUNT(DISTINCT person_id) AS concept_subjects
	FROM cdm.procedure_occurrence
	GROUP BY procedure_concept_id
	UNION ALL
	SELECT procedure_source_concept_id AS concept_id,
		COUNT(*) AS concept_count,
		COUNT(DISTINCT person_id) AS concept_subjects
	FROM cdm.procedure_occurrence
	GROUP BY procedure_source_concept_id
	UNION ALL
	SELECT measurement_concept_id AS concept_id,
		COUNT(*) AS concept_count,
		COUNT(DISTINCT person_id) AS concept_subjects
	FROM cdm.measurement
	GROUP BY measurement_concept_id
	UNION ALL
	SELECT measurement_source_concept_id AS concept_id,
		COUNT(*) AS concept_count,
		COUNT(DISTINCT person_id) AS concept_subjects
	FROM cdm.measurement
	GROUP BY measurement_source_concept_id
	UNION ALL
	SELECT observation_concept_id AS concept_id,
		COUNT(*) AS concept_count,
		COUNT(DISTINCT person_id) AS concept_subjects
	FROM cdm.observation
	GROUP BY observation_concept_id
	UNION ALL
	SELECT observation_source_concept_id AS concept_id,
		COUNT(*) AS concept_count,
		COUNT(DISTINCT person_id) AS concept_subjects
	FROM cdm.observation
	GROUP BY observation_source_concept_id
	) tmp;


-- ---- sql_server/CreateConceptIdTable.sql ----
DROP TABLE IF EXISTS @table_name;
CREATE TABLE @table_name (concept_id BIGINT);


-- ---- sql_server/CreateInclusionStatsTables.sql ----
DROP TABLE IF EXISTS results.cohort_inclusion;
DROP TABLE IF EXISTS results.cohort_inclusion_result;
DROP TABLE IF EXISTS results.cohort_inclusion_stats;
DROP TABLE IF EXISTS results.cohort_summary_stats;
CREATE TABLE results.cohort_inclusion (
	cohort_definition_id BIGINT NOT NULL,
	rule_sequence INT NOT NULL,
	name VARCHAR(255) NULL,
	description VARCHAR(1000) NULL
	);
CREATE TABLE results.cohort_inclusion_result (
	cohort_definition_id BIGINT NOT NULL,
	inclusion_rule_mask BIGINT NOT NULL,
	person_count BIGINT NOT NULL,
	mode_id INT
	);
CREATE TABLE results.cohort_inclusion_stats (
	cohort_definition_id BIGINT NOT NULL,
	rule_sequence INT NOT NULL,
	person_count BIGINT NOT NULL,
	gain_count BIGINT NOT NULL,
	person_total BIGINT NOT NULL,
	mode_id INT
	);
CREATE TABLE results.cohort_summary_stats (
	cohort_definition_id BIGINT NOT NULL,
	base_count BIGINT NOT NULL,
	final_count BIGINT NOT NULL,
	mode_id INT
	);


-- ---- sql_server/CreateResultsDataModel.sql ----
-- Drop old tables if exist
DROP TABLE IF EXISTS @results_schema.FALSE;
DROP TABLE IF EXISTS @results_schema.cohort_count;
DROP TABLE IF EXISTS @results_schema.cohort_inclusion;
DROP TABLE IF EXISTS @results_schema.cohort_inc_result;
DROP TABLE IF EXISTS @results_schema.cohort_inc_stats;
DROP TABLE IF EXISTS @results_schema.cohort_relationships;
DROP TABLE IF EXISTS @results_schema.concept;
DROP TABLE IF EXISTS @results_schema.concept_ancestor;
DROP TABLE IF EXISTS @results_schema.concept_relationship;
DROP TABLE IF EXISTS @results_schema.concept_sets;
DROP TABLE IF EXISTS @results_schema.cohort_summary_stats;
DROP TABLE IF EXISTS @results_schema.concept_synonym;
DROP TABLE IF EXISTS @results_schema.database;
DROP TABLE IF EXISTS @results_schema.domain;
DROP TABLE IF EXISTS @results_schema.incidence_rate;
DROP TABLE IF EXISTS @results_schema.included_source_concept;
DROP TABLE IF EXISTS @results_schema.inclusion_rule_stats;
DROP TABLE IF EXISTS @results_schema.index_event_breakdown;
DROP TABLE IF EXISTS @results_schema.metadata;
DROP TABLE IF EXISTS @results_schema.orphan_concept;
DROP TABLE IF EXISTS @results_schema.relationship;
DROP TABLE IF EXISTS @results_schema.resolved_concepts;
DROP TABLE IF EXISTS @results_schema.temporal_analysis_ref;
DROP TABLE IF EXISTS @results_schema.temporal_covariate_ref;
DROP TABLE IF EXISTS @results_schema.temporal_covariate_value;
DROP TABLE IF EXISTS @results_schema.temporal_covariate_value_dist;
DROP TABLE IF EXISTS @results_schema.temporal_time_ref;
DROP TABLE IF EXISTS @results_schema.time_series;
DROP TABLE IF EXISTS @results_schema.visit_context;
DROP TABLE IF EXISTS @results_schema.vocabulary;
-- Create tables
--Table cohort
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.FALSE (
			cohort_id BIGINT NOT NULL,
			cohort_name VARCHAR(255) NOT NULL,
			metadata VARCHAR,
			sql VARCHAR NOT NULL,
			json VARCHAR NOT NULL,
			PRIMARY KEY(cohort_id)
);
--Table cohort_count
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.cohort_count (
			cohort_id BIGINT NOT NULL,
			cohort_entries BIGINT NOT NULL,
			cohort_subjects BIGINT NOT NULL,
			database_id VARCHAR NOT NULL,
			PRIMARY KEY(cohort_id, database_id)
);
--Table cohort_inclusion
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.cohort_inclusion (
			cohort_id BIGINT NOT NULL,
			database_id VARCHAR NOT NULL,
			rule_sequence INT NOT NULL,
      name VARCHAR NOT NULL,
      description VARCHAR,
			PRIMARY KEY(cohort_id, database_id, rule_sequence)
);
--Table cohort_inc_result
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.cohort_inc_result (
			cohort_id BIGINT NOT NULL,
			database_id VARCHAR NOT NULL,
			mode_id BIGINT NOT NULL,
      inclusion_rule_mask BIGINT NOT NULL,
      person_count BIGINT NOT NULL,
			PRIMARY KEY(cohort_id, database_id, mode_id, inclusion_rule_mask)
);
--Table cohort_inc_stats
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.cohort_inc_stats (
			cohort_id BIGINT NOT NULL,
			database_id VARCHAR NOT NULL,
			rule_sequence INT NOT NULL,
			mode_id BIGINT NOT NULL,
      person_count BIGINT NOT NULL,
      gain_count BIGINT NOT NULL,
      person_total BIGINT NOT NULL,
			PRIMARY KEY(cohort_id, database_id, rule_sequence, mode_id)
);
--Table cohort_summary_stats
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.cohort_summary_stats (
			database_id VARCHAR NOT NULL,
			cohort_id BIGINT NOT NULL,
			mode_id BIGINT NOT NULL,
      base_count BIGINT NOT NULL,
      final_count BIGINT NOT NULL,
			PRIMARY KEY(cohort_id, database_id, mode_id)
);
--Table cohort_overlap
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.cohort_overlap (
			either_subjects BIGINT NOT NULL,
			both_subjects BIGINT NOT NULL,
			t_only_subjects BIGINT NOT NULL,
			c_only_subjects BIGINT NOT NULL,
			t_before_c_subjects BIGINT NOT NULL,
			c_before_t_subjects BIGINT NOT NULL,
			same_day_subjects BIGINT NOT NULL,
			t_in_c_subjects BIGINT NOT NULL,
			c_in_t_subjects BIGINT NOT NULL,
			target_cohort_id BIGINT NOT NULL,
			comparator_cohort_id BIGINT NOT NULL,
			database_id VARCHAR NOT NULL,
			PRIMARY KEY(target_cohort_id, comparator_cohort_id, database_id)
);
--Table cohort_relationships
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.cohort_relationships (
			database_id VARCHAR NOT NULL,
			cohort_id BIGINT NOT NULL,
			comparator_cohort_id BIGINT NOT NULL,
			start_day BIGINT NOT NULL,
			end_day BIGINT NOT NULL,
			subjects BIGINT NOT NULL,
			sub_cs_before_ts BIGINT NOT NULL,
			rec_cs_before_ts BIGINT NOT NULL,
			sub_cs_on_ts BIGINT NOT NULL,
			rec_cs_on_ts BIGINT NOT NULL,
			sub_cs_after_ts BIGINT NOT NULL,
			rec_cs_after_ts BIGINT NOT NULL,
			sub_cs_before_te BIGINT NOT NULL,
			rec_cs_before_te BIGINT NOT NULL,
			sub_cs_on_te BIGINT NOT NULL,
			rec_cs_on_te BIGINT NOT NULL,
			sub_cs_after_te BIGINT NOT NULL,
			rec_cs_after_te BIGINT NOT NULL,
			sub_cs_window_t BIGINT NOT NULL,
			rec_cs_window_t BIGINT NOT NULL,
			sub_ce_window_t BIGINT NOT NULL,
			rec_ce_window_t BIGINT NOT NULL,
			sub_cs_window_ts BIGINT NOT NULL,
			rec_cs_window_ts BIGINT NOT NULL,
			sub_cs_window_te BIGINT NOT NULL,
			rec_cs_window_te BIGINT NOT NULL,
			sub_ce_window_ts BIGINT NOT NULL,
			rec_ce_window_ts BIGINT NOT NULL,
			sub_ce_window_te BIGINT NOT NULL,
			rec_ce_window_te BIGINT NOT NULL,
			sub_c_within_t BIGINT NOT NULL,
			rec_c_within_t BIGINT NOT NULL,
			c_days_before_ts BIGINT NOT NULL,
			c_days_before_te BIGINT NOT NULL,
			c_days_within_t_days BIGINT NOT NULL,
			c_days_after_ts BIGINT NOT NULL,
			c_days_after_te BIGINT NOT NULL,
			t_days BIGINT NOT NULL,
			c_days BIGINT NOT NULL,
			PRIMARY KEY(database_id, cohort_id, comparator_cohort_id, start_day, end_day)
);
--Table concept
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.concept (
			concept_id BIGINT NOT NULL,
			concept_name VARCHAR(255) NOT NULL,
			domain_id VARCHAR(20) NOT NULL,
			vocabulary_id VARCHAR NOT NULL,
			concept_class_id VARCHAR(20) NOT NULL,
			standard_concept VARCHAR(1),
			concept_code VARCHAR NOT NULL,
			valid_start_date DATE NOT NULL,
			valid_end_date DATE NOT NULL,
			invalid_reason VARCHAR,
			PRIMARY KEY(concept_id)
);
--Table concept_ancestor
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.concept_ancestor (
			ancestor_concept_id BIGINT NOT NULL,
			descendant_concept_id BIGINT NOT NULL,
			min_levels_of_separation INT NOT NULL,
			max_levels_of_separation INT NOT NULL,
			PRIMARY KEY(ancestor_concept_id, descendant_concept_id)
);
--Table concept_relationship
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.concept_relationship (
			concept_id_1 BIGINT NOT NULL,
			concept_id_2 BIGINT NOT NULL,
			relationship_id VARCHAR(20) NOT NULL,
			valid_start_date DATE NOT NULL,
			valid_end_date DATE NOT NULL,
			invalid_reason VARCHAR(1),
			PRIMARY KEY(concept_id_1, concept_id_2, relationship_id)
);
--Table concept_sets
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.concept_sets (
			cohort_id BIGINT NOT NULL,
			concept_set_id INT NOT NULL,
			concept_set_sql VARCHAR NOT NULL,
			concept_set_name VARCHAR(255) NOT NULL,
			concept_set_expression VARCHAR NOT NULL,
			PRIMARY KEY(cohort_id, concept_set_id)
);
--Table concept_synonym
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.concept_synonym (
			concept_id BIGINT NOT NULL,
			concept_synonym_name VARCHAR NOT NULL,
			language_concept_id BIGINT NOT NULL,
			PRIMARY KEY(concept_id, concept_synonym_name, language_concept_id)
);
--Table database
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.database (
			database_id VARCHAR NOT NULL,
			database_name VARCHAR,
			description VARCHAR,
			is_meta_analysis VARCHAR(1) NOT NULL,
			vocabulary_version VARCHAR,
			vocabulary_version_cdm VARCHAR,
			PRIMARY KEY(database_id)
);
--Table domain
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.domain (
			domain_id VARCHAR(20) NOT NULL,
			domain_name VARCHAR(255) NOT NULL,
			domain_concept_id BIGINT NOT NULL,
			PRIMARY KEY(domain_id)
);
--Table incidence_rate
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.incidence_rate (
			cohort_count BIGINT NOT NULL,
			person_years BIGINT,
			gender VARCHAR,
			age_group VARCHAR,
			calendar_year VARCHAR(4),
			incidence_rate NUMERIC NOT NULL,
			cohort_id BIGINT NOT NULL,
			database_id VARCHAR NOT NULL
);
--Table included_source_concept
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.included_source_concept (
			database_id VARCHAR NOT NULL,
			cohort_id BIGINT NOT NULL,
			concept_set_id INT NOT NULL,
			concept_id BIGINT NOT NULL,
			source_concept_id BIGINT NOT NULL,
			concept_subjects BIGINT NOT NULL,
			concept_count BIGINT NOT NULL,
			PRIMARY KEY(database_id, cohort_id, concept_set_id, concept_id, source_concept_id)
);
--Table inclusion_rule_stats
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.inclusion_rule_stats (
			rule_sequence_id INT NOT NULL,
			rule_name VARCHAR NOT NULL,
			meet_subjects BIGINT NOT NULL,
			gain_subjects BIGINT NOT NULL,
			total_subjects BIGINT NOT NULL,
			remain_subjects BIGINT NOT NULL,
			cohort_id BIGINT NOT NULL,
			database_id VARCHAR NOT NULL,
			PRIMARY KEY(rule_sequence_id, cohort_id, database_id)
);
--Table index_event_breakdown
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.index_event_breakdown (
			concept_id BIGINT NOT NULL,
			concept_count BIGINT NOT NULL,
			subject_count BIGINT NOT NULL,
			cohort_id BIGINT NOT NULL,
			database_id VARCHAR NOT NULL,
			domain_field VARCHAR NOT NULL,
			domain_table VARCHAR NOT NULL,
			PRIMARY KEY(concept_id, cohort_id, database_id, domain_field, domain_table)
);
--Table metadata
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.metadata (
			database_id VARCHAR NOT NULL,
			start_time VARCHAR DEFAULT '0:0:0',
			variable_field VARCHAR NOT NULL,
			value_field VARCHAR,
			PRIMARY KEY(database_id, start_time, variable_field)
);
--Table orphan_concept
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.orphan_concept (
			cohort_id BIGINT NOT NULL,
			concept_set_id INT NOT NULL,
			database_id VARCHAR NOT NULL,
			concept_id BIGINT NOT NULL,
			concept_count BIGINT NOT NULL,
			concept_subjects BIGINT NOT NULL,
			PRIMARY KEY(cohort_id, concept_set_id, database_id, concept_id)
);
--Table relationship
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.relationship (
			relationship_id VARCHAR(20) NOT NULL,
			relationship_name VARCHAR(255) NOT NULL,
			is_hierarchical VARCHAR(1) NOT NULL,
			defines_ancestry VARCHAR(1) NOT NULL,
			reverse_relationship_id VARCHAR(20) NOT NULL,
			relationship_concept_id BIGINT NOT NULL,
			PRIMARY KEY(relationship_id, reverse_relationship_id, relationship_concept_id)
);
--Table resolved_concepts
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.resolved_concepts (
			cohort_id BIGINT NOT NULL,
			concept_set_id INT NOT NULL,
			concept_id BIGINT NOT NULL,
			database_id VARCHAR NOT NULL,
			PRIMARY KEY(cohort_id, concept_set_id, concept_id, database_id)
);
--Table temporal_analysis_ref
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.temporal_analysis_ref (
			analysis_id INT NOT NULL,
			analysis_name VARCHAR NOT NULL,
			domain_id VARCHAR(20) NOT NULL,
			is_binary VARCHAR(1) NOT NULL,
			missing_means_zero VARCHAR(1),
			PRIMARY KEY(analysis_id, domain_id)
);
--Table temporal_covariate_ref
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.temporal_covariate_ref (
			covariate_id BIGINT NOT NULL,
			covariate_name VARCHAR NOT NULL,
			analysis_id INT NOT NULL,
			concept_id BIGINT NOT NULL,
			PRIMARY KEY(covariate_id)
);
--Table temporal_covariate_value
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.temporal_covariate_value (
			cohort_id BIGINT NOT NULL,
			time_id INT NOT NULL,
			covariate_id BIGINT NOT NULL,
			sum_value NUMERIC NOT NULL,
			mean NUMERIC NOT NULL,
			sd NUMERIC,
			database_id VARCHAR NOT NULL,
			PRIMARY KEY(cohort_id, time_id, covariate_id, database_id)
);
--Table temporal_covariate_value_dist
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.temporal_covariate_value_dist (
			cohort_id BIGINT NOT NULL,
			time_id INT NOT NULL,
			covariate_id BIGINT NOT NULL,
			count_value NUMERIC NOT NULL,
			min_value NUMERIC NOT NULL,
			max_value NUMERIC NOT NULL,
			mean NUMERIC NOT NULL,
			sd NUMERIC NOT NULL,
			median_value NUMERIC NOT NULL,
			p_10_value NUMERIC NOT NULL,
			p_25_value NUMERIC NOT NULL,
			p_75_value NUMERIC NOT NULL,
			p_90_value NUMERIC NOT NULL,
			database_id VARCHAR NOT NULL,
			PRIMARY KEY(cohort_id, time_id, covariate_id, database_id)
);
--Table temporal_time_ref
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.temporal_time_ref (
			time_id INT NOT NULL,
			start_day BIGINT NOT NULL,
			end_day BIGINT NOT NULL,
			PRIMARY KEY(time_id)
);
--Table time_series
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.time_series (
			cohort_id BIGINT NOT NULL,
			database_id VARCHAR NOT NULL,
			period_begin DATE NOT NULL,
			period_end DATE NOT NULL,
			calendar_interval VARCHAR NOT NULL,
			gender VARCHAR,
			age_group VARCHAR,
			series_type VARCHAR NOT NULL,
			records BIGINT NOT NULL,
			subjects BIGINT NOT NULL,
			person_days BIGINT NOT NULL,
			person_days_in BIGINT NOT NULL,
			records_start BIGINT,
			subjects_start BIGINT,
			subjects_start_in BIGINT,
			records_end BIGINT,
			subjects_end BIGINT,
			subjects_end_in BIGINT
);
--Table visit_context
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.visit_context (
			cohort_id BIGINT NOT NULL,
			visit_concept_id BIGINT NOT NULL,
			visit_context VARCHAR NOT NULL,
			subjects BIGINT NOT NULL,
			database_id VARCHAR NOT NULL,
			PRIMARY KEY(cohort_id, visit_concept_id, visit_context, database_id)
);
--Table vocabulary
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @results_schema.vocabulary (
			vocabulary_id VARCHAR NOT NULL,
			vocabulary_name VARCHAR(255) NOT NULL,
			vocabulary_reference VARCHAR,
			vocabulary_version VARCHAR,
			vocabulary_concept_id BIGINT NOT NULL
);


-- ---- sql_server/DropOrphanConceptTempTables.sql ----
DROP TABLE IF EXISTS starting_concepts;
DROP TABLE IF EXISTS concept_synonyms;
DROP TABLE IF EXISTS search_strings;
DROP TABLE IF EXISTS search_str_top1000;
DROP TABLE IF EXISTS search_string_subset;


-- ---- sql_server/GetCalendarYearRange.sql ----
SELECT EXTRACT(YEAR FROM MIN(observation_period_start_date)) AS start_year,
	EXTRACT(YEAR FROM MAX(observation_period_end_date)) AS end_year
FROM cdm.observation_period;


-- ---- sql_server/ObservedPerCalendarMonth.sql ----
SELECT starts.event_year,
	starts.event_month,
	start_count,
	end_count
FROM (
	SELECT EXTRACT(YEAR FROM observation_period_start_date) AS event_year,
		EXTRACT(MONTH FROM observation_period_start_date) AS event_month,
		COUNT(*) AS start_count
	FROM cdm.observation_period
	GROUP BY EXTRACT(YEAR FROM observation_period_start_date),
		EXTRACT(MONTH FROM observation_period_start_date)
	) starts
FULL JOIN (
	SELECT EXTRACT(YEAR FROM observation_period_end_date) AS event_year,
		EXTRACT(MONTH FROM observation_period_end_date) AS event_month,
		COUNT(*) AS end_count
	FROM cdm.observation_period
	GROUP BY EXTRACT(YEAR FROM observation_period_end_date),
		EXTRACT(MONTH FROM observation_period_end_date)
	) ends
	ON starts.event_year = ends.event_year
		AND starts.event_month = ends.event_month


-- ---- sql_server/OrphanCodes.sql ----
DROP TABLE IF EXISTS starting_concepts;
DROP TABLE IF EXISTS concept_synonyms;
DROP TABLE IF EXISTS search_strings;
DROP TABLE IF EXISTS search_str_top1000;
DROP TABLE IF EXISTS search_string_subset;
DROP TABLE IF EXISTS @orphan_concept_table;
-- Find directly included concept and source concepts that map to those
CREATE TEMP TABLE starting_concepts
AS
SELECT
concept_id,
	concept_name
FROM
(
	SELECT c1.concept_id,
		c1.concept_name
	FROM cdm.concept c1
	WHERE c1.concept_id IN (@concept_ids)
	UNION
	SELECT c1.concept_id,
		c1.concept_name
	FROM cdm.concept_ancestor ca1
	INNER JOIN cdm.concept_relationship cr1
		ON ca1.descendant_concept_id = cr1.concept_id_2
			AND cr1.relationship_id = 'Maps to'
			AND cr1.invalid_reasON IS NULL
	INNER JOIN cdm.concept c1
		ON cr1.concept_id_1 = c1.concept_id
	WHERE ca1.ancestor_concept_id IN (@concept_ids)
	) tmp;
ANALYZE starting_concepts
;
-- Find synonyms
CREATE TEMP TABLE concept_synonyms
AS
SELECT
cs1.concept_id,
	cs1.concept_synonym_name AS concept_name
FROM
starting_concepts sc1
INNER JOIN cdm.concept_synonym cs1
	ON sc1.concept_id = cs1.concept_id
WHERE concept_synonym_name IS NOT NULL;
ANALYZE concept_synonyms
;
-- Create list of search strings from concept names and synonyms, discarding those short than 5 and longer than 50 characters
CREATE TEMP TABLE search_strings
AS
SELECT
concept_name,
	concept_name_length,
	concept_name_terms
FROM
(
	SELECT LOWER(concept_name) AS concept_name,
		CHAR_LENGTH(concept_name) AS concept_name_length,
		CHAR_LENGTH(concept_name) - CHAR_LENGTH(REPLACE(concept_name, ' ', '')) + 1 AS concept_name_terms
	FROM starting_concepts
	WHERE CHAR_LENGTH(concept_name) > 5
		AND CHAR_LENGTH(concept_name) < 50
	UNION
	SELECT LOWER(concept_name) AS concept_name,
		CHAR_LENGTH(concept_name) AS concept_name_length,
		CHAR_LENGTH(concept_name) - CHAR_LENGTH(REPLACE(concept_name, ' ', '')) + 1 AS concept_name_terms
	FROM concept_synonyms
	WHERE CHAR_LENGTH(concept_name) > 5
		AND CHAR_LENGTH(concept_name) < 50
	) tmp;
ANALYZE search_strings
;
-- Order search terms by length (words and characters), take top 1000
CREATE TEMP TABLE search_str_top1000
AS
SELECT
concept_name,
	concept_name_length,
	concept_name_terms
FROM
(
	SELECT concept_name,
		concept_name_length,
		concept_name_terms,
		row_number() OVER (
			ORDER BY concept_name_terms ASC,
				concept_name_length ASC
			) AS rn1
	FROM search_strings
	) t1
WHERE rn1 < 1000;
ANALYZE search_str_top1000
;
-- If search string is substring of another search string, discard longer string
CREATE TEMP TABLE search_string_subset
AS
SELECT
ss1.*
FROM
search_str_top1000 ss1
WHERE ss1.concept_name NOT IN (
    SELECT ss1.concept_name
    FROM search_str_top1000 ss1
        INNER JOIN search_str_top1000 ss2
            ON ss2.concept_name_length < ss1.concept_name_length
                   AND ss1.concept_name LIKE CONCAT ('%', ss2.concept_name, '%')
    );
ANALYZE search_string_subset
;
-- Create recommended list: concepts containing search string but not mapping to start set
CREATE TABLE @orphan_concept_table
 AS
SELECT
DISTINCT @codeset_id as codeset_id,
  c1.concept_id,
	c1.concept_count,
	c1.concept_subjects
FROM
(
	SELECT c1.concept_id,
		c1.concept_name,
		a1.concept_count,
		a1.concept_subjects
	FROM cdm.concept c1
	LEFT JOIN starting_concepts sc1
		ON c1.concept_id = sc1.concept_id
	INNER JOIN @concept_counts_table a1
		ON c1.concept_id = a1.concept_id
	WHERE sc1.concept_id IS NULL
	) c1
INNER JOIN search_string_subset ss1
	ON LOWER(c1.concept_name) LIKE CONCAT (
			'%',
			ss1.concept_name,
			'%'
			);


-- ---- sql_server/UpdateVersionNumber.sql ----
DELETE FROM @database_schema.@table_prefixpackage_version;
INSERT INTO @database_schema.@table_prefixpackage_version (version_number) VALUES ('3.4.1');


-- ---- sql_server/VisitContext.sql ----
DROP TABLE IF EXISTS @visit_context_table;
CREATE TABLE @visit_context_table
 AS
SELECT
c1.cohort_definition_id AS cohort_id,
	vo1.visit_concept_id,
	CASE 
		WHEN vo1.visit_end_date < c1.cohort_start_date
			THEN 'Before'
		WHEN vo1.visit_start_date < c1.cohort_start_date
			AND vo1.visit_end_date >= c1.cohort_start_date
			THEN 'During visit'
		WHEN vo1.visit_start_date = c1.cohort_start_date
			THEN 'On visit start'
		WHEN vo1.visit_start_date > c1.cohort_start_date
			THEN 'After'
		ELSE 'Other'
		END AS visit_context,
	COUNT(DISTINCT vo1.person_id) AS subjects
FROM
results.cohort c1
INNER JOIN cdm.visit_occurrence vo1
	ON c1.subject_id = vo1.person_id
		AND vo1.visit_end_date >= (c1.cohort_start_date + - 30*INTERVAL'1 day')
		AND vo1.visit_start_date <= (c1.cohort_start_date + 30*INTERVAL'1 day')
WHERE cohort_definition_id IN (FALSE_ids)
GROUP BY c1.cohort_definition_id,
	vo1.visit_concept_id,
	CASE 
		WHEN vo1.visit_end_date < c1.cohort_start_date
			THEN 'Before'
		WHEN vo1.visit_start_date < c1.cohort_start_date
			AND vo1.visit_end_date >= c1.cohort_start_date
			THEN 'During visit'
		WHEN vo1.visit_start_date = c1.cohort_start_date
			THEN 'On visit start'
		WHEN vo1.visit_start_date > c1.cohort_start_date
			THEN 'After'
		ELSE 'Other'
		END;


-- ---- sql_server/inclusionStatsTables.sql ----
DROP TABLE IF EXISTS cohort_inc_result;
DROP TABLE IF EXISTS cohort_inc_stats;
DROP TABLE IF EXISTS cohort_summary_stats;
DROP TABLE IF EXISTS cohort_censor_stats;
CREATE TEMP TABLE cohort_inc_result  (cohort_definition_id BIGINT NOT NULL,
	inclusion_rule_mask BIGINT NOT NULL,
	person_count BIGINT NOT NULL,
	mode_id INT
	);
CREATE TEMP TABLE cohort_inc_stats  (cohort_definition_id BIGINT NOT NULL,
	rule_sequence INT NOT NULL,
	person_count BIGINT NOT NULL,
	gain_count BIGINT NOT NULL,
	person_total BIGINT NOT NULL,
	mode_id INT
	);
CREATE TEMP TABLE cohort_summary_stats  (cohort_definition_id BIGINT NOT NULL,
	base_count BIGINT NOT NULL,
	final_count BIGINT NOT NULL,
	mode_id INT
	);
CREATE TEMP TABLE cohort_censor_stats  (cohort_definition_id int NOT NULL,
  lost_count BIGINT NOT NULL
);


-- ---- sql_server/migrations/Migration_1-v3_1_0_time_id.sql ----
-- Database migrations for version 3.1.0
-- This migration updates the schema:
 -- 1. to store the cohort diagnostics version
 -- 2. converts NULL time_ids in temporal_covariate to 0
 -- 3. Add a migrations table for supporting database migrations
-- Create table indicating version number of ddl
DROP TABLE IF EXISTS @database_schema.package_version;
--HINT DISTRIBUTE ON RANDOM
CREATE TABLE @database_schema.package_version (
    version_number VARCHAR(50) PRIMARY KEY
);
-- Update time_ids in relevant tables
UPDATE @database_schema.temporal_covariate_value SET time_id = 0 WHERE time_id IS NULL;
UPDATE @database_schema.temporal_covariate_value_dist SET time_id = 0 WHERE time_id IS NULL;


-- ---- sql_server/migrations/Migration_2-v3_1_0_ir_person_years.sql ----
-- changes incidence_rate.person_years from bigint to float
ALTER TABLE @database_schema.incidence_rate  ALTER COLUMN person_years TYPE  NUMERIC;


-- ---- sql_server/migrations/Migration_3-v3_2_0_suport_cohort_subsets.sql ----
-- changes incidence_rate.person_years from bigint to float
CREATE TABLE @database_schema.subset_definition (
    subset_definition_id BIGINT,
    json varchar,
    PRIMARY KEY(subset_definition_id)
);
ALTER TABLE @database_schema.FALSE  ADD COLUMN subset_definition_id BIGINT;
ALTER TABLE @database_schema.FALSE  ADD COLUMN subset_parent BIGINT;
ALTER TABLE @database_schema.FALSE  ADD COLUMN is_subset INT;


-- ---- sql_server/migrations/Migration_4-v3_2_1_cohort_name_field.sql ----
-- Set cohort name to larger field value
ALTER TABLE @database_schema.FALSE  ALTER COLUMN cohort_name TYPE  VARCHAR;


-- ---- sql_server/migrations/Migration_5-v3_3_0_remove_overlap_table.sql ----
DROP TABLE IF EXISTS @database_schema.cohort_overlap;
ALTER TABLE @database_schema.cohort_relationships DROP COLUMN rec_cs_before_ts;
ALTER TABLE @database_schema.cohort_relationships DROP COLUMN rec_cs_on_ts;
ALTER TABLE @database_schema.cohort_relationships DROP COLUMN rec_cs_after_ts;
ALTER TABLE @database_schema.cohort_relationships DROP COLUMN rec_cs_before_te;
ALTER TABLE @database_schema.cohort_relationships DROP COLUMN rec_cs_on_te;
ALTER TABLE @database_schema.cohort_relationships DROP COLUMN rec_cs_after_te;
ALTER TABLE @database_schema.cohort_relationships DROP COLUMN rec_cs_window_t;
ALTER TABLE @database_schema.cohort_relationships DROP COLUMN rec_ce_window_t;
ALTER TABLE @database_schema.cohort_relationships DROP COLUMN rec_cs_window_ts;
ALTER TABLE @database_schema.cohort_relationships DROP COLUMN rec_cs_window_te;
ALTER TABLE @database_schema.cohort_relationships DROP COLUMN rec_ce_window_ts;
ALTER TABLE @database_schema.cohort_relationships DROP COLUMN rec_ce_window_te;
ALTER TABLE @database_schema.cohort_relationships DROP COLUMN rec_c_within_t;


-- ---- sql_server/migrations/Migration_6-v3_4_0_remove_cohort_relationships.sql ----
-- Migrate data to FeatureExtraction output
INSERT INTO @database_schema.temporal_covariate_ref
SELECT DISTINCT
       CAST ( CONCAT(CAST(cr.cohort_id AS varchar), '1') AS bigint)  AS covariate_id,
       CONCAT('cohort:', c.cohort_name) AS covariate_name,
       1 as analysis_id,
       0 as concept_id
FROM @database_schema.cohort_relationships cr
INNER JOIN @database_schema.FALSE c ON cr.cohort_id = c.cohort_id
;
INSERT INTO @database_schema.temporal_analysis_ref
    (analysis_id, analysis_name, domain_id, is_binary)
SELECT
    DISTINCT
    1 as analysis_id,
    'CohortTemporal' as analysis_name,
    'cohort' as domain_id,
    'Y' as is_binary
FROM @database_schema.cohort_relationships
-- only do this if cohort_relationships contains data
WHERE (SELECT COUNT(*) FROM @database_schema.cohort_relationships) > 0;
INSERT INTO @database_schema.temporal_covariate_value
    (DATABASE_ID, COVARIATE_ID, COHORT_ID,  SUM_VALUE,  MEAN,  SD, TIME_ID)
SELECT
    DISTINCT
    cr.database_id,
    CAST (CONCAT(CAST(cr.comparator_cohort_id AS varchar), '1') AS bigint) AS covariate_id,
    cr.cohort_id,
    cr.subjects as sum_value, -- total in both cohorts
    abs(CAST(cr.subjects as NUMERIC) / CAST(cc.cohort_subjects as NUMERIC)) as mean,  -- fraction that overlap, can be used in characterization view
    sqrt(abs((CAST(cr.subjects as NUMERIC) / CAST(cc.cohort_subjects as NUMERIC)) * (1 - (CAST(cr.subjects as NUMERIC) / CAST(cc.cohort_subjects as NUMERIC))))) as sd,
    ttr.time_id
FROM @database_schema.cohort_relationships cr
INNER JOIN @database_schema.cohort_count cc on cr.cohort_id = cc.cohort_id
INNER JOIN @database_schema.temporal_time_ref ttr ON ttr.start_day = cr.start_day and ttr.end_day = cr.end_day
;
-- Remove old table
DROP TABLE IF EXISTS @database_schema.cohort_relationships;


-- ---- sql_server/migrations/Migration_7-v3_4_0_measurement_exports.sql ----
ALTER TABLE @database_schema.temporal_covariate_ref  ADD COLUMN value_as_concept_id BIGINT;


-- ============================================================
-- SECTION: sqlite (3 files)
-- ============================================================

-- ---- sqlite/migrations/Migration_2-v3_1_0_ir_person_years.sql ----
-- changes incidence_rate.person_years from bigint to float
-- ALTER TABLE @results_schema.incidence_rate ALTER COLUMN person_years FLOAT;
ALTER TABLE @database_schema.incidence_rate RENAME TO _incidence_rate_old;
CREATE TABLE @database_schema.incidence_rate (
    cohort_count BIGINT NOT NULL,
    person_years NUMERIC,
    gender VARCHAR(255),
    age_group VARCHAR(255),
    calendar_year VARCHAR(4),
    incidence_rate NUMERIC NOT NULL,
    cohort_id BIGINT NOT NULL,
    database_id VARCHAR(255) NOT NULL
);
INSERT INTO @database_schema.incidence_rate
            (cohort_count, person_years, gender, age_group, calendar_year, incidence_rate, cohort_id, database_id)
  SELECT cohort_count, person_years, gender, age_group, calendar_year, incidence_rate, cohort_id, database_id
  FROM _incidence_rate_old;
DROP TABLE _incidence_rate_old;


-- ---- sqlite/migrations/Migration_4-v3_2_1_cohort_name_field.sql ----
-- changes cohort name to be a varchar max due to subset cohorts
ALTER TABLE @database_schema.FALSE RENAME TO _cohort_old;
CREATE TABLE @database_schema.FALSE (
    cohort_id BIGINT NOT NULL,
    cohort_name VARCHAR NOT NULL,
    metadata VARCHAR,
    sql VARCHAR NOT NULL,
    json VARCHAR NOT NULL,
    subset_definition_id BIGINT,
    subset_parent BIGINT,
    is_subset INT,
    PRIMARY KEY(cohort_id)
);
INSERT INTO @database_schema.FALSE
            (cohort_id, cohort_name, metadata, sql, json, subset_definition_id, subset_parent, is_subset)
SELECT cohort_id, cohort_name, metadata, sql, json, subset_definition_id, subset_parent, is_subset
FROM _cohort_old;
DROP TABLE _cohort_old;


-- ---- sqlite/migrations/Migration_5-v3_3_0_remove_overlap_table.sql ----
DROP TABLE IF EXISTS @database_schema.cohort_overlap;
CREATE TABLE @database_schema.cohort_relationships_new (
    database_id VARCHAR NOT NULL,
    cohort_id BIGINT NOT NULL,
    comparator_cohort_id BIGINT NOT NULL,
    start_day BIGINT NOT NULL,
    end_day BIGINT NOT NULL,
    subjects BIGINT NOT NULL,
    sub_cs_before_ts BIGINT NOT NULL,
    sub_cs_on_ts BIGINT NOT NULL,
    sub_cs_after_ts BIGINT NOT NULL,
    sub_cs_before_te BIGINT NOT NULL,
    sub_cs_on_te BIGINT NOT NULL,
    sub_cs_after_te BIGINT NOT NULL,
    sub_cs_window_t BIGINT NOT NULL,
    sub_ce_window_t BIGINT NOT NULL,
    sub_cs_window_ts BIGINT NOT NULL,
    sub_cs_window_te BIGINT NOT NULL,
    sub_ce_window_ts BIGINT NOT NULL,
    sub_ce_window_te BIGINT NOT NULL,
    sub_c_within_t BIGINT NOT NULL,
    c_days_before_ts BIGINT NOT NULL,
    c_days_before_te BIGINT NOT NULL,
    c_days_within_t_days BIGINT NOT NULL,
    c_days_after_ts BIGINT NOT NULL,
    c_days_after_te BIGINT NOT NULL,
    t_days BIGINT NOT NULL,
    c_days BIGINT NOT NULL,
    PRIMARY KEY(database_id, cohort_id, comparator_cohort_id, start_day, end_day)
);
INSERT INTO  @database_schema.cohort_relationships_new
SELECT
    database_id ,
    cohort_id,
    comparator_cohort_id,
    start_day,
    end_day,
    subjects,
    sub_cs_before_ts,
    sub_cs_on_ts,
    sub_cs_after_ts,
    sub_cs_before_te,
    sub_cs_on_te,
    sub_cs_after_te,
    sub_cs_window_t,
    sub_ce_window_t,
    sub_cs_window_ts,
    sub_cs_window_te,
    sub_ce_window_ts,
    sub_ce_window_te,
    sub_c_within_t,
    c_days_before_ts,
    c_days_before_te,
    c_days_within_t_days,
    c_days_after_ts,
    c_days_after_te,
    t_days,
    c_days
    FROM @database_schema.cohort_relationships;
DROP TABLE @database_schema.cohort_relationships;
ALTER TABLE @database_schema.cohort_relationships_new RENAME TO cohort_relationships;


