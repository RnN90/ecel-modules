# Exemplo mínimo: conta serverless restrita a uma subnet, com database, container e roles de dados.
terraform {
  required_version = ">= 1.15.8, < 2.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 5.14.0, < 6.0"
    }
  }
}

module "store" {
  source = "../.."

  account_name        = "ecelaz-example-db"
  resource_group_name = "rg-ecel-example"
  location            = "eastus2"
  subnet_id           = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/net/providers/Microsoft.Network/virtualNetworks/v/subnets/s"
  database_name       = "example"
  container_name      = "items"
  partition_key_path  = "/item_id"
  writer_role_name    = "ecelaz-example-db-item-writer"
  tags                = { program = "ECEL", lab_id = "EXAMPLE" }
}

output "container" {
  description = "Nome do container."
  value       = module.store.container
}
