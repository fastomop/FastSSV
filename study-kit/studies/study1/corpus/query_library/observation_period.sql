-- OP01: Count number of people who have at least one observation period in the database that is longer than 365 days.
-- ## Query
SELECT COUNT(DISTINCT person_ID) AS NUM_persons
FROM cdm.observation_period op
WHERE DATEDIFF(day,op.observation_period_START_DATE,op.observation_period_END_DATE) >= 365;

-- OP02: Distribution of length of observation, in months, among first observation periods across the population
-- Count distribution of length of observation, in months, among first observation periods across the population.
SELECT
  FLOOR(DATEDIFF(day, observation_period_start_date, observation_period_end_date)/30) AS num_months,
  COUNT(DISTINCT person_id) AS num_persons
FROM
  ( SELECT
      person_ID,
      observation_period_START_DATE,
      observation_period_END_DATE,
      rank() OVER (PARTITION BY person_ID ORDER BY observation_period_START_DATE ASC) AS OP_NUMBER
    FROM cdm.observation_period
  ) AS OP1
WHERE op_number = 1
GROUP BY FLOOR(DATEDIFF(day,observation_period_START_DATE, observation_period_END_DATE)/30)
ORDER BY FLOOR(DATEDIFF(day,observation_period_START_DATE, observation_period_END_DATE)/30) ASC
;

-- OP03: Number of people continuously observed throughout a year.
-- Count number of people continuously observed throughout a specified year.
SELECT
  COUNT(DISTINCT person_ID) AS num_persons
FROM cdm.observation_period
WHERE observation_period_start_date <= '01-jan-2011'
AND observation_period_end_date >= '31-dec-2011';

-- OP04: Number of people who have gap in observation (two or more observations)
-- Count number of people who have two or more observations.
SELECT COUNT_BIG(person_id) AS num_persons
FROM -- more than one observation period
  (SELECT
    person_id
   FROM cdm.observation_period
   GROUP BY person_id
   HAVING COUNT_BIG( person_id ) > 1
  ) AS t;

-- OP05: Average length of observation, in month.
-- Count average length of observation period in months.
SELECT 
  FLOOR(AVG(DATEDIFF(day, observation_period_start_date, observation_period_end_date)/30)) AS num_months
FROM cdm.observation_period;

-- OP06: Average length of observation, in days.
-- Count average number of observation period days.
SELECT 
  AVG(DATEDIFF(day,observation_period_start_date,observation_period_end_date)) AS num_days
FROM cdm.observation_period;

-- OP07: Distribution of age across all observation period records
-- Count distribution of age across all observation period records:  the mean, the standard deviation, the minimum, the 25th percentile, the median, the 75th percentile, the maximum and the number of missing values. No input is required for this query.
WITH age_distribution AS 
  ( SELECT 
      DISTINCT u.person_id, 
      YEAR(first_observation_date) - year_of_birth AS age
    FROM -- person, first observation date
    ( SELECT 
        person_id,
        MIN(observation_period_start_date) AS first_observation_date
      FROM cdm.observation_period
      GROUP BY person_id
    ) AS u
    INNER JOIN cdm.person 
    ON u.person_id = person.person_id
    WHERE year_of_birth IS NOT NULL
  ) 
SELECT 
  COUNT(*)                                                                      AS num_people,
  min( age )                                                                    AS min_age,
  max( age )                                                                    AS max_age,
  round( avg( age ), 2 )                                                        AS avg_age,
  round( STDEV( age ), 1 )                                                      AS stdev_age,
    ROUND(STDEV(age), 1)                                                        AS STDEV_value,
    MIN(CASE WHEN order_nr < .25 * population_size THEN 9999 ELSE age END)      AS percentile_25,
    MIN(CASE WHEN order_nr < .50 * population_size THEN 9999 ELSE age END)      AS median_age,
    MIN(CASE WHEN order_nr < .75 * population_size THEN 9999 ELSE age END)      AS percentile_75

