-- Combined FeatureExtraction SQL (33 files from output/rendered_pg/FeatureExtraction/inst/sql)

-- ---- sql_server/CareSite.sql ----
-- Feature construction
CREATE TEMP TABLE cov
AS
SELECT
CAST(care_site_id AS BIGINT) * 1000 + 1 AS covariate_id,
	row_id,
	1 AS covariate_value 
FROM
(
	SELECT cohort.cohort_definition_id,
		cohort.row_id AS row_id,
		CASE 
			WHEN visit_detail.care_site_id IS NOT NULL THEN visit_detail.care_site_id
			WHEN visit_occurrence.care_site_id IS NOT NULL THEN visit_occurrence.care_site_id
			ELSE person.care_site_id
		END AS care_site_id,
		ROW_NUMBER() OVER (PARTITION BY cohort_definition_id, cohort.row_id ORDER BY visit_detail.visit_detail_end_date,  visit_occurrence.visit_end_date) AS rn
	FROM cohort cohort
	INNER JOIN cdm.person
		ON cohort.subject_id = person.person_id
	LEFT JOIN cdm.visit_occurrence
		ON cohort.subject_id = visit_occurrence.person_id	
			AND visit_occurrence.visit_start_date <= cohort.cohort_start_date
			AND visit_occurrence.visit_end_date >= cohort.cohort_start_date
	LEFT JOIN cdm.visit_detail
		ON cohort.subject_id = visit_detail.person_id	
			AND visit_detail.visit_detail_start_date <= cohort.cohort_start_date
			AND visit_detail.visit_detail_end_date >= cohort.cohort_start_date
	WHERE NOT (person.care_site_id IS NULL 
		AND visit_occurrence.care_site_id IS NULL 
		AND visit_detail.care_site_id IS NULL
	)
	) care_site
WHERE rn = 1
	AND CAST(care_site_id AS BIGINT) * 1000 + 1 IN (SELECT id FROM FALSE)	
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
	CAST(CONCAT('care site ID = ', CAST((covariate_id - 1) / 1000 AS INT)) AS VARCHAR(512)) AS covariate_name,
	1 AS analysis_id,
	0 AS concept_id
FROM (
	SELECT DISTINCT covariate_id
	FROM cov
	) t1;
