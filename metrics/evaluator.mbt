///| Feature data type classification
pub(all) enum FeatureType {
  ContinuousFeature
  CategoricalFeature
} derive(Debug, Eq)

///| Convert FeatureType to string
pub fn FeatureType::to_string(self : FeatureType) -> String {
  match self {
    ContinuousFeature => "Continuous"
    CategoricalFeature => "Categorical"
  }
}

///| Evaluation diagnostic report for a single feature
pub(all) struct FeatureDriftReport {
  feature_name : String
  feature_type : FeatureType
  primary_score : Double // PSI for continuous, TVD for categorical
  primary_metric_name : String // e.g. "PSI" or "TVD"
  grade : DriftGrade
  ks_significant : Bool
  missing_rate_diff : Double
  alert_message : String
  diagnostic_details : String
} derive(Debug, Eq)

///| Summary evaluation across an entire dataset or feature group
pub(all) struct DatasetDriftSummary {
  dataset_name : String
  total_features : Int
  severe_count : Int
  moderate_count : Int
  slight_count : Int
  no_drift_count : Int
  overall_grade : DriftGrade
  features : Array[FeatureDriftReport]
  recommendation : String
} derive(Debug, Eq)

///| Evaluate continuous feature drift combining PSI, KS test, moments, and missing rate
pub fn evaluate_continuous_feature(
  feature_name : String,
  reference : Array[Double],
  target : Array[Double],
  config : ThresholdConfig
) -> FeatureDriftReport {
  let psi_res = @stats.calculate_psi(reference, target, @stats.EqualWidth(10))
  let ks_res = @stats.calculate_ks(reference, target)
  let miss_res = @stats.calculate_missing_drift_continuous(reference, target)
  let moments_res = @stats.calculate_moments_drift(reference, target)

  let score = psi_res.total_psi
  let grade = if score >= config.psi_severe_threshold {
    SevereDrift
  } else if score >= config.psi_moderate_threshold {
    ModerateDrift
  } else if ks_res.is_significant || moments_res.is_mean_shifted || miss_res.is_significant_increase {
    SlightDrift
  } else {
    NoDrift
  }

  let mut alert = "Stable distribution"
  if grade == SevereDrift {
    alert = "CRITICAL: Severe population stability shift detected (PSI >= " +
      config.psi_severe_threshold.to_string() + "). Retraining strongly recommended."
  } else if grade == ModerateDrift {
    alert = "WARNING: Moderate distribution drift observed. Monitor feature quality."
  } else if grade == SlightDrift {
    alert = "INFO: Minor statistical shift (KS or moments) detected without major PSI shift."
  }

  let details = "Mean diff: " + moments_res.mean_diff.to_string() +
    ", KS stat: " + ks_res.ks_statistic.to_string() +
    ", Missing shift: " + miss_res.rate_diff.to_string()

  {
    feature_name,
    feature_type: ContinuousFeature,
    primary_score: score,
    primary_metric_name: "PSI",
    grade,
    ks_significant: ks_res.is_significant,
    missing_rate_diff: miss_res.rate_diff,
    alert_message: alert,
    diagnostic_details: details,
  }
}

///| Evaluate categorical feature drift combining TVD, Chi-Square proxy, and missing rate
pub fn evaluate_categorical_feature(
  feature_name : String,
  reference : Array[String],
  target : Array[String],
  config : ThresholdConfig
) -> FeatureDriftReport {
  let cat_res = @stats.calculate_categorical_drift(reference, target)
  let miss_res = @stats.calculate_missing_drift_categorical(reference, target)

  let score = cat_res.total_variation_distance
  let grade = if score >= config.tvd_severe_threshold {
    SevereDrift
  } else if score >= config.tvd_moderate_threshold {
    ModerateDrift
  } else if cat_res.max_shift_amount > 0.08 || miss_res.is_significant_increase {
    SlightDrift
  } else {
    NoDrift
  }

  let mut alert = "Stable categorical proportions"
  if grade == SevereDrift {
    alert = "CRITICAL: Severe categorical distribution shift (TVD >= " +
      config.tvd_severe_threshold.to_string() + "). Max category shift: '" +
      cat_res.max_category_shift + "'."
  } else if grade == ModerateDrift {
    alert = "WARNING: Moderate categorical shift detected."
  } else if grade == SlightDrift {
    alert = "INFO: Slight category proportion adjustments."
  }

  let details = "TVD: " + score.to_string() +
    ", Max shift on '" + cat_res.max_category_shift + "': " +
    cat_res.max_shift_amount.to_string()

  {
    feature_name,
    feature_type: CategoricalFeature,
    primary_score: score,
    primary_metric_name: "TVD",
    grade,
    ks_significant: false,
    missing_rate_diff: miss_res.rate_diff,
    alert_message: alert,
    diagnostic_details: details,
  }
}

///| Summarize drift evaluation across a list of feature reports
pub fn summarize_dataset_drift(
  dataset_name : String,
  reports : Array[FeatureDriftReport]
) -> DatasetDriftSummary {
  let mut severe = 0
  let mut moderate = 0
  let mut slight = 0
  let mut no_drift = 0

  for r in reports {
    match r.grade {
      SevereDrift => severe = severe + 1
      ModerateDrift => moderate = moderate + 1
      SlightDrift => slight = slight + 1
      NoDrift => no_drift = no_drift + 1
    }
  }

  let total = reports.length()
  let overall = if severe > 0 || (moderate >= 3 && total > 0) {
    SevereDrift
  } else if moderate > 0 || severe > 0 {
    ModerateDrift
  } else if slight > 0 {
    SlightDrift
  } else {
    NoDrift
  }

  let mut rec = "Dataset is healthy and suitable for inference."
  if overall == SevereDrift {
    rec = "IMMEDIATE ACTION REQUIRED: Trigger model retraining pipeline or investigate upstream data pipeline degradation. " +
      severe.to_string() + " feature(s) severely drifted."
  } else if overall == ModerateDrift {
    rec = "MONITORING RECOMMENDED: Some features show noticeable distribution shifts. Check model prediction accuracy."
  } else if overall == SlightDrift {
    rec = "LOW RISK: Minor shifts observed. Continue scheduled monitoring."
  }

  {
    dataset_name,
    total_features: total,
    severe_count: severe,
    moderate_count: moderate,
    slight_count: slight,
    no_drift_count: no_drift,
    overall_grade: overall,
    features: reports,
    recommendation: rec,
  }
}
