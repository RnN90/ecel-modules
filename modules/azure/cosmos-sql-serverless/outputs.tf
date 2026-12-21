output "endpoint" {
  description = "Endpoint da conta."
  value       = azurerm_cosmosdb_account.db.endpoint
}

output "account_id" {
  description = "ID da conta (escopo da role de metadata)."
  value       = azurerm_cosmosdb_account.db.id
}

output "account_name" {
  description = "Nome da conta."
  value       = azurerm_cosmosdb_account.db.name
}

output "database" {
  description = "Nome do database."
  value       = azurerm_cosmosdb_sql_database.this.name
}

output "container" {
  description = "Nome do container."
  value       = azurerm_cosmosdb_sql_container.this.name
}

output "data_scope" {
  description = "Escopo do container para a role de dados."
  value       = "${azurerm_cosmosdb_account.db.id}/dbs/${azurerm_cosmosdb_sql_database.this.name}/colls/${azurerm_cosmosdb_sql_container.this.name}"
}

output "writer_role_id" {
  description = "ID da role de dados de escrita de itens."
  value       = azurerm_cosmosdb_sql_role_definition.writer.id
}

output "metadata_role_id" {
  description = "ID da role somente de leitura de metadata."
  value       = azurerm_cosmosdb_sql_role_definition.metadata.id
}

output "additional_containers" {
  description = "Mapa dos containers adicionais criados (nome -> data_scope)."
  value = {
    for k, c in azurerm_cosmosdb_sql_container.additional :
    k => "${azurerm_cosmosdb_account.db.id}/dbs/${azurerm_cosmosdb_sql_database.this.name}/colls/${c.name}"
  }
}
