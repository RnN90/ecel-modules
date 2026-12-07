# AWS dynamodb-table

Tabela DynamoDB on-demand (`PAY_PER_REQUEST`) com partition key, sort key e índices secundários globais opcionais.

- **Origem:** AWS-001, `aws_dynamodb_table.shipments` do root, homologado em ciclos reais de Deploy e Cleanup.
- **Contrato:**
  - Cobrança on-demand fixa: sem capacidade provisionada nem auto scaling.
  - Chaves declaradas com tipo validado (S, N ou B).
  - Índices secundários globais opcionais, sem nenhum por padrão. Cada atributo de chave é declarado uma vez, com o mesmo tipo na tabela e nos índices. A projeção padrão é `KEYS_ONLY`.
  - Criptografia em repouso padrão do DynamoDB (chave gerenciada pela AWS), como no LAB homologado.
- **Fora do escopo:** índices secundários locais, streams, TTL, PITR e chave KMS do cliente. Entram como adição compatível quando um consumidor precisar.
- **Providers:** declara `aws >= 6.73.0, < 7.0`; o módulo não configura provider, região nem credenciais. O `.terraform.lock.hcl` deste diretório fixa os providers usados pelos testes do catálogo; o consumidor usa o próprio lockfile.
- **Testes:** `tests/contract.tftest.hcl`, plan-only com provider mock: contrato com e sem sort key, com e sem índices, recusa de tipos, chaves e projeções inválidos e o exemplo. Não há teste de integração cloud no catálogo; a integração é comprovada pelo ciclo de Deploy e Cleanup do LAB consumidor.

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

Índice esparso: só os itens que têm `list_pk` entram nele.

```hcl
  global_secondary_indexes = {
    shipments-by-id = {
      hash_key           = { name = "list_pk", type = "S" }
      range_key          = { name = "pk", type = "S" }
      projection_type    = "INCLUDE"
      non_key_attributes = ["status", "sequence"]
    }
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
| <a name="input_global_secondary_indexes"></a> [global\_secondary\_indexes](#input\_global\_secondary\_indexes) | Índices secundários globais por nome: chaves com tipo (S, N ou B) e projeção. `non_key_attributes` só com INCLUDE. | <pre>map(object({<br/>    hash_key           = object({ name = string, type = string })<br/>    range_key          = optional(object({ name = string, type = string }))<br/>    projection_type    = optional(string, "KEYS_ONLY")<br/>    non_key_attributes = optional(set(string))<br/>  }))</pre> | `{}` | no |
| <a name="input_hash_key"></a> [hash\_key](#input\_hash\_key) | Partition key: nome e tipo (S, N ou B). | <pre>object({<br/>    name = string<br/>    type = string<br/>  })</pre> | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Nome da tabela. | `string` | n/a | yes |
| <a name="input_range_key"></a> [range\_key](#input\_range\_key) | Sort key opcional: nome e tipo (S, N ou B). | <pre>object({<br/>    name = string<br/>    type = string<br/>  })</pre> | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags adicionais dos recursos. Nulo quando o consumidor aplica as tags por `default_tags` no provider. | `map(string)` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | ARN da tabela (recurso das permissões de item). |
| <a name="output_billing_mode"></a> [billing\_mode](#output\_billing\_mode) | Modo de cobrança efetivo (sempre PAY\_PER\_REQUEST). |
| <a name="output_index_arns"></a> [index\_arns](#output\_index\_arns) | ARN de cada índice secundário global, por nome (recurso das permissões de Query). |
| <a name="output_name"></a> [name](#output\_name) | Nome da tabela. |
<!-- END_TF_DOCS -->
