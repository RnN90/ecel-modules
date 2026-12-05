output "topic_id" {
  description = "ID do Event Grid topic (escopo da role EventGrid Data Sender do publicador)."
  value       = azurerm_eventgrid_topic.events.id
}

output "topic_endpoint" {
  description = "Endpoint de publicação do topic."
  value       = azurerm_eventgrid_topic.events.endpoint
}

output "queue_id" {
  description = "ID da fila (escopo da role de leitura do consumidor)."
  value       = azurerm_servicebus_queue.this.id
}

output "queue_name" {
  description = "Nome da fila."
  value       = azurerm_servicebus_queue.this.name
}

output "namespace_fqdn" {
  description = "FQDN do namespace Service Bus."
  value       = "${azurerm_servicebus_namespace.bus.name}.servicebus.windows.net"
}
