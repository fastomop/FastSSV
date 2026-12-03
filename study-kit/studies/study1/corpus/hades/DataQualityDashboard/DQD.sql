-- Combined DataQualityDashboard SQL (32 files from output/rendered_pg/DataQualityDashboard/inst/sql)

-- ---- sql_server/concept_plausible_gender.sql ----
/*********
CONCEPT LEVEL check:
PLAUSIBLE_GENDER - number of records of a given concept which occur in person with implausible gender for that concept
Parameters used in this template:
cdmDatabaseSchema = cdm
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
conceptId = @conceptId
plausibleGender = @plausibleGender
**********/
SELECT 
	num_violated_rows, 
	CASE 
		WHEN denominator.num_rows = 0 THEN 0 
		ELSE 1.0*num_violated_rows/denominator.num_rows 
	END AS pct_violated_rows, 
	denominator.num_rows AS num_denominator_rows
FROM
(
	SELECT 
		COUNT(*) AS num_violated_rows
	FROM
	(
		/*violatedRowsBegin*/
		SELECT cdmTable.* 
		FROM cdm.@cdmTableName cdmTable
			JOIN cdm.person p
				ON cdmTable.person_id = p.person_id
		WHERE cdmTable.@cdmFieldName = @conceptId
		  	AND p.gender_concept_id <> 8532 
		/*violatedRowsEnd*/
	) violated_rows
) violated_row_count,
( 
	SELECT 
		COUNT(*) AS num_rows
	FROM cdm.@cdmTableName cdmTable
	WHERE @cdmFieldName = @conceptId
) denominator
;


-- ---- sql_server/concept_plausible_gender_use_descendants.sql ----
/*********
CONCEPT LEVEL check:
PLAUSIBLE_GENDER_USE_DESCENDANTS - number of records of descendants of a given concept which occur in person with implausible gender for that concept set
Parameters used in this template:
cdmDatabaseSchema = cdm
vocabDatabaseSchema = @vocabDatabaseSchema
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
conceptId = @conceptId
plausibleGenderUseDescendants = @plausibleGenderUseDescendants
**********/
SELECT 
	num_violated_rows, 
	CASE 
		WHEN denominator.num_rows = 0 THEN 0 
		ELSE 1.0*num_violated_rows/denominator.num_rows 
	END AS pct_violated_rows, 
	denominator.num_rows AS num_denominator_rows
FROM
(
	SELECT 
		COUNT(*) AS num_violated_rows
	FROM
	(
		/*violatedRowsBegin*/
		SELECT cdmTable.* 
		FROM cdm.@cdmTableName cdmTable
			JOIN cdm.person p
				ON cdmTable.person_id = p.person_id
			JOIN @vocabDatabaseSchema.concept_ancestor ca
				ON ca.descendant_concept_id = cdmTable.@cdmFieldName
		WHERE ca.ancestor_concept_id IN (@conceptId)
		AND p.gender_concept_id <> 8532 
		/*violatedRowsEnd*/
	) violated_rows
) violated_row_count,
( 
	SELECT 
		COUNT(*) AS num_rows
	FROM cdm.@cdmTableName cdmTable
		JOIN @vocabDatabaseSchema.concept_ancestor ca
			ON ca.descendant_concept_id = cdmTable.@cdmFieldName
	WHERE ca.ancestor_concept_id IN (@conceptId)
) denominator
;


-- ---- sql_server/concept_plausible_unit_concept_ids.sql ----
/*********
CONCEPT LEVEL check:
PLAUSIBLE_UNIT_CONCEPT_IDS - find any MEASUREMENT records that are associated with an incorrect UNIT_CONCEPT_ID
Parameters used in this template:
cdmDatabaseSchema = cdm
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
conceptId = @conceptId
plausibleUnitConceptIds = @plausibleUnitConceptIds
**********/
SELECT 
  num_violated_rows, 
	CASE 
		WHEN denominator.num_rows = 0 THEN 0 
		ELSE 1.0*num_violated_rows/denominator.num_rows 
	END AS pct_violated_rows, 
	denominator.num_rows AS num_denominator_rows
FROM
(
	SELECT 
	  COUNT(*) AS num_violated_rows
	FROM
	(
		/*violatedRowsBegin*/
		SELECT 
		  m.* 
		FROM cdm.@cdmTableName m
		WHERE m.@cdmFieldName = @conceptId
			AND m.unit_concept_id IS NOT NULL
			/* '-1' stands for the cases when the only plausible unit_concept_id is no unit; 0 prevents flagging rows with a unit_concept_id of 0, which are checked in standardConceptRecordCompleteness */
		  	AND (
				('@plausibleUnitConceptIds' = '-1' AND m.unit_concept_id != 0) 
    			OR m.unit_concept_id NOT IN (@plausibleUnitConceptIds, 0)
			)
		/*violatedRowsEnd*/
	) violated_rows
) violated_row_count,
( 
	SELECT 
	  COUNT(*) AS num_rows
	FROM cdm.@cdmTableName m
	WHERE m.@cdmFieldName = @conceptId
	AND (unit_concept_id != 0 OR unit_concept_id IS NULL)
) denominator
;


-- ---- sql_server/concept_plausible_value_high.sql ----
/*********
CONCEPT LEVEL check:
PLAUSIBLE_VALUE_HIGH - find any MEASUREMENT records that have VALUE_AS_NUMBER with non-null value > plausible high value
Parameters used in this template:
schema = @schema
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
conceptId = @conceptId
unitConceptId = @unitConceptId
plausibleValueHigh = @plausibleValueHigh
**********/
SELECT 
	num_violated_rows, 
	CASE 
		WHEN denominator.num_rows = 0 THEN 0 
		ELSE 1.0*num_violated_rows/denominator.num_rows 
	END AS pct_violated_rows,
	denominator.num_rows AS num_denominator_rows
