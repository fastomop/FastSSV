-- PE02: Number of patients of specific gender in the dataset
-- Use this query to determine the number of women and men in an a databse. The gender concept code for women is 8532 and for men is 8507. There are also unknown gender (8551), other (8521) and ambiguous (8570).
SELECT COUNT(person_id) AS num_persons
FROM cdm.person
WHERE gender_concept_id = 8532;

-- PE03: Number of patients grouped by gender
-- This query is similar to PE02, but it lists all available genders (male, female, unknown, ambiguous, other) across all person records. The input to the query is a value (or a comma-separated list of values) of a gender_concept_id. If the input is omitted, all possible values for gender_concept_id are summarized.
SELECT
  person.gender_concept_id,
  concept.concept_name    AS gender_name,
  COUNT(person.person_id) AS num_persons
FROM cdm.person
  JOIN @vocab.concept ON person.gender_concept_id = concept.concept_id
GROUP BY person.gender_concept_id, concept.concept_name;

-- PE06: Number of patients grouped by year of birth
-- Counts the year of birth (year_of_birth) across all person records. All existing values for year of birth are summarized.
SELECT
  year_of_birth,
  COUNT(person_id) AS num_persons
FROM cdm.person
GROUP BY year_of_birth
ORDER BY year_of_birth
;

-- PE07: Number of patients grouped by residence state location
-- This query is used to count the locations (location_id) across all person records. All possible values for location are summarized.
SELECT
  state    AS state_abbr,
  COUNT(*) AS num_persons
FROM cdm.person
  LEFT JOIN cdm.location ON person.location_id = location.location_id
GROUP BY state
ORDER BY state
;

-- PE08: Number of patients grouped by zip code of residence
-- Counts the patients' zip of their residence location across all person records. All possible values for zip are summarized. Zip code contains only the first 3 digits in most databases.
SELECT
  state,
  zip,
  COUNT(*) AS num_persons
FROM cdm.person
  LEFT JOIN cdm.location ON person.location_id = location.location_id
GROUP BY state, zip
ORDER BY state, zip
;

-- PE09: Number of patients by gender, stratified by year of birth
-- Count the genders (gender_concept_id) across all person records, arrange into groups by year of birth.
-- All possible values for gender concepts stratified by year of birth are summarized.
SELECT
  gender_concept_id,
  concept_name     AS gender_name,
  year_of_birth    AS year_of_birth,
  COUNT(*)         AS num_persons
FROM cdm.person
  JOIN @vocab.concept
  ON person.gender_concept_id = concept.concept_id
GROUP BY person.gender_concept_id, concept.concept_name, person.year_of_birth
ORDER BY concept.concept_name, person.year_of_birth;

-- PE10: Number of patients by day of the year
-- This query is used to count the day of birth across all person records. All possible combinations for month and day of birth are summarized. Not all databases maintain day of birth. This query is only available from CDM V4 and above.
SELECT
  month_of_birth,
  day_of_birth,
  count(*) AS num_persons
FROM cdm.person
GROUP BY month_of_birth, day_of_birth
ORDER BY month_of_birth, day_of_birth
;

-- PE11: Number of patients by month of birth
-- This query is used to count number of patients grouped by month of birth within all person records. All possible values for month of birth are summarized. Not all databases maintain month of birth. This query is only available from CDM V4 and above.
SELECT
  month_of_birth AS month_of_year,
  count(*)       AS num_persons
FROM cdm.person
GROUP BY month_of_birth
ORDER BY month_of_birth
;

-- PE12: Distribution of year of birth
-- This query is used to to provide summary statistics for the age across all patient records: the mean, the standard deviation, the minimum, the 25th percentile, the median, the 75th percentile, the maximum. No input is required for this query.
SELECT
  percentile_25,
  median,
  percentile_75,
  MIN(year_of_birth)                  AS minimum,
  MAX(year_of_birth)                  AS maximum,
  CAST(AVG(year_of_birth) AS INTEGER) AS mean,
  STDEV(year_of_birth)                AS stddev
FROM
  (SELECT
     MAX(CASE WHEN (percentile = 1) THEN year_of_birth END) AS percentile_25,
     MAX(CASE WHEN (percentile = 2) THEN year_of_birth END) AS median,
     MAX(CASE WHEN (percentile = 3) THEN year_of_birth END) AS percentile_75
   FROM
     (SELECT
        year_of_birth,
        births,
        /* The first sum is the sum of all the values from the first year of birth
        to the current year.  The second sum is the total of all the years of birth.
--         The result is a cumulative percent of the total for each year.  You want to
        capture when the percentage goes from 24 to 25 as percentile_25, from 49 to 50
        as the median and from 74 to 75 as the percentile_75.  Multiplying by 4 then SA
        adding 1 just makes so that instead of looking at percentage, you get the whole
        number 1 if the percentage is less than 25, 2 when the percentage is between 25
        and 50, and so on.
        */
        FLOOR(CAST(SUM(births)
                   OVER (
                     ORDER BY year_of_birth
                     ROWS UNBOUNDED PRECEDING ) AS DECIMAL)
              / CAST(SUM(births)
                     OVER (
                       ORDER BY year_of_birth
                       ROWS BETWEEN UNBOUNDED PRECEDING
                       AND UNBOUNDED FOLLOWING ) AS DECIMAL)
              * 4
        ) + 1 AS percentile
      FROM -- Year with number of birthsQ
        (SELECT
           year_of_birth,
           COUNT(*) AS births
         FROM cdm.person
         GROUP BY year_of_birth
        ) t
     ) tt
   WHERE percentile <= 3
  ) percentile_table
CROSS JOIN cdm.person
GROUP BY percentile_25, median, percentile_75
;
