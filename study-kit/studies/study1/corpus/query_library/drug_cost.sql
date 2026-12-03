-- DRC01: What is the average/max/min cost per pill (total cost / quantity) per drug concept?
-- This query calculates the average, maximum and minimum cost per pill for a given list of drug concepts.
-- Cost per pill is defined here as total cost divided by the quantity taken.
SELECT  t.drug_concept_id,
        avg(t.cost_per_pill) avg_val_num, 
        max(t.cost_per_pill) max_val_num, 
        min(t.cost_per_pill) min_val_num
from (
    SELECT c.total_paid/d.quantity as cost_per_pill, d.drug_concept_id
    FROM cdm.cost c
    JOIN cdm.drug_exposure d
        ON d.drug_exposure_id = c.cost_event_id
    WHERE d.quantity > 0
        AND d.drug_concept_id IN (906805, 1517070, 19010522) 
) t
GROUP BY t.drug_concept_id
ORDER BY t.drug_concept_id;

-- DRC03: What is out-of-pocket cost for a given drug?
-- Determine the out-of-pocket cost out of a list of drugs.
SELECT d.drug_concept_id, avg(c.paid_by_patient - c.paid_patient_copay) AS avg_out_pocket_cost
FROM cdm.cost c
JOIN cdm.drug_exposure d
  ON d.drug_exposure_id = c.cost_event_id
WHERE d.drug_exposure_id = c.cost_event_id
  AND (c.paid_by_patient - c.paid_patient_copay) > 0
  AND d.drug_concept_id
    IN (906805, 1517070, 19010522)
GROUP BY d.drug_concept_id;

-- DRC07: Distribution of costs paid by payer.
-- This query is used to to provide summary statistics for costs paid by coinsurance (paid_coinsurance) across all drug cost records: the mean, the standard deviation, the minimum, the 25th percentile, the median, the 75th percentile, the maximum and the number of missing values. No input is required for this query.
WITH tt AS (
    SELECT c1.paid_patient_coinsurance                                         AS stat_value,
           ROW_NUMBER() OVER (ORDER BY c1.paid_patient_coinsurance)            AS order_nr,
           (SELECT COUNT(*) FROM cdm.cost WHERE paid_patient_coinsurance > 0) AS population_size
    FROM cdm.cost c1
    WHERE c1.paid_patient_coinsurance > 0
)
SELECT MIN(tt.stat_value)                                                            AS min_value,
       MAX(tt.stat_value)                                                            AS max_value,
       AVG(tt.stat_value)                                                            AS avg_value,
       (ROUND(STDEV(tt.stat_value), 0))                                              AS STDEV_value,
       MIN(CASE WHEN order_nr < .25 * population_size THEN 9999 ELSE stat_value END) AS percentile_25,
       MIN(CASE WHEN order_nr < .50 * population_size THEN 9999 ELSE stat_value END) AS median_value,
       MIN(CASE WHEN order_nr < .75 * population_size THEN 9999 ELSE stat_value END) AS percentile_75
FROM tt;
