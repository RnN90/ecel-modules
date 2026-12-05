# Contrato do módulo com provider mock (plan-only, sem credenciais nem integração cloud).
mock_provider "azurerm" {
  override_during = plan
  mock_resource "azurerm_log_analytics_workspace" {
    defaults = { id = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-ecel-azure001-lab/providers/Microsoft.OperationalInsights/workspaces/ecelaz001-test-logs" }
  }
}

variables {
  workspace_name            = "ecelaz001-test-logs"
  application_insights_name = "ecelaz001-test-monitor"
  location                  = "eastus2"
  resource_group_name       = "rg-ecel-azure001-lab"
  tags                      = {}
}

run "monitoring_contract" {
  command = plan
  assert {
    condition     = azurerm_log_analytics_workspace.this.local_authentication_enabled == false && azurerm_application_insights.this.local_authentication_enabled == false
    error_message = "Workspace e componente somente com autenticação Entra."
  }
  assert {
    condition     = azurerm_log_analytics_workspace.this.daily_quota_gb == 0.5 && azurerm_log_analytics_workspace.this.retention_in_days == 30 && azurerm_application_insights.this.daily_data_cap_in_gb == 1 && azurerm_log_analytics_workspace.this.sku == "PerGB2018"
    error_message = "Limites de custo e retenção padrão."
  }
  assert {
    condition     = azurerm_application_insights.this.workspace_id == azurerm_log_analytics_workspace.this.id && azurerm_application_insights.this.application_type == "web"
    error_message = "Componente baseado no workspace."
  }
}

run "reject_unbounded_quota" {
  command = plan
  variables {
    daily_quota_gb = -1
  }
  expect_failures = [var.daily_quota_gb]
}

run "example_basic" {
  command = plan
  module {
    source = "./examples/basic"
  }
}
