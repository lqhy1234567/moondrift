///| Generate structured JSON report from dataset drift summary
pub fn generate_json_report(
  summary : @metrics.DatasetDriftSummary
) -> String {
  let mut buf = "{\n"
  buf = buf + "  \"dataset_name\": \"" + escape_json_string(summary.dataset_name) + "\",\n"
  buf = buf + "  \"overall_grade\": \"" + summary.overall_grade.to_string() + "\",\n"
  buf = buf + "  \"recommendation\": \"" + escape_json_string(summary.recommendation) + "\",\n"
  buf = buf + "  \"summary_counts\": {\n"
  buf = buf + "    \"total_features\": " + summary.total_features.to_string() + ",\n"
  buf = buf + "    \"severe\": " + summary.severe_count.to_string() + ",\n"
  buf = buf + "    \"moderate\": " + summary.moderate_count.to_string() + ",\n"
  buf = buf + "    \"slight\": " + summary.slight_count.to_string() + ",\n"
  buf = buf + "    \"stable\": " + summary.no_drift_count.to_string() + "\n"
  buf = buf + "  },\n"
  buf = buf + "  \"features\": [\n"

  let n = summary.features.length()
  for i = 0; i < n; i = i + 1 {
    let f = summary.features[i]
    let ks_str = if f.ks_significant { "true" } else { "false" }
    buf = buf + "    {\n"
    buf = buf + "      \"feature_name\": \"" + escape_json_string(f.feature_name) + "\",\n"
    buf = buf + "      \"feature_type\": \"" + f.feature_type.to_string() + "\",\n"
    buf = buf + "      \"primary_metric\": \"" + f.primary_metric_name + "\",\n"
    buf = buf + "      \"primary_score\": " + f.primary_score.to_string() + ",\n"
    buf = buf + "      \"drift_grade\": \"" + f.grade.to_string() + "\",\n"
    buf = buf + "      \"ks_significant\": " + ks_str + ",\n"
    buf = buf + "      \"missing_rate_diff\": " + f.missing_rate_diff.to_string() + ",\n"
    buf = buf + "      \"alert_message\": \"" + escape_json_string(f.alert_message) + "\",\n"
    buf = buf + "      \"diagnostic_details\": \"" + escape_json_string(f.diagnostic_details) + "\"\n"
    if i < n - 1 {
      buf = buf + "    },\n"
    } else {
      buf = buf + "    }\n"
    }
  }

  buf = buf + "  ]\n"
  buf = buf + "}\n"
  buf
}

///| Escape special characters for valid JSON strings
fn escape_json_string(s : String) -> String {
  let mut res = ""
  for c in s {
    if c == '"' {
      res = res + "\\\""
    } else if c == '\\' {
      res = res + "\\\\"
    } else {
      res = res + c.to_string()
    }
  }
  res
}
