-- TreatmentPatterns runtime SQL (217 unique statements captured from a duckdb Eunomia CDM via capture_runtime_sql.R; duckdb dialect)

-- ---- statement 1 ----
SELECT keyword_name FROM duckdb_keywords();

-- ---- statement 2 ----
SELECT * FROM arguments WHERE FALSE;

-- ---- statement 3 ----
CREATE  TABLE arguments AS SELECT #1,#2 FROM _duckdb_write_view_matriuejrg;

-- ---- statement 4 ----
SELECT * FROM analyses WHERE FALSE;

-- ---- statement 5 ----
CREATE  TABLE analyses AS SELECT #1,#2 FROM _duckdb_write_view_lgghgjzakn;

-- ---- statement 6 ----
SELECT * FROM metadata WHERE FALSE;

-- ---- statement 7 ----
CREATE  TABLE metadata AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_cyezlxpfao;

-- ---- statement 8 ----
SELECT *
FROM cdm_source;

-- ---- statement 9 ----
SELECT * FROM cdm_source_info WHERE FALSE;

-- ---- statement 10 ----
CREATE  TABLE cdm_source_info AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9,#10 FROM _duckdb_write_view_punpdxbtfw;

-- ---- statement 11 ----
SELECT TRY_CAST(COUNT(*) AS INTEGER) AS n
FROM study_cohorts
GROUP BY subject_id;

-- ---- statement 12 ----
SELECT * FROM attrition WHERE FALSE;

-- ---- statement 13 ----
CREATE  TABLE attrition AS SELECT #1,#2,#3,#4,#5 FROM _duckdb_write_view_bjgeilyemg;

-- ---- statement 14 ----
SELECT *
FROM attrition q01
WHERE (0 = 1);

-- ---- statement 15 ----
SELECT * FROM dbplyr_wNZUGq1kjQ WHERE FALSE;

-- ---- statement 16 ----
CREATE TEMPORARY TABLE dbplyr_wNZUGq1kjQ AS SELECT #1,#2,#3,#4,#5 FROM _duckdb_write_view_pqxzdunjvd;

-- ---- statement 17 ----
CREATE TABLE fnxmkdzgrophatew AS SELECT *
FROM attrition

UNION ALL

SELECT *
FROM dbplyr_wNZUGq1kjQ;

-- ---- statement 18 ----
DROP TABLE attrition;

-- ---- statement 19 ----
ALTER TABLE fnxmkdzgrophatew RENAME TO attrition;

-- ---- statement 20 ----
SELECT current_setting('memory_limit');

-- ---- statement 21 ----
SELECT table_name FROM information_schema.tables WHERE table_schema = 'main';

-- ---- statement 22 ----
CREATE TABLE main.tp_temp_tbl AS SELECT
  cohort_definition_id,
  subject_id,
  subject_id_origin,
  TRY_CAST((CAST(datediff('day', temp_date, cohort_start_date) AS INTEGER)) AS INTEGER) AS cohort_start_date,
  TRY_CAST((CAST(datediff('day', temp_date, cohort_end_date) AS INTEGER)) AS INTEGER) AS cohort_end_date,
  age,
  sex
FROM (
  SELECT q01.*, TRY_CAST('1970-01-01' AS DATE) AS temp_date
  FROM (
    SELECT
      cohort_definition_id,
      subject_id,
      cohort_start_date,
      cohort_end_date,
      TRY_CAST(subject_id_origin AS TEXT) AS subject_id_origin,
      gender_concept_id,
      year_of_birth,
      month_of_birth,
      day_of_birth,
      birth_datetime,
      race_concept_id,
      ethnicity_concept_id,
      location_id,
      provider_id,
      care_site_id,
      person_source_value,
      gender_source_value,
      gender_source_concept_id,
      race_source_value,
      race_source_concept_id,
      ethnicity_source_value,
      ethnicity_source_concept_id,
      concept_name AS sex,
      domain_id,
      vocabulary_id,
      concept_class_id,
      standard_concept,
      concept_code,
      valid_start_date,
      valid_end_date,
      invalid_reason,
      date_of_birth,
      age
    FROM (
      SELECT
        q01.*,
        FLOOR((date_part('year', cohort_start_date) * 10000 + date_part('month', cohort_start_date) * 100 + date_part('day', cohort_start_date) -
(date_part('year', date_of_birth) * 10000 + date_part('month', date_of_birth) * 100 + date_part('day', date_of_birth))) / 10000) AS age
      FROM (
        SELECT
          q01.*,
          TRY_CAST(CONCAT_WS('', TRY_CAST(year_of_birth AS TEXT), '-01-01') AS DATE) AS date_of_birth
        FROM (
          SELECT
            "...1".*,
            gender_concept_id,
            year_of_birth,
            month_of_birth,
            day_of_birth,
            birth_datetime,
            race_concept_id,
            ethnicity_concept_id,
            location_id,
            provider_id,
            care_site_id,
            person_source_value,
            gender_source_value,
            gender_source_concept_id,
            race_source_value,
            race_source_concept_id,
            ethnicity_source_value,
            ethnicity_source_concept_id,
            concept_name,
            domain_id,
            vocabulary_id,
            concept_class_id,
            standard_concept,
            concept_code,
            valid_start_date,
            valid_end_date,
            invalid_reason
          FROM (
            SELECT study_cohorts.*, subject_id AS subject_id_origin
            FROM study_cohorts
            WHERE
              (cohort_definition_id IN (2, 3, 4)) AND
              ((CAST(datediff('day', cohort_start_date, cohort_end_date) AS INTEGER)) >= 0.0)
          ) "...1"
          INNER JOIN person
            ON ("...1".subject_id_origin = person.person_id)
          INNER JOIN concept
            ON (person.gender_concept_id = concept.concept_id)
        ) q01
      ) q01
    ) q01
  ) q01
) q01;

-- ---- statement 23 ----
SELECT * FROM tp_temp_tbl WHERE FALSE;

-- ---- statement 24 ----
SELECT *
FROM tp_temp_tbl q01
WHERE (0 = 1);

-- ---- statement 25 ----
SELECT * FROM cohortTable WHERE FALSE;

-- ---- statement 26 ----
SELECT *
FROM tp_temp_tbl;

-- ---- statement 27 ----
SELECT *
FROM study_cohorts_set;

-- ---- statement 28 ----
SELECT *
FROM study_cohorts_attrition;

-- ---- statement 29 ----
SELECT *
FROM study_cohorts_codelist;

-- ---- statement 30 ----
CREATE TEMPORARY TABLE cohortTable AS SELECT #1,#2,#3,#4,#5,#6,#7 FROM _duckdb_write_view_ffultcgrhw;

-- ---- statement 31 ----
DROP TABLE tp_temp_tbl;

-- ---- statement 32 ----
SELECT *
FROM cohortTable q01
WHERE (0 = 1);

-- ---- statement 33 ----
CREATE TABLE bzlmnhoptvrsdfej AS SELECT
  cohort_definition_id,
  TRY_CAST(MIN(r) OVER (PARTITION BY subject_id_origin) AS INTEGER) AS subject_id,
  subject_id_origin,
  cohort_start_date,
  cohort_end_date,
  age,
  sex
FROM (
  SELECT cohortTable.*, ROW_NUMBER() OVER () AS r
  FROM cohortTable
) q01;

-- ---- statement 34 ----
DROP TABLE cohortTable;

-- ---- statement 35 ----
ALTER TABLE bzlmnhoptvrsdfej RENAME TO cohortTable;

-- ---- statement 36 ----
CREATE TABLE lgwhqactenymdfso AS SELECT
  cohort_definition_id,
  subject_id,
  subject_id_origin,
  cohort_start_date,
  cohort_end_date,
  age,
  sex
FROM (
  SELECT
    q01.*,
    BOOL_OR(cohort_definition_id IN (2.0)) OVER (PARTITION BY subject_id) AS col01
  FROM (
    SELECT
      TRY_CAST(cohort_definition_id AS DOUBLE) AS cohort_definition_id,
      subject_id,
      subject_id_origin,
      cohort_start_date,
      cohort_end_date,
      age,
      sex
    FROM cohortTable
  ) q01
) q01
WHERE (col01);

