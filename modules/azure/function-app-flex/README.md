# Azure function-app-flex

Function App Linux no plano Flex Consumption (FC1), Python 3.13, com host storage somente por identidade gerenciada, VNet integration e publicação por OneDeploy.

- **Origem:** AZURE-001, `terraform/modules/flex-app`, homologado em ciclos reais de Deploy e Cleanup. O HCL dos recursos foi preservado; variáveis e outputs ganharam descrições e o arquivo foi separado nos arquivos padrão.
- **Contrato:**
  - Storage Account dedicada: TLS 1.2, Shared Key desabilitada, OAuth padrão, sem acesso público a blobs, firewall Deny só com a subnet informada (exceção AVD-AZU-0010 inline, com expiração, herdada da AZURE-001 ADR-003).
  - User-assigned identity com Storage Blob Data Owner na conta; `AzureWebJobsStorage__*` por identidade e recusa de `AzureWebJobsStorage*` e `AccountKey=` em `app_settings`.
  - Site gerenciado pelo AzAPI (`Microsoft.Web/sites@2024-11-01`): HTTPS only, TLS 1.2 no site e no SCM, FTP desabilitado, sem depuração remota, sem certificado de cliente e acesso público só com Easy Auth ou IP explícito do runner no SCM.
  - Autenticação básica SCM e FTP desabilitada; Easy Auth opcional restrito à identidade do APIM (401 sem token).
  - Única exceção de `ignore_changes`: `body.properties.siteConfig`, porque o GET do site devolve esses campos nulos. O consumidor confere a configuração efetiva depois do deploy.
- **Fora do escopo:** Application Insights (módulo `log-analytics-app-insights`), subnet e VNet, roles de dados da aplicação e o pacote publicado.
- **Providers:** declara `azurerm >= 5.14.0, < 6.0` e `azapi >= 2.14.0, < 3.0`; o módulo não configura provider, região nem credenciais. O `.terraform.lock.hcl` deste diretório fixa os providers usados pelos testes do catálogo; o consumidor usa o próprio lockfile.
- **Testes:** `tests/contract.tftest.hcl`, plan-only com provider mock: os cinco runs de contrato do AZURE-001 (SCM só com o runner, site privado sem IP, baseline de segurança do site, recusa de host storage por chave e de `AccountKey`) e o exemplo. Não há teste de integração cloud no catálogo; a integração é comprovada pelo ciclo de Deploy e Cleanup do LAB consumidor.

## Uso

Referencie o módulo pelo SHA completo do commit do release aprovado, nunca por branch ou tag:

```hcl
module "ingestion" {
  source = "git::https://github.com/RnN90/ecel-modules.git//modules/azure/function-app-flex?ref=<sha-de-40-caracteres>"

  name                                   = "${local.prefix}-in"
  resource_group_name                    = local.resource_group_name
  location                               = local.location
  storage_name                           = "staz001in${local.suffix}"
  subnet_id                              = var.workload_subnet_id
  application_insights_connection_string = module.monitoring.connection_string
  max_instances                          = var.max_instances_per_app
  tags                                   = local.tags
  app_settings                           = { EVENT_GRID_ENDPOINT = module.transport.topic_endpoint }
}
```

O exemplo executável está em [`examples/basic`](examples/basic/main.tf) e é planejado pelo `terraform test` do módulo.

O bloco abaixo é gerado pelo terraform-docs e verificado pelo gate `documentation`. Ele permanece no idioma emitido pela ferramenta e não deve ser editado manualmente.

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
