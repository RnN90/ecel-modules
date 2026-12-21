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

variable "additional_routes" {
  type = map(object({
    queue_name                   = string
    included_event_types         = list(string)
    lock_duration                = optional(string, "PT1M")
    max_delivery_count           = optional(number, 10)
    default_message_ttl          = optional(string, "P1D")
    requires_duplicate_detection = optional(bool, false)
  }))
  description = "Rotas adicionais (fila Service Bus + role assignment + event subscription) no mesmo topic/namespace."
  default     = {}
  nullable    = false

  validation {
    condition = alltrue([
      for _, r in var.additional_routes : length(r.included_event_types) > 0 && r.queue_name != var.queue_name
    ])
    error_message = "Cada rota adicional deve possuir included_event_types não vazio e queue_name distinto da fila principal."
  }
}
