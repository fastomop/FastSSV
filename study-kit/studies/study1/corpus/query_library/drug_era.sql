-- DER01: Which drug_exposure records belong to a drug_era?
-- This query is used to count all gender values (gender_concept_id) for all exposed persons stratified by drug (drug_concept_id). The input to the query is a value (or a comma-separated list of values) of a gender_concept_id and drug_concept_id. If the input is omitted, all existing value combinations are summarized.
select *
 from        cdm.drug_exposure e
 where
         exists
                (
                select 1
                from
                        cdm.drug_era r ,
                        @vocab.concept_ancestor m
                where
                        r.drug_era_id = 20
                and r.person_id = e.person_id
                and r.drug_concept_id = m.ancestor_concept_id
                and e.drug_concept_id = m.descendant_concept_id
                and (e.drug_exposure_start_date >= r.drug_era_start_date) AND (e.drug_exposure_start_date <= r.drug_era_end_date)
                );

-- DER02: What is cost of ERA? - era -> exposure -> cost
-- This query is used to count all gender values (gender_concept_id) for all exposed persons stratified by drug (drug_concept_id). The input to the query is a value (or a comma-separated list of values) of a gender_concept_id and drug_concept_id. If the input is omitted, all existing value combinations are summarized.
SELECT        sum(ISNULL(c.total_paid, 0)) as total_cost4era
FROM        cdm.drug_exposure e,
            cdm.cost c
WHERE
        exists
                (
                select        1
                from        cdm.drug_era r,
                            @vocab.concept_ancestor m
                where
                        r.drug_era_id = 20--&era_id
                        and r.person_id = e.person_id
                        and r.drug_concept_id = m.ancestor_concept_id
                        and e.drug_concept_id = m.descendant_concept_id
                        and (e.drug_exposure_start_date >= r.drug_era_start_date) AND (e.drug_exposure_start_date <= r.drug_era_end_date)
                )
AND e. drug_exposure_id = c.cost_event_id;

-- DER03: What is the number of distinct ingredients per patient?
-- Average number of distinct ingredients for all patients.
SELECT
        avg(cnt)
from
        (
                select
                        count(distinct r.drug_concept_id) cnt,
                        r.person_id
                FROM
                        cdm.drug_era r
                GROUP BY
                        r.person_id
        ) a;

-- DER04: What proportion of observation time is a person exposed to a given drug?
-- Calculate the proportion of a person's observation period that the person is exposed to a given drug.
SELECT (CASE WHEN o.totalObs = 0 THEN 0 ELSE 100 * (e.totExposure * 1.0 / o.totalObs * 1.0) END) AS proportion
FROM (
         SELECT SUM(datediff(day, r.drug_era_start_date, r.drug_era_end_date)) AS totExposure,
                r.person_id
         FROM cdm.drug_era r
         WHERE r.person_id = 9717995
           AND r.drug_concept_id = 1549080
         GROUP BY r.person_id
     ) e
JOIN
     (
         SELECT sum(datediff(day, p.observation_period_start_date, p.observation_period_end_date)) AS totalObs,
                p.person_id
         FROM cdm.observation_period p
         GROUP BY p.person_id
     ) o
    ON o.person_id = e.person_id;

-- DER05: For a given indication, what proportion of patients take each indicated treatment?
-- For a given indication, calculate the proportion of patients that take each indicated treatment.
SELECT tt.concept_id, tt.concept_name, 100*(tt.cntPersons*1.0/tt.total*1.0) AS proportion FROM (
SELECT c.concept_id, c.concept_name, t.cntPersons, sum(cntPersons) over() AS total
FROM @vocab.concept c,
(SELECT er.drug_concept_id, count(DISTINCT er.person_id) AS cntPersons
FROM  @vocab.concept_relationship cr,
         @vocab.concept_ancestor ca,
      cdm.drug_era er
WHERE cr.concept_id_1 = ca.descendant_concept_id
  and er.drug_concept_id = ca.ancestor_concept_id
  and cr.concept_id_2 = 21001738--&era_id -- &Indication_id
  -- allow only indication relationships
  and cr.relationship_id IN ('Has FDA-appr ind', 'Has off-label ind', 'May treat', 'May prevent', 'CI by', 'Is off-label ind of', 'Is FDA-appr ind of', 'May be treated by')
GROUP BY er.drug_concept_id, cr.concept_id_2
) t
WHERE t.drug_concept_id = c.concept_id
) tt;

