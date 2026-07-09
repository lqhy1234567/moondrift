///| Summary statistical moments for a continuous variable
pub(all) struct MomentsSummary {
  count : Int
  mean : Double
  variance : Double
  std_dev : Double
} derive(Debug, Eq)

///| Moments drift comparison result
pub(all) struct MomentsDriftResult {
  ref_moments : MomentsSummary
  tgt_moments : MomentsSummary
  mean_diff : Double
  variance_ratio : Double
  t_statistic : Double // Welch's t-test statistic proxy
  is_mean_shifted : Bool // Threshold based on |t_statistic| > 1.96 (approx alpha = 0.05)
} derive(Debug, Eq)

///| Calculate summary moments (mean, variance, standard deviation)
pub fn calculate_moments(data : Array[Double]) -> MomentsSummary {
  let mut count = 0
  let mut sum = 0.0
  for x in data {
    if !(x.is_nan()) {
      count = count + 1
      sum = sum + x
    }
  }
  if count == 0 {
    return { count: 0, mean: 0.0, variance: 0.0, std_dev: 0.0 }
  }
  let mean = sum / count.to_double()

  let mut sum_sq = 0.0
  for x in data {
    if !(x.is_nan()) {
      let diff = x - mean
      sum_sq = sum_sq + diff * diff
    }
  }
  let variance = if count > 1 {
    sum_sq / (count - 1).to_double()
  } else {
    0.0
  }
  let std_dev = approx_sqrt(variance)
  { count, mean, variance, std_dev }
}

///| Calculate moments drift comparing baseline (reference) against target
pub fn calculate_moments_drift(
  reference : Array[Double],
  target : Array[Double]
) -> MomentsDriftResult {
  let ref_m = calculate_moments(reference)
  let tgt_m = calculate_moments(target)

  let mean_diff = tgt_m.mean - ref_m.mean
  let var_ratio = if ref_m.variance > 1.0e-12 {
    tgt_m.variance / ref_m.variance
  } else {
    1.0
  }

  // Welch's t-test statistic approximation
  let n1 = ref_m.count.to_double()
  let n2 = tgt_m.count.to_double()
  let denom_sq = if n1 > 0.0 && n2 > 0.0 {
    ref_m.variance / n1 + tgt_m.variance / n2
  } else {
    0.0
  }
  let t_stat = if denom_sq > 1.0e-12 {
    mean_diff / approx_sqrt(denom_sq)
  } else {
    0.0
  }

  let abs_t = if t_stat < 0.0 { -t_stat } else { t_stat }
  let is_shifted = abs_t > 1.96 && ref_m.count >= 5 && tgt_m.count >= 5

  {
    ref_moments: ref_m,
    tgt_moments: tgt_m,
    mean_diff,
    variance_ratio: var_ratio,
    t_statistic: t_stat,
    is_mean_shifted: is_shifted,
  }
}