FROM
(
	SELECT 
		COUNT(*) AS num_violated_rows
	FROM
	(
		/*violatedRowsBegin*/
		SELECT 
			m.* 
		FROM @schema.@cdmTableName m
		WHERE m.@cdmFieldName = @conceptId
			AND m.unit_concept_id = @unitConceptId
			AND m.value_as_number IS NOT NULL
			AND m.value_as_number > @plausibleValueHigh
		/*violatedRowsEnd*/
	) violated_rows
) violated_row_count,
( 
	SELECT 
		COUNT(*) AS num_rows
	FROM @schema.@cdmTableName m
	WHERE m.@cdmFieldName = @conceptId
		AND unit_concept_id = @unitConceptId
		AND value_as_number IS NOT NULL
) denominator
;


-- ---- sql_server/concept_plausible_value_low.sql ----
/*********
CONCEPT LEVEL check:
PLAUSIBLE_VALUE_LOW - find any MEASUREMENT records that have VALUE_AS_NUMBER with non-null value < plausible low value
Parameters used in this template:
schema = @schema
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
conceptId = @conceptId
unitConceptId = @unitConceptId
plausibleValueLow = @plausibleValueLow
**********/
SELECT 
	num_violated_rows, 
	CASE 
		WHEN denominator.num_rows = 0 THEN 0 
		ELSE 1.0*num_violated_rows/denominator.num_rows 
	END AS pct_violated_rows, 
	denominator.num_rows AS num_denominator_rows
FROM (
	SELECT 
		COUNT(*) AS num_violated_rows
	FROM
	(
		/*violatedRowsBegin*/
		SELECT 
			m.* 
		FROM @schema.@cdmTableName m
		WHERE m.@cdmFieldName = @conceptId
			AND m.unit_concept_id = @unitConceptId
			AND m.value_as_number IS NOT NULL
			AND m.value_as_number < @plausibleValueLow
		/*violatedRowsEnd*/
	) violated_rows
) violated_row_count,
( 
	SELECT 
		COUNT(*) AS num_rows
	FROM @schema.@cdmTableName m
	WHERE m.@cdmFieldName = @conceptId
		AND unit_concept_id = @unitConceptId
		AND value_as_number IS NOT NULL
) denominator
;


-- ---- sql_server/field_cdm_datatype.sql ----
/*********
FIELD_CDM_DATATYPE
In some SQL dialects, check that integer fields only contain digits.
In others, check that integer fields are numeric and contain no decimal points
Parameters used in this template:
schema = @schema
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
**********/
SELECT 
	num_violated_rows, 
	CASE 
		WHEN denominator.num_rows = 0 THEN 0 
		ELSE 1.0*num_violated_rows/denominator.num_rows 
	END AS pct_violated_rows, 
	denominator.num_rows AS num_denominator_rows
FROM
(
	SELECT 
		COUNT(violated_rows.violating_field) AS num_violated_rows
	FROM
	(
		/*violatedRowsBegin*/
		SELECT 
			'@cdmTableName.@cdmFieldName' AS violating_field, 
			cdmTable.* 
		FROM @schema.@cdmTableName cdmTable
		WHERE 
			(CASE WHEN (CAST(cdmTable.@cdmFieldName AS VARCHAR) ~ '^([0-9]+\.?[0-9]*|\.[0-9]+)$') THEN 1 ELSE 0 END = 0 
			OR (CASE WHEN (CAST(cdmTable.@cdmFieldName AS VARCHAR) ~ '^([0-9]+\.?[0-9]*|\.[0-9]+)$') THEN 1 ELSE 0 END = 1 
				AND STRPOS(CAST(ABS(cdmTable.@cdmFieldName) AS varchar),'.') != 0))
			AND cdmTable.@cdmFieldName IS NOT NULL
		/*violatedRowsEnd*/
	) violated_rows
) violated_row_count,
( 
	SELECT 
		COUNT(*) AS num_rows
	FROM @schema.@cdmTableName
) denominator
;


-- ---- sql_server/field_cdm_field.sql ----
/*********
CDM_FIELD
Verify the field exists.
Parameters used in this template:
schema = @schema
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
**********/
SELECT 
    num_violated_rows, 
    CASE 
        WHEN denominator.num_rows = 0 THEN 0 ELSE 1.0*num_violated_rows/denominator.num_rows 
    END AS pct_violated_rows, 
    denominator.num_rows AS num_denominator_rows
FROM (
    SELECT num_violated_rows FROM (
        SELECT
            CASE 
                WHEN COUNT(@cdmFieldName) = 0 THEN 0
                ELSE 0
            END AS num_violated_rows
        FROM @schema.@cdmTableName cdmTable
    ) violated_rows
) violated_row_count,
( 
    SELECT 1 AS num_rows
) denominator
;


-- ---- sql_server/field_concept_record_completeness.sql ----
/*********
CONCEPT_RECORD_COMPLETENESS
number of 0s / total number of records with non-null concept_id 
NB: in non-required fields, missing values are also counted as failures when a source value is available
Parameters used in this template:
schema = @schema
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
**********/
SELECT 
    num_violated_rows, 
    CASE 
        WHEN denominator.num_rows = 0 THEN 0 
        ELSE 1.0*num_violated_rows/denominator.num_rows 
    END AS pct_violated_rows, 
    denominator.num_rows AS num_denominator_rows