-- ---- statement 37 ----
ALTER TABLE lgwhqactenymdfso RENAME TO cohortTable;

-- ---- statement 38 ----
SELECT COUNT(*) AS n
FROM cohortTable
GROUP BY subject_id;

-- ---- statement 39 ----
SELECT *
FROM attrition q02
WHERE (0 = 1);

-- ---- statement 40 ----
SELECT * FROM dbplyr_xPM9bjqDlI WHERE FALSE;

-- ---- statement 41 ----
CREATE TEMPORARY TABLE dbplyr_xPM9bjqDlI AS SELECT #1,#2,#3,#4,#5 FROM _duckdb_write_view_soqibaixks;

-- ---- statement 42 ----
CREATE TABLE xzdptyqhjfwvrocu AS SELECT *
FROM attrition

UNION ALL

SELECT *
FROM dbplyr_xPM9bjqDlI;

-- ---- statement 43 ----
ALTER TABLE xzdptyqhjfwvrocu RENAME TO attrition;

-- ---- statement 44 ----
SELECT cohortTable.*
FROM cohortTable
LIMIT 6;

-- ---- statement 45 ----
CREATE TABLE rzwdecqgtlpaxski AS SELECT
  cohort_definition_id AS cohortId,
  subject_id AS personId,
  subject_id_origin,
  cohort_start_date AS startDate,
  cohort_end_date AS endDate,
  age,
  sex
FROM cohortTable;

-- ---- statement 46 ----
ALTER TABLE rzwdecqgtlpaxski RENAME TO cohortTable;

-- ---- statement 47 ----
SELECT * FROM cohorts WHERE FALSE;

-- ---- statement 48 ----
CREATE  TABLE cohorts AS SELECT #1,#2,#3 FROM _duckdb_write_view_iyoogiqxhu;

-- ---- statement 49 ----
SELECT *
FROM cohorts q01
WHERE (0 = 1);

-- ---- statement 50 ----
SELECT cohortName
FROM cohorts
WHERE (cohortId = 2);

-- ---- statement 51 ----
SELECT *
FROM cohortTable q02
WHERE (0 = 1);

-- ---- statement 52 ----
SELECT * FROM currentCohorts WHERE FALSE;

-- ---- statement 53 ----
CREATE TABLE currentCohorts AS SELECT cohortTable.*
FROM cohortTable
INNER JOIN (
  SELECT DISTINCT personId
  FROM cohortTable
  WHERE (cohortId = 2)
) RHS
  ON (cohortTable.personId = RHS.personId);

-- ---- statement 54 ----
SELECT * FROM targetCohorts WHERE FALSE;

-- ---- statement 55 ----
CREATE TABLE targetCohorts AS SELECT q01.*, FLOOR((indexDate / 365.25) + 1970.0) AS indexYear
FROM (
  SELECT
    cohortId,
    personId,
    subject_id_origin,
    startDate,
    CASE
WHEN ('endDate' = 'startDate') THEN (startDate + 0.0)
WHEN ('endDate' = 'endDate') THEN (endDate + 0.0)
END AS endDate,
    age,
    sex,
    'target' AS "type",
    CASE
WHEN ('startDate' = 'startDate') THEN (startDate + 0.0)
WHEN ('startDate' = 'endDate') THEN (endDate + 0.0)
END AS indexDate
  FROM cohortTable
  WHERE (cohortId IN (2))
) q01;

-- ---- statement 56 ----
SELECT *
FROM targetCohorts q01
WHERE (0 = 1);

-- ---- statement 57 ----
CREATE TABLE cuxwijysntmveloz AS SELECT targetCohorts.*, 1.0 AS n_target
FROM targetCohorts;

-- ---- statement 58 ----
DROP TABLE targetCohorts;

-- ---- statement 59 ----
ALTER TABLE cuxwijysntmveloz RENAME TO targetCohorts;

-- ---- statement 60 ----
SELECT * FROM eventCohorts WHERE FALSE;

-- ---- statement 61 ----
CREATE TABLE eventCohorts AS SELECT cohortTable.*, 'event' AS "type"
FROM cohortTable
WHERE (cohortId IN (3, 4));

-- ---- statement 62 ----
SELECT * FROM exitCohorts WHERE FALSE;

-- ---- statement 63 ----
CREATE TABLE exitCohorts AS SELECT cohortTable.*, 'exit' AS "type"
FROM cohortTable
WHERE (FALSE);

-- ---- statement 64 ----
SELECT *
FROM exitCohorts q01
WHERE (0 = 1);

-- ---- statement 65 ----
SELECT COUNT(*) AS n
FROM exitCohorts;

-- ---- statement 66 ----
SELECT *
FROM eventCohorts q01
WHERE (0 = 1);

-- ---- statement 67 ----
CREATE  INDEX idx_zq4fhgwavm3prj8ue97l ON eventCohorts(personId, startDate, endDate);

-- ---- statement 68 ----
SELECT *
FROM targetCohorts q02
WHERE (0 = 1);

-- ---- statement 69 ----
CREATE  INDEX idx_o3rh9bcd58exnla7fm62 ON targetCohorts(personId, indexDate, endDate);

-- ---- statement 70 ----
SELECT *
FROM eventCohorts q03
WHERE (0 = 1);

-- ---- statement 71 ----
SELECT *
FROM targetCohorts q04
WHERE (0 = 1);

-- ---- statement 72 ----
SELECT * FROM cohortTable_2 WHERE FALSE;

-- ---- statement 73 ----
CREATE TABLE cohortTable_2 AS SELECT
  eventCohorts.cohortId AS cohortIdEvent,
  COALESCE(eventCohorts.personId, targetCohorts.personId) AS personId,
  COALESCE(eventCohorts.subject_id_origin, targetCohorts.subject_id_origin) AS subject_id_origin,
  eventCohorts.startDate AS startDateEvent,
  eventCohorts.endDate AS endDateEvent,
  eventCohorts.age AS ageEvent,
  eventCohorts.sex AS sexEvent,
  eventCohorts."type" AS typeEvent,
  targetCohorts.cohortId AS cohortIdTarget,
  targetCohorts.startDate AS startDateTarget,
  targetCohorts.endDate AS endDateTarget,
  targetCohorts.age AS ageTarget,
  targetCohorts.sex AS sexTarget,
  targetCohorts."type" AS typeTarget,
  indexDate,
  indexYear,
  n_target
FROM eventCohorts
FULL JOIN targetCohorts
  ON (
    eventCohorts.personId = targetCohorts.personId AND
    eventCohorts.subject_id_origin = targetCohorts.subject_id_origin AND
    eventCohorts.startDate >= targetCohorts.indexDate AND
    eventCohorts.startDate <= targetCohorts.endDate
  );

-- ---- statement 74 ----
SELECT *
FROM cohortTable_2 q01
WHERE (0 = 1);

-- ---- statement 75 ----
SELECT * FROM treatmentHistory WHERE FALSE;

-- ---- statement 76 ----
CREATE TABLE treatmentHistory AS SELECT q01.*
FROM (
  SELECT
    personId,
    indexYear,
    TRY_CAST(TRY_CAST(eventCohortId AS INTEGER) AS TEXT) AS eventCohortId,
    eventStartDate,
    eventEndDate,
    "type",
    age,
    sex,
    targetCohortId,
    n_target,
    eventEndDate - eventStartDate AS durationEra
  FROM (
    SELECT
      personId,
      indexYear,
      cohortIdEvent AS eventCohortId,
      startDateEvent AS eventStartDate,
      endDateEvent AS eventEndDate,
      typeEvent AS "type",
      ageEvent AS age,
      sexEvent AS sex,
      cohortIdTarget AS targetCohortId,
      n_target
    FROM cohortTable_2
  ) q01
) q01
WHERE (NOT((indexYear IS NULL))) AND (NOT((eventCohortId IS NULL)));

-- ---- statement 77 ----
SELECT *
FROM treatmentHistory q01
WHERE (0 = 1);

-- ---- statement 78 ----
SELECT COUNT(*) AS n
FROM treatmentHistory
GROUP BY personId;

-- ---- statement 79 ----
SELECT * FROM dbplyr_zjmK8WmSml WHERE FALSE;

