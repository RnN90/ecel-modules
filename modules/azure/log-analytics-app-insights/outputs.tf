output "workspace_id" {
  description = "ID do Log Analytics workspace."
  value       = azurerm_log_analytics_workspace.this.id
}

output "application_insights_id" {
  description = "ID do componente (escopo da role Monitoring Metrics Publisher)."
  value       = azurerm_application_insights.this.id
}

output "connection_string" {
  description = "Connection string do componente; a ingestão exige token Entra."
  value       = azurerm_application_insights.this.connection_string
  sensitive   = true
}
