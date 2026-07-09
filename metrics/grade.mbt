///| Severity grading for detected feature distribution drift
pub(all) enum DriftGrade {
  NoDrift
  SlightDrift
  ModerateDrift
  SevereDrift
} derive(Debug, Eq)

///| Convert DriftGrade to human-readable string representation
pub fn DriftGrade::to_string(self : DriftGrade) -> String {
  match self {
    NoDrift => "No Drift"
    SlightDrift => "Slight Drift"
    ModerateDrift => "Moderate Drift"
    SevereDrift => "Severe Drift"
  }
}

///| Check if drift grade requires intervention or alert
pub fn DriftGrade::requires_action(self : DriftGrade) -> Bool {
  match self {
    ModerateDrift | SevereDrift => true
    _ => false
  }
}

///| Configurable threshold profile for various statistical drift metrics
pub(all) struct ThresholdConfig {
  psi_moderate_threshold : Double // Default 0.10
  psi_severe_threshold : Double // Default 0.25
  tvd_moderate_threshold : Double // Default 0.15
  tvd_severe_threshold : Double // Default 0.30
  missing_rate_diff_threshold : Double // Default 0.05
  ks_alpha_level : Double // Default 0.05
} derive(Debug, Eq)

///| Create default industrial standard MLOps threshold profile
pub fn ThresholdConfig::default() -> ThresholdConfig {
  {
    psi_moderate_threshold: 0.10,
    psi_severe_threshold: 0.25,
    tvd_moderate_threshold: 0.15,
    tvd_severe_threshold: 0.30,
    missing_rate_diff_threshold: 0.05,
    ks_alpha_level: 0.05,
  }
}

///| Create strict threshold profile for safety-critical ML models (finance/medical)
pub fn ThresholdConfig::strict() -> ThresholdConfig {
  {
    psi_moderate_threshold: 0.05,
    psi_severe_threshold: 0.15,
    tvd_moderate_threshold: 0.08,
    tvd_severe_threshold: 0.20,
    missing_rate_diff_threshold: 0.02,
    ks_alpha_level: 0.01,
  }
}
