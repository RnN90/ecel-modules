variable "account_name" {
  type        = string
  description = "Nome da conta Cosmos DB e prefixo da role de metadata."
  nullable    = false
}

variable "resource_group_name" {
  type        = string
  description = "Resource group existente do workload."
  nullable    = false
}

variable "location" {
  type        = string
  description = "Região única da conta (sem zona redundante)."
  nullable    = false
}

variable "subnet_id" {
  type        = string
  description = "Subnet com service endpoint Cosmos; única origem de rede permitida."
  nullable    = false
}

variable "database_name" {
  type        = string
  description = "Nome do database SQL."
  nullable    = false
}

variable "container_name" {
  type        = string
  description = "Nome do container SQL."
  nullable    = false
}

variable "partition_key_path" {
  type        = string
  description = "Partition key do container (por exemplo `/shipment_id`)."
  nullable    = false
  validation {
    condition     = can(regex("^/[A-Za-z0-9_]+$", var.partition_key_path))
    error_message = "Informe um caminho simples iniciado por '/'."
  }
}

variable "writer_role_name" {
  type        = string
  description = "Nome da role de dados com leitura, criação e substituição de itens."
  nullable    = false
}

variable "tags" {
  type        = map(string)
  description = "Tags do workload."
  nullable    = false
}

variable "additional_containers" {
  type = map(object({
    partition_key_path = string
    default_ttl        = optional(number)
  }))
  description = "Containers SQL adicionais na mesma conta/database Cosmos DB Serverless (mantém `container_name` principal intacto)."
  default     = {}
  nullable    = false

  validation {
    condition = alltrue([
      for _, c in var.additional_containers : can(regex("^/[A-Za-z0-9_]+$", c.partition_key_path))
    ])
    error_message = "Cada container adicional deve informar partition_key_path simples iniciado por '/'."
  }

  validation {
    condition     = !contains(keys(var.additional_containers), var.container_name)
    error_message = "additional_containers não pode duplicar o nome do container principal (`container_name`)."
  }
}
