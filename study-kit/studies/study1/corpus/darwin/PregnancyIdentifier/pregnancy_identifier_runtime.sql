-- PregnancyIdentifier runtime SQL (170 unique statements captured from a duckdb Eunomia CDM via capture_runtime_sql.R; duckdb dialect)

-- ---- statement 1 ----
SELECT table_name FROM information_schema.tables WHERE table_schema = 'main';

-- ---- statement 2 ----
SELECT * FROM preg_hip_concepts WHERE FALSE;

-- ---- statement 3 ----
CREATE  TABLE preg_hip_concepts AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_zjcipdbhph;

-- ---- statement 4 ----
SELECT *
FROM preg_hip_concepts q01
WHERE (0 = 1);

-- ---- statement 5 ----
SELECT * FROM preg_pps_concepts WHERE FALSE;

-- ---- statement 6 ----
CREATE  TABLE preg_pps_concepts AS SELECT #1,#2,#3,#4,#5,#6 FROM _duckdb_write_view_gvteyfqvwl;

-- ---- statement 7 ----
SELECT *
FROM preg_pps_concepts q02
WHERE (0 = 1);

-- ---- statement 8 ----
SELECT * FROM preg_matcho_term_durations WHERE FALSE;

-- ---- statement 9 ----
CREATE  TABLE preg_matcho_term_durations AS SELECT #1,#2,#3,#4 FROM _duckdb_write_view_kfbgnwnuzv;

-- ---- statement 10 ----
SELECT *
FROM preg_matcho_term_durations q03
WHERE (0 = 1);

-- ---- statement 11 ----
CREATE TABLE main.preg_hip_records AS SELECT DISTINCT
  person_id,
  visit_date,
  category,
  concept_id,
  value_as_number,
  gest_value
FROM (
  SELECT
    person_id,
    concept_id,
    visit_date,
    value_as_number,
    category,
    gest_value,
    concept_name,
    (CAST(datediff('day', date_of_birth, visit_date) AS INTEGER)) / 365.25 AS age,
    CASE
WHEN (gender_concept_id = 8532) THEN 'female'
WHEN (gender_concept_id = 8507) THEN 'male'
ELSE 'unknown'
END AS sex
  FROM (
    SELECT
      person_id,
      concept_id,
      visit_date,
      value_as_number,
      category,
      gest_value,
      concept_name,
      gender_concept_id,
      year_of_birth,
      month_of_birth,
      day_of_birth,
      TRY_CAST(date_of_birth AS DATE) AS date_of_birth
    FROM (
      SELECT
        q01.*,
        CONCAT_WS('', TRY_CAST(year_of_birth AS TEXT), '-', TRY_CAST(month_of_birth AS TEXT), '-', TRY_CAST(day_of_birth AS TEXT)) AS date_of_birth
      FROM (
        SELECT
          person_id,
          concept_id,
          visit_date,
          value_as_number,
          category,
          gest_value,
          concept_name,
          gender_concept_id,
          year_of_birth,
          COALESCE(month_of_birth, 1) AS month_of_birth,
          COALESCE(day_of_birth, 1) AS day_of_birth
        FROM (
          SELECT
            "...1".person_id AS person_id,
            "...1".concept_id AS concept_id,
            event_date AS visit_date,
            value_as_number,
            category,
            gest_value,
            concept.concept_name AS concept_name,
            gender_concept_id,
            year_of_birth,
            month_of_birth,
            day_of_birth
          FROM (
            SELECT
              person_id,
              condition_concept_id AS concept_id,
              condition_start_date AS event_date,
              TRY_CAST(NULL AS DOUBLE) AS value_as_number
            FROM condition_occurrence
            WHERE
              (condition_start_date >= '1900-01-01'::date) AND
              (condition_start_date <= '2026-08-20'::date)

            UNION ALL

            SELECT
              person_id,
              procedure_concept_id AS concept_id,
              procedure_date AS event_date,
              TRY_CAST(NULL AS DOUBLE) AS value_as_number
            FROM procedure_occurrence
            WHERE
              (procedure_date >= '1900-01-01'::date) AND
              (procedure_date <= '2026-08-20'::date)

            UNION ALL

            SELECT
              person_id,
              observation_concept_id AS concept_id,
              observation_date AS event_date,
              TRY_CAST(NULL AS DOUBLE) AS value_as_number
            FROM observation
            WHERE
              (observation_date >= '1900-01-01'::date) AND
              (observation_date <= '2026-08-20'::date)

            UNION ALL

            SELECT
              person_id,
              measurement_concept_id AS concept_id,
              measurement_date AS event_date,
              TRY_CAST(value_as_number AS DOUBLE) AS value_as_number
            FROM measurement
            WHERE
              (measurement_date >= '1900-01-01'::date) AND
              (measurement_date <= '2026-08-20'::date)
          ) "...1"
          INNER JOIN preg_hip_concepts
            ON ("...1".concept_id = preg_hip_concepts.concept_id)
          LEFT JOIN concept
            ON ("...1".concept_id = concept.concept_id)
          INNER JOIN person
            ON ("...1".person_id = person.person_id)
        ) q01
      ) q01
    ) q01
  ) q01
) q01
WHERE (sex = 'female') AND (age >= 15) AND (age < 56);

-- ---- statement 12 ----
SELECT * FROM preg_hip_records WHERE FALSE;

-- ---- statement 13 ----
SELECT *
FROM preg_hip_records q01
WHERE (0 = 1);

-- ---- statement 14 ----
SELECT COUNT(*) AS n
FROM preg_hip_records;

-- ---- statement 15 ----
SELECT LHS.*, concept_name
FROM (
  SELECT
    concept_id,
    COUNT(*) AS record_count,
    COUNT(DISTINCT row(person_id)) AS person_count
  FROM preg_hip_records
  GROUP BY concept_id
) LHS
LEFT JOIN preg_hip_concepts
  ON (LHS.concept_id = preg_hip_concepts.concept_id);

-- ---- statement 16 ----
CREATE TABLE main.preg_pps_records AS SELECT
  person_id,
  pps_concept_start_date,
  pps_concept_id,
  pps_concept_name,
  pps_min_month,
  pps_max_month,
  pps_gestational_timespan_months,
  pps_gt_month_midpoint
