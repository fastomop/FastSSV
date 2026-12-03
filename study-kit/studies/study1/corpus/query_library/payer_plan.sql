-- PP01: Continuous years with patient counts
-- List number of patients who have continuous payer plan of at least one year
SELECT
  FLOOR(DATEDIFF(day,payer_plan_period_start_date,payer_plan_period_end_date)/365) AS year_int,
  COUNT(1)                                                                         AS num_patients
FROM cdm.payer_plan_period
GROUP BY floor( DATEDIFF(day,payer_plan_period_start_date, payer_plan_period_end_date) /365)
ORDER BY 1;

-- PP02: Patient distribution by plan type
-- ## Query
SELECT
  t.plan_source_value,
  t.pat_cnt AS num_patients,
  100.00*t.pat_cnt/ (sum(t.pat_cnt) over()) perc_of_total_count
FROM 
  (SELECT 
    p.plan_source_value, 
    count(1) AS pat_cnt
   FROM cdm.payer_plan_period p
   GROUP BY p.plan_source_value
  ) AS t
ORDER BY t.plan_source_value;
