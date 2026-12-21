# Azure: `cosmos-sql-serverless`

## Visão geral e responsabilidade

Provisiona uma conta Azure Cosmos DB for NoSQL em modo Serverless restrita a uma subnet via VNet filter, com local auth desabilitada, SQL database, container e custom data-plane role definitions (escrita sem delete e leitura de metadata).

- **Responsabilidade do módulo:** conta Cosmos DB Serverless, database SQL, container e definições de roles customizadas de data plane (`writer` e `metadata`).
- **Fora do escopo:** role assignments (os principais pertencem à composição consumidora), políticas de backup customizadas e replicação multi-região.

## Arquitetura e segurança

- `local_authentication_disabled = true` e `access_key_metadata_writes_enabled = false`.
- TLS mínimo 1.2, consistência `Session` e região única sem redundância de zona.
- Isolamento de rede: `is_virtual_network_filter_enabled = true` restrito à `subnet_id` informada e sem bypass de serviços Azure (`network_acl_bypass_for_azure_services = false`).
- Roles customizadas atribuíveis no escopo da conta: escrita de dados (leitura, criação e substituição de itens, sem exclusão) e leitura de metadata.
- Declara `hashicorp/azurerm >= 5.14.0, < 6.0`; não configura `provider`, região nem credenciais.

## Considerações de FinOps

- Capacidade `EnableServerless` em região única sem redundância de zona, evitando custo fixo de RU/s provisionados para cargas variáveis.

## Contrato e uso

Referencie o módulo pelo commit SHA completo de 40 caracteres associado a um release aprovado:

```hcl
module "shipments" {
  source = "git::https://github.com/RnN90/ecel-modules.git//modules/azure/cosmos-sql-serverless?ref=<sha-de-40-caracteres>"

  account_name        = "${local.prefix}-db"
  location            = local.location
  resource_group_name = local.resource_group_name
  subnet_id           = var.workload_subnet_id
  database_name       = "logistics"
  container_name      = "shipments"
  partition_key_path  = "/shipment_id"
  writer_role_name    = "${local.prefix}-db-shipment-writer"
  tags                = local.tags
}
```

- O exemplo reproduzível está em [`examples/basic`](examples/basic/main.tf) e é planejado pelo `terraform test`.
- O `.terraform.lock.hcl` deste diretório fixa os providers usados nos testes do catálogo; o consumidor mantém seu próprio lockfile.

## Testes e maturidade

- **Estado de maturidade:** `CONTRACT VALIDATED` (conforme o [Modelo de Maturidade](../../../docs/MATURITY_MODEL.md)).
- **Testes do catálogo (`tests/contract.tftest.hcl`):** 3 runs `plan-only` com `mock_provider` (`cosmos_local_auth_disabled`, `network_and_roles_contract`, `example_basic`). Não há teste de integração cloud executado diretamente pelo catálogo.

## Fonte, consumidores e histórico

- **Fonte oficial da implementação:** `ecel-modules` (`modules/azure/cosmos-sql-serverless`).
- **Consumidores conhecidos:** `ecel-azure-001-serverless-logistics` (`AZURE-001`).
- **Histórico de desenvolvimento e homologação:** extraído inicialmente de `AZURE-001` (`terraform/modules/shipment-store`), onde foi homologado indiretamente em ciclos reais de Deploy e Cleanup do consumidor; database, container, partition key e nome da role de escrita foram parametrizados como inputs.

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
| [azurerm_cosmosdb_account.db](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cosmosdb_account) | resource |
| [azurerm_cosmosdb_sql_container.additional](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cosmosdb_sql_container) | resource |
| [azurerm_cosmosdb_sql_container.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cosmosdb_sql_container) | resource |
| [azurerm_cosmosdb_sql_database.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cosmosdb_sql_database) | resource |
| [azurerm_cosmosdb_sql_role_definition.metadata](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cosmosdb_sql_role_definition) | resource |
| [azurerm_cosmosdb_sql_role_definition.writer](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cosmosdb_sql_role_definition) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_account_name"></a> [account\_name](#input\_account\_name) | Nome da conta Cosmos DB e prefixo da role de metadata. | `string` | n/a | yes |
| <a name="input_additional_containers"></a> [additional\_containers](#input\_additional\_containers) | Containers SQL adicionais na mesma conta/database Cosmos DB Serverless (mantém `container_name` principal intacto). | <pre>map(object({<br/>    partition_key_path = string<br/>    default_ttl        = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_container_name"></a> [container\_name](#input\_container\_name) | Nome do container SQL. | `string` | n/a | yes |
| <a name="input_database_name"></a> [database\_name](#input\_database\_name) | Nome do database SQL. | `string` | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Região única da conta (sem zona redundante). | `string` | n/a | yes |
| <a name="input_partition_key_path"></a> [partition\_key\_path](#input\_partition\_key\_path) | Partition key do container (por exemplo `/shipment_id`). | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group existente do workload. | `string` | n/a | yes |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | Subnet com service endpoint Cosmos; única origem de rede permitida. | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags do workload. | `map(string)` | n/a | yes |
| <a name="input_writer_role_name"></a> [writer\_role\_name](#input\_writer\_role\_name) | Nome da role de dados com leitura, criação e substituição de itens. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_account_id"></a> [account\_id](#output\_account\_id) | ID da conta (escopo da role de metadata). |
| <a name="output_account_name"></a> [account\_name](#output\_account\_name) | Nome da conta. |
| <a name="output_additional_containers"></a> [additional\_containers](#output\_additional\_containers) | Mapa dos containers adicionais criados (nome -> data\_scope). |
| <a name="output_container"></a> [container](#output\_container) | Nome do container. |
| <a name="output_data_scope"></a> [data\_scope](#output\_data\_scope) | Escopo do container para a role de dados. |
| <a name="output_database"></a> [database](#output\_database) | Nome do database. |
| <a name="output_endpoint"></a> [endpoint](#output\_endpoint) | Endpoint da conta. |
| <a name="output_metadata_role_id"></a> [metadata\_role\_id](#output\_metadata\_role\_id) | ID da role somente de leitura de metadata. |
| <a name="output_writer_role_id"></a> [writer\_role\_id](#output\_writer\_role\_id) | ID da role de dados de escrita de itens. |
<!-- END_TF_DOCS -->
