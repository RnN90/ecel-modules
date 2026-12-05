# Contrato do módulo com provider mock (plan-only, sem credenciais nem integração cloud).
mock_provider "aws" {}

run "table_contract" {
  command = plan
  variables {
    name      = "ecel-test-shipments"
    hash_key  = { name = "pk", type = "S" }
    range_key = { name = "sk", type = "S" }
  }
  assert {
    condition     = aws_dynamodb_table.this.billing_mode == "PAY_PER_REQUEST" && aws_dynamodb_table.this.hash_key == "pk" && aws_dynamodb_table.this.range_key == "sk" && length(aws_dynamodb_table.this.attribute) == 2
    error_message = "Tabela on-demand com partition e sort key declaradas."
  }
}

run "hash_key_only" {
  command = plan
  variables {
    name     = "ecel-test-items"
    hash_key = { name = "id", type = "S" }
  }
  assert {
    condition     = aws_dynamodb_table.this.range_key == null && length(aws_dynamodb_table.this.attribute) == 1
    error_message = "Sem sort key quando não informada."
  }
}

run "reject_bad_key_type" {
  command = plan
  variables {
    name     = "ecel-test-items"
    hash_key = { name = "id", type = "BOOL" }
  }
  expect_failures = [var.hash_key]
}

run "example_basic" {
  command = plan
  module {
    source = "./examples/basic"
  }
  assert {
    condition     = module.table.name == "ecel-example-shipments"
    error_message = "O exemplo básico precisa planejar a tabela."
  }
}
