# Identificador do ciclo de provisionamento: o terraform_data (built-in, sem provider) recebe um UUID no create,
# que o state preserva até o destroy; o próximo ciclo cria outro. O APIM em soft delete do ciclo anterior
# (48 h, sem custo) não bloqueia o create, e não há purge nem permissão na subscription (AZURE-001 ADR-003).
# O consumidor desativa purge e recuperação no provider (features.api_management).
resource "terraform_data" "cycle" {}

resource "azurerm_api_management" "this" {
  name                = "${var.name_prefix}-api-${substr(replace(terraform_data.cycle.id, "-", ""), 0, 8)}"
  location            = var.location
  resource_group_name = var.resource_group_name
  publisher_name      = var.publisher_name
  publisher_email     = var.publisher_email
  sku_name            = "Consumption_0"
  tags                = var.tags

  identity {
    type = "SystemAssigned"
  }
}

resource "azurerm_api_management_api" "this" {
  name                  = var.api.name
  resource_group_name   = var.resource_group_name
  api_management_name   = azurerm_api_management.this.name
  revision              = "1"
  display_name          = var.api.display_name
  path                  = var.api.path
  protocols             = ["https"]
  subscription_required = false
  service_url           = var.backend_url
}

resource "azurerm_api_management_api_operation" "this" {
  operation_id        = var.operation.id
  api_name            = azurerm_api_management_api.this.name
  api_management_name = azurerm_api_management.this.name
  resource_group_name = var.resource_group_name
  display_name        = var.operation.display_name
  method              = var.operation.method
  url_template        = var.operation.url_template

  # O APIM recusa com 412 (PreconditionFailed) mutações concorrentes na mesma API: a policy e a operação
  # não podem ser criadas ou excluídas em paralelo. A operação só existe depois da policy de segurança
  # e é excluída antes dela (AZURE-001, cleanup 47452158340).
  depends_on = [azurerm_api_management_api_policy.this]
}

# Policy de segurança no escopo da API, fornecida pelo consumidor (validação de token, backend, limites).
resource "azurerm_api_management_api_policy" "this" {
  api_name            = azurerm_api_management_api.this.name
  api_management_name = azurerm_api_management.this.name
  resource_group_name = var.resource_group_name

  xml_content = var.policy_xml
}
