# Contrato do módulo com provider mock (plan-only, sem credenciais nem integração cloud).
mock_provider "aws" {
  override_during = plan
  mock_resource "aws_apigatewayv2_api" {
    defaults = {
      id            = "a1b2c3"
      execution_arn = "arn:aws:execute-api:us-east-1:000000000000:a1b2c3"
      api_endpoint  = "https://a1b2c3.execute-api.us-east-1.amazonaws.com"
    }
  }
  mock_resource "aws_cloudwatch_log_group" {
    defaults = { arn = "arn:aws:logs:us-east-1:000000000000:log-group:/aws/apigateway/test" }
  }
}

variables {
  name                    = "ecel-test-api"
  access_log_group_name   = "/aws/apigateway/ecel-test"
  stage_name              = "lab"
  route_key               = "POST /shipment-events"
  function_name           = "ecel-test-ingest"
  function_invoke_arn     = "arn:aws:apigateway:us-east-1:lambda:path/2015-03-31/functions/arn:aws:lambda:us-east-1:000000000000:function:ecel-test-ingest/invocations"
  permission_statement_id = "ApiShipmentPost"
  source_account          = "000000000000"
  throttling_rate_limit   = 5
  throttling_burst_limit  = 10
}

run "api_contract" {
  command = plan
  assert {
    condition     = aws_apigatewayv2_route.this.authorization_type == "AWS_IAM" && output.route_authorization_type == "AWS_IAM"
    error_message = "A rota exige IAM."
  }
  assert {
    condition     = aws_lambda_permission.this.source_account == "000000000000" && aws_lambda_permission.this.source_arn == "arn:aws:execute-api:us-east-1:000000000000:a1b2c3/lab/POST/shipment-events" && aws_lambda_permission.this.principal == "apigateway.amazonaws.com"
    error_message = "Invocação restrita à rota, ao stage e à conta."
  }
  assert {
    condition     = aws_apigatewayv2_stage.this.default_route_settings[0].throttling_rate_limit == 5 && aws_apigatewayv2_stage.this.default_route_settings[0].throttling_burst_limit == 10 && aws_cloudwatch_log_group.this.retention_in_days == 7
    error_message = "Throttling e retenção dos access logs."
  }
  assert {
    condition     = output.route_url == "https://a1b2c3.execute-api.us-east-1.amazonaws.com/lab/shipment-events"
    error_message = "URL da rota no stage."
  }
}

run "no_cors_by_default" {
  command = plan
  assert {
    condition     = length(aws_apigatewayv2_api.this.cors_configuration) == 0
    error_message = "Sem a entrada cors, a API não muda."
  }
}

run "exact_cors" {
  command = plan
  variables {
    cors = {
      allow_origins = ["https://d111111abcdef8.cloudfront.net"]
      allow_methods = ["GET", "POST"]
      allow_headers = ["authorization", "content-type"]
    }
  }
  assert {
    condition     = aws_apigatewayv2_api.this.cors_configuration[0].allow_origins == toset(["https://d111111abcdef8.cloudfront.net"]) && aws_apigatewayv2_api.this.cors_configuration[0].allow_credentials == false && aws_apigatewayv2_api.this.cors_configuration[0].max_age == 300
    error_message = "CORS restrito à origem informada e sem credenciais."
  }
  assert {
    condition     = aws_apigatewayv2_route.this.authorization_type == "AWS_IAM"
    error_message = "CORS não altera a autorização da rota."
  }
}

run "reject_cors_wildcard_origin" {
  command = plan
  variables {
    cors = { allow_origins = ["*"], allow_methods = ["GET"], allow_headers = ["authorization"] }
  }
  expect_failures = [var.cors]
}

run "reject_cors_wildcard_subdomain_origin" {
  command = plan
  variables {
    cors = { allow_origins = ["https://*.cloudfront.net"], allow_methods = ["GET"], allow_headers = ["authorization"] }
  }
  expect_failures = [var.cors]
}

run "reject_cors_http_origin" {
  command = plan
  variables {
    cors = { allow_origins = ["http://app.example.com"], allow_methods = ["GET"], allow_headers = ["authorization"] }
  }
  expect_failures = [var.cors]
}

run "reject_cors_malformed_origin" {
  command = plan
  variables {
    cors = { allow_origins = ["https://.."], allow_methods = ["GET"], allow_headers = ["authorization"] }
  }
  expect_failures = [var.cors]
}

run "reject_cors_origin_with_path" {
  command = plan
  variables {
    cors = { allow_origins = ["https://app.example.com/"], allow_methods = ["GET"], allow_headers = ["authorization"] }
  }
  expect_failures = [var.cors]
}

run "reject_cors_one_invalid_origin_among_valid" {
  command = plan
  variables {
    cors = { allow_origins = ["https://app.example.com", "https://*"], allow_methods = ["GET"], allow_headers = ["authorization"] }
  }
  expect_failures = [var.cors]
}

run "reject_cors_empty_origins" {
  command = plan
  variables {
    cors = { allow_origins = [], allow_methods = ["GET"], allow_headers = ["authorization"] }
  }
  expect_failures = [var.cors]
}

run "reject_cors_wildcard_method" {
  command = plan
  variables {
    cors = { allow_origins = ["https://app.example.com"], allow_methods = ["*"], allow_headers = ["authorization"] }
  }
  expect_failures = [var.cors]
}

run "reject_cors_any_method" {
  command = plan
  variables {
    cors = { allow_origins = ["https://app.example.com"], allow_methods = ["GET", "ANY"], allow_headers = ["authorization"] }
  }
  expect_failures = [var.cors]
}

run "reject_cors_wildcard_headers" {
  command = plan
  variables {
    cors = { allow_origins = ["https://app.example.com"], allow_methods = ["GET"], allow_headers = ["*"] }
  }
  expect_failures = [var.cors]
}

run "reject_cors_partial_wildcard_header" {
  command = plan
  variables {
    cors = { allow_origins = ["https://app.example.com"], allow_methods = ["GET"], allow_headers = ["x-*"] }
  }
  expect_failures = [var.cors]
}

run "reject_cors_max_age_out_of_range" {
  command = plan
  variables {
    cors = { allow_origins = ["https://app.example.com"], allow_methods = ["GET"], allow_headers = ["authorization"], max_age_seconds = 86401 }
  }
  expect_failures = [var.cors]
}

run "reject_any_route" {
  command = plan
  variables {
    route_key = "ANY /{proxy+}"
  }
  expect_failures = [var.route_key]
}

run "reject_unthrottled_stage" {
  command = plan
  variables {
    throttling_rate_limit = 0
  }
  expect_failures = [var.throttling_rate_limit]
}

run "example_basic" {
  command = plan
  module {
    source = "./examples/basic"
  }
  assert {
    condition     = endswith(module.api.route_url, "/lab/shipment-events")
    error_message = "O exemplo básico precisa planejar a rota."
  }
}
