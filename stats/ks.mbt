///| Result of Kolmogorov-Smirnov (KS) test between two samples
pub(all) struct KsResult {
  ks_statistic : Double
  max_drift_point : Double
  ref_cdf_at_max : Double
  tgt_cdf_at_max : Double
  is_significant : Bool // At alpha = 0.05 level using asymptotic formula
} derive(Debug, Eq)

///| Compute Empirical Cumulative Distribution Function (ECDF) value at x for sorted array
fn eval_ecdf(sorted_data : Array[Double], x : Double) -> Double {
  let n = sorted_data.length()
  if n == 0 {
    return 0.0
  }
  // Binary search or linear search for first element > x
  let mut low = 0
  let mut high = n
  while low < high {
    let mid = low + (high - low) / 2
    if sorted_data[mid] <= x {
      low = mid + 1
    } else {
      high = mid
    }
  }
  low.to_double() / n.to_double()
}

///| Calculate Kolmogorov-Smirnov test statistic comparing two continuous distributions
pub fn calculate_ks(
  reference : Array[Double],
  target : Array[Double]
) -> KsResult {
  let ref_sorted = sort_doubles(reference)
  let tgt_sorted = sort_doubles(target)
  let n1 = ref_sorted.length()
  let n2 = tgt_sorted.length()

  if n1 == 0 || n2 == 0 {
    return {
      ks_statistic: 0.0,
      max_drift_point: 0.0,
      ref_cdf_at_max: 0.0,
      tgt_cdf_at_max: 0.0,
      is_significant: false,
    }
  }

  // Pool sample points to evaluate maximum ECDF difference
  let mut max_diff = 0.0
  let mut max_point = 0.0
  let mut ref_at_max = 0.0
  let mut tgt_at_max = 0.0

  // Evaluate across all reference points
  for x in ref_sorted {
    let f1 = eval_ecdf(ref_sorted, x)
    let f2 = eval_ecdf(tgt_sorted, x)
    let diff = if f1 > f2 { f1 - f2 } else { f2 - f1 }
    if diff > max_diff {
      max_diff = diff
      max_point = x
      ref_at_max = f1
      tgt_at_max = f2
    }
  }

  // Evaluate across all target points
  for x in tgt_sorted {
    let f1 = eval_ecdf(ref_sorted, x)
    let f2 = eval_ecdf(tgt_sorted, x)
    let diff = if f1 > f2 { f1 - f2 } else { f2 - f1 }
    if diff > max_diff {
      max_diff = diff
      max_point = x
      ref_at_max = f1
      tgt_at_max = f2
    }
  }

  // Approximate critical value at alpha = 0.05: 1.36 * sqrt((n1 + n2) / (n1 * n2))
  let n1_f = n1.to_double()
  let n2_f = n2.to_double()
  let factor = (n1_f + n2_f) / (n1_f * n2_f)
  let crit_bound = 1.36 * approx_sqrt(factor)
  let is_sig = max_diff > crit_bound

  {
    ks_statistic: max_diff,
    max_drift_point: max_point,
    ref_cdf_at_max: ref_at_max,
    tgt_cdf_at_max: tgt_at_max,
    is_significant: is_sig,
  }
}
