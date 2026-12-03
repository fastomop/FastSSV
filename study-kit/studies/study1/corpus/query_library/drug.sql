-- D01: Find drug concept by concept ID
-- This is the lookup for obtaining drug concept details associated with a concept identifier. This query is intended as a tool for quick reference for the name, class, level and source vocabulary details associated with a concept identifier.
-- This query is equivalent to  G01, but if the concept is not in the drug domain the query still returns the concept details with the Is_Drug_Concept_Flag field set to 'No'.
SELECT 
    c.concept_id AS drug_concept_id,
    c.concept_name AS drug_concept_name,
    c.concept_code AS drug_concept_code,
    c.concept_class_id AS drug_concept_class,
    c.standard_concept AS drug_standard_concept,
    c.vocabulary_id AS drug_concept_vocab_id,
    (CASE c.domain_id WHEN 'Drug' THEN 'Yes' ELSE 'No' END) AS is_drug_concept_flag
FROM @vocab.concept AS c
WHERE getdate() >= c.valid_start_date AND getdate() <= c.valid_end_date 
  AND c.concept_id = 1545999;

-- D02: Find drug or class by keyword
-- This query enables search of vocabulary entities in the drug domain by keyword. The query does a search of standard concepts names in the DRUG domain including the following:
-- RxNorm standard drug concepts
-- ETC, ATC therapeutic classes
-- NDF-RT mechanism of action, physiological effect, chemical structure concepts
-- Synonyms of drug concepts
-- Mapped drug codes from NDC, GPI, Multum, Multilex
SELECT c.concept_id Entity_Concept_Id, c.concept_name Entity_Name, c.concept_code Entity_Code, 'Concept' Entity_Type, c.concept_class_id Entity_concept_class_id, c.vocabulary_id Entity_vocabulary_id
FROM @vocab.concept c
WHERE c.concept_class_id IS NOT NULL
AND c.vocabulary_id in ('NDFRT','RxNorm','Indication','ETC','ATC','VA Class','GCN_SEQNO')
AND LOWER(REPLACE(REPLACE(c.concept_name, ' ', ''), '-', '')) LIKE 'lipitor'
AND getdate() >= c.valid_start_date
AND getdate() <= c.valid_end_date

UNION ALL

SELECT c.concept_id Entity_Concept_Id, c.concept_name Entity_Name, c.concept_code Entity_Code, 'Mapped Code' Entity_Type,
c.concept_class_id Entity_concept_class_id, c.vocabulary_id Entity_vocabulary_id
FROM @vocab.concept_relationship cr JOIN @vocab.concept c ON c.concept_id = cr.concept_id_1
AND cr.relationship_id = 'Maps to'
AND c.vocabulary_id IN ('NDC', 'GPI', 'Multum', 'Multilex', 'VA Product', 'MeSH', 'SPL')
AND LOWER(REPLACE(REPLACE(c.concept_name, ' ', ''), '-', '')) LIKE 'lipitor'
AND getdate() >= c.valid_start_date
AND getdate() <= c.valid_end_date

UNION ALL

SELECT c.concept_id Entity_Concept_Id, s.concept_synonym_name Entity_Name, c.concept_code Entity_Code, 'Concept Synonym' Entity_Type, c.concept_class_id Entity_concept_class_id, c.vocabulary_id Entity_vocabulary_id
FROM @vocab.concept c, cdm.concept_synonym s
WHERE S.concept_id = c.concept_id
AND c.vocabulary_id in ('NDFRT','RxNorm','Indication','ETC','ATC','VA Class','GCN_SEQNO')
AND c.concept_class_id IS NOT NULL
AND LOWER(REPLACE(REPLACE(s.concept_synonym_name, ' ', ''), '-', '')) LIKE 'lipitor'
AND getdate() >= c.valid_start_date
AND getdate() <= c.valid_end_date;

