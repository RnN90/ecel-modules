# AWS: `work-queue`

## Visão geral e responsabilidade

Provisiona uma fila Amazon SQS standard de processamento com Dead-Letter Queue (DLQ) dedicada, voltada a consumidores com processamento assíncrono (como funções Lambda com batching window zero).

- **Responsabilidade do módulo:** fila principal SQS standard, DLQ dedicada, `redrive_policy` e `redrive_allow_policy` restrita à fila de origem.
- **Fora do escopo:** queue policies de envio/recebimento, event source mappings, alarmes de DLQ e DLQs de entrega de outros serviços — pertencem à composição consumidora.

## Arquitetura e segurança

- Criptografia Server-Side Encryption (SSE) gerenciada pelo SQS habilitada tanto na fila principal quanto na DLQ.
- Redrive para a DLQ configurado após `5` recebimentos (`maxReceiveCount = 5`).
- `redrive_allow_policy` na DLQ restrita à fila de origem (`redrivePermission = "byQueue"`).
- `visibility_timeout_seconds` calculado como `max(60, 6 × consumer_timeout_seconds)`.
- Declara `hashicorp/aws >= 6.73.0, < 7.0`; não configura `provider`, região nem credenciais.

## Considerações de FinOps

- Retenção de mensagens configurada em 1 dia (`86400` s) na fila principal e 4 dias (`345600` s) na DLQ, limitando armazenamento residual.

## Contrato e uso

Referencie o módulo pelo commit SHA completo de 40 caracteres associado a um release aprovado:

```hcl
module "queue" {
  source = "git::https://github.com/RnN90/ecel-modules.git//modules/aws/work-queue?ref=<sha-de-40-caracteres>"

  name                     = "${local.prefix}-work"
  consumer_timeout_seconds = 5
  tags                     = local.tags
}
```

- Diferentemente dos demais módulos AWS do catálogo, `tags` é obrigatório neste módulo (contrato preservado integralmente para compatibilidade retroativa).
- O exemplo reproduzível está em [`examples/basic`](examples/basic/main.tf) e é planejado pelo `terraform test`.
- O `.terraform.lock.hcl` deste diretório fixa os providers usados nos testes do catálogo; o consumidor mantém seu próprio lockfile.

## Testes e maturidade

- **Estado de maturidade:** `CONTRACT VALIDATED` (conforme o [Modelo de Maturidade](../../../docs/MATURITY_MODEL.md)).
- **Testes do catálogo (`tests/contract.tftest.hcl`):** 4 runs `plan-only` com `mock_provider` (`queue_contract`, `queue_reject_bad_name`, `queue_reject_bad_timeout`, `example_basic`). Não há teste de integração cloud executado diretamente pelo catálogo.

## Fonte, consumidores e histórico

- **Fonte oficial da implementação:** `ecel-modules` (`modules/aws/work-queue`).
- **Consumidores conhecidos:** `ecel-aws-001-serverless-logistics` (`AWS-001`).
- **Histórico de desenvolvimento e homologação:** extraído na `v0.1.0` sem alteração de HCL de `AWS-001` (`terraform/modules/work-queue`), onde foi homologado indiretamente em ciclos reais de Deploy e Cleanup do consumidor.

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