-- DER06: For a given class, what proportion of patients take each treatment in the class?
-- ## Query
select        tt.concept_id,
                tt.concept_name,
                100*(tt.cntPersons*1.0/tt.total*1.0) as proportion_count
from
        (
        select        c.concept_id,
                        c.concept_name,
                        t.cntPersons,
                        sum(cntPersons) over() as total
        from        @vocab.concept c,
                        (
                        select        r.drug_concept_id,
                                        count(distinct r.person_id) as cntPersons
                        FROM        @vocab.concept_ancestor ca,
                                        cdm.drug_era r
                        WHERE
                                ca.ancestor_concept_id        = 4324992
                        AND        r.drug_concept_id                = ca.descendant_concept_id
                        group by
                                r.drug_concept_id
                        ) t
        where
                t.drug_concept_id = c.concept_id
        ) tt;

-- DER07: What is the average time between eras for a given ingredient? ex. steroids for RA
-- Calculate the average time between eras for a given ingredient.
SELECT avg(datediff(day, t.drug_era_end_date, t.next_era_start)) AS num_days
FROM (
         SELECT r.drug_era_end_date,
                lead(r.drug_era_start_date)
                OVER (PARTITION BY r.person_id, r.drug_concept_id ORDER BY r.drug_era_start_date) AS next_era_start
         FROM cdm.drug_era r
         WHERE r.drug_concept_id = 1304643
     ) t
WHERE t.next_era_start IS NOT NULL;

-- DER08: Counts of drug records
-- This query is used to count the drug concepts across all drug era records. The input to the query is a value (or a comma-separated list of values) of a drug_concept_id. If the input is omitted, all possible values are summarized. values are summarized.
SELECT count(1) AS total_count FROM cdm.drug_era r WHERE r.drug_concept_id in (1304643, 1549080);

-- DER09: Counts of persons taking drugs
-- This query is used to count the persons with any number of eras with exposure to a certain drug (drug_concept_id) . The input to the query is a value (or a comma-separated list of values) of a drug_concept_id. If the input is omitted, all possible values are summarized.
select count(distinct r.person_id) as persons_count
from cdm.drug_era r
where r.drug_concept_id in (1304643, 1549080);

-- DER10: Distribution of drug era end dates
-- This query is used to to provide summary statistics for drug era end dates (drug_era_end_date) across all drug era records: the mean, the standard deviation, the minimum, the 25th percentile, the median, the 75th percentile, the maximum and the number of missing values. No input is required for this query.
SELECT DISTINCT MIN(tt.end_date) over () AS min_date
,      MAX(tt.end_date) over () AS max_date
,      DATEADD(day, (AVG(CAST(tt.end_date_num AS BIGINT)) OVER ()), tt.min_date) AS avg_date
,      ROUND(STDEV(tt.end_date_num) over (), 0) AS STDEV_days
,      DATEADD(day, MIN(CASE WHEN tt.order_nr < .25 * tt.population_size THEN 9999 ELSE tt.end_date_num END) over (), tt.min_date) AS percentile_25_date
,      DATEADD(day, MIN(CASE WHEN tt.order_nr < .50 * tt.population_size THEN 9999 ELSE tt.end_date_num END) over (), tt.min_date) AS median_date
,      DATEADD(day, MIN(CASE WHEN tt.order_nr < .75 * tt.population_size THEN 9999 ELSE tt.end_date_num END) over (), tt.min_date) AS percentile_75_date
FROM
    (
        SELECT DATEDIFF(day, (MIN(t.drug_era_end_date) OVER()), t.drug_era_end_date) AS end_date_num
        ,      t.drug_era_end_date AS end_date
        ,      MIN(t.drug_era_end_date) OVER() AS min_date
        ,      MAX(t.drug_era_end_date) OVER () AS max_date
        ,      ROW_NUMBER() OVER (ORDER BY t.drug_era_end_date) order_nr
        ,      (SELECT COUNT(*) FROM cdm.drug_era) AS population_size
        FROM cdm.drug_era t
    ) tt
GROUP BY tt.order_nr
,        tt.population_size
,        tt.min_date
,        tt.end_date
,        tt.end_date_num;

