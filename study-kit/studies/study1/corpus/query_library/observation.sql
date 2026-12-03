-- O01: Find a Observation from a keyword
-- This query enables the search of LOINC and UCUM descriptions that are used in the observation domain of the vocabulary by keyword.
-- It does not require prior knowledge of where in the logic of the vocabularies the entity is situated.
SELECT DISTINCT     
  C.concept_id             AS Entity_Concept_Id,
  C.concept_name           AS Entity_Name,
  C.concept_code           AS Entity_Code,
  'Concept'                AS Entity_Type,
  C.concept_class_id       AS Entity_concept_class_id,
  C.vocabulary_id          AS Entity_vocabulary_id
FROM @vocab.concept C
LEFT JOIN @vocab.concept_synonym S
ON C.concept_id = S.concept_id
WHERE  C.vocabulary_id IN ('LOINC', 'UCUM')
       AND C.concept_class_id IS NOT NULL
       AND C.standard_concept = 'S'
       -- regular expression containing the input pattern
       AND LOWER(C.concept_name) LIKE LOWER('%Ability to%')
       -- Retrieve only valid concepts
       AND getdate() >= C.valid_start_date AND my_date <= C.valid_end_date;