-- ---- statement 80 ----
CREATE TEMPORARY TABLE dbplyr_zjmK8WmSml AS SELECT #1,#2,#3,#4,#5 FROM _duckdb_write_view_safnukonzc;

-- ---- statement 81 ----
CREATE TABLE uvnrgqexldskatwm AS SELECT *
FROM attrition

UNION ALL

SELECT *
FROM dbplyr_zjmK8WmSml;

-- ---- statement 82 ----
ALTER TABLE uvnrgqexldskatwm RENAME TO attrition;

-- ---- statement 83 ----
SELECT *
FROM attrition;

-- ---- statement 84 ----
SELECT * FROM exitHistory WHERE FALSE;

-- ---- statement 85 ----
CREATE TABLE exitHistory AS SELECT
  personId,
  indexYear,
  eventCohortId,
  eventStartDate,
  eventEndDate,
  age,
  sex,
  targetCohortId,
  n_target,
  durationEra
FROM treatmentHistory
WHERE ("type" = 'exit');

-- ---- statement 86 ----
CREATE TABLE milbedfvxwnujspt AS SELECT treatmentHistory.*
FROM treatmentHistory
WHERE ("type" = 'event');

-- ---- statement 87 ----
DROP TABLE treatmentHistory;

-- ---- statement 88 ----
ALTER TABLE milbedfvxwnujspt RENAME TO treatmentHistory;

-- ---- statement 89 ----
SELECT * FROM labels WHERE FALSE;

-- ---- statement 90 ----
CREATE TABLE labels AS SELECT *
FROM cohorts;

-- ---- statement 91 ----
SELECT * FROM dbplyr_ztfdvuhcPj WHERE FALSE;

-- ---- statement 92 ----
CREATE TEMPORARY TABLE dbplyr_ztfdvuhcPj AS SELECT #1,#2,#3,#4,#5 FROM _duckdb_write_view_legzvnmhjt;

-- ---- statement 93 ----
CREATE TABLE nycukmjozwlbtqdi AS SELECT *
FROM attrition

UNION ALL

SELECT *
FROM dbplyr_ztfdvuhcPj;

-- ---- statement 94 ----
ALTER TABLE nycukmjozwlbtqdi RENAME TO attrition;

-- ---- statement 95 ----
CREATE TABLE gqfhxeculvkbojat AS SELECT
  q01.*,
  CASE
WHEN ("row" = MAX("row") OVER (PARTITION BY personId, eventCohortId, n_target)) THEN eventEndDate
END AS end_date
FROM (
  SELECT
    q01.*,
    CASE
WHEN (flag = 1.0 AND diff <= 30.0) THEN (ROW_NUMBER() OVER (PARTITION BY personId, eventCohortId, n_target ORDER BY eventStartDate, eventEndDate))
ELSE 0.0
END AS "row"
  FROM (
    SELECT
      personId,
      indexYear,
      eventCohortId,
      eventStartDate,
      eventEndDate,
      "type",
      age,
      sex,
      targetCohortId,
      n_target,
      durationEra,
      diff,
      CASE
WHEN (LEAD(flag, 1, NULL) OVER (PARTITION BY personId, eventCohortId, n_target ORDER BY eventStartDate, eventEndDate) = 1.0 OR flag = 1.0) THEN 1.0
ELSE 0.0
END AS flag
    FROM (
      SELECT q01.*, CASE WHEN (diff <= 30.0) THEN 1.0 ELSE 0.0 END AS flag
      FROM (
        SELECT
          treatmentHistory.*,
          eventStartDate - LAG(eventEndDate, 1, NULL) OVER (PARTITION BY personId, eventCohortId, n_target ORDER BY eventStartDate, eventEndDate) AS diff
        FROM treatmentHistory
      ) q01
    ) q01
  ) q01
) q01;

-- ---- statement 96 ----
ALTER TABLE gqfhxeculvkbojat RENAME TO treatmentHistory;

-- ---- statement 97 ----
SELECT flag
FROM treatmentHistory;

-- ---- statement 98 ----
CREATE TABLE cwxyrlviqmsfbpjn AS SELECT
  personId,
  indexYear,
  eventCohortId,
  eventStartDate,
  eventEndDate,
  "type",
  age,
  sex,
  targetCohortId,
  n_target,
  durationEra
FROM treatmentHistory;

-- ---- statement 99 ----
ALTER TABLE cwxyrlviqmsfbpjn RENAME TO treatmentHistory;

-- ---- statement 100 ----
SELECT * FROM dbplyr_yJ7FsT26sx WHERE FALSE;

-- ---- statement 101 ----
CREATE TEMPORARY TABLE dbplyr_yJ7FsT26sx AS SELECT #1,#2,#3,#4,#5 FROM _duckdb_write_view_xbmyibstrw;

-- ---- statement 102 ----
CREATE TABLE wncrldsemgfupvtz AS SELECT *
FROM attrition

UNION ALL

SELECT *
FROM dbplyr_yJ7FsT26sx;

-- ---- statement 103 ----
ALTER TABLE wncrldsemgfupvtz RENAME TO attrition;

-- ---- statement 104 ----
CREATE TABLE dviowxqengbtfcjs AS SELECT
  personId,
  indexYear,
  eventCohortId,
  eventStartDate,
  eventEndDate,
  "type",
  age,
  sex,
  targetCohortId,
  n_target,
  durationEra,
  sortOrder,
  CASE
WHEN ((gapPrevious IS NULL) AND eventEndDate = LEAD(eventEndDate, 1, NULL) OVER (ORDER BY sortOrder)) THEN (LEAD(gapPrevious, 1, NULL) OVER (ORDER BY sortOrder))
ELSE gapPrevious
END AS gapPrevious,
  allRows
FROM (
  SELECT
    q01.*,
    CASE WHEN (gapPrevious < 0.0) THEN (ROW_NUMBER() OVER (ORDER BY sortOrder)) WHEN NOT (gapPrevious < 0.0) THEN NULL END AS allRows
  FROM (
    SELECT
      q01.*,
      eventStartDate - LAG(eventEndDate, 1, -365.0 * 1000000.0) OVER (PARTITION BY personId, n_target ORDER BY sortOrder) AS gapPrevious
    FROM (
      SELECT
        treatmentHistory.*,
        TRY_CAST(eventStartDate AS DOUBLE) + ((TRY_CAST(eventEndDate AS DOUBLE) * ROW_NUMBER() OVER (ORDER BY eventStartDate, eventEndDate, eventCohortId)) / COUNT(*) OVER ()) * (POW(10.0, -6.0)) AS sortOrder
      FROM treatmentHistory
    ) q01
  ) q01
) q01;

-- ---- statement 105 ----
ALTER TABLE dviowxqengbtfcjs RENAME TO treatmentHistory;

-- ---- statement 106 ----
SELECT allRows
FROM (
  SELECT
    treatmentHistory.*,
    ROW_NUMBER() OVER (PARTITION BY personId, n_target ORDER BY sortOrder) AS col01
  FROM treatmentHistory
  WHERE (NOT((allRows IS NULL)))
) q01
WHERE (col01 = 1.0);

-- ---- statement 107 ----
CREATE TABLE heidnlxkvumrqgcp AS SELECT
  personId,
  indexYear,
  eventCohortId,
  eventStartDate,
  eventEndDate,
  "type",
  age,
  sex,
  targetCohortId,
  n_target,
  durationEra,
  sortOrder,
  gapPrevious,
  CASE