-- DER11: Distribution of drug era start dates
-- This query is used to to provide summary statistics for drug era start dates (drug_era_start_date) across all drug era records: the mean, the standard deviation, the minimum, the 25th percentile, the median, the 75th percentile, the maximum and the number of missing values. No input is required for this query.
SELECT DISTINCT MIN(tt.start_date) OVER () AS min_date
,      MAX(tt.start_date) OVER () AS max_date
,      DATEADD(day, (AVG(CAST(tt.start_date_num AS BIGINT)) OVER ()), tt.min_date) AS avg_date
,      ROUND(STDEV(tt.start_date_num) OVER (), 0) AS STDEV_days
,      DATEADD(day, MIN(CASE WHEN tt.order_nr < .25 * tt.population_size THEN 9999 ELSE tt.start_date_num END) over (), tt.min_date) AS percentile_25_date
,      DATEADD(day, MIN(CASE WHEN tt.order_nr < .50 * tt.population_size THEN 9999 ELSE tt.start_date_num END) over (), tt.min_date) AS median_date
,      DATEADD(day, MIN(CASE WHEN tt.order_nr < .75 * tt.population_size THEN 9999 ELSE tt.start_date_num END) over (), tt.min_date) AS percentile_75_date
FROM (
       SELECT DATEDIFF(day, (MIN(t.drug_era_start_date) OVER()), t.drug_era_start_date) AS start_date_num
       ,      t.drug_era_start_date AS start_date
       ,      MIN(t.drug_era_start_date) OVER() min_date
       ,      MAX(t.drug_era_start_date) OVER() max_date
       ,      ROW_NUMBER() OVER (ORDER BY t.drug_era_start_date) order_nr
       ,      (SELECT COUNT(*) FROM cdm.drug_era) AS population_size
       FROM cdm.drug_era t
) tt
GROUP BY tt.order_nr
,        tt.population_size
,        tt.min_date
,        tt.start_date
,        tt.start_date_num;

-- DER12: Counts of drug types
-- This query is used to count the drug types (drug_type_concept_id) across all drug era records. The input to the query is a value (or a comma-separated list of values) of a drug_type_concept_id. If the input is ommitted, all possible values are summarized.
select count(1) as cntRecs, r.drug_type_concept_id
from cdm.drug_exposure r
group by r.drug_type_concept_id;

-- DER13: Distribution of number of distinct drugs persons take
-- This query is used to provide summary statistics for the number of number of different distinct drugs (drug_concept_id) of all exposed persons: the mean, the standard deviation, the minimum, the 25th percentile, the median, the 75th percentile, the maximum and the number of missing values. No input is required for this query.
WITH tt AS (
  SELECT COUNT(DISTINCT t.drug_concept_id) AS stat_value
  ,      ROW_NUMBER() OVER (ORDER BY COUNT(DISTINCT t.drug_concept_id)) order_nr
  ,      (SELECT COUNT(DISTINCT person_id) FROM cdm.drug_era) AS population_size
  FROM cdm.drug_era t
  WHERE ISNULL(t.drug_concept_id, 0) > 0
  GROUP BY t.person_id
)
SELECT MIN(tt.stat_value) AS min_value
,      MAX(tt.stat_value) AS max_value
,      AVG(tt.stat_value) AS avg_value
,      ROUND(STDEV(tt.stat_value), 0) AS STDEV_value
,      MIN(CASE WHEN order_nr < .25 * population_size THEN 9999 ELSE stat_value END) AS percentile_25
,      MIN(CASE WHEN order_nr < .50 * population_size THEN 9999 ELSE stat_value END) AS median_value
,      MIN(CASE WHEN order_nr < .75 * population_size THEN 9999 ELSE stat_value END) AS percentile_75
FROM tt;

-- DER14: Counts of number of distinct drugs persons take
-- This query is used to count the number of different distinct drugs (drug_concept_id) of all exposed persons. The input to the query is a value (or a comma-separated list of values) for a number of concepts. If the input is ommitted, all possible values are summarized.
SELECT count(
distinct t.drug_concept_id) AS drug_count, t.person_id
FROM cdm.drug_era t
group by t.person_id
having count(
distinct t.drug_concept_id)
in (3, 4);

