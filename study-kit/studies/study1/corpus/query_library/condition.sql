-- C01: Find condition by concept ID
-- Find condition by condition ID is the lookup for obtaining condition or disease concept details associated with a concept identifier. This query is a tool for quick reference for the name, class, level and source vocabulary details associated with a concept identifier, either SNOMED-CT clinical finding or MedDRA.
-- This query is equivalent to  G01, but if the concept is not in the condition domain the query still returns the concept details with the Is_Disease_Concept_Flag field set to 'No'.
SELECT
  c.concept_id       AS condition_concept_id,
  c.concept_name     AS condition_concept_name,
  c.concept_code     AS condition_concept_code,
  c.concept_class_id AS condition_concept_class,
  c.vocabulary_id    AS condition_concept_vocab_id,
  CASE c.vocabulary_id
  WHEN 'SNOMED'
    THEN CASE lower(c.concept_class_id)
         WHEN 'clinical finding'
           THEN 'Yes'
         ELSE 'No' END
  WHEN 'MedDRA'
    THEN 'Yes'
  ELSE 'No'
  END                AS is_disease_concept_flag
FROM @vocab.concept AS c
WHERE
  c.concept_id = 192671 AND 
  c.invalid_reason IS NULL
;

-- C02: Find a condition by keyword
-- This query enables search of vocabulary entities by keyword. The query does a search of standard concepts names in the CONDITION domain (SNOMED-CT clinical findings and MedDRA concepts) and their synonyms to return all related concepts.
-- It does not require prior knowledge of where in the logic of the vocabularies the entity is situated.
SELECT
  t.entity_concept_id,
  t.entity_name,
  t.entity_code,
  t.entity_concept_class,
  t.entity_vocabulary_id
FROM (
       SELECT
         c.concept_id       AS entity_concept_id,
         c.concept_name     AS entity_name,
         c.concept_code     AS entity_code,
         c.concept_class_id AS entity_concept_class,
         c.vocabulary_id    AS entity_vocabulary_id
       FROM @vocab.concept AS c
         LEFT JOIN @vocab.concept_synonym AS s ON c.concept_id = s.concept_id
       WHERE
          c.invalid_reason IS NULL AND
         (c.vocabulary_id IN ('SNOMED', 'MedDRA') OR lower(c.concept_class_id) = 'clinical finding') AND
         c.concept_class_id IS NOT NULL AND
         (lower(c.concept_name) LIKE '%myocardial infarction%' OR
          lower(s.concept_synonym_name) LIKE '%myocardial infarction%')
     ) t
ORDER BY t.entity_vocabulary_id, t.entity_name
;

-- C03: Translate a SNOMED-CT concept into a MedDRA concept
-- This query accepts a SNOMED-CT concept ID as input and returns details of the equivalent MedDRA concepts.
-- The relationships in the vocabulary associate MedDRA 'Preferred Term' to SNOMED-CT 'clinical findings'. The respective hierarchy for MedDRA and SNOMED-CT can be used to traverse up and down the hierarchy of each of these individual vocabularies.
-- Also, not all SNOMED-CT clinical findings are mapped to a MedDRA concept in the vocabulary.
SELECT
  d.concept_id        AS snomed_concept_id,
  d.concept_name      AS snomed_concept_name,
  d.concept_code      AS snomed_concept_code,
  d.concept_class_id  AS snomed_concept_class,
  cr.relationship_id  AS relationship_id,
  r.relationship_name AS relationship_name,
  a.concept_id        AS meddra_concept_id,
  a.concept_name      AS meddra_concept_name,
  a.concept_code      AS meddra_concept_code,
  a.concept_class_id  AS meddra_concept_class
FROM @vocab.concept_relationship AS cr
  JOIN @vocab.concept AS d ON cr.concept_id_1 = d.concept_id
  JOIN @vocab.concept AS a ON cr.concept_id_2 = a.concept_id
  JOIN @vocab.relationship AS r ON cr.relationship_id = r.relationship_id
WHERE
  cr.relationship_id = 'SNOMED - MedDRA eq' AND
  cr.concept_id_1 = 312327 AND
  cr.invalid_reason IS NULL
;