INSERT INTO analysis_ref (
	analysis_id,
	analysis_name,
	domain_id,
	start_day,
	end_day,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	CAST(NULL AS INT) AS start_day,
	CAST(NULL AS INT) AS end_day,
	CAST('Y' AS VARCHAR(1)) AS is_binary,
	CAST(NULL AS VARCHAR(1)) AS missing_means_zero;


-- ---- sql_server/Chads2.sql ----
DROP TABLE IF EXISTS chads2_concepts;
CREATE TEMP TABLE chads2_concepts  (diag_category_id INT,
	concept_id INT
	);
DROP TABLE IF EXISTS chads2_scoring;
CREATE TEMP TABLE chads2_scoring  (diag_category_id INT,
	diag_category_name VARCHAR(255),
	weight INT
	);
--Congestive heart failure
INSERT INTO chads2_scoring (
	diag_category_id,
	diag_category_name,
	weight
	)
VALUES (
	1,
	'Congestive heart failure',
	1
	);
INSERT INTO chads2_concepts (
	diag_category_id,
	concept_id
	)
SELECT 1,
	descendant_concept_id
FROM cdm.concept_ancestor
WHERE ancestor_concept_id IN (316139);
--Hypertension
INSERT INTO chads2_scoring (
	diag_category_id,
	diag_category_name,
	weight
	)
VALUES (
	2,
	'Hypertension',
	1
	);
INSERT INTO chads2_concepts (
	diag_category_id,
	concept_id
	)
SELECT 2,
	descendant_concept_id
FROM cdm.concept_ancestor
WHERE ancestor_concept_id IN (316866);
--Diabetes
INSERT INTO chads2_scoring (
	diag_category_id,
	diag_category_name,
	weight
	)
VALUES (
	4,
	'Diabetes',
	1
	);
INSERT INTO chads2_concepts (
	diag_category_id,
	concept_id
	)
SELECT 4,
	descendant_concept_id
FROM cdm.concept_ancestor
WHERE ancestor_concept_id IN (201820);
--Stroke
INSERT INTO chads2_scoring (
	diag_category_id,
	diag_category_name,
	weight
	)
VALUES (
	5,
	'Stroke',
	2
	);
INSERT INTO chads2_concepts (
	diag_category_id,
	concept_id
	)
SELECT 5,
	descendant_concept_id
FROM cdm.concept_ancestor
WHERE ancestor_concept_id IN (381591, 434056);
-- Feature construction
CREATE TEMP TABLE cov
AS
SELECT
CAST(1000 + 1 AS BIGINT) AS covariate_id,
	row_id,
	SUM(weight) AS covariate_value
FROM
(
	SELECT DISTINCT chads2_scoring.diag_category_id,
		chads2_scoring.weight,
		cohort.row_id AS row_id
	FROM cohort cohort
	INNER JOIN cdm.condition_era
		ON cohort.subject_id = condition_era.person_id
	INNER JOIN chads2_concepts chads2_concepts
		ON condition_era.condition_concept_id = chads2_concepts.concept_id
	INNER JOIN chads2_scoring chads2_scoring
		ON chads2_concepts.diag_category_id = chads2_scoring.diag_category_id
	WHERE condition_era_start_date <= (cohort.cohort_start_date + 0*INTERVAL'1 day')
	UNION
	SELECT 3 AS diag_category_id,
		CASE WHEN (EXTRACT(YEAR FROM cohort_start_date) - year_of_birth) >= 75 THEN 1 ELSE 0 END AS weight,
		cohort.row_id AS row_id
	FROM cohort cohort
	INNER JOIN cdm.person
		ON cohort.subject_id = person.person_id
	) temp
GROUP BY row_id
;
ANALYZE cov
;
TRUNCATE TABLE chads2_concepts;
DROP TABLE chads2_concepts;
TRUNCATE TABLE chads2_scoring;
DROP TABLE chads2_scoring;
-- Reference construction
INSERT INTO cov_ref (
	covariate_id,
	covariate_name,
	analysis_id,
	concept_id
	)
SELECT covariate_id,
	CAST('CHADS2' AS VARCHAR(512)) AS covariate_name,
	1 AS analysis_id,
	0 AS concept_id
FROM (
	SELECT DISTINCT covariate_id
	FROM cov
	) t1;
INSERT INTO analysis_ref (
	analysis_id,
	analysis_name,
	domain_id,
	start_day,
	end_day,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	CAST(NULL AS INT) AS start_day,
	0 AS end_day,
	CAST('N' AS VARCHAR(1)) AS is_binary,
	CAST('Y' AS VARCHAR(1)) AS missing_means_zero;


-- ---- sql_server/Chads2Vasc.sql ----
DROP TABLE IF EXISTS chads2vasc_concepts;
CREATE TEMP TABLE chads2vasc_concepts  (diag_category_id INT,
	concept_id INT
	);
DROP TABLE IF EXISTS chads2vasc_scoring;
CREATE TEMP TABLE chads2vasc_scoring  (diag_category_id INT,
	diag_category_name VARCHAR(255),
	weight INT
	);
-- C: Congestive heart failure
INSERT INTO chads2vasc_scoring (diag_category_id,diag_category_name,weight)
VALUES (1,'Congestive heart failure',1);
INSERT INTO chads2vasc_concepts (
	diag_category_id,
	concept_id
	)
SELECT DISTINCT 1,
	c.concept_id
FROM (
	SELECT concept_id
	FROM cdm.concept
	WHERE concept_id IN (316139, 314378, 318773, 321319)
		AND invalid_reason IS NULL
	UNION
	SELECT descendant_concept_id AS concept_id
	FROM cdm.concept_ancestor
	WHERE ancestor_concept_id IN (316139, 314378)
	) c;
-- H: Hypertension
INSERT INTO chads2vasc_scoring (diag_category_id,diag_category_name,weight)
VALUES (2,'Hypertension',1);
INSERT INTO chads2vasc_concepts (
	diag_category_id,
	concept_id
	)
SELECT DISTINCT 2,
	i.descendant_concept_id
FROM (
	SELECT descendant_concept_id
	FROM cdm.concept_ancestor
	WHERE ancestor_concept_id IN (320128, 442604, 201313)
	) i
LEFT JOIN (
	SELECT descendant_concept_id
	FROM cdm.concept_ancestor
	WHERE ancestor_concept_id IN (197930)
	) e
	ON i.descendant_concept_id = e.descendant_concept_id
WHERE e.descendant_concept_id IS NULL;
-- D: Diabetes
INSERT INTO chads2vasc_scoring (diag_category_id,diag_category_name,weight)
VALUES (4,'Diabetes',1);
INSERT INTO chads2vasc_concepts (
	diag_category_id,
	concept_id
	)
SELECT DISTINCT 4,
	i.descendant_concept_id
FROM (
	SELECT descendant_concept_id
	FROM cdm.concept_ancestor
	WHERE ancestor_concept_id IN (201820, 442793)
	) i
LEFT JOIN (
	SELECT descendant_concept_id
	FROM cdm.concept_ancestor
	WHERE ancestor_concept_id IN (195771, 376112, 4174977, 4058243, 193323, 376979)
	) e
	ON i.descendant_concept_id = e.descendant_concept_id
WHERE e.descendant_concept_id IS NULL;
-- S2: Stroke
INSERT INTO chads2vasc_scoring (diag_category_id,diag_category_name,weight)
VALUES (5,'Stroke',2);
INSERT INTO chads2vasc_concepts (
	diag_category_id,
	concept_id
	)
SELECT DISTINCT 5,
	descendant_concept_id
FROM cdm.concept_ancestor
WHERE ancestor_concept_id IN (4043731, 4110192, 375557, 4108356, 373503, 434656, 433505, 376714, 312337);
-- V: Vascular disease (e.g. peripheral artery disease, myocardial infarction, aortic plaque)
INSERT INTO chads2vasc_scoring (diag_category_id,diag_category_name,weight)
VALUES (6,'Vascular Disease', 1);
INSERT INTO chads2vasc_concepts (diag_category_id,concept_id)
SELECT DISTINCT 6,
	c.concept_id
FROM (
	SELECT concept_id
	FROM cdm.concept
	WHERE concept_id IN (312327,43020432,314962,312939,315288,317309,134380,196438,200138,194393,319047,40486130,317003,4313767,321596,317305,321886,314659,321887,437312,134057)
		AND invalid_reason IS NULL
	UNION
	SELECT descendant_concept_id AS concept_id
	FROM cdm.concept_ancestor
	WHERE ancestor_concept_id IN (312327,43020432,314962,312939,315288,317309,134380,196438,200138,194393,319047,40486130,317003,4313767,321596)
	) c;
-- Feature construction
CREATE TEMP TABLE cov
AS
SELECT
CAST(1000 + 1 AS BIGINT) AS covariate_id,
	row_id,
	SUM(weight) AS covariate_value
FROM
(
	SELECT DISTINCT chads2vasc_scoring.diag_category_id,
		chads2vasc_scoring.weight,
		cohort.row_id AS row_id
	FROM cohort cohort
	INNER JOIN cdm.condition_era condition_era
		ON cohort.subject_id = condition_era.person_id
	INNER JOIN chads2vasc_concepts chads2vasc_concepts
		ON condition_era.condition_concept_id = chads2vasc_concepts.concept_id
	INNER JOIN chads2vasc_scoring chads2vasc_scoring
		ON chads2vasc_concepts.diag_category_id = chads2vasc_scoring.diag_category_id
	WHERE condition_era_start_date <= (cohort.cohort_start_date + 0*INTERVAL'1 day')
	UNION
	SELECT 3 AS diag_category_id,
		CASE WHEN (EXTRACT(YEAR FROM cohort_start_date) - year_of_birth) >= 75 THEN 2 
		     WHEN (EXTRACT(YEAR FROM cohort_start_date) - year_of_birth) >= 65 THEN 1 
			 ELSE 0 END + CASE WHEN	gender_concept_id = 8532 THEN 1 ELSE 0 END AS weight,
		cohort.row_id AS row_id
	FROM cohort cohort
	INNER JOIN cdm.person
		ON cohort.subject_id = person.person_id
	) temp
GROUP BY row_id
;
ANALYZE cov
;
TRUNCATE TABLE chads2vasc_concepts;
DROP TABLE chads2vasc_concepts;
TRUNCATE TABLE chads2vasc_scoring;
DROP TABLE chads2vasc_scoring;
-- Reference construction
INSERT INTO cov_ref (
	covariate_id,
	covariate_name,
	analysis_id,
	concept_id
	)
SELECT covariate_id,
	CAST('CHADS2VASc' AS VARCHAR(512)) AS covariate_name,
	1 AS analysis_id,
	0 AS concept_id
FROM (
	SELECT DISTINCT covariate_id
	FROM cov
	) t1;
INSERT INTO analysis_ref (
	analysis_id,
	analysis_name,
	domain_id,
	start_day,
	end_day,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	CAST(NULL AS INT) AS start_day,
	0 AS end_day,
	CAST('N' AS VARCHAR(1)) AS is_binary,
	CAST('Y' AS VARCHAR(1)) AS missing_means_zero;


-- ---- sql_server/CharlsonIndex.sql ----
DROP TABLE IF EXISTS charlson_concepts;
CREATE TEMP TABLE charlson_concepts  (diag_category_id INT,
	concept_id INT
	);
DROP TABLE IF EXISTS charlson_scoring;
CREATE TEMP TABLE charlson_scoring  (diag_category_id INT,
	diag_category_name VARCHAR(255),
	weight INT
	);
--acute myocardial infarction
INSERT INTO charlson_scoring (
	diag_category_id,
	diag_category_name,
	weight
	)
VALUES (
	1,
	'Myocardial infarction',
	1
	);
INSERT INTO charlson_concepts (
	diag_category_id,
	concept_id
	)
SELECT 1,
	descendant_concept_id
FROM cdm.concept_ancestor
WHERE ancestor_concept_id IN (4329847);
--Congestive heart failure
INSERT INTO charlson_scoring (
	diag_category_id,
	diag_category_name,
	weight
	)
VALUES (
	2,
	'Congestive heart failure',
	1
	);
INSERT INTO charlson_concepts (
	diag_category_id,
	concept_id
	)
SELECT 2,
	descendant_concept_id
FROM cdm.concept_ancestor
WHERE ancestor_concept_id IN (316139);
--Peripheral vascular disease
INSERT INTO charlson_scoring (
	diag_category_id,
	diag_category_name,
	weight
	)
VALUES (
	3,
	'Peripheral vascular disease',
	1
	);
INSERT INTO charlson_concepts (
	diag_category_id,
	concept_id
	)
SELECT 3,
	descendant_concept_id
FROM cdm.concept_ancestor
WHERE ancestor_concept_id IN (321052);
--Cerebrovascular disease
INSERT INTO charlson_scoring (
	diag_category_id,
	diag_category_name,
	weight
	)
VALUES (
	4,
	'Cerebrovascular disease',
	1
	);
INSERT INTO charlson_concepts (
	diag_category_id,
	concept_id
	)
SELECT 4,
	descendant_concept_id
FROM cdm.concept_ancestor
WHERE ancestor_concept_id IN (381591, 434056);
--Dementia
INSERT INTO charlson_scoring (
	diag_category_id,
	diag_category_name,
	weight
	)
VALUES (
	5,
	'Dementia',
	1
	);
INSERT INTO charlson_concepts (
	diag_category_id,
	concept_id
	)
SELECT 5,
	descendant_concept_id
FROM cdm.concept_ancestor
WHERE ancestor_concept_id IN (4182210);
--Chronic pulmonary disease
INSERT INTO charlson_scoring (
	diag_category_id,
	diag_category_name,
	weight
	)
VALUES (
	6,
	'Chronic pulmonary disease',
	1
	);
INSERT INTO charlson_concepts (
	diag_category_id,
	concept_id
	)
SELECT 6,
	descendant_concept_id
FROM cdm.concept_ancestor
WHERE ancestor_concept_id IN (4063381);
--Rheumatologic disease
INSERT INTO charlson_scoring (
	diag_category_id,
	diag_category_name,
	weight
	)
VALUES (
	7,
	'Rheumatologic disease',
	1
	);
INSERT INTO charlson_concepts (
	diag_category_id,
	concept_id
	)
SELECT 7,
	descendant_concept_id
FROM cdm.concept_ancestor
WHERE ancestor_concept_id IN (257628, 134442, 80800, 80809, 256197, 255348);
--Peptic ulcer disease
INSERT INTO charlson_scoring (
	diag_category_id,
	diag_category_name,
	weight
	)
VALUES (
	8,
	'Peptic ulcer disease',
	1
	);
INSERT INTO charlson_concepts (
	diag_category_id,
	concept_id
	)
SELECT 8,
	descendant_concept_id
FROM cdm.concept_ancestor
WHERE ancestor_concept_id IN (4247120);
--Mild liver disease
INSERT INTO charlson_scoring (
	diag_category_id,
	diag_category_name,
	weight
	)
VALUES (
	9,
	'Mild liver disease',
	1
	);
INSERT INTO charlson_concepts (
	diag_category_id,
	concept_id
	)
SELECT 9,
	descendant_concept_id
FROM cdm.concept_ancestor
WHERE ancestor_concept_id IN (4064161, 4212540);
--Diabetes (mild to moderate)
INSERT INTO charlson_scoring (
	diag_category_id,
	diag_category_name,
	weight
	)
VALUES (
	10,
	'Diabetes (mild to moderate)',
	1
	);
INSERT INTO charlson_concepts (
	diag_category_id,
	concept_id
	)
SELECT 10,
	descendant_concept_id
FROM cdm.concept_ancestor
WHERE ancestor_concept_id IN (201820);
--Diabetes with chronic complications
INSERT INTO charlson_scoring (
	diag_category_id,
	diag_category_name,
	weight
	)
VALUES (
	11,
	'Diabetes with chronic complications',
	2
	);
INSERT INTO charlson_concepts (
	diag_category_id,
	concept_id
	)
SELECT 11,
	descendant_concept_id
FROM cdm.concept_ancestor
WHERE ancestor_concept_id IN (443767, 442793);
--Hemoplegia or paralegia
INSERT INTO charlson_scoring (
	diag_category_id,
	diag_category_name,
	weight
	)
VALUES (
	12,
	'Hemoplegia or paralegia',
	2
	);
INSERT INTO charlson_concepts (
	diag_category_id,
	concept_id
	)
SELECT 12,
	descendant_concept_id
FROM cdm.concept_ancestor
WHERE ancestor_concept_id IN (192606, 374022);
--Renal disease
INSERT INTO charlson_scoring (
	diag_category_id,
	diag_category_name,
	weight
	)
VALUES (
	13,
	'Renal disease',
	2
	);
INSERT INTO charlson_concepts (
	diag_category_id,
	concept_id
	)
SELECT 13,
	descendant_concept_id
FROM cdm.concept_ancestor
WHERE ancestor_concept_id IN (4030518);
--Any malignancy
INSERT INTO charlson_scoring (
	diag_category_id,
	diag_category_name,
	weight
	)
VALUES (
	14,
	'Any malignancy',
	2
	);
INSERT INTO charlson_concepts (
	diag_category_id,
	concept_id
	)
SELECT 14,
	descendant_concept_id
FROM cdm.concept_ancestor
WHERE ancestor_concept_id IN (443392);
--Moderate to severe liver disease
INSERT INTO charlson_scoring (
	diag_category_id,
	diag_category_name,
	weight
	)
VALUES (
	15,
	'Moderate to severe liver disease',
	3
	);
INSERT INTO charlson_concepts (
	diag_category_id,
	concept_id
	)
SELECT 15,
	descendant_concept_id
FROM cdm.concept_ancestor
WHERE ancestor_concept_id IN (4245975, 4029488, 192680, 24966);
--Metastatic solid tumor
INSERT INTO charlson_scoring (
	diag_category_id,
	diag_category_name,
	weight
	)
VALUES (
	16,
	'Metastatic solid tumor',
	6
	);
INSERT INTO charlson_concepts (
	diag_category_id,
	concept_id
	)
SELECT 16,
	descendant_concept_id
FROM cdm.concept_ancestor
WHERE ancestor_concept_id IN (432851);
--AIDS
INSERT INTO charlson_scoring (
	diag_category_id,
	diag_category_name,
	weight
	)
VALUES (
	17,
	'AIDS',
	6
	);
INSERT INTO charlson_concepts (
	diag_category_id,
	concept_id
	)
SELECT 17,
	descendant_concept_id
FROM cdm.concept_ancestor
WHERE ancestor_concept_id IN (439727);
-- Feature construction
CREATE TEMP TABLE cov
AS
SELECT
CAST(1000 + 1 AS BIGINT) AS covariate_id,
	row_id,
	SUM(weight) AS covariate_value
FROM
(
	SELECT DISTINCT charlson_scoring.diag_category_id,
		charlson_scoring.weight,
		cohort.row_id AS row_id
	FROM cohort cohort
	INNER JOIN cdm.condition_era condition_era
		ON cohort.subject_id = condition_era.person_id
	INNER JOIN charlson_concepts charlson_concepts
		ON condition_era.condition_concept_id = charlson_concepts.concept_id
	INNER JOIN charlson_scoring charlson_scoring
		ON charlson_concepts.diag_category_id = charlson_scoring.diag_category_id
	WHERE condition_era_start_date <= (cohort.cohort_start_date + 0*INTERVAL'1 day')
	) temp
GROUP BY row_id
;
ANALYZE cov
;
TRUNCATE TABLE charlson_concepts;
DROP TABLE charlson_concepts;
TRUNCATE TABLE charlson_scoring;
DROP TABLE charlson_scoring;
-- Reference construction
INSERT INTO cov_ref (
	covariate_id,
	covariate_name,
	analysis_id,
	concept_id
	)
SELECT covariate_id,
	CAST('Charlson index - Romano adaptation' AS VARCHAR(512)) AS covariate_name,
	1 AS analysis_id,
	0 AS concept_id
FROM (
	SELECT DISTINCT covariate_id
	FROM cov
	) t1;
INSERT INTO analysis_ref (
	analysis_id,
	analysis_name,
	domain_id,
	start_day,
	end_day,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	CAST(NULL AS INT) AS start_day,
	0 AS end_day,
	CAST('N' AS VARCHAR(1)) AS is_binary,
	CAST('Y' AS VARCHAR(1)) AS missing_means_zero;


-- ---- sql_server/CohortBasedBinaryCovariates.sql ----
-- Feature construction
CREATE TEMP TABLE cov
AS
SELECT
CAST(covariate_cohort_id AS BIGINT) * 1000 + 1 AS covariate_id,
	row_id,
	1 AS covariate_value 
FROM
(
	SELECT DISTINCT covariate_cohort.cohort_definition_id AS covariate_cohort_id,
		cohort.row_id AS row_id
	FROM cohort cohort
	INNER JOIN @covariate_cohort_table covariate_cohort
		ON cohort.subject_id = covariate_cohort.subject_id
	INNER JOIN covariate_cohort_ref covariate_cohort_ref
		ON covariate_cohort.cohort_definition_id = CAST(covariate_cohort_ref.cohort_id AS INT)
	WHERE covariate_cohort.cohort_start_date <= (cohort.cohort_start_date + 0*INTERVAL'1 day')
		AND CASE WHEN covariate_cohort.cohort_end_date IS NULL THEN covariate_cohort.cohort_start_date ELSE covariate_cohort.cohort_end_date END >= (cohort.cohort_start_date + -365*INTERVAL'1 day')
		AND CAST(covariate_cohort.cohort_definition_id AS BIGINT) * 1000 + 1 IN (SELECT id FROM FALSE)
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
	CAST(CONCAT('cohort during day -365 through 0 days relative to index: ', cohort_name) AS VARCHAR(512)) AS covariate_name,
	1 AS analysis_id,
	0 AS concept_id
FROM (
	SELECT DISTINCT covariate_id
	FROM cov
	) t1
LEFT JOIN covariate_cohort_ref
	ON CAST(cohort_id AS INT) = CAST((covariate_id - 1) / 1000 AS INT);
INSERT INTO analysis_ref (
	analysis_id,
	analysis_name,
	domain_id,
	start_day,
	end_day,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('cohort' AS VARCHAR(20)) AS domain_id,
	-365  AS start_day,
	0 AS end_day,
	CAST('Y' AS VARCHAR(1)) AS is_binary,
	CAST(NULL AS VARCHAR(1)) AS missing_means_zero;


-- ---- sql_server/CohortBasedCountCovariates.sql ----
-- Feature construction
CREATE TEMP TABLE cov
AS
SELECT
CAST(covariate_cohort.cohort_definition_id AS BIGINT) * 1000 + 1 AS covariate_id,
	COUNT(DISTINCT covariate_cohort.cohort_start_date) AS covariate_value,
	main_cohort.row_id AS row_id
FROM
cohort main_cohort
INNER JOIN @covariate_cohort_table covariate_cohort
	ON main_cohort.subject_id = covariate_cohort.subject_id 
INNER JOIN covariate_cohort_ref covariate_cohort_ref
	ON covariate_cohort.cohort_definition_id = CAST(covariate_cohort_ref.cohort_id AS INT)
WHERE covariate_cohort.cohort_start_date <= (main_cohort.cohort_start_date + 0*INTERVAL'1 day')
		AND CASE WHEN covariate_cohort.cohort_end_date IS NULL THEN covariate_cohort.cohort_start_date ELSE covariate_cohort.cohort_end_date END >= (main_cohort.cohort_start_date + -365*INTERVAL'1 day')
		AND CAST(covariate_cohort.cohort_definition_id AS BIGINT) * 1000 + 1 IN (SELECT id FROM FALSE)
GROUP BY covariate_cohort.cohort_definition_id,
		main_cohort.row_id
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
	CAST(CONCAT('cohort count during day -365 through 0 days relative to index: ', cohort_name) AS VARCHAR(512)) AS covariate_name,
	1 AS analysis_id,
	0 AS concept_id
FROM (
	SELECT DISTINCT covariate_id
	FROM cov
	) t1
LEFT JOIN covariate_cohort_ref
	ON CAST(cohort_id AS INT) = CAST((covariate_id - 1) / 1000 AS INT);
INSERT INTO analysis_ref (
	analysis_id,
	analysis_name,
	domain_id,
	start_day,
	end_day,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('cohort' AS VARCHAR(20)) AS domain_id,
	-365  AS start_day,
	0 AS end_day,
	CAST('N' AS VARCHAR(1)) AS is_binary,
	CAST('Y' AS VARCHAR(1)) AS missing_means_zero;


-- ---- sql_server/ConceptCounts.sql ----
-- Feature construction
CREATE TEMP TABLE cov	
AS
SELECT
CAST(1000 + 1 AS BIGINT) AS covariate_id,
	row_id,
	concept_count AS covariate_value
FROM
(
	SELECT 
		cohort.row_id AS row_id,
		COUNT(*) AS concept_count
	FROM cohort cohort
	INNER JOIN cdm.@domain_table
		ON cohort.subject_id = @domain_table.person_id
	WHERE @domain_start_date <= (cohort.cohort_start_date + 0*INTERVAL'1 day')
		AND @domain_end_date >= (cohort.cohort_start_date + -365*INTERVAL'1 day')
		AND @domain_concept_id != 0
		AND @domain_concept_id NOT IN (SELECT id FROM @excluded_concept_table)
		AND @domain_concept_id IN (SELECT id FROM @included_concept_table)
	GROUP BY 
		cohort.row_id		
	) raw_data;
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
	CAST('@domain_table concept count during day -365 through 0 concept_count relative to index' AS VARCHAR(512)) AS covariate_name,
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
	start_day,
	end_day,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	CAST(NULL AS INT) AS start_day,
	CAST(NULL AS INT) AS end_day,
	CAST('N' AS VARCHAR(1)) AS is_binary,
	CAST('Y' AS VARCHAR(1)) AS missing_means_zero;


-- ---- sql_server/CreateCovAnalysisRefTables.sql ----
DROP TABLE IF EXISTS cov_ref;
DROP TABLE IF EXISTS analysis_ref;
CREATE TEMP TABLE cov_ref  (covariate_id BIGINT,
	covariate_name VARCHAR(512),
	analysis_id INT,
	concept_id INT,
	value_as_concept_id INT,
	collisions INT
	);
CREATE TEMP TABLE analysis_ref  (analysis_id BIGINT,
	analysis_name VARCHAR(512),
	domain_id VARCHAR(20),
	start_day INT,
	end_day INT,
	is_binary VARCHAR(1),
	missing_means_zero VARCHAR(1)
	);


-- ---- sql_server/CreateExportTables.sql ----
CREATE TEMP TABLE cov  (covariate_id BIGINT,
    row_id BIGINT,
    covariate_value INT
	);
CREATE TABLE @covariate_continuous_table (
	covariate_id BIGINT,
  row_id BIGINT,
  covariate_value NUMERIC
	);
CREATE TABLE @covariate_ref_table (
	covariate_id BIGINT,
	covariate_name VARCHAR(512),
	analysis_id INT,
	concept_id INT,
	value_as_concept_id INT,
	collisions INT
	);
CREATE TABLE @analysis_ref_table (
	analysis_id BIGINT,
	analysis_name VARCHAR(512),
	domain_id VARCHAR(20),
	start_day INT,
	end_day INT,
	is_binary VARCHAR(1),
	missing_means_zero VARCHAR(1)
	);
CREATE TABLE @time_ref_table (
	time_part VARCHAR(20),
	time_interval BIGINT,
	sequence_start_day BIGINT,
	sequence_end_day BIGINT
	);


-- ---- sql_server/Dcsi.sql ----
DROP TABLE IF EXISTS dcsi_scoring;
CREATE TEMP TABLE dcsi_scoring  (dcsi_category VARCHAR(255),
	dcsi_icd9_code VARCHAR(255),
	dcsi_concept_id INT,
	dcsi_score INT
	);
INSERT INTO dcsi_scoring (
	dcsi_category,
	dcsi_icd9_code,
	dcsi_concept_id,
	dcsi_score
	)
SELECT CAST('Retinopathy' AS VARCHAR(255)) AS dcsi_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1 AS dcsi_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD9CM'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE '250.5%'
	OR source_code IN ('362.01', '362.1', '362.83', '362.53', '362.81', '362.82')
UNION ALL
SELECT CAST('Retinopathy' AS VARCHAR(255)) AS dcsi_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2 AS dcsi_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD9CM'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE '361%'
	OR source_code LIKE '369%'
	OR source_code IN ('362.02', '379.23')
UNION ALL
SELECT CAST('Nephropathy' AS VARCHAR(255)) AS dcsi_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1 AS dcsi_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD9CM'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code IN ('250.4', '580', '581', '581.81', '582', '583')
	OR source_code LIKE '580%'
	OR source_code LIKE '581%'
	OR source_code LIKE '582%'
	OR source_code LIKE '583%'
UNION ALL
SELECT CAST('Nephropathy' AS VARCHAR(255)) AS dcsi_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2 AS dcsi_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD9CM'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code IN ('585', '586', '593.9')
	OR source_code LIKE '585%'
	OR source_code LIKE '586%'
	OR source_code LIKE '593.9%'
UNION ALL
SELECT CAST('Neuropathy' AS VARCHAR(255)) AS dcsi_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1 AS dcsi_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD9CM'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code IN ('356.9', '250.6', '358.1', '951.0', '951.1', '951.3', '713.5', '357.2', '596.54', '337.0', '337.1', '564.5', '536.3', '458.0')
	OR (
		source_code >= '354.0'
		AND source_code <= '355.99'
		)
	OR source_code LIKE '356.9%'
	OR source_code LIKE '250.6%'
	OR source_code LIKE '358.1%'
	OR source_code LIKE '951.0%'
	OR source_code LIKE '951.1%'
	OR source_code LIKE '951.3%'
	OR source_code LIKE '713.5%'
	OR source_code LIKE '357.2%'
	OR source_code LIKE '337.0%'
	OR source_code LIKE '337.1%'
	OR source_code LIKE '564.5%'
	OR source_code LIKE '536.3%'
	OR source_code LIKE '458.0%'
UNION ALL
SELECT CAST('Cerebrovascular' AS VARCHAR(255)) AS dcsi_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1 AS dcsi_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD9CM'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE '435%'
UNION ALL
SELECT CAST('Cerebrovascular' AS VARCHAR(255)) AS dcsi_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2 AS dcsi_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD9CM'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code IN ('431', '433', '434', '436')
	OR source_code LIKE '431%'
	OR source_code LIKE '433%'
	OR source_code LIKE '434%'
	OR source_code LIKE '436%'
UNION ALL
SELECT CAST('Cardiovascular' AS VARCHAR(255)) AS dcsi_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1 AS dcsi_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD9CM'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE '440%'
	OR source_code LIKE '411%'
	OR source_code LIKE '413%'
	OR source_code LIKE '414%'
	OR source_code LIKE '429.2%'
UNION ALL
SELECT CAST('Cardiovascular' AS VARCHAR(255)) AS dcsi_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2 AS dcsi_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD9CM'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE '410%'
	OR source_code LIKE '427.1%'
	OR source_code LIKE '427.3%'
	OR source_code LIKE '427.4%'
	OR source_code LIKE '427.5%'
	OR source_code LIKE '412%'
	OR source_code LIKE '428%'
	OR source_code LIKE '441%'
	OR source_code IN ('440.23', '440.24')
UNION ALL
SELECT CAST('Peripheral vascular disease' AS VARCHAR(255)) AS dcsi_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1 AS dcsi_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD9CM'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE '250.7%'
	OR source_code LIKE '442.3%'
	OR source_code LIKE '892.1%'
	OR source_code LIKE '443.9%'
	OR source_code IN ('443.81')
UNION ALL
SELECT CAST('Peripheral vascular disease' AS VARCHAR(255)) AS dcsi_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2 AS dcsi_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD9CM'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE '785.4%'
	OR source_code LIKE '707.1%'
	OR source_code LIKE '040.0%'
	OR source_code IN ('444.22')
UNION ALL
SELECT CAST('Metabolic' AS VARCHAR(255)) AS dcsi_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2 AS dcsi_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD9CM'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE '250.1%'
	OR source_code LIKE '250.2%'
	OR source_code LIKE '250.3%';
-- Feature construction
CREATE TEMP TABLE cov
AS
SELECT
CAST(1000 + 1 AS BIGINT) AS covariate_id,
	row_id,
	SUM(max_score) AS covariate_value
FROM
(
	SELECT dcsi_category,
		MAX(dcsi_score) AS max_score,
		cohort.row_id AS row_id
	FROM cohort cohort
	INNER JOIN cdm.condition_era condition_era
		ON cohort.subject_id = condition_era.person_id
	INNER JOIN dcsi_scoring dcsi_scoring
		ON condition_concept_id = dcsi_scoring.dcsi_concept_id
	WHERE condition_era_start_date <= (cohort.cohort_start_date + 0*INTERVAL'1 day')
	GROUP BY cohort.row_id,
		dcsi_category
	) temp
GROUP BY row_id
;
ANALYZE cov
;
TRUNCATE TABLE dcsi_scoring;
DROP TABLE dcsi_scoring;
-- Reference construction
INSERT INTO cov_ref (
	covariate_id,
	covariate_name,
	analysis_id,
	concept_id
	)
SELECT covariate_id,
	CAST('Diabetes Comorbidity Severity Index (DCSI)' AS VARCHAR(512)) AS covariate_name,
	1 AS analysis_id,
	0 AS concept_id
FROM (
	SELECT DISTINCT covariate_id
	FROM cov
	) t1;
INSERT INTO analysis_ref (
	analysis_id,
	analysis_name,
	domain_id,
	start_day,
	end_day,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	CAST(NULL AS INT) AS start_day,
	0 AS end_day,
	CAST('N' AS VARCHAR(1)) AS is_binary,
	CAST('Y' AS VARCHAR(1)) AS missing_means_zero;


-- ---- sql_server/DemographicsAge.sql ----
-- Feature construction
CREATE TEMP TABLE cov	
AS
SELECT
CAST(1000 + 1 AS BIGINT) AS covariate_id,
	row_id,
	age AS covariate_value
FROM
(
	SELECT 
		cohort.row_id AS row_id,	
		EXTRACT(YEAR FROM cohort_start_date) - year_of_birth AS age
	FROM cohort cohort
	INNER JOIN cdm.person
		ON cohort.subject_id = person.person_id
	) raw_data;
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
	CAST('age in years' AS VARCHAR(512)) AS covariate_name,
	1 AS analysis_id,
	0 AS concept_id
FROM (
	SELECT DISTINCT covariate_id
	FROM cov
	) t1;
INSERT INTO analysis_ref (
	analysis_id,
	analysis_name,
	domain_id,
	start_day,
	end_day,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	CAST(NULL AS INT) AS start_day,
	CAST(NULL AS INT) AS end_day,
	CAST('N' AS VARCHAR(1)) AS is_binary,
	CAST('Y' AS VARCHAR(1)) AS missing_means_zero;


-- ---- sql_server/DemographicsAgeGroup.sql ----
-- Feature construction
CREATE TEMP TABLE cov
AS
SELECT
CAST(FLOOR((EXTRACT(YEAR FROM cohort_start_date) - year_of_birth) / 5) * 1000 + 1 AS BIGINT) AS covariate_id,
	cohort.row_id AS row_id,
	1 AS covariate_value
FROM
cohort cohort
INNER JOIN cdm.person
	ON cohort.subject_id = person.person_id
WHERE FLOOR((EXTRACT(YEAR FROM cohort_start_date) - year_of_birth) / 5) * 1000 + 1 IN (SELECT id FROM FALSE)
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
	CAST(CONCAT (
		'age group: ',
		RIGHT(CONCAT('   ', CAST(CAST(5 * (covariate_id - 1) / 1000 AS INTEGER) AS VARCHAR)), 3),
		' - ',
		RIGHT(CONCAT('   ', CAST((CAST(5 * (covariate_id - 1) / 1000 AS INTEGER)) + 4 AS VARCHAR)), 3)
		) AS VARCHAR(512)) AS covariate_name,
	1 AS analysis_id,
	0 AS concept_id
FROM (
	SELECT DISTINCT covariate_id
	FROM cov
	) t1;
INSERT INTO analysis_ref (
	analysis_id,
	analysis_name,
	domain_id,
	start_day,
	end_day,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	CAST(NULL AS INT) AS start_day,
	CAST(NULL AS INT) AS end_day,
	CAST('Y' AS VARCHAR(1)) AS is_binary,
	CAST(NULL AS VARCHAR(1)) AS missing_means_zero;


-- ---- sql_server/DemographicsEthnicity.sql ----
-- Feature construction
CREATE TEMP TABLE cov
AS
SELECT
CAST(ethnicity_concept_id  AS BIGINT) * 1000 + 1 AS covariate_id,
	cohort.row_id AS row_id,
	1 AS covariate_value 
FROM
cohort cohort
INNER JOIN cdm.person
	ON cohort.subject_id = person.person_id
WHERE ethnicity_concept_id  IN (
		SELECT concept_id
		FROM cdm.concept
		WHERE LOWER(concept_class_id) = 'ethnicity'
		)
	AND ethnicity_concept_id  NOT IN (SELECT id FROM @excluded_concept_table)
	AND ethnicity_concept_id  IN (SELECT id FROM @included_concept_table)	
	AND CAST(ethnicity_concept_id  AS BIGINT) * 1000 + 1 IN (SELECT id FROM FALSE)	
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
	CAST(CONCAT('ethnicity = ', CASE WHEN concept_name IS NULL THEN 'Unknown concept' ELSE concept_name END) AS VARCHAR(512)) AS covariate_name,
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
	start_day,
	end_day,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	CAST(NULL AS INT) AS start_day,
	CAST(NULL AS INT) AS end_day,
	CAST('Y' AS VARCHAR(1)) AS is_binary,
	CAST(NULL AS VARCHAR(1)) AS missing_means_zero;


-- ---- sql_server/DemographicsGender.sql ----
-- Feature construction
CREATE TEMP TABLE cov
AS
SELECT
CAST(gender_concept_id AS BIGINT) * 1000 + 1 AS covariate_id,
	cohort.row_id AS row_id,
	1 AS covariate_value 
FROM
cohort cohort
INNER JOIN cdm.person
	ON cohort.subject_id = person.person_id
WHERE gender_concept_id != 0
	AND gender_concept_id NOT IN (SELECT id FROM @excluded_concept_table)
	AND gender_concept_id IN (SELECT id FROM @included_concept_table)	
	AND CAST(gender_concept_id AS BIGINT) * 1000 + 1 IN (SELECT id FROM FALSE)	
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
	CAST(CONCAT('gender = ', CASE WHEN concept_name IS NULL THEN 'Unknown concept' ELSE concept_name END) AS VARCHAR(512)) AS covariate_name,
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
	start_day,
	end_day,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	CAST(NULL AS INT) AS start_day,
	CAST(NULL AS INT) AS end_day,
	CAST('Y' AS VARCHAR(1)) AS is_binary,
	CAST(NULL AS VARCHAR(1)) AS missing_means_zero;


-- ---- sql_server/DemographicsMonth.sql ----
-- Feature construction
CREATE TEMP TABLE cov
AS
SELECT
CAST(EXTRACT(MONTH FROM cohort_start_date) * 1000 + 1 AS BIGINT) AS covariate_id,
	cohort.row_id AS row_id,
	1 AS covariate_value 
FROM
cohort cohort
INNER JOIN cdm.person
	ON cohort.subject_id = person.person_id
WHERE EXTRACT(MONTH FROM cohort_start_date) * 1000 + 1 IN (SELECT id FROM FALSE)	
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
	CAST(CONCAT ('index month: ', CAST((covariate_id - 1) / 1000 AS INTEGER)) AS VARCHAR(512)) AS covariate_name,
	1 AS analysis_id,
	0 AS concept_id
FROM (
	SELECT DISTINCT covariate_id
	FROM cov
	) t1;
INSERT INTO analysis_ref (
	analysis_id,
	analysis_name,
	domain_id,
	start_day,
	end_day,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	CAST(NULL AS INT) AS start_day,
	CAST(NULL AS INT) AS end_day,
	CAST('Y' AS VARCHAR(1)) AS is_binary,
	CAST(NULL AS VARCHAR(1)) AS missing_means_zero;


-- ---- sql_server/DemographicsRace.sql ----
-- Feature construction
CREATE TEMP TABLE cov
AS
SELECT
CAST(race_concept_id AS BIGINT) * 1000 + 1 AS covariate_id,
	cohort.row_id AS row_id,
	1 AS covariate_value 
FROM
cohort cohort
INNER JOIN cdm.person
	ON cohort.subject_id = person.person_id
WHERE race_concept_id IN (
		SELECT concept_id
		FROM cdm.concept
		WHERE LOWER(concept_class_id) = 'race'
		)
	AND race_concept_id NOT IN (SELECT id FROM @excluded_concept_table)
	AND race_concept_id IN (SELECT id FROM @included_concept_table)	
	AND CAST(race_concept_id AS BIGINT) * 1000 + 1 IN (SELECT id FROM FALSE)	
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
	CAST(CONCAT('race = ', CASE WHEN concept_name IS NULL THEN 'Unknown concept' ELSE concept_name END) AS VARCHAR(512)) AS covariate_name,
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
	start_day,
	end_day,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	CAST(NULL AS INT) AS start_day,
	CAST(NULL AS INT) AS end_day,
	CAST('Y' AS VARCHAR(1)) AS is_binary,
	CAST(NULL AS VARCHAR(1)) AS missing_means_zero;


-- ---- sql_server/DemographicsTime.sql ----
-- Feature construction
CREATE TEMP TABLE cov	
AS
SELECT
CAST(1000 + 1 AS BIGINT) AS covariate_id,
	row_id,
	days AS covariate_value
FROM
(
	SELECT 
		cohort.row_id AS row_id,	
	FROM cohort cohort
	INNER JOIN cdm.observation_period op
		ON op.person_id = cohort.subject_id 
		AND op.observation_period_start_date <= cohort_start_date
		AND op.observation_period_end_date >= cohort_start_date
	) raw_data;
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
	1 AS analysis_id,
	0 AS concept_id
FROM (
	SELECT DISTINCT covariate_id
	FROM cov
	) t1;
INSERT INTO analysis_ref (
	analysis_id,
	analysis_name,
	domain_id,
	start_day,
	end_day,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	CAST(NULL AS INT) AS start_day,
	CAST(NULL AS INT) AS end_day,
	CAST('N' AS VARCHAR(1)) AS is_binary,
	CAST('Y' AS VARCHAR(1)) AS missing_means_zero;


-- ---- sql_server/DemographicsYear.sql ----
-- Feature construction
CREATE TEMP TABLE cov
AS
SELECT
CAST(EXTRACT(YEAR FROM cohort_start_date) * 1000 + 1 AS BIGINT) AS covariate_id,
	cohort.row_id AS row_id,
	1 AS covariate_value 
FROM
cohort cohort
INNER JOIN cdm.person
	ON cohort.subject_id = person.person_id
WHERE EXTRACT(YEAR FROM cohort_start_date) * 1000 + 1 IN (SELECT id FROM FALSE)	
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
	CAST(CONCAT ('index year: ', CAST((covariate_id - 1) / 1000 AS INTEGER)) AS VARCHAR(512)) AS covariate_name,
	1 AS analysis_id,
	0 AS concept_id
FROM (
	SELECT DISTINCT covariate_id
	FROM cov
	) t1;
INSERT INTO analysis_ref (
	analysis_id,
	analysis_name,
	domain_id,
	start_day,
	end_day,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	CAST(NULL AS INT) AS start_day,
	CAST(NULL AS INT) AS end_day,
	CAST('Y' AS VARCHAR(1)) AS is_binary,
	CAST(NULL AS VARCHAR(1)) AS missing_means_zero;


-- ---- sql_server/DemographicsYearMonth.sql ----
-- Feature construction
CREATE TEMP TABLE cov
AS
SELECT
CAST(EXTRACT(YEAR FROM cohort_start_date)*100000 + EXTRACT(MONTH FROM cohort_start_date)*1000 + 1 AS BIGINT) AS covariate_id,
	cohort.row_id AS row_id,
	1 AS covariate_value
FROM
cohort cohort
INNER JOIN cdm.person
	ON cohort.subject_id = person.person_id
WHERE EXTRACT(YEAR FROM cohort_start_date)*100000 + EXTRACT(MONTH FROM cohort_start_date)*1000 + 1 IN (SELECT id FROM FALSE)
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
	CAST(CONCAT('index year and month: ', CAST((covariate_id - 1) / 1000 AS INTEGER)) AS VARCHAR(512)) AS covariate_name,
	1 AS analysis_id,
	0 AS concept_id
FROM (
	SELECT DISTINCT covariate_id
	FROM cov
	) t1;
INSERT INTO analysis_ref (
	analysis_id,
	analysis_name,
	domain_id,
	start_day,
	end_day,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	CAST(NULL AS INT) AS start_day,
	CAST(NULL AS INT) AS end_day,
	CAST('Y' AS VARCHAR(1)) AS is_binary,
	CAST(NULL AS VARCHAR(1)) AS missing_means_zero;


-- ---- sql_server/DomainConcept.sql ----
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
	INNER JOIN cdm.@domain_table
		ON cohort.subject_id = @domain_table.person_id
	WHERE @domain_start_date <= (cohort.cohort_start_date + 0*INTERVAL'1 day')
		AND 
@domain_end_date
>= (cohort.cohort_start_date + -365*INTERVAL'1 day')
		AND @domain_concept_id != 0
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
	CAST(CONCAT('@domain_table during day -365 through 0 days relative to index: ', CASE WHEN concept_name IS NULL THEN 'Unknown concept' ELSE concept_name END ) AS VARCHAR(512)) AS covariate_name,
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
	start_day,
	end_day,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	-365  AS start_day,
	0 AS end_day,
	CAST('Y' AS VARCHAR(1)) AS is_binary,
	CAST(NULL AS VARCHAR(1)) AS missing_means_zero;


-- ---- sql_server/DomainConceptGroup.sql ----
DROP TABLE IF EXISTS groups;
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
	INNER JOIN cdm.@domain_table
		ON cohort.subject_id = @domain_table.person_id
	INNER JOIN groups
		ON @domain_concept_id = descendant_concept_id
	WHERE @domain_start_date <= (cohort.cohort_start_date + 0*INTERVAL'1 day')
AND 
@domain_end_date 
>= (cohort.cohort_start_date + -365*INTERVAL'1 day')
		AND @domain_concept_id != 0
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
	CAST(CONCAT('@domain_table group (@analysis_name) during day -365 through 0 days relative to index: ', CASE WHEN concept_name IS NULL THEN 'Unknown concept' ELSE concept_name END ) AS VARCHAR(512)) AS covariate_name,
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
	start_day,
	end_day,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	-365  AS start_day,
	0 AS end_day,
	CAST('Y' AS VARCHAR(1)) AS is_binary,
	CAST(NULL AS VARCHAR(1)) AS missing_means_zero;	


-- ---- sql_server/DropExportTables.sql ----
DROP TABLE IF EXISTS cov;
DROP TABLE IF EXISTS @covariate_continuous_table;
DROP TABLE IF EXISTS @covariate_ref_table;
DROP TABLE IF EXISTS @analysis_ref_table;
DROP TABLE IF EXISTS @time_ref_table;


-- ---- sql_server/GetAttrCovariates.sql ----
/************************************************************************
@file GetAttrCovariates.sql
Copyright 2026 Observational Health Data Sciences and Informatics
This file is part of FeatureExtraction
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
SELECT cohort.row_id AS row_id,
  cohort_attribute.attribute_definition_id AS covariate_id,
  cohort_attribute.value_as_number AS covariate_value
FROM CDM_SIM.cohort_attribute cohort_attribute
INNER JOIN cohort cohort
ON cohort_attribute.subject_id = cohort.subject_id
AND cohort_attribute.cohort_definition_id = cohort.cohort_definition_id
AND cohort_attribute.subject_id = cohort.subject_id
;


-- ---- sql_server/GetHdpsCovariates.sql ----
/************************************************************************
Copyright 2026 Observational Health Data Sciences and Informatics
This file is part of FeatureExtraction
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
SET search_path TO CDM4_SIM;
DROP TABLE IF EXISTS cov;
DROP TABLE IF EXISTS cov_ref;
CREATE TEMP TABLE cov_ref  (covariate_id BIGINT,
	covariate_name VARCHAR(512),
	analysis_id INT,
	concept_id INT
	);
DROP TABLE IF EXISTS dummy;
CREATE TEMP TABLE dummy  (row_id BIGINT,
	covariate_id BIGINT,
	covariate_value INT
	);
/**************************
***************************
DEMOGRAPHICS
***************************
**************************/
--gender
CREATE TEMP TABLE cov_gender
AS
SELECT
cp1.row_id AS row_id,
	gender_concept_id AS covariate_id,
	1 AS covariate_value
FROM
FALSE_person cp1
INNER JOIN person p1
	ON cp1.subject_id = p1.person_id
WHERE p1.gender_concept_id IN (
		SELECT concept_id
		FROM concept
		WHERE LOWER(concept_class) = 'gender'
		);
ANALYZE cov_gender
;
INSERT INTO cov_ref (
  covariate_id,
	covariate_name,
	analysis_id,
	concept_id
	)
SELECT p1.covariate_id,
	'Gender = ' ||
    CASE WHEN v1.concept_name IS NOT NULL
			THEN v1.concept_name
		ELSE 'Unknown invalid concept'
		END AS covariate_name,
	2 AS analysis_id,
	p1.covariate_id AS concept_id
FROM (SELECT distinct covariate_id FROM cov_gender) p1
LEFT JOIN (
	SELECT concept_id,
		concept_name
	FROM concept
	WHERE LOWER(concept_class) = 'gender'
	) v1
	ON p1.covariate_id = v1.concept_id;
--race
CREATE TEMP TABLE cov_race
AS
SELECT
cp1.row_id AS row_id,
	race_concept_id AS covariate_id,
	1 AS covariate_value
FROM
FALSE_person cp1
INNER JOIN person p1
	ON cp1.subject_id = p1.person_id
WHERE p1.race_concept_id IN (
		SELECT concept_id
		FROM concept
		WHERE LOWER(concept_class) = 'race'
		);
ANALYZE cov_race
;
INSERT INTO cov_ref (
  covariate_id,
  covariate_name,
	analysis_id,
	concept_id
	)
SELECT p1.covariate_id,
	'Race = ' || CASE WHEN v1.concept_name IS NOT NULL
  		THEN v1.concept_name
		ELSE 'Unknown invalid concept'
		END  AS covariate_name,
	3 AS analysis_id,
	p1.covariate_id AS concept_id
FROM (SELECT distinct covariate_id FROM cov_race) p1
LEFT JOIN (
	SELECT concept_id,
		concept_name
	FROM concept
	WHERE LOWER(concept_class) = 'race'
	) v1
	ON p1.covariate_id = v1.concept_id;
--ethnicity
CREATE TEMP TABLE cov_ethnicity
AS
SELECT
cp1.row_id AS row_id,
	ethnicity_concept_id AS covariate_id,
	1 AS covariate_value
FROM
FALSE_person cp1
INNER JOIN person p1
	ON cp1.subject_id = p1.person_id
WHERE p1.ethnicity_concept_id IN (
		SELECT concept_id
		FROM concept
		WHERE LOWER(concept_class) = 'ethnicity'
		);
ANALYZE cov_ethnicity
;
INSERT INTO cov_ref (
  covariate_id,
  covariate_name,
  analysis_id,
	concept_id
	)
SELECT p1.covariate_id,
	'Ethnicity = ' || CASE WHEN v1.concept_name IS NOT NULL
  		THEN v1.concept_name
		ELSE 'Unknown invalid concept'
		END  AS covariate_name,
	4 AS analysis_id,
	p1.covariate_id AS concept_id
FROM (SELECT distinct covariate_id FROM cov_ethnicity) p1
LEFT JOIN (
	SELECT concept_id,
		concept_name
	FROM concept
	WHERE LOWER(concept_class) = 'ethnicity'
	) v1
	ON p1.covariate_id = v1.concept_id;
--age group
CREATE TEMP TABLE cov_age
AS
SELECT
cp1.row_id AS row_id,
	FLOOR((EXTRACT(YEAR FROM cp1.cohort_start_date) - p1.YEAR_OF_BIRTH) / 5) + 10 AS covariate_id,
	1 AS covariate_value
FROM
FALSE_person cp1
INNER JOIN person p1
	ON cp1.subject_id = p1.person_id
WHERE (EXTRACT(YEAR FROM cp1.cohort_start_date) - p1.YEAR_OF_BIRTH) >= 0
	AND (EXTRACT(YEAR FROM cp1.cohort_start_date) - p1.YEAR_OF_BIRTH) < 100;
ANALYZE cov_age
;
INSERT INTO cov_ref (
  covariate_id,
	covariate_name,
	analysis_id,
	concept_id
	)
SELECT p1.covariate_id,
	'Age group: ' || CAST((covariate_id-10)*5 AS VARCHAR) || '-' || CAST((covariate_id-10+1)*5-1 AS VARCHAR)  AS covariate_name,
	4 AS analysis_id,
	0 AS concept_id
FROM (select distinct covariate_id FROM cov_age) p1
;
--index year
CREATE TEMP TABLE cov_year
AS
SELECT
cp1.row_id AS row_id,
	EXTRACT(YEAR FROM cohort_start_date) AS covariate_id,
	1 AS covariate_value
FROM
FALSE_person cp1;
ANALYZE cov_year
;
INSERT INTO cov_ref (
  covariate_id,
  covariate_name,
	analysis_id,
	concept_id
	)
SELECT p1.covariate_id,
	'Index year: ' || CAST(covariate_id AS VARCHAR)  AS covariate_name,
	5 AS analysis_id,
	0 AS concept_id
FROM (select distinct covariate_id FROM cov_year) p1
;
--index month
CREATE TEMP TABLE cov_month
AS
SELECT
cp1.row_id AS row_id,
	EXTRACT(MONTH FROM cohort_start_date) + 40 AS covariate_id,
	1 AS covariate_value
FROM
FALSE_person cp1;
ANALYZE cov_month
;
INSERT INTO cov_ref (
  covariate_id,
  covariate_name,
  analysis_id,
	concept_id
	)
SELECT p1.covariate_id,
	'Index month: ' || CAST(covariate_id-40 AS VARCHAR)  AS covariate_name,
	6 AS analysis_id,
	0 AS concept_id
FROM (select distinct covariate_id FROM cov_month) p1
;
/**************************
***************************
CONDITION OCCURRENCE
***************************
**************************/
DROP TABLE IF EXISTS condition_id_to_icd9;
-- Create unique numeric identifiers for 3 digit ICD9 codes, and map condition occurrence codes	
CREATE TEMP TABLE temp
AS
SELECT
DISTINCT LEFT(icd9.concept_code, 3) AS icd9,
   CASE 
	  WHEN LEFT(icd9.concept_code,1) = 'E' THEN 1000 + CAST(RIGHT(LEFT(icd9.concept_code,3),2) AS INT)
	  WHEN LEFT(icd9.concept_code,1) = 'V' THEN 1100 + CAST(RIGHT(LEFT(icd9.concept_code,3),2) AS INT)
	  ELSE CAST(LEFT(icd9.concept_code,3) AS INT) END AS icd9_concept_id,
	COALESCE(icd9_concept_name,'') AS icd9_concept_name,
	condition.concept_id AS condition_concept_id
FROM
concept_relationship
INNER JOIN concept icd9
	ON concept_id_1 = icd9.concept_id
INNER JOIN concept condition
	ON concept_id_2 = condition.concept_id
LEFT JOIN (
	SELECT concept_code AS icd9,
		concept_id AS icd9_concept_id,
		concept_name AS icd9_concept_name
	FROM concept
	WHERE vocabulary_id = 'ICD9CM'
		AND CHAR_LENGTH(concept_code) = 3
	) icd9_to_new_concept_id
	ON icd9 = LEFT(icd9.concept_code, 3)
WHERE condition.standard_concept = 'S'
	AND relationship_id = 'Maps to'
	AND icd9.vocabulary_id = 'ICD9CM'
	AND icd9.invalid_reason IS NULL
	AND concept_relationship.invalid_reason IS NULL;
ANALYZE temp
;
-- If condition_concept_id maps to more than one ICD9 code, just pick one:
CREATE TEMP TABLE condition_id_to_icd9
AS
SELECT
icd9,
	icd9_concept_id,
	icd9_concept_name,
	condition_concept_id
FROM
(
	SELECT icd9,
		icd9_concept_id,
		icd9_concept_name,
		condition_concept_id,
		ROW_NUMBER() OVER (
			PARTITION BY condition_concept_id ORDER BY icd9
			) AS rn
	FROM temp
	) tmp
WHERE rn = 1;
ANALYZE condition_id_to_icd9
;
TRUNCATE TABLE temp;
DROP TABLE temp;
CREATE TEMP TABLE freq
AS
SELECT
cp1.row_id AS row_id,
	icd9_concept_id,
	COUNT(*) AS frequency
FROM
FALSE_person cp1
INNER JOIN condition_occurrence co1
	ON cp1.subject_id = co1.person_id
INNER JOIN visit_occurrence vo1
    ON co1.visit_occurrence_id = vo1.visit_occurrence_id
INNER JOIN condition_id_to_icd9 condition_id_to_icd9
	ON co1.condition_concept_id = condition_id_to_icd9.condition_concept_id 
WHERE co1.condition_concept_id != 0
	AND vo1.visit_concept_id = 9201
	AND co1.condition_start_date <= cp1.cohort_start_date
	AND co1.condition_start_date >= (cp1.cohort_start_date + - 180*INTERVAL'1 day')
GROUP BY cp1.row_id,
	icd9_concept_id;
ANALYZE freq
;
CREATE TEMP TABLE thresholds  
AS
SELECT
icd9_concept_id,
    MAX(CASE WHEN quantile <= 0.50 THEN frequency ELSE -9999 END) AS median_value,
	MAX(CASE WHEN quantile <= 0.75 THEN frequency ELSE -9999 END) AS q75_value
FROM
(
	SELECT icd9_concept_id,
	  frequency,
	  1.0 * ROW_NUMBER() OVER (PARTITION BY icd9_concept_id ORDER BY frequency) / COUNT(*) OVER (PARTITION BY icd9_concept_id) AS quantile
	FROM freq
   ) temp	
GROUP BY icd9_concept_id;
ANALYZE thresholds  
;
--conditions:  inpatient diagnoses in last 180d at 3-digit ICD9 code level
CREATE TEMP TABLE cov_co_i_icd_180d
AS
SELECT
DISTINCT row_id,
	CAST(icd9_concept_id AS BIGINT) * 1000 + 104 AS covariate_id,
	1 AS covariate_value
FROM
freq;
ANALYZE cov_co_i_icd_180d
;
INSERT INTO cov_ref (
  covariate_id,
  covariate_name,
  analysis_id,
  concept_id
	)
SELECT p1.covariate_id,
	'3-digit ICD-9 occurrence record of inpatient diagnosis observed during 180d on or prior to cohort index: ' || icd9 || '-' || c1.icd9_concept_name AS covariate_name,
	104 AS analysis_id,
	0 AS concept_id
FROM (SELECT DISTINCT covariate_id FROM cov_co_i_icd_180d) p1
INNER JOIN (SELECT DISTINCT icd9_concept_id, icd9, icd9_concept_name FROM condition_id_to_icd9) c1
	ON (p1.covariate_id-104)/1000 = c1.icd9_concept_id;
CREATE TEMP TABLE cov_co_i_icd_180d_m
AS
SELECT
DISTINCT row_id,
	CAST(freq.icd9_concept_id AS BIGINT) * 1000 + 105 AS covariate_id,
	1 AS covariate_value
FROM
freq freq
INNER JOIN thresholds thresholds
ON freq.icd9_concept_id = thresholds.icd9_concept_id
WHERE frequency >= median_value
  AND median_value > 1;
ANALYZE cov_co_i_icd_180d_m
;
INSERT INTO cov_ref (
  covariate_id,
  covariate_name,
  analysis_id,
  concept_id
	)
SELECT p1.covariate_id,
	'3-digit ICD-9 occurrence record of inpatient diagnosis observed during 180d on or prior to cohort index with freq >= median: ' || icd9 || '-' || c1.icd9_concept_name AS covariate_name,
	105 AS analysis_id,
	0 AS concept_id
FROM (SELECT DISTINCT covariate_id FROM cov_co_i_icd_180d_m) p1
INNER JOIN (SELECT DISTINCT icd9_concept_id, icd9, icd9_concept_name FROM condition_id_to_icd9) c1
	ON (p1.covariate_id-105)/1000 = c1.icd9_concept_id;
CREATE TEMP TABLE cov_co_i_icd_180d_75
AS
SELECT
DISTINCT row_id,
	CAST(freq.icd9_concept_id AS BIGINT) * 1000 + 106 AS covariate_id,
	1 AS covariate_value
FROM
freq freq
INNER JOIN thresholds thresholds
ON freq.icd9_concept_id = thresholds.icd9_concept_id
WHERE frequency >= q75_value
  AND q75_value > median_value;
ANALYZE cov_co_i_icd_180d_75
;
INSERT INTO cov_ref (
  covariate_id,
  covariate_name,
  analysis_id,
  concept_id
	)
SELECT p1.covariate_id,
	'3-digit ICD-9 occurrence record of inpatient diagnosis observed during 180d on or prior to cohort index  with freq >= q75: ' || icd9 || '-' || c1.icd9_concept_name AS covariate_name,
	106 AS analysis_id,
	0 AS concept_id
FROM (SELECT DISTINCT covariate_id FROM cov_co_i_icd_180d_75) p1
INNER JOIN (SELECT DISTINCT icd9_concept_id, icd9, icd9_concept_name FROM condition_id_to_icd9) c1
	ON (p1.covariate_id-106)/1000 = c1.icd9_concept_id;
TRUNCATE TABLE freq;
DROP TABLE freq;
TRUNCATE TABLE thresholds;
DROP TABLE thresholds;
CREATE TEMP TABLE freq
AS
SELECT
row_id AS row_id,
	icd9_concept_id,
	COUNT(*) AS frequency
FROM
FALSE_person cp1
INNER JOIN condition_occurrence co1
	ON cp1.subject_id = co1.person_id
INNER JOIN visit_occurrence vo1
    ON co1.visit_occurrence_id = vo1.visit_occurrence_id
INNER JOIN condition_id_to_icd9 condition_id_to_icd9
	ON co1.condition_concept_id = condition_id_to_icd9.condition_concept_id 
WHERE co1.condition_concept_id != 0
	AND vo1.visit_concept_id != 9201
	AND co1.condition_start_date <= cp1.cohort_start_date
	AND co1.condition_start_date >= (cp1.cohort_start_date + - 180*INTERVAL'1 day')
GROUP BY cp1.row_id,
	icd9_concept_id;
ANALYZE freq
;
CREATE TEMP TABLE thresholds  
AS
SELECT
icd9_concept_id,
    MAX(CASE WHEN quantile <= 0.50 THEN frequency ELSE -9999 END) AS median_value,
	MAX(CASE WHEN quantile <= 0.75 THEN frequency ELSE -9999 END) AS q75_value
FROM
(
	SELECT icd9_concept_id,
	  frequency,
	  1.0 * ROW_NUMBER() OVER (PARTITION BY icd9_concept_id ORDER BY frequency) / COUNT(*) OVER (PARTITION BY icd9_concept_id) AS quantile
	FROM freq
   ) temp	
GROUP BY icd9_concept_id;
ANALYZE thresholds  
;
--conditions:  ambulatory diagnoses in last 180d at 3-digit ICD9 code level
CREATE TEMP TABLE cov_co_a_icd_180d
AS
SELECT
DISTINCT row_id,
	CAST(icd9_concept_id AS BIGINT) * 1000 + 107 AS covariate_id,
	1 AS covariate_value
FROM
freq;
ANALYZE cov_co_a_icd_180d
;
INSERT INTO cov_ref (
  covariate_id,
  covariate_name,
  analysis_id,
  concept_id
	)
SELECT p1.covariate_id,
	'3-digit ICD-9 occurrence record of ambulatory diagnosis observed during 180d on or prior to cohort index: ' || icd9 || '-' || c1.icd9_concept_name AS covariate_name,
	107 AS analysis_id,
	0 AS concept_id
FROM (SELECT DISTINCT covariate_id FROM cov_co_a_icd_180d) p1
INNER JOIN (SELECT DISTINCT icd9_concept_id, icd9, icd9_concept_name FROM condition_id_to_icd9) c1
	ON (p1.covariate_id-107)/1000 = c1.icd9_concept_id;
CREATE TEMP TABLE cov_co_a_icd_180d_m
AS
SELECT
DISTINCT row_id,
	CAST(freq.icd9_concept_id AS BIGINT) * 1000 + 108 AS covariate_id,
	1 AS covariate_value
FROM
freq freq
INNER JOIN thresholds thresholds
ON freq.icd9_concept_id = thresholds.icd9_concept_id
WHERE frequency >= median_value
  AND median_value > 1;
ANALYZE cov_co_a_icd_180d_m
;
INSERT INTO cov_ref (
  covariate_id,
  covariate_name,
  analysis_id,
  concept_id
	)
SELECT p1.covariate_id,
	'3-digit ICD-9 occurrence record of ambulatory diagnosis observed during 180d on or prior to cohort index with freq >= median: ' || icd9 || '-' || c1.icd9_concept_name AS covariate_name,
	108 AS analysis_id,
	0 AS concept_id
FROM (SELECT DISTINCT covariate_id FROM cov_co_a_icd_180d_m) p1
INNER JOIN (SELECT DISTINCT icd9_concept_id, icd9, icd9_concept_name FROM condition_id_to_icd9) c1
	ON (p1.covariate_id-108)/1000 = c1.icd9_concept_id;
CREATE TEMP TABLE cov_co_a_icd_180d_75
AS
SELECT
DISTINCT row_id,
	CAST(freq.icd9_concept_id AS BIGINT) * 1000 + 109 AS covariate_id,
	1 AS covariate_value
FROM
freq freq
INNER JOIN thresholds thresholds
ON freq.icd9_concept_id = thresholds.icd9_concept_id
WHERE frequency >= q75_value
  AND q75_value > median_value;
ANALYZE cov_co_a_icd_180d_75
;
INSERT INTO cov_ref (
  covariate_id,
  covariate_name,
  analysis_id,
  concept_id
	)
SELECT p1.covariate_id,
	'3-digit ICD-9 occurrence record of ambulatory diagnosis observed during 180d on or prior to cohort index  with freq >= q75: ' || icd9 || '-' || c1.icd9_concept_name AS covariate_name,
	109 AS analysis_id,
	0 AS concept_id
FROM (SELECT DISTINCT covariate_id FROM cov_co_a_icd_180d_75) p1
INNER JOIN (SELECT DISTINCT icd9_concept_id, icd9, icd9_concept_name FROM condition_id_to_icd9) c1
	ON (p1.covariate_id-109)/1000 = c1.icd9_concept_id;
TRUNCATE TABLE freq;
DROP TABLE freq;
TRUNCATE TABLE thresholds;
DROP TABLE thresholds;
TRUNCATE TABLE condition_id_to_icd9;
DROP TABLE condition_id_to_icd9;
/**************************
***************************
DRUG EXPOSURE
***************************
**************************/
/**************************
***************************
PROCEDURE OCCURRENCE
***************************
**************************/
/**************************
***************************
COMBINE INTO ONE TABLE
***************************
**************************/
CREATE TEMP TABLE cov_all
AS
SELECT
row_id, covariate_id, covariate_value
FROM
(
SELECT row_id, covariate_id, covariate_value FROM dummy
UNION
SELECT row_id,covariate_id, covariate_value
FROM cov_gender
UNION
SELECT row_id,covariate_id, covariate_value
FROM cov_race
UNION
SELECT row_id,covariate_id, covariate_value
FROM cov_ethnicity
UNION
SELECT row_id,covariate_id, covariate_value
FROM cov_age
UNION
SELECT row_id,covariate_id, covariate_value
FROM cov_year
UNION
SELECT row_id,covariate_id, covariate_value
FROM cov_month
UNION
SELECT row_id,covariate_id, covariate_value
FROM cov_co_i_icd_180d
UNION
SELECT row_id,covariate_id, covariate_value
FROM cov_co_i_icd_180d_m
UNION
SELECT row_id,covariate_id, covariate_value
FROM cov_co_i_icd_180d_75
UNION
SELECT row_id,covariate_id, covariate_value
FROM cov_co_a_icd_180d
UNION
SELECT row_id,covariate_id, covariate_value
FROM cov_co_a_icd_180d_m
UNION
SELECT row_id,covariate_id, covariate_value
FROM cov_co_a_icd_180d_75
) all_covariates;
ANALYZE cov_all
;
/**************************
***************************
DELETE SMALL COUNTS
***************************
**************************/
DELETE
FROM cov_ref
WHERE covariate_id IN (
  	SELECT covariate_id
		FROM cov_all
		GROUP BY covariate_id
		HAVING COUNT(row_id) <= 100
);
CREATE TEMP TABLE cov
AS
SELECT
row_id, covariate_id, covariate_value
FROM
(
	SELECT row_id, covariate_id, covariate_value
	FROM cov_all
	WHERE covariate_id IN (
		SELECT covariate_id
			FROM cov_ref
		)
) t1
;
ANALYZE cov
;
DROP TABLE IF EXISTS cov_exposure;
DROP TABLE IF EXISTS cov_gender;
DROP TABLE IF EXISTS cov_race;
DROP TABLE IF EXISTS cov_ethnicity;
DROP TABLE IF EXISTS cov_age;
DROP TABLE IF EXISTS cov_year;
DROP TABLE IF EXISTS cov_month;
TRUNCATE TABLE cov_all;
  DROP TABLE cov_all;
TRUNCATE TABLE dummy;
  DROP TABLE dummy;


-- ---- sql_server/Hfrs.sql ----
--Hospital Frailty Risk Score (HFRS)
--Reference: Gilbert et al. “Development and Validation of a Hospital Frailty Risk Score Focusing on Older People in Acute Care Settings Using Electronic Hospital Records: An Observational Study.” The Lancet 391, no. 10132 (May 5, 2018): 1775–82. https://doi.org/10.1016/S0140-6736(18)30668-8.
DROP TABLE IF EXISTS hfrs_scoring;
CREATE TEMP TABLE hfrs_scoring  (hfrs_category VARCHAR(255),
	hfrs_icd10_code VARCHAR(255),
	hfrs_concept_id INT,
	hfrs_score NUMERIC
	);
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Dementia in Alzheimers disease' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	7.1 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'F00%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Hemiplegia' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	4.4 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'G81%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Alzheimers disease' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	4.0 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'G30%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Sequelae of cerebrovascular disease' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	3.7 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'I69%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other nervous and musculoskeletal systems' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	3.6 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'R29%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other disorders of urinary system' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	3.2 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'N39%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Delirium' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	3.2 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'F05%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Unspecified fall' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	3.2 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'W19%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Superficial injury of head' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	3.2 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'S00%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Unspecified haematuria' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	3.0 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'R31%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other bacterial agents' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2.9 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'B96%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other cognitive functions and awareness' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2.7 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'R41%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Abnormalities of gait and mobility' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2.6 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'R26%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other cerebrovascular diseases' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2.6 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'I67%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Convulsions not elsewhere classified' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2.6 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'R56%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Somnolence stupor and coma' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2.5 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'R40%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Complications of genitourinary prosthesis' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2.4 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'T83%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Intracranial injury' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2.5 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'S06%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Fracture of shoulder and upper arm' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2.3 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'S42%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('fluid electrolyte and acid base balance' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2.3 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'E87%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other joint disorders' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2.3 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'M25%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Volume depletion' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2.3 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'E86%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Senility' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2.2 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'R54%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('rehabilitation procedures' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2.1 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'Z50%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Unspecified dementia' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2.1 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'F03%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other fall on same level' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2.1 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'W18%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Problems related to medical facilities' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2.0 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'Z75%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Vascular dementia' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2.0 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'F01%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Superficial injury of lower leg' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2.0 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'S80%';
--completed until here
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Cellulitis' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	2.0 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'L03%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Blindness and low vision' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.9 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'H54%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Deficiency of other B group vitamins' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.9 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'E53%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Problems related to social environment' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.8 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'Z60%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Parkinsons disease' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.8 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'G20%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Syncope and collapse' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.8 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'R55%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Fracture of rib sternum and thoracic spine' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.8 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'S22%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other functional intestinal disorders' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.8 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'K59%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Acute renal failure' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.8 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'N17%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Decubitus ulcer' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.7 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'L89%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Carrier of infectious disease' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.7 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'Z22%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Streptococcus and staphylococcus' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.7 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'B95%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Ulcer of lower limb' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.6 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'L97%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other symptoms involving general sensations and perceptions' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.6 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'R44%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Duodenal ulcer' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.6 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'K26%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Hypotension' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.6 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'I95%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Unspecified renal failure' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.6 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'N19%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other septicaemia' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.6 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'A41%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Personal history of other diseases and conditions' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.5 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'Z87%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Respiratory failure' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.5 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'J96%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Exposure to unspecified factor' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.5 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'X59%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other arthrosis' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.5 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'M19%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Epilepsy' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.5 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'G40%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Osteoporosis without pathological fracture' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.4 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'M81%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Fracture of femur' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.4 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'S72%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Fracture of lumbar spine and pelvis' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.4 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'S32%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other disorders of pancreatic internal secretion' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.4 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'E16%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Abnormal results of function studies' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.4 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'R94%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Chronic renal failure' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.4 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'N18%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Retention of urine' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.3 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'R33%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Unknown and unspecified causes of morbidity' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.3 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'R69%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other disorders of kidney and ureter' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.3 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'N28%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Unspecified urinary incontinence' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.2 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'R32%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other degenerative diseases of nervous system' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.2 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'G31%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Nosocomial condition' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.2 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'Y95%';
--completed from here
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other and unspecified injuries of head' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.2 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'S09%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Symptoms and signs involving emotional state' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.2 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'R45%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Transient cerebral ischaemic attacks' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.2 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'G45%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Problems related to careprovider dependency' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.1 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'Z74%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other soft tissue disorders not elsewhere classified' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.1 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'M79%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Fall involving bed' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.1 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'W06%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Open wound of head' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.1 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'S01%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other bacterial intestinal infections' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.1 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'A04%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Infectious Diarrhoea and gastroenteritis' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.1 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'A09%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Pneumonia organism unspecified' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.1 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'J18%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Pneumonitis due to solids and liquids' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.0 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'J69%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Speech disturbances not elsewhere classified' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.0 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'R47%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Vitamin D deficiency' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.0 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'E55%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Artificial opening status' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.0 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'Z93%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Gangrene not elsewhere classified' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	1.0 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'R02%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Symptoms and signs concerning food and fluid intake' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.9 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'R63%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other hearing loss' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.9 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'H91%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Fall on and from stairs and steps' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.9 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'W10%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Fall on same level from slipping tripping and stumbling' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.9 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'W01%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Thyrotoxicosis' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.9 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'E05%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Scoliosis' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.9 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'M41%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Dysphagia' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.8 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'R13%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Dependence on enabling machines and devices' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.8 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'Z99%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Agent resistant to penicillin and related antibiotics' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.8 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'U80%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Osteoporosis with pathological fracture' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.8 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'M80%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other diseases of digestive system' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.8 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'K92%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Cerebral Infarction' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.8 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'I63%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Calculus of kidney and ureter' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.7 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'N20%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Mental and behavioural disorders due to use of alcohol' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.7 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'F10%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other medical procedures causing abnormal reaction' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.7 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'Y84%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Abnormalities of heart beat' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.7 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'R00%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Unspecified acute lower respiratory infection' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.7 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'J22%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Problems related to lifemanagement difficulty' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.6 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'Z73%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other abnormal findings of blood chemistry' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.6 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'R79%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Personal history of riskfactors' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.5 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'Z91%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Open wound of forearm' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.5 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'S51%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Depressive episode' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.5 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'F32%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Spinal stenosis secondary code only' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.5 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'M48%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Disorders of mineral metabolism' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.4 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'E83%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Polyarthrosis' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.4 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'M15%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other anaemias' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.4 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'D64%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other local infections of skin and subcutaneous tissue' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.4 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'L08%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Nausea and vomiting' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.3 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'R11%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Other noninfective gastroenteritis and colitis' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.3 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'K52%';
INSERT INTO hfrs_scoring (
	hfrs_category,
	hfrs_icd10_code,
	hfrs_concept_id,
	hfrs_score
	)
SELECT CAST('Fever of unknown origin' AS VARCHAR(255)) AS hfrs_category,
	CAST(source_code AS VARCHAR(255)),
	target_concept_id,
	0.1 AS hfrs_score
FROM (
	SELECT source.concept_code AS source_code,
		target.concept_id AS target_concept_id
	FROM cdm.concept_relationship
	INNER JOIN cdm.concept source
		ON source.concept_id = concept_relationship.concept_id_1
	INNER JOIN cdm.concept target
		ON target.concept_id = concept_relationship.concept_id_2
	WHERE source.vocabulary_id = 'ICD10'
		AND target.vocabulary_id = 'SNOMED'
		AND relationship_id = 'Maps to'
	) source_to_concept_map
WHERE source_code LIKE 'R50%';
--completed until here
-- Feature construction
CREATE TEMP TABLE cov
AS
SELECT
CAST(1000 + 1 AS BIGINT) AS covariate_id,
	row_id,
	SUM(max_score) AS covariate_value
FROM
(
	SELECT hfrs_category,
		MAX(hfrs_score) AS max_score,
		cohort.row_id AS row_id
	FROM cohort cohort
	INNER JOIN cdm.condition_era condition_era
		ON cohort.subject_id = condition_era.person_id
	INNER JOIN hfrs_scoring hfrs_scoring
		ON condition_concept_id = hfrs_scoring.hfrs_concept_id
	WHERE condition_era_start_date <= (cohort.cohort_start_date + 0*INTERVAL'1 day')
	GROUP BY cohort.row_id,
		hfrs_category
	) temp
GROUP BY row_id
;
ANALYZE cov
;
TRUNCATE TABLE hfrs_scoring;
DROP TABLE hfrs_scoring;
-- Reference construction
INSERT INTO cov_ref (
	covariate_id,
	covariate_name,
	analysis_id,
	concept_id
	)
SELECT covariate_id,
	CAST('Hospital Frailty Risk Score (hfrs)' AS VARCHAR(512)) AS covariate_name,
	1 AS analysis_id,
	0 AS concept_id
FROM (
	SELECT DISTINCT covariate_id
	FROM cov
	) t1;
INSERT INTO analysis_ref (
	analysis_id,
	analysis_name,
	domain_id,
	start_day,
	end_day,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	CAST(NULL AS INT) AS start_day,
	0 AS end_day,
	CAST('N' AS VARCHAR(1)) AS is_binary,
	CAST('Y' AS VARCHAR(1)) AS missing_means_zero;


-- ---- sql_server/IncludeDescendants.sql ----
/************************************************************************
Copyright 2026 Observational Health Data Sciences and Informatics
This file is part of FeatureExtraction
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
INSERT INTO include_concepts (concept_id)
SELECT descendant_concept_id 
FROM include_concepts this_table
INNER JOIN cdm.concept_ancestor
ON concept_id = ancestor_concept_id
WHERE concept_id != descendant_concept_id;


-- ---- sql_server/MeasObsValueAsConcept.sql ----
-- Feature construction
-- For description of covariate_id computation, see extras/TestHashForPostcoordinatedConcepts.R
DROP TABLE IF EXISTS temp_features;
DROP TABLE IF EXISTS no_collisions;
	CREATE TEMP TABLE temp_features
AS
SELECT
@domain_concept_id,
		value_as_concept_id,
	(CAST(@domain_concept_id * 2654435769 / 4096 AS BIGINT) & 1048575)*4194304000 +
    (CAST(value_as_concept_id * 2654435769 / 1024 AS BIGINT) & 4194303)*1000 + 
	1 AS covariate_id,
		cohort.row_id AS row_id
FROM
cohort cohort
	INNER JOIN cdm.@domain_table
		ON cohort.subject_id = @domain_table.person_id
	WHERE @domain_start_date <= (cohort.cohort_start_date + 0*INTERVAL'1 day')
				AND @domain_start_date >= (cohort.cohort_start_date + -365*INTERVAL'1 day')
		AND @domain_concept_id != 0
		AND value_as_concept_id IS NOT NULL
		AND value_as_concept_id != 0
		AND @domain_concept_id NOT IN (SELECT id FROM @excluded_concept_table)
		AND @domain_concept_id IN (SELECT id FROM @included_concept_table)
WHERE (CAST(@domain_concept_id AS BIGINT) * 10000) + (range_group * 1000) + 1 IN (SELECT id FROM FALSE)
GROUP BY @domain_concept_id,
	value_as_concept_id
	,cohort.row_id
;
ANALYZE temp_features
	;
CREATE TEMP TABLE no_collisions
AS
SELECT
covariate_id,
	MIN(@domain_concept_id) AS @domain_concept_id,
	MIN(value_as_concept_id) AS value_as_concept_id,
	COUNT(*) - 1 AS collisions
FROM
(
	SELECT DISTINCT 
		covariate_id,
		@domain_concept_id,
		value_as_concept_id
	FROM temp_features
	) tmp
GROUP BY covariate_id;
ANALYZE no_collisions
;
CREATE TEMP TABLE cov
AS
SELECT
temp_features.covariate_id,
	row_id,
	1 AS covariate_value 
FROM
temp_features temp_features
INNER JOIN no_collisions no_collisions
  ON temp_features.covariate_id = no_collisions.covariate_id
    AND temp_features.@domain_concept_id = no_collisions.@domain_concept_id
    AND temp_features.value_as_concept_id = no_collisions.value_as_concept_id;
ANALYZE cov
;
-- Reference construction
INSERT INTO cov_ref (
	covariate_id,
	covariate_name,
	analysis_id,
	concept_id,
	value_as_concept_id,
	collisions
	)
SELECT covariate_id,
	CAST(CONCAT('@domain_table during day -365 through 0 days relative to index: ', 
							CASE WHEN c1.concept_name IS NULL THEN 'Unknown concept' ELSE c1.concept_name END, 
							' = ', 
							CASE WHEN c2.concept_name IS NULL THEN 'Unknown concept' ELSE c2.concept_name END
			 ) AS VARCHAR(512)) AS covariate_name,
	1 AS analysis_id,
	no_collisions.@domain_concept_id AS concept_id,
	no_collisions.value_as_concept_id AS concept_id,
	no_collisions.collisions
FROM (
	SELECT covariate_id,
	  @domain_concept_id,
	  value_as_concept_id,
	  collisions
	FROM no_collisions
	) no_collisions
LEFT JOIN cdm.concept c1
	ON c1.concept_id = no_collisions.@domain_concept_id
LEFT JOIN cdm.concept c2
	ON c2.concept_id = no_collisions.value_as_concept_id;
INSERT INTO analysis_ref (
	analysis_id,
	analysis_name,
	domain_id,
	start_day,
	end_day,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	-365 AS start_day,
	0 AS end_day,
	CAST('Y' AS VARCHAR(1)) AS is_binary,
	CAST(NULL AS VARCHAR(1)) AS missing_means_zero;
TRUNCATE TABLE temp_features;
DROP TABLE temp_features;
TRUNCATE TABLE no_collisions;
DROP TABLE no_collisions;


-- ---- sql_server/MeasurementRangeGroup.sql ----
-- Feature construction
CREATE TEMP TABLE cov
AS
SELECT
(CAST(measurement_concept_id AS BIGINT) * 10000) + (range_group * 1000) + 1 AS covariate_id,
	row_id,
	1 AS covariate_value 
FROM
(
	SELECT measurement_concept_id,
		CASE 
			WHEN value_as_number < range_low THEN 1
			WHEN value_as_number > range_high THEN 3
			ELSE 2
		END AS range_group,		
		cohort.row_id AS row_id
	FROM cohort cohort
	INNER JOIN cdm.measurement
		ON cohort.subject_id = measurement.person_id
	WHERE measurement_date <= (cohort.cohort_start_date + 0*INTERVAL'1 day')
				AND measurement_date >= (cohort.cohort_start_date + -365*INTERVAL'1 day')
		AND measurement_concept_id != 0
		AND range_low IS NOT NULL
		AND range_high IS NOT NULL
		AND measurement_concept_id NOT IN (SELECT id FROM @excluded_concept_table)
		AND measurement_concept_id IN (SELECT id FROM @included_concept_table)
) grouped_2
WHERE (CAST(measurement_concept_id AS BIGINT) * 10000) + (range_group * 1000) + 1 IN (SELECT id FROM FALSE)
GROUP BY measurement_concept_id,
	range_group
	,row_id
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
	CAST(CONCAT('measurement ', range_name, ' during day -365 through 0 days relative to index: ', CASE WHEN concept_name IS NULL THEN 'Unknown concept' ELSE concept_name END) AS VARCHAR(512)) AS covariate_name,
	1 AS analysis_id,
	CAST(FLOOR(covariate_id / 10000.0) AS INT) AS concept_id
FROM (
	SELECT DISTINCT covariate_id,
	   CASE 
			WHEN FLOOR(covariate_id / 1000.0) - (FLOOR(covariate_id / 10000.0) * 10) = 1 THEN 'below normal range'
			WHEN FLOOR(covariate_id / 1000.0) - (FLOOR(covariate_id / 10000.0) * 10) = 2 THEN 'within normal range'
			WHEN FLOOR(covariate_id / 1000.0) - (FLOOR(covariate_id / 10000.0) * 10) = 3 THEN 'above normal range'
	  END AS range_name
	FROM cov
	) t1
LEFT JOIN cdm.concept
	ON concept_id = FLOOR(covariate_id / 10000.0);
INSERT INTO analysis_ref (
	analysis_id,
	analysis_name,
	domain_id,
	start_day,
	end_day,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	-365 AS start_day,
	0 AS end_day,
	CAST('Y' AS VARCHAR(1)) AS is_binary,
	CAST(NULL AS VARCHAR(1)) AS missing_means_zero;


-- ---- sql_server/MeasurementValue.sql ----
DROP TABLE IF EXISTS meas_cov;
CREATE TEMP TABLE meas_cov
AS
SELECT
DISTINCT measurement_concept_id,
  unit_concept_id,
  CAST((CAST(measurement_concept_id AS BIGINT) * 1000000) + ((unit_concept_id - (FLOOR(unit_concept_id / 1000) * 1000)) * 1000) + 1 AS BIGINT) AS covariate_id
FROM
cdm.measurement
WHERE value_as_number IS NOT NULL
		AND measurement_concept_id NOT IN (SELECT id FROM @excluded_concept_table)
		AND measurement_concept_id IN (SELECT id FROM @included_concept_table)
		AND CAST((CAST(measurement_concept_id AS BIGINT) * 1000000) + ((unit_concept_id - (FLOOR(unit_concept_id / 1000) * 1000)) * 1000) + 1 AS BIGINT) IN (SELECT id FROM FALSE)
;
ANALYZE meas_cov
; 
-- Feature construction
DROP TABLE IF EXISTS meas_val_data;
CREATE TEMP TABLE meas_val_data
AS
SELECT
row_id,
	covariate_id,
	value_as_number
FROM
(
	SELECT 
		cohort.row_id AS row_id,
		ROW_NUMBER() OVER (PARTITION BY cohort.row_id, measurement.measurement_concept_id ORDER BY measurement_date DESC, measurement.unit_concept_id, value_as_number) AS rn,
		covariate_id,
		value_as_number
	FROM cohort cohort
	INNER JOIN cdm.measurement
		ON cohort.subject_id = measurement.person_id
	INNER JOIN meas_cov meas_cov
		ON meas_cov.measurement_concept_id = measurement.measurement_concept_id 
			AND meas_cov.unit_concept_id = measurement.unit_concept_id 
	WHERE measurement_date <= (cohort.cohort_start_date + 0*INTERVAL'1 day')
	AND measurement_date >= (cohort.cohort_start_date + -365*INTERVAL'1 day')
		AND measurement.measurement_concept_id != 0
		AND value_as_number IS NOT NULL 			
) temp
WHERE rn = 1;
ANALYZE meas_val_data
;	
CREATE TEMP TABLE cov
AS
SELECT
covariate_id,
	row_id,
	value_as_number AS covariate_value 
FROM
meas_val_data raw_data;
ANALYZE cov
;
-- Reference construction
INSERT INTO cov_ref (
	covariate_id,
	covariate_name,
	analysis_id,
	concept_id
	)
SELECT temp.covariate_id,
	CAST(CASE WHEN unit_concept.concept_id = 0 THEN
		CONCAT('measurement value during day -365 through 0 days relative to index: ', measurement_concept.concept_name, ' (Unknown unit)')
	ELSE 	
		CONCAT('measurement value during day -365 through 0 days relative to index: ', measurement_concept.concept_name, ' (', unit_concept.concept_name, ')')
	END AS VARCHAR(512)) AS covariate_name,
	1 AS analysis_id,
	covariate_ids.measurement_concept_id AS concept_id
FROM (
	SELECT DISTINCT covariate_id
	FROM cov
	) temp
INNER JOIN meas_cov covariate_ids
	ON covariate_ids.covariate_id = temp.covariate_id
LEFT JOIN cdm.concept measurement_concept
	ON covariate_ids.measurement_concept_id = measurement_concept.concept_id
LEFT JOIN cdm.concept unit_concept
	ON covariate_ids.unit_concept_id = unit_concept.concept_id;
INSERT INTO analysis_ref (
	analysis_id,
	analysis_name,
	domain_id,
	start_day,
	end_day,
	is_binary,
	missing_means_zero
	)
SELECT 1 AS analysis_id,
	CAST('@analysis_name' AS VARCHAR(512)) AS analysis_name,
	CAST('@domain_id' AS VARCHAR(20)) AS domain_id,
	CAST(NULL AS INT) AS start_day,
	CAST(NULL AS INT) AS end_day,
	CAST('N' AS VARCHAR(1)) AS is_binary,
	CAST('N' AS VARCHAR(1)) AS missing_means_zero;
TRUNCATE TABLE meas_cov;
DROP TABLE meas_cov;


-- ---- sql_server/RemoveCovariateTempTables.sql ----
/************************************************************************
Copyright 2026 Observational Health Data Sciences and Informatics
This file is part of FeatureExtraction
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
TRUNCATE TABLE cov;
DROP TABLE cov;
TRUNCATE TABLE cov_ref;
DROP TABLE cov_ref;


-- ---- sql_server/covariateCohorts.sql ----
/************************
File covariateCohorts.sql
*************************/
DROP TABLE IF EXISTS results.cohort;
CREATE TABLE results.cohort (
	cohort_definition_id INT,
	subject_id BIGINT,
	cohort_start_date DATE,
	cohort_end_date DATE
	);
INSERT INTO results.cohort (
	cohort_definition_id,
	subject_id,
	cohort_start_date,
	cohort_end_date
	)
SELECT 1,
	person_id,
	MIN(drug_era_start_date),
	MIN(drug_era_end_date)
FROM cdm.drug_era
WHERE drug_concept_id = 1124300 --diclofenac
GROUP BY person_id;
INSERT INTO results.cohort (
	cohort_definition_id,
	subject_id,
	cohort_start_date,
	cohort_end_date
	)
SELECT 2,
	condition_occurrence.person_id,
	MIN(condition_start_date),
	MIN(observation_period_end_date)
FROM cdm.condition_occurrence
INNER JOIN cdm.drug_exposure
	ON condition_occurrence.person_id = drug_exposure.person_id
		AND drug_exposure_start_date >= condition_start_date
		AND drug_exposure_start_date < (condition_start_date + 30*INTERVAL'1 day')
INNER JOIN cdm.observation_period
	ON condition_occurrence.person_id = observation_period.person_id
		AND condition_start_date >= observation_period_start_date
		AND condition_start_date <= observation_period_end_date
WHERE condition_concept_id IN (
		SELECT descendant_concept_id
		FROM cdm.concept_ancestor
		WHERE ancestor_concept_id = 201826 -- Type 2 diabetes mellitus
		)
	AND drug_concept_id IN (
		SELECT descendant_concept_id
		FROM cdm.concept_ancestor
		WHERE ancestor_concept_id = 21600712 -- DRUGS USED IN DIABETES (ATC A10)
		)
GROUP BY condition_occurrence.person_id;


-- ---- sql_server/unit_tests/createTestingData.sql ----
CREATE TABLE cohort
 AS
SELECT
first_use.*
FROM
(
  SELECT drug_concept_id AS cohort_definition_id,
  	MIN(drug_era_start_date) AS cohort_start_date,
  	MIN(drug_era_end_date) AS cohort_end_date,
  	person_id AS subject_id
  FROM cdm.drug_era
  WHERE drug_concept_id = 1118084-- celecoxib
    OR drug_concept_id = 1124300 --diclofenac
  GROUP BY drug_concept_id, 
    person_id
) first_use 
INNER JOIN cdm.observation_period
  ON first_use.subject_id = observation_period.person_id
  AND cohort_start_date >= observation_period_start_date
  AND cohort_end_date <= observation_period_end_date
WHERE (CAST(cohort_start_date AS DATE) - CAST(observation_period_start_date AS DATE)) >= 365
;
DROP TABLE IF EXISTS results.FALSE_attribute_table;
DROP TABLE IF EXISTS results.@attribute_definition_table;
CREATE TABLE results.FALSE_attribute_table
 AS
SELECT
cohort_definition_id,
    subject_id,
	cohort_start_date,
	1 AS attribute_definition_id,
	(CAST(cohort_start_date AS DATE) - CAST(observation_period_start_date AS DATE)) AS value_as_number
FROM
cohort cohort
INNER JOIN cdm.observation_period op
	ON op.person_id = cohort.subject_id
WHERE cohort.cohort_start_date >= op.observation_period_start_date
	AND cohort.cohort_start_date <= op.observation_period_end_date
	AND cohort.cohort_definition_id IN (-1s)
;
CREATE TABLE results.@attribute_definition_table
 AS
SELECT
1 AS attribute_definition_id,
  'Length of observation in days' AS attribute_name
;


-- ---- sql_server/unit_tests/dropTestingData.sql ----
DROP TABLE IF EXISTS cohort;
DROP TABLE IF EXISTS results.FALSE_attribute_table;
DROP TABLE IF EXISTS results.@attribute_definition_table;


