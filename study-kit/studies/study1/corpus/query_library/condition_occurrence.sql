-- CO01: How long does a condition last.
-- Returns the distribution of a certain condition duration in days.
SELECT
  DATEDIFF(day,ca.condition_era_start_date, ca.condition_era_end_date) + 1 AS num_condition_duration_days,
  count(*)                                                                 AS condition_duration_freq_count
FROM cdm.condition_era ca
INNER JOIN @vocab.concept c
ON ca.condition_concept_id = c.concept_id
WHERE c.concept_id = 200219
GROUP BY  c.concept_id,
          c.concept_name,
          DATEDIFF(day,condition_era_start_date, ca.condition_era_end_date)
ORDER BY 1;

-- CO02: How to determine the onset of a condition.
-- Determines the onset of a condition in a dataset.
SELECT
  MIN(condition_start_date) AS onset_condition_date
FROM cdm.condition_occurrence
WHERE condition_concept_id = 23988 
      AND   EXISTS (SELECT 1 FROM cdm.observation_period op 
                    WHERE op.person_id = condition_occurrence.person_id
                          AND  DATEADD(month,6,op.observation_period_start_date) < condition_occurrence.condition_start_date)
;

-- CO03: What is specialty that diagnosed a condition.
-- Returns the distribution of the physician's specialty who diagnosed a certain condition.
SELECT
  concept_name          AS Specialty,
  specialty_freq        AS Specialty_freq
FROM  
  ( SELECT
      specialty_concept_id,
      COUNT(*)          AS specialty_freq
      FROM
        ( SELECT
            specialty_concept_id,
            from_cond.provider_id
	      FROM
	        (SELECT
	            provider_id
	         FROM cdm.condition_occurrence
	         -- Input condition_concept_id
	         WHERE condition_concept_id = 31967
	               AND provider_id IS NOT NULL
	        ) AS from_cond
          LEFT JOIN
            ( SELECT
                provider_id       AS provider_id_from_prov,
                specialty_concept_id
	          FROM cdm.provider
	        ) AS from_prov
          ON from_cond.provider_id=from_prov.provider_id_from_prov
        ) AS prov_cond_spec
      GROUP BY specialty_concept_id
  ) AS spec_id_count
LEFT JOIN
  (SELECT
    concept_id,
    concept_name
   FROM @vocab.concept
  ) AS spec_concept
ON spec_id_count.specialty_concept_id = spec_concept.concept_id
ORDER BY specialty_freq DESC;

-- CO04: Count In what place of service where condition diagnoses.
-- Returns the distribution of the visit place of service where the condition was reported.
SELECT
  concept_name AS place_of_service_name,
  place_freq
FROM
  (SELECT
    care_site_id,
    count(*)  AS place_freq
    FROM
      (SELECT
        care_site_id
      FROM
        (SELECT
          visit_occurrence_id
          FROM cdm.condition_occurrence
          WHERE condition_concept_id = 31967 -- Input condition
                AND visit_occurrence_id IS NOT NULL
        ) AS from_cond
      LEFT JOIN
        (SELECT
          visit_occurrence_id,
          care_site_id
         FROM cdm.visit_occurrence
        ) AS from_visit
      ON from_cond.visit_occurrence_id=from_visit.visit_occurrence_id
      ) AS from_cond_visit
    GROUP BY care_site_id
  ) AS place_id_count

  LEFT JOIN

  (SELECT
    concept_id,
    concept_name
   FROM @vocab.concept
  ) AS place_concept
  ON place_id_count.care_site_id=place_concept.concept_id
ORDER BY place_freq;

-- CO05: Breakout of condition by gender, age
-- Returns the distribution of condition breakouts per gender and age.
SELECT
  concept_name AS gender,
  age,
  gender_age_freq
FROM 
  (SELECT
    gender_concept_id,
    age,
    COUNT(1) gender_age_freq
   FROM 
    (SELECT
      year_of_birth,
      month_of_birth,
      day_of_birth,
      gender_concept_id,
      condition_start_date,
      YEAR(condition_start_date) - year_of_birth    AS age
     FROM 
      (SELECT
        person_id,
        condition_start_date
       FROM cdm.condition_occurrence
       WHERE condition_concept_id = 31967 -- Input condition_concept_id 
             AND person_id IS NOT NULL
      ) AS from_cond
    LEFT JOIN cdm.person from_person 
      ON from_cond.person_id=from_person.person_id 
  ) AS gender_count
  GROUP BY
    gender_concept_id,
    age
  ) AS gender_id_age_count
LEFT JOIN @vocab.concept concept_list 
  ON gender_id_age_count.gender_concept_id=concept_list.concept_id
