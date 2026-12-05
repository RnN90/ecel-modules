variable "name" {
  nullable    = false
  type        = string
  description = "Nome da tabela."
  validation {
    condition     = can(regex("^[A-Za-z0-9_.-]{3,255}$", var.name))
    error_message = "Nome de tabela DynamoDB inválido."
  }
}

variable "hash_key" {
  nullable = false
  type = object({
    name = string
    type = string
  })
  description = "Partition key: nome e tipo (S, N ou B)."
  validation {
    condition     = contains(["S", "N", "B"], var.hash_key.type)
    error_message = "Tipo de chave deve ser S, N ou B."
  }
}

variable "range_key" {
  type = object({
    name = string
    type = string
  })
  description = "Sort key opcional: nome e tipo (S, N ou B)."
  default     = null
  validation {
    condition     = var.range_key == null || contains(["S", "N", "B"], try(var.range_key.type, ""))
    error_message = "Tipo de chave deve ser S, N ou B."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags adicionais dos recursos. Nulo quando o consumidor aplica as tags por `default_tags` no provider."
  default     = null
}
