# AWS work-queue

Fila SQS standard de trabalho com DLQ dedicada, para um consumidor Lambda com batching window zero.

- **Origem:** extraído sem alteração do AWS-001 (`terraform/modules/work-queue`), homologado em ciclos reais de Deploy e Cleanup.
- **Contrato:**
  - SSE gerenciado pelo SQS nas duas filas.
  - Redrive para a DLQ após 5 recebimentos.
  - A DLQ aceita redrive somente da fila de origem (`byQueue`).
  - Visibilidade de `max(60, 6 × consumer_timeout_seconds)` segundos.
  - Retenção de 1 dia na fila e de 4 dias na DLQ.
- **Fora do escopo:**
  - policies de recurso (quem envia para a fila);
  - event source mapping;
  - alarmes;
  - DLQs de entrega de outros serviços.
  
  Esses itens pertencem à composição do LAB.
- **Providers:** o módulo declara `aws >= 6.73.0, < 7.0` e não configura provider, região nem credenciais. O `.terraform.lock.hcl` deste diretório fixa o provider usado pelos testes do catálogo; o consumidor usa o próprio lockfile.
- **Testes:** `tests/contract.tftest.hcl`, plan-only com provider mock (contrato, nome e timeout inválidos e o exemplo). Não há teste de integração cloud no catálogo; a integração é comprovada pelo ciclo de Deploy e Cleanup do LAB consumidor.

## Uso

Referencie o módulo pelo SHA completo do commit do release aprovado, nunca por branch ou tag:

```hcl
module "queue" {
  source = "git::https://github.com/RnN90/ecel-modules.git//modules/aws/work-queue?ref=<sha-de-40-caracteres>"

  name                     = "ecel-aws-001-lab-work"
  consumer_timeout_seconds = 5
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
| [aws_sqs_queue.dlq](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sqs_queue) | resource |
| [aws_sqs_queue.work](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sqs_queue) | resource |
| [aws_sqs_queue_redrive_allow_policy.dlq](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sqs_queue_redrive_allow_policy) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_consumer_timeout_seconds"></a> [consumer\_timeout\_seconds](#input\_consumer\_timeout\_seconds) | Timeout da função consumidora em segundos, com batching window zero. | `number` | `5` | no |
| <a name="input_name"></a> [name](#input\_name) | Nome da fila standard, com espaço para o sufixo da DLQ. | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags do ambiente consumidor. | `map(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | ARN da fila de trabalho para targets e event source mappings. |
| <a name="output_dlq_arn"></a> [dlq\_arn](#output\_dlq\_arn) | ARN da DLQ de processamento para inventário e redrive. |
| <a name="output_dlq_name"></a> [dlq\_name](#output\_dlq\_name) | Nome da DLQ de processamento para métricas SQS. |
| <a name="output_url"></a> [url](#output\_url) | URL da fila de trabalho para policies de recurso. |
<!-- END_TF_DOCS -->
