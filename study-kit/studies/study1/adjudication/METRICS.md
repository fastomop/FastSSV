# Study 1 — adjudicated metrics

Error-tier precision and warning-tier observation accuracy, per ANNOTATION_PROTOCOL.md §Analysis.
The two tiers are never combined: warnings carry no precision claim.

## Error tier — expert corpus

Unit: distinct (rule, template) pair. 81 units from 11 patterns.

| Scope | True positive | False positive | Precision (95% CI) |
|---|---|---|---|
| all in-scope | 74 | 6 | 92.5% [84.4%, 97.2%] |

Out of scope (excluded from the denominator): 1 units.

### By rule

| Rule | True positive | False positive | Precision (95% CI) | Out of scope |
|---|---|---|---|---|
| `data_quality.schema_validation` | 63 | 0 | 100.0% [94.3%, 100.0%] | 0 |
| `concept_standardization.standard_concept_value_validation` | 0 | 4 | 0% (n = 4, too few for a rate) | 0 |
| `data_quality.column_type_validation` | 3 | 0 | 100% (n = 3, too few for a rate) | 1 |
| `domain_specific.cost_event_id_polymorphic_resolution` | 3 | 0 | 100% (n = 3, too few for a rate) | 0 |
| `data_quality.incorrect_percentile_calculation` | 2 | 0 | 100% (n = 2, too few for a rate) | 0 |
| `joins.drug_exposure_drug_strength_join_validation` | 0 | 1 | 0% (n = 1, too few for a rate) | 0 |
| `joins.person_id_join_validation` | 0 | 1 | 0% (n = 1, too few for a rate) | 0 |
| `domain_specific.visit_detail_visit_occurrence_reference` | 1 | 0 | 100% (n = 1, too few for a rate) | 0 |
| `anti_patterns.join_key_validation` | 1 | 0 | 100% (n = 1, too few for a rate) | 0 |
| `anti_patterns.null_comparison_operator` | 1 | 0 | 100% (n = 1, too few for a rate) | 0 |

## Error tier — agent corpus

Unit: finding. 163 findings grouped into 64 judged items.

| Scope | True positive | False positive | Precision (95% CI) |
|---|---|---|---|
| all in-scope | 153 | 8 | 95.0% [90.4%, 97.8%] |

Out of scope (excluded from the denominator): 2 findings.

### By rule

| Rule | True positive | False positive | Precision (95% CI) | Out of scope |
|---|---|---|---|---|
| `data_quality.schema_validation` | 145 | 0 | 100.0% [97.5%, 100.0%] | 0 |
| `temporal.date_diff_interval_comparison` | 6 | 0 | 100.0% [54.1%, 100.0%] | 2 |
| `joins.concept_join_validation` | 0 | 3 | 0% (n = 3, too few for a rate) | 0 |
| `joins.drug_exposure_drug_strength_join_validation` | 0 | 2 | 0% (n = 2, too few for a rate) | 0 |
| `concept_standardization.domain_vocabulary_validation` | 1 | 0 | 100% (n = 1, too few for a rate) | 0 |
| `concept_standardization.concept_domain_validation` | 0 | 1 | 0% (n = 1, too few for a rate) | 0 |
| `anti_patterns.type_concept_id_misuse` | 1 | 0 | 100% (n = 1, too few for a rate) | 0 |
| `anti_patterns.null_comparison_operator` | 0 | 1 | 0% (n = 1, too few for a rate) | 0 |
| `joins.concept_relationship_concept_join_validation` | 0 | 1 | 0% (n = 1, too few for a rate) | 0 |

## Warning tier — observation accuracy (NOT precision)

Unit: warning pattern. 60 patterns covering 27047 violations.

Pattern present and severity defensible, **unweighted**: **20/58 = 34.5%** [22.5%, 48.1%].

Same quantity **weighted by instance count**: 464/27039 = 1.7% of warning violations.

Severity calibration — warnings that should have been errors (`underclaimed`): 1/58 = 1.7% of in-scope patterns.

Out of scope (excluded from the denominator): 2 patterns.

### By rule