FROM (
  SELECT
    person_id,
    pps_concept_start_date,
    pps_concept_id,
    pps_concept_name,
    pps_min_month,
    pps_max_month,
    pps_gestational_timespan_months,
    pps_gt_month_midpoint,
    (CAST(datediff('day', date_of_birth, pps_concept_start_date) AS INTEGER)) / 365.25 AS age,
    CASE
WHEN (gender_concept_id = 8532) THEN 'female'
WHEN (gender_concept_id = 8507) THEN 'male'
ELSE 'unknown'
END AS sex
  FROM (
    SELECT
      person_id,
      pps_concept_start_date,
      pps_concept_id,
      pps_concept_name,
      pps_min_month,
      pps_max_month,
      pps_gestational_timespan_months,
      pps_gt_month_midpoint,
      gender_concept_id,
      year_of_birth,
      month_of_birth,
      day_of_birth,
      TRY_CAST(date_of_birth AS DATE) AS date_of_birth
    FROM (
      SELECT
        q01.*,
        CONCAT_WS('', TRY_CAST(year_of_birth AS TEXT), '-', TRY_CAST(month_of_birth AS TEXT), '-', TRY_CAST(day_of_birth AS TEXT)) AS date_of_birth
      FROM (
        SELECT
          person_id,
          pps_concept_start_date,
          pps_concept_id,
          pps_concept_name,
          pps_min_month,
          pps_max_month,
          pps_gestational_timespan_months,
          pps_gt_month_midpoint,
          gender_concept_id,
          year_of_birth,
          COALESCE(month_of_birth, 1) AS month_of_birth,
          COALESCE(day_of_birth, 1) AS day_of_birth
        FROM (
          SELECT
            LHS.*,
            gender_concept_id,
            year_of_birth,
            month_of_birth,
            day_of_birth
          FROM (
            SELECT DISTINCT q01.*
            FROM (
              SELECT
                LHS.*,
                pps_concept_name,
                pps_min_month,
                pps_max_month,
                pps_gestational_timespan_months,
                pps_gt_month_midpoint
              FROM (
                SELECT
                  person_id,
                  condition_start_date AS pps_concept_start_date,
                  condition_concept_id AS pps_concept_id
                FROM condition_occurrence
                WHERE
                  (condition_start_date >= '1900-01-01'::date) AND
                  (condition_start_date <= '2026-08-20'::date)

                UNION ALL

                SELECT
                  person_id,
                  procedure_date AS pps_concept_start_date,
                  procedure_concept_id AS pps_concept_id
                FROM procedure_occurrence
                WHERE
                  (procedure_date >= '1900-01-01'::date) AND
                  (procedure_date <= '2026-08-20'::date)

                UNION ALL

                SELECT
                  person_id,
                  observation_date AS pps_concept_start_date,
                  observation_concept_id AS pps_concept_id
                FROM observation
                WHERE
                  (observation_date >= '1900-01-01'::date) AND
                  (observation_date <= '2026-08-20'::date)

                UNION ALL

                SELECT
                  person_id,
                  measurement_date AS pps_concept_start_date,
                  measurement_concept_id AS pps_concept_id
                FROM measurement
                WHERE
                  (measurement_date >= '1900-01-01'::date) AND
                  (measurement_date <= '2026-08-20'::date)

                UNION ALL

                SELECT
                  person_id,
                  visit_start_date AS pps_concept_start_date,
                  visit_concept_id AS pps_concept_id
                FROM visit_occurrence
                WHERE
                  (visit_start_date >= '1900-01-01'::date) AND
                  (visit_start_date <= '2026-08-20'::date)
              ) LHS
              INNER JOIN preg_pps_concepts
                ON (LHS.pps_concept_id = preg_pps_concepts.pps_concept_id)
            ) q01
            WHERE (NOT((pps_concept_start_date IS NULL)))
          ) LHS
          INNER JOIN person
            ON (LHS.person_id = person.person_id)
        ) q01
      ) q01
    ) q01
  ) q01
) q01
WHERE (sex = 'female') AND (age >= 15) AND (age < 56);

-- ---- statement 17 ----
SELECT * FROM preg_pps_records WHERE FALSE;

-- ---- statement 18 ----
SELECT *
FROM preg_pps_records q01
WHERE (0 = 1);

-- ---- statement 19 ----
SELECT COUNT(*) AS n
FROM preg_pps_records;

-- ---- statement 20 ----
SELECT
  pps_concept_id,
  pps_concept_name,
  COUNT(*) AS record_count,
  COUNT(DISTINCT row(person_id)) AS person_count
FROM preg_pps_records
GROUP BY pps_concept_id, pps_concept_name;

-- ---- statement 21 ----
SELECT COUNT(DISTINCT row(person_id)) AS n
FROM preg_hip_records;

-- ---- statement 22 ----
SELECT COUNT(DISTINCT row(person_id)) AS n
FROM preg_pps_records;

-- ---- statement 23 ----
SELECT *
FROM preg_pps_records;

-- ---- statement 24 ----
SELECT preg_hip_records.*
FROM preg_hip_records
WHERE (category IN ('LB', 'SB', 'DELIV', 'ECT', 'AB', 'SA'));

-- ---- statement 25 ----
SELECT
  concept_id,
  COUNT(*) AS record_count,
  COUNT(DISTINCT row(person_id)) AS person_count
FROM (
  SELECT person_id, condition_concept_id AS concept_id
  FROM condition_occurrence
  WHERE
    (condition_concept_id IN (3002314, 3043737, 4058439, 4072438, 4089559, 44817092, 1175623, 3024973, 3036322, 3038318, 3038608, 4059478, 4128833, 40490322, 40760182, 40760183, 42537958, 4260747, 43054890, 46234792, 4266763, 40485048, 3048230, 3002209, 3012266, 3036844, 3001105, 3050433, 3011536, 3026070, 3024261)) AND
    (condition_start_date >= '1900-01-01'::date) AND
    (condition_start_date <= '2026-08-20'::date)

  UNION ALL

  SELECT person_id, procedure_concept_id AS concept_id
  FROM procedure_occurrence
  WHERE
    (procedure_concept_id IN (3002314, 3043737, 4058439, 4072438, 4089559, 44817092, 1175623, 3024973, 3036322, 3038318, 3038608, 4059478, 4128833, 40490322, 40760182, 40760183, 42537958, 4260747, 43054890, 46234792, 4266763, 40485048, 3048230, 3002209, 3012266, 3036844, 3001105, 3050433, 3011536, 3026070, 3024261)) AND
    (procedure_date >= '1900-01-01'::date) AND
    (procedure_date <= '2026-08-20'::date)

  UNION ALL

  SELECT person_id, observation_concept_id AS concept_id
  FROM observation
  WHERE
    (observation_concept_id IN (3002314, 3043737, 4058439, 4072438, 4089559, 44817092, 1175623, 3024973, 3036322, 3038318, 3038608, 4059478, 4128833, 40490322, 40760182, 40760183, 42537958, 4260747, 43054890, 46234792, 4266763, 40485048, 3048230, 3002209, 3012266, 3036844, 3001105, 3050433, 3011536, 3026070, 3024261)) AND
    (observation_date >= '1900-01-01'::date) AND
    (observation_date <= '2026-08-20'::date)

  UNION ALL

  SELECT person_id, measurement_concept_id AS concept_id
  FROM measurement
  WHERE
    (measurement_concept_id IN (3002314, 3043737, 4058439, 4072438, 4089559, 44817092, 1175623, 3024973, 3036322, 3038318, 3038608, 4059478, 4128833, 40490322, 40760182, 40760183, 42537958, 4260747, 43054890, 46234792, 4266763, 40485048, 3048230, 3002209, 3012266, 3036844, 3001105, 3050433, 3011536, 3026070, 3024261)) AND
    (measurement_date >= '1900-01-01'::date) AND
    (measurement_date <= '2026-08-20'::date)
) q01
GROUP BY concept_id;