WHEN (ROW_NUMBER() OVER () IN (558.0, 97.0, 1468.0, 2370.0, 2072.0, 1406.0, 876.0, 849.0, 3172.0, 1129.0, 2205.0, 769.0, 1935.0, 786.0, 3058.0, 2474.0, 2656.0, 149.0, 3015.0, 1208.0, 936.0, 2665.0, 1355.0, 669.0, 1018.0, 319.0, 246.0, 1589.0, 1472.0, 3165.0, 820.0, 2847.0, 318.0, 1058.0, 499.0, 1768.0, 1937.0, 2611.0, 1308.0, 2792.0, 139.0, 1866.0, 1068.0, 437.0, 590.0, 2466.0, 421.0, 2859.0, 2089.0, 1977.0, 1380.0, 697.0, 1976.0, 1886.0, 2160.0, 910.0, 2724.0, 997.0, 1656.0, 2423.0, 2470.0, 3010.0, 845.0, 2651.0, 1212.0, 2775.0, 2941.0, 1238.0, 2839.0, 2218.0, 678.0, 179.0, 158.0, 2723.0, 566.0, 2667.0, 3155.0, 1148.0, 452.0, 540.0, 2103.0, 1593.0, 2491.0, 2280.0, 2767.0, 523.0, 2842.0, 1736.0, 1524.0, 2151.0, 631.0, 3169.0, 2269.0, 2453.0, 2998.0, 3076.0, 1538.0, 2927.0, 3014.0, 3107.0, 1409.0, 2116.0, 1273.0, 281.0, 2042.0, 2778.0, 1357.0, 2461.0, 1979.0, 2823.0, 2410.0, 1535.0, 2460.0, 1338.0, 2736.0, 2745.0, 2604.0, 951.0, 367.0, 2080.0, 2074.0, 2609.0, 446.0, 1035.0, 1783.0, 2212.0, 1836.0, 2009.0, 1395.0, 1953.0, 721.0, 2589.0, 2481.0, 1872.0, 3123.0, 2112.0, 461.0, 2878.0, 2217.0, 2987.0, 2681.0, 2210.0, 1842.0, 4.0, 1857.0, 1358.0, 2358.0, 2086.0, 2459.0, 574.0, 2511.0, 1712.0, 1543.0, 2781.0, 1565.0, 2201.0, 2856.0, 495.0, 1657.0, 2557.0, 814.0, 1578.0, 2336.0, 2669.0, 1282.0, 926.0, 255.0, 1522.0, 2047.0, 1420.0, 398.0, 846.0, 778.0, 734.0, 196.0, 2109.0, 1304.0, 1482.0, 1590.0, 91.0, 925.0, 2479.0, 2696.0, 304.0, 1254.0, 2561.0, 2048.0, 1759.0, 2800.0, 2685.0, 1106.0, 3119.0, 2198.0, 2324.0, 931.0, 2318.0, 2142.0, 22.0, 822.0, 1171.0, 1123.0, 180.0, 938.0, 2993.0, 1678.0, 914.0, 3157.0, 1789.0, 2821.0, 3087.0, 3031.0, 1364.0, 2095.0, 2166.0, 2250.0, 1892.0, 2342.0, 1550.0, 2816.0, 2216.0, 1991.0, 219.0, 2977.0, 2121.0, 2539.0, 1225.0, 2585.0, 1388.0, 2430.0, 2689.0, 2746.0, 3101.0, 3177.0, 1740.0, 1470.0, 920.0, 2181.0, 2559.0, 2827.0, 552.0, 832.0, 35.0, 1533.0, 2876.0, 2381.0, 210.0, 2329.0, 3115.0, 2498.0, 1739.0, 1570.0, 2188.0, 1164.0, 1179.0, 2674.0, 3006.0, 1118.0, 2524.0, 478.0, 2463.0, 2334.0, 401.0, 2885.0, 1944.0, 405.0, 1059.0, 2440.0, 1765.0, 2319.0, 1910.0, 2784.0, 606.0, 645.0, 3062.0, 3179.0, 2012.0, 3000.0, 826.0, 2424.0, 1305.0, 641.0, 2350.0, 517.0, 2293.0, 1115.0, 1582.0, 2759.0, 396.0, 2881.0, 1901.0, 2812.0, 505.0, 2981.0, 2849.0, 1069.0, 2903.0, 359.0, 2892.0, 1141.0, 2923.0, 53.0, 873.0, 2310.0, 962.0, 2740.0, 2874.0, 1579.0, 2783.0, 979.0, 2356.0, 2764.0, 2905.0, 2931.0, 818.0, 3160.0, 193.0, 14.0, 1969.0, 1819.0, 275.0, 3011.0, 249.0, 1549.0, 2796.0, 2452.0, 874.0, 340.0, 599.0, 1454.0, 1221.0, 2954.0, 62.0, 1567.0, 1786.0, 2566.0, 2577.0, 3147.0, 2738.0, 2325.0, 2538.0, 530.0, 2673.0, 2791.0, 2495.0, 1219.0, 1414.0, 2376.0, 1314.0, 595.0, 1483.0, 3001.0, 596.0, 1353.0, 2333.0, 47.0, 2393.0, 2545.0, 1064.0, 823.0, 885.0, 1695.0, 888.0, 2128.0, 2171.0, 467.0, 186.0, 2352.0, 653.0, 2406.0, 2347.0, 806.0, 2935.0, 2069.0, 1962.0, 2888.0, 2114.0, 350.0, 658.0, 2132.0, 306.0, 2177.0, 2917.0, 1737.0, 2729.0, 2383.0, 971.0, 648.0, 2163.0, 2505.0, 1853.0, 1298.0, 2390.0, 3127.0, 2743.0, 3164.0, 381.0, 2646.0, 812.0, 2540.0, 3187.0, 2960.0, 58.0, 2403.0, 2304.0, 2988.0, 2763.0, 2468.0, 2255.0, 1548.0, 1476.0, 2227.0, 541.0, 1903.0, 3047.0, 569.0, 796.0, 1191.0, 87.0, 2414.0, 2343.0, 3167.0, 1386.0, 1324.0, 562.0, 2990.0, 2584.0, 3146.0, 788.0, 218.0, 2765.0, 2815.0, 993.0, 2871.0, 502.0, 2427.0, 185.0, 2034.0, 1843.0, 80.0, 2306.0, 1894.0, 2265.0, 1393.0, 429.0, 2793.0, 2814.0, 2398.0, 1302.0, 504.0, 730.0, 2994.0, 110.0, 992.0, 94.0, 3051.0, 313.0, 272.0, 145.0, 959.0, 2490.0, 651.0, 1234.0, 3084.0, 1066.0, 738.0, 3029.0, 1668.0, 2939.0, 2664.0, 274.0, 60.0, 2208.0, 2678.0, 1464.0, 2825.0, 2447.0, 868.0, 1258.0, 3192.0, 1804.0, 2407.0, 1625.0, 2718.0, 1145.0, 3009.0, 1088.0, 435.0, 2900.0, 296.0, 308.0, 1621.0, 2434.0, 2211.0, 2485.0, 2233.0, 990.0, 2379.0, 2699.0, 1162.0, 1718.0, 208.0, 1466.0, 1342.0, 1612.0, 2805.0, 1912.0, 143.0, 1669.0, 1228.0, 3028.0, 2720.0, 475.0, 3149.0, 1493.0, 762.0, 1983.0, 1859.0, 468.0, 1801.0, 1514.0, 1407.0, 919.0, 2920.0, 3067.0, 1616.0, 1784.0, 1607.0, 366.0, 602.0, 1280.0, 2193.0, 752.0, 854.0, 1048.0, 2006.0, 491.0, 2748.0, 1735.0, 1392.0, 2397.0, 1013.0, 1474.0, 3070.0, 2879.0, 3052.0, 1185.0, 2595.0, 650.0, 2586.0, 2286.0, 3120.0, 1518.0, 548.0, 977.0, 1707.0, 2064.0, 1501.0, 152.0, 2837.0, 1231.0, 2558.0, 900.0, 994.0, 2252.0, 2605.0, 2671.0, 2648.0, 2418.0, 657.0, 2279.0, 2299.0, 1149.0, 1682.0, 226.0, 1831.0, 1996.0, 2291.0, 1694.0, 3188.0, 3113.0, 316.0, 841.0, 2037.0, 1761.0, 1823.0, 1878.0, 3091.0, 1610.0, 1880.0, 1239.0, 348.0, 1511.0, 3034.0, 2547.0, 2175.0, 3100.0, 1382.0, 2752.0, 355.0, 2215.0, 2970.0, 2190.0, 2378.0, 2694.0, 727.0, 2071.0, 174.0, 1152.0, 1905.0, 2603.0, 503.0, 1288.0, 2642.0, 2782.0, 1936.0, 2276.0, 1544.0, 2374.0, 1875.0, 969.0, 364.0, 2552.0, 2712.0, 2349.0, 1065.0, 1721.0, 1371.0, 2620.0, 3137.0, 2898.0, 2202.0, 2619.0, 2756.0, 1700.0, 3033.0, 1855.0, 56.0, 2852.0, 1856.0, 291.0, 2192.0, 708.0, 2207.0, 2636.0, 785.0, 2770.0, 966.0, 238.0, 1769.0, 1686.0, 2921.0, 2174.0, 2946.0, 2120.0, 2472.0, 2919.0, 699.0, 470.0, 3174.0, 119.0, 1664.0, 2528.0, 3125.0, 1289.0, 770.0, 535.0, 1763.0, 1284.0, 2600.0, 2480.0, 2875.0, 3162.0, 2081.0, 1150.0, 518.0, 2078.0, 714.0, 1128.0, 1966.0, 1437.0, 439.0, 1060.0, 52.0, 1613.0, 1320.0, 2141.0, 646.0, 2476.0, 1744.0, 1442.0, 2884.0, 861.0, 2437.0, 3110.0, 1008.0, 2399.0, 1297.0, 1440.0, 1202.0, 2833.0, 3021.0, 2382.0, 2364.0, 1261.0, 1956.0, 1139.0, 1277.0, 2458.0, 1183.0, 2808.0, 756.0, 1776.0, 1651.0, 531.0, 1581.0, 2425.0, 2223.0, 1553.0, 2138.0, 2367.0, 1974.0, 3049.0, 1131.0, 191.0, 587.0, 1113.0, 127.0, 1428.0, 2693.0, 2936.0, 1546.0, 2700.0, 2951.0, 2668.0, 563.0, 2675.0, 128.0, 2818.0, 500.0, 3073.0, 524.0, 2473.0, 614.0, 2191.0, 1484.0, 2219.0, 2932.0, 617.0, 200.0, 1849.0, 1608.0, 2844.0, 2769.0, 72.0, 49.0, 1891.0, 3124.0, 1404.0, 2061.0, 1492.0, 2991.0, 146.0, 526.0, 636.0, 2933.0, 3042.0, 3103.0, 2978.0, 676.0, 2355.0, 2677.0, 1086.0, 103.0, 1588.0, 2774.0, 604.0, 1862.0, 2996.0, 2982.0, 1497.0, 2062.0, 450.0, 856.0, 2094.0, 2811.0, 135.0, 3072.0, 2725.0, 1070.0, 1252.0, 924.0, 1884.0, 1009.0, 474.0, 1885.0, 2240.0, 2757.0, 2422.0, 1014.0, 490.0, 2711.0, 2787.0, 1628.0, 1099.0, 1318.0, 1703.0, 1335.0, 981.0, 1301.0, 897.0, 3037.0, 2005.0, 78.0, 1062.0, 1816.0, 761.0, 627.0, 403.0, 1182.0, 2066.0, 2371.0, 2321.0, 2084.0, 2542.0, 1770.0, 116.0, 2952.0, 986.0, 1860.0, 445.0, 751.0, 2771.0, 989.0, 753.0, 652.0, 2353.0, 2886.0, 2707.0, 2338.0, 2580.0, 1169.0, 3063.0, 2197.0, 1949.0, 525.0, 1085.0, 327.0, 2026.0, 3094.0, 483.0, 391.0, 3065.0, 2388.0, 2482.0, 2692.0, 742.0, 353.0, 2537.0, 2754.0, 719.0, 1530.0, 1432.0, 718.0, 430.0, 1932.0, 1805.0, 121.0, 1684.0, 1373.0, 2762.0, 2887.0, 1193.0, 1315.0, 380.0, 3030.0, 1167.0, 1940.0, 1637.0, 570.0, 2829.0, 1574.0, 1124.0, 1006.0, 2588.0, 857.0, 417.0, 2788.0, 2554.0, 1425.0, 2051.0, 3185.0, 271.0, 1967.0, 1755.0, 2308.0, 2957.0, 115.0, 2749.0, 1285.0, 496.0, 120.0, 609.0, 102.0, 2795.0, 1747.0, 937.0, 1564.0, 2274.0, 1658.0, 1435.0, 2975.0, 2099.0, 978.0, 1489.0, 1337.0, 157.0, 2560.0, 2904.0, 2742.0, 2237.0, 3054.0, 512.0, 1176.0, 616.0, 2578.0, 1957.0, 384.0, 1296.0, 1981.0, 694.0, 2036.0, 1046.0, 1619.0, 2284.0, 207.0, 2251.0, 2617.0, 3191.0)) THEN 1.0
ELSE 0.0
END AS selectedRows
FROM treatmentHistory
ORDER BY personId, eventStartDate, eventEndDate, eventCohortId;