| Rule | Advisory appropriate | Underclaimed | False observation | Accuracy | Violations |
|---|---|---|---|---|---|
| `anti_patterns.duplicate_column_alias` | 0 | 0 | 5 | 0% | 2989 |
| `data_quality.union_concept_id_domain_indicator` | 0 | 0 | 3 | 0% | 5 |
| `temporal.observation_period_anchoring` | 0 | 0 | 2 | 0% | 28 |
| `concept_standardization.multiple_maps_to_targets` | 0 | 0 | 2 | 0% | 120 |
| `concept_standardization.standard_concept_enforcement` | 0 | 0 | 2 | 0% | 187 |
| `temporal.nullable_end_date_null_handling` | 1 | 0 | 2 | 33% | 19 |
| `joins.left_join_then_where_on_right_table` | 1 | 0 | 2 | 33% | 4 |
| `domain_specific.event_cardinality_validation` | 0 | 0 | 1 | 0% | 3 |
| `data_quality.union_vs_union_all_clinical_events` | 0 | 0 | 1 | 0% | 11 |
| `domain_specific.measurement_duplicate_detection` | 0 | 0 | 1 | 0% | 50 |
| `joins.visit_occurrence_inner_join_validation` | 1 | 0 | 1 | 50% | 113 |
| `anti_patterns.top_as_synthetic_data` | 0 | 0 | 1 | 0% | 2 |
| `domain_specific.year_of_birth_age_arithmetic` | 0 | 0 | 1 | 0% | 94 |
| `joins.observation_period_join_validation` | 0 | 0 | 1 | 0% | 18 |
| `domain_specific.measurement_cross_unit_comparison` | 0 | 0 | 1 | 0% | 2 |
| `anti_patterns.no_distinct_on_primary_key_column` | 1 | 0 | 1 | 50% | 5 |
| `anti_patterns.join_key_validation` | 0 | 0 | 1 | 0% | 289 |
| `data_quality.source_value_field_usage` | 0 | 0 | 1 | 0% | 51 |
| `anti_patterns.ambiguous_column_reference` | 0 | 0 | 1 | 0% | 1618 |
| `concept_standardization.maps_to_target_standard_validation` | 0 | 0 | 1 | 0% | 125 |
| `domain_specific.cost_paid_ingredient_cost_drug_specific` | 0 | 0 | 1 | 0% | 2 |
| `concept_standardization.concept_ancestor_self_include_redundancy` | 0 | 0 | 1 | 0% | 20766 |
| `joins.concept_relationship_requires_relationship_id` | 0 | 0 | 1 | 0% | 7 |
| `domain_specific.drug_exposure_cardinality_validation` | 0 | 0 | 1 | 0% | 4 |
| `concept_standardization.concept_literal_without_hierarchy` | 0 | 0 | 1 | 0% | 61 |
| `concept_standardization.concept_domain_validation` | 0 | 0 | 1 | 0% | 3 |
| `domain_specific.drug_strength_validity_filter` | 0 | 0 | 1 | 0% | 11 |
| `anti_patterns.cte_shadows_omop_table` | 1 | 0 | 0 | 100% | 125 |
| `joins.concept_concept_class_join_validation` | 0 | 1 | 0 | 100% | 1 |
| `domain_specific.cost_currency_concept_id` | 3 | 0 | 0 | 100% | 3 |
| `anti_patterns.concept_name_lookup` | 2 | 0 | 0 | 100% | 18 |
| `data_quality.non_standard_date_literal_format` | 2 | 0 | 0 | 100% | 5 |
| `domain_specific.visit_length_of_stay_arithmetic` | 1 | 0 | 0 | 100% | 1 |
| `anti_patterns.concept_code_requires_vocabulary_id` | 3 | 0 | 0 | 100% | 6 |
| `data_quality.concept_name_whitespace` | 0 | 0 | 0 | — | 7 |
| `data_quality.concept_id_string_comparison` | 1 | 0 | 0 | 100% | 9 |
| `anti_patterns.limit_without_order_by` | 1 | 0 | 0 | 100% | 283 |
| `joins.cost_table_domain_validation` | 1 | 0 | 0 | 100% | 2 |

## Warning tier — agent corpus (NOT precision)

Unit: warning pattern. 52 patterns covering 15519 findings.

1 label(s) settled at resolution and used here in place of the primary label: AW047 underclaimed → advisory_appropriate.

Pattern present and severity defensible, **unweighted**: **30/52 = 57.7%** [43.2%, 71.3%].

Same quantity **weighted by finding count**: 4118/15519 = 26.5% of agent warning findings.

Underclaimed (should have been errors): 5/52.
Out of scope (excluded): 0 patterns.

### By rule

