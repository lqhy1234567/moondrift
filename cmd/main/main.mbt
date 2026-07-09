///|
/// MoonDriftWatch CLI Entry Point and Simulation Demonstration
fn main {
  println("=========================================================")
  println("🚀 MoonDriftWatch v0.1.0 - ML Data Drift Monitoring Suite")
  println("=========================================================\n")

  let config = @metrics.ThresholdConfig::default()

  // 1. Continuous feature: Age (Stable)
  let ref_age : Array[Double] = [22.0, 25.0, 28.0, 31.0, 34.0, 37.0, 40.0, 45.0, 50.0, 55.0]
  let tgt_age : Array[Double] = [23.0, 25.0, 29.0, 32.0, 34.0, 38.0, 41.0, 44.0, 51.0, 54.0]
  let r_age = @metrics.evaluate_continuous_feature("user_age", ref_age, tgt_age, config)

  // 2. Continuous feature: Transaction Amount (Severe Drift / Inflation Shift)
  let ref_amt : Array[Double] = [10.5, 15.0, 20.0, 25.5, 30.0, 40.0, 50.0, 60.0, 75.0, 100.0]
  let tgt_amt : Array[Double] = [150.0, 180.0, 220.0, 250.0, 300.0, 450.0, 500.0, 650.0, 800.0, 950.0]
  let r_amt = @metrics.evaluate_continuous_feature("transaction_amount", ref_amt, tgt_amt, config)

  // 3. Categorical feature: Payment Method (Moderate Shift)
  let ref_pay : Array[String] = ["CreditCard", "CreditCard", "DebitCard", "DebitCard", "PayPal", "PayPal"]
  let tgt_pay : Array[String] = ["Crypto", "Crypto", "Crypto", "CreditCard", "DebitCard", "PayPal"]
  let r_pay = @metrics.evaluate_categorical_feature("payment_method", ref_pay, tgt_pay, config)

  // Summarize dataset drift
  let summary = @metrics.summarize_dataset_drift("fraud_detection_v2.4", [r_age, r_amt, r_pay])

  // Generate Reports
  let md_report = @reporter.generate_markdown_report(summary)
  let json_report = @reporter.generate_json_report(summary)

  println("📊 SUMMARY EVALUATION")
  println("---------------------------------------------------------")
  println("Dataset Name      : " + summary.dataset_name)
  println("Overall Status    : " + summary.overall_grade.to_string())
  println("Severe Features   : " + summary.severe_count.to_string())
  println("Moderate Features : " + summary.moderate_count.to_string())
  println("Stable Features   : " + summary.no_drift_count.to_string())
  println("Recommendation    : " + summary.recommendation)
  println("---------------------------------------------------------\n")

  println("📝 GENERATED MARKDOWN REPORT PREVIEW:")
  println(md_report)

  println("\n🔧 GENERATED JSON REPORT SNIPPET:")
  println(json_report)
}
