-- Combined CohortGenerator SQL (21 files from output/rendered_pg/CohortGenerator/inst/sql)

-- ---- sql_server/CohortCounts.sql ----
SELECT
  cohort_definition_id AS cohort_id,
  COUNT(*) AS cohort_entries,
  COUNT(DISTINCT subject_id) AS cohort_subjects
FROM results.cohort 
WHERE cohort_definition_id IN (FALSE_ids)
GROUP BY cohort_definition_id;

-- ---- sql_server/CreateCohortTables.sql ----
DROP TABLE IF EXISTS results.cohort;
  CREATE TABLE results.cohort (
  	cohort_definition_id BIGINT,
  	subject_id BIGINT,
  	cohort_start_date DATE,
  	cohort_end_date DATE
  );
  DROP TABLE IF EXISTS results.cohort_inclusion;
  CREATE TABLE results.cohort_inclusion (
  	cohort_definition_id BIGINT NOT NULL,
  	rule_sequence INT NOT NULL,
  	name VARCHAR(255) NULL,
  	description VARCHAR(1000) NULL
  );
  DROP TABLE IF EXISTS results.cohort_inclusion_result;
  CREATE TABLE results.cohort_inclusion_result (
  	cohort_definition_id BIGINT NOT NULL,
  	inclusion_rule_mask BIGINT NOT NULL,
  	person_count BIGINT NOT NULL,
  	mode_id INT
  );
  DROP TABLE IF EXISTS results.cohort_inclusion_stats;
  CREATE TABLE results.cohort_inclusion_stats (
  	cohort_definition_id BIGINT NOT NULL,
  	rule_sequence INT NOT NULL,
  	person_count BIGINT NOT NULL,
  	gain_count BIGINT NOT NULL,
  	person_total BIGINT NOT NULL,
  	mode_id INT
  	);
  DROP TABLE IF EXISTS results.cohort_summary_stats;
  CREATE TABLE results.cohort_summary_stats (
  	cohort_definition_id BIGINT NOT NULL,
  	base_count BIGINT NOT NULL,
  	final_count BIGINT NOT NULL,
  	mode_id INT
  	);
  DROP TABLE IF EXISTS results.cohort_censor_stats;
  CREATE TABLE results.cohort_censor_stats(
    cohort_definition_id BIGINT NOT NULL,
    lost_count BIGINT NOT NULL
  	);
  DROP TABLE IF EXISTS results.FALSE_subset_attrition_table;
  CREATE TABLE results.FALSE_subset_attrition_table(
    cohort_definition_id BIGINT NOT NULL,
    subset_definition_id BIGINT NOT NULL,
    subset_parent_id BIGINT NOT NULL,
    mode_id INT NOT NULL,
    cohort_entry INT NOT NULL,
    operator_sequence INT NOT NULL,
    count_value BIGINT NOT NULL
  	);
  DROP TABLE IF EXISTS results.FALSE_checksum_table;
  CREATE TABLE results.FALSE_checksum_table(
    cohort_definition_id BIGINT NOT NULL,
    checksum varchar(500) NOT NULL,
    start_time NUMERIC,
    end_time NUMERIC
  );

