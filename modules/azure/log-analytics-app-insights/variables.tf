variable "workspace_name" {
  type        = string
  description = "Nome do Log Analytics workspace."
  nullable    = false
}

variable "application_insights_name" {
  type        = string
  description = "Nome do componente Application Insights."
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

variable "retention_in_days" {
  type        = number
  description = "Retenção do workspace em dias."
  default     = 30
  nullable    = false
  validation {
    condition     = var.retention_in_days >= 30 && var.retention_in_days <= 730
    error_message = "Informe de 30 a 730 dias."
  }
}

variable "daily_quota_gb" {
  type        = number
  description = "Cota diária de ingestão do workspace em GB (limite de custo)."
  default     = 0.5
  nullable    = false
  validation {
    condition     = var.daily_quota_gb > 0
    error_message = "A cota diária é obrigatória: informe um valor positivo."
  }
}

variable "daily_data_cap_in_gb" {
  type        = number
  description = "Teto diário de dados do Application Insights em GB."
  default     = 1
  nullable    = false
  validation {
    condition     = var.daily_data_cap_in_gb > 0
    error_message = "O teto diário é obrigatório: informe um valor positivo."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags do workload."
  nullable    = false
}
