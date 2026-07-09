///| Kullback-Leibler and Jensen-Shannon Divergence result
pub(all) struct DivergenceResult {
  kl_divergence : Double // KL(Target || Reference)
  js_divergence : Double // Symmetric JS(Target || Reference) in [0, ln(2)]
  js_distance : Double // Square root of JS divergence in [0, 1]
} derive(Debug, Eq)

///| Calculate KL and JS divergence between reference and target arrays
pub fn calculate_divergence(
  reference : Array[Double],
  target : Array[Double],
  strategy : BinningStrategy
) -> DivergenceResult {
  let num_bins = match strategy {
    EqualWidth(n) => if n <= 0 { 10 } else { n }
    Quantile(n) => if n <= 0 { 10 } else { n }
  }

  let bin_bounds = match strategy {
    EqualWidth(_) => {
      let (min_val, max_val) = compute_min_max(reference)
      build_equal_width_bins(min_val, max_val, num_bins)
    }
    Quantile(_) => build_quantile_bins(reference, num_bins)
  }

  let ref_dist = compute_histogram(reference, bin_bounds)
  let tgt_dist = compute_histogram(target, bin_bounds)

  let k = bin_bounds.length()
  let ref_total = ref_dist.total_count
  let tgt_total = tgt_dist.total_count

  let mut kl_val = 0.0
  let mut js_kl_p_m = 0.0
  let mut js_kl_q_m = 0.0

  for i = 0; i < k; i = i + 1 {
    let ref_cnt = ref_dist.intervals[i].count
    let tgt_cnt = tgt_dist.intervals[i].count

    // Pseudo-count smoothed probabilities
    let p_ref = (ref_cnt.to_double() + 0.5) /
      (ref_total.to_double() + k.to_double() * 0.5)
    let p_tgt = (tgt_cnt.to_double() + 0.5) /
      (tgt_total.to_double() + k.to_double() * 0.5)

    let m_prob = 0.5 * (p_ref + p_tgt)

    // KL(Target || Reference) = sum P_tgt * ln(P_tgt / P_ref)
    kl_val = kl_val + p_tgt * @math.ln(p_tgt / p_ref)

    // JS divergence terms
    js_kl_p_m = js_kl_p_m + p_tgt * @math.ln(p_tgt / m_prob)
    js_kl_q_m = js_kl_q_m + p_ref * @math.ln(p_ref / m_prob)
  }

  let js_div = 0.5 * js_kl_p_m + 0.5 * js_kl_q_m
  // Ensure non-negative due to floating precision
  let clean_js = if js_div < 0.0 { 0.0 } else { js_div }
  let js_dist = approx_sqrt(clean_js)

  {
    kl_divergence: kl_val,
    js_divergence: clean_js,
    js_distance: js_dist,
  }
}