-- ---- sql_server/CreateResultsDataModel.sql ----
CREATE TABLE results.cg_cohort_definition (
	 cohort_definition_id BIGINT NOT NULL,
	 cohort_name VARCHAR,
	 description VARCHAR,
	 json TEXT,
	 sql_command TEXT,
	 subset_parent BIGINT,
	 is_subset INT,
	 subset_definition_id BIGINT,
	PRIMARY KEY(cohort_definition_id)
);
CREATE TABLE results.cg_cohort_generation (
	 cohort_id BIGINT NOT NULL,
	 cohort_name VARCHAR,
	 generation_status VARCHAR,
	 start_time TIMESTAMP,
	 end_time TIMESTAMP,
	 database_id VARCHAR NOT NULL,
	PRIMARY KEY(cohort_id,database_id)
);
CREATE TABLE results.cg_cohort_inclusion (
	 cohort_definition_id BIGINT NOT NULL,
	 rule_sequence INT NOT NULL,
	 name VARCHAR NOT NULL,
	 description VARCHAR,
	PRIMARY KEY(cohort_definition_id,rule_sequence,name)
);
CREATE TABLE results.cg_cohort_inc_result (
	 database_id VARCHAR NOT NULL,
	 cohort_definition_id BIGINT NOT NULL,
	 inclusion_rule_mask INT NOT NULL,
	 person_count BIGINT NOT NULL,
	 mode_id INT NOT NULL,
	PRIMARY KEY(database_id,cohort_definition_id,inclusion_rule_mask,person_count,mode_id)
);
CREATE TABLE results.cg_cohort_inc_stats (
	 database_id VARCHAR NOT NULL,
	 cohort_definition_id BIGINT NOT NULL,
	 rule_sequence INT NOT NULL,
	 person_count BIGINT NOT NULL,
	 gain_count BIGINT NOT NULL,
	 person_total BIGINT NOT NULL,
	 mode_id INT NOT NULL,
	PRIMARY KEY(database_id,cohort_definition_id,rule_sequence,person_count,gain_count,person_total,mode_id)
);
CREATE TABLE results.cg_cohort_summary_stats (
	 database_id VARCHAR NOT NULL,
	 cohort_definition_id BIGINT NOT NULL,
	 base_count BIGINT NOT NULL,
	 final_count BIGINT NOT NULL,
	 mode_id INT NOT NULL,
	PRIMARY KEY(database_id,cohort_definition_id,base_count,final_count,mode_id)
);
CREATE TABLE results.cg_cohort_censor_stats (
	 cohort_definition_id BIGINT NOT NULL,
	 lost_count BIGINT NOT NULL,
	PRIMARY KEY(cohort_definition_id,lost_count)
);
CREATE TABLE results.cg_cohort_count (
	 database_id VARCHAR NOT NULL,
	 cohort_id BIGINT NOT NULL,
	 cohort_entries BIGINT NOT NULL,
	 cohort_subjects BIGINT NOT NULL,
	PRIMARY KEY(database_id,cohort_id,cohort_entries,cohort_subjects)
);
CREATE TABLE results.cg_cohort_count_neg_ctrl (
	 database_id VARCHAR NOT NULL,
	 cohort_id BIGINT NOT NULL,
	 cohort_entries BIGINT NOT NULL,
	 cohort_subjects BIGINT NOT NULL,
	PRIMARY KEY(database_id,cohort_id,cohort_entries,cohort_subjects)
);

-- ---- sql_server/NegativeControlOutcomes.sql ----
@nc_set_query
DROP TABLE IF EXISTS Codesets;
CREATE TEMP TABLE Codesets  (cohort_definition_id bigint NOT NULL,
  ancestor_concept_id int NOT NULL,
  concept_id int NOT NULL
)
;
  INSERT INTO Codesets (cohort_definition_id, ancestor_concept_id, concept_id)
  SELECT 
    n.cohort_id,
    c.concept_id, 
    c.concept_id
  FROM cdm.CONCEPT c
  INNER JOIN nc_set n ON n.OUTCOME_CONCEPT_ID = c.concept_id
  ;
DELETE FROM results.cohort
WHERE cohort_definition_id IN (
  SELECT DISTINCT cohort_definition_id
  FROM Codesets
)
;
INSERT INTO results.cohort (
  subject_id,
  cohort_definition_id,
  cohort_start_date,
  cohort_end_date
)
SELECT
	s.subject_id,
	s.cohort_definition_id,
	s.cohort_start_date,
	s.cohort_start_date cohort_end_date
FROM (
  SELECT 
    d.person_id subject_id,
    c.cohort_definition_id,
    d.condition_start_date  cohort_start_date
  FROM cdm.condition_occurrence d
  INNER JOIN Codesets c ON c.concept_id = d.condition_concept_id
  UNION ALL
  SELECT 
    o.person_id subject_id,
    c.cohort_definition_id,
    o.observation_date  cohort_start_date
  FROM cdm.observation o
  INNER JOIN Codesets c ON c.concept_id = o.observation_concept_id
) s
;
TRUNCATE TABLE Codesets;
DROP TABLE Codesets;
TRUNCATE TABLE nc_set;
DROP TABLE nc_set;

