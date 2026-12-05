# Azure event-grid-servicebus

Event Grid topic (CloudEvents 1.0) entregando, por identidade gerenciada, a uma fila Service Bus, com dead-letter em Storage Account dedicada.

- **Origem:** AZURE-001, `terraform/modules/event-transport`, homologado em ciclos reais de Deploy e Cleanup. Nome da fila, nome da subscription e tipos de evento, antes fixos na logística, viraram inputs.
- **Contrato:**
  - Topic e namespace (Standard) com local auth desabilitada e TLS 1.2; topic com identidade system-assigned.
  - Fila com lock de 1 min, 10 entregas, TTL de 1 dia e dead-letter na expiração.
  - Identidade do topic com Azure Service Bus Data Sender na fila e Storage Blob Data Contributor na conta de dead-letter (o Event Grid recusa o escopo de container).
  - Storage de dead-letter sem Shared Key, OAuth padrão, firewall Deny com bypass `AzureServices`.
  - Subscription filtrada por tipo, com entrega e dead-letter por identidade e retry de 10 tentativas em 24 h; ela é criada somente depois das duas role assignments, sem esperas fixas.
- **Fora do escopo:** publicadores e consumidores (roles EventGrid Data Sender e Service Bus Data Receiver ficam na composição).
- **Providers:** declara `azurerm >= 5.14.0, < 6.0`; o módulo não configura provider, região nem credenciais. O `.terraform.lock.hcl` deste diretório fixa os providers usados pelos testes do catálogo; o consumidor usa o próprio lockfile.
- **Testes:** `tests/contract.tftest.hcl`, plan-only com provider mock: o run de escopo do dead-letter do AZURE-001, a recusa de subscription sem filtro e o exemplo. Não há teste de integração cloud no catálogo; a integração é comprovada pelo ciclo de Deploy e Cleanup do LAB consumidor.

## Uso

Referencie o módulo pelo SHA completo do commit do release aprovado, nunca por branch ou tag:

```hcl
module "transport" {
  source = "git::https://github.com/RnN90/ecel-modules.git//modules/azure/event-grid-servicebus?ref=<sha-de-40-caracteres>"

  name_prefix              = local.prefix
  location                 = local.location
  resource_group_name      = local.resource_group_name
  dead_letter_account_name = "staz001dl${local.suffix}"
  queue_name               = "shipments"
  subscription_name        = "shipments"
  included_event_types     = ["shipment.status.updated"]
  tags                     = local.tags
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
| [azurerm_eventgrid_event_subscription.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/eventgrid_event_subscription) | resource |
| [azurerm_eventgrid_topic.events](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/eventgrid_topic) | resource |
| [azurerm_role_assignment.deadletter_delivery](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.queue_delivery](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_servicebus_namespace.bus](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/servicebus_namespace) | resource |
| [azurerm_servicebus_queue.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/servicebus_queue) | resource |
| [azurerm_storage_account.delivery](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_account) | resource |
| [azurerm_storage_container.deadletters](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_container) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_dead_letter_account_name"></a> [dead\_letter\_account\_name](#input\_dead\_letter\_account\_name) | Nome da Storage Account dedicada ao dead-letter da subscription (3–24 minúsculas e dígitos). | `string` | n/a | yes |
| <a name="input_dead_letter_container_name"></a> [dead\_letter\_container\_name](#input\_dead\_letter\_container\_name) | Container privado de dead-letter. | `string` | `"event-delivery-deadletters"` | no |
| <a name="input_included_event_types"></a> [included\_event\_types](#input\_included\_event\_types) | Tipos de evento CloudEvents entregues à fila. | `list(string)` | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Região do workload. | `string` | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Prefixo do topic (`<prefixo>-events`) e do namespace Service Bus (`<prefixo>-bus`). | `string` | n/a | yes |
| <a name="input_queue_name"></a> [queue\_name](#input\_queue\_name) | Nome da fila Service Bus de destino. | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group existente do workload. | `string` | n/a | yes |
| <a name="input_subscription_name"></a> [subscription\_name](#input\_subscription\_name) | Nome da event subscription do topic para a fila. | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags do workload. | `map(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_namespace_fqdn"></a> [namespace\_fqdn](#output\_namespace\_fqdn) | FQDN do namespace Service Bus. |
| <a name="output_queue_id"></a> [queue\_id](#output\_queue\_id) | ID da fila (escopo da role de leitura do consumidor). |
| <a name="output_queue_name"></a> [queue\_name](#output\_queue\_name) | Nome da fila. |
| <a name="output_topic_endpoint"></a> [topic\_endpoint](#output\_topic\_endpoint) | Endpoint de publicação do topic. |
| <a name="output_topic_id"></a> [topic\_id](#output\_topic\_id) | ID do Event Grid topic (escopo da role EventGrid Data Sender do publicador). |
<!-- END_TF_DOCS -->