-- ---- statement 108 ----
ALTER TABLE heidnlxkvumrqgcp RENAME TO treatmentHistory;

-- ---- statement 109 ----
SELECT COUNT(*) AS n
FROM (
  SELECT treatmentHistory.*
  FROM treatmentHistory
  WHERE (selectedRows)
) q01;

-- ---- statement 110 ----
CREATE TABLE fweujqmphckrsntz AS SELECT
  treatmentHistory.*,
  CASE
WHEN (selectedRows = 1.0 AND -gapPrevious < 30.0 AND NOT((-gapPrevious = durationEra OR -gapPrevious = LAG(durationEra, 1, NULL) OVER (PARTITION BY personId, targetCohortId ORDER BY sortOrder)))) THEN 1.0
ELSE 0.0
END AS switch
FROM treatmentHistory;

-- ---- statement 111 ----
ALTER TABLE fweujqmphckrsntz RENAME TO treatmentHistory;

-- ---- statement 112 ----
CREATE TABLE meiuaxjslcbtgpnw AS SELECT
  treatmentHistory.*,
  CASE
WHEN (selectedRows = 1.0 AND switch = 0.0 AND LAG(eventEndDate, 1, NULL) OVER (PARTITION BY personId, n_target ORDER BY sortOrder) < eventEndDate) THEN 1.0
ELSE 0.0
END AS combinationFRFS
FROM treatmentHistory;

-- ---- statement 113 ----
ALTER TABLE meiuaxjslcbtgpnw RENAME TO treatmentHistory;

-- ---- statement 114 ----
CREATE TABLE rbohjwzyktfeadxp AS SELECT
  treatmentHistory.*,
  CASE
WHEN (selectedRows = 1.0 AND switch = 0.0 AND (LAG(eventEndDate, 1, NULL) OVER (PARTITION BY personId, n_target ORDER BY sortOrder) >= eventEndDate OR (LEAD(durationEra, 1, NULL) OVER (PARTITION BY personId, n_target ORDER BY sortOrder) = durationEra AND LEAD(eventEndDate, 1, NULL) OVER (PARTITION BY personId, n_target ORDER BY sortOrder) = eventEndDate AND LEAD(eventStartDate, 1, NULL) OVER (PARTITION BY personId, n_target ORDER BY sortOrder) = eventStartDate))) THEN 1.0
ELSE 0.0
END AS combinationLRFS
FROM treatmentHistory;

-- ---- statement 115 ----
ALTER TABLE rbohjwzyktfeadxp RENAME TO treatmentHistory;

-- ---- statement 116 ----
SELECT COUNT(*) AS "dplyr::n()"
FROM (
  SELECT treatmentHistory.*
  FROM treatmentHistory
  WHERE (switch = 1.0 OR combinationFRFS = 1.0 OR combinationLRFS = 1.0)
) q01;

-- ---- statement 117 ----
SELECT personId
FROM treatmentHistory
WHERE (switch = 1.0 OR combinationFRFS = 1.0 OR combinationLRFS = 1.0);

-- ---- statement 118 ----
SELECT personId
FROM treatmentHistory
WHERE (selectedRows = TRUE);

-- ---- statement 119 ----
SELECT SUM(selectedRows) AS sum
FROM treatmentHistory;

-- ---- statement 120 ----
CREATE TABLE vjbqdgzkpyhrulca AS SELECT
  q01.*,
  LAG(eventCohortId, 1, NULL) OVER (PARTITION BY personId, n_target ORDER BY sortOrder) AS eventCohortIdPrevious
