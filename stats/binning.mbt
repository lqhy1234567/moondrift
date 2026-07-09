///| Binning strategy for continuous feature discretization
pub(all) enum BinningStrategy {
  EqualWidth(Int)
  Quantile(Int)
} derive(Debug, Eq)

///| Bin represent a single histogram interval [lower, upper)
pub(all) struct BinInterval {
  lower : Double
  upper : Double
  count : Int
  proportion : Double
} derive(Debug, Eq)

///| Histogram distribution for a continuous feature across bins
pub(all) struct ContinuousDistribution {
  intervals : Array[BinInterval]
  total_count : Int
  missing_count : Int
  missing_rate : Double
} derive(Debug, Eq)

///| Compute minimum and maximum non-NaN values from an array of Doubles
pub fn compute_min_max(data : Array[Double]) -> (Double, Double) {
  if data.is_empty() {
    return (0.0, 0.0)
  }
  let mut min_val = 1.0e308
  let mut max_val = -1.0e308
  let mut has_valid = false
  for x in data {
    if !(x.is_nan()) {
      has_valid = true
      if x < min_val {
        min_val = x
      }
      if x > max_val {
        max_val = x
      }
    }
  }
  if !(has_valid) {
    return (0.0, 0.0)
  }
  (min_val, max_val)
}

///| Sort array of doubles (ignoring or handling NaNs)
pub fn sort_doubles(arr : Array[Double]) -> Array[Double] {
  let valid : Array[Double] = []
  for x in arr {
    if !(x.is_nan()) {
      valid.push(x)
    }
  }
  valid.sort()
  valid
}

///| Build equal-width bin intervals from min to max
pub fn build_equal_width_bins(
  min_val : Double,
  max_val : Double,
  num_bins : Int
) -> Array[(Double, Double)] {
  let bins : Array[(Double, Double)] = []
  if num_bins <= 0 {
    return bins
  }
  let span = if max_val > min_val { max_val - min_val } else { 1.0e-6 }
  let step = span / num_bins.to_double()
  for i = 0; i < num_bins; i = i + 1 {
    let lower = min_val + i.to_double() * step
    let upper = if i == num_bins - 1 {
      max_val + 1.0e-9 // Ensure max_val is included in last bin
    } else {
      min_val + (i + 1).to_double() * step
    }
    bins.push((lower, upper))
  }
  bins
}

///| Build quantile (equal-frequency) bin intervals based on training sample
pub fn build_quantile_bins(
  data : Array[Double],
  num_bins : Int
) -> Array[(Double, Double)] {
  let sorted = sort_doubles(data)
  let n = sorted.length()
  if n == 0 || num_bins <= 0 {
    return build_equal_width_bins(0.0, 1.0, if num_bins <= 0 { 10 } else { num_bins })
  }
  let bins : Array[(Double, Double)] = []
  let mut last_bound = sorted[0] - 1.0e-9
  for i = 1; i <= num_bins; i = i + 1 {
    let idx = if i == num_bins {
      n - 1
    } else {
      (i * n) / num_bins
    }
    let mut bound = sorted[idx]
    if i == num_bins {
      bound = bound + 1.0e-9
    }
    if bound <= last_bound {
      bound = last_bound + 1.0e-6
    }
    bins.push((last_bound, bound))
    last_bound = bound
  }
  bins
}

///| Compute histogram of data given bin boundaries
pub fn compute_histogram(
  data : Array[Double],
  bin_bounds : Array[(Double, Double)]
) -> ContinuousDistribution {
  let counts : Array[Int] = Array::make(bin_bounds.length(), 0)
  let mut total_valid = 0
  let mut missing_count = 0

  for x in data {
    if x.is_nan() {
      missing_count = missing_count + 1
    } else {
      total_valid = total_valid + 1
      let mut placed = false
      for i = 0; i < bin_bounds.length(); i = i + 1 {
        let (lower, upper) = bin_bounds[i]
        if x >= lower && x < upper {
          counts[i] = counts[i] + 1
          placed = true
          break
        }
      }
      // If x >= max upper bound due to precision, place in last bin
      if !(placed) && counts.length() > 0 {
        if x >= bin_bounds[bin_bounds.length() - 1].1 {
          counts[counts.length() - 1] = counts[counts.length() - 1] + 1
        } else if x < bin_bounds[0].0 {
          counts[0] = counts[0] + 1
        }
      }
    }
  }

  let total_samples = total_valid + missing_count
  let missing_rate = if total_samples > 0 {
    missing_count.to_double() / total_samples.to_double()
  } else {
    0.0
  }

  let intervals : Array[BinInterval] = []
  for i = 0; i < bin_bounds.length(); i = i + 1 {
    let (lower, upper) = bin_bounds[i]
    let count = counts[i]
    let prop = if total_valid > 0 {
      count.to_double() / total_valid.to_double()
    } else {
      0.0
    }
    intervals.push({ lower, upper, count, proportion: prop })
  }

  {
    intervals,
    total_count: total_valid,
    missing_count,
    missing_rate,
  }
}
