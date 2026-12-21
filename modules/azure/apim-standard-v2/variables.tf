variable "name" {
  type        = string
  description = "Nome da instância Azure API Management (1–50 caracteres alfanuméricos ou hífen, único globalmente)."
  nullable    = false

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-]{0,48}[a-zA-Z0-9]$", var.name))
    error_message = "O nome do APIM deve ter entre 2 e 50 caracteres alfanuméricos ou hífen, iniciando por letra."
  }
}

variable "resource_group_name" {
  type        = string
  description = "Nome do Resource Group existente onde o APIM será provisionado."
  nullable    = false
}

variable "location" {
  type        = string
  description = "Região Azure da instância APIM."
  nullable    = false
}

variable "publisher_name" {
  type        = string
  description = "Nome da organização publicadora exibido no portal e metadados do APIM."
  nullable    = false
}

variable "publisher_email" {
  type        = string
  description = "E-mail administrativo/operacional do publicador."
  nullable    = false

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.publisher_email))
    error_message = "Informe um endereço de e-mail válido para publisher_email."
  }
}

variable "sku_name" {
  type        = string
  description = "SKU e capacidade do APIM no tier Standard v2 (formato `StandardV2_<capacidade>`)."
  default     = "StandardV2_1"
  nullable    = false

  validation {
    condition     = can(regex("^StandardV2_[1-9][0-9]*$", var.sku_name))
    error_message = "Este módulo suporta exclusivamente o tier Standard v2 no formato `StandardV2_<capacidade>` (ex.: `StandardV2_1`)."
  }
}

variable "subnet_id" {
  type        = string
  description = "ID opcional da subnet delegada (`Microsoft.Web/serverFarms`) para Outbound VNet Integration (`virtual_network_type = External`)."
  default     = null
}

variable "identity" {
  type = object({
    type         = optional(string, "SystemAssigned")
    identity_ids = optional(list(string), [])
  })
  description = "Configuração de Managed Identity do APIM (`SystemAssigned`, `UserAssigned` ou `SystemAssigned, UserAssigned`)."
  default     = {}
  nullable    = false

  validation {
    condition = contains(
      ["SystemAssigned", "UserAssigned", "SystemAssigned, UserAssigned"],
      var.identity.type
    )
    error_message = "identity.type deve ser `SystemAssigned`, `UserAssigned` ou `SystemAssigned, UserAssigned`."
  }

  validation {
    condition = (
      !contains(["UserAssigned", "SystemAssigned, UserAssigned"], var.identity.type)
      || length(var.identity.identity_ids) > 0
    )
    error_message = "identity.identity_ids é obrigatório quando `UserAssigned` estiver habilitado."
  }
}

variable "min_api_version" {
  type        = string
  description = "Versão mínima opcional da API de gerenciamento do APIM (deixar null por padrão no StandardV2 para evitar drift de leitura)."
  default     = null
}

variable "client_certificate_enabled" {
  type        = bool
  description = "Habilita negociação de certificado de cliente (mTLS) no gateway."
  default     = false
  nullable    = false
}

variable "diagnostic_settings" {
  type = object({
    enabled                    = optional(bool, false)
    name                       = optional(string, "apim-diagnostics")
    log_analytics_workspace_id = optional(string)
  })
  description = "Encaminhamento opcional de logs (`GatewayLogs`, `DeveloperPortalAuditLogs`) e métricas do APIM para Log Analytics."
  default     = {}
  nullable    = false

  validation {
    condition     = !var.diagnostic_settings.enabled || (var.diagnostic_settings.log_analytics_workspace_id != null && trimspace(var.diagnostic_settings.log_analytics_workspace_id) != "")
    error_message = "diagnostic_settings.log_analytics_workspace_id é obrigatório quando diagnostic_settings.enabled = true."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags aplicadas aos recursos gerenciados pelo módulo."
  default     = {}
  nullable    = false
}
