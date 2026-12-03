-- CS01: Care site place of service counts
-- This query is used to count the care sites associated with the place of service type.
SELECT
    cs.place_of_service_concept_id,
    COUNT(*) AS places_of_service_count
FROM cdm.care_site AS cs
GROUP BY cs.place_of_service_concept_id
ORDER BY cs.place_of_service_concept_id
;

-- CS02: Patient count per care site place of service.
-- This query is used to count patients per care site place of service.
SELECT
    cs.place_of_service_concept_id,
    COUNT(*) AS num_patients
FROM cdm.care_site AS cs
    JOIN cdm.person AS p ON p.care_site_id = cs.care_site_id
GROUP BY cs.place_of_service_concept_id
ORDER BY cs.place_of_service_concept_id
;
