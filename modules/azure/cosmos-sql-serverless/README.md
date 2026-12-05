# Azure cosmos-sql-serverless

Conta Cosmos DB for NoSQL serverless restrita a uma subnet, com database, container e roles de dados de escrita e de metadata.

- **Origem:** AZURE-001, `terraform/modules/shipment-store`, homologado em ciclos reais de Deploy e Cleanup. Database, container, partition key e nome da role de escrita, antes fixos na logística, viraram inputs.
- **Contrato:**
  - Local auth e escrita de metadata por chave desabilitadas; TLS 1.2; consistência Session; região única sem zona redundante.
  - Rede: filtro de VNet com a subnet informada e sem bypass de serviços Azure.
  - Roles customizadas: escrita (ler, criar e substituir itens, sem delete) e somente leitura de metadata, atribuíveis só na conta.
- **Fora do escopo:** as role assignments (o principal pertence à composição), backup e multi-região.
- **Providers:** declara `azurerm >= 5.14.0, < 6.0`; o módulo não configura provider, região nem credenciais. O `.terraform.lock.hcl` deste diretório fixa os providers usados pelos testes do catálogo; o consumidor usa o próprio lockfile.
- **Testes:** `tests/contract.tftest.hcl`, plan-only com provider mock: o run de local auth do AZURE-001, rede e roles e o exemplo. Não há teste de integração cloud no catálogo; a integração é comprovada pelo ciclo de Deploy e Cleanup do LAB consumidor.

## Uso

Referencie o módulo pelo SHA completo do commit do release aprovado, nunca por branch ou tag:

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

O exemplo executável está em [`examples/basic`](examples/basic/main.tf) e é planejado pelo `terraform test` do módulo.

O bloco abaixo é gerado pelo terraform-docs e verificado pelo gate `documentation`. Ele permanece no idioma emitido pela ferramenta e não deve ser editado manualmente.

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
| [azurerm_cosmosdb_sql_container.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cosmosdb_sql_container) | resource |
| [azurerm_cosmosdb_sql_database.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cosmosdb_sql_database) | resource |
| [azurerm_cosmosdb_sql_role_definition.metadata](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cosmosdb_sql_role_definition) | resource |
| [azurerm_cosmosdb_sql_role_definition.writer](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cosmosdb_sql_role_definition) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_account_name"></a> [account\_name](#input\_account\_name) | Nome da conta Cosmos DB e prefixo da role de metadata. | `string` | n/a | yes |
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
| <a name="output_container"></a> [container](#output\_container) | Nome do container. |
| <a name="output_data_scope"></a> [data\_scope](#output\_data\_scope) | Escopo do container para a role de dados. |
| <a name="output_database"></a> [database](#output\_database) | Nome do database. |
| <a name="output_endpoint"></a> [endpoint](#output\_endpoint) | Endpoint da conta. |
| <a name="output_metadata_role_id"></a> [metadata\_role\_id](#output\_metadata\_role\_id) | ID da role somente de leitura de metadata. |
| <a name="output_writer_role_id"></a> [writer\_role\_id](#output\_writer\_role\_id) | ID da role de dados de escrita de itens. |
<!-- END_TF_DOCS -->
