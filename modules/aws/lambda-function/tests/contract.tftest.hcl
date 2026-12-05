# Contrato do módulo com provider mock (plan-only, sem credenciais nem integração cloud).
mock_provider "aws" {
  override_during = plan
  mock_resource "aws_cloudwatch_log_group" {
    defaults = { arn = "arn:aws:logs:us-east-1:000000000000:log-group:/aws/lambda/example" }
  }
  mock_resource "aws_iam_role" {
    defaults = { arn = "arn:aws:iam::000000000000:role/ecel/example" }
  }
}

variables {
  name                           = "ecel-test-consume"
  role_path                      = "/ecel/test/"
  permissions_boundary_arn       = "arn:aws:iam::000000000000:policy/ecel/test"
  region                         = "us-east-1"
  handler                        = "handlers.consume"
  package_path                   = "./examples/basic/package/handlers.zip"
  timeout_seconds                = 5
  reserved_concurrent_executions = 2
  environment_variables          = { TABLE_NAME = "t" }
  policy_statements = [
    { actions = ["sqs:ReceiveMessage", "sqs:DeleteMessage"], resource = "arn:aws:sqs:us-east-1:000000000000:q" },
  ]
}

run "function_contract" {
  command = plan
  assert {
    condition     = aws_iam_role.this.permissions_boundary == var.permissions_boundary_arn && aws_iam_role.this.path == "/ecel/test/" && jsondecode(aws_iam_role.this.assume_role_policy).Statement[0].Principal.Service == "lambda.amazonaws.com"
    error_message = "Role com boundary obrigatória, path informado e confiança somente no serviço Lambda."
  }
  assert {
    condition     = aws_lambda_function.this.tracing_config[0].mode == "Active" && aws_lambda_function.this.reserved_concurrent_executions == 2 && aws_lambda_function.this.memory_size == 128 && aws_lambda_function.this.runtime == "python3.13"
    error_message = "Tracing ativo, concorrência reservada e defaults de memória e runtime."
  }
  assert {
    condition     = aws_cloudwatch_log_group.this.name == "/aws/lambda/ecel-test-consume" && aws_cloudwatch_log_group.this.retention_in_days == 7
    error_message = "Log group dedicado com retenção de 7 dias."
  }
}

run "policy_is_least_privilege" {
  command = plan
  assert {
    condition     = alltrue([for s in jsondecode(aws_iam_role_policy.this.policy).Statement : s.Effect == "Allow"]) && length(jsondecode(aws_iam_role_policy.this.policy).Statement) == 3
    error_message = "Somente logs, X-Ray e as permissões declaradas."
  }
  assert {
    condition     = jsondecode(aws_iam_role_policy.this.policy).Statement[0].Resource == "arn:aws:logs:us-east-1:000000000000:log-group:/aws/lambda/example:*" && jsondecode(aws_iam_role_policy.this.policy).Statement[1].Condition.StringEquals["aws:RequestedRegion"] == "us-east-1"
    error_message = "Logs restritos ao próprio log group e X-Ray restrito à região."
  }
  assert {
    condition     = jsondecode(aws_iam_role_policy.this.policy).Statement[2].Resource == "arn:aws:sqs:us-east-1:000000000000:q"
    error_message = "Permissão adicional com recurso explícito."
  }
}

run "reject_wildcard_permission" {
  command = plan
  variables {
    policy_statements = [{ actions = ["sqs:*"], resource = "arn:aws:sqs:us-east-1:000000000000:q" }]
  }
  expect_failures = [var.policy_statements]
}

run "reject_wildcard_resource" {
  command = plan
  variables {
    policy_statements = [{ actions = ["sqs:ReceiveMessage"], resource = "*" }]
  }
  expect_failures = [var.policy_statements]
}

run "reject_missing_boundary" {
  command = plan
  variables {
    permissions_boundary_arn = "unrestricted"
  }
  expect_failures = [var.permissions_boundary_arn]
}

run "example_basic" {
  command = plan
  module {
    source = "./examples/basic"
  }
  assert {
    condition     = module.function.function_name == "ecel-example-ingest"
    error_message = "O exemplo básico precisa planejar a função."
  }
}