ORDER BY gender_age_freq DESC;

-- CO06: What are a person's comorbidities.
-- Returns all coexisting conditions for a given person as defined in the condition_era table.
SELECT DISTINCT
  CASE 
    WHEN concept_name_1>concept_name_2 THEN concept_name_1 
    ELSE concept_name_2 
  END AS condition1,
  CASE 
    WHEN concept_name_1>concept_name_2 THEN concept_name_2 
    ELSE concept_name_1 
  END AS condition2
FROM 
  (SELECT
    concept_name_1  AS concept_name_1,
    concept_name    AS concept_name_2
   FROM 
    (SELECT
      condition_concept_id_2,
      concept_name AS concept_name_1
     FROM 
      (SELECT
        table1.condition_concept_id AS condition_concept_id_1,
        table2.condition_concept_id AS condition_concept_id_2
       FROM
          (SELECT * FROM cdm.condition_era 
           WHERE person_id = 136931019 -- Input person_id
           ) AS table1,
          (SELECT * FROM cdm.condition_era 
           WHERE person_id = 136931019 -- Input person_id
          ) AS table2
      WHERE table2.condition_era_start_date <= table1.condition_era_end_date 
            AND (table2.condition_era_end_date IS NULL OR table2.condition_era_end_date >= table1.condition_era_start_date) 
            AND table1.condition_concept_id<>table2.condition_concept_id
      ) AS comorb
    LEFT JOIN @vocab.concept AS concept_list 
    ON comorb.condition_concept_id_1=concept_list.concept_id
    ) AS comorb2
  LEFT JOIN @vocab.concept AS concept_list 
  ON comorb2.condition_concept_id_2=concept_list.concept_id
  ) AS condition_pairs;

-- CO07 :Frequency of hospitalized for a condition
-- Returns the distribution of number of times a person has been hospitalized where a certain condition was reported.
SELECT
  number_of_hospitalizations,
  count(*)          AS persons_freq
FROM 
  (SELECT
    person_id,
    COUNT(*)        AS number_of_hospitalizations
   FROM 
    (SELECT 
      DISTINCT
        condition_era_id,
        era.person_id
     FROM 
      (SELECT
        condition_start_date,
        condition_end_date,
        from_cond.person_id
       FROM 
        (SELECT
          visit_occurrence_id,
          condition_start_date,
          condition_end_date,
          person_id
         FROM cdm.condition_occurrence
         WHERE condition_concept_id=31967 -- Input condition_concept_id 
               AND visit_occurrence_id IS NOT NULL
        ) AS FROM_cond
       INNER JOIN cdm.visit_occurrence FROM_visit
        ON FROM_cond.visit_occurrence_id=FROM_visit.visit_occurrence_id
       INNER JOIN cdm.care_site cs 
        ON from_visit.care_site_id=cs.care_site_id
       WHERE  place_of_service_concept_id=8717 -- Inpatient hospital
    ) AS occurr,
    (SELECT
        condition_era_id,
        person_id,
        condition_era_start_date,
        condition_era_end_date
     FROM cdm.condition_era
     WHERE condition_concept_id=31967 -- Input condition_concept_id 
    ) AS era
   WHERE era.person_id=occurr.person_id 
         AND era.condition_era_start_date <= occurr.condition_end_date 
         AND (era.condition_era_end_date IS NULL OR era.condition_era_end_date >= occurr.condition_start_date)
   ) AS c
  GROUP BY person_id
  ) AS hospitalizations_freq
GROUP BY number_of_hospitalizations
ORDER BY persons_freq DESC;

-- CO08 :Duration of hospitalization for a conditions
-- Returns the the average length in days of all hospitalizations where a certain condition was reported
SELECT
  avg(hosp_no_days) AS average_hosp_duration_count
FROM
  (SELECT DISTINCT
    hosp_no_days,
    person_id,
    from_visit.visit_occurrence_id
   FROM
    (SELECT
      visit_occurrence_id,
      condition_start_date,
      condition_end_date,
      person_id
     FROM cdm.condition_occurrence
     WHERE condition_concept_id = 31967 -- Input condition_concept_id
           AND visit_occurrence_id IS NOT NULL
    ) AS from_cond
INNER JOIN
  (SELECT
    DATEDIFF(DAY, visit_start_date, visit_end_date) + 1 AS hosp_no_days,
    visit_start_date,
    visit_occurrence_id,
    place_of_service_concept_id
   FROM cdm.visit_occurrence v
   INNER JOIN cdm.care_site c
   ON v.care_site_id=c.care_site_id
   WHERE place_of_service_concept_id = 8717 -- Inpatient hospital
  ) AS from_visit
ON from_cond.visit_occurrence_id = from_visit.visit_occurrence_id
 ) AS hosp_duration_count
