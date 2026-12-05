# Contrato do módulo com provider mock (plan-only, sem credenciais nem integração cloud).
mock_provider "azurerm" {
  override_during = plan
}

variables {
  name_prefix         = "ecelaz001-test"
  location            = "eastus2"
  resource_group_name = "rg-ecel-azure001-lab"
  publisher_name      = "ECEL"
  publisher_email     = "owner@example.invalid"
  backend_url         = "https://fn.example.invalid/api"
  policy_xml          = "<policies><inbound><base /></inbound></policies>"
  tags                = {}
  api = {
    name         = "logistics"
    display_name = "Enterprise Serverless Logistics"
    path         = "logistics"
  }
  operation = {
    id           = "submit-shipment-event"
    display_name = "Submit shipment event"
    method       = "POST"
    url_template = "/shipments/events"
  }
}

run "apim_contract" {
  command = plan
  assert {
    condition     = azurerm_api_management.this.sku_name == "Consumption_0" && azurerm_api_management.this.identity[0].type == "SystemAssigned"
    error_message = "APIM Consumption com identidade gerenciada."
  }
  assert {
    condition     = azurerm_api_management_api.this.protocols == toset(["https"]) && azurerm_api_management_api.this.subscription_required == false && azurerm_api_management_api.this.service_url == "https://fn.example.invalid/api"
    error_message = "API somente HTTPS; acesso controlado pela policy."
  }
  assert {
    condition     = azurerm_api_management_api_policy.this.xml_content == var.policy_xml && azurerm_api_management_api_operation.this.method == "POST"
    error_message = "Policy e operação conforme os inputs."
  }
}

run "reject_plain_http_backend" {
  command = plan
  variables {
    backend_url = "http://fn.example.invalid/api"
  }
  expect_failures = [var.backend_url]
}

run "example_basic" {
  command = plan
  module {
    source = "./examples/basic"
  }
}