FROM 
 ( SELECT 
     age                                                     AS age,
     ROW_NUMBER() OVER (ORDER BY age)                        AS order_nr,
     (SELECT COUNT(*) FROM age_distribution ) AS population_size
   FROM age_distribution
 ) ordered_data;

-- OP08: Distribution of observation period records per person
-- Counts the number of observation period records (observation_period_id) for all persons:
-- the mean, the standard deviation, the minimum, the 25th percentile, the median, the 75th percentile,
-- the maximum and the number of missing values. There is no input required for this query.
WITH obser_person AS
  ( SELECT
      observation_period.person_id,
      COUNT(*) AS observation_periods
    FROM cdm.observation_period
    INNER JOIN cdm.person 
    ON observation_period.person_id = person.person_id
    GROUP BY observation_period.person_id
  )

SELECT 
  MIN( observation_periods )                                                              AS min_periods ,
  MAX( observation_periods )                                                              AS max_periods ,
  round( avg( observation_periods ), 2 )                                                  AS avg_periods ,
  round( STDEV( observation_periods ), 1 )                                                AS STDEV_periods ,
  MIN(CASE WHEN order_nr < .25 * population_size THEN 9999 ELSE observation_periods END)  AS percentile_25,
  MIN(CASE WHEN order_nr < .50 * population_size THEN 9999 ELSE observation_periods END)  AS median,
  MIN(CASE WHEN order_nr < .75 * population_size THEN 9999 ELSE observation_periods END)  AS percentile_75

FROM 
 ( SELECT 
     observation_periods                                                     AS observation_periods,
     ROW_NUMBER() OVER (ORDER BY observation_periods)                        AS order_nr,
     (SELECT COUNT(*) FROM obser_person )                                    AS population_size
   FROM obser_person
 ) ordered_data;

-- OP09: Observation period records per person
-- List all people (person_id) who has specific number of observations. The input to the query is a value (or a comma-separated list of values) for a record count.
SELECT p.person_id, count(1) observation_period_count
FROM cdm.observation_period p
GROUP BY p.person_id
having count(1) = 3;

-- OP10: Observation period records stratified by observation month
-- Counts the observation period records stratified by observation month. All possible values are summarized.
WITH table_months AS (
SELECT top 12 row_number()over(order by person_id) as month from cdm.observation_period
)
SELECT
  month,
  SUM( observations )                                                     AS num_observations
FROM
  ( SELECT
      month                                                               AS month,
      min_count +
        CASE
          WHEN MONTH >= start_month AND MONTH <= start_month_remainder_check
            THEN 1
          WHEN MONTH >= 1 AND MONTH <= start_month + remainder - 12
            THEN 1
          ELSE 0
        END                                                                AS observations
  -- month | person_id | start_date |  end_date  | min_count | start_month | remainder     
  FROM table_months
  CROSS JOIN
    ( SELECT
        person_id,
        start_date,
        end_date,
        min_count,
        start_month,
        remainder,
        CASE
          -- Sign -1 for negative + 1 for postivie NULL for NULL 0 for 0
          WHEN SIGN(start_month + remainder - 12) = -1 THEN start_month + remainder
          ELSE 12
        END                                                                 AS start_month_remainder_check

      FROM
        ( SELECT
            person_id,
            observation_period_start_date                                                                AS start_date,
            observation_period_end_date                                                                  AS end_date,
            round(DATEDIFF(day, observation_period_start_date,observation_period_end_date ), 0 )            AS months /* number of complete years */ ,
            floor(round(DATEDIFF(day, observation_period_start_date,observation_period_end_date)/30,0)/12) AS min_count ,
            MONTH(observation_period_start_date ) start_month ,
			-- using n-m*floor(n/m) for n % m, since mod() is not standard on SQL Server and % is not standard on Oracle
			cast(round(DATEDIFF(day, observation_period_start_date,observation_period_end_date)/30,0) AS integer) - 12*floor(cast(round(DATEDIFF(day, observation_period_start_date,observation_period_end_date)/30,0) AS integer)/12) AS remainder
          FROM cdm.observation_period
        ) t_0
    ) t_1
  ) t_2