;

-- CO09: Is a condition seasonal, alergies for example
-- Returns the distribution of condition occurrence per season in the northern hemisphere, defined in the following way:

-- | Season   |    Temporal period |
-- | --- | --- |
-- |  Spring | March 21 - June 21 |
-- |  Summer |  June 22 - September 22 |
-- |  Fall |  September 23 - December 21 |
-- |  Winter |  December 22 - March 20 |
SELECT season, 
       COUNT(*) AS season_freq
FROM 
  (SELECT 
    CASE
      WHEN daymonth>0320 AND daymonth<=0621 THEN 'Spring' 
      WHEN daymonth>0621 AND daymonth<=0922 THEN 'Summer' 
      WHEN daymonth>0922 AND daymonth<=1221 THEN 'Fall' 
      WHEN daymonth>1221 OR (daymonth>0000 AND daymonth<=0520) THEN 'Winter'
      ELSE 'Unknown'
    END                   AS season
    FROM 
       (SELECT 
        
          CAST(CONCAT(CAST(DAY(condition_start_date) AS VARCHAR), CAST(MONTH(condition_start_date) AS VARCHAR)) AS int) AS daymonth,
          condition_start_date
        FROM cdm.condition_occurrence
        WHERE condition_concept_id = 31967 -- Input condition_concept_id
       ) AS condition_dates
  ) AS condition_season
GROUP BY season
ORDER BY season_freq;

-- CO10: Counts of condition records
-- Returns the distribution of condition occurrence per season in the northern hemisphere, defined in the following way:
SELECT
  COUNT(*) AS condition_occurrence_count
FROM cdm.condition_occurrence
WHERE condition_concept_id = 31967;

-- CO11: Counts of persons with conditions
-- This query is used to count the persons with any number of occurrences of a certain condition (condition_concept_id). The input to the query is a value of a condition_concept_id.
SELECT
  COUNT(DISTINCT person_id) AS persons_with_condition_count
FROM cdm.condition_occurrence
WHERE condition_concept_id = 31967
      AND person_id IS NOT NULL;

-- CO12: Distribution of condition end dates.
-- This query is used to to provide summary statistics for condition occurrence end dates (condition_occurrence_end_date) across all condition occurrence records: the mean, the standard deviation, the minimum, the 25th percentile, the median, the 75th percentile, the maximum and the number of missing values. No input is required for this query.
WITH end_rank AS 
  (SELECT
    condition_end_date,
    SUM(1) over (partition BY 1 ORDER BY condition_end_date ASC ROWS BETWEEN unbounded preceding AND CURRENT row) AS rownumASc
  FROM cdm.condition_occurrence
  ),
    other_stat AS 
  (SELECT
    COUNT(condition_end_date)                                                                                   AS condition_end_date_count,
    MIN(condition_end_date)                                                                                     AS condition_end_date_min,
    MAX(condition_end_date)                                                                                     AS condition_end_date_max,
    DATEADD(day, AVG(CAST(DATEDIFF(DAY,CONVERT(date,'00010101'), condition_end_date) AS BIGINT)), CONVERT(date,'00010101')) AS condition_end_date_average,
    STDEV(DATEDIFF(d,CONVERT(date,'00010101'), condition_end_date))                                           AS condition_end_date_stddev
   FROM cdm.condition_occurrence
   WHERE condition_end_date IS NOT NULL
  )
SELECT
  (SELECT 
    COUNT(condition_end_date) 
   FROM cdm.condition_occurrence 
   WHERE condition_end_date IS NULL
  ) AS condition_end_date_null_count,
  condition_end_date_count,condition_end_date_min,condition_end_date_max,condition_end_date_average,condition_end_date_stddev,
  condition_end_date_25pctile,condition_end_date_median,condition_end_date_75pctile

