test "calculate_psi identical distribution" {
  let ref_data : Array[Double] = [1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0]
  let tgt_data : Array[Double] = [1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0]
  let res = calculate_psi(ref_data, tgt_data, EqualWidth(5))
  assert_true(res.total_psi < 1.0e-9)
}

test "calculate_psi shifted distribution" {
  let ref_data : Array[Double] = [1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0]
  let tgt_data : Array[Double] = [6.0, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0, 13.0, 14.0, 15.0]
  let res = calculate_psi(ref_data, tgt_data, EqualWidth(5))
  assert_true(res.total_psi > 0.25)
}

test "calculate_ks significant shift" {
  let ref_data : Array[Double] = [1.0, 1.5, 2.0, 2.5, 3.0]
  let tgt_data : Array[Double] = [8.0, 8.5, 9.0, 9.5, 10.0]
  let res = calculate_ks(ref_data, tgt_data)
  assert_true(res.ks_statistic > 0.99)
  assert_true(res.is_significant)
}

test "calculate_divergence symmetry and bounds" {
  let ref_data : Array[Double] = [1.0, 2.0, 3.0, 4.0, 5.0]
  let tgt_data : Array[Double] = [2.0, 3.0, 4.0, 5.0, 6.0]
  let res = calculate_divergence(ref_data, tgt_data, EqualWidth(4))
  assert_true(res.kl_divergence >= 0.0)
  assert_true(res.js_divergence >= 0.0 && res.js_divergence <= 1.0)
}

test "calculate_moments_drift" {
  let ref_data : Array[Double] = [10.0, 10.0, 10.0, 10.0, 10.0, 10.0]
  let tgt_data : Array[Double] = [20.0, 20.0, 20.0, 20.0, 20.0, 20.0]
  let res = calculate_moments_drift(ref_data, tgt_data)
  assert_true(res.mean_diff > 9.99 && res.mean_diff < 10.01)
}

test "calculate_categorical_drift" {
  let ref_cat : Array[String] = ["A", "A", "B", "B", "C"]
  let tgt_cat : Array[String] = ["A", "B", "B", "C", "C", "C"]
  let res = calculate_categorical_drift(ref_cat, tgt_cat)
  assert_true(res.total_variation_distance > 0.0)
  assert_true(res.categories.length() == 3)
}

test "calculate_missing_drift" {
  let ref_data : Array[Double] = [1.0, 2.0, 3.0, 4.0]
  let tgt_data : Array[Double] = [1.0, 2.0, @double.not_a_number, @double.not_a_number]
  let res = calculate_missing_drift_continuous(ref_data, tgt_data)
  assert_true(res.rate_diff > 0.49)
  assert_true(res.is_significant_increase)
}

test "calculate_quantile_shift" {
  let ref_data : Array[Double] = [0.0, 2.0, 4.0, 6.0, 8.0, 10.0]
  let tgt_data : Array[Double] = [2.0, 4.0, 6.0, 8.0, 10.0, 12.0]
  let res = calculate_quantile_shift(ref_data, tgt_data)
  assert_true(res.wasserstein_distance > 1.9 && res.wasserstein_distance < 2.1)
}
