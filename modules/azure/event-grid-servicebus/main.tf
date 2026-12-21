resource "azurerm_eventgrid_topic" "events" {
  name                = "${var.name_prefix}-events"
  resource_group_name = var.resource_group_name
  location            = var.location
  input_schema        = "CloudEventSchemaV1_0"
  local_auth_enabled  = false
  minimum_tls_version = "1.2"
  tags                = var.tags

  identity {
    type = "SystemAssigned"
  }
}

resource "azurerm_servicebus_namespace" "bus" {
  name                = "${var.name_prefix}-bus"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = "Standard"
  local_auth_enabled  = false
  minimum_tls_version = "1.2"
  tags                = var.tags
}

resource "azurerm_servicebus_queue" "this" {
  name                                 = var.queue_name
  namespace_id                         = azurerm_servicebus_namespace.bus.id
  lock_duration                        = "PT1M"
  max_delivery_count                   = 10
  default_message_ttl                  = "P1D"
  dead_lettering_on_message_expiration = true
  requires_duplicate_detection         = false
  requires_session                     = false
}

resource "azurerm_storage_account" "delivery" {
  name                             = var.dead_letter_account_name
  resource_group_name              = var.resource_group_name
  location                         = var.location
  account_kind                     = "StorageV2"
  account_tier                     = "Standard"
  account_replication_type         = "LRS"
  min_tls_version                  = "TLS1_2"
  https_traffic_only_enabled       = true
  shared_access_key_enabled        = false
  default_to_oauth_authentication  = true
  allow_nested_items_to_be_public  = false
  is_hns_enabled                   = false
  local_user_enabled               = false
  cross_tenant_replication_enabled = false
  tags                             = var.tags

  network_rules {
    default_action = "Deny"
    # Event Grid é um serviço confiável. O acesso continua condicionado ao RBAC do container.
    bypass = ["AzureServices"]
  }
}

resource "azurerm_storage_container" "deadletters" {
  name                  = var.dead_letter_container_name
  storage_account_id    = azurerm_storage_account.delivery.id
  container_access_type = "private"
}

resource "azurerm_role_assignment" "queue_delivery" {
  scope                = azurerm_servicebus_queue.this.id
  role_definition_name = "Azure Service Bus Data Sender"
  principal_id         = azurerm_eventgrid_topic.events.identity[0].principal_id
  principal_type       = "ServicePrincipal"
}

# Event Grid valida a identidade de dead-letter na storage account (documentação oficial: "Storage Blob Data
# Contributor role on the storage account used for dead-lettering"); o escopo de container é recusado na criação
# da subscription. A conta é dedicada ao dead-letter desta subscription e só tem este container (AZURE-001 ADR-003).
resource "azurerm_role_assignment" "deadletter_delivery" {
  scope                = azurerm_storage_account.delivery.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_eventgrid_topic.events.identity[0].principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_eventgrid_event_subscription" "this" {
  name                  = var.subscription_name
  scope                 = azurerm_eventgrid_topic.events.id
  service_bus_queue_id  = azurerm_servicebus_queue.this.id
  event_delivery_schema = "CloudEventSchemaV1_0"
  included_event_types  = var.included_event_types

  delivery_identity {
    type = "SystemAssigned"
  }

  dead_letter_identity {
    type = "SystemAssigned"
  }

  storage_blob_dead_letter_destination {
    storage_account_id          = azurerm_storage_account.delivery.id
    storage_blob_container_name = azurerm_storage_container.deadletters.name
  }

  retry_policy {
    max_delivery_attempts = 10
    event_time_to_live    = 1440
  }

  depends_on = [azurerm_role_assignment.queue_delivery, azurerm_role_assignment.deadletter_delivery]
}

resource "azurerm_servicebus_queue" "additional" {
  for_each = var.additional_routes

  name                                 = each.value.queue_name
  namespace_id                         = azurerm_servicebus_namespace.bus.id
  lock_duration                        = each.value.lock_duration
  max_delivery_count                   = each.value.max_delivery_count
  default_message_ttl                  = each.value.default_message_ttl
  dead_lettering_on_message_expiration = true
  requires_duplicate_detection         = each.value.requires_duplicate_detection
  requires_session                     = false
}

resource "azurerm_role_assignment" "additional_queue_delivery" {
  for_each = var.additional_routes

  scope                = azurerm_servicebus_queue.additional[each.key].id
  role_definition_name = "Azure Service Bus Data Sender"
  principal_id         = azurerm_eventgrid_topic.events.identity[0].principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_eventgrid_event_subscription" "additional" {
  for_each = var.additional_routes

  name                  = each.key
  scope                 = azurerm_eventgrid_topic.events.id
  service_bus_queue_id  = azurerm_servicebus_queue.additional[each.key].id
  event_delivery_schema = "CloudEventSchemaV1_0"
  included_event_types  = each.value.included_event_types

  delivery_identity {
    type = "SystemAssigned"
  }

  dead_letter_identity {
    type = "SystemAssigned"
  }

  storage_blob_dead_letter_destination {
    storage_account_id          = azurerm_storage_account.delivery.id
    storage_blob_container_name = azurerm_storage_container.deadletters.name
  }

  retry_policy {
    max_delivery_attempts = 10
    event_time_to_live    = 1440
  }

  depends_on = [
    azurerm_role_assignment.additional_queue_delivery,
    azurerm_role_assignment.deadletter_delivery,
  ]
}
