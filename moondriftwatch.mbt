///| Top-level convenience wrapper for quick continuous feature evaluation
pub fn evaluate_continuous(
  feature_name : String,
  reference : Array[Double],
  target : Array[Double]
) -> @metrics.FeatureDriftReport {
  @metrics.evaluate_continuous_feature(
    feature_name,
    reference,
    target,
    @metrics.ThresholdConfig::default()
  )
}

///| Top-level convenience wrapper for quick categorical feature evaluation
pub fn evaluate_categorical(
  feature_name : String,
  reference : Array[String],
  target : Array[String]
) -> @metrics.FeatureDriftReport {
  @metrics.evaluate_categorical_feature(
    feature_name,
    reference,
    target,
    @metrics.ThresholdConfig::default()
  )
}

///| Top-level convenience wrapper to summarize dataset drift and generate markdown report
pub fn monitor_and_report_markdown(
  dataset_name : String,
  reports : Array[@metrics.FeatureDriftReport]
) -> String {
  let summary = @metrics.summarize_dataset_drift(dataset_name, reports)
  @reporter.generate_markdown_report(summary)
}

///| Top-level convenience wrapper to summarize dataset drift and generate JSON report
pub fn monitor_and_report_json(
  dataset_name : String,
  reports : Array[@metrics.FeatureDriftReport]
) -> String {
  let summary = @metrics.summarize_dataset_drift(dataset_name, reports)
  @reporter.generate_json_report(summary)
}
