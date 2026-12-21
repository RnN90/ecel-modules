# Contrato do módulo com provider mock (plan-only, sem credenciais nem integração cloud).
# Run vindo do AZURE-001 (terraform/environments/lab/tests/deadletter_scope.tftest.hcl). Mudaram só o endereço
# da fila (azurerm_servicebus_queue.this) e os inputs de negócio, agora explícitos.
# Event Grid exige a role de dead-letter na storage account dedicada (AZURE-001 ADR-003); o escopo de container é recusado.
mock_provider "azurerm" {
  override_during = plan

  mock_resource "azurerm_eventgrid_topic" {
    defaults = {
      id       = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-ecel-azure001-lab/providers/Microsoft.EventGrid/topics/t"
      identity = { principal_id = "00000000-0000-0000-0000-0000000000e1", tenant_id = "00000000-0000-0000-0000-00000000000b" }
    }
  }
  mock_resource "azurerm_servicebus_namespace" {
    defaults = { id = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-ecel-azure001-lab/providers/Microsoft.ServiceBus/namespaces/n" }
  }
  mock_resource "azurerm_servicebus_queue" {
    defaults = { id = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-ecel-azure001-lab/providers/Microsoft.ServiceBus/namespaces/n/queues/q" }
  }
  mock_resource "azurerm_storage_account" {
    defaults = { id = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-ecel-azure001-lab/providers/Microsoft.Storage/storageAccounts/staz001dltest" }
  }
  mock_resource "azurerm_storage_container" {
    defaults = { id = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-ecel-azure001-lab/providers/Microsoft.Storage/storageAccounts/staz001dltest/blobServices/default/containers/event-delivery-deadletters" }
  }
  mock_resource "azurerm_role_assignment" {
    defaults = { id = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-ecel-azure001-lab/providers/Microsoft.Storage/storageAccounts/staz001dltest/providers/Microsoft.Authorization/roleAssignments/00000000-0000-0000-0000-0000000000f1" }
  }
  mock_resource "azurerm_eventgrid_event_subscription" {
    defaults = { id = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-ecel-azure001-lab/providers/Microsoft.EventGrid/topics/t/providers/Microsoft.EventGrid/eventSubscriptions/shipments" }
  }
}

run "deadletter_role_on_dedicated_account" {
  # Provider simulado com ids válidos conhecidos no plan; nenhuma chamada à API.
  command = plan
  variables {
    name_prefix              = "ecelaz001-test"
    location                 = "eastus2"
    resource_group_name      = "rg-ecel-azure001-lab"
    dead_letter_account_name = "staz001dltest"
    tags                     = {}
    queue_name               = "shipments"
    subscription_name        = "shipments"
    included_event_types     = ["shipment.status.updated"]
  }

  assert {
    condition = (
      azurerm_role_assignment.deadletter_delivery.scope == azurerm_storage_account.delivery.id &&
      azurerm_role_assignment.deadletter_delivery.scope != azurerm_storage_container.deadletters.id &&
      azurerm_role_assignment.deadletter_delivery.role_definition_name == "Storage Blob Data Contributor" &&
      azurerm_role_assignment.deadletter_delivery.principal_id == azurerm_eventgrid_topic.events.identity[0].principal_id
    )
    error_message = "Dead-letter: Storage Blob Data Contributor da identidade do topic na storage account dedicada, não no container."
  }

  assert {
    condition = (
      azurerm_role_assignment.queue_delivery.scope == azurerm_servicebus_queue.this.id &&
      azurerm_storage_account.delivery.shared_access_key_enabled == false
    )
    error_message = "Assignment da fila, Shared Key e firewall da conta de dead-letter inalterados."
  }

  assert {
    condition     = azurerm_eventgrid_topic.events.local_auth_enabled == false && azurerm_servicebus_namespace.bus.local_auth_enabled == false
    error_message = "Local auth desabilitada no Event Grid topic e no Service Bus (a ci-plan lista chaves só pelo refresh do AzureRM)."
  }
}

run "subscription_is_filtered" {
  command = plan
  variables {
    name_prefix              = "ecelaz001-test"
    location                 = "eastus2"
    resource_group_name      = "rg-ecel-azure001-lab"
    dead_letter_account_name = "staz001dltest"
    tags                     = {}
    queue_name               = "shipments"
    subscription_name        = "shipments"
    included_event_types     = []
  }
  expect_failures = [var.included_event_types]
}

run "example_basic" {
  command = plan
  module {
    source = "./examples/basic"
  }
  assert {
    condition     = module.transport.queue_name == "example-events"
    error_message = "O exemplo básico precisa planejar o transporte."
  }
}

run "additional_routes_supported" {
  command = plan
  variables {
    name_prefix              = "ecelaz001-test"
    location                 = "eastus2"
    resource_group_name      = "rg-ecel-azure001-lab"
    dead_letter_account_name = "staz001dltest"
    tags                     = {}
    queue_name               = "orders"
    subscription_name        = "orders"
    included_event_types     = ["dcep.order.created.v1"]
    additional_routes = {
      payments = {
        queue_name           = "payments"
        included_event_types = ["dcep.payment.authorized.v1", "dcep.payment.declined.v1"]
      }
    }
  }

  assert {
    condition     = length(azurerm_servicebus_queue.additional) == 1 && length(azurerm_eventgrid_event_subscription.additional) == 1
    error_message = "Rota adicional deve criar fila e event subscription filtrada."
  }
}

run "reject_duplicate_additional_queue_name" {
  command = plan
  variables {
    name_prefix              = "ecelaz001-test"
    location                 = "eastus2"
    resource_group_name      = "rg-ecel-azure001-lab"
    dead_letter_account_name = "staz001dltest"
    tags                     = {}
    queue_name               = "orders"
    subscription_name        = "orders"
    included_event_types     = ["dcep.order.created.v1"]
    additional_routes = {
      dup = {
        queue_name           = "orders"
        included_event_types = ["dcep.order.confirmed.v1"]
      }
    }
  }
  expect_failures = [var.additional_routes]
}
