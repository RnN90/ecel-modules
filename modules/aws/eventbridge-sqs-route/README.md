# AWS: `eventbridge-sqs-route`

## Visão geral e responsabilidade

Provisiona um Event Bus customizado no Amazon EventBridge com regra filtrada para roteamento a uma fila SQS existente, incluindo políticas de fila restritas, política de retry limitada e DLQ de entrega dedicada.

- **Responsabilidade do módulo:** event bus, regra filtrada, DLQ de entrega com SSE, queue policies restritas (para a fila de destino e DLQ de entrega) e target EventBridge.
- **Fora do escopo:** fila SQS de destino (por exemplo, provisionada pelo módulo `work-queue`), publicadores de eventos e alarmes de DLQ — pertencem à composição consumidora.

## Arquitetura e segurança

- Regra filtrada obrigatoriamente por `event_sources` (`source`) e `detail_types` (`detail-type`), recusando listas vazias.
- Target configurado com `maximum_retry_attempts = 5` e `maximum_event_age_seconds = 3600` por padrão, direcionando falhas para a DLQ de entrega dedicada.
- DLQ de entrega com criptografia SSE gerenciada pelo SQS (`sqs_managed_sse_enabled = true`) e retenção padrão de 4 dias (`345600` segundos).
- Queue policies das filas de destino e DLQ permitem `sqs:SendMessage` exclusivamente ao principal `events.amazonaws.com` com condição `aws:SourceArn` restrita ao ARN da regra; o target declara dependência explícita dessas policies.
- Declara `hashicorp/aws >= 6.73.0, < 7.0`; não configura `provider`, região nem credenciais.

## Contrato e uso

Referencie o módulo pelo commit SHA completo de 40 caracteres associado a um release aprovado:

```hcl
module "events" {
  source = "git::https://github.com/RnN90/ecel-modules.git//modules/aws/eventbridge-sqs-route?ref=<sha-de-40-caracteres>"

  bus_name               = "${local.prefix}-events"
  rule_name              = "${local.prefix}-updates"
  event_sources          = ["ecel.logistics"]
  detail_types           = ["shipment.status.updated"]
  dead_letter_queue_name = "${local.prefix}-delivery-dlq"
  target_queue           = { url = module.queue.url, arn = module.queue.arn }
}
```

- O input `tags` é opcional (`null` por padrão), compatível com consumidores que utilizam `default_tags` no provider AWS.
- O exemplo reproduzível está em [`examples/basic`](examples/basic/main.tf) e é planejado pelo `terraform test`.
- O `.terraform.lock.hcl` deste diretório fixa os providers usados nos testes do catálogo; o consumidor mantém seu próprio lockfile.

## Testes e maturidade

- **Estado de maturidade:** `CONTRACT VALIDATED` (conforme o [Modelo de Maturidade](../../../docs/MATURITY_MODEL.md)).
- **Testes do catálogo (`tests/contract.tftest.hcl`):** 4 runs `plan-only` com `mock_provider` (`route_contract`, `queue_policies_are_scoped_to_the_rule`, `reject_unfiltered_rule`, `example_basic`). Não há teste de integração cloud executado diretamente pelo catálogo.

## Fonte, consumidores e histórico

- **Fonte oficial da implementação:** `ecel-modules` (`modules/aws/eventbridge-sqs-route`).
- **Consumidores conhecidos:** `ecel-aws-001-serverless-logistics` (`AWS-001`).
- **Histórico de desenvolvimento e homologação:** extraído inicialmente de `AWS-001` (`main.tf` do root: bus, regra, DLQ de entrega, policies das filas e target), onde foi homologado indiretamente em ciclos reais de Deploy e Cleanup do consumidor.

O bloco abaixo é gerado pelo `terraform-docs` e verificado pelo gate `documentation`. Ele permanece no idioma emitido pela ferramenta e não deve ser editado manualmente.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.15.8, < 2.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.73.0, < 7.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.73.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_cloudwatch_event_bus.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_event_bus) | resource |
| [aws_cloudwatch_event_rule.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_event_rule) | resource |
| [aws_cloudwatch_event_target.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_event_target) | resource |
| [aws_sqs_queue.dead_letter](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sqs_queue) | resource |
| [aws_sqs_queue_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sqs_queue_policy) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_bus_name"></a> [bus\_name](#input\_bus\_name) | Nome do event bus customizado. | `string` | n/a | yes |
| <a name="input_dead_letter_queue_name"></a> [dead\_letter\_queue\_name](#input\_dead\_letter\_queue\_name) | Nome da DLQ de entrega criada pelo módulo. | `string` | n/a | yes |
| <a name="input_dead_letter_retention_seconds"></a> [dead\_letter\_retention\_seconds](#input\_dead\_letter\_retention\_seconds) | Retenção da DLQ de entrega em segundos. | `number` | `345600` | no |
| <a name="input_detail_types"></a> [detail\_types](#input\_detail\_types) | Valores aceitos em `detail-type` no event pattern. | `list(string)` | n/a | yes |
| <a name="input_event_sources"></a> [event\_sources](#input\_event\_sources) | Valores aceitos em `source` no event pattern. | `list(string)` | n/a | yes |
| <a name="input_maximum_event_age_seconds"></a> [maximum\_event\_age\_seconds](#input\_maximum\_event\_age\_seconds) | Idade máxima do evento para novas tentativas, em segundos. | `number` | `3600` | no |
| <a name="input_maximum_retry_attempts"></a> [maximum\_retry\_attempts](#input\_maximum\_retry\_attempts) | Tentativas de entrega do EventBridge antes da DLQ. | `number` | `5` | no |
| <a name="input_rule_name"></a> [rule\_name](#input\_rule\_name) | Nome da regra que roteia os eventos para a fila. | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags adicionais dos recursos. Nulo quando o consumidor aplica as tags por `default_tags` no provider. | `map(string)` | `null` | no |
| <a name="input_target_queue"></a> [target\_queue](#input\_target\_queue) | Fila SQS de destino (URL e ARN), por exemplo os outputs do módulo work-queue. | <pre>object({<br/>    url = string<br/>    arn = string<br/>  })</pre> | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_bus_arn"></a> [bus\_arn](#output\_bus\_arn) | ARN do event bus (recurso de `events:PutEvents` do publicador). |
| <a name="output_bus_name"></a> [bus\_name](#output\_bus\_name) | Nome do event bus. |
| <a name="output_dead_letter_queue_arn"></a> [dead\_letter\_queue\_arn](#output\_dead\_letter\_queue\_arn) | ARN da DLQ de entrega. |
| <a name="output_dead_letter_queue_name"></a> [dead\_letter\_queue\_name](#output\_dead\_letter\_queue\_name) | Nome da DLQ de entrega. |
| <a name="output_maximum_retry_attempts"></a> [maximum\_retry\_attempts](#output\_maximum\_retry\_attempts) | Tentativas efetivas de entrega no target. |
| <a name="output_rule_arn"></a> [rule\_arn](#output\_rule\_arn) | ARN da regra (condição `aws:SourceArn` das policies das filas). |
<!-- END_TF_DOCS -->
