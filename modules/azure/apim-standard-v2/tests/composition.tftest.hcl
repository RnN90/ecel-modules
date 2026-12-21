mock_provider "azurerm" {
  mock_resource "azurerm_subnet" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-apim-v2-enterprise/providers/Microsoft.Network/virtualNetworks/vnet-apim-enterprise/subnets/snet-apim-outbound"
    }
  }

  mock_resource "azurerm_network_security_group" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-apim-v2-enterprise/providers/Microsoft.Network/networkSecurityGroups/nsg-apim-enterprise"
    }
  }

  mock_resource "azurerm_log_analytics_workspace" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-apim-v2-enterprise/providers/Microsoft.OperationalInsights/workspaces/law-apim-enterprise"
    }
  }

  mock_resource "azurerm_api_management" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-apim-v2-enterprise/providers/Microsoft.ApiManagement/service/apim-ecel-ent-01"
    }
  }
}

run "enterprise_example_composition" {
  command = apply

  module {
    source = "./examples/enterprise"
  }

  assert {
    condition     = module.apim.virtual_network_type == "External"
    error_message = "Composição enterprise deve configurar Outbound VNet Integration (External)."
  }
}
