# Exemplo mínimo: workspace e Application Insights com autenticação Entra e limites de custo padrão.
terraform {
  required_version = ">= 1.15.8, < 2.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 5.14.0, < 6.0"
    }
  }
}

module "monitoring" {
  source = "../.."

  workspace_name            = "ecelaz-example-logs"
  application_insights_name = "ecelaz-example-monitor"
  location                  = "eastus2"
  resource_group_name       = "rg-ecel-example"
  tags                      = { program = "ECEL", lab_id = "EXAMPLE" }
}

output "application_insights_id" {
  description = "ID do componente."
  value       = module.monitoring.application_insights_id
}
