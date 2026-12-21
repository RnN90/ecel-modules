# Contrato do módulo com provider mock (plan-only, sem credenciais nem integração cloud).
# O primeiro run veio do AZURE-001 (terraform/environments/lab/tests/deadletter_scope.tftest.hcl); só os inputs de
# negócio, agora explícitos, foram acrescentados.
mock_provider "azurerm" {
  override_during = plan
}

run "cosmos_local_auth_disabled" {
  command = plan
  variables {
    account_name        = "ecelaz001-test-db"
    resource_group_name = "rg-ecel-azure001-lab"
    location            = "eastus2"
    subnet_id           = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/net/providers/Microsoft.Network/virtualNetworks/v/subnets/s"
    tags                = {}
    database_name       = "logistics"
    container_name      = "shipments"
    partition_key_path  = "/shipment_id"
    writer_role_name    = "ecelaz001-test-db-shipment-writer"
  }

  assert {
    condition     = azurerm_cosmosdb_account.db.local_authentication_enabled == false && azurerm_cosmosdb_account.db.access_key_metadata_writes_enabled == false
    error_message = "Local auth desabilitada no Cosmos DB (a ci-plan lista chaves só pelo refresh do AzureRM)."
  }
}

run "network_and_roles_contract" {
  command = plan
  variables {
    account_name        = "ecelaz001-test-db"
    resource_group_name = "rg-ecel-azure001-lab"
    location            = "eastus2"
    subnet_id           = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/net/providers/Microsoft.Network/virtualNetworks/v/subnets/s"
    tags                = {}
    database_name       = "logistics"
    container_name      = "shipments"
    partition_key_path  = "/shipment_id"
    writer_role_name    = "ecelaz001-test-db-shipment-writer"
  }
  assert {
    condition     = azurerm_cosmosdb_account.db.is_virtual_network_filter_enabled && azurerm_cosmosdb_account.db.network_acl_bypass_for_azure_services == false && azurerm_cosmosdb_account.db.minimal_tls_version == "Tls12" && contains([for c in azurerm_cosmosdb_account.db.capabilities : c.name], "EnableServerless")
    error_message = "Conta serverless, filtrada por VNet, sem bypass e com TLS 1.2."
  }
  assert {
    condition     = contains(azurerm_cosmosdb_sql_container.this.partition_key_paths, "/shipment_id") && length(azurerm_cosmosdb_sql_container.this.partition_key_paths) == 1
    error_message = "Partition key informada."
  }
  assert {
    condition     = toset(flatten([for p in azurerm_cosmosdb_sql_role_definition.metadata.permissions : tolist(p.data_actions)])) == toset(["Microsoft.DocumentDB/databaseAccounts/readMetadata"])
    error_message = "Role de metadata somente leitura."
  }
  assert {
    condition     = !contains(flatten([for p in azurerm_cosmosdb_sql_role_definition.writer.permissions : tolist(p.data_actions)]), "Microsoft.DocumentDB/databaseAccounts/sqlDatabases/containers/items/delete")
    error_message = "Role de escrita sem delete."
  }
}

run "example_basic" {
  command = plan
  module {
    source = "./examples/basic"
  }
  assert {
    condition     = module.store.container == "items"
    error_message = "O exemplo básico precisa planejar a conta."
  }
}

run "additional_containers_and_negative_validation" {
  command = plan
  variables {
    account_name        = "ecelaz001-test-db"
    resource_group_name = "rg-ecel-azure001-lab"
    location            = "eastus2"
    subnet_id           = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/net/providers/Microsoft.Network/virtualNetworks/v/subnets/s"
    tags                = {}
    database_name       = "commerce"
    container_name      = "orders"
    partition_key_path  = "/order_id"
    writer_role_name    = "ecelaz001-test-db-writer"
    additional_containers = {
      catalog = { partition_key_path = "/product_id" }
      outbox  = { partition_key_path = "/order_id", default_ttl = 86400 }
    }
  }

  assert {
    condition     = length(azurerm_cosmosdb_sql_container.additional) == 2
    error_message = "Devem ser criados 2 containers adicionais além do container principal."
  }
}

run "reject_duplicate_additional_container_name" {
  command = plan
  variables {
    account_name        = "ecelaz001-test-db"
    resource_group_name = "rg-ecel-azure001-lab"
    location            = "eastus2"
    subnet_id           = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/net/providers/Microsoft.Network/virtualNetworks/v/subnets/s"
    tags                = {}
    database_name       = "commerce"
    container_name      = "orders"
    partition_key_path  = "/order_id"
    writer_role_name    = "ecelaz001-test-db-writer"
    additional_containers = {
      orders = { partition_key_path = "/order_id" }
    }
  }
  expect_failures = [var.additional_containers]
}