-- ---- sql_server/ValidateCohorts.sql ----
SELECT
   cohort_definition_id,
   MAX(CASE WHEN validation_setting = 'overlapping eras' THEN stat_count END) AS overlapping_eras_count,
   MAX(CASE WHEN validation_setting = 'invalid dates' THEN stat_count END) AS invalid_date_count,
   MAX(CASE WHEN validation_setting = 'duplicate entries' THEN stat_count END) AS duplicate_count,
   MAX(CASE WHEN validation_setting = 'outside_observation_start_count' THEN stat_count END) AS outside_observation_start_count,
   MAX(CASE WHEN validation_setting = 'outside_observation_end_count' THEN stat_count END) AS outside_observation_end_count
FROM (
   SELECT
    c1.cohort_definition_id,
    -- 1. Number of overlapping eras per cohort_definition_id
    SUM(
        CASE
            WHEN c1.cohort_definition_id = c2.cohort_definition_id
                AND c1.subject_id = c2.subject_id
                -- must be distinct rows
                AND (c1.cohort_start_date != c2.cohort_start_date and c1.cohort_end_date != c2.cohort_end_date)
                -- it doesn't matter when the second cohort ends, it just can't start within another era
                AND c1.cohort_start_date BETWEEN c2.cohort_start_date AND c2.cohort_end_date
            THEN 1
            ELSE 0
        END
    ) AS stat_count,
    'overlapping eras' as validation_setting
    FROM results.cohort c1
    LEFT JOIN  results.cohort c2  ON  c1.cohort_definition_id = c2.cohort_definition_id  AND c1.subject_id = c2.subject_id
    WHERE c2.cohort_definition_id IS NOT NULL
    AND c1.cohort_definition_id IN (FALSE_ids)
    GROUP BY  c1.cohort_definition_id
    UNION
    SELECT
    c1.cohort_definition_id,
  -- 2. Number of entries that have a start date after the end date or NULL dates
    SUM(
        CASE
            WHEN
                c1.cohort_start_date > c1.cohort_end_date
                OR c1.cohort_start_date IS NULL
                OR c1.cohort_end_date IS NULL
            THEN 1
            ELSE 0
        END
    ) AS stat_count,
    'invalid dates' as validation_setting
    FROM results.cohort c1
    WHERE 1 = 1
    AND c1.cohort_definition_id IN (FALSE_ids)
    GROUP BY  c1.cohort_definition_id
  -- 3. Number of duplicate entries per cohort_definition_id
  UNION
  SELECT
    c1.cohort_definition_id,
    COUNT(*) - COUNT(DISTINCT CONCAT(c1.subject_id, c1.cohort_start_date, c1.cohort_end_date)) AS stat_count,
    'duplicate entries' as validation_setting
    FROM results.cohort c1
  WHERE 1 = 1
  AND c1.cohort_definition_id IN (FALSE_ids)
  GROUP BY  c1.cohort_definition_id
  -- 4. Number of cohort start entries lying outside observation periods
    UNION
  SELECT
     c1.cohort_definition_id,
    SUM(
        CASE WHEN op.person_id IS NULL
            OR c1.cohort_start_date < op.observation_period_start_date
            THEN 1
            ELSE 0
        END
    ) AS stat_count,
    'outside_observation_start_count' as validation_setting
    FROM results.cohort c1
    -- Join to observation period for outside observation check
    LEFT JOIN  cdm.observation_period op ON  c1.subject_id = op.person_id AND (
        c1.cohort_start_date BETWEEN op.observation_period_start_date AND op.observation_period_end_date
        OR  c1.cohort_end_date BETWEEN op.observation_period_start_date AND op.observation_period_end_date
    )
    WHERE 1 = 1
    AND c1.cohort_definition_id IN (FALSE_ids)
    GROUP BY  c1.cohort_definition_id
  UNION
   -- 5. Number of cohort end entries lying outside observation periods
  SELECT
     c1.cohort_definition_id,
    SUM(
        CASE WHEN op.person_id IS NULL
            OR c1.cohort_end_date > op.observation_period_end_date
            THEN 1
            ELSE 0
        END
    ) AS stat_count,
    'outside_observation_end_count' as validation_setting
    FROM results.cohort c1
    -- Join to observation period for outside observation check
    LEFT JOIN  cdm.observation_period op ON  c1.subject_id = op.person_id AND (
        c1.cohort_start_date BETWEEN op.observation_period_start_date AND op.observation_period_end_date
        OR  c1.cohort_end_date BETWEEN op.observation_period_start_date AND op.observation_period_end_date
    )
    WHERE 1 = 1
    AND c1.cohort_definition_id IN (FALSE_ids)
    GROUP BY  c1.cohort_definition_id
) stat_sq
GROUP BY cohort_definition_id