FROM other_stat,
    (SELECT DATEADD(day,AVG(CAST(DATEDIFF(DAY, CONVERT(date, '00010101'), condition_end_date) AS BIGINT)),CONVERT(date, '00010101'))  AS condition_end_date_25pctile
      FROM (
       SELECT condition_end_date, rownumAsc,(SELECT COUNT(*) FROM end_rank ) AS rowno 
         FROM end_rank 
           ) a_1
       WHERE ( rownumASc = CAST(rowno*0.25 AS int)   AND floor(rowno*25/100)  = rowno*25/100 ) 
          OR ( rownumASc = CAST(rowno*0.25 AS int)   AND floor(rowno*25/100) != rowno*25/100 )
          OR ( rownumASc = CAST(rowno*0.25 AS int)+1 AND floor(rowno*25/100) != rowno*25/100 )
     ) condition_end_date_25pctile,
    (SELECT DATEADD(day,AVG(CAST(DATEDIFF(DAY, CONVERT(date, '00010101'), condition_end_date) AS BIGINT)),CONVERT(date, '00010101'))  AS condition_end_date_median
      FROM (
       SELECT condition_end_date, rownumAsc,(SELECT COUNT(*) FROM end_rank ) AS rowno 
         FROM end_rank 
          ) a_1
       WHERE ( rownumASc = CAST(rowno*0.5 AS int)   AND floor(rowno*50/100)  = rowno*50/100 ) 
          OR ( rownumASc = CAST(rowno*0.5 AS int)   AND floor(rowno*50/100) != rowno*50/100 )
          OR ( rownumASc = CAST(rowno*0.5 AS int)+1 AND floor(rowno*50/100) != rowno*50/100 )
     ) condition_end_date_median,
    (SELECT DATEADD(day,AVG(CAST(DATEDIFF(DAY, CONVERT(date, '00010101'), condition_end_date) AS BIGINT)),CONVERT(date, '00010101'))AS condition_end_date_75pctile
      FROM (
       SELECT condition_end_date, rownumAsc,(SELECT COUNT(*) FROM end_rank ) AS rowno 
         FROM end_rank 
         ) a_1
       WHERE ( rownumASc = CAST(rowno*0.75 AS int)   AND floor(rowno*75/100)  = rowno*75/100 ) 
          OR ( rownumASc = CAST(rowno*0.75 AS int)   AND floor(rowno*75/100) != rowno*75/100 )
          OR ( rownumASc = CAST(rowno*0.75 AS int)+1 AND floor(rowno*75/100) != rowno*75/100 )
     ) condition_end_date_75pctile
;

-- CO13: Distribution of condition start dates
-- This query is used to to provide summary statistics for condition occurrence start dates (condition_occurrence_start_date) across all condition occurrence records: the mean, the standard deviation, the minimum, the 25th percentile, the median, the 75th percentile, the maximum and the number of missing values. No input is required for this query.
WITH end_rank AS 
  (SELECT
    condition_start_date,
    SUM(1) over (partition BY 1 ORDER BY condition_start_date ASC ROWS BETWEEN unbounded preceding AND CURRENT row) AS rownumASc
  FROM cdm.condition_occurrence
  ),
  other_stat AS 
  (SELECT
    COUNT(condition_start_date)                                                      AS co_start_date_count,
    MIN(condition_start_date)                                                        AS co_start_date_min,
    MAX(condition_start_date)                                                        AS co_start_date_max,
    DATEADD(DAY, AVG(CAST(DATEDIFF(DAY,DATEFROMPARTS(1,1,1),condition_start_date) AS BIGINT)), DATEFROMPARTS(1,1,1)) AS co_start_date_average,
    STDEV((DATEDIFF(DAY,DATEFROMPARTS(1,1,1),condition_start_date)))                                       AS co_start_date_stddev
   FROM cdm.condition_occurrence
   WHERE condition_start_date IS NOT NULL
  )

SELECT
  (SELECT 
    COUNT(condition_start_date) 
   FROM cdm.condition_occurrence 
   WHERE condition_start_date IS NULL
  ) AS co_start_date_null_count
