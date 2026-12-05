# Exemplo mínimo: fila de trabalho consumida por uma função com timeout de 5 s.
# Em um LAB, use o source Git do catálogo fixado pelo SHA completo do release (veja o README do módulo).
terraform {
  required_version = ">= 1.15.8, < 2.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.73.0, < 7.0"
    }
  }
}

module "work_queue" {
  source = "../.."

  name                     = "ecel-example-work"
  consumer_timeout_seconds = 5
  tags = {
    program             = "ECEL"
    lab_id              = "EXAMPLE"
    environment         = "example"
    owner               = "example-owner"
    cost_center         = "learning"
    data_classification = "synthetic"
  }
}

output "queue_arn" {
  description = "ARN da fila de trabalho."
  value       = module.work_queue.arn
}

output "dlq_name" {
  description = "Nome da DLQ de processamento."
  value       = module.work_queue.dlq_name
}
