# Exemplo mínimo: eventos CloudEvents de um tipo entregues a uma fila Service Bus, com dead-letter em storage.
terraform {
  required_version = ">= 1.15.8, < 2.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 5.14.0, < 6.0"
    }
  }
}

module "transport" {
  source = "../.."

  name_prefix              = "ecelaz-example"
  location                 = "eastus2"
  resource_group_name      = "rg-ecel-example"
  dead_letter_account_name = "stecelexampledl"
  queue_name               = "example-events"
  subscription_name        = "example-events"
  included_event_types     = ["example.status.updated"]
  tags                     = { program = "ECEL", lab_id = "EXAMPLE" }
}

output "queue_name" {
  description = "Nome da fila."
  value       = module.transport.queue_name
}
