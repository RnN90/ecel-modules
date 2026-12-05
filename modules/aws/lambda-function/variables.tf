variable "name" {
  nullable    = false
  type        = string
  description = "Nome da função, da role IAM e do sufixo do log group `/aws/lambda/<name>`."
  validation {
    condition     = can(regex("^[A-Za-z0-9_-]{1,64}$", var.name))
    error_message = "Nome inválido para função Lambda e role IAM (até 64 caracteres)."
  }
}

variable "role_path" {
  nullable    = false
  type        = string
  description = "Path da role IAM, alinhado à permissions boundary da plataforma."
  validation {
    condition     = can(regex("^/([A-Za-z0-9_+=,.@-]+/)*$", var.role_path))
    error_message = "Path IAM inválido: deve começar e terminar com '/'."
  }
}

variable "permissions_boundary_arn" {
  nullable    = false
  type        = string
  description = "ARN da permissions boundary obrigatória da role da função."
  validation {
    condition     = can(regex("^arn:aws[a-z-]*:iam::[0-9]{12}:policy/.+$", var.permissions_boundary_arn))
    error_message = "Informe o ARN de uma managed policy IAM como boundary."
  }
}

variable "region" {
  nullable    = false
  type        = string
  description = "Região permitida na condição `aws:RequestedRegion` das permissões de X-Ray."
  validation {
    condition     = can(regex("^[a-z]{2}(-[a-z]+)+-[0-9]$", var.region))
    error_message = "Região AWS inválida."
  }
}

variable "policy_statements" {
  nullable = false
  type = list(object({
    actions  = list(string)
    resource = string
  }))
  description = "Permissões adicionais (sempre Allow), cada uma com ações e um recurso explícito; curingas são recusados."
  default     = []
  validation {
    condition = alltrue([
      for statement in var.policy_statements :
      length(statement.actions) > 0 && statement.resource != "*" && alltrue([for action in statement.actions : !strcontains(action, "*")])
    ])
    error_message = "Cada permissão precisa de ações explícitas, sem curingas, e de um recurso específico."
  }
}

variable "handler" {
  nullable    = false
  type        = string
  description = "Entrypoint da função no pacote (por exemplo `handlers.ingest`)."
}

variable "runtime" {
  nullable    = false
  type        = string
  description = "Runtime gerenciado da função."
  default     = "python3.13"
}

variable "package_path" {
  nullable    = false
  type        = string
  description = "Caminho local do ZIP reprodutível da função; o hash do arquivo dispara o update do código."
}

variable "timeout_seconds" {
  nullable    = false
  type        = number
  description = "Timeout da função em segundos."
  validation {
    condition     = var.timeout_seconds >= 1 && var.timeout_seconds <= 900 && floor(var.timeout_seconds) == var.timeout_seconds
    error_message = "Informe segundos inteiros de 1 a 900."
  }
}

variable "memory_size" {
  nullable    = false
  type        = number
  description = "Memória da função em MB."
  default     = 128
  validation {
    condition     = var.memory_size >= 128 && var.memory_size <= 10240 && floor(var.memory_size) == var.memory_size
    error_message = "Informe MB inteiros de 128 a 10240."
  }
}

variable "reserved_concurrent_executions" {
  nullable    = false
  type        = number
  description = "Concorrência reservada: limita custo e o impacto sobre a cota da conta."
  validation {
    condition     = var.reserved_concurrent_executions >= 1 && floor(var.reserved_concurrent_executions) == var.reserved_concurrent_executions
    error_message = "Informe um limite inteiro de pelo menos 1 execução."
  }
}

variable "environment_variables" {
  nullable    = false
  type        = map(string)
  description = "Variáveis de ambiente não sensíveis da função."
  default     = {}
}

variable "log_retention_days" {
  nullable    = false
  type        = number
  description = "Retenção do log group da função em dias."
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