GROUP BY month
ORDER BY month;

-- OP11: Distribution of observation period end dates
-- This query is used to to provide summary statistics for observation period end dates (observation_period_end_date) across all observation period records: the mean, the standard deviation, the minimum, the 25th percentile, the median, the 75th percentile, the maximum and the number of missing values. No input is required for this query.
WITH op AS
  (SELECT
      DATEDIFF(day,DATEFROMPARTS(1900,1,1),observation_period_end_date) diffs,
      CAST(CONVERT(VARCHAR, observation_period_end_date, 112) AS INTEGER) AS end_date,
	  COUNT(*)OVER() AS population_size
   FROM cdm.observation_period
  )
SELECT
  CONVERT(DATE, CAST( min(end_date) AS VARCHAR ))                                                                    AS min_end_date,
  CONVERT(DATE, CAST( max(end_date) AS VARCHAR ))                                                                    AS max_end_date,
  DATEADD(day, ROUND(AVG(CAST(diffs AS BIGINT)),1), DATEFROMPARTS(1900,1,1)) AS avg_end_date,
  round( STDEV( end_date ), 1 )                                                                                      AS STDEV_days ,
  CONVERT(DATE, CAST(MIN(CASE WHEN order_nr < .25 * population_size THEN 9999999999 ELSE end_date END) AS VARCHAR))  AS percentile_25,
  CONVERT(DATE, CAST(MIN(CASE WHEN order_nr < .50 * population_size THEN 9999999999 ELSE end_date END) AS VARCHAR))  AS median,
  CONVERT(DATE, CAST(MIN(CASE WHEN order_nr < .75 * population_size THEN 9999999999 ELSE end_date END) AS VARCHAR))  AS percentile_75

FROM
 ( SELECT
     diffs,
	 end_date                                                     AS end_date,
     ROW_NUMBER() OVER (ORDER BY end_date)                        AS order_nr,
     population_size
   FROM op
 ) ordered_data;

-- OP12: Distribution of observation period length
-- This query is used to provide summary statistics for the observation period length across all observation period records: the mean, the standard deviation, the minimum, the 25th percentile, the median, the 75th percentile, the maximum and the number of missing values. The length of an is defined as the difference between the start date and the end date. No input is required for this query.
WITH w AS 
  (SELECT
    DATEDIFF(day, DATEADD(DAY,1,observation_period_start_date), observation_period_end_date)    AS period_length
  FROM cdm.observation_period
  ) 
SELECT 
  MIN( period_length )                                                              AS min_periods,
  MAX( period_length )                                                              AS max_periods,
  round( avg( period_length ) , 2 )                                                 AS avg_period,
  round( STDEV( period_length ) , 1 )                                               AS STDEV_period,
  MIN(CASE WHEN order_nr < .25 * population_size THEN 9999 ELSE period_length END)  AS percentile_25,
  MIN(CASE WHEN order_nr < .50 * population_size THEN 9999 ELSE period_length END)  AS median,
  MIN(CASE WHEN order_nr < .75 * population_size THEN 9999 ELSE period_length END)  AS percentile_75
FROM 
 ( SELECT 
     period_length                                                     AS period_length,
     ROW_NUMBER() OVER (ORDER BY period_length)                        AS order_nr,
     (SELECT COUNT(*) FROM w )                                    AS population_size
   FROM w
 ) ordered_data;

-- OP13: Distribution of observation period start dates
-- This query is used to to provide summary statistics for observation period start dates (observation_period_start_date) across all observation period records: the mean, the standard deviation, the minimum, the 25th percentile, the median, the 75th percentile, the maximum and the number of missing values. No input is required for this query.
WITH op AS
  (SELECT
      DATEDIFF(day,DATEFROMPARTS(1900,1,1),observation_period_start_date) diffs,
      ROW_NUMBER() over (order by observation_period_start_date) AS order_nr,
      CAST(CONVERT(VARCHAR, observation_period_start_date, 112) AS INTEGER) AS start_date,
      observation_period_start_date AS org_start_date,
      COUNT(*)OVER() AS population_size
   FROM cdm.observation_period
  )