| Rule | Advisory appropriate | Underclaimed | False observation | Accuracy | Findings |
|---|---|---|---|---|---|
| `concept_standardization.multiple_maps_to_targets` | 0 | 0 | 3 | 0% | 856 |
| `joins.left_join_then_where_on_right_table` | 11 | 0 | 2 | 85% | 36 |
| `concept_standardization.concept_domain_validation` | 0 | 0 | 2 | 0% | 591 |
| `temporal.clinical_event_date_in_future_validation` | 0 | 0 | 1 | 0% | 1 |
| `domain_specific.measurement_duplicate_detection` | 0 | 0 | 1 | 0% | 1 |
| `joins.concept_join_validation` | 0 | 0 | 1 | 0% | 1 |
| `data_quality.concept_name_whitespace` | 0 | 0 | 1 | 0% | 648 |
| `joins.maps_to_direction` | 0 | 0 | 1 | 0% | 1 |
| `data_quality.union_vs_union_all_clinical_events` | 0 | 0 | 1 | 0% | 2 |
| `anti_patterns.no_distinct_on_primary_key_column` | 1 | 0 | 1 | 50% | 60 |
| `anti_patterns.ambiguous_column_reference` | 0 | 0 | 1 | 0% | 180 |
| `domain_specific.drug_exposure_cardinality_validation` | 0 | 0 | 1 | 0% | 54 |
| `anti_patterns.join_key_validation` | 0 | 0 | 1 | 0% | 1 |
| `concept_standardization.standard_concept_enforcement` | 0 | 0 | 1 | 0% | 6762 |
| `domain_specific.drug_strength_validity_filter` | 0 | 0 | 1 | 0% | 3 |
| `concept_standardization.maps_to_target_standard_validation` | 0 | 0 | 1 | 0% | 2247 |
| `anti_patterns.duplicate_column_alias` | 0 | 0 | 1 | 0% | 1 |
| `joins.join_path_validation` | 0 | 0 | 1 | 0% | 12 |
| `anti_patterns.standard_concept_or_with_classification` | 1 | 0 | 0 | 100% | 1 |
| `joins.concept_relationship_requires_relationship_id` | 0 | 1 | 0 | 100% | 5 |
| `joins.visit_occurrence_inner_join_validation` | 1 | 0 | 0 | 100% | 1 |
| `concept_standardization.concept_literal_without_hierarchy` | 0 | 1 | 0 | 100% | 1358 |
| `temporal.observation_period_anchoring` | 1 | 0 | 0 | 100% | 595 |
| `anti_patterns.concept_name_lookup` | 2 | 2 | 0 | 100% | 1164 |
| `anti_patterns.concept_code_requires_vocabulary_id` | 2 | 0 | 0 | 100% | 3 |
| `anti_patterns.limit_without_order_by` | 1 | 0 | 0 | 100% | 676 |
| `domain_specific.year_of_birth_age_arithmetic` | 1 | 0 | 0 | 100% | 64 |
| `anti_patterns.cte_shadows_omop_table` | 1 | 0 | 0 | 100% | 21 |
| `domain_specific.drug_strength_numerator_denominator_for_concentration` | 0 | 1 | 0 | 100% | 2 |
| `concept_standardization.concept_ancestor_self_include_redundancy` | 1 | 0 | 0 | 100% | 2 |
| `domain_specific.person_birth_field_validation` | 1 | 0 | 0 | 100% | 167 |
| `data_quality.source_value_field_usage` | 1 | 0 | 0 | 100% | 3 |

## Adjudicated flag rate — agent corpus

Of 11654 generated queries, expanding every verdict back over the entries it covers:

| Measure | Entries | Share |
|---|---|---|
| Flagged by the validator (E1, unadjudicated) | 10477 | 89.9% |
| **Flagged defensibly** (error TP or warning judged sound) | **3347** | **28.7%** |
| — of which an error-tier true positive | 132 | 1.1% |
| — of which a warning that should have been an error | 1371 | 11.8% |

The gap between the two rows is warning-tier volume the annotator judged to be the rule misreading the query, and is why the unadjudicated firing rate must not be reported as a violation rate.

## Revised validator r4 — error tier (in-sample, secondary; A12, A13)

Unit: agent entry × rule, expert template × rule (`r2_label_carryover.py` on `results_r4/` with
`FASTSSV_RULE_ID_MAP=rule_id_map_r4.json`). Inherited labels are the frozen run's adjudicated labels; the 18 new
units carry the primary rater's label only (A13).

| Corpus | Units | Inherited (all true positive) | New, single rater (all true positive) | Precision (95% Clopper–Pearson) |
|---|---|---|---|---|
| Agent | 141 | 125 | 16 | 100% [97.4%, 100%] |
| Expert | 11 | 9 | 2 | 100% [71.5%, 100%] |

Frozen units r4 no longer reports, primary labels — agent: 8 false positive, 7 true positive, 2 out of scope;
expert: 6 false positive, 65 true positive, 1 out of scope. Under the consensus labels (A10 schema split applied) —
agent: 8 false positive, 9 true positive; expert: 7 false positive, 9 true positive, 56 out of scope. All 134
inherited units are true positives under both label sets.