-- ---- statement 26 ----
SELECT concept_id, concept_name
FROM concept
WHERE (concept_name like 'gestation period' OR concept_id IN (3009306, 3016670, 3024370, 4014768, 2212198, 4146045, 2110279, 4015296, 4014149, 4014150, 44808979, 4015141, 44808980, 4014433, 4014151, 44808981, 4015297, 4015298, 4014434, 4015299, 4015142, 4014152, 4015300, 4015301, 4015302, 4014435, 4143646, 40479665, 2211763, 46273020, 2722250, 2212323, 3025455, 4062558, 4239938, 4290009, 4313026, 4270513, 4322726, 4242241, 4174506, 4197245, 4266517, 4181468, 4248725, 4178165, 4283690, 4049621, 4277749, 4097608, 4181751, 4324063, 4051642, 4185780, 4274955, 4336226, 439922, 435640, 444023, 432430, 444461, 444417, 434484, 433864, 442558, 441678, 443874, 444267, 438543, 442355, 443871, 435655, 444098, 442769, 444067, 4132434, 4245908, 37016152, 2213172, 3012620, 2212802, 3035828, 3048541, 3174212, 4336958, 432695, 4094910, 4041878, 4244438, 3049229, 3036000, 3020321, 43055441, 3048882, 4180111, 3047352, 3043238, 3050401, 36303380, 40770418, 3052868, 3049207, 2211785, 2211751, 2211747, 2211753, 4084768, 3657563, 4252252, 4327745, 40486918, 2793349, 4061803, 4061534, 4141415, 4060265, 4149449, 4149457, 46271955, 46271814, 4149451, 4078286, 44790204, 3002314, 3043737, 4058439, 4072438, 4089559, 44817092, 1175623, 3024973, 3036322, 3038318, 3038608, 4059478, 4128833, 40490322, 40760182, 40760183, 42537958, 4260747, 43054890, 46234792, 4266763, 40485048, 3048230, 3002209, 3012266, 3036844, 3001105, 3050433, 3011536, 3026070, 3024261, 3048230, 3002209, 3012266));

-- ---- statement 27 ----
SELECT * FROM person_id_list WHERE FALSE;

-- ---- statement 28 ----
CREATE  TABLE person_id_list AS SELECT #1 FROM _duckdb_write_view_lfsrgvcxab;

-- ---- statement 29 ----
SELECT *
FROM person_id_list q01
WHERE (0 = 1);

-- ---- statement 30 ----
SELECT
  person_id,
  condition_start_date AS domain_concept_start_date,
  condition_concept_id AS domain_concept_id
FROM (
  SELECT condition_occurrence.*
  FROM condition_occurrence
  WHERE
    (FALSE) AND
    (condition_start_date >= '1900-01-01'::date) AND
    (condition_start_date <= '2026-08-20'::date)
) LHS
WHERE EXISTS (
  SELECT 1 FROM person_id_list
  WHERE (LHS.person_id = person_id_list.person_id)
);

-- ---- statement 31 ----
SELECT
  person_id,
  observation_date AS domain_concept_start_date,
  observation_concept_id AS domain_concept_id,
  value_as_string AS value_col
FROM (
  SELECT observation.*
  FROM observation
  WHERE
    (FALSE) AND
    (observation_date >= '1900-01-01'::date) AND
    (observation_date <= '2026-08-20'::date)
) LHS
WHERE EXISTS (
  SELECT 1 FROM person_id_list
  WHERE (LHS.person_id = person_id_list.person_id)
);

-- ---- statement 32 ----
SELECT
  person_id,
  measurement_date AS domain_concept_start_date,
  measurement_concept_id AS domain_concept_id,
  value_as_number AS value_col
FROM (
  SELECT measurement.*
  FROM measurement
  WHERE
    (FALSE) AND
    (measurement_date >= '1900-01-01'::date) AND
    (measurement_date <= '2026-08-20'::date)
) LHS
WHERE EXISTS (
  SELECT 1 FROM person_id_list
  WHERE (LHS.person_id = person_id_list.person_id)
);

-- ---- statement 33 ----
SELECT
  person_id,
  procedure_date AS domain_concept_start_date,
  procedure_concept_id AS domain_concept_id
FROM (
  SELECT procedure_occurrence.*
  FROM procedure_occurrence
  WHERE
    (FALSE) AND
    (procedure_date >= '1900-01-01'::date) AND
    (procedure_date <= '2026-08-20'::date)
) LHS
WHERE EXISTS (
  SELECT 1 FROM person_id_list
  WHERE (LHS.person_id = person_id_list.person_id)
);

-- ---- statement 34 ----
SELECT pps_concept_id, pps_min_month AS min_month, pps_max_month AS max_month
FROM preg_pps_concepts;

-- ---- statement 35 ----
SELECT * FROM esd_delivery_mode_cohort WHERE FALSE;

-- ---- statement 36 ----
CREATE  TABLE esd_delivery_mode_cohort AS SELECT #1,#2 FROM _duckdb_write_view_yxqfernxpi;

-- ---- statement 37 ----
SELECT *
FROM esd_delivery_mode_cohort q01
WHERE (0 = 1);

