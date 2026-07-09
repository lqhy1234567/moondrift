///| Single quantile comparison point
pub(all) struct QuantilePoint {
  quantile : Double // e.g., 0.10, 0.25, 0.50, 0.75, 0.90
  ref_value : Double
  tgt_value : Double
  difference : Double // tgt_value - ref_value
} derive(Debug, Eq)

///| Quantile shift summary and Wasserstein 1-distance proxy
pub(all) struct QuantileShiftResult {
  quantiles : Array[QuantilePoint]
  wasserstein_distance : Double // Approximate 1-Wasserstein distance via Riemann sum of quantile differences
  max_quantile_shift : Double
} derive(Debug, Eq)

///| Get value at quantile q in [0.0, 1.0] from a sorted array
fn get_quantile_value(sorted_data : Array[Double], q : Double) -> Double {
  let n = sorted_data.length()
  if n == 0 {
    return 0.0
  }
  if n == 1 {
    return sorted_data[0]
  }
  let pos = q * (n - 1).to_double()
  let idx = pos.to_int()
  if idx >= n - 1 {
    return sorted_data[n - 1]
  }
  let frac = pos - idx.to_double()
  sorted_data[idx] * (1.0 - frac) + sorted_data[idx + 1] * frac
}

///| Calculate quantile shift and Wasserstein distance between reference and target arrays
pub fn calculate_quantile_shift(
  reference : Array[Double],
  target : Array[Double]
) -> QuantileShiftResult {
  let ref_sorted = sort_doubles(reference)
  let tgt_sorted = sort_doubles(target)

  let check_quantiles : Array[Double] = [0.05, 0.10, 0.25, 0.50, 0.75, 0.90, 0.95]
  let points : Array[QuantilePoint] = []
  let mut max_shift = 0.0

  for q in check_quantiles {
    let rv = get_quantile_value(ref_sorted, q)
    let tv = get_quantile_value(tgt_sorted, q)
    let diff = tv - rv
    let abs_diff = if diff < 0.0 { -diff } else { diff }
    if abs_diff > max_shift {
      max_shift = abs_diff
    }
    points.push({
      quantile: q,
      ref_value: rv,
      tgt_value: tv,
      difference: diff,
    })
  }

  // Approximate 1-Wasserstein distance across 101 uniform quantiles from 0 to 1
  let mut wass = 0.0
  let num_steps = 100
  let step = 1.0 / num_steps.to_double()
  for i = 0; i <= num_steps; i = i + 1 {
    let q = i.to_double() * step
    let rv = get_quantile_value(ref_sorted, q)
    let tv = get_quantile_value(tgt_sorted, q)
    let diff = tv - rv
    let abs_diff = if diff < 0.0 { -diff } else { diff }
    wass = wass + abs_diff * step
  }

  {
    quantiles: points,
    wasserstein_distance: wass,
    max_quantile_shift: max_shift,
  }
}
