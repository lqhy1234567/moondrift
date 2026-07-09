test "evaluate continuous stable vs severe" {
  let config = ThresholdConfig::default()
  let ref_data : Array[Double] = [1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0]
  let stable_tgt : Array[Double] = [1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0]
  let severe_tgt : Array[Double] = [1.0, 1.0, 1.0, 1.0, 1.0, 100.0, 100.0, 100.0, 100.0, 100.0]

  let r_stable = evaluate_continuous_feature("age", ref_data, stable_tgt, config)
  assert_true(r_stable.grade == NoDrift)

  let r_severe = evaluate_continuous_feature("age", ref_data, severe_tgt, config)
  assert_true(r_severe.grade != NoDrift)
  assert_true(r_severe.primary_score > 0.0)
}

test "evaluate categorical" {
  let config = ThresholdConfig::default()
  let ref_cat : Array[String] = ["US", "US", "US", "UK", "UK", "CA"]
  let tgt_cat : Array[String] = ["JP", "JP", "JP", "JP", "JP", "CA"]
  let res = evaluate_categorical_feature("country", ref_cat, tgt_cat, config)
  assert_true(res.grade == SevereDrift || res.grade == ModerateDrift)
}

test "summarize dataset drift" {
  let config = ThresholdConfig::default()
  let r1 = evaluate_continuous_feature("f1", [1.0, 2.0, 3.0], [1.0, 2.0, 3.0], config)
  let r2 = evaluate_continuous_feature("f2", [1.0, 2.0, 3.0], [10.0, 20.0, 30.0], config)
  let summary = summarize_dataset_drift("churn_model", [r1, r2])
  assert_true(summary.total_features == 2)
  assert_true(summary.overall_grade != NoDrift)
}
