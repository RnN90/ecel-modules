# Exemplo mínimo: API HTTPS no APIM Consumption com uma operação e policy fornecida pelo consumidor.
terraform {
  required_version = ">= 1.15.8, < 2.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 5.14.0, < 6.0"
    }
  }
}

module "api" {
  source = "../.."

  name_prefix         = "ecelaz-example"
  location            = "eastus2"
  resource_group_name = "rg-ecel-example"
  publisher_name      = "ECEL"
  publisher_email     = "owner@example.invalid"
  backend_url         = "https://ecelaz-example-fn.azurewebsites.net/api"
  policy_xml          = "<policies><inbound><base /></inbound><backend><base /></backend><outbound><base /></outbound><on-error><base /></on-error></policies>"
  tags                = { program = "ECEL", lab_id = "EXAMPLE" }
  api = {
    name         = "example"
    display_name = "Example API"
    path         = "example"
  }
  operation = {
    id           = "submit-example"
    display_name = "Submit example"
    method       = "POST"
    url_template = "/items"
  }
}

output "gateway_url" {
  description = "URL do gateway."
  value       = module.api.gateway_url
}
