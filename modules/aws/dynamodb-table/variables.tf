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

variable "global_secondary_indexes" {
  nullable = false
  type = map(object({
    hash_key           = object({ name = string, type = string })
    range_key          = optional(object({ name = string, type = string }))
    projection_type    = optional(string, "KEYS_ONLY")
    non_key_attributes = optional(set(string))
  }))
  description = "Índices secundários globais por nome: chaves com tipo (S, N ou B) e projeção. `non_key_attributes` só com INCLUDE."
  default     = {}
  validation {
    condition     = alltrue([for name in keys(var.global_secondary_indexes) : can(regex("^[A-Za-z0-9_.-]{3,255}$", name))])
    error_message = "Nome de índice DynamoDB inválido."
  }
  validation {
    condition = alltrue(flatten([
      for index in var.global_secondary_indexes : [
        for key in [index.hash_key, index.range_key] : contains(["S", "N", "B"], key.type) if key != null
      ]
    ]))
    error_message = "Tipo de chave de índice deve ser S, N ou B."
  }
  validation {
    condition     = alltrue([for index in var.global_secondary_indexes : index.range_key == null || try(index.range_key.name, "") != index.hash_key.name])
    error_message = "Partition key e sort key do índice precisam ser atributos diferentes."
  }
  validation {
    condition = alltrue([
      for index in var.global_secondary_indexes : contains(["KEYS_ONLY", "INCLUDE", "ALL"], index.projection_type) &&
      (index.projection_type == "INCLUDE" ? try(length(index.non_key_attributes), 0) > 0 : index.non_key_attributes == null)
    ])
    error_message = "Projeção deve ser KEYS_ONLY, INCLUDE ou ALL, com non_key_attributes somente e sempre em INCLUDE."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags adicionais dos recursos. Nulo quando o consumidor aplica as tags por `default_tags` no provider."
  default     = null
}
