# Azure API Management Standard v2 (`azure/apim-standard-v2`)

Módulo Terraform reutilizável para provisionamento de **Azure API Management (`StandardV2`)** com suporte a **Outbound VNet Integration**, Managed Identity, hardening TLS e Diagnostic Settings.

Consulte a especificação completa de fronteiras, rede, soft-delete e lifecycle em [MDS.md](MDS.md).

## Segurança por Padrão (*Secure Defaults*)

- `sku_name` restrito ao padrão `StandardV2_<capacidade>` (`StandardV2_1` por default).
- SSL 3.0, TLS 1.0, TLS 1.1 e 3DES desabilitados no frontend e no backend.
- `min_api_version` opcional (`null` por padrão no `StandardV2`) e Managed Identity (`SystemAssigned` por default).
- Nenhum segredo ou subscription key é exposto nos outputs.

## Contrato e Uso

Consumo imutável via commit SHA completo de 40 caracteres:

```hcl
module "apim" {
  source = "git::https://github.com/RnN90/ecel-modules.git//modules/azure/apim-standard-v2?ref=<commit-sha-de-40-caracteres>"

  name                = "apim-ecel-platform"
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  publisher_name      = "ECEL Platform"
  publisher_email     = "platform@example.invalid"
  subnet_id           = azurerm_subnet.apim.id
  tags                = local.tags
}
```

## Testes e Maturidade

- **Estado de maturidade:** `CLOUD VALIDATED` (Níveis 1–4 aprovados em `eastus2`, incluindo Outbound VNet Integration com backend privado, idempotência e cleanup/purge).
- **Exemplos:** [`examples/basic`](examples/basic/main.tf) e [`examples/enterprise`](examples/enterprise/main.tf).

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | = 1.15.8 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | >= 5.14.0, < 6.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | 5.14.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_api_management.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/api_management) | resource |
| [azurerm_monitor_diagnostic_setting.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/monitor_diagnostic_setting) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_client_certificate_enabled"></a> [client\_certificate\_enabled](#input\_client\_certificate\_enabled) | Habilita negociação de certificado de cliente (mTLS) no gateway. | `bool` | `false` | no |
| <a name="input_diagnostic_settings"></a> [diagnostic\_settings](#input\_diagnostic\_settings) | Encaminhamento opcional de logs (`GatewayLogs`, `DeveloperPortalAuditLogs`) e métricas do APIM para Log Analytics. | <pre>object({<br/>    enabled                    = optional(bool, false)<br/>    name                       = optional(string, "apim-diagnostics")<br/>    log_analytics_workspace_id = optional(string)<br/>  })</pre> | `{}` | no |
| <a name="input_identity"></a> [identity](#input\_identity) | Configuração de Managed Identity do APIM (`SystemAssigned`, `UserAssigned` ou `SystemAssigned, UserAssigned`). | <pre>object({<br/>    type         = optional(string, "SystemAssigned")<br/>    identity_ids = optional(list(string), [])<br/>  })</pre> | `{}` | no |
| <a name="input_location"></a> [location](#input\_location) | Região Azure da instância APIM. | `string` | n/a | yes |
| <a name="input_min_api_version"></a> [min\_api\_version](#input\_min\_api\_version) | Versão mínima opcional da API de gerenciamento do APIM (deixar null por padrão no StandardV2 para evitar drift de leitura). | `string` | `null` | no |
| <a name="input_name"></a> [name](#input\_name) | Nome da instância Azure API Management (1–50 caracteres alfanuméricos ou hífen, único globalmente). | `string` | n/a | yes |
| <a name="input_publisher_email"></a> [publisher\_email](#input\_publisher\_email) | E-mail administrativo/operacional do publicador. | `string` | n/a | yes |
| <a name="input_publisher_name"></a> [publisher\_name](#input\_publisher\_name) | Nome da organização publicadora exibido no portal e metadados do APIM. | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Nome do Resource Group existente onde o APIM será provisionado. | `string` | n/a | yes |
| <a name="input_sku_name"></a> [sku\_name](#input\_sku\_name) | SKU e capacidade do APIM no tier Standard v2 (formato `StandardV2_<capacidade>`). | `string` | `"StandardV2_1"` | no |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | ID opcional da subnet delegada (`Microsoft.Web/serverFarms`) para Outbound VNet Integration (`virtual_network_type = External`). | `string` | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags aplicadas aos recursos gerenciados pelo módulo. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_developer_portal_url"></a> [developer\_portal\_url](#output\_developer\_portal\_url) | URL do Developer Portal do APIM. |
| <a name="output_gateway_regional_url"></a> [gateway\_regional\_url](#output\_gateway\_regional\_url) | URL regional do gateway APIM. |
| <a name="output_gateway_url"></a> [gateway\_url](#output\_gateway\_url) | URL pública do gateway APIM. |
| <a name="output_id"></a> [id](#output\_id) | Resource ID da instância Azure API Management. |
| <a name="output_identity"></a> [identity](#output\_identity) | Atributos não sensíveis da Managed Identity do APIM (`type`, `principal_id`, `tenant_id`). |
| <a name="output_location"></a> [location](#output\_location) | Região Azure da instância APIM. |
| <a name="output_management_api_url"></a> [management\_api\_url](#output\_management\_api\_url) | URL da API de gerenciamento do APIM. |
| <a name="output_name"></a> [name](#output\_name) | Nome da instância Azure API Management. |
| <a name="output_private_ip_addresses"></a> [private\_ip\_addresses](#output\_private\_ip\_addresses) | Endereços IP privados atribuídos ao APIM (quando aplicável). |
| <a name="output_public_ip_addresses"></a> [public\_ip\_addresses](#output\_public\_ip\_addresses) | Endereços IP públicos atribuídos ao APIM. |
| <a name="output_resource_group_name"></a> [resource\_group\_name](#output\_resource\_group\_name) | Resource Group da instância APIM. |
| <a name="output_virtual_network_type"></a> [virtual\_network\_type](#output\_virtual\_network\_type) | Modo de integração de rede configurado (`External` ou `None`). |
<!-- END_TF_DOCS -->