, co_start_date_count
, co_start_date_min
, co_start_date_max
, co_start_date_average
, co_start_date_stddev
, co_start_date_25percentile
, co_start_date_median
, co_start_date_75percentile
FROM other_stat,
    (SELECT
      DATEADD(DAY, AVG(CAST(DATEDIFF(DAY,DATEFROMPARTS(1,1,1),condition_start_date) AS BIGINT)), DATEFROMPARTS(1,1,1)) AS co_start_date_25percentile
      FROM (
       SELECT condition_start_date, rownumAsc,(SELECT COUNT(*) FROM end_rank ) AS rowno 
         FROM end_rank 
           ) a_1
       WHERE ( rownumASc = CAST(rowno*0.25 AS int)   AND floor(rowno*25/100)  = rowno*25/100 ) 
          OR ( rownumASc = CAST(rowno*0.25 AS int)   AND floor(rowno*25/100) != rowno*25/100 )
          OR ( rownumASc = CAST(rowno*0.25 AS int)+1 AND floor(rowno*25/100) != rowno*25/100 )
     ) co_start_date_25percentile,
    (SELECT
      DATEADD(DAY, AVG(CAST(DATEDIFF(DAY,DATEFROMPARTS(1,1,1),condition_start_date) AS BIGINT)), DATEFROMPARTS(1,1,1)) AS co_start_date_median
      FROM (
       SELECT condition_start_date, rownumAsc,(SELECT COUNT(*) FROM end_rank ) AS rowno 
         FROM end_rank 
          ) a_1
       WHERE ( rownumASc = CAST(rowno*0.5 AS int)   AND floor(rowno*50/100)  = rowno*50/100 ) 
          OR ( rownumASc = CAST(rowno*0.5 AS int)   AND floor(rowno*50/100) != rowno*50/100 )
          OR ( rownumASc = CAST(rowno*0.5 AS int)+1 AND floor(rowno*50/100) != rowno*50/100 )
     ) co_start_date_median,
    (SELECT
      DATEADD(DAY, AVG(CAST(DATEDIFF(DAY, DATEFROMPARTS(1,1,1),condition_start_date) AS BIGINT)), DATEFROMPARTS(1,1,1)) AS co_start_date_75percentile
	      FROM (
       SELECT condition_start_date, rownumAsc,(SELECT COUNT(*) FROM end_rank ) AS rowno 
         FROM end_rank 
         ) a_1
       WHERE ( rownumASc = CAST(rowno*0.75 AS int)   AND floor(rowno*75/100)  = rowno*75/100 ) 
          OR ( rownumASc = CAST(rowno*0.75 AS int)   AND floor(rowno*75/100) != rowno*75/100 )
          OR ( rownumASc = CAST(rowno*0.75 AS int)+1 AND floor(rowno*75/100) != rowno*75/100 )
     ) co_start_date_75percentile

;

-- CO14: Counts of condition types
-- This query is used to count the condition type concepts (condition_type_concept_id, in the CDM V2 condition_occurrence_type) across all condition occurrence records. The input to the query is a value of a condition_type_concept_id.
SELECT condition_type_freq, condition_type_concept_id, concept_name
FROM (
    SELECT condition_type_concept_id, 
           count(*) AS condition_type_freq
    FROM cdm.condition_occurrence
    WHERE condition_concept_id = 372409
    GROUP BY condition_type_concept_id
    ) AS condition_type_count
LEFT JOIN (
    SELECT concept_id, 
           concept_name
    FROM @vocab.concept
    ) AS type_concept 
    ON condition_type_count.condition_type_concept_id=type_concept.concept_id
ORDER BY condition_type_freq;

-- CO15: Distribution of number of distinct conditions persons have
-- This query is used to provide summary statistics for the number of different distinct conditions (condition_concept_id) of all persons: the mean, the standard deviation, the minimum, the 25th percentile, the median, the 75th percentile, the maximum and the number of missing values. No input is required for this query.
WITH ranked AS 
  (SELECT
    num_of_conditions,
    row_number() over (ORDER BY num_of_conditions ASC) AS rownumasc
  FROM 
    (SELECT
      person_id,
      COUNT(DISTINCT condition_concept_id) AS num_of_conditions
     FROM cdm.condition_occurrence
     WHERE person_id!=0
     GROUP BY person_id
    ) AS counts_conditions_person_1
  ),
  other_stat AS 
  (SELECT
    COUNT(num_of_conditions)           AS condition_dist_num_count,
    MIN(num_of_conditions)             AS condition_dist_num_min,
    MAX(num_of_conditions)             AS condition_dist_num_max,
    ROUND(AVG(num_of_conditions), 2)   AS condition_dist_num_average,
    ROUND(STDEV(num_of_conditions), 2) AS condition_dist_num_stddev
   FROM 
    (SELECT
      person_id,
      COUNT(DISTINCT condition_concept_id) AS num_of_conditions
     FROM cdm.condition_occurrence
     WHERE person_id!=0
     GROUP BY person_id
    ) AS counts_conditions_person_2
  )
  
SELECT DISTINCT
  (SELECT 
    COUNT(DISTINCT person_id) 
   FROM cdm.condition_occurrence 
   WHERE condition_occurrence_id IS NULL
  ) AS condition_null_count,
  condition_dist_num_count,condition_dist_num_min,condition_dist_num_max,condition_dist_num_average,condition_dist_num_stddev