SELECT
  MIN(org_start_date) AS min_start_date,
  MAX(org_start_date) AS max_start_date,
  DATEADD(day, ROUND(AVG(CAST(diffs AS BIGINT)),1), DATEFROMPARTS(1900,1,1)) AS avg_start_date,
  ROUND(STDEV(start_date), 1)                                             AS STDEV_days,
  MIN(CASE WHEN order_nr < .25 * population_size THEN DATEFROMPARTS(9999,12,31) ELSE org_start_date END) AS percentile_25,
  MIN(CASE WHEN order_nr < .50 * population_size THEN DATEFROMPARTS(9999,12,31) ELSE org_start_date END) AS median,
  MIN(CASE WHEN order_nr < .75 * population_size THEN DATEFROMPARTS(9999,12,31) ELSE org_start_date END) AS percentile_75
FROM op
;

-- OP14: Distribution of age, stratified by gender
-- This query is used to provide summary statistics for the age across all observation records stratified by gender (gender_concept_id): the mean, the standard deviation, the minimum, the 25th percentile, the median, the 75th percentile, the maximum and the number of missing values. The age value is defined by the earliest observation date. Age is summarized for all existing gender_concept_id values.
WITH t AS 
  ( SELECT 
      p.person_id, 
      ISNULL( concept_name, 'MISSING' ) AS gender,
      YEAR(first_observation_date ) - year_of_birth AS age
    FROM -- person, first observation period date
      ( SELECT 
          person_id,
          MIN( observation_period_start_date ) AS first_observation_date
        FROM cdm.observation_period
        GROUP BY person_id
      ) AS p
    INNER JOIN cdm.person 
    ON p.person_id = person.person_id
    LEFT OUTER JOIN @vocab.concept 
    ON person.gender_concept_id = concept.concept_id
    WHERE year_of_birth IS NOT NULL
  )

SELECT
  ordered_data.gender,
  COUNT(*)                                                               AS num_people,
  MIN( age )                                                             AS min_age,
  MAX( age )                                                             AS max_age,
  ROUND( avg( age ), 2 )                                                 AS avg_age,
  ROUND( STDEV( age ), 1 )                                               AS STDEV_age,
  MIN(CASE WHEN order_nr < .25 * population_size THEN 9999 ELSE age END) AS percentile_25,
  MIN(CASE WHEN order_nr < .50 * population_size THEN 9999 ELSE age END) AS median,
  MIN(CASE WHEN order_nr < .75 * population_size THEN 9999 ELSE age END) AS percentile_75
FROM 
 ( SELECT 
    gender                                                               AS gender,
    age                                                                  AS age,
    ROW_NUMBER() OVER (PARTITION BY gender ORDER BY age)                 AS  order_nr
  FROM t
) AS ordered_data
INNER JOIN 
 ( SELECT gender,
    COUNT(*) AS population_size
   FROM t
   GROUP BY gender
) AS population_sizes
 ON ordered_data.gender = population_sizes.gender
GROUP BY ordered_data.gender;

-- OP15: Counts of age, stratified by gender
-- This query is used to count the age across all observation records stratified by gender (gender_concept_id). The age value is defined by the earliest observation date. Age is summarized for all existing gender_concept_id values.
SELECT
  age,
  gender,
  COUNT(*) AS num_people
FROM
  ( SELECT
      w.person_id,
      ISNULL( concept_name, 'MISSING' )                     AS gender,
      YEAR(first_observation_date ) - year_of_birth         AS age
    FROM
      ( SELECT
          person_id,
          MIN( observation_period_start_date ) AS first_observation_date
        FROM cdm.observation_period
        GROUP BY person_id
      ) AS w
     INNER JOIN cdm.person
     ON w.person_id = person.person_id
     LEFT OUTER JOIN @vocab.concept
     ON person.gender_concept_id = concept.concept_id
     WHERE YEAR(first_observation_date) - year_of_birth >= 0
  ) AS z
