output "name" {
  description = "Nome do APIM do ciclo atual."
  value       = azurerm_api_management.this.name
}

output "gateway_url" {
  description = "URL do gateway."
  value       = azurerm_api_management.this.gateway_url
}

output "principal_id" {
  description = "Principal ID da identidade system-assigned do APIM (autorizada no Easy Auth do backend)."
  value       = azurerm_api_management.this.identity[0].principal_id
}