FROM
  other_stat,
  (SELECT 
    DISTINCT num_of_conditions AS condition_dist_num_25pctile
    FROM
      (SELECT num_of_conditions, rownumasc,(SELECT COUNT(*) FROM ranked) AS rowno FROM ranked) AS a_1
    WHERE    (rownumasc = CAST(rowno*0.25 AS INT)   AND floor(rowno*25/100)  = rowno*25/100 )
          OR (rownumasc = CAST(rowno*0.25 AS INT)   AND floor(rowno*25/100) != rowno*25/100 )
          OR (rownumasc = CAST(rowno*0.25 AS INT)+1 AND floor(rowno*25/100) != rowno*25/100 )
  ) condition_end_date_25pctile,
  (SELECT
    DISTINCT num_of_conditions AS condition_dist_num_median
   FROM
      (SELECT num_of_conditions, rownumasc,(SELECT COUNT(*) FROM ranked) AS rowno FROM ranked) AS a_2
   WHERE    (rownumasc = CAST(rowno*0.50 AS INT)   AND floor(rowno*50/100)  = rowno*50/100 )
         OR (rownumasc = CAST(rowno*0.50 AS INT)   AND floor(rowno*50/100) != rowno*50/100 )
         OR (rownumasc = CAST(rowno*0.50 AS INT)+1 AND floor(rowno*50/100) != rowno*50/100 )
  ) condition_end_date_median,
  (SELECT
    DISTINCT num_of_conditions AS condition_dist_num_75pctile
   FROM
      (SELECT num_of_conditions, rownumasc,(SELECT COUNT(*) FROM ranked) AS rowno FROM ranked) AS A_3
   WHERE    (rownumasc= CAST(rowno*0.75 AS INT)   AND floor(rowno*75/100)  = rowno*75/100 ) 
         OR (rownumasc= CAST(rowno*0.75 AS INT)   AND floor(rowno*75/100) != rowno*75/100 )
         OR (rownumasc= CAST(rowno*0.75 AS INT)+1 AND floor(rowno*75/100) != rowno*75/100 )
  ) condition_end_date_75pctile;

-- CO16: Counts of number of distinct conditions persons have
-- This query is used to count the number of different distinct conditions (condition_concept_id) of all persons. The input to the query is a value for a concept identifier.
SELECT 
  COUNT(c.condition_concept_id) conditions_count, 
  c.person_id
FROM cdm.condition_occurrence c
WHERE condition_concept_id = 201820 -- Input condition_concept_id
GROUP BY c.person_id
ORDER BY 1 DESC;

-- CO17: Distribution of condition occurrence records per person
-- This query is used to provide summary statistics for the number of condition occurrence records (condition_occurrence_id) for all persons: the mean, the standard deviation, the minimum, the 25th percentile, the median, the 75th percentile, the maximum and the number of missing values. There is no input required for this query.
WITH person_conditions AS
         (SELECT person_id,
                 COUNT(*) AS num_of_conditions
          FROM cdm.condition_occurrence
          GROUP BY person_id
         ),
     ranked AS
         (SELECT num_of_conditions,
                 sum(1) OVER (PARTITION BY 1
                     ORDER BY num_of_conditions
                         ASC ROWS BETWEEN UNBOUNDED PRECEDING
                         AND CURRENT ROW
                     ) AS rownumasc
          FROM person_conditions
         ),
     other_stat AS
         (SELECT COUNT(num_of_conditions)           AS condition_num_count,
                 MIN(num_of_conditions)             AS condition_num_min,
                 MAX(num_of_conditions)             AS condition_num_max,
                 ROUND(AVG(num_of_conditions), 2)   AS condition_num_average,
                 ROUND(STDEV(num_of_conditions), 2) AS condition_num_stddev
          FROM person_conditions
         )
SELECT DISTINCT condition_num_count,
                condition_num_average,
                condition_num_stddev,
                condition_num_min,
                condition_num_25percentile,
                condition_num_median,
                condition_num_75percentile,
                condition_num_max
FROM other_stat,
     (SELECT num_of_conditions AS condition_num_25percentile
      FROM (SELECT num_of_conditions, rownumasc, (SELECT count(*) FROM ranked) AS rowno FROM ranked) AS all_1
      WHERE (rownumasc = CAST(rowno * 0.25 AS INT) AND floor(rowno * 25 / 100) = rowno * 25 / 100)
         OR (rownumasc = CAST(rowno * 0.25 AS INT) AND floor(rowno * 25 / 100) != rowno * 25 / 100)
         OR (rownumasc = CAST(rowno * 0.25 AS INT) + 1 AND floor(rowno * 25 / 100) != rowno * 25 / 100)
     ) condition_num_25percentile,
     (SELECT num_of_conditions AS condition_num_median
      FROM (SELECT num_of_conditions, rownumasc, (SELECT count(*) FROM ranked) AS rowno FROM ranked) AS all_2
      WHERE (rownumasc = CAST(rowno * 0.50 AS INT) AND floor(rowno * 50 / 100) = rowno * 50 / 100)
         OR (rownumasc = CAST(rowno * 0.50 AS INT) AND floor(rowno * 50 / 100) != rowno * 50 / 100)
         OR (rownumasc = CAST(rowno * 0.50 AS INT) + 1 AND floor(rowno * 50 / 100) != rowno * 50 / 100)
     ) condition_num_median,
     (SELECT num_of_conditions AS condition_num_75percentile
      FROM (SELECT num_of_conditions, rownumasc, (SELECT count(*) FROM ranked) AS rowno FROM ranked) AS all_3
      WHERE (rownumasc = cast(rowno * 0.75 AS INT) AND floor(rowno * 75 / 100) = rowno * 75 / 100)
         OR (rownumasc = cast(rowno * 0.75 AS INT) AND floor(rowno * 75 / 100) != rowno * 75 / 100)
         OR (rownumasc = cast(rowno * 0.75 AS INT) + 1 AND floor(rowno * 75 / 100) != rowno * 75 / 100)
     ) condition_num_75percentile;

