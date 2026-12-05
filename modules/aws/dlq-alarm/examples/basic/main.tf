# Exemplo mínimo: alarme sobre a DLQ de uma fila de trabalho.
terraform {
  required_version = ">= 1.15.8, < 2.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.73.0, < 7.0"
    }
  }
}

module "alarm" {
  source = "../.."

  alarm_name = "ecel-example-processing-dlq"
  queue_name = "ecel-example-work-dlq"
}

output "alarm_name" {
  description = "Nome do alarme."
  value       = module.alarm.alarm_name
}
