# Azure: `event-grid-servicebus`

## Visão geral e responsabilidade

Provisiona um transporte assíncrono de eventos composto por Event Grid Topic (CloudEvents 1.0) entregando via Managed Identity para uma fila Service Bus (Standard), com dead-letter em Storage Account dedicada.

- **Responsabilidade do módulo:** Event Grid Topic com identidade `SystemAssigned`, Service Bus Namespace/Queue, Storage Account/Container de dead-letter, role assignments internas da identidade do topic e Event Grid Event Subscription filtrada.
- **Fora do escopo:** role assignments de publicadores (`EventGrid Data Sender`) e consumidores (`Service Bus Data Receiver`) — pertencem à composição consumidora.

## Arquitetura e segurança

- Event Grid Topic e Service Bus Namespace com `local_auth_enabled = false` e TLS mínimo 1.2.
- Fila Service Bus com lock de 1 minuto, máximo de 10 entregas, TTL de 1 dia e `dead_lettering_on_message_expiration = true`.
- Identidade `SystemAssigned` do Topic recebe `Azure Service Bus Data Sender` na fila e `Storage Blob Data Contributor` no escopo da Storage Account de dead-letter (o Event Grid recusa escopo apenas de container).
- Storage Account de dead-letter com `shared_access_key_enabled = false`, `default_to_oauth_authentication = true` e firewall `Deny` com bypass `AzureServices`.
- Subscription filtrada por `included_event_types`, entrega e dead-letter por identidade, retry de 10 tentativas em 24 horas e dependência explícita das duas role assignments (sem `time_sleep`).
- Declara `hashicorp/azurerm >= 5.14.0, < 6.0`; não configura `provider`, região nem credenciais.

## Contrato e uso

Referencie o módulo pelo commit SHA completo de 40 caracteres associado a um release aprovado:

```hcl
module "transport" {
  source = "git::https://github.com/RnN90/ecel-modules.git//modules/azure/event-grid-servicebus?ref=<sha-de-40-caracteres>"

  name_prefix              = local.prefix
  location                 = local.location
  resource_group_name      = local.resource_group_name
  dead_letter_account_name = "stplatdl${local.suffix}"
  queue_name               = "shipments"
  subscription_name        = "shipments"
  included_event_types     = ["shipment.status.updated"]
  tags                     = local.tags
}
```

- O exemplo reproduzível está em [`examples/basic`](examples/basic/main.tf) e é planejado pelo `terraform test`.
- O `.terraform.lock.hcl` deste diretório fixa os providers usados nos testes do catálogo; o consumidor mantém seu próprio lockfile.

## Testes e maturidade

- **Estado de maturidade:** `CONTRACT VALIDATED` (conforme o [Modelo de Maturidade](../../../docs/MATURITY_MODEL.md)).
- **Testes do catálogo (`tests/contract.tftest.hcl`):** 3 runs `plan-only` com `mock_provider` (`deadletter_role_on_dedicated_account`, `subscription_is_filtered`, `example_basic`). Não há teste de integração cloud executado diretamente pelo catálogo.

## Fonte, consumidores e histórico

- **Fonte oficial da implementação:** `ecel-modules` (`modules/azure/event-grid-servicebus`).
- **Consumidores conhecidos:** `ecel-azure-001-serverless-logistics` (`AZURE-001`).
- **Histórico de desenvolvimento e homologação:** extraído inicialmente de `AZURE-001` (`terraform/modules/event-transport`), onde foi homologado indiretamente em ciclos reais de Deploy e Cleanup do consumidor; fila, subscription e tipos de evento foram parametrizados como inputs.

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
| [azurerm_eventgrid_event_subscription.additional](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/eventgrid_event_subscription) | resource |
| [azurerm_eventgrid_event_subscription.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/eventgrid_event_subscription) | resource |
| [azurerm_eventgrid_topic.events](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/eventgrid_topic) | resource |
| [azurerm_role_assignment.additional_queue_delivery](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.deadletter_delivery](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.queue_delivery](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_servicebus_namespace.bus](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/servicebus_namespace) | resource |
| [azurerm_servicebus_queue.additional](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/servicebus_queue) | resource |
| [azurerm_servicebus_queue.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/servicebus_queue) | resource |
| [azurerm_storage_account.delivery](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_account) | resource |
| [azurerm_storage_container.deadletters](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_container) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_additional_routes"></a> [additional\_routes](#input\_additional\_routes) | Rotas adicionais (fila Service Bus + role assignment + event subscription) no mesmo topic/namespace. | <pre>map(object({<br/>    queue_name                   = string<br/>    included_event_types         = list(string)<br/>    lock_duration                = optional(string, "PT1M")<br/>    max_delivery_count           = optional(number, 10)<br/>    default_message_ttl          = optional(string, "P1D")<br/>    requires_duplicate_detection = optional(bool, false)<br/>  }))</pre> | `{}` | no |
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
| <a name="output_additional_queue_ids"></a> [additional\_queue\_ids](#output\_additional\_queue\_ids) | Mapa dos IDs das filas adicionais (chave da rota -> ID da fila). |
| <a name="output_namespace_fqdn"></a> [namespace\_fqdn](#output\_namespace\_fqdn) | FQDN do namespace Service Bus. |
| <a name="output_queue_id"></a> [queue\_id](#output\_queue\_id) | ID da fila (escopo da role de leitura do consumidor). |
| <a name="output_queue_name"></a> [queue\_name](#output\_queue\_name) | Nome da fila. |
| <a name="output_topic_endpoint"></a> [topic\_endpoint](#output\_topic\_endpoint) | Endpoint de publicação do topic. |
| <a name="output_topic_id"></a> [topic\_id](#output\_topic\_id) | ID do Event Grid topic (escopo da role EventGrid Data Sender do publicador). |
<!-- END_TF_DOCS -->