-- CO18: Counts of condition occurrence records
-- This query is used to count the number of condition occurrence records (condition_occurrence_id) for all persons. The input to the query is a condition concept identifier.
SELECT
  COUNT(*) AS number_condition_occurrences
FROM cdm.condition_occurrence
WHERE condition_concept_id = 31967;

-- CO19: Counts of condition occurrence records stratified by observation month
-- This query is used to count the condition occurrence records stratified by observation month.
SELECT 
  MONTH(condition_start_date) month_number, 
  COUNT(*) AS number_of_conditions_in_month
FROM cdm.condition_occurrence
GROUP BY MONTH(condition_start_date)
ORDER BY 1;

-- CO20: Counts of stop reasons
-- This query is used to count stop reasons (stop_reason) across all condition occurrence records.
SELECT 
  COUNT(stop_reason) AS stop_reason_count,
  stop_reason
FROM cdm.condition_occurrence 
GROUP BY stop_reason;

-- CO21: Distribution of age, stratified by condition
-- This query is used to provide summary statistics for the age across all condition occurrence records stratified by condition (condition_concept_id):
-- the mean, the standard deviation, the minimum, the 25th percentile, the median, the 75th percentile, the maximum and the number of missing values.
-- The age value is defined by the earliest condition occurrence. The input to the query is a value (or a comma-separated list of values) of a condition_concept_id.
WITH selected_conditions AS
  ( SELECT *
    FROM cdm.condition_occurrence
    WHERE condition_concept_id
       IN -- all input SNOMED codes for diabetes
                    (192691, 193323, 194700, 195771, 200687, 201254,
                     201530, 201531, 201820, 201826 , 318712, 373999,
                     377821, 4008576, 4009780, 4024659, 4030061,
                     4034960, 4034962, 4047906 , 40480000, 4048202,
                     40482883, 40488810, 4058243, 4062685, 4062686,
                     4062687, 4063042, 4063043 , 4079850, 4096041,
                     4096042, 4096668, 4096670, 4096671, 4099214,
                     4099215, 4099217, 4099334 , 4099651, 4099652,
                     4099653, 4099741, 4102018, 4129378, 4129516,
                     4129519, 4130162, 4130164 , 4130166, 4136889,
                     4137214, 4140808, 4143529, 4143689, 4143857,
                     4144583, 4145827, 4151281 , 4151282, 4152858,
                     4155634, 4166381, 4178452, 4178790, 4192852,
                     4193704, 4196141, 4198296 , 4200873, 4200875,
                     4202383, 4212631, 4221344, 4222222, 4222410,
                     4222547, 4222553, 4222687 , 4222834, 4223303,
                     4223444, 4224254, 4224709, 4224723, 4225013,
                     4225055, 4225656, 4226245 , 4227210, 4228102,
                     4228112, 4230254, 4231917, 4235410, 4237068,
                     4240589, 4245270, 4252384, 4263902, 4295011,
                     4304377, 4312138, 4321756, 4322638, 4325113,
                     4326434, 4327944, 435216 , 439770, 443012,
                     443412, 443592)
  )

SELECT
  concept_name                                                           AS condition,
  ordered_data.condition_concept_id                                      AS condition_concept_id,
  count(*)                                                               AS condition_occurrences,
  min(age)                                                               AS min_age,
  round(avg(age), 2)                                                     AS avg_age,
  max(age)                                                               AS max_age,
  round(STDEV(age), 1)                                                   AS STDEV_age,
  MIN(CASE WHEN order_nr < .50 * population_size THEN 9999 ELSE age END) AS median,
  MIN(CASE WHEN order_nr < .75 * population_size THEN 9999 ELSE age END) AS percentile_75,
  MIN(CASE WHEN order_nr < .25 * population_size THEN 9999 ELSE age END) AS percentile_25

