# AWS: `dynamodb-table`

## Visão geral e responsabilidade

Provisiona uma tabela Amazon DynamoDB em modo `PAY_PER_REQUEST` (on-demand) com partition key obrigatória, sort key opcional e Global Secondary Indexes (GSIs) opcionais.

- **Responsabilidade do módulo:** definição da tabela, esquema de atributos de chave e GSIs opcionais.
- **Fora do escopo:** Local Secondary Indexes, DynamoDB Streams, TTL, Point-in-Time Recovery (PITR) e chave KMS gerenciada pelo cliente (CMK) — podem ser avaliados como evolução compatível futura.

## Arquitetura e segurança

- Chaves tipadas e validadas (`S`, `N` ou `B`).
- Cada atributo de chave é declarado uma única vez, garantindo consistência de tipo entre a tabela base e eventuais GSIs.
- Projeção padrão dos GSIs é `KEYS_ONLY`, com suporte validado a `INCLUDE` (`non_key_attributes` obrigatório) e `ALL`.
- Criptografia em repouso padrão do serviço DynamoDB (chave gerenciada pela AWS).
- Declara `hashicorp/aws >= 6.73.0, < 7.0`; não configura `provider`, região nem credenciais.

## Considerações de FinOps

- Modo de cobrança fixo em `PAY_PER_REQUEST`, evitando custo fixo de capacidade provisionada ociosa para cargas intermitentes ou iniciais.
- Projeções de GSI limitadas por padrão (`KEYS_ONLY`) reduzem consumo de armazenamento e escrita replicada.

## Contrato e uso

Referencie o módulo pelo commit SHA completo de 40 caracteres associado a um release aprovado:

```hcl
module "table" {
  source = "git::https://github.com/RnN90/ecel-modules.git//modules/aws/dynamodb-table?ref=<sha-de-40-caracteres>"

  name      = "${local.prefix}-shipments"
  hash_key  = { name = "pk", type = "S" }
  range_key = { name = "sk", type = "S" }
}
```

Exemplo de índice esparso opcional (somente itens com `list_pk` entram no índice):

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

- O input `tags` é opcional (`null` por padrão), compatível com consumidores que utilizam `default_tags` no provider AWS.
- O exemplo reproduzível está em [`examples/basic`](examples/basic/main.tf) e é planejado pelo `terraform test`.
- O `.terraform.lock.hcl` deste diretório fixa os providers usados nos testes do catálogo; o consumidor mantém seu próprio lockfile.

## Testes e maturidade

- **Estado de maturidade:** `CONTRACT VALIDATED` (conforme o [Modelo de Maturidade](../../../docs/MATURITY_MODEL.md)).
- **Testes do catálogo (`tests/contract.tftest.hcl`):** 11 runs `plan-only` com `mock_provider` (tabela com/sem sort key, com/sem GSIs, recusa de tipos/chaves/projeções inválidos e `example_basic`). Não há teste de integração cloud executado diretamente pelo catálogo.

## Fonte, consumidores e histórico

- **Fonte oficial da implementação:** `ecel-modules` (`modules/aws/dynamodb-table`).
- **Consumidores conhecidos:** `ecel-aws-001-serverless-logistics` (`AWS-001`).
- **Histórico de desenvolvimento e homologação:** extraído inicialmente de `AWS-001` (`aws_dynamodb_table.shipments` do root), onde foi homologado indiretamente em ciclos reais de Deploy e Cleanup do consumidor; evoluído posteriormente na `v0.3.0` com suporte opcional a `global_secondary_indexes` e output `index_arns`.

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
