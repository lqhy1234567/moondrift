///| Category frequency profile for categorical feature
pub(all) struct CategoryFrequency {
  category : String
  reference_count : Int
  target_count : Int
  reference_prop : Double
  target_prop : Double
  proportion_diff : Double
} derive(Debug, Eq)

///| Categorical drift comparison result
pub(all) struct CategoricalDriftResult {
  categories : Array[CategoryFrequency]
  total_variation_distance : Double // TVD = 0.5 * sum |P_i - Q_i|
  chi_square_statistic : Double // sum (O - E)^2 / E proxy
  max_category_shift : String
  max_shift_amount : Double
} derive(Debug, Eq)

///| Calculate categorical drift from paired category counts or labels
pub fn calculate_categorical_drift(
  reference_labels : Array[String],
  target_labels : Array[String]
) -> CategoricalDriftResult {
  // Collect unique categories across both samples
  let category_map : Array[String] = []
  for c in reference_labels {
    if not_in_array(category_map, c) {
      category_map.push(c)
    }
  }
  for c in target_labels {
    if not_in_array(category_map, c) {
      category_map.push(c)
    }
  }

  let n_ref = reference_labels.length()
  let n_tgt = target_labels.length()

  let mut tvd = 0.0
  let mut chi_sq = 0.0
  let mut max_shift = 0.0
  let mut max_cat = if category_map.length() > 0 { category_map[0] } else { "" }
  let results : Array[CategoryFrequency] = []

  for cat in category_map {
    let mut ref_cnt = 0
    let mut tgt_cnt = 0
    for x in reference_labels {
      if x == cat {
        ref_cnt = ref_cnt + 1
      }
    }
    for x in target_labels {
      if x == cat {
        tgt_cnt = tgt_cnt + 1
      }
    }

    let p_ref = if n_ref > 0 {
      ref_cnt.to_double() / n_ref.to_double()
    } else {
      0.0
    }
    let p_tgt = if n_tgt > 0 {
      tgt_cnt.to_double() / n_tgt.to_double()
    } else {
      0.0
    }
    let diff = p_tgt - p_ref
    let abs_diff = if diff < 0.0 { -diff } else { diff }

    tvd = tvd + 0.5 * abs_diff

    if abs_diff > max_shift {
      max_shift = abs_diff
      max_cat = cat
    }

    // Expected target count if following reference distribution
    let expected = p_ref * n_tgt.to_double()
    if expected > 1.0e-9 {
      let dev = tgt_cnt.to_double() - expected
      chi_sq = chi_sq + (dev * dev) / expected
    }

    results.push({
      category: cat,
      reference_count: ref_cnt,
      target_count: tgt_cnt,
      reference_prop: p_ref,
      target_prop: p_tgt,
      proportion_diff: diff,
    })
  }

  {
    categories: results,
    total_variation_distance: tvd,
    chi_square_statistic: chi_sq,
    max_category_shift: max_cat,
    max_shift_amount: max_shift,
  }
}

///| Check if string is not already in array
fn not_in_array(arr : Array[String], val : String) -> Bool {
  for x in arr {
    if x == val {
      return false
    }
  }
  true
}
