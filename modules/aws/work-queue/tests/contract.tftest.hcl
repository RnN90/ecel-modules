# Contrato do módulo com provider mock (plan-only, sem credenciais nem integração cloud).
# Os três primeiros runs vieram do AWS-001 (terraform/environments/lab/tests/architecture.tftest.hcl) sem alteração
# de variáveis, asserts ou expect_failures.
mock_provider "aws" {
  mock_resource "aws_sqs_queue" {
    override_during = plan
    defaults        = { arn = "arn:aws:sqs:us-east-1:000000000000:example" }
  }
}

run "queue_contract" {
  command = plan
  variables {
    name                     = "queue-contract"
    consumer_timeout_seconds = 20
    tags                     = { program = "ECEL" }
  }
  assert {
    condition     = aws_sqs_queue.work.visibility_timeout_seconds == 120 && aws_sqs_queue.dlq.message_retention_seconds > aws_sqs_queue.work.message_retention_seconds && aws_sqs_queue.work.sqs_managed_sse_enabled && aws_sqs_queue.dlq.sqs_managed_sse_enabled
    error_message = "Falha no contrato da fila de trabalho e DLQ."
  }
  assert {
    condition     = jsondecode(aws_sqs_queue.work.redrive_policy).maxReceiveCount == 5 && jsondecode(aws_sqs_queue_redrive_allow_policy.dlq.redrive_allow_policy).redrivePermission == "byQueue"
    error_message = "Redrive exige limite de tentativas e fila de origem limitada."
  }
}

run "queue_reject_bad_name" {
  command = plan
  variables {
    name = "fila/inválida"
    tags = {}
  }
  expect_failures = [var.name]
}

run "queue_reject_bad_timeout" {
  command = plan
  variables {
    name                     = "timeout-test"
    consumer_timeout_seconds = 0
    tags                     = {}
  }
  expect_failures = [var.consumer_timeout_seconds]
}

# Exemplo documentado no README, executado com o mesmo provider mock.
run "example_basic" {
  command = plan
  module {
    source = "./examples/basic"
  }
  assert {
    condition     = module.work_queue.dlq_name == "ecel-example-work-dlq"
    error_message = "O exemplo deve compor a fila e a DLQ com o sufixo do contrato."
  }
}
