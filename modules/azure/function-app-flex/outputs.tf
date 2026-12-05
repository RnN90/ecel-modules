output "name" {
  description = "Nome do Function App."
  value       = azapi_resource.app.name
}

output "hostname" {
  description = "Hostname padrão do site."
  value       = azapi_resource.app.output.properties.defaultHostName
}

output "principal_id" {
  description = "Principal ID da identidade system-assigned do site."
  value       = azapi_resource.app.identity[0].principal_id
}

# Valores esperados do host storage por identidade, conferidos pelo access-check (não são segredos).
output "host_storage" {
  description = "Storage Account e client ID esperados no host storage por identidade."
  value = {
    account_name = azurerm_storage_account.runtime.name
    client_id    = azurerm_user_assigned_identity.storage.client_id
  }
}
