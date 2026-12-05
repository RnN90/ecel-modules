run "valid_contract" {
  command = plan
  assert {
    condition     = var.label == "synthetic"
    error_message = "Fixture contract changed."
  }
}
run "invalid_contract" {
  command = plan
  variables { label = "production" }
  expect_failures = [var.label]
}