FROM (
    SELECT 
        COUNT(violated_rows.violating_field) AS num_violated_rows
    FROM (
        /*violatedRowsBegin*/
        SELECT 
            '@cdmTableName.@cdmFieldName' AS violating_field, 
            cdmTable.* 
        FROM @schema.@cdmTableName cdmTable
        /* Violates if 0, or, for non-required fields, if empty and respective source value non-empty. For example, this resolves to the following for death.cause_concept_id:
        WHERE death.cause_concept_id = 0 OR (death.cause_concept_id IS NULL AND death.cause_source_value IS NOT NULL)
        */
        WHERE cdmTable.@cdmFieldName = 0
        /*violatedRowsEnd*/
    ) violated_rows
) violated_row_count,
( 
    SELECT COUNT(*) AS num_rows
    FROM @schema.@cdmTableName cdmTable
    WHERE (cdmTable.@cdmFieldName IS NOT NULL
    )
) denominator
;


-- ---- sql_server/field_fk_class.sql ----
/*********
FK_CLASS
Check that drug concepts in DRUG_ERA.drug_concept_id, DOSE_ERA.drug_concept_id, 
and DRUG_STRENGTH.ingredient_concept_id are of class 'Ingredient'. 
Parameters used in this template:
schema = @schema
vocabDatabaseSchema = @vocabDatabaseSchema
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
fkClass = @fkClass
**********/
SELECT 
    num_violated_rows, 
    CASE 
        WHEN denominator.num_rows = 0 THEN 0 
        ELSE 1.0*num_violated_rows/denominator.num_rows 
    END AS pct_violated_rows, 
    denominator.num_rows AS num_denominator_rows
FROM (
    SELECT 
        COUNT(violated_rows.violating_field) AS num_violated_rows
    FROM (
        /*violatedRowsBegin*/
        SELECT 
            '@cdmTableName.@cdmFieldName' AS violating_field, 
            cdmTable.* 
        FROM @schema.@cdmTableName cdmTable
            LEFT JOIN @vocabDatabaseSchema.concept co
                ON cdmTable.@cdmFieldName = co.concept_id
        WHERE co.concept_id != 0 
            AND (co.concept_class_id != '@fkClass') 
        /*violatedRowsEnd*/
    ) violated_rows
) violated_row_count,
( 
    SELECT 
        COUNT(*) AS num_rows
    FROM @schema.@cdmTableName cdmTable
) denominator
;


-- ---- sql_server/field_fk_domain.sql ----
/*********
FIELD_FK_DOMAIN
Check that all standard concept IDs belong to the appropriate domain for a given table and field.
Parameters used in this template:
schema = @schema
vocabDatabaseSchema = @vocabDatabaseSchema
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
fkDomain = @fkDomain
**********/
SELECT 
    num_violated_rows, 
    CASE
        WHEN denominator.num_rows = 0 THEN 0 
        ELSE 1.0*num_violated_rows/denominator.num_rows 
    END AS pct_violated_rows, 
    denominator.num_rows AS num_denominator_rows
FROM (
    SELECT 
        COUNT(violated_rows.violating_field) AS num_violated_rows
    FROM (
        /*violatedRowsBegin*/
        SELECT 
            '@cdmTableName.@cdmFieldName' AS violating_field, 
            cdmTable.* 
        FROM @schema.@cdmTableName cdmTable
            LEFT JOIN @vocabDatabaseSchema.concept co
            ON cdmTable.@cdmFieldName = co.concept_id
        WHERE co.concept_id != 0 
            AND co.domain_id NOT IN ('@fkDomain')
        /*violatedRowsEnd*/
    ) violated_rows
) violated_row_count,
( 
    SELECT 
        COUNT(*) AS num_rows
    FROM @schema.@cdmTableName cdmTable
) denominator
;


-- ---- sql_server/field_is_not_nullable.sql ----
/*********
FIELD_IS_REQUIRED
Check that values in fields where isRequired == TRUE are non-null
Parameters used in this template:
schema = @schema
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
**********/
SELECT 
    num_violated_rows, 
    CASE 
        WHEN denominator.num_rows = 0 THEN 0 
        ELSE 1.0*num_violated_rows/denominator.num_rows
    END AS pct_violated_rows, 
    denominator.num_rows AS num_denominator_rows
FROM (
    SELECT 
        COUNT(violated_rows.violating_field) AS num_violated_rows
    FROM (
        /*violatedRowsBegin*/
        SELECT 
            '@cdmTableName.@cdmFieldName' AS violating_field, 
            cdmTable.* 
        FROM @schema.@cdmTableName cdmTable
        WHERE cdmTable.@cdmFieldName IS NULL
        /*violatedRowsEnd*/
    ) violated_rows
) violated_row_count,
( 
    SELECT 
        COUNT(*) AS num_rows
    FROM @schema.@cdmTableName cdmTable
) denominator
;


-- ---- sql_server/field_is_primary_key.sql ----
/*********
FIELD_IS_PRIMARY_KEY
Primary Key - verify that values in fields where isPrimaryKey == Yes are unique
Parameters used in this template:
schema = @schema
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
**********/
SELECT 
    num_violated_rows, 
    CASE 
        WHEN denominator.num_rows = 0 THEN 0 
        ELSE 1.0*num_violated_rows/denominator.num_rows 
    END AS pct_violated_rows, 
    denominator.num_rows AS num_denominator_rows
