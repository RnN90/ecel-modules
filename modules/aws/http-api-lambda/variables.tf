variable "name" {
  nullable    = false
  type        = string
  description = "Nome da HTTP API."
}

variable "access_log_group_name" {
  nullable    = false
  type        = string
  description = "Nome do log group dos access logs do stage."
  validation {
    condition     = can(regex("^[A-Za-z0-9_./#-]{1,512}$", var.access_log_group_name))
    error_message = "Nome de log group inválido."
  }
}

variable "stage_name" {
  nullable    = false
  type        = string
  description = "Nome do stage com auto deploy."
  validation {
    condition     = can(regex("^[A-Za-z0-9_-]{1,128}$", var.stage_name))
    error_message = "Nome de stage inválido."
  }
}

variable "route_key" {
  nullable    = false
  type        = string
  description = "Rota única no formato `MÉTODO /caminho` (por exemplo `POST /shipment-events`)."
  validation {
    condition     = can(regex("^(GET|POST|PUT|PATCH|DELETE) /[A-Za-z0-9._~/{}-]*$", var.route_key))
    error_message = "Informe método e caminho explícitos; ANY e $default não fazem parte do contrato."
  }
}

variable "function_name" {
  nullable    = false
  type        = string
  description = "Nome da função Lambda integrada."
}

variable "function_invoke_arn" {
  nullable    = false
  type        = string
  description = "ARN de invocação da função Lambda integrada."
}

variable "permission_statement_id" {
  nullable    = false
  type        = string
  description = "Statement ID da permissão de invocação na função."
}

variable "source_account" {
  nullable    = false
  type        = string
  description = "Conta que origina a invocação da função pela API."
  validation {
    condition     = can(regex("^[0-9]{12}$", var.source_account))
    error_message = "Informe o ID de conta AWS de 12 dígitos."
  }
}

variable "throttling_rate_limit" {
  nullable    = false
  type        = number
  description = "Limite de requisições por segundo das rotas do stage."
  validation {
    condition     = var.throttling_rate_limit > 0
    error_message = "O throttling é obrigatório (maior que zero)."
  }
}

variable "throttling_burst_limit" {
  nullable    = false
  type        = number
  description = "Burst máximo das rotas do stage."
  validation {
    condition     = var.throttling_burst_limit >= 1 && floor(var.throttling_burst_limit) == var.throttling_burst_limit
    error_message = "Informe um burst inteiro de pelo menos 1."
  }
}

variable "log_retention_days" {
  nullable    = false
  type        = number
  description = "Retenção dos access logs em dias."
  default     = 7
  validation {
    condition     = contains([1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365], var.log_retention_days)
    error_message = "Retenção não suportada pelo CloudWatch Logs nesta faixa."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags adicionais dos recursos. Nulo quando o consumidor aplica as tags por `default_tags` no provider."
  default     = null
}