-- DER15: Distribution of drug era records per person
-- This query is used to provide summary statistics for the number of drug era records (drug_era_id) for all persons: the mean, the standard deviation, the minimum, the 25th percentile, the median, the 75th percentile, the maximum and the number of missing values. There is no input required for this query.
WITH tt AS
(
  SELECT COUNT(1) AS stat_value
  ,      ROW_NUMBER() OVER (ORDER BY COUNT(1)) order_nr
  ,      (SELECT COUNT(DISTINCT person_id) FROM cdm.drug_era) AS population_size
  FROM cdm.drug_era t
  GROUP BY t.person_id
)
SELECT MIN(tt.stat_value) AS min_value
,      MAX(tt.stat_value) AS max_value
,      AVG(tt.stat_value) AS avg_value
,      ROUND(STDEV(tt.stat_value), 0) AS STDEV_value
,      MIN(CASE WHEN order_nr < .25 * population_size THEN 9999 ELSE stat_value END) AS percentile_25
,      MIN(CASE WHEN order_nr < .50 * population_size THEN 9999 ELSE stat_value END) AS median_value
,      MIN(CASE WHEN order_nr < .75 * population_size THEN 9999 ELSE stat_value END) AS percentile_75
FROM tt;

-- DER16: Counts of drug era records per person
-- This query is used to count the number of drug era records (drug_era_id) for all persons. The input to the query is a value (or a comma-separated list of values) for a number of records per person. If the input is ommitted, all possible values are summarized.
SELECT
  count(1) AS s_count,
  t.person_id
FROM cdm.drug_era t
group by t.person_id
having count(1) in (3, 4);

-- DER17: Counts of drug era records stratified by observation month
-- This query is used to count the drug era records stratified by observation month. The input to the query is a value (or a comma-separated list of values) of a month. If the input is ommitted, all possible values are summarized.
SELECT MONTH(er.drug_era_start_date) month_num, COUNT(1) as eras_in_month_count
FROM cdm.drug_era er
WHERE MONTH(er.drug_era_start_date)
IN (3, 5)
GROUP BY MONTH(er.drug_era_start_date)
ORDER BY 1;

-- DER18: Distribution of age, stratified by drug
-- This query is used to provide summary statistics for the age across all drug era records stratified by drug (drug_concept_id): the mean, the standard deviation, the minimum, the 25th percentile, the median, the 75th percentile, the maximum and the number of missing values. The age value is defined by the earliest exposure. The input to the query is a value (or a comma-separated list of values) of a drug_concept_id. If the input is omitted, age is summarized for all existing drug_concept_id values.
SELECT drug_concept_id
,      min_value
,      max_value
,      avg_value
,      MIN(CASE WHEN order_nr < .25 * population_size THEN 9999 ELSE stat_value END) AS percentile_25
,      MIN(CASE WHEN order_nr < .50 * population_size THEN 9999 ELSE stat_value END) AS median_value
,      MIN(CASE WHEN order_nr < .75 * population_size THEN 9999 ELSE stat_value END) AS percentile_75
FROM (
         SELECT tt.drug_concept_id
         ,      tt.stat_value
         ,      MIN(tt.stat_value) OVER (partition by tt.drug_concept_id) AS min_value
         ,      MAX(tt.stat_value) OVER (partition by tt.drug_concept_id) AS max_value
         ,      AVG(tt.stat_value) OVER (partition by tt.drug_concept_id) AS avg_value
         ,      ROW_NUMBER() OVER (PARTITION BY tt.drug_concept_id ORDER BY tt.drug_concept_id, tt.stat_value) order_nr
         ,      population_size
         FROM (
                  SELECT YEAR((min(t1.drug_era_start_date) over (partition by t1.person_id, t1.drug_concept_id))) -
                              p1.year_of_birth as stat_value
                  ,      t1.drug_concept_id
                  FROM cdm.drug_era t1,
                       cdm.person p1
                  WHERE t1.person_id = p1.person_id
                    AND t1.drug_concept_id in (1300978, 1304643, 1549080)
              ) tt
         INNER JOIN (
             SELECT t2.drug_concept_id
             ,      COUNT(t2.drug_concept_id) as population_size
             FROM cdm.drug_era t2,
                  cdm.person p2
             WHERE t2.person_id = p2.person_id
               AND t2.drug_concept_id in (1300978, 1304643, 1549080)
             GROUP BY t2.drug_concept_id
         ) population_sizes
         ON tt.drug_concept_id = population_sizes.drug_concept_id
     ) ordered_data
GROUP BY ordered_data.drug_concept_id
,        min_value
,        max_value
,        avg_value;

-- DER21: Counts of drugs, stratified by year, age group and gender
-- This query is used to count drugs (drug_concept_id) across all drug era records stratified by year, age group and gender (gender_concept_id). The age groups are calculated as 10 year age bands from the age of a person at the drug era start date. The input to the query is a value (or a comma-separated list of values) of a drug_concept_id , year, age_group (10 year age band) and gender_concept_id. If the input is omitted, all existing value combinations are summarized.
SELECT
  tt.drug_concept_id,
  count(1) as s_count,
  tt.age_band,
  tt.year_of_Era,
  tt.gender_concept_id
