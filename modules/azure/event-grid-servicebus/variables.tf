variable "name_prefix" {
  type        = string
  description = "Prefixo do topic (`<prefixo>-events`) e do namespace Service Bus (`<prefixo>-bus`)."
  nullable    = false
}

variable "location" {
  type        = string
  description = "Região do workload."
  nullable    = false
}

variable "resource_group_name" {
  type        = string
  description = "Resource group existente do workload."
  nullable    = false
}

variable "dead_letter_account_name" {
  type        = string
  description = "Nome da Storage Account dedicada ao dead-letter da subscription (3–24 minúsculas e dígitos)."
  nullable    = false
  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.dead_letter_account_name))
    error_message = "Nome de Storage Account inválido."
  }
}

variable "dead_letter_container_name" {
  type        = string
  description = "Container privado de dead-letter."
  default     = "event-delivery-deadletters"
  nullable    = false
}

variable "queue_name" {
  type        = string
  description = "Nome da fila Service Bus de destino."
  nullable    = false
}

variable "subscription_name" {
  type        = string
  description = "Nome da event subscription do topic para a fila."
  nullable    = false
}

variable "included_event_types" {
  type        = list(string)
  description = "Tipos de evento CloudEvents entregues à fila."
  nullable    = false
  validation {
    condition     = length(var.included_event_types) > 0
    error_message = "Informe ao menos um tipo: a subscription não entrega todos os eventos do topic."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags do workload."
  nullable    = false
}
