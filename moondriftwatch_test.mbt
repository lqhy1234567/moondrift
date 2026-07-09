test "root facade monitor and report" {
  let r1 = evaluate_continuous("age", [20.0, 30.0, 40.0], [20.0, 30.0, 40.0])
  let r2 = evaluate_categorical("status", ["active", "active"], ["churned", "churned"])
  let md = monitor_and_report_markdown("prod_model", [r1, r2])
  assert_true(md.length() > 50)
  let js = monitor_and_report_json("prod_model", [r1, r2])
  assert_true(js.length() > 50)
}
