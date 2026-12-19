# Azure: `function-app-flex`

## Visão geral e responsabilidade

Provisiona uma Azure Function App Linux no plano Flex Consumption (`FC1`, Python 3.13) gerenciada via AzAPI, com host storage dedicado autenticado exclusivamente por Managed Identity, VNet integration, publicação OneDeploy e Easy Auth opcional.

- **Responsabilidade do módulo:** Storage Account de runtime e container de deployment, User-Assigned Managed Identity com role `Storage Blob Data Owner`, plano Flex Consumption (`FC1`) e Function App (`Microsoft.Web/sites@2024-11-01`).
- **Fora do escopo:** Application Insights (módulo `log-analytics-app-insights`), VNet/subnet delegada, role assignments de dados da aplicação e pacote publicado — pertencem à composição consumidora.

## Arquitetura e segurança

- **Host Storage dedicado:** TLS 1.2, `shared_access_key_enabled = false`, `default_to_oauth_authentication = true`, sem acesso público a blobs e firewall `Deny` restrito à `subnet_id` informada (exceção `AVD-AZU-0010` com expiração em `2027-03-19` UTC documentada inline no `main.tf`).
- **Autenticação por identidade:** `AzureWebJobsStorage__*` via Managed Identity; validações explícitas recusam `AzureWebJobsStorage*` ou `AccountKey=` em `app_settings`.
- **Hardening do site:** HTTPS only, TLS 1.2 no site e no SCM, FTP e autenticação básica SCM/FTP desabilitados, sem depuração remota, sem certificado de cliente, e acesso público permitido apenas com Easy Auth (`apim_auth`) ou IP explícito do runner (`scm_allowed_ip`).
- **`ignore_changes` justificado:** apenas `body.properties.siteConfig`, pois o GET da API retorna esses campos nulos.
- Declara `hashicorp/azurerm >= 5.14.0, < 6.0` e `Azure/azapi >= 2.14.0, < 3.0`; não configura `provider`, região nem credenciais.

## Considerações de FinOps

- Plano Flex Consumption (`FC1`) com limite explícito de escala máxima (`max_instances`).

## Contrato e uso

Referencie o módulo pelo commit SHA completo de 40 caracteres associado a um release aprovado:

```hcl
module "ingestion" {
  source = "git::https://github.com/RnN90/ecel-modules.git//modules/azure/function-app-flex?ref=<sha-de-40-caracteres>"

  name                                   = "${local.prefix}-in"
  resource_group_name                    = local.resource_group_name
  location                               = local.location
  storage_name                           = "stplatin${local.suffix}"
  subnet_id                              = var.workload_subnet_id
  application_insights_connection_string = module.monitoring.connection_string
  max_instances                          = var.max_instances_per_app
  tags                                   = local.tags
  app_settings                           = { EVENT_GRID_ENDPOINT = module.transport.topic_endpoint }
}
```

- O exemplo reproduzível está em [`examples/basic`](examples/basic/main.tf) e é planejado pelo `terraform test`.
- O `.terraform.lock.hcl` deste diretório fixa os providers usados nos testes do catálogo; o consumidor mantém seu próprio lockfile.

## Testes e maturidade

- **Estado de maturidade:** `CONTRACT VALIDATED` (conforme o [Modelo de Maturidade](../../../docs/MATURITY_MODEL.md)).
- **Testes do catálogo (`tests/contract.tftest.hcl`):** 6 runs `plan-only` com `mock_provider` (`consumer_scm_only_runner`, `without_runner_ip_stays_private`, `site_security_baseline`, `key_based_host_storage_is_refused`, `account_key_in_any_setting_is_refused`, `example_basic`). Não há teste de integração cloud executado diretamente pelo catálogo.

## Fonte, consumidores e histórico

- **Fonte oficial da implementação:** `ecel-modules` (`modules/azure/function-app-flex`).
- **Consumidores conhecidos:** `ecel-azure-001-serverless-logistics` (`AZURE-001`, 3 instâncias: `ingestion`, `consumer`, `query`).
- **Histórico de desenvolvimento e homologação:** extraído inicialmente de `AZURE-001` (`terraform/modules/flex-app`), onde foi homologado indiretamente em ciclos reais de Deploy e Cleanup do consumidor; o HCL dos recursos e endereços foram preservados para compatibilidade retroativa.

O bloco abaixo é gerado pelo `terraform-docs` e verificado pelo gate `documentation`. Ele permanece no idioma emitido pela ferramenta e não deve ser editado manualmente.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.15.8, < 2.0 |
| <a name="requirement_azapi"></a> [azapi](#requirement\_azapi) | >= 2.14.0, < 3.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | >= 5.14.0, < 6.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azapi"></a> [azapi](#provider\_azapi) | 2.14.0 |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | 5.14.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [azapi_resource.app](https://registry.terraform.io/providers/Azure/azapi/latest/docs/resources/resource) | resource |
| [azapi_update_resource.auth](https://registry.terraform.io/providers/Azure/azapi/latest/docs/resources/update_resource) | resource |
| [azapi_update_resource.basic_auth](https://registry.terraform.io/providers/Azure/azapi/latest/docs/resources/update_resource) | resource |
| [azurerm_role_assignment.storage](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_service_plan.flex](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/service_plan) | resource |
| [azurerm_storage_account.runtime](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_account) | resource |
| [azurerm_storage_container.packages](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_container) | resource |
| [azurerm_user_assigned_identity.storage](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/user_assigned_identity) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_apim_auth"></a> [apim\_auth](#input\_apim\_auth) | Easy Auth restrito à identidade do APIM; nulo mantém o site sem acesso público. | <pre>object({<br/>    tenant_id      = string<br/>    app_client_id  = string<br/>    audience       = string<br/>    apim_principal = string<br/>  })</pre> | `null` | no |
| <a name="input_app_settings"></a> [app\_settings](#input\_app\_settings) | App settings da aplicação; AzureWebJobsStorage* e AccountKey são recusados. | `map(string)` | n/a | yes |
| <a name="input_application_insights_connection_string"></a> [application\_insights\_connection\_string](#input\_application\_insights\_connection\_string) | Connection string do Application Insights (ingestão autenticada por Entra). | `string` | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Região do workload. | `string` | n/a | yes |
| <a name="input_max_instances"></a> [max\_instances](#input\_max\_instances) | Máximo de instâncias Flex do app. | `number` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Nome do Function App (site) e prefixo do plan e da identidade do host storage. | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group existente do workload. | `string` | n/a | yes |
| <a name="input_scm_allowed_ip"></a> [scm\_allowed\_ip](#input\_scm\_allowed\_ip) | IPv4 do runner que publica por OneDeploy; nulo mantém o SCM sem acesso público. | `string` | `null` | no |
| <a name="input_storage_name"></a> [storage\_name](#input\_storage\_name) | Nome da Storage Account dedicada ao host e aos pacotes (3–24 minúsculas e dígitos). | `string` | n/a | yes |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | Subnet delegada da VNet integration; também é a única origem permitida no firewall do storage. | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags do workload. | `map(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_host_storage"></a> [host\_storage](#output\_host\_storage) | Storage Account e client ID esperados no host storage por identidade. |
| <a name="output_hostname"></a> [hostname](#output\_hostname) | Hostname padrão do site. |
| <a name="output_name"></a> [name](#output\_name) | Nome do Function App. |
| <a name="output_principal_id"></a> [principal\_id](#output\_principal\_id) | Principal ID da identidade system-assigned do site. |
<!-- END_TF_DOCS -->
