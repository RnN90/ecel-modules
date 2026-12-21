resource "azurerm_api_management" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  publisher_name      = var.publisher_name
  publisher_email     = var.publisher_email
  sku_name            = var.sku_name
  min_api_version     = var.min_api_version

  # O tier StandardV2 exige public_network_access_enabled = true na criação (restrição da API Azure).
  public_network_access_enabled = true
  client_certificate_enabled    = var.client_certificate_enabled
  virtual_network_type          = var.subnet_id != null ? "External" : "None"
  tags                          = var.tags

  dynamic "virtual_network_configuration" {
    for_each = var.subnet_id != null ? [var.subnet_id] : []
    content {
      subnet_id = virtual_network_configuration.value
    }
  }

  identity {
    type         = var.identity.type
    identity_ids = length(var.identity.identity_ids) > 0 ? var.identity.identity_ids : null
  }

  security {
    backend_ssl30_enabled      = false
    backend_tls10_enabled      = false
    backend_tls11_enabled      = false
    frontend_ssl30_enabled     = false
    frontend_tls10_enabled     = false
    frontend_tls11_enabled     = false
    triple_des_ciphers_enabled = false
  }
}

resource "azurerm_monitor_diagnostic_setting" "this" {
  count = var.diagnostic_settings.enabled ? 1 : 0

  name                       = var.diagnostic_settings.name
  target_resource_id         = azurerm_api_management.this.id
  log_analytics_workspace_id = var.diagnostic_settings.log_analytics_workspace_id

  enabled_log {
    category = "GatewayLogs"
  }

  enabled_log {
    category = "DeveloperPortalAuditLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}
