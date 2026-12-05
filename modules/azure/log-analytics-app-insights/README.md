# Azure log-analytics-app-insights

Log Analytics workspace e Application Insights baseado nele, somente com autenticação Entra e com limites de custo.

- **Origem:** AZURE-001, `azurerm_log_analytics_workspace.lab` e `azurerm_application_insights.lab` do root, homologados em ciclos reais de Deploy e Cleanup.
- **Contrato:**
  - Local auth desabilitada no workspace e no componente (ingestão com token Entra).
  - PerGB2018 com retenção de 30 dias, cota diária de 0,5 GB e teto de 1 GB/dia no componente por padrão.
  - A regra Failure Anomalies e o action group que o Azure gera para o componente não são gerenciados: o consumidor mantém `features.application_insights.disable_generated_rule = false` e reconcilia esses recursos no cleanup.
- **Fora do escopo:** role assignments de Monitoring Metrics Publisher (o principal pertence à composição), alertas e workbooks.
- **Providers:** declara `azurerm >= 5.14.0, < 6.0`; o módulo não configura provider, região nem credenciais. O `.terraform.lock.hcl` deste diretório fixa os providers usados pelos testes do catálogo; o consumidor usa o próprio lockfile.
- **Testes:** `tests/contract.tftest.hcl`, plan-only com provider mock: contrato de autenticação, custos e vínculo ao workspace, recusa de cota inválida e o exemplo. Não há teste de integração cloud no catálogo; a integração é comprovada pelo ciclo de Deploy e Cleanup do LAB consumidor.

## Uso

Referencie o módulo pelo SHA completo do commit do release aprovado, nunca por branch ou tag:

```hcl
module "monitoring" {
  source     = "git::https://github.com/RnN90/ecel-modules.git//modules/azure/log-analytics-app-insights?ref=<sha-de-40-caracteres>"
  depends_on = [terraform_data.readiness]

  workspace_name            = "${local.prefix}-logs"
  application_insights_name = "${local.prefix}-monitor"
  location                  = local.location
  resource_group_name       = local.resource_group_name
  tags                      = local.tags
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

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_application_insights.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/application_insights) | resource |
| [azurerm_log_analytics_workspace.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/log_analytics_workspace) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_application_insights_name"></a> [application\_insights\_name](#input\_application\_insights\_name) | Nome do componente Application Insights. | `string` | n/a | yes |
| <a name="input_daily_data_cap_in_gb"></a> [daily\_data\_cap\_in\_gb](#input\_daily\_data\_cap\_in\_gb) | Teto diário de dados do Application Insights em GB. | `number` | `1` | no |
| <a name="input_daily_quota_gb"></a> [daily\_quota\_gb](#input\_daily\_quota\_gb) | Cota diária de ingestão do workspace em GB (limite de custo). | `number` | `0.5` | no |
| <a name="input_location"></a> [location](#input\_location) | Região do workload. | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group existente do workload. | `string` | n/a | yes |
| <a name="input_retention_in_days"></a> [retention\_in\_days](#input\_retention\_in\_days) | Retenção do workspace em dias. | `number` | `30` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags do workload. | `map(string)` | n/a | yes |
| <a name="input_workspace_name"></a> [workspace\_name](#input\_workspace\_name) | Nome do Log Analytics workspace. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_application_insights_id"></a> [application\_insights\_id](#output\_application\_insights\_id) | ID do componente (escopo da role Monitoring Metrics Publisher). |
| <a name="output_connection_string"></a> [connection\_string](#output\_connection\_string) | Connection string do componente; a ingestão exige token Entra. |
| <a name="output_workspace_id"></a> [workspace\_id](#output\_workspace\_id) | ID do Log Analytics workspace. |
<!-- END_TF_DOCS -->
