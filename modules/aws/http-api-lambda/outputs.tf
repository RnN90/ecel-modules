output "api_id" {
  description = "ID da HTTP API."
  value       = aws_apigatewayv2_api.this.id
}

output "execution_arn" {
  description = "Execution ARN da API."
  value       = aws_apigatewayv2_api.this.execution_arn
}

output "route_url" {
  description = "URL da rota no stage."
  value       = "${aws_apigatewayv2_api.this.api_endpoint}/${var.stage_name}${local.route[1]}"
}

output "route_authorization_type" {
  description = "Autorização efetiva da rota (sempre AWS_IAM)."
  value       = aws_apigatewayv2_route.this.authorization_type
}

output "permission_source_account" {
  description = "Conta de origem exigida na permissão de invocação."
  value       = aws_lambda_permission.this.source_account
}