-- ---- statement 38 ----
SELECT DISTINCT concept_id
FROM concept
WHERE (concept_id IN (193277, 197344, 2004785, 2004790, 2101013, 2101016, 2101807, 2101809, 2101814, 2110316, 2514499, 4015701, 4058565, 4061457, 4061458, 4063163, 4065739, 4066111, 4066112, 4118802, 4192036, 35210363, 35210426, 37111274, 37312073, 38001485, 38001486, 40483101, 40483126, 40483521, 44821540, 44824407, 44824445, 44826183, 44826829, 44827347, 44829629, 44830240, 44830241, 44831404, 44831438, 44834897, 45542424, 45544028, 45605122, 45605124, 45609930, 45757118, 45757775, 45768455, 45890732, 45890913, 46273304, 197625, 433260, 437041, 440790, 441641, 442069, 443213, 443463, 1449093, 1449094, 1449095, 1449351, 2004702, 2004731, 2004744, 2004768, 2004783, 2101593, 2101598, 2101806, 2101813, 2110084, 2110307, 2110308, 2721236, 2784567, 2784568, 2784569, 2784571, 2784578, 3174212, 3174660, 4008884, 4009589, 4009879, 4010343, 4010344, 4010841, 4010842, 4010843, 4014295, 4014296, 4014454, 4014455, 4014456, 4015162, 4015163, 4015421, 4015422, 4028787, 4029786, 4034145, 4034159, 4038495, 4038496, 4049333, 4052512, 4054968, 4065737, 4066113, 4066292, 4069200, 4071507, 4071629, 4071632, 4080384, 4080385, 4082863, 4086393, 4091672, 4091673, 4092289, 4094046, 4096383, 4096414, 4096535, 4097427, 4101844, 4103876, 4107401, 4113846, 4114637, 4122720, 4122721, 4122722, 4122723, 4122724, 4122725, 4125596, 4125597, 4125598, 4125599, 4125600, 4125601, 4125602, 4125603, 4125604, 4125605, 4125788, 4126260, 4126262, 4128031, 4128032, 4128838, 4128839, 4128845, 4130323, 4142021, 4145125, 4147043, 4149405, 4163851, 4166753, 4170626, 4172135, 4175542, 4176291, 4178275, 4181845, 4181846, 4182150, 4184594, 4189205, 4191809, 4192641, 4193224, 4199146, 4200201, 4202559, 4203001, 4210037, 4216316, 4216797, 4217655, 4221699, 4222915, 4227728, 4233245, 4241228, 4242724, 4243026, 4246654, 4248954, 4261819, 4272248, 4278225, 4287409, 4300392, 4300979, 4301269, 4306288, 4307044, 4307237, 4309795, 4310910, 4311671, 4318803, 4321563, 4330570, 4336090, 36713074, 37017027, 37017049, 37110283, 37110284, 37311704, 38001487, 38001488, 38001491, 38001492, 40482735, 40551541, 42538805, 42538806, 42539377, 44513765, 44784097, 44833089, 45757165, 45757166, 45757167, 45757168, 45757169, 45757174, 45765500, 45765501, 45765502, 45772082, 45773428, 45773593, 45887987));

-- ---- statement 39 ----
SELECT * FROM og_001_1787233039 WHERE FALSE;

-- ---- statement 40 ----
CREATE  TABLE og_001_1787233039 AS SELECT #1,#2,#3 FROM _duckdb_write_view_gstnnwfgeh;

-- ---- statement 41 ----
SELECT *
FROM og_001_1787233039 q01
WHERE (0 = 1);

-- ---- statement 42 ----
SELECT
  descendant_concept_id AS concept_id,
  excluded,
  concept_set_expression_name
FROM concept_ancestor
INNER JOIN og_001_1787233039
  ON (concept_ancestor.ancestor_concept_id = og_001_1787233039.concept_id);

-- ---- statement 43 ----
DROP TABLE og_001_1787233039;

-- ---- statement 44 ----
SELECT DISTINCT concept_id
FROM concept
WHERE (concept_id IN (193277, 197344, 2004785, 2004790, 2101013, 2101016, 2101807, 2101809, 2101814, 2110316, 2514499, 4015701, 4058565, 4061457, 4061458, 4065739, 4066111, 4066112, 4118802, 4192036, 35210363, 35210426, 37111274, 37312073, 38001485, 38001486, 40483101, 40483126, 40483521, 44821540, 44824407, 44824445, 44826183, 44826829, 44827347, 44830240, 44830241, 44831404, 44831438, 44834897, 45542424, 45544028, 45605122, 45605124, 45609930, 45757118, 45757775, 45890732, 45890913, 46273304, 2004702, 2004731, 2004744, 2004768, 2004783, 2101593, 2101598, 2101806, 2101813, 2110084, 2110307, 2110308, 2784567, 2784568, 2784569, 2784571, 2784578, 4034145, 4071507, 4071629, 4071632, 4096535, 4114637, 4128031, 4130323, 4170626, 4189205, 4191809, 4210037, 4216797, 4248954, 4278225, 4309795, 4311671, 36713074, 38001487, 38001488, 38001491, 38001492, 40551541, 44784097, 44829629, 44833089, 45768455, 45887987));

-- ---- statement 45 ----
SELECT * FROM tmp_001_og_002_1787233039 WHERE FALSE;

-- ---- statement 46 ----
CREATE  TABLE tmp_001_og_002_1787233039 AS SELECT #1,#2 FROM _duckdb_write_view_epmhvntult;

-- ---- statement 47 ----
SELECT *
FROM tmp_001_og_002_1787233039 q01
WHERE (0 = 1);

-- ---- statement 48 ----
SELECT * FROM og_003_1787233039 WHERE FALSE;

-- ---- statement 49 ----
CREATE TEMPORARY TABLE 
og_003_1787233039 AS
SELECT tmp_001_og_002_1787233039.*, domain_id
FROM tmp_001_og_002_1787233039
LEFT JOIN (
  SELECT concept_id, LOWER(domain_id) AS domain_id
  FROM concept
) RHS
  ON (tmp_001_og_002_1787233039.concept_id = RHS.concept_id);

-- ---- statement 50 ----
SELECT domain_id, COUNT(*) AS n
FROM og_003_1787233039
GROUP BY domain_id;

-- ---- statement 51 ----
SELECT DISTINCT domain_id
FROM og_003_1787233039
WHERE (domain_id IN ('device', 'specimen', 'measurement', 'drug', 'condition', 'observation', 'procedure', 'episode', 'visit'));

-- ---- statement 52 ----
SELECT * FROM og_004_1787233039 WHERE FALSE;

-- ---- statement 53 ----
CREATE TEMPORARY TABLE 
og_004_1787233039 AS
SELECT og_003_1787233039.*
FROM og_003_1787233039
WHERE (domain_id IN ('device', 'specimen', 'measurement', 'drug', 'condition', 'observation', 'procedure', 'episode', 'visit'))
LIMIT 0;

-- ---- statement 54 ----
SELECT DISTINCT domain_id
FROM og_004_1787233039;

-- ---- statement 55 ----
DROP TABLE tmp_001_og_002_1787233039;

-- ---- statement 56 ----
CREATE TABLE main.tmp_001_og_002_1787233039 AS SELECT
  concept_id,
  TRY_CAST('2000-01-01' AS DATE) AS event_start_date,
  TRY_CAST('2000-01-01' AS DATE) AS event_end_date,
  0 AS concept_set_id,
  0 AS person_id
FROM concept
LIMIT 0;

-- ---- statement 57 ----
SELECT concept_set_id
FROM tmp_001_og_002_1787233039
LIMIT 1;

-- ---- statement 58 ----
SELECT * FROM tmp_002_og_006_1787233039 WHERE FALSE;

-- ---- statement 59 ----
CREATE  TABLE tmp_002_og_006_1787233039 AS SELECT #1,#2 FROM _duckdb_write_view_iblucibsbr;

-- ---- statement 60 ----
SELECT *
FROM tmp_002_og_006_1787233039 q01
WHERE (0 = 1);