-- ---- sql_server/migrations/Migration_1-v0.10.0.sql ----
-- Database migrations for version 0.10.0
-- Adds missing database_id to cg_cohort_censor_stats
-- Adds new table cg_cohort_subset_definition to hold the subset definitions
-- Adds new table cg_cohort_definition_neg_ctrl to hold the negative control outcomes cohort definitions
ALTER TABLE results.cg_cohort_censor_stats  ADD COLUMN database_id VARCHAR;
CREATE TABLE results.cg_cohort_subset_definition (
    subset_definition_id BIGINT,
    json varchar,
    PRIMARY KEY(subset_definition_id)
);
CREATE TABLE results.cg_cohort_definition_neg_ctrl (
    cohort_id BIGINT,
    outcome_concept_id BIGINT,
    cohort_name varchar,
    occurrence_type varchar,
    detect_on_descendants int,
    PRIMARY KEY(cohort_id)
);

-- ---- sql_server/migrations/Migration_2-v0.12.0.sql ----
-- Database migrations for version 0.12.0
-- Adds checksum to cohort definition_table
ALTER TABLE results.cg_cohort_generation  ADD COLUMN checksum VARCHAR;
-- Adds missing database_id to cg_cohort_censor_stats primary key
DROP TABLE IF EXISTS results.cg_cohort_censor_stats_temp;
CREATE TABLE results.cg_cohort_censor_stats_temp (
	 cohort_definition_id BIGINT NOT NULL,
	 lost_count BIGINT NOT NULL,
	 database_id VARCHAR
)
;
INSERT INTO results.cg_cohort_censor_stats_temp
SELECT
  cohort_definition_id,
  lost_count,
  database_id
FROM results.cg_cohort_censor_stats
;
DROP TABLE results.cg_cohort_censor_stats;
CREATE TABLE results.cg_cohort_censor_stats (
	 cohort_definition_id BIGINT NOT NULL,
	 lost_count BIGINT NOT NULL,
	 database_id VARCHAR,
	 PRIMARY KEY(cohort_definition_id,lost_count,database_id)
)
;
INSERT INTO results.cg_cohort_censor_stats
SELECT
  cohort_definition_id,
  lost_count,
  database_id
FROM results.cg_cohort_censor_stats_temp
;
DROP TABLE results.cg_cohort_censor_stats_temp;

-- ---- sql_server/migrations/Migration_3-v1.0.0.sql ----
-- Adds is template field to cohort definition table
-- Not necessary with normalization below but does allow faster performance for some web setups
ALTER TABLE results.cg_cohort_definition  ADD COLUMN is_templated_cohort INT;
CREATE TABLE results.cg_cohort_template_definition (
    template_definition_id VARCHAR,
    -- Note that name and sql (as well as cohort ids) are all contained in the json
    -- This could create a referential integrity issue
    template_name VARCHAR,
    template_sql VARCHAR,
    json varchar,
    PRIMARY KEY(template_definition_id)
);
CREATE TABLE results.cg_cohort_template_link (
    template_definition_id VARCHAR,
    cohort_definition_id BIGINT,
    PRIMARY KEY (template_definition_id, cohort_definition_id)
);
UPDATE results.cg_cohort_definition SET is_templated_cohort = 0;
ALTER TABLE results.cg_cohort_generation RENAME COLUMN cohort_id TO cohort_definition_id;
ALTER TABLE results.cg_cohort_generation DROP COLUMN cohort_name;

