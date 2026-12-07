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
    condition     = aws_dynamodb_table.this.billing_mode == "PAY_PER_REQUEST" && aws_dynamodb_table.this.hash_key == "pk" && aws_dynamodb_table.this.range_key == "sk" && length(aws_dynamodb_table.this.attribute) == 2 && length(aws_dynamodb_table.this.global_secondary_index) == 0 && output.index_arns == {}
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

# Índice esparso que reutiliza a partition key da tabela como sort key, sem redeclarar o atributo.
run "index_contract" {
  command = plan
  variables {
    name      = "ecel-test-shipments"
    hash_key  = { name = "pk", type = "S" }
    range_key = { name = "sk", type = "S" }
    global_secondary_indexes = {
      by-id = {
        hash_key           = { name = "list_pk", type = "S" }
        range_key          = { name = "pk", type = "S" }
        projection_type    = "INCLUDE"
        non_key_attributes = ["status", "sequence"]
      }
    }
  }
  assert {
    condition     = { for a in aws_dynamodb_table.this.attribute : a.name => a.type } == { pk = "S", sk = "S", list_pk = "S" } && length(aws_dynamodb_table.this.attribute) == 3
    error_message = "Somente os atributos de chave, sem repetição."
  }
  assert {
    condition = alltrue([
      for index in aws_dynamodb_table.this.global_secondary_index : index.name == "by-id" && index.projection_type == "INCLUDE" &&
      toset(index.non_key_attributes) == toset(["status", "sequence"]) &&
      [for key in index.key_schema : "${key.key_type}:${key.attribute_name}"] == ["HASH:list_pk", "RANGE:pk"]
    ]) && length(aws_dynamodb_table.this.global_secondary_index) == 1
    error_message = "Chaves e projeção do índice declarado."
  }
  assert {
    condition     = keys(output.index_arns) == ["by-id"]
    error_message = "ARN por índice."
  }
}

run "indexes_share_attribute_and_default_projection" {
  command = plan
  variables {
    name     = "ecel-test-items"
    hash_key = { name = "id", type = "S" }
    global_secondary_indexes = {
      by-owner      = { hash_key = { name = "owner", type = "S" } }
      by-owner-date = { hash_key = { name = "owner", type = "S" }, range_key = { name = "day", type = "N" }, projection_type = "ALL" }
    }
  }
  assert {
    condition     = length(aws_dynamodb_table.this.attribute) == 3 && { for i in aws_dynamodb_table.this.global_secondary_index : i.name => i.projection_type } == { by-owner = "KEYS_ONLY", by-owner-date = "ALL" }
    error_message = "Atributo compartilhado declarado uma vez e projeção mínima por padrão."
  }
}

run "reject_bad_index_key_type" {
  command = plan
  variables {
    name                     = "ecel-test-items"
    hash_key                 = { name = "id", type = "S" }
    global_secondary_indexes = { by-flag = { hash_key = { name = "flag", type = "BOOL" } } }
  }
  expect_failures = [var.global_secondary_indexes]
}

run "reject_conflicting_key_type" {
  command = plan
  variables {
    name                     = "ecel-test-items"
    hash_key                 = { name = "id", type = "S" }
    global_secondary_indexes = { by-id = { hash_key = { name = "group", type = "S" }, range_key = { name = "id", type = "N" } } }
  }
  expect_failures = [aws_dynamodb_table.this]
}

run "reject_repeated_index_key" {
  command = plan
  variables {
    name                     = "ecel-test-items"
    hash_key                 = { name = "id", type = "S" }
    global_secondary_indexes = { by-id = { hash_key = { name = "id", type = "S" }, range_key = { name = "id", type = "S" } } }
  }
  expect_failures = [var.global_secondary_indexes]
}

run "reject_include_without_attributes" {
  command = plan
  variables {
    name                     = "ecel-test-items"
    hash_key                 = { name = "id", type = "S" }
    global_secondary_indexes = { by-group = { hash_key = { name = "group", type = "S" }, projection_type = "INCLUDE" } }
  }
  expect_failures = [var.global_secondary_indexes]
}

run "reject_attributes_without_include" {
  command = plan
  variables {
    name                     = "ecel-test-items"
    hash_key                 = { name = "id", type = "S" }
    global_secondary_indexes = { by-group = { hash_key = { name = "group", type = "S" }, non_key_attributes = ["status"] } }
  }
  expect_failures = [var.global_secondary_indexes]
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