from (
  SELECT
    floor( (YEAR(t.drug_era_start_date ) - p.year_of_birth )/10 ) as age_band,
        YEAR(t.drug_era_start_date) as year_of_era,
        p.gender_concept_id,
        t.drug_concept_id
  FROM
    cdm.drug_era t,
    cdm.person p
  where
    t.person_id = p.person_id and
    t.drug_concept_id in (1300978, 1304643, 1549080)
) tt
where
  tt.age_band in(3,4) and
  tt.year_of_Era in( 2007, 2008)
group by
  tt.age_band,
  tt.year_of_Era,
  tt.gender_concept_id,
  tt.drug_concept_id
order by
  tt.age_band,
  tt.year_of_Era,
  tt.gender_concept_id,
  tt.drug_concept_id
;

-- DER23: Distribution of drug era start dates, stratified by drug
-- This query is used to summary statistics of the drug era start dates (drug_era_start_date) across all drug era records, stratified by drug (drug_concept_id): the mean, the standard deviation, the minimum, the 25th percentile, the median, the 75th percentile, the maximum and the number of missing values. The input to the query is a value (or a comma-separated list of values) of a drug_concept_id. If the input is omitted, all possible values are summarized.
WITH drugs AS (
         SELECT DISTINCT drug_concept_id
         FROM   cdm.drug_era
         WHERE drug_concept_id IN (1300978, 1304643, 1549080)
     ),
     start_date AS (
         SELECT t1.drug_concept_id
         ,      drug_era_start_date start_date
         ,      MIN(t1.drug_era_start_date) OVER(partition by t1.drug_concept_id) min_start_date
         ,      DATEDIFF(day, MIN(t1.drug_era_start_date) OVER(PARTITION BY t1.drug_concept_id), t1.drug_era_start_date) AS start_date_num
         FROM cdm.drug_era t1
         WHERE t1.drug_concept_id IN (SELECT drug_concept_id FROM drugs)
     ),
     tt AS (
         SELECT start_date.drug_concept_id
              , start_date.start_date
              , start_date.min_start_date AS min_date
              , start_date.start_date_num
              , COUNT(*) OVER ( PARTITION BY start_date.drug_concept_id) AS population_size
              , ROW_NUMBER() OVER (PARTITION BY start_date.drug_concept_id ORDER BY start_date.drug_concept_id, start_date.start_date_num) order_nr
         FROM start_date
     )
SELECT tt.drug_concept_id
,      MIN(tt.start_date_num) AS min_value
,      MAX(tt.start_date_num) AS max_value
,      DATEADD(day, AVG(CAST(tt.start_date_num AS BIGINT)), tt.min_date) AS avg_value
,      ROUND(STDEV(tt.start_date_num), 0) AS STDEV_value
,      DATEADD(day, MIN(CASE WHEN tt.order_nr < .25 * tt.population_size THEN 99999999 ELSE tt.start_date_num END), tt.min_date) AS percentile_25
,      DATEADD(day, MIN(CASE WHEN tt.order_nr < .50 * tt.population_size THEN 99999999 ELSE tt.start_date_num END), tt.min_date) AS median_value
,      DATEADD(day, MIN(CASE WHEN tt.order_nr < .75 * tt.population_size THEN 99999999 ELSE tt.start_date_num END), tt.min_date) AS percentile_75
FROM tt
GROUP BY tt.drug_concept_id
,        tt.min_date
ORDER BY drug_concept_id;

-- DER26: Counts of genders, stratified by drug
-- This query is used to count all genders (gender concept_id), stratified by drug (drug_concept_id). The input to the query is a value (or a comma-separated list of values) of a gender_concept_id and a drug_concept_id. If the input is ommitted, all existing value combinations are summarized.
SELECT p.gender_concept_id, t.drug_concept_id, count(1) AS count 
FROM cdm.drug_era t 
JOIN cdm.person p
    ON p.person_id = t.person_id
WHERE t.drug_concept_id IN (1300978, 1304643, 1549080)
    AND p.gender_concept_id IN (8507, 8532)
GROUP BY t.drug_concept_id, p.gender_concept_id
ORDER BY t.drug_concept_id, p.gender_concept_id;