-- ---- sql_server/migrations/Migration_4-v1.1.0.sql ----
-- Database migrations for version 1.1.0
-- Adds cg_cohort_attrition to store sequential attrition derived from inclusion stats
-- Adds cg_cohort_subset_attrition to store sequential attrition for cohort subset operators
-- Adds cg_cohort_subset_operator to store subset operators per definition
CREATE TABLE results.cg_cohort_attrition (
    database_id VARCHAR NOT NULL,
    cohort_definition_id BIGINT NOT NULL,
    mode_id INT NOT NULL,
    cohort_entry INT NOT NULL,
    rule_sequence INT NULL,
    person_count BIGINT NOT NULL,
	PRIMARY KEY(database_id,cohort_definition_id,mode_id,cohort_entry,rule_sequence)
);
CREATE TABLE results.cg_cohort_subset_attrition (
    database_id VARCHAR NOT NULL,
    cohort_definition_id BIGINT NOT NULL,
    subset_definition_id BIGINT NOT NULL,
    subset_parent_id BIGINT NOT NULL,
    mode_id INT NOT NULL,
    cohort_entry INT NOT NULL,
    operator_sequence INT NOT NULL,
    count_value BIGINT NOT NULL,
	PRIMARY KEY(database_id,cohort_definition_id,subset_definition_id,subset_parent_id,mode_id,cohort_entry,operator_sequence)
);
CREATE TABLE results.cg_cohort_subset_operator (
    subset_definition_id BIGINT NOT NULL,
    operator_name VARCHAR NOT NULL,
    operator_sequence INT NOT NULL,
    operator_type VARCHAR NOT NULL,
    definition_json TEXT NOT NULL,
	PRIMARY KEY(subset_definition_id,operator_sequence,operator_type)
);

-- ---- sql_server/sampling/RandomSample.sql ----
DELETE FROM results.cohort WHERE cohort_definition_id = @output_cohort_id;
-- SELECT ONLY SUBJECTS JOINED TO COHORT ID
INSERT INTO results.cohort
SELECT
    @output_cohort_id as cohort_definition_id,
    iq.subject_id,
    iq.cohort_start_date,
    iq.cohort_end_date
FROM (
    -- NOTE: where DENSE_RANK < max(rst.rand_id) could prevent full table_scan?
    -- ORDER BY subject_id is deterministic
    -- DENSE_RANK means that DISTINCT or GROUP BY are not needed
    SELECT
        t.subject_id,
        t.cohort_start_date,
        t.cohort_end_date,
        DENSE_RANK() OVER (ORDER BY t.subject_id ) as u_id
    FROM results.cohort t
    WHERE t.cohort_definition_id = 1
) iq
INNER JOIN @random_sample_table rst ON iq.u_id = rst.rand_id;
TRUNCATE TABLE @random_sample_table;
DROP TABLE @random_sample_table;

-- ---- sql_server/subsets/CohortSubsetAttritionInsert.sql ----
INSERT INTO results.FALSE_subset_attrition_table (
  cohort_definition_id,
  subset_definition_id,
  subset_parent_id,
  mode_id,
  cohort_entry,
  operator_sequence,
  count_value
)
SELECT
  @output_cohort_id,
  @subset_definition_id,
  @subset_parent_id,
  0,
  FALSE_entry,
  @operator_sequence,
  COUNT(*)
FROM @source_table;
INSERT INTO results.FALSE_subset_attrition_table (
  cohort_definition_id,
  subset_definition_id,
  subset_parent_id,
  mode_id,
  cohort_entry,
  operator_sequence,
  count_value
)
SELECT
  @output_cohort_id,
  @subset_definition_id,
  @subset_parent_id,
  1,
  FALSE_entry,
  @operator_sequence,
  COUNT(DISTINCT subject_id)
FROM @source_table;

-- ---- sql_server/subsets/CohortSubsetDefinition.sql ----
INSERT INTO results.cohort
SELECT
    @output_cohort_id as cohort_definition_id,
    T.subject_id,
    T.cohort_start_date,
    T.cohort_end_date
FROM cohort T;

-- ---- sql_server/subsets/CohortSubsetOperator.sql ----
SELECT
  A.subject_id, 
  A.cohort_start_date, 
  A.cohort_end_date
