# Azure apim-consumption-api

API Management Consumption com identidade gerenciada e uma API HTTPS de operação única, protegida por policy do consumidor.

- **Origem:** AZURE-001, `api.tf` do root, homologado em ciclos reais de Deploy e Cleanup, incluindo a correção de concorrência (412) e o nome por ciclo.
- **Contrato:**
  - Nome `<prefixo>-api-<8 hex>` derivado do UUID de `terraform_data.cycle`, estável durante o ciclo: o soft delete do ciclo anterior não bloqueia o create, sem purge. O consumidor desativa `purge_soft_delete_on_destroy` e `recover_soft_deleted` no provider.
  - API somente HTTPS, sem subscription key; o acesso é controlado pela policy recebida em `policy_xml`.
  - A operação depende da policy: as duas nunca são criadas ou excluídas em paralelo (o APIM recusa com 412), sem retries nem esperas.
- **Fora do escopo:** o conteúdo da policy, a aplicação Entra e o backend.
- **Providers:** declara `azurerm >= 5.14.0, < 6.0` (e o `terraform_data` embutido); o módulo não configura provider, região nem credenciais. O `.terraform.lock.hcl` deste diretório fixa os providers usados pelos testes do catálogo; o consumidor usa o próprio lockfile.
- **Testes:** `tests/contract.tftest.hcl`, plan-only com provider mock: contrato do APIM, da API e da policy, recusa de backend HTTP e o exemplo. Não há teste de integração cloud no catálogo; a integração é comprovada pelo ciclo de Deploy e Cleanup do LAB consumidor.

## Uso

Referencie o módulo pelo SHA completo do commit do release aprovado, nunca por branch ou tag:

```hcl
module "api" {
  source     = "git::https://github.com/RnN90/ecel-modules.git//modules/azure/apim-consumption-api?ref=<sha-de-40-caracteres>"
  depends_on = [terraform_data.readiness]

  name_prefix         = local.prefix
  location            = local.location
  resource_group_name = local.resource_group_name
  publisher_name      = "ECEL"
  publisher_email     = var.owner_email
  backend_url         = "https://${module.ingestion.hostname}/api"
  policy_xml          = templatefile("${path.module}/policy.xml.tftpl", { ... })
  tags                = local.tags
  api                 = { name = "logistics", display_name = "Enterprise Serverless Logistics", path = "logistics" }
  operation           = { id = "submit-shipment-event", display_name = "Submit shipment event", method = "POST", url_template = "/shipments/events" }
}
```

O exemplo executável está em [`examples/basic`](examples/basic/main.tf) e é planejado pelo `terraform test` do módulo.

O bloco abaixo é gerado pelo terraform-docs e verificado pelo gate `documentation`. Ele permanece no idioma emitido pela ferramenta e não deve ser editado manualmente.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.15.8, < 2.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | >= 5.14.0, < 6.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | 5.14.0 |
| <a name="provider_terraform"></a> [terraform](#provider\_terraform) | n/a |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_api_management.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/api_management) | resource |
| [azurerm_api_management_api.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/api_management_api) | resource |
| [azurerm_api_management_api_operation.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/api_management_api_operation) | resource |
| [azurerm_api_management_api_policy.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/api_management_api_policy) | resource |
| [terraform_data.cycle](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/resources/data) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_api"></a> [api](#input\_api) | API HTTPS sem subscription key; o acesso é controlado pela policy. | <pre>object({<br/>    name         = string<br/>    display_name = string<br/>    path         = string<br/>  })</pre> | n/a | yes |
| <a name="input_backend_url"></a> [backend\_url](#input\_backend\_url) | URL HTTPS do backend. | `string` | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Região do workload. | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Prefixo do nome do APIM; o sufixo `-api-<8 hex>` muda a cada ciclo de provisionamento. | `string` | n/a | yes |
| <a name="input_operation"></a> [operation](#input\_operation) | Operação única exposta pela API. | <pre>object({<br/>    id           = string<br/>    display_name = string<br/>    method       = string<br/>    url_template = string<br/>  })</pre> | n/a | yes |
| <a name="input_policy_xml"></a> [policy\_xml](#input\_policy\_xml) | Policy XML da API (por exemplo, validate-jwt e autenticação gerenciada no backend). | `string` | n/a | yes |
| <a name="input_publisher_email"></a> [publisher\_email](#input\_publisher\_email) | E-mail do publicador do APIM. | `string` | n/a | yes |
| <a name="input_publisher_name"></a> [publisher\_name](#input\_publisher\_name) | Nome do publicador do APIM. | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group existente do workload. | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags do workload. | `map(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_gateway_url"></a> [gateway\_url](#output\_gateway\_url) | URL do gateway. |
| <a name="output_name"></a> [name](#output\_name) | Nome do APIM do ciclo atual. |
| <a name="output_principal_id"></a> [principal\_id](#output\_principal\_id) | Principal ID da identidade system-assigned do APIM (autorizada no Easy Auth do backend). |
<!-- END_TF_DOCS -->
