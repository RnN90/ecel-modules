# Exemplo mínimo: rota POST protegida por IAM integrada a uma função existente.
terraform {
  required_version = ">= 1.15.8, < 2.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.73.0, < 7.0"
    }
  }
}

module "api" {
  source = "../.."

  name                    = "ecel-example-api"
  access_log_group_name   = "/aws/apigateway/ecel-example"
  stage_name              = "lab"
  route_key               = "POST /shipment-events"
  function_name           = "ecel-example-ingest"
  function_invoke_arn     = "arn:aws:apigateway:us-east-1:lambda:path/2015-03-31/functions/arn:aws:lambda:us-east-1:000000000000:function:ecel-example-ingest/invocations"
  permission_statement_id = "ApiShipmentPost"
  source_account          = "000000000000"
  throttling_rate_limit   = 5
  throttling_burst_limit  = 10
}

output "route_url" {
  description = "URL da rota protegida."
  value       = module.api.route_url
}