INTO cohort
FROM (
  SELECT
    T.subject_id, 
    T.cohort_start_date, 
    T.cohort_end_date
  FROM cohort T
  JOIN results.cohort S ON T.subject_id = S.subject_id
  WHERE S.cohort_definition_id in (FALSE_ids)
  -- AND Cohort lies within window criteria
  FALSE_window_logic
  GROUP BY T.subject_id, T.cohort_start_date, T.cohort_end_date
  HAVING COUNT (DISTINCT S.COHORT_DEFINITION_ID) >= @subset_length
) A

-- ---- sql_server/subsets/DemographicSubsetOperator.sql ----
SELECT
  T.subject_id,
  T.cohort_start_date,
  T.cohort_end_date
INTO cohort
FROM cohort T
JOIN cdm.person p ON T.subject_id = p.person_id
WHERE 1 = 1-- simplifies ternary logic
AND p.gender_concept_id IN (@gender_concept_id)
AND p.race_concept_id IN (@race_concept_id)
AND p.ethnicity_concept_id IN (@ethnicity_concept_id)
AND EXTRACT(YEAR FROM T.cohort_start_date) - p.year_of_birth >= @age_min
AND EXTRACT(YEAR FROM T.cohort_start_date) - p.year_of_birth <= @age_max

-- ---- sql_server/subsets/LimitSubsetOperator.sql ----
SELECT
  c.subject_id,
  c.cohort_start_date,
  c.cohort_end_date
INTO cohort
FROM (
  SELECT
    subject_id,
    cohort_start_date,
    cohort_end_date,
    row_number() over (partition by subject_id order by cohort_start_date DESC) ordinal
  FROM cohort t
) c
 WHERE 1 = 1

-- ---- sql_server/templates/atc/definition.sql ----
insert into results.cohort
(
  cohort_definition_id
  , subject_id
  , cohort_start_date
  , cohort_end_date
)
-- Definitions will either merge distinct ingredient eras into a single cohort definition or take the first exposure
-- As the ATC class member
select
	@identifier_expression AS COHORT_DEFINITION_ID,
	first_era.person_id as subject_id,
	first_era.start_date as cohort_start_date,
	first_era.end_date as cohort_end_date
from (
	select
	    -- change drug_concept_id to concept id to allow identifier expressions
		drug_concept_id as concept_id,
		person_id,
		start_date,
		end_date,
		era_num
	from (
		select
			drug_concept_id,
			person_id,
			start_date,
			end_date,
			row_number() over (partition by person_id, drug_concept_id order by start_date, end_date) as era_num
		from (
			select
				drug_concept_id,
				person_id,
				min(start_date) as start_date,
				(max(end_date) + -30*INTERVAL'1 day') as end_date,
				count(*) as drug_exposure_count
			from (
				select
					drug_concept_id,
					person_id,
					start_date,
					end_date,
					sum(is_start) over (partition by drug_concept_id, person_id order by start_date, is_start desc rows unbounded preceding) as group_idx
				from (
					select
						drug_concept_id,
						drug_exposure_id,
						person_id,
						start_date,
						end_date,
						case
							when max(end_date) over (partition by drug_concept_id, person_id order by start_date rows between unbounded preceding and 1 preceding) >= start_date then 0
							else 1 end as is_start
					from (
						select
							drug_concept_id,
							drug_exposure_id,
							person_id,
							start_date,
							(end_date + 30*INTERVAL'1 day') as end_date
						from (
							select
								c.concept_id as drug_concept_id,
								de.drug_exposure_id,
								de.person_id,
								de.drug_exposure_start_date as start_date,
								coalesce(de.drug_exposure_end_date, (de.drug_exposure_start_date  + de.days_supply*INTERVAL'1 day'), (de.drug_exposure_start_date + 1*INTERVAL'1 day')) as end_date
							from cdm.drug_exposure de
							join cdm.concept_ancestor ca
								on de.drug_concept_id = ca.descendant_concept_id
							join cdm.concept c
								on ca.ancestor_concept_id = c.concept_id
							join cdm.concept c2
								on de.drug_concept_id = c2.concept_id
							where c.vocabulary_id = 'ATC' and c.concept_class_id = 'ATC 4th'
						) de
				    ) raw_data
				) starts
			) grp
			group by drug_concept_id, person_id, group_idx) eras
	) eras_counted
	where era_num = 1
) first_era
join cdm.observation_period op
	on first_era.person_id = op.person_id
	   and first_era.start_date >= (op.observation_period_start_date + 365*INTERVAL'1 day')
	   and first_era.start_date <= op.observation_period_end_date