-- ---- statement 61 ----
CREATE TABLE main.tmp_002_og_007_1787233039 AS SELECT
  LHS.*,
  observation_period_start_date AS id_rve,
  observation_period_end_date AS id_rdt
FROM (
  SELECT DISTINCT esd_delivery_mode_cohort.*
  FROM esd_delivery_mode_cohort
) LHS
INNER JOIN observation_period
  ON (LHS.person_id = observation_period.person_id);

-- ---- statement 62 ----
SELECT * FROM tmp_002_og_007_1787233039 WHERE FALSE;

-- ---- statement 63 ----
SELECT *
FROM tmp_002_og_007_1787233039 q01
WHERE (0 = 1);

-- ---- statement 64 ----
CREATE TABLE main.tmp_002_og_008_1787233039 AS SELECT
  person_id,
  inferred_episode_end,
  TRY_CAST(DATEDIFF('day', inferred_episode_end, id_rve) AS INTEGER) AS id_rve,
  TRY_CAST(DATEDIFF('day', inferred_episode_end, id_rdt) AS INTEGER) AS id_rdt
FROM tmp_002_og_007_1787233039
WHERE (inferred_episode_end >= id_rve AND inferred_episode_end <= id_rdt);

-- ---- statement 65 ----
SELECT * FROM tmp_002_og_008_1787233039 WHERE FALSE;

-- ---- statement 66 ----
SELECT *
FROM tmp_002_og_008_1787233039 q01
WHERE (0 = 1);

