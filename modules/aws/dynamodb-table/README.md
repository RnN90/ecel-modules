# AWS dynamodb-table

Tabela DynamoDB on-demand (`PAY_PER_REQUEST`) com partition key e sort key opcional.

- **Origem:** AWS-001, `aws_dynamodb_table.shipments` do root, homologado em ciclos reais de Deploy e Cleanup.
- **Contrato:**
  - Cobrança on-demand fixa: sem capacidade provisionada nem auto scaling.
  - Chaves declaradas com tipo validado (S, N ou B).
  - Criptografia em repouso padrão do DynamoDB (chave gerenciada pela AWS), como no LAB homologado.
- **Fora do escopo:** índices secundários, streams, TTL, PITR e chave KMS do cliente. Entram como adição compatível quando um consumidor precisar.
- **Providers:** declara `aws >= 6.73.0, < 7.0`; o módulo não configura provider, região nem credenciais. O `.terraform.lock.hcl` deste diretório fixa os providers usados pelos testes do catálogo; o consumidor usa o próprio lockfile.
- **Testes:** `tests/contract.tftest.hcl`, plan-only com provider mock: contrato com e sem sort key, recusa de tipo inválido e o exemplo. Não há teste de integração cloud no catálogo; a integração é comprovada pelo ciclo de Deploy e Cleanup do LAB consumidor.

## Uso

Referencie o módulo pelo SHA completo do commit do release aprovado, nunca por branch ou tag:

```hcl
module "table" {
  source = "git::https://github.com/RnN90/ecel-modules.git//modules/aws/dynamodb-table?ref=<sha-de-40-caracteres>"

  name      = "${local.prefix}-shipments"
  hash_key  = { name = "pk", type = "S" }
  range_key = { name = "sk", type = "S" }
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
| [aws_dynamodb_table.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/dynamodb_table) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_hash_key"></a> [hash\_key](#input\_hash\_key) | Partition key: nome e tipo (S, N ou B). | <pre>object({<br/>    name = string<br/>    type = string<br/>  })</pre> | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Nome da tabela. | `string` | n/a | yes |
| <a name="input_range_key"></a> [range\_key](#input\_range\_key) | Sort key opcional: nome e tipo (S, N ou B). | <pre>object({<br/>    name = string<br/>    type = string<br/>  })</pre> | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags adicionais dos recursos. Nulo quando o consumidor aplica as tags por `default_tags` no provider. | `map(string)` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | ARN da tabela (recurso das permissões de item). |
| <a name="output_billing_mode"></a> [billing\_mode](#output\_billing\_mode) | Modo de cobrança efetivo (sempre PAY\_PER\_REQUEST). |
| <a name="output_name"></a> [name](#output\_name) | Nome da tabela. |
<!-- END_TF_DOCS -->
