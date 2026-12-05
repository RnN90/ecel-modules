output "function_name" {
  description = "Nome da função."
  value       = aws_lambda_function.this.function_name
}

output "arn" {
  description = "ARN da função."
  value       = aws_lambda_function.this.arn
}

output "invoke_arn" {
  description = "ARN de invocação para integrações do API Gateway."
  value       = aws_lambda_function.this.invoke_arn
}

output "role_arn" {
  description = "ARN da role de execução."
  value       = aws_iam_role.this.arn
}

output "log_group_name" {
  description = "Nome do log group da função."
  value       = aws_cloudwatch_log_group.this.name
}

output "log_retention_days" {
  description = "Retenção efetiva do log group, em dias."
  value       = aws_cloudwatch_log_group.this.retention_in_days
}
