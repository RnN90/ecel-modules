locals {
  route = split(" ", var.route_key)
}

resource "aws_cloudwatch_log_group" "this" {
  name              = var.access_log_group_name
  retention_in_days = var.log_retention_days
  tags              = var.tags
}

resource "aws_apigatewayv2_api" "this" {
  name          = var.name
  protocol_type = "HTTP"
  tags          = var.tags
  # CORS libera a leitura pelo navegador; a autorização continua sendo o AWS_IAM de cada rota.
  dynamic "cors_configuration" {
    for_each = var.cors[*]
    content {
      allow_origins     = cors_configuration.value.allow_origins
      allow_methods     = cors_configuration.value.allow_methods
      allow_headers     = cors_configuration.value.allow_headers
      max_age           = cors_configuration.value.max_age_seconds
      allow_credentials = false
    }
  }
}

resource "aws_apigatewayv2_integration" "this" {
  api_id                 = aws_apigatewayv2_api.this.id
  integration_type       = "AWS_PROXY"
  integration_uri        = var.function_invoke_arn
  payload_format_version = "2.0"
}

# A rota sempre exige SigV4 (AWS_IAM); não há rota anônima neste contrato.
resource "aws_apigatewayv2_route" "this" {
  api_id             = aws_apigatewayv2_api.this.id
  route_key          = var.route_key
  authorization_type = "AWS_IAM"
  target             = "integrations/${aws_apigatewayv2_integration.this.id}"
}

resource "aws_apigatewayv2_stage" "this" {
  api_id      = aws_apigatewayv2_api.this.id
  name        = var.stage_name
  auto_deploy = true
  tags        = var.tags
  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.this.arn
    format = jsonencode({
      requestId = "$context.requestId"
      status    = "$context.status"
      route     = "$context.routeKey"
    })
  }
  default_route_settings {
    throttling_rate_limit  = var.throttling_rate_limit
    throttling_burst_limit = var.throttling_burst_limit
  }
}

# Invocação permitida somente a esta rota, neste stage, a partir da conta informada.
resource "aws_lambda_permission" "this" {
  statement_id   = var.permission_statement_id
  action         = "lambda:InvokeFunction"
  function_name  = var.function_name
  principal      = "apigateway.amazonaws.com"
  source_arn     = "${aws_apigatewayv2_api.this.execution_arn}/${var.stage_name}/${local.route[0]}${local.route[1]}"
  source_account = var.source_account
}
