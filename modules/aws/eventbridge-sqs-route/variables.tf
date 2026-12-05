variable "bus_name" {
  nullable    = false
  type        = string
  description = "Nome do event bus customizado."
}

variable "rule_name" {
  nullable    = false
  type        = string
  description = "Nome da regra que roteia os eventos para a fila."
}

variable "event_sources" {
  nullable    = false
  type        = list(string)
  description = "Valores aceitos em `source` no event pattern."
  validation {
    condition     = length(var.event_sources) > 0
    error_message = "Informe ao menos uma origem: a regra não roteia todos os eventos do bus."
  }
}

variable "detail_types" {
  nullable    = false
  type        = list(string)
  description = "Valores aceitos em `detail-type` no event pattern."
  validation {
    condition     = length(var.detail_types) > 0
    error_message = "Informe ao menos um detail-type."
  }
}

variable "target_queue" {
  nullable = false
  type = object({
    url = string
    arn = string
  })
  description = "Fila SQS de destino (URL e ARN), por exemplo os outputs do módulo work-queue."
}

variable "dead_letter_queue_name" {
  nullable    = false
  type        = string
  description = "Nome da DLQ de entrega criada pelo módulo."
  validation {
    condition     = can(regex("^[A-Za-z0-9_-]{1,80}$", var.dead_letter_queue_name))
    error_message = "Nome de fila SQS inválido."
  }
}

variable "dead_letter_retention_seconds" {
  nullable    = false
  type        = number
  description = "Retenção da DLQ de entrega em segundos."
  default     = 345600
  validation {
    condition     = var.dead_letter_retention_seconds >= 60 && var.dead_letter_retention_seconds <= 1209600
    error_message = "Informe de 60 s a 14 dias."
  }
}

variable "maximum_retry_attempts" {
  nullable    = false
  type        = number
  description = "Tentativas de entrega do EventBridge antes da DLQ."
  default     = 5
  validation {
    condition     = var.maximum_retry_attempts >= 0 && var.maximum_retry_attempts <= 185 && floor(var.maximum_retry_attempts) == var.maximum_retry_attempts
    error_message = "Informe de 0 a 185 tentativas inteiras."
  }
}

variable "maximum_event_age_seconds" {
  nullable    = false
  type        = number
  description = "Idade máxima do evento para novas tentativas, em segundos."
  default     = 3600
  validation {
    condition     = var.maximum_event_age_seconds >= 60 && var.maximum_event_age_seconds <= 86400
    error_message = "Informe de 60 a 86400 segundos."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags adicionais dos recursos. Nulo quando o consumidor aplica as tags por `default_tags` no provider."
  default     = null
}
