# Exemplo mínimo: eventos de status roteados para uma fila existente, com DLQ de entrega própria.
terraform {
  required_version = ">= 1.15.8, < 2.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.73.0, < 7.0"
    }
  }
}

module "events" {
  source = "../.."

  bus_name               = "ecel-example-events"
  rule_name              = "ecel-example-updates"
  event_sources          = ["ecel.logistics"]
  detail_types           = ["shipment.status.updated"]
  dead_letter_queue_name = "ecel-example-delivery-dlq"
  target_queue = {
    url = "https://sqs.us-east-1.amazonaws.com/000000000000/ecel-example-work"
    arn = "arn:aws:sqs:us-east-1:000000000000:ecel-example-work"
  }
}

output "dead_letter_queue_name" {
  description = "Nome da DLQ de entrega."
  value       = module.events.dead_letter_queue_name
}
