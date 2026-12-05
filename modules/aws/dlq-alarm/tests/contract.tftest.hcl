# Contrato do módulo com provider mock (plan-only, sem credenciais nem integração cloud).
mock_provider "aws" {}

variables {
  alarm_name = "ecel-test-processing-dlq"
  queue_name = "ecel-test-work-dlq"
}

run "alarm_contract" {
  command = plan
  assert {
    condition     = aws_cloudwatch_metric_alarm.this.metric_name == "ApproximateNumberOfMessagesVisible" && aws_cloudwatch_metric_alarm.this.threshold == 0 && aws_cloudwatch_metric_alarm.this.comparison_operator == "GreaterThanThreshold" && aws_cloudwatch_metric_alarm.this.dimensions.QueueName == "ecel-test-work-dlq"
    error_message = "Alarme dispara com qualquer mensagem visível na DLQ."
  }
  assert {
    condition     = aws_cloudwatch_metric_alarm.this.treat_missing_data == "notBreaching" && aws_cloudwatch_metric_alarm.this.period == 60 && aws_cloudwatch_metric_alarm.this.statistic == "Maximum"
    error_message = "Sem dados não é falha; período padrão de 60 s."
  }
}

run "reject_bad_period" {
  command = plan
  variables {
    period_seconds = 45
  }
  expect_failures = [var.period_seconds]
}

run "example_basic" {
  command = plan
  module {
    source = "./examples/basic"
  }
  assert {
    condition     = module.alarm.alarm_name == "ecel-example-processing-dlq"
    error_message = "O exemplo básico precisa planejar o alarme."
  }
}