order by first_era.concept_id, first_era.person_id;

-- ---- sql_server/templates/atc/references.sql ----
SELECT DISTINCT
    @identifier_expression AS cohort_id,
    CONCAT(VOCABULARY_ID, ' - ', CONCEPT_NAME, '') AS cohort_name
FROM cdm.concept
WHERE (concept_class_id = 'ATC 4th' AND vocabulary_id = 'ATC')

-- ---- sql_server/templates/rx_norm/definition.sql ----
INSERT INTO results.cohort (
    cohort_definition_id
  , subject_id
  , cohort_start_date
  , cohort_end_date
)
select
  @identifier_expression AS COHORT_DEFINITION_ID
  , de1.person_id as subject_id
  , de1.cohort_start_date
  , de1.cohort_end_date
from
  (
    select
        de0.person_id
        , de0.drug_concept_id as concept_id
        , de0.drug_concept_id
        , ings.concept_name
        , de0.drug_era_start_date as cohort_start_date
        , de0.drug_era_end_date as cohort_end_date
        , row_number() over (partition by de0.person_id, ings.concept_id order by de0.drug_era_start_date asc) row_num
  FROM cdm.drug_era de0
  inner join
      (
        SELECT concept_id, concept_name
        from cdm.concept
          where concept_class_id = 'Ingredient' AND vocabulary_id = 'RxNorm' AND standard_concept = 'S'
          -- the only thing this doesn't include from the drug era table are some vaccines which have vocabulary_id = 'CVx' and have era end dates in 2099
      ) ings
      on de0.drug_concept_id = ings.concept_id
  ) de1
inner join cdm.observation_period op1
  on de1.person_id = op1.person_id
  and de1.cohort_start_date >= (op1.observation_period_start_date + 365*INTERVAL'1 day')
  and de1.cohort_start_date <= op1.observation_period_end_date
  and de1.row_num = 1
;

-- ---- sql_server/templates/rx_norm/references.sql ----
SELECT DISTINCT
    @identifier_expression AS COHORT_ID,
    CONCAT(VOCABULARY_ID, ' - ', CONCEPT_NAME, '') AS COHORT_NAME
FROM cdm.concept
WHERE (concept_class_id = 'Ingredient' AND vocabulary_id = 'RxNorm' AND standard_concept = 'S')

-- ---- sql_server/templates/snomed/definition.sql ----
-- INPATIENT VISIT
DROP TABLE IF EXISTS concept_ancestor_grp;
CREATE TEMP TABLE concept_ancestor_grp  (cohort_definition_id BIGINT,
    ancestor_concept_id BIGINT,
    descendant_concept_id BIGINT
);
--HINT DISTRIBUTE_ON_KEY(descendant_concept_id)
INSERT INTO concept_ancestor_grp (cohort_definition_id, ancestor_concept_id, descendant_concept_id)
SELECT
  cohort_definition_id,
  ca1.ancestor_concept_id
  , ca1.descendant_concept_id
