output "name" {
  description = "Nome da tabela."
  value       = aws_dynamodb_table.this.name
}

output "arn" {
  description = "ARN da tabela (recurso das permissões de item)."
  value       = aws_dynamodb_table.this.arn
}

output "index_arns" {
  description = "ARN de cada índice secundário global, por nome (recurso das permissões de Query)."
  value       = { for name in keys(var.global_secondary_indexes) : name => "${aws_dynamodb_table.this.arn}/index/${name}" }
}

output "billing_mode" {
  description = "Modo de cobrança efetivo (sempre PAY_PER_REQUEST)."
  value       = aws_dynamodb_table.this.billing_mode
}
