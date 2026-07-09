///| Generate Markdown report from dataset drift summary
pub fn generate_markdown_report(
  summary : @metrics.DatasetDriftSummary
) -> String {
  let mut buf = "# 🚀 MoonDriftWatch Data Drift Monitoring Report\n\n"
  buf = buf + "## 📊 Executive Summary\n\n"
  buf = buf + "- **Dataset / Model**: `" + summary.dataset_name + "`\n"
  buf = buf + "- **Overall Health Status**: **" +
    summary.overall_grade.to_string() + "**\n"
  buf = buf + "- **Total Features Monitored**: " +
    summary.total_features.to_string() + "\n"
  buf = buf + "  - 🔴 **Severe Drift**: " + summary.severe_count.to_string() +
    "\n"
  buf = buf + "  - 🟠 **Moderate Drift**: " +
    summary.moderate_count.to_string() + "\n"
  buf = buf + "  - 🟡 **Slight Drift**: " + summary.slight_count.to_string() +
    "\n"
  buf = buf + "  - 🟢 **No Drift (Stable)**: " +
    summary.no_drift_count.to_string() + "\n\n"

  buf = buf + "### 💡 Recommendation\n"
  buf = buf + "> " + summary.recommendation + "\n\n"

  buf = buf + "## 📋 Feature-Level Evaluation Details\n\n"
  buf = buf +
    "| Feature Name | Type | Primary Metric | Score | Drift Grade | KS Alert | Missing Shift | Diagnostic Notes |\n"
  buf = buf +
    "| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |\n"

  for f in summary.features {
    let badge = match f.grade {
      SevereDrift => "🔴 Severe"
      ModerateDrift => "🟠 Moderate"
      SlightDrift => "🟡 Slight"
      NoDrift => "🟢 Stable"
    }
    let ks_str = if f.ks_significant { "⚠️ Yes" } else { "No" }
    let score_str = format_double_approx(f.primary_score)
    let miss_str = format_double_approx(f.missing_rate_diff)

    buf = buf + "| **`" + f.feature_name + "`** | " +
      f.feature_type.to_string() + " | " + f.primary_metric_name + " | " +
      score_str + " | " + badge + " | " + ks_str + " | " + miss_str + " | " +
      f.diagnostic_details + " |\n"
  }

  buf = buf + "\n---\n*Report generated automatically by MoonDriftWatch (OSC 2026 MLOps Suite)*\n"
  buf
}

///| Helper to format double approximately to 4 decimal places for display
fn format_double_approx(val : Double) -> String {
  let scaled = (val * 10000.0).to_int().to_double() / 10000.0
  scaled.to_string()
}