-- D03: Find ingredients of a drug
-- This query is designed to accept a drug concept (both clinical or branded) as input and return the list of ingredients that constitute them. Drug concept IDs can be obtained using query G03 or D02.
SELECT
        D.Concept_Id drug_concept_id,
        D.Concept_Name drug_name,
        D.Concept_Code drug_concept_code,
        D.Concept_Class_id drug_concept_class,
        A.Concept_Id ingredient_concept_id,
        A.Concept_Name ingredient_name,
        A.Concept_Code ingredient_concept_code,
        A.Concept_Class_id ingredient_concept_class
FROM
        @vocab.concept_ancestor CA,
        @vocab.concept A,
        @vocab.concept D
WHERE
        CA.descendant_concept_id = D.concept_id
        AND CA.ancestor_concept_id = A.concept_id
        AND LOWER(A.concept_class_id) = 'ingredient'
        AND getdate() >= A.VALID_START_DATE
        AND getdate() <= A.VALID_END_DATE
        AND getdate() >= D.VALID_START_DATE
        AND getdate() <= D.VALID_END_DATE
        AND CA.descendant_concept_id IN (939355, 19102189, 19033566);

-- D04: Find drugs by ingredient
-- This query is designed to extract all drugs that contain a specified ingredient. The query accepts an ingredient concept ID as the input and returns all drugs that have the ingredient. It should be noted that the query returns both generics that have a single ingredient (i.e. the specified ingredient) and those that are combinations which include the specified ingredient.
-- The query requires the ingredient concept ID as the input. A list of these ingredient concepts can be extracted by querying the concept table for concept class of 'Ingredient', e.g. using query  D02.
SELECT
        A.concept_id Ingredient_concept_id,
        A.concept_Name Ingredient_name,
        A.concept_Code Ingredient_concept_code,
        A.concept_Class_id Ingredient_concept_class,
        D.concept_id Drug_concept_id,
        D.concept_Name Drug_name,
        D.concept_Code Drug_concept_code,
        D.concept_Class_id Drug_concept_class
FROM
        @vocab.concept_ancestor CA,
        @vocab.concept A,
        @vocab.concept D
WHERE
        CA.ancestor_concept_id = A.concept_id
        AND CA.descendant_concept_id = D.concept_id
        AND getdate() >= A.valid_start_date
        AND getdate() <= A.valid_end_date
        AND getdate() >= D.valid_start_date
        AND getdate() <= D.valid_end_date
        AND CA.ancestor_concept_id = 966991;

-- D05: Find generic drugs by ingredient
-- This query is designed to extract all generic drugs that have a specified ingredient. The query accepts an ingredient concept ID as the input and returns all generic (not branded) drugs that have the ingredient. It should be noted that the query returns both generics that have a single ingredient (i.e. the specified ingredient) and those that are combinations which include the specified ingredient.
-- The query requires the ingredient concept ID as the input. A list of these ingredient concepts can be extracted by querying the CONCEPT table for concept class of 'Ingredient'
SELECT        A.concept_id Ingredient_concept_id,
                A.concept_Name Ingredient_name,
                A.concept_Code Ingredient_concept_code,
                A.concept_Class_id Ingredient_concept_class,
                D.concept_id Generic_concept_id,
                D.concept_Name Generic_name,
                D.concept_Code Generic_concept_code,
                D.concept_class_id Generic_concept_class
FROM        @vocab.concept_ancestor CA,
                @vocab.concept A,
                @vocab.concept D
WHERE
        CA.ancestor_concept_id = 966991
AND        CA.ancestor_concept_id = A.concept_id
AND CA.descendant_concept_id = D.concept_id
AND        D.concept_class_id = 'Clinical Drug'
AND        (getdate() >= A.valid_start_date)
AND        (getdate() <= A.valid_end_date)
AND 	     (getdate() >= D.valid_start_date)
AND        (getdate() <= D.valid_end_date);

-- D06: Find branded drugs by ingredient
-- This query is designed to extract all branded drugs that have a specified ingredient. The query accepts an ingredient concept ID as the input and returns all branded drugs that have the ingredient. It should be noted that the query returns both generics that have a single ingredient (i.e. the specified ingredient) and those that are combinations which include the specified ingredient. The query requires the ingredient concept ID as the input. A list of these ingredient concepts can be extracted by querying the CONCEPT table for concept class of 'Ingredient'.
SELECT        A.concept_id Ingredient_concept_id,
                A.concept_name Ingredient_concept_name,
                A.concept_code Ingredient_concept_code,
                A.concept_class_id Ingredient_concept_class,
                D.concept_id branded_drug_id,
                D.concept_name branded_drug_name,
                D.concept_code branded_drug_concept_code,
                D.concept_class_id branded_drug_concept_class