GROUP BY age, gender
ORDER BY age, gender;

-- OP16: Count of genders, stratified by year and age group
-- This query is used to count the genders (gender_concept_id) across all observation period records stratified by year and age group. The age groups are calculated as 10 year age bands from the age of a person at the observation period start date. All possible value combinations are summarized.
SELECT
  observation_year,
  age_group,
  gender,
  COUNT(*) AS num_people
FROM
  (SELECT
    DISTINCT person_id ,
    YEAR(observation_period_start_date ) AS observation_year
   FROM cdm.observation_period
  ) AS z
INNER JOIN
  (SELECT
    person_id,
    gender ,
    CONCAT(CAST(FLOOR( age / 10 ) * 10 AS VARCHAR),' to ',CAST(( FLOOR( age / 10 ) * 10 ) + 9 AS VARCHAR)) AS age_group
   FROM
    (SELECT
      person_id                                        AS person_id,
      ISNULL( concept_name, 'MISSING' )                AS gender,
      year_of_birth                                    AS year_of_birth,
      YEAR(first_observation_date ) - year_of_birth    AS age
    FROM
      ( SELECT
          person.person_id,
          gender_concept_id,
          year_of_birth,
          MIN( observation_period_start_date ) AS first_observation_date
        FROM cdm.observation_period
        INNER JOIN cdm.person
        ON observation_period.person_id = person.person_id
        GROUP BY person.person_id, gender_concept_id, year_of_birth
      ) AS y
    LEFT OUTER JOIN @vocab.concept
    ON concept_id = gender_concept_id
    WHERE year_of_birth IS NOT NULL
    ) AS w
  WHERE age >= 0
  ) AS m
  ON z.person_id = m.person_id
GROUP BY
  observation_year,
  age_group,
  gender
ORDER BY
  observation_year,
  age_group,
  gender;

-- OP17: Counts of observation period records stratified by observation end date month.
-- This query is used to count the observation period records stratified by observation month and person end. person end is an indicator whether a person has completed the last observation period in a given observation month. All possible values are summarized.
WITH observation_period_month AS
  ( SELECT
      MONTH(observation_period_end_date) AS observation_month
      FROM cdm.observation_period
  )
SELECT
  observation_month,
  count(*) AS num_observations
FROM observation_period_month
GROUP BY observation_month
ORDER BY 1;

-- OP18: Counts of observation period records stratified by start of observation month
-- This query is used to count the observation period records stratified by observation month and person end. person end is an indicator whether a person has initiated the first observation period in a given observation month. All possible values are summarized.
WITH observation_period_month AS
  ( SELECT
      MONTH(observation_period_start_date) AS observation_month
      FROM cdm.observation_period
  )
SELECT
  observation_month,
  COUNT(*)                             AS num_observations
FROM observation_period_month
GROUP BY observation_month
ORDER BY 1;

-- OP19: Distribution of observation period length, stratified by age.
-- This query is used to provide summary statistics for the observation period length across all observation period records stratified by age: the mean, the standard deviation, the minimum, the 25th percentile, the median, the 75th percentile, the maximum and the number of missing values.
-- The length of an is defined as the difference between the start date and the end date.
-- The age value is defined at the time of the observation date. All existing age values are summarized.
WITH w AS
  ( SELECT
      w_0.person_id,
      age,
      period_length
    FROM
       /* person, age */
      (SELECT
        person.person_id,
        YEAR(first_observation_date ) - year_of_birth AS age
       FROM
        ( SELECT
            person_id ,
            MIN( observation_period_start_date ) AS first_observation_date
          FROM cdm.observation_period
          GROUP BY person_id
        ) AS person_first_od
        INNER JOIN cdm.person person
        ON person_first_od.person_id = person.person_id
        WHERE year_of_birth IS NOT NULL
      ) AS w_0
    INNER JOIN  
     /* person, period_length */
      (SELECT
        person_id,
        DATEDIFF(day,DATEADD(DAY,1,observation_period_start_date), observation_period_end_date) AS period_length
       FROM cdm.observation_period
      ) AS person_date_diff  
    ON w_0.person_id = person_date_diff.person_id  
  )
