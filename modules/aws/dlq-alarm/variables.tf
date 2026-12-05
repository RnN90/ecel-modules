variable "alarm_name" {
  nullable    = false
  type        = string
  description = "Nome do alarme."
}

variable "queue_name" {
  nullable    = false
  type        = string
  description = "Nome da DLQ monitorada."
}

variable "period_seconds" {
  nullable    = false
  type        = number
  description = "Período de avaliação da métrica em segundos."
  default     = 60
  validation {
    condition     = contains([10, 30], var.period_seconds) || (var.period_seconds >= 60 && var.period_seconds % 60 == 0)
    error_message = "Use 10, 30 ou múltiplos de 60 segundos."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags adicionais dos recursos. Nulo quando o consumidor aplica as tags por `default_tags` no provider."
  default     = null
}