FROM (
  SELECT
    q01.*,
    LEAD(eventEndDate, 1, NULL) OVER (PARTITION BY personId, n_target ORDER BY sortOrder) AS eventEndDateNext
  FROM (
    SELECT
      q01.*,
      LAG(eventEndDate, 1, NULL) OVER (PARTITION BY personId, n_target ORDER BY sortOrder) AS eventEndDatePrevious
    FROM (
      SELECT
        treatmentHistory.*,
        LEAD(eventStartDate, 1, NULL) OVER (PARTITION BY personId, n_target ORDER BY sortOrder) AS eventStartDateNext
      FROM treatmentHistory
    ) q01
  ) q01
) q01;

-- ---- statement 121 ----
ALTER TABLE vjbqdgzkpyhrulca RENAME TO treatmentHistory;

-- ---- statement 122 ----
CREATE TABLE czwsveunqyalmkdh AS SELECT
  personId,
  indexYear,
  eventCohortId,
  eventStartDate,
  CASE
WHEN (LEAD(switch, 1, NULL) OVER (PARTITION BY personId, targetCohortId ORDER BY sortOrder) = 1.0 AND NOT((eventStartDateNext IS NULL))) THEN eventStartDateNext
ELSE eventEndDate
END AS eventEndDate,
  "type",
  age,
  sex,
  targetCohortId,
  n_target,
  durationEra,
  sortOrder,
  gapPrevious,
  selectedRows,
  switch,
  combinationFRFS,
  combinationLRFS,
  eventStartDateNext,
  eventEndDatePrevious,
  eventEndDateNext,
  eventCohortIdPrevious
FROM treatmentHistory;

-- ---- statement 123 ----
ALTER TABLE czwsveunqyalmkdh RENAME TO treatmentHistory;

-- ---- statement 124 ----
SELECT * FROM addRowsFRFS_1 WHERE FALSE;

-- ---- statement 125 ----
CREATE TABLE addRowsFRFS_1 AS SELECT treatmentHistory.*
FROM treatmentHistory
WHERE (combinationFRFS = 1.0);

-- ---- statement 126 ----
SELECT *
FROM addRowsFRFS_1 q01
WHERE (0 = 1);

-- ---- statement 127 ----
CREATE TABLE klntvdfjyphcxwum AS SELECT
  personId,
  indexYear,
  eventCohortId,
  eventStartDate,
  CASE
WHEN (NOT((eventEndDatePrevious IS NULL))) THEN eventEndDatePrevious
ELSE eventEndDate
END AS eventEndDate,
  "type",
  age,
  sex,
  targetCohortId,
  n_target,
  durationEra,
  sortOrder,
  gapPrevious,
  selectedRows,
  switch,
  combinationFRFS,
  combinationLRFS,
  eventStartDateNext,
  eventEndDatePrevious,
  eventEndDateNext,
  eventCohortIdPrevious
FROM addRowsFRFS_1;

-- ---- statement 128 ----
DROP TABLE addRowsFRFS_1;

-- ---- statement 129 ----
ALTER TABLE klntvdfjyphcxwum RENAME TO addRowsFRFS_1;

-- ---- statement 130 ----
CREATE TABLE kaujotlbryfwqvng AS SELECT
  personId,
  indexYear,
  CONCAT_WS('', eventCohortId, '+', eventCohortIdPrevious) AS eventCohortId,
  eventStartDate,
  eventEndDate,
  "type",
  age,
  sex,
  targetCohortId,
  n_target,
  durationEra,
  sortOrder,
  gapPrevious,
  selectedRows,
  switch,
  combinationFRFS,
  combinationLRFS,
  eventStartDateNext,
  eventEndDatePrevious,
  eventEndDateNext,
  eventCohortIdPrevious
FROM addRowsFRFS_1;

-- ---- statement 131 ----
ALTER TABLE kaujotlbryfwqvng RENAME TO addRowsFRFS_1;

-- ---- statement 132 ----
CREATE TABLE icmynfwpvakegxtz AS SELECT
  personId,
  indexYear,
  eventCohortId,
  eventStartDate,
  CASE
WHEN (LEAD(combinationFRFS, 1, NULL) OVER (PARTITION BY personId, targetCohortId ORDER BY sortOrder) = 1.0 AND NOT((eventStartDateNext IS NULL))) THEN eventStartDateNext
ELSE eventEndDate
END AS eventEndDate,
  "type",
  age,
  sex,
  targetCohortId,
  n_target,
  durationEra,
  sortOrder,
  gapPrevious,
  selectedRows,
  switch,
  combinationFRFS,
  combinationLRFS,
  eventStartDateNext,
  eventEndDatePrevious,
  eventEndDateNext,
  eventCohortIdPrevious,
  CASE
WHEN (LEAD(combinationFRFS, 1, NULL) OVER (PARTITION BY personId, targetCohortId ORDER BY sortOrder) = 1.0) THEN 1.0
END AS checkDuration
FROM treatmentHistory;

-- ---- statement 133 ----
ALTER TABLE icmynfwpvakegxtz RENAME TO treatmentHistory;

-- ---- statement 134 ----
CREATE TABLE knxfslughqrbvypo AS SELECT
  personId,
  indexYear,
  eventCohortId,
  CASE
WHEN (combinationFRFS = 1.0) THEN eventEndDatePrevious
ELSE eventStartDate
END AS eventStartDate,
  eventEndDate,
  "type",
  age,
  sex,
  targetCohortId,
  n_target,
  durationEra,
  sortOrder,
  gapPrevious,
  selectedRows,
  switch,
  combinationFRFS,
  combinationLRFS,
  eventStartDateNext,
  eventEndDatePrevious,
  eventEndDateNext,
  eventCohortIdPrevious,
  CASE WHEN (combinationFRFS = 1.0) THEN 1.0 ELSE checkDuration END AS checkDuration
FROM treatmentHistory;

-- ---- statement 135 ----
ALTER TABLE knxfslughqrbvypo RENAME TO treatmentHistory;

-- ---- statement 136 ----
CREATE TABLE znfaxmyovqchlruj AS SELECT
  personId,
  indexYear,
  CASE
WHEN (combinationLRFS = 1.0 AND NOT((eventCohortIdPrevious IS NULL))) THEN (CONCAT_WS('', eventCohortId, '+', eventCohortIdPrevious))
ELSE eventCohortId
END AS eventCohortId,
  eventStartDate,
  eventEndDate,
  "type",
  age,
  sex,
  targetCohortId,
  n_target,
  durationEra,
  sortOrder,
  gapPrevious,
  selectedRows,
  switch,
  combinationFRFS,
  combinationLRFS,
  eventStartDateNext,
  eventEndDatePrevious,
  eventEndDateNext,
  eventCohortIdPrevious,
  checkDuration
FROM treatmentHistory;

-- ---- statement 137 ----
ALTER TABLE znfaxmyovqchlruj RENAME TO treatmentHistory;

-- ---- statement 138 ----
SELECT * FROM addRowsLRFS_1 WHERE FALSE;

-- ---- statement 139 ----
CREATE TABLE addRowsLRFS_1 AS SELECT
  personId,
  indexYear,
  eventCohortId,
  eventStartDate,
  eventEndDate,
  "type",
  age,
  sex,
  targetCohortId,
  n_target,
  durationEra,
  sortOrder,
  gapPrevious,
  selectedRows,
  switch,
  combinationFRFS,
  combinationLRFS,
  eventStartDateNext,
  eventEndDatePrevious,
  eventEndDateNext,
  eventCohortIdPrevious,
  checkDuration
FROM (
  SELECT
    treatmentHistory.*,
    LEAD(combinationLRFS, 1, NULL) OVER (PARTITION BY personId, targetCohortId ORDER BY sortOrder) AS col01
  FROM treatmentHistory
) q01
WHERE (col01 = 1.0);

-- ---- statement 140 ----
SELECT *
FROM addRowsLRFS_1 q01
WHERE (0 = 1);

-- ---- statement 141 ----
CREATE TABLE hqfroxcanbwpjtmz AS SELECT
  personId,
  indexYear,
  eventCohortId,
  CASE