FROM        @vocab.concept_ancestor CA,
                @vocab.concept A,
                @vocab.concept D
WHERE
        CA.ancestor_concept_id = 966991
AND        CA.ancestor_concept_id = A.concept_id
AND        CA.descendant_concept_id = D.concept_id
AND        D.concept_class_id = 'Branded Drug'
AND        (getdate() >= A.valid_start_date)
AND        (getdate() <= A.valid_end_date)
AND        (getdate() >= D.valid_start_date)
AND        (getdate() <= D.valid_end_date);

-- D07: Find single ingredient drugs by ingredient
-- This query accepts accepts an ingredient concept ID and returns all drugs which contain only one ingredient specified in the query. 
-- This query is useful when studying drug outcomes for ingredients where the outcome or drug-drug interaction effect of other ingredients needs to be avoided.
SELECT
      c.concept_id       AS drug_concept_id,
      c.concept_name     AS drug_concept_name,
      c.concept_class_id AS drug_concept_class_id
FROM @vocab.concept c
INNER JOIN (
  SELECT drug.cid FROM (
    SELECT a.descendant_concept_id cid, count(*) cnt FROM @vocab.concept_ancestor a
    INNER JOIN (
      SELECT c.concept_id FROM @vocab.concept c, @vocab.concept_ancestor a
      WHERE a.ancestor_concept_id = 1000560
      AND a.descendant_concept_id = c.concept_id AND c.domain_id = 'Drug'
    ) cd ON cd.concept_id = a.descendant_concept_id
    INNER JOIN @vocab.concept c ON c.concept_id=a.ancestor_concept_id
        WHERE c.concept_class_id = 'Ingredient'
    GROUP BY a.descendant_concept_id
  ) drug WHERE drug.cnt = 1  -- contains only 1 ingredient
) onesie ON onesie.cid = c.concept_id
WHERE (getdate() >= valid_start_date) AND (getdate() <= valid_end_date)
;

-- D08: Find drug classes for a drug or ingredient
-- This query is designed to return the therapeutic classes that associated with a drug. The query accepts a standard drug concept ID (e.g. as identified from query  G03) as the input. The drug concept can be a clinical or branded drug or pack (concept_level=1), or an ingredient (concept_level=2). The query returns one or more therapeutic classes associated with the drug based on the following classifications.).
-- Enhanced Therapeutic Classification (ETC)
-- Anatomical Therapeutic Chemical classification (ATC)
-- NDF-RT Mechanism of Action (MoA)
-- NDF-RT Physiologic effect
-- NDF-RT Chemical structure
-- VA Class
-- By default, the query returns therapeutic classes based on all the classification systems listed above. Additional clauses can be added to restrict the query to a single classification system.
SELECT
 c1.concept_id                 Class_Concept_Id,
 c1.concept_name               Class_Name,
 c1.concept_code               Class_Code,
 c1.concept_class_id              Classification,
 c1.vocabulary_id              Class_vocabulary_id,
 v1.vocabulary_name            Class_vocabulary_name,
 ca.min_levels_of_separation  Levels_of_Separation
FROM @vocab.concept_ancestor   ca,
 @vocab.concept                c1,
 @vocab.vocabulary             v1
WHERE
ca.ancestor_concept_id = c1.concept_id
AND    c1.vocabulary_id IN ('NDFRT', 'ETC', 'ATC', 'VA Class')
AND    c1.concept_class_id IN ('ATC','VA Class','Mechanism of Action','Chemical Structure','ETC','Physiologic Effect')
AND    c1.vocabulary_id = v1.vocabulary_id
AND    ca.descendant_concept_id = 1545999
AND    (getdate() >= c1.valid_start_date) AND (getdate() <= c1.valid_end_date);

