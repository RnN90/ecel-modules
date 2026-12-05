# Exemplo mínimo: Function App Flex privado (sem IP de runner nem Easy Auth), host storage por identidade.
terraform {
  required_version = ">= 1.15.8, < 2.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 5.14.0, < 6.0"
    }
    azapi = {
      source  = "Azure/azapi"
      version = ">= 2.14.0, < 3.0"
    }
  }
}

module "function_app" {
  source = "../.."

  name                                   = "ecelaz-example-fn"
  resource_group_name                    = "rg-ecel-example"
  location                               = "eastus2"
  storage_name                           = "stecelexamplefn"
  subnet_id                              = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/net/providers/Microsoft.Network/virtualNetworks/v/subnets/s"
  application_insights_connection_string = "InstrumentationKey=00000000-0000-0000-0000-000000000000"
  max_instances                          = 1
  app_settings                           = { SHIPMENT_QUEUE = "example-events" }
  tags                                   = { program = "ECEL", lab_id = "EXAMPLE" }
}

output "name" {
  description = "Nome do Function App."
  value       = module.function_app.name
}
