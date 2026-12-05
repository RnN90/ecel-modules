# Contrato do módulo com provider mock (plan-only, sem credenciais nem integração cloud).
mock_provider "aws" {
  override_during = plan
  mock_resource "aws_cloudwatch_event_rule" {
    defaults = { arn = "arn:aws:events:us-east-1:000000000000:rule/test/updates" }
  }
  mock_resource "aws_sqs_queue" {
    defaults = {
      id  = "https://sqs.us-east-1.amazonaws.com/000000000000/ecel-test-delivery-dlq"
      arn = "arn:aws:sqs:us-east-1:000000000000:ecel-test-delivery-dlq"
    }
  }
}

variables {
  bus_name               = "ecel-test-events"
  rule_name              = "ecel-test-updates"
  event_sources          = ["ecel.logistics"]
  detail_types           = ["shipment.status.updated"]
  dead_letter_queue_name = "ecel-test-delivery-dlq"
  target_queue = {
    url = "https://sqs.us-east-1.amazonaws.com/000000000000/ecel-test-work"
    arn = "arn:aws:sqs:us-east-1:000000000000:ecel-test-work"
  }
}

run "route_contract" {
  command = plan
  assert {
    condition     = aws_cloudwatch_event_target.this.retry_policy[0].maximum_retry_attempts == 5 && aws_cloudwatch_event_target.this.retry_policy[0].maximum_event_age_in_seconds == 3600 && aws_cloudwatch_event_target.this.dead_letter_config[0].arn == "arn:aws:sqs:us-east-1:000000000000:ecel-test-delivery-dlq"
    error_message = "Retry limitado e DLQ de entrega própria."
  }
  assert {
    condition     = aws_sqs_queue.dead_letter.sqs_managed_sse_enabled && aws_sqs_queue.dead_letter.message_retention_seconds == 345600
    error_message = "DLQ de entrega com SSE e retenção de 4 dias."
  }
  assert {
    condition     = jsondecode(aws_cloudwatch_event_rule.this.event_pattern).source == ["ecel.logistics"] && jsondecode(aws_cloudwatch_event_rule.this.event_pattern)["detail-type"] == ["shipment.status.updated"]
    error_message = "Regra restrita a origem e detail-type."
  }
}

run "queue_policies_are_scoped_to_the_rule" {
  command = plan
  assert {
    condition = alltrue([
      for key, policy in aws_sqs_queue_policy.this :
      jsondecode(policy.policy).Statement[0].Principal.Service == "events.amazonaws.com" &&
      jsondecode(policy.policy).Statement[0].Action == "sqs:SendMessage" &&
      jsondecode(policy.policy).Statement[0].Condition.ArnEquals["aws:SourceArn"] == "arn:aws:events:us-east-1:000000000000:rule/test/updates"
    ]) && toset(keys(aws_sqs_queue_policy.this)) == toset(["target", "dead_letter"])
    error_message = "SendMessage somente pelo EventBridge a partir da regra, no destino e na DLQ."
  }
  assert {
    condition     = jsondecode(aws_sqs_queue_policy.this["target"].policy).Statement[0].Resource == "arn:aws:sqs:us-east-1:000000000000:ecel-test-work"
    error_message = "Policy do destino restrita à fila informada."
  }
}

run "reject_unfiltered_rule" {
  command = plan
  variables {
    event_sources = []
  }
  expect_failures = [var.event_sources]
}

run "example_basic" {
  command = plan
  module {
    source = "./examples/basic"
  }
  assert {
    condition     = module.events.dead_letter_queue_name == "ecel-example-delivery-dlq"
    error_message = "O exemplo básico precisa planejar a rota."
  }
}
