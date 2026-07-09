test "generate reports output" {
  let config = @metrics.ThresholdConfig::default()
  let r1 = @metrics.evaluate_continuous_feature(
    "income",
    [50000.0, 60000.0, 70000.0, 80000.0],
    [50000.0, 60000.0, 70000.0, 80000.0],
    config
  )
  let r2 = @metrics.evaluate_categorical_feature(
    "device_os",
    ["iOS", "iOS", "Android", "Android"],
    ["iOS", "Android", "Android", "Android"],
    config
  )
  let summary = @metrics.summarize_dataset_drift("user_profile_v2", [r1, r2])

  let md = generate_markdown_report(summary)
  assert_true(md.length() > 50)

  let js = generate_json_report(summary)
  assert_true(js.length() > 50)

  let html = generate_html_report(summary)
  assert_true(html.length() > 100)
}