FROM
(
    SELECT 
        COUNT(violated_rows.violating_field) AS num_violated_rows
    FROM
    (
        /*violatedRowsBegin*/
        SELECT 
            '@cdmTableName.@cdmFieldName' AS violating_field, 
            cdmTable.* 
        FROM @schema.@cdmTableName cdmTable
        WHERE cdmTable.@cdmFieldName IN ( 
            SELECT 
                @cdmFieldName 
            FROM @schema.@cdmTableName
            GROUP BY @cdmFieldName
            HAVING COUNT(*) > 1 
        )
        /*violatedRowsEnd*/
    ) violated_rows
) violated_row_count,
( 
    SELECT 
        COUNT(*) AS num_rows
    FROM @schema.@cdmTableName cdmTable
) denominator
;


-- ---- sql_server/field_is_standard_valid_concept.sql ----
/*********
FIELD_IS_STANDARD_VALID_CONCEPT
all standard concept id fields are standard and valid
Parameters used in this template:
schema = @schema
vocabDatabaseSchema = @vocabDatabaseSchema
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
**********/
SELECT 
	num_violated_rows, 
	CASE 
		WHEN denominator.num_rows = 0 THEN 0 
		ELSE 1.0*num_violated_rows/denominator.num_rows 
	END AS pct_violated_rows, 
    denominator.num_rows AS num_denominator_rows
FROM
(
	SELECT 
		COUNT(violated_rows.violating_field) AS num_violated_rows
	FROM
	(
		/*violatedRowsBegin*/
		SELECT 
			'@cdmTableName.@cdmFieldName' AS violating_field, 
			cdmTable.* 
		FROM @schema.@cdmTableName cdmTable
	  	JOIN @vocabDatabaseSchema.concept co 
	  	    ON cdmTable.@cdmFieldName = co.concept_id
		WHERE co.concept_id != 0 
			AND (
				co.standard_concept != 'S' 
				OR co.invalid_reason IS NOT NULL
				OR co.standard_concept IS NULL
			)
		/*violatedRowsEnd*/
  ) violated_rows
) violated_row_count,
( 
	SELECT 
		COUNT(*) AS num_rows
	FROM @schema.@cdmTableName cdmTable
	WHERE cdmTable.@cdmFieldName IS NOT NULL
) denominator
;


-- ---- sql_server/field_measure_value_completeness.sql ----
/*********
MEASURE_VALUE_COMPLETENESS
Computing number of null values and the proportion to total records per field
Parameters used in this template:
schema = @schema
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
**********/
SELECT 
	num_violated_rows, 
	CASE 
		WHEN denominator.num_rows = 0 THEN 0 
		ELSE 1.0*num_violated_rows/denominator.num_rows 
	END AS pct_violated_rows, 
    denominator.num_rows AS num_denominator_rows
FROM
(
	SELECT 
		COUNT(violated_rows.violating_field) AS num_violated_rows
	FROM
	(
		/*violatedRowsBegin*/
		SELECT 
			'@cdmTableName.@cdmFieldName' AS violating_field, 
			cdmTable.* 
		FROM @schema.@cdmTableName cdmTable
		WHERE cdmTable.@cdmFieldName IS NULL
		/*violatedRowsEnd*/
	) violated_rows
) violated_row_count,
( 
	SELECT 
		COUNT(*) AS num_rows
	FROM @schema.@cdmTableName cdmTable
) denominator
;


-- ---- sql_server/field_plausible_after_birth.sql ----
/*********
PLAUSIBLE_AFTER_BIRTH
Checks that all events happen after birth (PLAUSIBLE_AFTER_BIRTH == Yes)
Birthdate is either birth_datetime or composed from year_of_birth, month_of_birth, day_of_birth (taking 1st month/1st day if missing).
Denominator is number of events with a non-null date.
Parameters used in this template:
schema = @schema
cdmDatabaseSchema = cdm
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
**********/
SELECT 
    num_violated_rows, 
    CASE 
        WHEN denominator.num_rows = 0 THEN 0 
        ELSE 1.0*num_violated_rows/denominator.num_rows 
    END AS pct_violated_rows, 
    denominator.num_rows AS num_denominator_rows
