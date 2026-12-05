# Exemplo mínimo: função Python com permissão de escrita em uma tabela. O ZIP de exemplo é só um placeholder
# versionado para o plan; em um LAB, use o pacote reprodutível da aplicação.
terraform {
  required_version = ">= 1.15.8, < 2.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.73.0, < 7.0"
    }
  }
}

module "function" {
  source = "../.."

  name                           = "ecel-example-ingest"
  role_path                      = "/ecel/example/"
  permissions_boundary_arn       = "arn:aws:iam::000000000000:policy/ecel/example"
  region                         = "us-east-1"
  handler                        = "handlers.ingest"
  package_path                   = "${path.module}/package/handlers.zip"
  timeout_seconds                = 5
  reserved_concurrent_executions = 2
  environment_variables          = { TABLE_NAME = "ecel-example-shipments" }
  policy_statements = [{
    actions  = ["dynamodb:PutItem", "dynamodb:GetItem"]
    resource = "arn:aws:dynamodb:us-east-1:000000000000:table/ecel-example-shipments"
  }]
}

output "function_name" {
  description = "Nome da função."
  value       = module.function.function_name
}
