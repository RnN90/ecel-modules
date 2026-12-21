mock_provider "azurerm" {}

variables {
  name                = "apim-ecel-test-01"
  resource_group_name = "rg-test"
  location            = "eastus2"
  publisher_name      = "ECEL Test"
  publisher_email     = "test@example.invalid"
}

run "defaults_and_secure_baseline" {
  command = plan

  assert {
    condition     = azurerm_api_management.this.sku_name == "StandardV2_1"
    error_message = "SKU padrão deve ser StandardV2_1."
  }

  assert {
    condition     = azurerm_api_management.this.virtual_network_type == "None"
    error_message = "Sem subnet_id, virtual_network_type deve ser None."
  }

  assert {
    condition     = azurerm_api_management.this.security[0].frontend_tls10_enabled == false && azurerm_api_management.this.security[0].backend_tls10_enabled == false
    error_message = "TLS legado deve permanecer desabilitado."
  }

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.this) == 0
    error_message = "Diagnostics deve ser opt-in."
  }
}

run "outbound_vnet_and_diagnostics" {
  command = plan

  variables {
    subnet_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/virtualNetworks/vnet/subnets/snet-apim"
    diagnostic_settings = {
      enabled                    = true
      log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.OperationalInsights/workspaces/law"
    }
  }

  assert {
    condition     = azurerm_api_management.this.virtual_network_type == "External"
    error_message = "Com subnet_id, virtual_network_type deve ser External."
  }

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.this) == 1
    error_message = "Diagnostic setting deve ser criado quando enabled = true."
  }
}

run "reject_non_standard_v2_sku" {
  command = plan

  variables {
    sku_name = "Consumption_0"
  }

  expect_failures = [var.sku_name]
}

run "reject_user_assigned_without_ids" {
  command = plan

  variables {
    identity = {
      type = "UserAssigned"
    }
  }

  expect_failures = [var.identity]
}