-- D09: Find drugs by drug class
-- This query is designed to extract all drugs that belong to a therapeutic class. The query accepts a therapeutic class concept ID as the input and returns all drugs that are included under that class .
-- Therapeutic classes could be obtained using query  D02 and are derived from one of the following:
-- Enhanced Therapeutic Classification (FDB ETC)
-- Anatomical Therapeutic Chemical classification (WHO ATC)
-- – NDF-RT Mechanism of Action (MoA), Concept Class = 'Mechanism of Action'
-- – NDF-RT Physiologic effect (PE), Concept Class = 'Physiologic Effect'
-- – NDF-RT Chemical Structure, Concept Class = 'Chemical Structure'
-- VA Class
SELECT  c.concept_id       AS drug_concept_id,
        c.concept_name     AS drug_concept_name,
        c.concept_class_id AS drug_concept_class,
        c.concept_code     AS drug_concept_code
FROM @vocab.concept AS c
  JOIN @vocab.concept_ancestor AS ca
    ON c.concept_id = ca.descendant_concept_id
WHERE ca.ancestor_concept_id = 21506108
      AND c.domain_id = 'Drug'
      AND c.standard_concept = 'S'
      AND getdate() >= c.valid_start_date
      AND getdate() <= c.valid_end_date
;

-- D10: Find ingredient by drug class
-- This query is designed to extract all ingredients that belong to a therapeutic class. The query accepts a therapeutic class concept ID as the input and returns all drugs that are included under that class.
-- Therapeutic classes could be obtained using query  D02 and are derived from one of the following:
-- Enhanced Therapeutic Classification (FDB ETC)
-- Anatomical Therapeutic Chemical classification (WHO ATC)
-- – NDF-RT Mechanism of Action (MoA), Concept Class = 'Mechanism of Action'
-- – NDF-RT Physiologic effect (PE), Concept Class = 'Physiologic Effect'
-- – NDF-RT Chemical Structure, Concept Class = 'Chemical Structure'
-- VA Class
SELECT  c.concept_id    ingredient_concept_id,
        c.concept_name  ingredient_concept_name,
        c.concept_class_id ingredient_concept_class,
        c.concept_code  ingredient_concept_code
 FROM   @vocab.concept          c,
        @vocab.concept_ancestor ca
 WHERE  ca.ancestor_concept_id = 21506108
   AND  c.concept_id           = ca.descendant_concept_id
   AND  c.vocabulary_id        = 'RxNorm'
   AND  c.concept_class_id     = 'Ingredient'
   AND  (getdate() >= c.valid_start_date)
   AND  (getdate() <= c.valid_end_date);

-- D11: Find source codes by drug class
-- This query is designed to extract codes from a non-standard drug vocabulary that belong to a therapeutic class. The query accepts a therapeutic class concept ID and the vocabualry ID of the desired source vocabulary as input and returns all codes that are included under that class and that belong to a source vocabulary. This query could be used to derive e.g. all NDC codes that belong to a certain drug class.
SELECT  d.concept_code,
        d.vocabulary_id,
        v.vocabulary_name
 FROM @vocab.concept_ancestor ca
        JOIN @vocab.concept d on d.concept_id = ca.descendant_concept_id
        JOIN @vocab.concept a on a.concept_id = ca.ancestor_concept_id
        JOIN @vocab.vocabulary v on d.vocabulary_id = v.vocabulary_id
 WHERE  ca.ancestor_concept_id = 21506108
   AND  a.vocabulary_id = 'NDC'
   AND  d.domain_id = 'Drug'
   AND  (getdate() >= d.valid_start_date)
   AND  (getdate() <= d.valid_end_date);