FROM
(
    SELECT 
        COUNT(violated_rows.violating_field) AS num_violated_rows
    FROM
    (
        /*violatedRowsBegin*/
        SELECT 
            '@cdmTableName.@cdmFieldName' AS violating_field, 
            cdmTable.*
        FROM @schema.@cdmTableName cdmTable
        JOIN cdm.person p 
            ON cdmTable.person_id = p.person_id
        WHERE cdmTable.@cdmFieldName IS NOT NULL AND 
            CAST(cdmTable.@cdmFieldName AS DATE) < COALESCE(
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
        /*violatedRowsEnd*/
    ) violated_rows
) violated_row_count,
(
    SELECT 
        COUNT(*) AS num_rows
    FROM @schema.@cdmTableName cdmTable
    WHERE cdmTable.@cdmFieldName IS NOT NULL
) denominator
;


-- ---- sql_server/field_plausible_before_death.sql ----
/*********
PLAUSIBLE_BEFORE_DEATH
Checks for events that occur more than 60 days after death (PLAUSIBLE_BEFORE_DEATH == Yes).
Denominator is number of events with a non-null date, of persons who died.
Parameters used in this template:
schema = @schema
cdmDatabaseSchema = cdm
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
**********/
SELECT 
    num_violated_rows, 
    CASE 
        WHEN denominator.num_rows = 0 THEN 0 
        ELSE 1.0*num_violated_rows/denominator.num_rows 
    END AS pct_violated_rows, 
    denominator.num_rows AS num_denominator_rows
FROM
(
    SELECT 
        COUNT(violated_rows.violating_field) AS num_violated_rows
    FROM
    (
        /*violatedRowsBegin*/
        SELECT 
            '@cdmTableName.@cdmFieldName' AS violating_field, 
            cdmTable.*
        FROM @schema.@cdmTableName cdmTable
        JOIN cdm.death de 
            ON cdmTable.person_id = de.person_id
        WHERE cdmTable.@cdmFieldName IS NOT NULL 
            AND CAST(cdmTable.@cdmFieldName AS DATE) > (de.death_date + 60*INTERVAL'1 day')
        /*violatedRowsEnd*/
    ) violated_rows
) violated_row_count,
(
    SELECT 
        COUNT(*) AS num_rows
    FROM @schema.@cdmTableName cdmTable
    JOIN cdm.death
        ON death.person_id = cdmTable.person_id
    WHERE cdmTable.@cdmFieldName IS NOT NULL
) denominator
;


-- ---- sql_server/field_plausible_during_life.sql ----
/*********
PLAUSIBLE_DURING_LIFE
get number of events that occur after death event (PLAUSIBLE_DURING_LIFE == Yes)
Parameters used in this template:
schema = @schema
cdmDatabaseSchema = cdm
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
**********/
SELECT 
    num_violated_rows, 
    CASE 
        WHEN denominator.num_rows = 0 THEN 0 
        ELSE 1.0*num_violated_rows/denominator.num_rows 
    END AS pct_violated_rows, 
    denominator.num_rows AS num_denominator_rows
FROM
(
    SELECT 
        COUNT(violated_rows.violating_field) AS num_violated_rows
    FROM
    (
        /*violatedRowsBegin*/
        SELECT 
            '@cdmTableName.@cdmFieldName' AS violating_field, 
            cdmTable.*
        FROM @schema.@cdmTableName cdmTable
        JOIN cdm.death de 
            ON cdmTable.person_id = de.person_id
        WHERE CAST(cdmTable.@cdmFieldName AS DATE) > (CAST(de.death_date AS DATE) + 60*INTERVAL'1 day')
        /*violatedRowsEnd*/
    ) violated_rows
) violated_row_count,
(
    SELECT 
        COUNT(*) AS num_rows
    FROM @schema.@cdmTableName cdmTable
    WHERE person_id IN
        (SELECT 
            person_id 
        FROM cdm.death)
) denominator
;


-- ---- sql_server/field_plausible_start_before_end.sql ----
/*********
PLAUSIBLE_START_BEFORE_END
Checks that all start dates are before their corresponding end dates (PLAUSIBLE_START_BEFORE_END == Yes).
@cdmFieldName is the start date and @plausibleStartBeforeEndFieldName is the end date.
Parameters used in this template:
schema = @schema
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
plausibleStartBeforeEndFieldName = @plausibleStartBeforeEndFieldName
**********/
SELECT 
    num_violated_rows, 
    CASE 
        WHEN denominator.num_rows = 0 THEN 0 
        ELSE 1.0*num_violated_rows/denominator.num_rows 
    END AS pct_violated_rows, 
    denominator.num_rows AS num_denominator_rows
FROM
(
    SELECT 
        COUNT(violated_rows.violating_field) AS num_violated_rows
    FROM
    (
        /*violatedRowsBegin*/
        SELECT 
            '@cdmTableName.@cdmFieldName' AS violating_field, 
            cdmTable.*
        FROM @schema.@cdmTableName cdmTable
        WHERE cdmTable.@cdmFieldName IS NOT NULL 
            AND cdmTable.@plausibleStartBeforeEndFieldName IS NOT NULL 
            AND CAST(cdmTable.@cdmFieldName AS DATE) > CAST(cdmTable.@plausibleStartBeforeEndFieldName AS DATE)
        /*violatedRowsEnd*/
    ) violated_rows
) violated_row_count,
(
    SELECT 
        COUNT(*) AS num_rows
    FROM @schema.@cdmTableName cdmTable
    WHERE cdmTable.@cdmFieldName IS NOT NULL 
        AND cdmTable.@plausibleStartBeforeEndFieldName IS NOT NULL
) denominator
;


-- ---- sql_server/field_plausible_temporal_after.sql ----
/*********
PLAUSIBLE_TEMPORAL_AFTER
get number of records and the proportion to total number of eligible records with datetimes that do not occur on or after their corresponding datetimes
Parameters used in this template:
schema = @schema
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
plausibleTemporalAfterTableName = @plausibleTemporalAfterTableName
plausibleTemporalAfterFieldName = @plausibleTemporalAfterFieldName
**********/
SELECT 
	num_violated_rows, 
	CASE 
		WHEN denominator.num_rows = 0 THEN 0 
		ELSE 1.0*num_violated_rows/denominator.num_rows 
	END AS pct_violated_rows, 
  	denominator.num_rows AS num_denominator_rows
FROM
(
	SELECT 
		COUNT(violated_rows.violating_field) AS num_violated_rows
	FROM
	(
		/*violatedRowsBegin*/
		SELECT 
			'@cdmTableName.@cdmFieldName' AS violating_field, 
			cdmTable.*
    	FROM @schema.@cdmTableName cdmTable
				JOIN @schema.@plausibleTemporalAfterTableName plausibleTable 
                    ON cdmTable.person_id = plausibleTable.person_id
    WHERE 
			CAST(cdmTable.@plausibleTemporalAfterFieldName AS DATE)
		 > CAST(cdmTable.@cdmFieldName AS DATE)
		/*violatedRowsEnd*/
	) violated_rows
) violated_row_count,
(
	SELECT 
		COUNT(*) AS num_rows
	FROM @schema.@cdmTableName cdmTable
) denominator
;


-- ---- sql_server/field_plausible_value_high.sql ----
/*********
PLAUSIBLE_VALUE_HIGH
get number of records and the proportion to total number of eligible records that exceed this threshold
Parameters used in this template:
schema = @schema
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
plausibleValueHigh = @plausibleValueHigh
**********/
SELECT 
	num_violated_rows, 
	CASE 
		WHEN denominator.num_rows = 0 THEN 0 
		ELSE 1.0*num_violated_rows/denominator.num_rows 
	END AS pct_violated_rows, 
  	denominator.num_rows AS num_denominator_rows
FROM
(
	SELECT 
		COUNT(violated_rows.violating_field) AS num_violated_rows
	FROM
	(
		/*violatedRowsBegin*/
		SELECT 
            '@cdmTableName.@cdmFieldName' AS violating_field, 
		    cdmTable.*
    	FROM @schema.@cdmTableName cdmTable
      	    WHERE cdmTable.@cdmFieldName > @plausibleValueHigh
		/*violatedRowsEnd*/
	) violated_rows
) violated_row_count,
(
	SELECT 
		COUNT(*) AS num_rows
	FROM @schema.@cdmTableName cdmTable
  	WHERE @cdmFieldName IS NOT NULL
) denominator
;


-- ---- sql_server/field_plausible_value_low.sql ----
/*********
PLAUSIBLE_VALUE_LOW
get number of records and the proportion to total number of eligible records that fall below this threshold
Parameters used in this template:
schema = @schema
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
plausibleValueLow = @plausibleValueLow
**********/
SELECT num_violated_rows,
    CASE
        WHEN denominator.num_rows = 0 THEN 0 
        ELSE 1.0*num_violated_rows/denominator.num_rows
    END AS pct_violated_rows,
    denominator.num_rows AS num_denominator_rows
FROM (
    SELECT 
        COUNT(violated_rows.violating_field) AS num_violated_rows
    FROM (
        /*violatedRowsBegin*/
        SELECT 
            '@cdmTableName.@cdmFieldName' AS violating_field, 
            cdmTable.*
        FROM @schema.@cdmTableName cdmTable
            WHERE cdmTable.@cdmFieldName < @plausibleValueLow
        /*violatedRowsEnd*/
    ) violated_rows
) violated_row_count,
(
    SELECT 
        COUNT(*) AS num_rows
    FROM @schema.@cdmTableName cdmTable
    WHERE @cdmFieldName IS NOT NULL
) denominator
;


-- ---- sql_server/field_source_value_completeness.sql ----
/*********
SOURCE_VALUE_COMPLETENESS
number of source values with 0 standard concept / number of distinct source values
Parameters used in this template:
cdmDatabaseSchema = cdm
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
standardConceptFieldName = @standardConceptFieldName
**********/
SELECT num_violated_rows,
    CASE
        WHEN denominator.num_rows = 0 THEN 0 
        ELSE 1.0*num_violated_rows/denominator.num_rows
    END AS pct_violated_rows,
    denominator.num_rows AS num_denominator_rows
FROM (
    SELECT 
        COUNT(violated_rows.violating_field) AS num_violated_rows
    FROM (
        /*violatedRowsBegin*/
        SELECT DISTINCT 
            '@cdmTableName.@cdmFieldName' AS violating_field, 
            cdmTable.@cdmFieldName
        FROM cdm.@cdmTableName cdmTable
        WHERE cdmTable.@standardConceptFieldName = 0
        /*violatedRowsEnd*/
    ) violated_rows
) violated_row_count,
(
    SELECT 
        COUNT(DISTINCT cdmTable.@cdmFieldName) + COUNT(DISTINCT CASE WHEN cdmTable.@cdmFieldName IS NULL THEN 1 END) AS num_rows
    FROM cdm.@cdmTableName cdmTable
) denominator
;


-- ---- sql_server/field_within_visit_dates.sql ----
/*********
FIELD LEVEL check:
WITHIN_VISIT_DATES - find events that occur one week before the corresponding visit_start_date or one week after the corresponding visit_end_date
Parameters used in this template:
cdmDatabaseSchema = cdm
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
**********/
SELECT num_violated_rows,
    CASE
        WHEN denominator.num_rows = 0 THEN 0 
        ELSE 1.0*num_violated_rows/denominator.num_rows
    END AS pct_violated_rows,
    denominator.num_rows AS num_denominator_rows
FROM (
    SELECT 
        COUNT(violated_rows.violating_field) AS num_violated_rows
    FROM (
        /*violatedRowsBegin*/
        SELECT 
            '@cdmTableName.@cdmFieldName' AS violating_field, 
            cdmTable.*
        FROM cdm.@cdmTableName cdmTable
        JOIN cdm.visit_occurrence vo
            ON cdmTable.visit_occurrence_id = vo.visit_occurrence_id
        WHERE cdmTable.@cdmFieldName < (vo.visit_start_date + -7*INTERVAL'1 day')
            OR cdmTable.@cdmFieldName > (vo.visit_end_date + 7*INTERVAL'1 day')
        /*violatedRowsEnd*/
    ) violated_rows
) violated_row_count,
(
    SELECT 
        COUNT(*) AS num_rows
    FROM cdm.@cdmTableName cdmTable
    JOIN cdm.visit_occurrence vo
        ON cdmTable.visit_occurrence_id = vo.visit_occurrence_id
) denominator
;


-- ---- sql_server/is_foreign_key.sql ----
/*********
IS_FOREIGN_KEY
Foreign key check.
Parameters used in this template:
schema = @schema
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
fkTableName = @fkTableName
fkFieldName = @fkFieldName
**********/
SELECT num_violated_rows,
    CASE
        WHEN denominator.num_rows = 0 THEN 0 
        ELSE 1.0*num_violated_rows/denominator.num_rows
    END AS pct_violated_rows,
    denominator.num_rows AS num_denominator_rows
FROM (
    SELECT 
        COUNT(violated_rows.violating_field) AS num_violated_rows
    FROM (
        /*violatedRowsBegin*/
        SELECT 
            '@cdmTableName.@cdmFieldName' AS violating_field, 
            cdmTable.*
        FROM @schema.@cdmTableName cdmTable
            LEFT JOIN 
                ON cdmTable.@cdmFieldName = fkTable.@fkFieldName
        WHERE fkTable.@fkFieldName IS NULL 
            AND cdmTable.@cdmFieldName IS NOT NULL
        /*violatedRowsEnd*/
    ) violated_rows
) violated_row_count,
(
    SELECT 
        COUNT(*) AS num_rows
    FROM @schema.@cdmTableName cdmTable
) denominator
;


-- ---- sql_server/result_dataframe_ddl.sql ----
--DDL to create dqdashboard_results table.
DROP TABLE IF EXISTS @tableName;
CREATE TABLE @tableName
(
  num_violated_rows     BIGINT,
  pct_violated_rows     NUMERIC,
  num_denominator_rows  BIGINT,
  execution_time        VARCHAR(255),
  query_text            VARCHAR(8000),
  check_name            VARCHAR(255),
  check_level           VARCHAR(255),
  check_description     VARCHAR(8000),
  cdm_table_name        VARCHAR(255),
  cdm_field_name        VARCHAR(255),
  concept_id            VARCHAR(255),
  unit_concept_id       VARCHAR(255),
  sql_file              VARCHAR(255),
  category              VARCHAR(255),
  subcategory           VARCHAR(255),
  context               VARCHAR(255),
  warning               VARCHAR(255),
  error                 VARCHAR(8000),
  checkid               VARCHAR(1024),
  is_error              INTEGER,
  not_applicable        INTEGER,
  failed                INTEGER,
  passed                INTEGER,
  not_applicable_reason VARCHAR(8000),
  threshold_value       INTEGER,
  notes_value           VARCHAR(8000)
);


-- ---- sql_server/table_cdm_table.sql ----
/*********
CDM_TABLE
Verify the table exists.
Parameters used in this template:
schema = @schema
cdmTableName = @cdmTableName
**********/
SELECT 
    num_violated_rows, 
    CASE 
        WHEN denominator.num_rows = 0 THEN 0 
        ELSE 1.0*num_violated_rows/denominator.num_rows 
    END AS pct_violated_rows, 
    denominator.num_rows AS num_denominator_rows
FROM
(
    SELECT 
        num_violated_rows 
    FROM
    (
        SELECT
            CASE 
                WHEN COUNT(*) = 0 THEN 0
                ELSE 0
            END AS num_violated_rows
        FROM @schema.@cdmTableName cdmTable
    ) violated_rows
) violated_row_count,
( 
    SELECT 1 AS num_rows
) denominator
;


-- ---- sql_server/table_concept_completeness.sql ----
/*********
Table Level:  
MEASURE_CONCEPT_COMPLETENESS
Determine what #/% of records have at least one our source_concept or standard_concept record populated with value>0
Parameters used in this template:
cdmDatabaseSchema = cdm
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
cdmSourceFieldName = @cdmSourceFieldName
**********/
SELECT 
	num_violated_rows, 
	CASE 
		WHEN denominator.num_rows = 0 THEN 0 
		ELSE 1.0*num_violated_rows/denominator.num_rows 
	END AS pct_violated_rows, 
    denominator.num_rows AS num_denominator_rows
FROM
(
	SELECT 
		COUNT(*) AS num_violated_rows
	FROM
	(
		/*violatedRowsBegin*/
		SELECT 
			cdmTable.* 
		FROM cdm.@cdmTableName cdmTable
		WHERE (cdmTable.@cdmFieldName = 0 OR cdmTable.@cdmFieldName IS NULL)
			AND (cdmTable.@cdmSourceFieldName = 0 OR cdmTable.@cdmSourceFieldName IS NULL)
		/*violatedRowsEnd*/
	) violated_rows
) violated_row_count,
( 
	SELECT 
        COUNT(*) AS num_rows
	FROM cdm.@cdmTableName cdmTable
) denominator
;


-- ---- sql_server/table_condition_era_completeness.sql ----
/*********
Table Level:  
MEASURE_CONDITION_ERA_COMPLETENESS
Determine what #/% of persons have condition_era built successfully 
for persons in condition_occurrence table
Parameters used in this template:
cdmTableName = @cdmTableName
**********/
SELECT 
	num_violated_rows, 
	CASE 
		WHEN denominator.num_rows = 0 THEN 0 
		ELSE 1.0*num_violated_rows/denominator.num_rows 
	END AS pct_violated_rows, 
    denominator.num_rows AS num_denominator_rows
FROM
(
	SELECT 
		COUNT(violated_rows.person_id) AS num_violated_rows
	FROM
	(
		/*violatedRowsBegin*/
		SELECT DISTINCT 
		    co.person_id
		FROM cdm.condition_occurrence co
		LEFT JOIN cdm.@cdmTableName cdmTable 
		    ON co.person_id = cdmTable.person_id
  	    WHERE cdmTable.person_id IS NULL
  	    AND co.condition_concept_id != 0
		/*violatedRowsEnd*/
	) violated_rows
) violated_row_count,
( 
	SELECT 
		COUNT(DISTINCT person_id) AS num_rows
	FROM cdm.condition_occurrence co
    WHERE co.condition_concept_id != 0
) denominator
;


-- ---- sql_server/table_observation_period_overlap.sql ----
/*********
Table Level:  
MEASURE_OBSERVATION_PERIOD_OVERLAP
Determine what #/% of persons have overlapping or back-to-back observation periods
Parameters used in this template:
schema = @schema
cdmTableName = @cdmTableName
**********/
SELECT 
	num_violated_rows, 
	CASE 
		WHEN denominator.num_rows = 0 THEN 0 
		ELSE 1.0*num_violated_rows/denominator.num_rows 
	END AS pct_violated_rows, 
    denominator.num_rows AS num_denominator_rows
FROM
(
	SELECT 
		COUNT(violated_rows.person_id) AS num_violated_rows
	FROM
	(
		/*violatedRowsBegin*/
		SELECT DISTINCT
			cdmTable.person_id 
		FROM cdm.observation_period cdmTable
		JOIN cdm.observation_period cdmTable2 
		    ON cdmTable.person_id = cdmTable2.person_id
		    AND cdmTable.observation_period_id != cdmTable2.observation_period_id
		WHERE (cdmTable.observation_period_start_date <= cdmTable2.observation_period_end_date 
		    AND cdmTable.observation_period_end_date >= cdmTable2.observation_period_start_date)
		    OR ((cdmTable.observation_period_end_date + 1*INTERVAL'1 day') = cdmTable2.observation_period_start_date)
		    OR ((cdmTable2.observation_period_end_date + 1*INTERVAL'1 day') = cdmTable.observation_period_start_date)
		/*violatedRowsEnd*/
	) violated_rows
) violated_row_count,
( 
	SELECT 
		COUNT(DISTINCT cdmTable.person_id) AS num_rows
	FROM cdm.observation_period cdmTable
) denominator
;


-- ---- sql_server/table_person_completeness.sql ----
/*********
Table Level:  
MEASURE_PERSON_COMPLETENESS
Determine what #/% of persons have at least one record in the cdmTable
Parameters used in this template:
schema = @schema
cdmTableName = @cdmTableName
**********/
SELECT 
	num_violated_rows, 
	CASE 
		WHEN denominator.num_rows = 0 THEN 0 
		ELSE 1.0*num_violated_rows/denominator.num_rows 
	END AS pct_violated_rows, 
    denominator.num_rows AS num_denominator_rows
FROM
(
	SELECT 
		COUNT(violated_rows.person_id) AS num_violated_rows
	FROM
	(
		/*violatedRowsBegin*/
		SELECT 
			cdmTable.* 
		FROM cdm.person cdmTable
			LEFT JOIN @schema.@cdmTableName cdmTable2 
			    ON cdmTable.person_id = cdmTable2.person_id
		WHERE cdmTable2.person_id IS NULL
		/*violatedRowsEnd*/
	) violated_rows
) violated_row_count,
( 
	SELECT 
		COUNT(*) AS num_rows
	FROM cdm.person cdmTable
) denominator
;


-- ---- sql_server/sqlOnly/cte_sql_for_results_table.sql ----
/*********
SQL to create query for insertion into results table. These may be unioned together prior to insert.
Note that this does not include information about SQL errors or performance.
**********/
SELECT 
  cte.num_violated_rows
  ,cte.pct_violated_rows
  ,cte.num_denominator_rows
  ,'' as execution_time
  ,'' as query_text
  ,'@checkName' as check_name
  ,'@checkLevel' as check_level
  ,'@renderedCheckDescription' as check_description
  ,'@cdmTableName' as cdm_table_name
  ,'@cdmFieldName' as cdm_field_name
  ,'@conceptId' as concept_id
  ,'@unitConceptId' as unit_concept_id
  ,'@sqlFile' as sql_file
  ,'@category' as category
  ,'@subcategory' as subcategory
  ,'@context' as context
  ,'' as warning
  ,'' as error
  ,'@checkId' as checkid
  ,0 as is_error
  ,0 as not_applicable
  ,CASE WHEN (cte.pct_violated_rows * 100) > @thresholdValue THEN 1 ELSE 0 END as failed
  ,CASE WHEN (cte.pct_violated_rows * 100) <= @thresholdValue THEN 1 ELSE 0 END as passed
  ,NULL as not_applicable_reason
  ,@thresholdValue as threshold_value
  ,NULL as notes_value
FROM (
  @queryText
) cte


-- ---- sql_server/sqlOnly/insert_ctes_into_result_table.sql ----
/*********
SQL to insert individual DQD results directly into output table, rather than waiting until collecting all results.
Note that this  does not include information about SQL errors or performance
**********/
WITH cte_all AS (
  @queryText
)
INSERT INTO results.@tableName
SELECT *
FROM cte_all
;


