///| Missing data comparison result between baseline (reference) and target
pub(all) struct MissingRateResult {
  ref_total_count : Int
  ref_missing_count : Int
  ref_missing_rate : Double
  tgt_total_count : Int
  tgt_missing_count : Int
  tgt_missing_rate : Double
  rate_diff : Double // target missing rate - reference missing rate
  rate_ratio : Double // target missing rate / reference missing rate
  is_significant_increase : Bool // e.g. difference > 0.05 or ratio > 2.0
} derive(Debug, Eq)

///| Calculate missing rate comparison for continuous arrays (where NaN indicates missing)
pub fn calculate_missing_drift_continuous(
  reference : Array[Double],
  target : Array[Double]
) -> MissingRateResult {
  let mut ref_miss = 0
  for x in reference {
    if x.is_nan() {
      ref_miss = ref_miss + 1
    }
  }
  let mut tgt_miss = 0
  for x in target {
    if x.is_nan() {
      tgt_miss = tgt_miss + 1
    }
  }

  let n_ref = reference.length()
  let n_tgt = target.length()

  let r_ref = if n_ref > 0 {
    ref_miss.to_double() / n_ref.to_double()
  } else {
    0.0
  }
  let r_tgt = if n_tgt > 0 {
    tgt_miss.to_double() / n_tgt.to_double()
  } else {
    0.0
  }

  let diff = r_tgt - r_ref
  let ratio = if r_ref > 1.0e-6 { r_tgt / r_ref } else if r_tgt > 0.0 { 999.0 } else { 1.0 }
  let is_sig = diff > 0.05 || (r_tgt > 0.02 && ratio > 2.0)

  {
    ref_total_count: n_ref,
    ref_missing_count: ref_miss,
    ref_missing_rate: r_ref,
    tgt_total_count: n_tgt,
    tgt_missing_count: tgt_miss,
    tgt_missing_rate: r_tgt,
    rate_diff: diff,
    rate_ratio: ratio,
    is_significant_increase: is_sig,
  }
}

///| Calculate missing rate comparison for string arrays (where empty string or "?" indicates missing)
pub fn calculate_missing_drift_categorical(
  reference : Array[String],
  target : Array[String]
) -> MissingRateResult {
  let mut ref_miss = 0
  for s in reference {
    if s == "" || s == "?" || s == "NA" || s == "null" {
      ref_miss = ref_miss + 1
    }
  }
  let mut tgt_miss = 0
  for s in target {
    if s == "" || s == "?" || s == "NA" || s == "null" {
      tgt_miss = tgt_miss + 1
    }
  }

  let n_ref = reference.length()
  let n_tgt = target.length()

  let r_ref = if n_ref > 0 {
    ref_miss.to_double() / n_ref.to_double()
  } else {
    0.0
  }
  let r_tgt = if n_tgt > 0 {
    tgt_miss.to_double() / n_tgt.to_double()
  } else {
    0.0
  }

  let diff = r_tgt - r_ref
  let ratio = if r_ref > 1.0e-6 { r_tgt / r_ref } else if r_tgt > 0.0 { 999.0 } else { 1.0 }
  let is_sig = diff > 0.05 || (r_tgt > 0.02 && ratio > 2.0)

  {
    ref_total_count: n_ref,
    ref_missing_count: ref_miss,
    ref_missing_rate: r_ref,
    tgt_total_count: n_tgt,
    tgt_missing_count: tgt_miss,
    tgt_missing_rate: r_tgt,
    rate_diff: diff,
    rate_ratio: ratio,
    is_significant_increase: is_sig,
  }
}