-- D14: Find drugs for an indication
-- This query provides all clinical or branded drugs that are indicated for a certain indication. Indications have to be given as FDB indicationsor NDF-RT indications. Indications can be identified using the generic query  G03](http://vocabqueries.omop.org/general-queries/g3), or, if at least one drug is known for this indication, query  [D04.
SELECT drug.concept_id   AS drug_concept_id,
       drug.concept_name AS drug_concept_name,
       drug.concept_code AS drug_concept_code
FROM @vocab.concept AS drug
  JOIN @vocab.concept_ancestor AS a
      ON a.descendant_concept_id = drug.concept_id
WHERE a.ancestor_concept_id = 1710446
  AND drug.standard_concept = 'S'
  AND drug.domain_id = 'Drug'
  AND getdate() >= drug.valid_start_date 
  AND getdate() <= drug.valid_end_date
;

-- D15: Find drugs for an indication provided as condition concepts
-- This query provides all clinical/branded drugs that are indicated for a certain indication. Indications have to be provided as SNOMED-CT concept.
SELECT DISTINCT
  drug.concept_id as drug_concept_id,
  drug.concept_name as drug_concept_name,
  drug.concept_code as drug_concept_code
FROM
  @vocab.concept drug,
  @vocab.concept_ancestor snomed,
  @vocab.concept_ancestor ind,
  @vocab.concept_relationship r
WHERE
  snomed.ancestor_concept_id = 253954 AND
  snomed.descendant_concept_id = r.concept_id_1 AND
  concept_id_2 = ind.ancestor_concept_id AND
  r.relationship_id in (247, 248) AND
  r.relationship_id in ('Ind/CI - SNOMED', 'SNOMED - ind/CI') AND
  ind.descendant_concept_id = drug.concept_id AND
  drug.concept_level = 1 AND
  drug.vocabulary_id = 'RxNorm' AND
  (getdate() >= drug.valid_start_date) AND (getdate() <= drug.valid_end_date);

-- D16: Find drugs for an indication by indication type
-- This query provides all drugs that are indicated for a certain condition. In addition, it provides the type of indication: FDA-approved, off-label (both based on FDB indication classes) and may treat and may prevent (both based on NDF-RT). Indications have to be provided as FDB indicationsor NDF-RT.
SELECT DISTINCT
 drug.concept_id      as drug_concept_id,
 drug.concept_name    as drug_concept_name,
 drug.concept_code    as drug_concept_code,
 rn.relationship_name as indication_type,
 indication_relation.relationship_id
FROM
  @vocab.concept_relationship indication_relation
INNER JOIN @vocab.concept_ancestor a
 ON a.ancestor_concept_id=indication_relation.concept_id_2
INNER JOIN @vocab.concept drug
 ON drug.concept_id=a.descendant_concept_id
INNER JOIN @vocab.relationship rn
 ON rn.relationship_id=indication_relation.relationship_id
WHERE indication_relation.concept_id_1 = 4345991
  AND drug.domain_id = 'Drug'
  AND drug.standard_concept = 'S'
  AND indication_relation.relationship_id in (
          'May treat',
        'Is off-label ind of',
        'Is FDA-appr ind of',
        'Inferred class of',
        'May be prevented by',
        'May prevent',
        'Has FDA-appr ind',
        'Has off-label ind',
        'May be treated by',
        'Has inferred class')
  AND (getdate() >= drug.valid_start_date) AND (getdate() <= drug.valid_end_date);

-- D17: Find ingredients for an indication
-- This query provides ingredients that are designated for a certain indication. Indications have to be given as FDB indicationsor NDF-RT indications. Indications can be identified using the generic query  G03](http://vocabqueries.omop.org/general-queries/g3), or, if at least one drug is known for this indication, query  [D04.
SELECT
  ingredient.concept_id   AS ingredient_concept_id,
  ingredient.concept_name AS ingredient_concept_name,
  ingredient.concept_code AS ingredient_concept_code
FROM @vocab.concept AS ingredient
  JOIN @vocab.concept_ancestor AS a
    on a.descendant_concept_id = ingredient.concept_id
WHERE
  a.ancestor_concept_id = 4345991 AND
  ingredient.domain_id = 'Drug' AND
  ingredient.standard_concept = 'S' AND
  (getdate() >= ingredient.valid_start_date) AND (getdate() <= ingredient.valid_end_date)
;

-- D18: Find ingredients for an indication provided as condition concept
-- This query provides all ingredients that are indicated for a certain indication. Indications have to be provided as SNOMED-CT concept ID.
SELECT DISTINCT
  ingredient.concept_id as ingredient_concept_id,
  ingredient.concept_name as ingredient_concept_name,
  ingredient.concept_code as ingredient_concept_code
FROM
  @vocab.concept ingredient,
  @vocab.concept_ancestor snomed,
  @vocab.concept_ancestor ind,
  @vocab.concept_relationship r
WHERE
  snomed.ancestor_concept_id = 253954 AND
  snomed.descendant_concept_id = r.concept_id_1 AND
  concept_id_2 = ind.ancestor_concept_id AND
  r.relationship_id in (247, 248) AND
  r.relationship_id in (
       'Ind/CI - SNOMED',
     'SNOMED - ind/CI') AND
  ind.descendant_concept_id = ingredient.concept_id AND
  ingredient.concept_level = 2 AND
  ingredient.vocabulary_id = 'RxNorm' AND
  (getdate() >= ingredient.valid_start_date) AND (getdate() <= ingredient.valid_end_date);

-- D19: Find ingredients for an indication by indication type
-- This query provides all ingredients that are indicated for a certain condition. In addition, it provides the type of indication: FDA-approved, off-label (both based on FDB indication classes) and may treat and may prevent (both based on NDF-RT). Indications have to be provided as FDB indicationsor NDF-RT.
SELECT DISTINCT
  ingredient.concept_id as ingredient_concept_id,
  ingredient.concept_name as ingredient_concept_name,
  ingredient.concept_code as ingredient_concept_code,
  rn.relationship_name as indication_type,
  indication_relation.relationship_id
FROM
  @vocab.concept_relationship indication_relation
INNER JOIN
  @vocab.concept_ancestor a ON a.ancestor_concept_id=indication_relation.concept_id_2
INNER JOIN
  @vocab.concept ingredient ON ingredient.concept_id=a.descendant_concept_id
INNER JOIN
  @vocab.relationship rn ON rn.relationship_id = indication_relation.relationship_id
WHERE
  indication_relation.concept_id_1 = 4345991 AND
  ingredient.domain_id = 'Drug' AND
  ingredient.standard_concept = 'S' AND
  indication_relation.relationship_id IN (
         'May treat',
         'May prevent',
         'May be treated by',
         'May be prevented by',
         'Has FDA-appr ind',
         'Has off-label ind',
         'Is FDA-appr ind of',
         'Is off-label ind of',
         'Inferred class of',
         'Has inferred class') AND
  (getdate() >= ingredient.valid_start_date) AND (getdate() <= ingredient.valid_end_date)
;

-- D20: Find dose form of a drug
-- This query accepts concept IDs for a drug product (clinical or branded drug or pack) and identifies the dose form.
-- The query relies on RxNorm concept relationship 'RxNorm has dose form' for this.
SELECT  A.concept_id drug_concept_id, 
        A.concept_name drug_name,
        A.concept_code drug_concept_code,
        D.concept_id dose_form_concept_id,
        D.concept_name dose_form_concept_name,
        D.concept_code dose_form_concept_code
FROM
        @vocab.concept_relationship CR,
         @vocab.concept A,
         @vocab.concept D
WHERE
        (getdate() >= CR.valid_start_date) AND (getdate() <= CR.valid_end_date)
        AND CR.concept_id_1 = A.concept_id
        AND CR.concept_id_2 = D.concept_id
        AND CR.concept_id_1 = 19060647
        AND CR.relationship_id = 'RxNorm has dose form'
        AND CR.relationship_ID = 4
        AND A.concept_class_id ='Clinical Drug'
        AND A.vocabulary_id = 'RxNorm'
        ;

-- D22: Find drugs by class and dose form
-- This query is designed to return a list of drug concept IDs that belong to a drug class and are of a certain dose form. The query ties together:
-- Concept ancestor data to link drug concepts to therapeutic class
-- RxNorm concept relationship 'RxNorm has dose form'
-- The results are combined to present a list of drugs from a specific therapeutic class with a specific dose form.
SELECT C.concept_id drug_concept_id,
C.concept_name drug_concept_name,
C.concept_code drug_concept_code
FROM @vocab.concept C,
        @vocab.concept_ancestor CA,
        @vocab.concept_relationship CRF,
        @vocab.concept F
WHERE CA.ancestor_concept_id = 4318008
        AND C.concept_id = CA.descendant_concept_id
        AND C.domain_id = 'Drug'
        AND C.standard_concept = 'S'
        AND CRF.concept_id_1 = C.concept_id
        AND CRF.relationship_ID = 'RxNorm has dose form'
        AND CRF.concept_id_2 = F.concept_id
        AND CHARINDEX(LOWER(REPLACE(REPLACE(F.concept_name, ' ', ''), '-', '')), LOWER(REPLACE(REPLACE('Nasal spray' , ' ', ''), '-', ''))) > 0
        AND (getdate() >= CRF.valid_start_date) AND (getdate() <= CRF.valid_end_date);

-- D24: Find the branded drugs in a list of drugs
-- This query is designed to identify branded drug concepts from a list of standard drug concept IDs. The query identifies branded drugs from the Concept table based on a concept class setting of 'Branded Drug'
SELECT C.concept_id       AS drug_concept_id,
       C.concept_name     AS drug_name,
       C.concept_code     AS drug_concept_code,
       C.concept_class_id AS drug_concept_class,
       C.standard_concept AS drug_standard_concept,
       C.vocabulary_id    AS drug_vocabulary_id
FROM @vocab.concept AS C
WHERE C.domain_id = 'Drug'
      AND C.concept_id IN (1516830, 19046168)
      AND C.concept_class_id = 'Branded Drug'
      AND (getdate() >= C.valid_start_date) AND (getdate() <= C.valid_end_date);

-- D25: Find the generic drugs in a list of drugs
-- This query is designed to identify generic drug concepts among from a list of standard drug concept IDs. The query identifies branded drugs from the CONCEPT table based on a concept class setting of 'Clinical Drug'
SELECT C.concept_id       AS drug_concept_id,
       C.concept_name     AS drug_name,
       C.concept_code     AS drug_concept_code,
       C.concept_class_id AS drug_concept_class,
       C.standard_concept AS drug_standard_concept,
       C.vocabulary_id    AS drug_vocabulary_id
FROM @vocab.concept AS C
WHERE C.domain_id = 'Drug'
      AND C.concept_id IN (1396833, 19060643)
      AND C.concept_class_id = 'Clinical Drug'
      AND (getdate() >= C.valid_start_date) AND (getdate() <= C.valid_end_date);

-- D26: Find the brand name of a drug
-- This query is designed to accept a drug concept (both clinical and branded) as input and return a the brand name (or branded ingredient) associated with it. The query is useful to check for a brand names associated with a clinical drug. Drug concepts can be obtained using queries  G03](http://vocabqueries.omop.org/general-queries/g3) or  [D02.
SELECT A.Concept_Id               drug_concept_id,
        A.Concept_Name            drug_name,
        A.Concept_Code            drug_concept_code,
        A.concept_class_id           drug_concept_class_id,
        D.Concept_Id              brand_concept_id,
        D.Concept_Name            brand_name,
        D.Concept_Code            brand_concept_code,
        D.concept_class_id           brand_concept_class_id
FROM   @vocab.concept_relationship  CR003,
       @vocab.concept               A,
       @vocab.concept_relationship  CR007,
       @vocab.concept_relationship  CR006,
       @vocab.concept                 D
WHERE  CR003.relationship_ID  = 'Has tradename'
AND    CR003.concept_id_1     = A.concept_id
AND    lower(A.concept_class_id) = 'clinical drug'
AND    CR007.concept_id_2     = CR003.concept_id_2
AND    CR007.relationship_ID  = 'Constitutes'
AND    CR007.concept_id_1     = CR006.concept_id_1
AND    CR006.relationship_ID  = 'RxNorm has ing'
AND    CR006.concept_id_2     = D.concept_id
AND    lower(D.concept_class_id) = 'branded name'
AND    A.concept_Id           = 939355
AND    (getdate() >= CR006.VALID_START_DATE) AND (getdate() <= CR006.VALID_END_DATE)
UNION ALL
SELECT A.Concept_Id               drug_concept_id,
       A.Concept_Name             drug_name,
       A.Concept_Code             drug_concept_code,
       A.concept_class_id            drug_concept_class_id,
       D.Concept_Id               brand_concept_id,
       D.Concept_Name             brand_name,
       D.Concept_Code             brand_concept_code,
       D.concept_class_id            brand_concept_class_id
FROM   @vocab.concept               A,
       @vocab.concept_relationship  CR007,
       @vocab.concept_relationship  CR006,
       @vocab.concept               D
WHERE  lower(A.concept_class_id) = 'branded drug'
AND    CR007.concept_id_2     = A.concept_id
AND    CR007.relationship_ID  = 'Constitutes'
AND    CR007.concept_id_1     = CR006.concept_id_1
AND    CR006.relationship_ID  = 'RxNorm has ing'
AND    CR006.concept_id_2     = D.concept_id
AND    lower(D.concept_class_id) = 'branded name'
AND    A.concept_Id           = 939355
AND    (getdate() >= CR006.VALID_START_DATE) AND (getdate() <= CR006.VALID_END_DATE);

-- D27: Find drugs of a brand
-- This query is designed to extract all clinical and branded drugs associated with a branded ingredient (or simply a brand name). Since the brand names are not part of the standard drug hierarchy in the OMOP vocabulary, the association between brand name and generic/branded drugs is made using a set of relationships.
-- The query requires a brand name concept ID as the input. Brand name concept IDs can be obtained by querying the Concept table for a concept class of 'Brand Name'.
SELECT  A.Concept_Id               drug_concept_id,
        A.Concept_Name             drug_name,
        A.Concept_Code             drug_concept_code,
        A.Concept_Class_id            drug_concept_class,
        D.Concept_Id               brand_concept_id,
        D.Concept_Name             brand_name,
        D.Concept_Code             brand_concept_code,
        D.Concept_Class_id            brand_concept_class
FROM   @vocab.concept_relationship  CR003,
       @vocab.concept               A,
       @vocab.concept_relationship  CR007,
       @vocab.concept_relationship  CR006,
       @vocab.concept               D
WHERE  CR003.relationship_ID   = 'Constitutes'
AND    CR003.concept_id_1      = A.concept_id
AND     lower(A.concept_class_id) = 'clinical drug'
AND    CR007.concept_id_2      = CR003.concept_id_2
AND    CR007.relationship_id   = 'Has tradename'
AND    CR007.concept_id_1      = CR006.concept_id_1
AND    CR006.relationship_id   = 'RxNorm has ing'
AND    CR006.concept_id_2      = D.concept_id
AND    lower(D.concept_class_id)  = 'brand name'
AND    D.concept_id            = 19011505
AND    (getdate() >= CR006.valid_start_date) AND (getdate() <= CR006.valid_end_date)
AND    (getdate() >= CR007.valid_start_date) AND (getdate() <= CR007.valid_end_date)
UNION ALL
SELECT  A.Concept_Id               drug_concept_id,
        A.Concept_Name             drug_name,
        A.Concept_Code             drug_concept_code,
        A.Concept_Class_id            drug_concept_class,
        D.Concept_Id               brand_concept_id,
        D.Concept_Name             brand_name,
        D.Concept_Code             brand_concept_code,
        D.Concept_Class_id            brand_concept_class
FROM   @vocab.concept              A,
       @vocab.concept_relationship  CR007,
       @vocab.concept_relationship  CR006,
       @vocab.concept               D
WHERE  lower(A.concept_class_id) = 'branded drug'
AND    CR007.concept_id_2     = A.concept_id
AND    CR007.relationship_ID  = 'Has tradename'
AND    CR007.concept_id_1     = CR006.concept_id_1
AND    CR006.relationship_ID  = 'RxNorm has ing'
AND    CR006.concept_id_2     = D.concept_id
AND    lower(D.concept_class_id) = 'brand name'
AND    D.concept_id           = 19011505
AND    (getdate() >= CR006.valid_start_date) AND (getdate() <= CR006.valid_end_date)
AND    (getdate() >= CR007.valid_start_date) AND (getdate() <= CR007.valid_end_date);