-- C04: Translate a MedDRA concept into a SNOMED-CT concept
-- This query accepts a MedDRA concept ID as input and returns details of the equivalent SNOMED-CT concepts.
-- The existing relationships in the vocabulary associate MedDRA 'Preferred Term' to SNOMED-CT 'clinical findings'. The respective hierarchy for MedDRA and SNOMED-CT can be used to traverse up and down the hierarchy of each of these individual vocabularies.
SELECT
  d.concept_id         AS meddra_concept_id,
  d.concept_name       AS meddra_concept_name,
  d.concept_code       AS meddra_concept_code,
  d.concept_class_id   AS meddra_concept_class,
  cr.relationship_id   AS relationship_id,
  r.relationship_name  AS relationship_name,
  a.concept_id         AS snomed_concept_id,
  a.concept_name       AS snomed_concept_name,
  a.concept_code       AS snomed_concept_code,
  a.concept_class_id   AS snomed_concept_class
FROM @vocab.concept_relationship AS cr
  JOIN @vocab.concept AS d ON cr.concept_id_1 = d.concept_id
  JOIN @vocab.concept AS a ON cr.concept_id_2 = a.concept_id
  JOIN @vocab.relationship AS r ON cr.relationship_id = r.relationship_id
WHERE
  cr.relationship_id = 'MedDRA - SNOMED eq' AND
  cr.concept_id_1 = 35205180 AND
  cr.invalid_reason IS NULL
;

-- C05: Translate a source code to condition concepts
-- This query enables to search all Standard SNOMED-CT concepts that are mapped to a condition (disease) source code. It can be used to translate e.g. ICD-9-CM, ICD-10-CM or Read codes to SNOMED-CT.
-- Source codes are not unique across different source vocabularies, therefore the source vocabulary ID must also be provided.
-- The following source vocabularies have condition/disease codes that map to SNOMED-CT concepts:
-- ICD-9-CM
-- Read
-- OXMIS
-- ICD-10-CM
SELECT DISTINCT
  c1.concept_code     AS source_code,
  c1.concept_name     AS source_name,
  c1.vocabulary_id    AS source_vocabulary_id,
  c2.concept_id       AS target_concept_id,
  c2.concept_name     AS target_concept_name,
  c2.concept_code     AS target_concept_code,
  c2.concept_class_id AS target_concept_class,
  c2.vocabulary_id    AS target_concept_vocab_id
FROM @vocab.concept_relationship AS cr
  JOIN @vocab.concept AS c1 ON cr.concept_id_1 = c1.concept_id
  JOIN @vocab.concept AS c2 ON cr.concept_id_2 = c2.concept_id
WHERE
  cr.relationship_id = 'Maps to' AND
  c1.concept_code IN ('070.0') AND
  c1.vocabulary_id = 'ICD9CM' AND
  c1.invalid_reason IS NULL
;

-- C06: Translate a given condition to source codes
-- This query allows to search all source codes that are mapped to a SNOMED-CT clinical finding concept. It can be used to translate SNOMED-CT to ICD-9-CM, ICD-10-CM, Read or OXMIS codes.
SELECT DISTINCT
  c1.concept_code     AS source_code,
  c1.concept_name     AS source_name,
  c1.vocabulary_id    AS source_vocabulary_id,
  c1.domain_id        AS source_domain_id,
  c2.concept_id       AS target_concept_id,
  c2.concept_name     AS target_concept_name,
  c2.concept_code     AS target_concept_code,
  c2.concept_class_id AS target_concept_class,
  c2.vocabulary_id    AS target_concept_vocab_id
FROM @vocab.concept_relationship AS cr
  JOIN @vocab.concept AS c1 ON cr.concept_id_1 = c1.concept_id
  JOIN @vocab.concept AS c2 ON cr.concept_id_2 = c2.concept_id
WHERE
  cr.relationship_id = 'Mapped from' AND
  c1.concept_id = 312327 AND
  c2.invalid_reason IS NULL
;

-- C07: Find a pathogen by keyword
-- This query enables a search of all pathogens using a keyword as input. The resulting concepts could be used in query  C09 to identify diseases caused by a certain pathogen.
SELECT
  c.concept_id       AS pathogen_concept_id,
  c.concept_name     AS pathogen_concept_name,
  c.concept_code     AS pathogen_concept_code,
  c.concept_class_id AS pathogen_concept_class,
  c.standard_concept AS pathogen_standard_concept,
  c.vocabulary_id    AS pathogen_concept_vocab_id
