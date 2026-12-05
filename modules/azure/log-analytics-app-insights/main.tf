# Workspace e Application Insights somente com autenticação Entra (local auth desabilitada) e limites de custo.
# A regra "Failure Anomalies" e o action group que o Azure gera para o componente não são gerenciados aqui:
# o consumidor decide no provider (features.application_insights.disable_generated_rule).
resource "azurerm_log_analytics_workspace" "this" {
  name                         = var.workspace_name
  location                     = var.location
  resource_group_name          = var.resource_group_name
  sku                          = "PerGB2018"
  retention_in_days            = var.retention_in_days
  daily_quota_gb               = var.daily_quota_gb
  local_authentication_enabled = false
  tags                         = var.tags
}

resource "azurerm_application_insights" "this" {
  name                         = var.application_insights_name
  location                     = var.location
  resource_group_name          = var.resource_group_name
  workspace_id                 = azurerm_log_analytics_workspace.this.id
  application_type             = "web"
  local_authentication_enabled = false
  daily_data_cap_in_gb         = var.daily_data_cap_in_gb
  tags                         = var.tags
}
