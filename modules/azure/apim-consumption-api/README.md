# Azure: `apim-consumption-api`

## Visão geral e responsabilidade

Provisiona um Azure API Management no tier Consumption com Managed Identity e uma API HTTPS de operação única protegida por policy XML definida pelo consumidor.

- **Responsabilidade do módulo:** `terraform_data.cycle` para nome estável por ciclo, instância APIM Consumption, API HTTPS, operação única e policy XML com serialização explícita entre policy e operação.
- **Fora do escopo:** conteúdo da policy XML, aplicação Microsoft Entra ID, backend HTTP/HTTPS e role assignments — pertencem à composição consumidora.

## Arquitetura e segurança

- Nome `<prefixo>-api-<8 hex>` derivado do UUID de `terraform_data.cycle`, estável durante o ciclo para evitar conflito com soft delete de ciclos anteriores (o consumidor deve configurar `purge_soft_delete_on_destroy = false` / `recover_soft_deleted = false` no provider `azurerm` quando aplicável).
- API somente HTTPS (`protocols = ["https"]`), sem subscription key obrigatória (`subscription_required = false`); o controle de acesso é definido pela `policy_xml` recebida.
- Serialização explícita: a operação declara dependência da policy para evitar criação ou exclusão paralela (erro HTTP 412 do APIM), sem `time_sleep` nem retries.
- Declara `hashicorp/azurerm >= 5.14.0, < 6.0` (e `terraform_data` embutido); não configura `provider`, região nem credenciais.

## Considerações de FinOps

- Tier `Consumption_0` (serverless por execução), sem custo fixo de instâncias dedicadas.

## Contrato e uso

Referencie o módulo pelo commit SHA completo de 40 caracteres associado a um release aprovado:

```hcl
module "api" {
  source     = "git::https://github.com/RnN90/ecel-modules.git//modules/azure/apim-consumption-api?ref=<sha-de-40-caracteres>"
  depends_on = [terraform_data.readiness]

  name_prefix         = local.prefix
  location            = local.location
  resource_group_name = local.resource_group_name
  publisher_name      = "Platform Engineering"
  publisher_email     = var.owner_email
  backend_url         = "https://${module.ingestion.hostname}/api"
  policy_xml          = templatefile("${path.module}/policy.xml.tftpl", { ... })
  tags                = local.tags
  api                 = { name = "logistics", display_name = "Enterprise Serverless Logistics", path = "logistics" }
  operation           = { id = "submit-shipment-event", display_name = "Submit shipment event", method = "POST", url_template = "/shipments/events" }
}
```

- O exemplo reproduzível está em [`examples/basic`](examples/basic/main.tf) e é planejado pelo `terraform test`.
- O `.terraform.lock.hcl` deste diretório fixa os providers usados nos testes do catálogo; o consumidor mantém seu próprio lockfile.

## Testes e maturidade

- **Estado de maturidade:** `CONTRACT VALIDATED` (conforme o [Modelo de Maturidade](../../../docs/MATURITY_MODEL.md)).
- **Testes do catálogo (`tests/contract.tftest.hcl`):** 3 runs `plan-only` com `mock_provider` (`apim_contract`, `reject_plain_http_backend`, `example_basic`). Não há teste de integração cloud executado diretamente pelo catálogo.

## Fonte, consumidores e histórico

- **Fonte oficial da implementação:** `ecel-modules` (`modules/azure/apim-consumption-api`).
- **Consumidores conhecidos:** `ecel-azure-001-serverless-logistics` (`AZURE-001`).
- **Histórico de desenvolvimento e homologação:** extraído inicialmente de `AZURE-001` (`api.tf` do root), onde foi homologado indiretamente em ciclos reais de Deploy e Cleanup (incluindo a correção de concorrência 412 e nomeação por ciclo).

O bloco abaixo é gerado pelo `terraform-docs` e verificado pelo gate `documentation`. Ele permanece no idioma emitido pela ferramenta e não deve ser editado manualmente.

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
