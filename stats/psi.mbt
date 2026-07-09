///| Detailed bin contribution for Population Stability Index (PSI)
pub(all) struct PsiBinContribution {
  bin_index : Int
  lower_bound : Double
  upper_bound : Double
  reference_count : Int
  target_count : Int
  reference_prop : Double
  target_prop : Double
  contribution : Double
} derive(Debug, Eq)

///| Full PSI calculation result
pub(all) struct PsiResult {
  total_psi : Double
  bin_contributions : Array[PsiBinContribution]
  num_bins : Int
  has_zero_bins : Bool
} derive(Debug, Eq)

///| Calculate Population Stability Index (PSI) given reference and target arrays
pub fn calculate_psi(
  reference : Array[Double],
  target : Array[Double],
  strategy : BinningStrategy
) -> PsiResult {
  let num_bins = match strategy {
    EqualWidth(n) => if n <= 0 { 10 } else { n }
    Quantile(n) => if n <= 0 { 10 } else { n }
  }

  // 1. Build bin boundaries using reference (baseline) data
  let bin_bounds = match strategy {
    EqualWidth(_) => {
      let (min_val, max_val) = compute_min_max(reference)
      build_equal_width_bins(min_val, max_val, num_bins)
    }
    Quantile(_) => build_quantile_bins(reference, num_bins)
  }

  // 2. Compute histograms
  let ref_dist = compute_histogram(reference, bin_bounds)
  let tgt_dist = compute_histogram(target, bin_bounds)

  // 3. Check if any bin has zero count
  let mut has_zero = false
  for i = 0; i < bin_bounds.length(); i = i + 1 {
    if ref_dist.intervals[i].count == 0 || tgt_dist.intervals[i].count == 0 {
      has_zero = true
      break
    }
  }

  // 4. Compute PSI with Laplace smoothing if zeros occur, or exact otherwise
  let k = bin_bounds.length()
  let ref_total = ref_dist.total_count
  let tgt_total = tgt_dist.total_count

  let mut total_psi = 0.0
  let contributions : Array[PsiBinContribution] = []

  for i = 0; i < k; i = i + 1 {
    let ref_cnt = ref_dist.intervals[i].count
    let tgt_cnt = tgt_dist.intervals[i].count

    // Proportions with optional pseudo-count smoothing
    let (p_ref, p_tgt) = if has_zero {
      let smoothed_ref = (ref_cnt.to_double() + 0.5) /
        (ref_total.to_double() + k.to_double() * 0.5)
      let smoothed_tgt = (tgt_cnt.to_double() + 0.5) /
        (tgt_total.to_double() + k.to_double() * 0.5)
      (smoothed_ref, smoothed_tgt)
    } else {
      let pr = if ref_total > 0 {
        ref_cnt.to_double() / ref_total.to_double()
      } else {
        1.0 / k.to_double()
      }
      let pt = if tgt_total > 0 {
        tgt_cnt.to_double() / tgt_total.to_double()
      } else {
        1.0 / k.to_double()
      }
      (pr, pt)
    }

    let diff = p_tgt - p_ref
    let ratio = if p_ref > 1.0e-12 { p_tgt / p_ref } else { 1.0 }
    let log_ratio = @math.ln(ratio)
    let bin_psi = diff * log_ratio

    total_psi = total_psi + bin_psi
    contributions.push({
      bin_index: i,
      lower_bound: bin_bounds[i].0,
      upper_bound: bin_bounds[i].1,
      reference_count: ref_cnt,
      target_count: tgt_cnt,
      reference_prop: p_ref,
      target_prop: p_tgt,
      contribution: bin_psi,
    })
  }

  {
    total_psi,
    bin_contributions: contributions,
    num_bins: k,
    has_zero_bins: has_zero,
  }
}
