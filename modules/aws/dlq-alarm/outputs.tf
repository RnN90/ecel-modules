output "alarm_name" {
  description = "Nome do alarme."
  value       = aws_cloudwatch_metric_alarm.this.alarm_name
}

output "alarm_arn" {
  description = "ARN do alarme."
  value       = aws_cloudwatch_metric_alarm.this.arn
}
