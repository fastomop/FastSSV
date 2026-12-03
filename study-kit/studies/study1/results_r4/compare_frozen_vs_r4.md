
### E1 agent entries (error-tier, per entry): n=11654 → 11654; with ≥1 error: 239 → 239

| rule | frozen | revised | Δ |
|---|---|---|---|
| data_quality.schema_validation | 124 | 139 | +15 |
| parse.syntax_error | 99 | 98 | -1 |
| (retired) temporal.date_diff_interval_comparison | 8 | 0 | -8 |
| joins.concept_join_validation | 3 | 0 | -3 |
| concept_standardization.domain_vocabulary_validation | 1 | 2 | +1 |
| joins.drug_exposure_drug_strength_join_validation | 2 | 0 | -2 |
| concept_standardization.concept_domain_validation | 1 | 0 | -1 |
| anti_patterns.type_concept_id_misuse | 1 | 0 | -1 |
| (retired) anti_patterns.null_comparison_operator | 1 | 0 | -1 |
| (retired) joins.concept_relationship_concept_join_validation | 1 | 0 | -1 |

### E2 expert distinct statements (error-tier): n=9411 → 9411; with ≥1 error: 633 → 623

| rule | frozen | revised | Δ |
|---|---|---|---|
| data_quality.schema_validation | 575 | 577 | +2 |
| parse.syntax_error | 42 | 42 | +0 |
| data_quality.column_type_validation | 4 | 3 | -1 |
| concept_standardization.standard_concept_value_validation | 4 | 0 | -4 |
| domain_specific.cost_event_id_polymorphic_resolution | 3 | 0 | -3 |
| (retired) data_quality.incorrect_percentile_calculation | 2 | 0 | -2 |
| joins.drug_exposure_drug_strength_join_validation | 1 | 0 | -1 |
| (retired) anti_patterns.null_comparison_operator | 1 | 0 | -1 |
| joins.person_id_join_validation | 1 | 0 | -1 |
| domain_specific.visit_detail_visit_occurrence_reference | 1 | 0 | -1 |

### E3 mutation recall

| mutator | frozen | revised |
|---|---|---|
| age_arithmetic | target_category=domain_specific, eligible_templates=4, packages=3, recall=1.0, ci_low=, ci_high=, meets_floor=False | target_category=domain_specific, eligible_templates=6, packages=3, recall=0.0, ci_low=, ci_high=, meets_floor=False |
| concept_swap | target_category=concept_standardization, eligible_templates=172, packages=15, recall=0.343, ci_low=0.1702, ci_high=0.5185, meets_floor=True | target_category=concept_standardization, eligible_templates=1107, packages=24, recall=0.0181, ci_low=0.0038, ci_high=0.0969, meets_floor=True |
| datetime_literal | target_category=temporal, eligible_templates=2, packages=1, recall=0.0, ci_low=, ci_high=, meets_floor=False | target_category=temporal, eligible_templates=3, packages=2, recall=0.0, ci_low=, ci_high=, meets_floor=False |
| join_key_break | target_category=joins, eligible_templates=262, packages=16, recall=0.9771, ci_low=0.9485, ci_high=1.0, meets_floor=True | target_category=joins, eligible_templates=854, packages=20, recall=0.4368, ci_low=0.1922, ci_high=0.9196, meets_floor=True |
| limit_no_order | target_category=anti_patterns, eligible_templates=2469, packages=19, recall=0.9279, ci_low=0.8337, ci_high=0.9794, meets_floor=True | target_category=anti_patterns, eligible_templates=2549, packages=21, recall=0.0, ci_low=0.0, ci_high=0.0, meets_floor=True |
| type_mismatch | target_category=data_quality, eligible_templates=0, packages=0, recall=0.0, ci_low=, ci_high=, meets_floor=False | target_category=data_quality, eligible_templates=0, packages=0, recall=0.0, ci_low=, ci_high=, meets_floor=False |
| vocab_insert | target_category=data_quality, eligible_templates=2503, packages=19, recall=1.0, ci_low=1.0, ci_high=1.0, meets_floor=True | target_category=data_quality, eligible_templates=2815, packages=21, recall=1.0, ci_low=1.0, ci_high=1.0, meets_floor=True |
