# AWS: `dlq-alarm`

## Visão geral e responsabilidade

Provisiona um alarme CloudWatch que dispara quando há qualquer mensagem visível em uma Dead-Letter Queue (DLQ) SQS existente.

- **Responsabilidade do módulo:** criação do alarme `aws_cloudwatch_metric_alarm` sobre a métrica `ApproximateNumberOfMessagesVisible` da fila informada.
- **Fora do escopo:** criação da fila ou DLQ, tópicos/assinaturas SNS de notificação e dashboards — permanecem na composição consumidora.

## Arquitetura e segurança

- Métrica `ApproximateNumberOfMessagesVisible`, estatística `Maximum`, limiar `0` e operador `GreaterThanThreshold`.
- Período padrão de `60` segundos (`period_seconds`, validado para `>= 60` e múltiplo de `60`).
- `treat_missing_data = "notBreaching"`: ausência de pontos de métrica não gera falso alarme.
- Declara `hashicorp/aws >= 6.73.0, < 7.0`; não configura `provider`, região nem credenciais.

## Contrato e uso

Referencie o módulo pelo commit SHA completo de 40 caracteres associado a um release aprovado:

```hcl
module "dlq_alarm" {
  source   = "git::https://github.com/RnN90/ecel-modules.git//modules/aws/dlq-alarm?ref=<sha-de-40-caracteres>"
  for_each = { processing = module.queue.dlq_name, delivery = module.events.dead_letter_queue_name }

  alarm_name = "${local.prefix}-${each.key}-dlq"
  queue_name = each.value
}
```

- O input `tags` é opcional (`null` por padrão), permitindo que consumidores que utilizam `default_tags` no provider AWS herdem as tags sem conflito.
- O exemplo reproduzível está em [`examples/basic`](examples/basic/main.tf) e é planejado pelo `terraform test`.
- O `.terraform.lock.hcl` deste diretório fixa os providers usados nos testes do catálogo; o consumidor mantém seu próprio lockfile.

## Testes e maturidade

- **Estado de maturidade:** `CONTRACT VALIDATED` (conforme o [Modelo de Maturidade](../../../docs/MATURITY_MODEL.md)).
- **Testes do catálogo (`tests/contract.tftest.hcl`):** 3 runs `plan-only` com `mock_provider` (`alarm_contract`, `reject_bad_period`, `example_basic`). Não há teste de integração cloud executado diretamente pelo catálogo.

## Fonte, consumidores e histórico

- **Fonte oficial da implementação:** `ecel-modules` (`modules/aws/dlq-alarm`).
- **Consumidores conhecidos:** `ecel-aws-001-serverless-logistics` (`AWS-001`).
- **Histórico de desenvolvimento e homologação:** extraído inicialmente de `AWS-001` (`aws_cloudwatch_metric_alarm.dlq` do root), onde foi homologado indiretamente em ciclos reais de Deploy e Cleanup do consumidor.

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
| [aws_cloudwatch_metric_alarm.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_metric_alarm) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_alarm_name"></a> [alarm\_name](#input\_alarm\_name) | Nome do alarme. | `string` | n/a | yes |
| <a name="input_period_seconds"></a> [period\_seconds](#input\_period\_seconds) | Período de avaliação da métrica em segundos. | `number` | `60` | no |
| <a name="input_queue_name"></a> [queue\_name](#input\_queue\_name) | Nome da DLQ monitorada. | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags adicionais dos recursos. Nulo quando o consumidor aplica as tags por `default_tags` no provider. | `map(string)` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_alarm_arn"></a> [alarm\_arn](#output\_alarm\_arn) | ARN do alarme. |
| <a name="output_alarm_name"></a> [alarm\_name](#output\_alarm\_name) | Nome do alarme. |
<!-- END_TF_DOCS -->