WHEN ((eventEndDateNext IS NULL)) THEN eventStartDate
ELSE eventEndDateNext
END AS eventStartDate,
  eventEndDate,
  "type",
  age,
  sex,
  targetCohortId,
  n_target,
  durationEra,
  sortOrder,
  gapPrevious,
  selectedRows,
  switch,
  combinationFRFS,
  combinationLRFS,
  eventStartDateNext,
  eventEndDatePrevious,
  eventEndDateNext,
  eventCohortIdPrevious,
  1.0 AS checkDuration
FROM addRowsLRFS_1;

-- ---- statement 142 ----
DROP TABLE addRowsLRFS_1;

-- ---- statement 143 ----
ALTER TABLE hqfroxcanbwpjtmz RENAME TO addRowsLRFS_1;

-- ---- statement 144 ----
CREATE TABLE viuelndqabtwrhpj AS SELECT
  personId,
  indexYear,
  eventCohortId,
  eventStartDate,
  CASE
WHEN (LEAD(combinationLRFS, 1, NULL) OVER (PARTITION BY personId, targetCohortId ORDER BY sortOrder) = 1.0 AND NOT((eventStartDateNext IS NULL))) THEN eventStartDateNext
ELSE eventEndDate
END AS eventEndDate,
  "type",
  age,
  sex,
  targetCohortId,
  n_target,
  durationEra,
  sortOrder,
  gapPrevious,
  selectedRows,
  switch,
  combinationFRFS,
  combinationLRFS,
  eventStartDateNext,
  eventEndDatePrevious,
  eventEndDateNext,
  eventCohortIdPrevious,
  CASE
WHEN (LEAD(combinationLRFS, 1, NULL) OVER (PARTITION BY personId, targetCohortId ORDER BY sortOrder) = 1.0) THEN 1.0
ELSE checkDuration
END AS checkDuration
FROM treatmentHistory;

-- ---- statement 145 ----
ALTER TABLE viuelndqabtwrhpj RENAME TO treatmentHistory;

-- ---- statement 146 ----
SELECT *
FROM addRowsFRFS_1 q02
WHERE (0 = 1);

-- ---- statement 147 ----
SELECT *
FROM addRowsLRFS_1 q03
WHERE (0 = 1);

-- ---- statement 148 ----
CREATE TABLE knrdqvleawicjtxf AS SELECT
  personId,
  indexYear,
  eventCohortId,
  eventStartDate,
  eventEndDate,
  "type",
  age,
  sex,
  targetCohortId,
  n_target,
  eventEndDate - eventStartDate AS durationEra,
  sortOrder,
  gapPrevious,
  selectedRows,
  switch,
  combinationFRFS,
  combinationLRFS,
  eventStartDateNext,
  eventEndDatePrevious,
  eventEndDateNext,
  eventCohortIdPrevious,
  checkDuration
FROM (
  SELECT *
  FROM treatmentHistory

  UNION ALL

  SELECT addRowsFRFS_1.*, NULL AS checkDuration
  FROM addRowsFRFS_1

  UNION ALL

  SELECT *
  FROM addRowsLRFS_1
) q01;

-- ---- statement 149 ----
ALTER TABLE knrdqvleawicjtxf RENAME TO treatmentHistory;

-- ---- statement 150 ----
CREATE TABLE lpjhrvuxbagikdsm AS SELECT treatmentHistory.*
FROM treatmentHistory
WHERE (durationEra >= 30.0 OR (durationEra IS NULL));

-- ---- statement 151 ----
ALTER TABLE lpjhrvuxbagikdsm RENAME TO treatmentHistory;

-- ---- statement 152 ----
SELECT * FROM dbplyr_Mfakffsege WHERE FALSE;

-- ---- statement 153 ----
CREATE TEMPORARY TABLE dbplyr_Mfakffsege AS SELECT #1,#2,#3,#4,#5 FROM _duckdb_write_view_oziuhqrvdp;

-- ---- statement 154 ----
CREATE TABLE efgpiaukysztwxcj AS SELECT *
FROM attrition

UNION ALL

SELECT *
FROM dbplyr_Mfakffsege;

-- ---- statement 155 ----
ALTER TABLE efgpiaukysztwxcj RENAME TO attrition;

-- ---- statement 156 ----
CREATE TABLE skmrbqjogcwviepl AS SELECT
  personId,
  indexYear,
  eventCohortId,
  targetCohortId,
  eventStartDate,
  age,
  sex,
  eventEndDate,
  durationEra,
  gapPrevious,
  n_target
FROM treatmentHistory;

-- ---- statement 157 ----
ALTER TABLE skmrbqjogcwviepl RENAME TO treatmentHistory;

-- ---- statement 158 ----
CREATE TABLE soqpubjythencfal AS SELECT
  personId,
  indexYear,
  eventCohortId,
  targetCohortId,
  eventStartDate,
  age,
  sex,
  eventEndDate,
  durationEra,
  CASE
WHEN ((gapPrevious IS NULL) AND eventEndDate = LEAD(eventEndDate, 1, NULL) OVER (ORDER BY sortOrder)) THEN (LEAD(gapPrevious, 1, NULL) OVER (ORDER BY sortOrder))
ELSE gapPrevious
END AS gapPrevious,
  n_target,
  sortOrder,
  allRows
FROM (
  SELECT
    q01.*,
    CASE WHEN (gapPrevious < 0.0) THEN (ROW_NUMBER() OVER (ORDER BY sortOrder)) WHEN NOT (gapPrevious < 0.0) THEN NULL END AS allRows
  FROM (
    SELECT
      personId,
      indexYear,
      eventCohortId,
      targetCohortId,
      eventStartDate,
      age,
      sex,
      eventEndDate,
      durationEra,
      eventStartDate - LAG(eventEndDate, 1, -365.0 * 1000000.0) OVER (PARTITION BY personId, n_target ORDER BY sortOrder) AS gapPrevious,
      n_target,
      sortOrder
    FROM (
      SELECT
        treatmentHistory.*,
        TRY_CAST(eventStartDate AS DOUBLE) + ((TRY_CAST(eventEndDate AS DOUBLE) * ROW_NUMBER() OVER (ORDER BY eventStartDate, eventEndDate, eventCohortId)) / COUNT(*) OVER ()) * (POW(10.0, -6.0)) AS sortOrder
      FROM treatmentHistory
    ) q01
  ) q01
) q01;

-- ---- statement 159 ----
ALTER TABLE soqpubjythencfal RENAME TO treatmentHistory;

-- ---- statement 160 ----
CREATE TABLE ixgbycfuptknhjqv AS SELECT
  personId,
  indexYear,
  eventCohortId,
  targetCohortId,
  eventStartDate,
  age,
  sex,
  eventEndDate,
  durationEra,
  gapPrevious,
  n_target,
  sortOrder,
  CASE WHEN (FALSE) THEN 1.0 ELSE 0.0 END AS selectedRows
FROM treatmentHistory
ORDER BY personId, eventStartDate, eventEndDate, eventCohortId;

-- ---- statement 161 ----
ALTER TABLE ixgbycfuptknhjqv RENAME TO treatmentHistory;

-- ---- statement 162 ----
SELECT * FROM dbplyr_1c6becDgKp WHERE FALSE;

-- ---- statement 163 ----
CREATE TEMPORARY TABLE dbplyr_1c6becDgKp AS SELECT #1,#2,#3,#4,#5 FROM _duckdb_write_view_traqtgqpgi;

-- ---- statement 164 ----
CREATE TABLE yvfmbusridzjncae AS SELECT *
FROM attrition

UNION ALL

SELECT *
FROM dbplyr_1c6becDgKp;

-- ---- statement 165 ----
ALTER TABLE yvfmbusridzjncae RENAME TO attrition;

-- ---- statement 166 ----
CREATE TABLE vaploszdfrgkutjm AS SELECT
  personId,
  indexYear,
  eventCohortId,
  targetCohortId,
  eventStartDate,
  age,
  sex,
  eventEndDate,
  durationEra,
  n_target,
  sortOrder
FROM treatmentHistory;

-- ---- statement 167 ----
ALTER TABLE vaploszdfrgkutjm RENAME TO treatmentHistory;

