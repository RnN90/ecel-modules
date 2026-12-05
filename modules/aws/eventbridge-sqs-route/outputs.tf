output "bus_name" {
  description = "Nome do event bus."
  value       = aws_cloudwatch_event_bus.this.name
}

output "bus_arn" {
  description = "ARN do event bus (recurso de `events:PutEvents` do publicador)."
  value       = aws_cloudwatch_event_bus.this.arn
}

output "rule_arn" {
  description = "ARN da regra (condição `aws:SourceArn` das policies das filas)."
  value       = aws_cloudwatch_event_rule.this.arn
}

output "dead_letter_queue_name" {
  description = "Nome da DLQ de entrega."
  value       = aws_sqs_queue.dead_letter.name
}

output "dead_letter_queue_arn" {
  description = "ARN da DLQ de entrega."
  value       = aws_sqs_queue.dead_letter.arn
}

output "maximum_retry_attempts" {
  description = "Tentativas efetivas de entrega no target."
  value       = aws_cloudwatch_event_target.this.retry_policy[0].maximum_retry_attempts
}
