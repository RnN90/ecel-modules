# Azure: `log-analytics-app-insights`

## Visão geral e responsabilidade

Provisiona um Log Analytics Workspace e um componente Azure Application Insights vinculado a ele, com autenticação local desabilitada (somente Microsoft Entra ID) e limites de ingestão de custo.

- **Responsabilidade do módulo:** Log Analytics Workspace (`PerGB2018`) e Application Insights associado.
- **Fora do escopo:** role assignments de `Monitoring Metrics Publisher` (os principais pertencem à composição), alertas e workbooks. A regra Failure Anomalies e o action group gerados automaticamente pelo Azure não são gerenciados pelo módulo (consumidores que realizam cleanup completo devem manter `features.application_insights.disable_generated_rule = false`).

## Arquitetura e segurança

- `local_authentication_disabled = true` tanto no Log Analytics Workspace quanto no Application Insights, exigindo autenticação via Microsoft Entra ID.
- Declara `hashicorp/azurerm >= 5.14.0, < 6.0`; não configura `provider`, região nem credenciais.

## Considerações de FinOps

- Retenção padrão de `30` dias (`retention_in_days`) e cota diária padrão de `0.5` GB (`daily_quota_gb`) no workspace.
- Teto diário padrão de `1` GB/dia (`daily_data_cap_in_gb`) no Application Insights, com validações que impedem cotas ilimitadas.

## Contrato e uso

Referencie o módulo pelo commit SHA completo de 40 caracteres associado a um release aprovado:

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

- O exemplo reproduzível está em [`examples/basic`](examples/basic/main.tf) e é planejado pelo `terraform test`.
- O `.terraform.lock.hcl` deste diretório fixa os providers usados nos testes do catálogo; o consumidor mantém seu próprio lockfile.

## Testes e maturidade

- **Estado de maturidade:** `CONTRACT VALIDATED` (conforme o [Modelo de Maturidade](../../../docs/MATURITY_MODEL.md)).
- **Testes do catálogo (`tests/contract.tftest.hcl`):** 3 runs `plan-only` com `mock_provider` (`monitoring_contract`, `reject_unbounded_quota`, `example_basic`). Não há teste de integração cloud executado diretamente pelo catálogo.

## Fonte, consumidores e histórico

- **Fonte oficial da implementação:** `ecel-modules` (`modules/azure/log-analytics-app-insights`).
- **Consumidores conhecidos:** `ecel-azure-001-serverless-logistics` (`AZURE-001`).
- **Histórico de desenvolvimento e homologação:** extraído inicialmente de `AZURE-001` (`azurerm_log_analytics_workspace.lab` e `azurerm_application_insights.lab` do root), onde foi homologado indiretamente em ciclos reais de Deploy e Cleanup do consumidor.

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