SELECT
  ordered_data.age,
  COUNT(*)                                                                         AS observation_periods_cnt,
  MIN(period_length)                                                               AS min_period,
  MAX(period_length)                                                               AS max_period,
  ROUND(AVG( period_length ), 2)                                                   AS avg_period,
  ROUND(STDEV( period_length ), 1)                                                 AS STDEV_period,
  MIN(CASE WHEN order_nr < .50 * population_size THEN 9999 ELSE period_length END) AS percentile_25,
  MIN(CASE WHEN order_nr < .50 * population_size THEN 9999 ELSE period_length END) AS median,
  MIN(CASE WHEN order_nr < .50 * population_size THEN 9999 ELSE period_length END) AS percentile_75
FROM
 ( SELECT age,
    period_length,
    ROW_NUMBER() OVER (PARTITION BY age ORDER BY period_length) AS  order_nr
  FROM w
) AS ordered_data
INNER JOIN
 ( SELECT age,
    COUNT(*) AS population_size
   FROM w
   GROUP BY age
) AS population_sizes
 ON ordered_data.age = population_sizes.age
GROUP BY ordered_data.age;

-- OP20: Distribution of observation period length, stratified by gender.
-- This query is used to provide summary statistics for the observation period length across all observation period records stratified by gender (gender_concept_id): the mean, the standard deviation, the minimum, the 25th percentile, the median, the 75th percentile, the maximum and the number of missing values. The length of an is defined as the difference between the start date and the end date. All existing gender_concept_id values are summarized.
WITH w AS
 ( SELECT
      person_gender.person_id,
      gender,
      period_length
    FROM /* person, gender */
      ( SELECT
          person.person_id ,
          concept_name                           AS gender
        FROM
          ( SELECT
              person_id,
              MIN(observation_period_start_date) AS first_observation_date
            FROM cdm.observation_period
            GROUP BY person_id
          ) AS person_first_observation
    INNER JOIN cdm.person
    ON person_first_observation.person_id = person.person_id
    INNER JOIN @vocab.concept
    ON concept.concept_id = person.gender_concept_id
    WHERE year_of_birth IS NOT NULL
      ) AS person_gender
    INNER JOIN
      ( SELECT
          person_id,
          DATEDIFF(day,observation_period_start_date,observation_period_end_date) + 1 AS period_length
        FROM cdm.observation_period
      ) AS person_period_length
    ON person_period_length.person_id = person_gender.person_id
  )

SELECT
  ordered_data.gender,
  COUNT(*)                                                                         AS observation_periods_cnt,
  MIN(period_length)                                                               AS min_period,
  MAX(period_length)                                                               AS max_period,
  ROUND(AVG( period_length ), 2)                                                   AS avg_period,
  ROUND(STDEV( period_length ), 1)                                                 AS STDEV_period,
  MIN(CASE WHEN order_nr < .50 * population_size THEN 9999 ELSE period_length END) AS percentile_25,
  MIN(CASE WHEN order_nr < .50 * population_size THEN 9999 ELSE period_length END) AS median,
  MIN(CASE WHEN order_nr < .50 * population_size THEN 9999 ELSE period_length END) AS percentile_75
FROM
 ( SELECT gender,
    period_length                                                                  AS period_length,
    ROW_NUMBER() OVER (PARTITION BY gender ORDER BY period_length)                 AS  order_nr
  FROM w
) AS ordered_data
INNER JOIN
 ( SELECT gender,
    COUNT(*) AS population_size
   FROM w
   GROUP BY gender
) AS population_sizes
 ON ordered_data.gender = population_sizes.gender
GROUP BY ordered_data.gender;