-- ---- statement 168 ----
CREATE TABLE zegkblvdomxunrif AS SELECT *
FROM treatmentHistory;

-- ---- statement 169 ----
ALTER TABLE zegkblvdomxunrif RENAME TO treatmentHistory;

-- ---- statement 170 ----
CREATE TABLE mqvuwycbahnjoekp AS SELECT
  personId,
  indexYear,
  list_aggr(list_sort(list_distinct(regexp_split_to_array(eventCohortId, '\+')::int[])), 'string_agg', '+') AS eventCohortId,
  targetCohortId,
  eventStartDate,
  age,
  sex,
  eventEndDate,
  durationEra,
  n_target,
  sortOrder
FROM treatmentHistory;

-- ---- statement 171 ----
ALTER TABLE mqvuwycbahnjoekp RENAME TO treatmentHistory;

-- ---- statement 172 ----
CREATE TABLE bpxwkmyhdgljfozr AS SELECT
  personId,
  indexYear,
  eventCohortId,
  targetCohortId,
  eventStartDate,
  age,
  sex,
  eventEndDate,
  durationEra,
  n_target,
  sortOrder
FROM (
  SELECT
    treatmentHistory.*,
    ROW_NUMBER() OVER (PARTITION BY personId, eventCohortId, n_target) AS col01
  FROM treatmentHistory
) q01
WHERE (col01 = 1.0);

-- ---- statement 173 ----
ALTER TABLE bpxwkmyhdgljfozr RENAME TO treatmentHistory;

-- ---- statement 174 ----
SELECT * FROM dbplyr_zAIYfepIff WHERE FALSE;

-- ---- statement 175 ----
CREATE TEMPORARY TABLE dbplyr_zAIYfepIff AS SELECT #1,#2,#3,#4,#5 FROM _duckdb_write_view_iwubbfhyhc;

-- ---- statement 176 ----
CREATE TABLE rfdltnjzkqseapyv AS SELECT *
FROM attrition

UNION ALL

SELECT *
FROM dbplyr_zAIYfepIff;

-- ---- statement 177 ----
ALTER TABLE rfdltnjzkqseapyv RENAME TO attrition;

-- ---- statement 178 ----
SELECT *
FROM exitHistory q01
WHERE (0 = 1);

-- ---- statement 179 ----
CREATE TABLE knbfsqycgtahprme AS SELECT
  personId,
  indexYear,
  TRY_CAST(TRY_CAST(eventCohortId AS INTEGER) AS TEXT) AS eventCohortId,
  eventStartDate,
  eventEndDate,
  age,
  sex,
  targetCohortId,
  n_target,
  durationEra
FROM exitHistory;

-- ---- statement 180 ----
DROP TABLE exitHistory;

-- ---- statement 181 ----
ALTER TABLE knbfsqycgtahprme RENAME TO exitHistory;

-- ---- statement 182 ----
SELECT *
FROM exitHistory q02
WHERE (0 = 1);

-- ---- statement 183 ----
CREATE TABLE olnurtswhfezbvdm AS SELECT *
FROM treatmentHistory

UNION ALL

SELECT
  personId,
  indexYear,
  eventCohortId,
  targetCohortId,
  eventStartDate,
  age,
  sex,
  eventEndDate,
  durationEra,
  n_target,
  NULL AS sortOrder
FROM exitHistory;

-- ---- statement 184 ----
ALTER TABLE olnurtswhfezbvdm RENAME TO treatmentHistory;

-- ---- statement 185 ----
SELECT COUNT(*) AS n
FROM treatmentHistory;

-- ---- statement 186 ----
CREATE TABLE tirxeqbfdsgpzwyl AS SELECT treatmentHistory.*
FROM treatmentHistory
ORDER BY personId, eventStartDate, eventEndDate;

-- ---- statement 187 ----
ALTER TABLE tirxeqbfdsgpzwyl RENAME TO treatmentHistory;

-- ---- statement 188 ----
CREATE TABLE whfdjlbceruqsovg AS SELECT
  treatmentHistory.*,
  ROW_NUMBER() OVER (PARTITION BY personId, n_target) AS eventSeq
FROM treatmentHistory;

-- ---- statement 189 ----
ALTER TABLE whfdjlbceruqsovg RENAME TO treatmentHistory;

-- ---- statement 190 ----
CREATE TABLE remchzwgsuydfbvi AS SELECT treatmentHistory.*
FROM treatmentHistory
WHERE (eventSeq <= 5.0);

-- ---- statement 191 ----
ALTER TABLE remchzwgsuydfbvi RENAME TO treatmentHistory;

-- ---- statement 192 ----
SELECT * FROM dbplyr_Hq2Xzu6Yb0 WHERE FALSE;

-- ---- statement 193 ----
CREATE TEMPORARY TABLE dbplyr_Hq2Xzu6Yb0 AS SELECT #1,#2,#3,#4,#5 FROM _duckdb_write_view_hmwzvhqlxt;

-- ---- statement 194 ----
CREATE TABLE mpcrsyinfedtuqjx AS SELECT *
FROM attrition

UNION ALL

SELECT *
FROM dbplyr_Hq2Xzu6Yb0;

-- ---- statement 195 ----
ALTER TABLE mpcrsyinfedtuqjx RENAME TO attrition;

-- ---- statement 196 ----
CREATE TABLE tiwkhfgvusecnjda AS SELECT
  personId,
  indexYear,
  TRY_CAST(eventCohortId AS TEXT) AS eventCohortId,
  targetCohortId,
  eventStartDate,
  age,
  sex,
  eventEndDate,
  durationEra,
  n_target,
  sortOrder,
  eventSeq
FROM treatmentHistory;

-- ---- statement 197 ----
ALTER TABLE tiwkhfgvusecnjda RENAME TO treatmentHistory;

-- ---- statement 198 ----
SELECT *
FROM labels q01
WHERE (0 = 1);

-- ---- statement 199 ----
SELECT *
FROM labels q02
WHERE (0 = 1);

-- ---- statement 200 ----
SELECT *
FROM labels;

-- ---- statement 201 ----
DROP TABLE labels;

-- ---- statement 202 ----
CREATE  TABLE labels AS SELECT #1,#2 FROM _duckdb_write_view_cvwkochgyn;

-- ---- statement 203 ----
SELECT *
FROM treatmentHistory;

-- ---- statement 204 ----
CREATE  TABLE treatmentHistory AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9,#10,#11,#12,#13 FROM _duckdb_write_view_maixbqamws;

-- ---- statement 205 ----
CREATE  TABLE treatmentHistory AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9,#10,#11,#12,#13 FROM _duckdb_write_view_qdfzcrjvfm;

-- ---- statement 206 ----
SELECT eventCohortName
FROM treatmentHistory;

-- ---- statement 207 ----
CREATE  TABLE treatmentHistory AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9,#10,#11,#12,#13 FROM _duckdb_write_view_vmpzagtorr;

-- ---- statement 208 ----
SELECT * FROM treatmentHistoryFinal WHERE FALSE;

-- ---- statement 209 ----
CREATE TABLE treatmentHistoryFinal AS SELECT treatmentHistory.*
FROM treatmentHistory
WHERE (NOT((personId IS NULL)));

-- ---- statement 210 ----
SELECT *
FROM metadata q01
WHERE (0 = 1);

-- ---- statement 211 ----
SELECT *
FROM metadata;

-- ---- statement 212 ----
DROP TABLE metadata;

-- ---- statement 213 ----
CREATE  TABLE metadata AS SELECT #1,#2,#3,#4,#5 FROM _duckdb_write_view_jsdmolgqnk;

-- ---- statement 214 ----
SELECT * FROM dbplyr_30Aiyuy8hi WHERE FALSE;

-- ---- statement 215 ----
CREATE TEMPORARY TABLE dbplyr_30Aiyuy8hi AS SELECT #1,#2,#3,#4,#5 FROM _duckdb_write_view_tywvxnueca;

-- ---- statement 216 ----
CREATE TABLE jhepawfiqktscyzn AS SELECT *
FROM attrition

UNION ALL

SELECT *
FROM dbplyr_30Aiyuy8hi;

-- ---- statement 217 ----
ALTER TABLE jhepawfiqktscyzn RENAME TO attrition;