-- ---- statement 67 ----
CREATE TABLE main.tmp_002_og_009_1787233039 AS SELECT
  person_id,
  index_date,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT person_id, inferred_episode_end AS index_date
        FROM esd_delivery_mode_cohort
      ) LHS
      INNER JOIN observation_period
        ON (LHS.person_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      person_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      id_name
    FROM (
      SELECT
        person_id,
        event_start_date AS start_date,
        event_end_date AS end_date,
        id_name
      FROM tmp_001_og_002_1787233039
      INNER JOIN tmp_002_og_006_1787233039
        ON (tmp_001_og_002_1787233039.concept_set_id = tmp_002_og_006_1787233039.concept_set_id)
    ) q01
  ) RHS
    ON (LHS.person_id = RHS.person_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 68 ----
SELECT * FROM tmp_002_og_009_1787233039 WHERE FALSE;

-- ---- statement 69 ----
SELECT *
FROM tmp_002_og_009_1787233039 q01
WHERE (0 = 1);

-- ---- statement 70 ----
CREATE TABLE main.tmp_002_og_010_1787233039 AS SELECT person_id, index_date, id_name, "start"
FROM tmp_002_og_009_1787233039
WHERE ("end" >= -30.0 AND "start" <= 30.0);

-- ---- statement 71 ----
SELECT * FROM tmp_002_og_010_1787233039 WHERE FALSE;

-- ---- statement 72 ----
SELECT *
FROM tmp_002_og_010_1787233039 q01
WHERE (0 = 1);

-- ---- statement 73 ----
CREATE TABLE main.tmp_002_og_011_1787233039 AS SELECT q01.*, 'm30_to_30' AS window_name
FROM (
  SELECT q01.*, 1.0 AS flag
  FROM (
    SELECT DISTINCT person_id, index_date, id_name
    FROM tmp_002_og_010_1787233039
  ) q01
) q01;

-- ---- statement 74 ----
SELECT * FROM tmp_002_og_011_1787233039 WHERE FALSE;

-- ---- statement 75 ----
SELECT *
FROM tmp_002_og_011_1787233039 q01
WHERE (0 = 1);

-- ---- statement 76 ----
SELECT DISTINCT id_name, window_name
FROM tmp_002_og_011_1787233039;

-- ---- statement 77 ----
CREATE TABLE main.tmp_002_og_012_1787233039 AS SELECT person_id, index_date AS inferred_episode_end
FROM tmp_002_og_011_1787233039
GROUP BY person_id, index_date;

-- ---- statement 78 ----
SELECT * FROM tmp_002_og_012_1787233039 WHERE FALSE;

-- ---- statement 79 ----
SELECT *
FROM tmp_002_og_012_1787233039 q01
WHERE (0 = 1);

-- ---- statement 80 ----
CREATE TABLE main.tmp_002_og_013_1787233039 AS SELECT esd_delivery_mode_cohort.*
FROM esd_delivery_mode_cohort
LEFT JOIN tmp_002_og_012_1787233039
  ON (
    esd_delivery_mode_cohort.person_id = tmp_002_og_012_1787233039.person_id AND
    esd_delivery_mode_cohort.inferred_episode_end = tmp_002_og_012_1787233039.inferred_episode_end
  );

-- ---- statement 81 ----
SELECT * FROM tmp_002_og_013_1787233039 WHERE FALSE;

-- ---- statement 82 ----
SELECT *
FROM tmp_002_og_013_1787233039 q01
WHERE (0 = 1);

-- ---- statement 83 ----
CREATE TABLE main.tmp_002_og_014_1787233039 AS SELECT *
FROM tmp_002_og_013_1787233039;

-- ---- statement 84 ----
SELECT * FROM tmp_002_og_014_1787233039 WHERE FALSE;

-- ---- statement 85 ----
SELECT *
FROM tmp_002_og_014_1787233039 q01
WHERE (0 = 1);

-- ---- statement 86 ----
CREATE TABLE main.tmp_002_og_015_1787233039 AS SELECT
  tmp_002_og_014_1787233039.*,
  0.0 AS cesarean_m30_to_30,
  0.0 AS vaginal_m30_to_30
FROM tmp_002_og_014_1787233039;

-- ---- statement 87 ----
SELECT * FROM tmp_002_og_015_1787233039 WHERE FALSE;

-- ---- statement 88 ----
SELECT *
FROM tmp_002_og_015_1787233039 q01
WHERE (0 = 1);

-- ---- statement 89 ----
SELECT * FROM og_005_1787233039 WHERE FALSE;

-- ---- statement 90 ----
CREATE TEMPORARY TABLE 
og_005_1787233039 AS
SELECT
  person_id,
  inferred_episode_end,
  CASE WHEN (id_rve <= 30.0 AND id_rdt >= -30.0) THEN cesarean_m30_to_30 WHEN NOT (id_rve <= 30.0 AND id_rdt >= -30.0) THEN NULL END AS cesarean_m30_to_30,
  CASE WHEN (id_rve <= 30.0 AND id_rdt >= -30.0) THEN vaginal_m30_to_30 WHEN NOT (id_rve <= 30.0 AND id_rdt >= -30.0) THEN NULL END AS vaginal_m30_to_30
FROM (
  SELECT tmp_002_og_015_1787233039.*, id_rve, id_rdt
  FROM tmp_002_og_015_1787233039
  LEFT JOIN tmp_002_og_008_1787233039
    ON (
      tmp_002_og_015_1787233039.person_id = tmp_002_og_008_1787233039.person_id AND
      tmp_002_og_015_1787233039.inferred_episode_end = tmp_002_og_008_1787233039.inferred_episode_end
    )
) q01;

-- ---- statement 91 ----
DROP TABLE tmp_002_og_006_1787233039;

-- ---- statement 92 ----
DROP TABLE tmp_002_og_007_1787233039;

-- ---- statement 93 ----
DROP TABLE tmp_002_og_008_1787233039;

-- ---- statement 94 ----
DROP TABLE tmp_002_og_009_1787233039;

-- ---- statement 95 ----
DROP TABLE tmp_002_og_010_1787233039;

-- ---- statement 96 ----
DROP TABLE tmp_002_og_011_1787233039;

-- ---- statement 97 ----
DROP TABLE tmp_002_og_012_1787233039;

-- ---- statement 98 ----
DROP TABLE tmp_002_og_013_1787233039;

-- ---- statement 99 ----
DROP TABLE tmp_002_og_014_1787233039;

-- ---- statement 100 ----
DROP TABLE tmp_002_og_015_1787233039;

-- ---- statement 101 ----
SELECT * FROM tmp_003_og_016_1787233039 WHERE FALSE;

-- ---- statement 102 ----
CREATE  TABLE tmp_003_og_016_1787233039 AS SELECT #1,#2 FROM _duckdb_write_view_tqmrooxlba;

-- ---- statement 103 ----
SELECT *
FROM tmp_003_og_016_1787233039 q01
WHERE (0 = 1);

-- ---- statement 104 ----
SELECT * FROM og_017_1787233039 WHERE FALSE;

-- ---- statement 105 ----
CREATE TEMPORARY TABLE 
og_017_1787233039 AS
SELECT tmp_003_og_016_1787233039.*, domain_id
FROM tmp_003_og_016_1787233039
LEFT JOIN (
  SELECT concept_id, LOWER(domain_id) AS domain_id
  FROM concept
) RHS
  ON (tmp_003_og_016_1787233039.concept_id = RHS.concept_id);

-- ---- statement 106 ----
SELECT domain_id, COUNT(*) AS n
FROM og_017_1787233039
GROUP BY domain_id;

-- ---- statement 107 ----
SELECT DISTINCT domain_id
FROM og_017_1787233039
WHERE (domain_id IN ('device', 'specimen', 'measurement', 'drug', 'condition', 'observation', 'procedure', 'episode', 'visit'));

-- ---- statement 108 ----
SELECT * FROM og_018_1787233039 WHERE FALSE;

-- ---- statement 109 ----
CREATE TEMPORARY TABLE 
og_018_1787233039 AS
SELECT og_017_1787233039.*
FROM og_017_1787233039
WHERE (domain_id IN ('device', 'specimen', 'measurement', 'drug', 'condition', 'observation', 'procedure', 'episode', 'visit'))
LIMIT 0;

-- ---- statement 110 ----
SELECT DISTINCT domain_id
FROM og_018_1787233039;

-- ---- statement 111 ----
DROP TABLE tmp_003_og_016_1787233039;

-- ---- statement 112 ----
CREATE TABLE main.tmp_003_og_016_1787233039 AS SELECT
  concept_id,
  TRY_CAST('2000-01-01' AS DATE) AS event_start_date,
  TRY_CAST('2000-01-01' AS DATE) AS event_end_date,
  0 AS concept_set_id,
  0 AS person_id
FROM concept
LIMIT 0;

-- ---- statement 113 ----
SELECT concept_set_id
FROM tmp_003_og_016_1787233039
LIMIT 1;

-- ---- statement 114 ----
SELECT * FROM tmp_004_og_020_1787233040 WHERE FALSE;

-- ---- statement 115 ----
CREATE  TABLE tmp_004_og_020_1787233040 AS SELECT #1,#2 FROM _duckdb_write_view_vyombmyllj;

-- ---- statement 116 ----
SELECT *
FROM tmp_004_og_020_1787233040 q01
WHERE (0 = 1);

-- ---- statement 117 ----
CREATE TABLE main.tmp_004_og_021_1787233040 AS SELECT
  LHS.*,
  observation_period_start_date AS id_jlu,
  observation_period_end_date AS id_yzl
FROM (
  SELECT DISTINCT person_id, inferred_episode_end
  FROM og_005_1787233039
) LHS
INNER JOIN observation_period
  ON (LHS.person_id = observation_period.person_id);

-- ---- statement 118 ----
SELECT * FROM tmp_004_og_021_1787233040 WHERE FALSE;

-- ---- statement 119 ----
SELECT *
FROM tmp_004_og_021_1787233040 q01
WHERE (0 = 1);

-- ---- statement 120 ----
CREATE TABLE main.tmp_004_og_022_1787233040 AS SELECT
  person_id,
  inferred_episode_end,
  TRY_CAST(DATEDIFF('day', inferred_episode_end, id_jlu) AS INTEGER) AS id_jlu,
  TRY_CAST(DATEDIFF('day', inferred_episode_end, id_yzl) AS INTEGER) AS id_yzl
FROM tmp_004_og_021_1787233040
WHERE (inferred_episode_end >= id_jlu AND inferred_episode_end <= id_yzl);

-- ---- statement 121 ----
SELECT * FROM tmp_004_og_022_1787233040 WHERE FALSE;

-- ---- statement 122 ----
SELECT *
FROM tmp_004_og_022_1787233040 q01
WHERE (0 = 1);

-- ---- statement 123 ----
CREATE TABLE main.tmp_004_og_023_1787233040 AS SELECT
  person_id,
  index_date,
  id_name,
  DATEDIFF('day', index_date, start_date) AS "start",
  DATEDIFF('day', index_date, end_date) AS "end"
FROM (
  SELECT LHS.*, start_date, end_date, id_name
  FROM (
    SELECT q01.*
    FROM (
      SELECT
        LHS.*,
        observation_period_start_date AS start_obs,
        observation_period_end_date AS end_obs
      FROM (
        SELECT DISTINCT person_id, inferred_episode_end AS index_date
        FROM og_005_1787233039
      ) LHS
      INNER JOIN observation_period
        ON (LHS.person_id = observation_period.person_id)
    ) q01
    WHERE (start_obs <= index_date AND index_date <= end_obs)
  ) LHS
  INNER JOIN (
    SELECT
      person_id,
      start_date,
      COALESCE(end_date, start_date) AS end_date,
      id_name
    FROM (
      SELECT
        person_id,
        event_start_date AS start_date,
        event_end_date AS end_date,
        id_name
      FROM tmp_003_og_016_1787233039
      INNER JOIN tmp_004_og_020_1787233040
        ON (tmp_003_og_016_1787233039.concept_set_id = tmp_004_og_020_1787233040.concept_set_id)
    ) q01
  ) RHS
    ON (LHS.person_id = RHS.person_id)
) q01
WHERE (start_obs <= end_date AND start_date <= end_obs);

-- ---- statement 124 ----
SELECT * FROM tmp_004_og_023_1787233040 WHERE FALSE;

-- ---- statement 125 ----
SELECT *
FROM tmp_004_og_023_1787233040 q01
WHERE (0 = 1);

-- ---- statement 126 ----
CREATE TABLE main.tmp_004_og_024_1787233040 AS SELECT person_id, index_date, id_name, "start"
FROM tmp_004_og_023_1787233040
WHERE ("end" >= -30.0 AND "start" <= 30.0);

-- ---- statement 127 ----
SELECT * FROM tmp_004_og_024_1787233040 WHERE FALSE;

-- ---- statement 128 ----
SELECT *
FROM tmp_004_og_024_1787233040 q01
WHERE (0 = 1);

-- ---- statement 129 ----
CREATE TABLE main.tmp_004_og_025_1787233040 AS SELECT q01.*, 'm30_to_30' AS window_name
FROM (
  SELECT person_id, index_date, id_name, TRY_CAST(COUNT(*) AS DOUBLE) AS count
  FROM tmp_004_og_024_1787233040
  GROUP BY person_id, index_date, id_name
) q01;

-- ---- statement 130 ----
SELECT * FROM tmp_004_og_025_1787233040 WHERE FALSE;

-- ---- statement 131 ----
SELECT *
FROM tmp_004_og_025_1787233040 q01
WHERE (0 = 1);

-- ---- statement 132 ----
SELECT DISTINCT id_name, window_name
FROM tmp_004_og_025_1787233040;

-- ---- statement 133 ----
CREATE TABLE main.tmp_004_og_026_1787233040 AS SELECT person_id, index_date AS inferred_episode_end
FROM tmp_004_og_025_1787233040
GROUP BY person_id, index_date;

-- ---- statement 134 ----
SELECT * FROM tmp_004_og_026_1787233040 WHERE FALSE;

-- ---- statement 135 ----
SELECT *
FROM tmp_004_og_026_1787233040 q01
WHERE (0 = 1);

-- ---- statement 136 ----
CREATE TABLE main.tmp_004_og_027_1787233040 AS SELECT og_005_1787233039.*
FROM og_005_1787233039
LEFT JOIN tmp_004_og_026_1787233040
  ON (
    og_005_1787233039.person_id = tmp_004_og_026_1787233040.person_id AND
    og_005_1787233039.inferred_episode_end = tmp_004_og_026_1787233040.inferred_episode_end
  );

-- ---- statement 137 ----
SELECT * FROM tmp_004_og_027_1787233040 WHERE FALSE;

-- ---- statement 138 ----
SELECT *
FROM tmp_004_og_027_1787233040 q01
WHERE (0 = 1);

-- ---- statement 139 ----
CREATE TABLE main.tmp_004_og_028_1787233040 AS SELECT *
FROM tmp_004_og_027_1787233040;

-- ---- statement 140 ----
SELECT * FROM tmp_004_og_028_1787233040 WHERE FALSE;

-- ---- statement 141 ----
SELECT *
FROM tmp_004_og_028_1787233040 q01
WHERE (0 = 1);

-- ---- statement 142 ----
CREATE TABLE main.tmp_004_og_029_1787233040 AS SELECT
  tmp_004_og_028_1787233040.*,
  0.0 AS cesarean_m30_to_30_count,
  0.0 AS vaginal_m30_to_30_count
FROM tmp_004_og_028_1787233040;

-- ---- statement 143 ----
SELECT * FROM tmp_004_og_029_1787233040 WHERE FALSE;

-- ---- statement 144 ----
SELECT *
FROM tmp_004_og_029_1787233040 q01
WHERE (0 = 1);

-- ---- statement 145 ----
SELECT * FROM og_019_1787233040 WHERE FALSE;

-- ---- statement 146 ----
CREATE TEMPORARY TABLE 
og_019_1787233040 AS
SELECT
  person_id,
  inferred_episode_end,
  cesarean_m30_to_30,
  vaginal_m30_to_30,
  CASE WHEN (id_jlu <= 30.0 AND id_yzl >= -30.0) THEN cesarean_m30_to_30_count WHEN NOT (id_jlu <= 30.0 AND id_yzl >= -30.0) THEN NULL END AS cesarean_m30_to_30_count,
  CASE WHEN (id_jlu <= 30.0 AND id_yzl >= -30.0) THEN vaginal_m30_to_30_count WHEN NOT (id_jlu <= 30.0 AND id_yzl >= -30.0) THEN NULL END AS vaginal_m30_to_30_count
FROM (
  SELECT tmp_004_og_029_1787233040.*, id_jlu, id_yzl
  FROM tmp_004_og_029_1787233040
  LEFT JOIN tmp_004_og_022_1787233040
    ON (
      tmp_004_og_029_1787233040.person_id = tmp_004_og_022_1787233040.person_id AND
      tmp_004_og_029_1787233040.inferred_episode_end = tmp_004_og_022_1787233040.inferred_episode_end
    )
) q01;

-- ---- statement 147 ----
DROP TABLE tmp_004_og_020_1787233040;

-- ---- statement 148 ----
DROP TABLE tmp_004_og_021_1787233040;

-- ---- statement 149 ----
DROP TABLE tmp_004_og_022_1787233040;

-- ---- statement 150 ----
DROP TABLE tmp_004_og_023_1787233040;

-- ---- statement 151 ----
DROP TABLE tmp_004_og_024_1787233040;

-- ---- statement 152 ----
DROP TABLE tmp_004_og_025_1787233040;

-- ---- statement 153 ----
DROP TABLE tmp_004_og_026_1787233040;

-- ---- statement 154 ----
DROP TABLE tmp_004_og_027_1787233040;

-- ---- statement 155 ----
DROP TABLE tmp_004_og_028_1787233040;

-- ---- statement 156 ----
DROP TABLE tmp_004_og_029_1787233040;

-- ---- statement 157 ----
SELECT *
FROM og_019_1787233040;

-- ---- statement 158 ----
SELECT person_id, observation_period_start_date, observation_period_end_date
FROM observation_period;

-- ---- statement 159 ----
DROP TABLE esd_delivery_mode_cohort;

-- ---- statement 160 ----
DROP TABLE person_id_list;

-- ---- statement 161 ----
SELECT * FROM identified_pregnancies WHERE FALSE;

-- ---- statement 162 ----
CREATE  TABLE identified_pregnancies AS SELECT #1,#2,#3,#4,#5,#6,#7,#8,#9,#10,#11,#12,#13,#14,#15,#16,#17,#18,#19,#20,#21,#22,#23,#24,#25,#26,#27,#28,#29,#30,#31 FROM _duckdb_write_view_vkwbsyvuhr;

-- ---- statement 163 ----
SELECT *
FROM identified_pregnancies q01
WHERE (0 = 1);

-- ---- statement 164 ----
SELECT person_id, merge_episode_number, COUNT(*) AS n
FROM (
  SELECT
    observation_period_id,
    identified_pregnancies.person_id AS person_id,
    observation_period_start_date,
    observation_period_end_date,
    period_type_concept_id,
    merge_episode_number,
    final_episode_start_date,
    final_episode_end_date,
    final_outcome_category,
    merge_episode_start,
    merge_episode_end,
    hip_end_date,
    pps_end_date,
    hip_outcome_category,
    pps_outcome_category,
    esd_precision_days,
    esd_precision_category,
    esd_gestational_age_days_calculated,
    esd_gw_flag,
    esd_gr3m_flag,
    esd_outcome_match,
    esd_term_duration_flag,
    esd_outcome_concordance_score,
    esd_preterm_status_from_calculation,
    merge_pregnancy_start,
    cesarean_m30_to_30,
    vaginal_m30_to_30,
    cesarean_m30_to_30_count,
    vaginal_m30_to_30_count,
    is_start_outside_observation_period,
    is_end_outside_observation_period,
    is_start_gte_end,
    is_zero_length,
    is_too_long,
    is_overlapping
  FROM observation_period
  RIGHT JOIN identified_pregnancies
    ON (observation_period.person_id = identified_pregnancies.person_id)
) q01
GROUP BY person_id, merge_episode_number
HAVING (COUNT(*) > 1.0);

-- ---- statement 165 ----
SELECT q01.*
FROM (
  SELECT final_episode_start_date
  FROM person
  RIGHT JOIN identified_pregnancies
    ON (person.person_id = identified_pregnancies.person_id)
) q01
LIMIT 1;

-- ---- statement 166 ----
SELECT * FROM og_030_1787233040 WHERE FALSE;

-- ---- statement 167 ----
CREATE TEMPORARY TABLE 
og_030_1787233040 AS
SELECT
  person_id,
  gender_concept_id,
  birth_datetime,
  merge_episode_number,
  final_episode_start_date,
  final_episode_end_date,
  final_outcome_category,
  merge_episode_start,
  merge_episode_end,
  hip_end_date,
  pps_end_date,
  hip_outcome_category,
  pps_outcome_category,
  esd_precision_days,
  esd_precision_category,
  esd_gestational_age_days_calculated,
  esd_gw_flag,
  esd_gr3m_flag,
  esd_outcome_match,
  esd_term_duration_flag,
  esd_outcome_concordance_score,
  esd_preterm_status_from_calculation,
  merge_pregnancy_start,
  cesarean_m30_to_30,
  vaginal_m30_to_30,
  cesarean_m30_to_30_count,
  vaginal_m30_to_30_count,
  is_start_outside_observation_period,
  is_end_outside_observation_period,
  is_start_gte_end,
  is_zero_length,
  is_too_long,
  is_overlapping,
  TRY_CAST(FLOOR(((((DATE_PART('year', final_episode_start_date) * 10000.0) + DATE_PART('month', final_episode_start_date) * 100.0) + DATE_PART('day', final_episode_start_date)) - (((DATE_PART('year', id_xsl) * 10000.0) + DATE_PART('month', id_xsl) * 100.0) + DATE_PART('day', id_xsl))) / 10000.0) AS INTEGER) AS age
FROM (
  SELECT LHS.*, id_xsl
  FROM (
    SELECT
      identified_pregnancies.person_id AS person_id,
      gender_concept_id,
      birth_datetime,
      merge_episode_number,
      final_episode_start_date,
      final_episode_end_date,
      final_outcome_category,
      merge_episode_start,
      merge_episode_end,
      hip_end_date,
      pps_end_date,
      hip_outcome_category,
      pps_outcome_category,
      esd_precision_days,
      esd_precision_category,
      esd_gestational_age_days_calculated,
      esd_gw_flag,
      esd_gr3m_flag,
      esd_outcome_match,
      esd_term_duration_flag,
      esd_outcome_concordance_score,
      esd_preterm_status_from_calculation,
      merge_pregnancy_start,
      cesarean_m30_to_30,
      vaginal_m30_to_30,
      cesarean_m30_to_30_count,
      vaginal_m30_to_30_count,
      is_start_outside_observation_period,
      is_end_outside_observation_period,
      is_start_gte_end,
      is_zero_length,
      is_too_long,
      is_overlapping
    FROM person
    RIGHT JOIN identified_pregnancies
      ON (person.person_id = identified_pregnancies.person_id)
  ) LHS
  LEFT JOIN (
    SELECT
      person_id,
      CASE WHEN ((year_of_birth IS NULL)) THEN (TRY_CAST(NULL AS DATE)) WHEN NOT ((year_of_birth IS NULL)) THEN (TRY_CAST(CONCAT_WS('', TRY_CAST(TRY_CAST(year_of_birth AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((month_of_birth IS NULL)) THEN 1 WHEN NOT ((month_of_birth IS NULL)) THEN month_of_birth END AS INTEGER) AS TEXT), '-', TRY_CAST(TRY_CAST(CASE WHEN ((day_of_birth IS NULL)) THEN 1 WHEN NOT ((day_of_birth IS NULL)) THEN day_of_birth END AS INTEGER) AS TEXT)) AS DATE)) END AS id_xsl
    FROM person
  ) RHS
    ON (LHS.person_id = RHS.person_id)
) q01;

-- ---- statement 168 ----
CREATE TABLE main.res_age AS SELECT
  person_id,
  gender_concept_id,
  birth_datetime,
  merge_episode_number,
  final_episode_start_date,
  final_episode_end_date,
  final_outcome_category,
  merge_episode_start,
  merge_episode_end,
  hip_end_date,
  pps_end_date,
  hip_outcome_category,
  pps_outcome_category,
  esd_precision_days,
  esd_precision_category,
  esd_gestational_age_days_calculated,
  esd_gw_flag,
  esd_gr3m_flag,
  esd_outcome_match,
  esd_term_duration_flag,
  esd_outcome_concordance_score,
  esd_preterm_status_from_calculation,
  merge_pregnancy_start,
  cesarean_m30_to_30,
  vaginal_m30_to_30,
  cesarean_m30_to_30_count,
  vaginal_m30_to_30_count,
  is_start_outside_observation_period,
  is_end_outside_observation_period,
  is_start_gte_end,
  is_zero_length,
  is_too_long,
  is_overlapping,
  age AS age_pregnancy_start
FROM og_030_1787233040;

-- ---- statement 169 ----
SELECT * FROM res_age WHERE FALSE;

-- ---- statement 170 ----
SELECT *
FROM res_age q01
WHERE (0 = 1);