from cdm.concept_ancestor ca1
inner join
(
  select
  concept_id * 1000 as cohort_definition_id,
    c1.concept_id
    , c1.concept_name
    , c1.vocabulary_id
    , c1.domain_id
  from cdm.concept c1
  inner join cdm.concept_ancestor ca1
     -- clinical finding
    on ca1.ancestor_concept_id = 441840
    and c1.concept_id = ca1.descendant_concept_id
  where
  (
    ca1.min_levels_of_separation > 2
  	or c1.concept_id in (433736, 433595, 441408, 72404, 192671, 137977, 434621, 437312, 439847, 4171917, 438555,
  	                     4299449, 375258, 76784, 40483532, 4145627, 434157, 433778, 258449, 313878)
  )
  -- NOTE: this set could be improved to exclude more irrelevant/useless cohorts but has been used in REWARD
  and c1.concept_name not like '%finding'
  and c1.concept_name not like 'disorder of%'
  and c1.concept_name not like 'finding of%'
  and c1.concept_name not like 'disease of%'
  and c1.concept_name not like 'injury of%'
  and c1.concept_name not like '%by site'
  and c1.concept_name not like '%by body site'
  and c1.concept_name not like '%by mechanism'
  and c1.concept_name not like '%of body region'
  and c1.concept_name not like '%of anatomical site'
  and c1.concept_name not like '%of specific body structure%'
  and c1.domain_id = 'Condition'
) t1 on ca1.ancestor_concept_id = t1.concept_id
;
--incident outcomes - requiring inpatient visit
insert into results.cohort
(
  cohort_definition_id
  , subject_id
  , cohort_start_date
  , cohort_end_date
)
select
  concept_id * 1000 as cohort_definition_id
  , t1.person_id as subject_id
  , t1.cohort_start_date
  -- Raw events only. Cohorts do not have a duration
  , t1.cohort_start_date as cohort_end_date
from
(
  select
    co1.person_id
    , ca1.ancestor_concept_id as concept_id
    , min(co1.condition_start_date) as cohort_start_date
  from cdm.condition_occurrence co1
  inner join concept_ancestor_grp ca1
    on co1.condition_concept_id = ca1.descendant_concept_id
  group by
    co1.person_id
    , ca1.ancestor_concept_id
) t1
inner join
(
  select
    co1.person_id
    , ca1.ancestor_concept_id
    , min(vo1.visit_start_date) as cohort_start_date
  from cdm.condition_occurrence co1
  inner join cdm.visit_occurrence vo1
    on co1.person_Id = vo1.person_id
    and co1.visit_occurrence_id = vo1.visit_occurrence_id
  inner join concept_ancestor_grp ca1
    on co1.condition_concept_id = ca1.descendant_concept_id
  group by
    co1.person_id
    , ca1.ancestor_concept_id
) t2
  on t1.person_id = t2.person_id
  and t1.concept_id = t2.ancestor_concept_id
inner join cdm.observation_period op1 on op1.person_id = t1.person_id
  where t1.cohort_start_date >= (op1.observation_period_start_date + 365*INTERVAL'1 day')
;
TRUNCATE TABLE concept_ancestor_grp;
DROP TABLE concept_ancestor_grp;

-- ---- sql_server/templates/snomed/references.sql ----
SELECT
  DISTINCT
  concept_id * 1000 as cohort_id,
  CONCAT(c1.concept_name, '') as cohort_name
from (
--- CONCEPT ANCESTOR SUB QUERY START
    select
      ca1.ancestor_concept_id
    from cdm.concept_ancestor ca1
    inner join
    (
      select
        c1.concept_id
        , c1.concept_name
        , c1.vocabulary_id
        , c1.domain_id
      from cdm.concept c1
      inner join cdm.concept_ancestor ca1
        --clinical finding
        on ca1.ancestor_concept_id = 441840
        and c1.concept_id = ca1.descendant_concept_id
      where
      (
        ca1.min_levels_of_separation > 2
        or c1.concept_id in (433736, 433595, 441408, 72404, 192671, 137977, 434621, 437312, 439847, 4171917, 438555, 4299449, 375258, 76784, 40483532, 4145627, 434157, 433778, 258449, 313878)
      )
      and c1.concept_name not like '%finding'
      and c1.concept_name not like 'disorder of%'
      and c1.concept_name not like 'finding of%'
      and c1.concept_name not like 'disease of%'
      and c1.concept_name not like 'injury of%'
      and c1.concept_name not like '%by site'
      and c1.concept_name not like '%by body site'
      and c1.concept_name not like '%by mechanism'
      and c1.concept_name not like '%of body region'
      and c1.concept_name not like '%of anatomical site'
      and c1.concept_name not like '%of specific body structure%'
      and c1.domain_id = 'Condition'
    ) t1
    on ca1.ancestor_concept_id = t1.concept_id
--- CONCEPT ANCESTOR SUB QUERY END
) cag
inner join cdm.concept c1
  on cag.ancestor_concept_id = c1.concept_id
