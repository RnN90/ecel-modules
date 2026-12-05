# AWS dlq-alarm

Alarme CloudWatch que dispara com qualquer mensagem visível em uma DLQ SQS.

- **Origem:** AWS-001, `aws_cloudwatch_metric_alarm.dlq` do root, homologado em ciclos reais de Deploy e Cleanup.
- **Contrato:**
  - Métrica `ApproximateNumberOfMessagesVisible`, estatística `Maximum`, limiar 0 e `GreaterThanThreshold`.
  - Período de 60 s por padrão; ausência de dados não é falha (`notBreaching`).
- **Fora do escopo:** ações de notificação (SNS) e dashboards.
- **Providers:** declara `aws >= 6.73.0, < 7.0`; o módulo não configura provider, região nem credenciais. O `.terraform.lock.hcl` deste diretório fixa os providers usados pelos testes do catálogo; o consumidor usa o próprio lockfile.
- **Testes:** `tests/contract.tftest.hcl`, plan-only com provider mock: contrato do alarme, recusa de período inválido e o exemplo. Não há teste de integração cloud no catálogo; a integração é comprovada pelo ciclo de Deploy e Cleanup do LAB consumidor.

## Uso

Referencie o módulo pelo SHA completo do commit do release aprovado, nunca por branch ou tag:

```hcl
module "dlq_alarm" {
  source   = "git::https://github.com/RnN90/ecel-modules.git//modules/aws/dlq-alarm?ref=<sha-de-40-caracteres>"
  for_each = { processing = module.queue.dlq_name, delivery = module.events.dead_letter_queue_name }

  alarm_name = "${local.prefix}-${each.key}-dlq"
  queue_name = each.value
}
```

O exemplo executável está em [`examples/basic`](examples/basic/main.tf) e é planejado pelo `terraform test` do módulo.

O bloco abaixo é gerado pelo terraform-docs e verificado pelo gate `documentation`. Ele permanece no idioma emitido pela ferramenta e não deve ser editado manualmente.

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
