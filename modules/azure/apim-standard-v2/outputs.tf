output "id" {
  description = "Resource ID da instância Azure API Management."
  value       = azurerm_api_management.this.id
}

output "name" {
  description = "Nome da instância Azure API Management."
  value       = azurerm_api_management.this.name
}

output "resource_group_name" {
  description = "Resource Group da instância APIM."
  value       = azurerm_api_management.this.resource_group_name
}

output "location" {
  description = "Região Azure da instância APIM."
  value       = azurerm_api_management.this.location
}

output "gateway_url" {
  description = "URL pública do gateway APIM."
  value       = azurerm_api_management.this.gateway_url
}

output "gateway_regional_url" {
  description = "URL regional do gateway APIM."
  value       = azurerm_api_management.this.gateway_regional_url
}

output "management_api_url" {
  description = "URL da API de gerenciamento do APIM."
  value       = azurerm_api_management.this.management_api_url
}

output "developer_portal_url" {
  description = "URL do Developer Portal do APIM."
  value       = azurerm_api_management.this.developer_portal_url
}

output "identity" {
  description = "Atributos não sensíveis da Managed Identity do APIM (`type`, `principal_id`, `tenant_id`)."
  value = {
    type         = azurerm_api_management.this.identity[0].type
    principal_id = azurerm_api_management.this.identity[0].principal_id
    tenant_id    = azurerm_api_management.this.identity[0].tenant_id
  }
}

output "virtual_network_type" {
  description = "Modo de integração de rede configurado (`External` ou `None`)."
  value       = azurerm_api_management.this.virtual_network_type
}

output "private_ip_addresses" {
  description = "Endereços IP privados atribuídos ao APIM (quando aplicável)."
  value       = azurerm_api_management.this.private_ip_addresses
}

output "public_ip_addresses" {
  description = "Endereços IP públicos atribuídos ao APIM."
  value       = azurerm_api_management.this.public_ip_addresses
}