FROM @vocab.concept AS c
WHERE
  lower(c.concept_class_id) = 'organism' AND
  lower(c.concept_name) LIKE '%trypanosoma%' AND
  c.invalid_reason IS NULL
;

-- C08: Find a disease causing agent by keyword
-- This query enables a search of various agents that can cause disease by keyword as input. Apart from pathogens (see query  C07), these agents can be SNOMED-CT concepts of the following classes:
-- Pharmaceutical / biologic product
-- Physical object
-- Special concept
-- Event
-- Physical force
-- Substance
-- The resulting concepts could be used in query  C09 to identify diseases caused by the agent.
SELECT
  c.concept_id       AS agent_concept_id,
  c.concept_name     AS agent_concept_name,
  c.concept_code     AS agent_concept_code,
  c.concept_class_id AS agent_concept_class,
  c.standard_concept AS agent_standard_concept,
  c.vocabulary_id    AS agent_concept_vocab_id
FROM @vocab.concept AS c
WHERE
  lower(c.concept_class_id) IN ('pharmaceutical / biologic product', 'physical object',
                                'special concept', 'event', 'physical force', 'substance') AND
  lower(c.concept_name) LIKE '%radiation%' AND
  c.invalid_reason IS NULL
;

-- C09: Find all SNOMED-CT condition concepts that can be caused by a given pathogen or causative agent
-- This query accepts a SNOMED-CT pathogen ID as input and returns all conditions caused by the pathogen or disease causing agent identified using queries  C07](http://vocabqueries.omop.org/condition-queries/c7) or  [C08.
SELECT
  a.concept_id       AS condition_id,
  a.concept_name     AS condition_name,
  a.concept_code     AS condition_code,
  a.concept_class_id AS condition_class,
  a.vocabulary_id    AS condition_vocab_id,
  d.concept_id       AS causative_agent_id,
  d.concept_name     AS causative_agent_name,
  d.concept_code     AS causative_agent_code,
  d.concept_class_id AS causative_agent_class,
  d.vocabulary_id    AS causative_agent_vocab_id
FROM @vocab.concept_relationship AS cr
  JOIN @vocab.concept AS a ON cr.concept_id_1 = a.concept_id
  JOIN @vocab.concept AS d ON cr.concept_id_2 = d.concept_id
WHERE
  cr.relationship_id = 'Has causative agent' AND
  d.concept_id = 4248851 AND
  cr.invalid_reason IS NULL
;

-- C10: Find an anatomical site by keyword
-- This query enables a search of all anatomical sites using a keyword entered as input. The resulting concepts could be used in query  C11 to identify diseases occurring at a certain anatomical site.
SELECT
  c.concept_id       AS anatomical_site_id,
  c.concept_name     AS anatomical_site_name,
  c.concept_code     AS anatomical_site_code,
  c.concept_class_id AS anatomical_site_class,
  c.standard_concept AS anatomical_standard_concept,
  c.vocabulary_id    AS anatomical_site_vocab_id
FROM @vocab.concept AS c
WHERE
  lower(c.concept_class_id) = 'body structure' AND
  lower(c.concept_name) LIKE '%epiglottis%' AND
  c.invalid_reason IS NULL
;

-- C11: Find all SNOMED-CT condition concepts that are occurring at an anatomical site
-- This query accepts a SNOMED-CT body structure ID as input and returns all conditions occurring in the anatomical site, which can be identified using query  C10.
SELECT
  a.concept_id       AS condition_id,
  a.concept_name     AS condition_name,
  a.concept_code     AS condition_code,
  a.concept_class_id AS condition_class,
  a.vocabulary_id    AS condition_vocab_id,
  d.concept_id       AS anatomical_site_id,
  d.concept_name     AS anatomical_site_name,
  d.concept_code     AS anatomical_site_code,
  d.concept_class_id AS anatomical_site_class,
  d.vocabulary_id    AS anatomical_site_vocab_id
FROM @vocab.concept_relationship AS cr
  JOIN @vocab.concept AS a ON cr.concept_id_1 = a.concept_id
  JOIN @vocab.concept AS d ON cr.concept_id_2 = d.concept_id
WHERE
  cr.relationship_id = 'Has finding site' AND
  d.concept_id = 4103720 AND
  cr.invalid_reason IS NULL
;