FROM
 ( SELECT
    condition_concept_id,
    YEAR(condition_start_date) - year_of_birth                                                                  AS age,
    ROW_NUMBER() OVER (PARTITION BY condition_concept_id ORDER BY (YEAR(condition_start_date) - year_of_birth)) AS order_nr
   FROM selected_conditions
   INNER JOIN cdm.person
     ON selected_conditions.person_id = person.person_id
 ) AS ordered_data
INNER JOIN
 ( SELECT
    condition_concept_id,
    COUNT(*) AS population_size
  FROM selected_conditions
  GROUP BY condition_concept_id
 ) AS population_sizes
ON ordered_data.condition_concept_id = population_sizes.condition_concept_id
  JOIN @vocab.concept ON concept_id = population_sizes.condition_concept_id
GROUP BY concept_name, ordered_data.condition_concept_id
ORDER BY ordered_data.condition_concept_id DESC;

-- CO22: Counts of conditions, stratified by condition type
-- This query is used to count conditions across all condition occurrence records stratified by condition occurrence type
SELECT 
  concept_name                      AS condition_occurrence_type, 
  condition_type_concept_id, 
  COUNT(*)                          AS occurrence_type_count
FROM cdm.condition_occurrence
INNER JOIN @vocab.concept 
ON concept_id = condition_type_concept_id
GROUP BY concept_name, condition_type_concept_id;

-- CO23: Distribution of condition occurrence month/year, stratified by condition.
-- This query is used to summary statistics of the condition month/year start dates across all condition occurrence records, stratified by condition (condition_concept_id).  The input to the query is a value  of a condition_concept_id.
SELECT condition_concept_id,
       concept_name,
       condition_month_year,
       count(*)                   AS occurrences_count
  FROM
      (SELECT condition_concept_id,
              concept_name,
              
              CONCAT(MONTH(condition_start_date), '-', YEAR(condition_start_date))  AS condition_month_year,
              MONTH(condition_start_date)                                           AS m1
        FROM cdm.condition_occurrence condition
        INNER JOIN @vocab.concept concept
        ON condition.condition_concept_id = concept.concept_id AND condition.condition_concept_id=192279
      ) AS m1
GROUP BY condition_concept_id,
         concept_name,
         condition_month_year,
         m1
ORDER BY m1;

-- CO24: Counts of genders, stratified by condition
-- This query is used to count all genders (gender_concept_id), stratified by condition (condition_concept_id). All existing value combinations are summarized. Since some of the conditions have values only for one of the genders, in order not to present the concept id and name twice, a CASE clause is used.
SELECT
      CASE
        WHEN male_id<> null THEN male_id
        ELSE female_id
      END                                  AS concept_id,

      CASE
        WHEN male_concept_name<> null THEN male_concept_name
        ELSE female_concept_name
      END                                  AS name,
        count_male,
        count_female
  FROM
    (SELECT male_list.condition_concept_id        AS male_id,
            male_list.concept_name                AS male_concept_name,
            male_list.count_male                  AS count_male ,
            female_list.condition_concept_id      AS female_id,
            female_list.concept_name              AS female_concept_name,
            female_list.count_female              AS count_female
      FROM
        (SELECT condition_concept_id,
                concept_name,
                count(*)                          AS count_male
          FROM cdm.condition_occurrence condition
          INNER JOIN cdm.concept concept
          ON condition.condition_concept_id=concept.concept_id
             AND person_id IN (SELECT person_id
                               FROM cdm.person
                               WHERE gender_concept_id=8507 --Male
                               )
          GROUP BY  condition_concept_id, concept_name
        ) AS male_list

        FULL JOIN

        (SELECT condition_concept_id,
                concept_name,
                count(*)                          AS count_female
          FROM cdm.condition_occurrence condition
          INNER JOIN cdm.concept concept
          ON condition.condition_concept_id=concept.concept_id
             AND person_id IN (SELECT person_id
                               FROM cdm.person
                               WHERE gender_concept_id=8532 --Female
                               )
          GROUP BY condition_concept_id, concept_name
        ) AS female_list

        ON male_list.condition_concept_id=female_list.condition_concept_id
    ) AS counts_disease_gender
;

-- CO25: Counts of condition records per person, stratified by condition.
-- Count number of condition occurrences per person stratified by condition.
SELECT condition_concept_id, 
       num_of_occurrences,
       count(*) num_of_patients
FROM 
  (SELECT condition_concept_id, 
          person_id, 
          count(*) num_of_occurrences
    FROM cdm.condition_occurrence condition
    WHERE condition.condition_concept_id = 200219 -- Input condition
    GROUP BY person_id, condition_concept_id
  ) AS counts_condition_person
GROUP BY condition_concept_id, num_of_occurrences;
