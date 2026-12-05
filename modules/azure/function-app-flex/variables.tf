variable "name" {
  type        = string
  description = "Nome do Function App (site) e prefixo do plan e da identidade do host storage."
  nullable    = false
}

variable "resource_group_name" {
  type        = string
  description = "Resource group existente do workload."
  nullable    = false
}

variable "location" {
  type        = string
  description = "Região do workload."
  nullable    = false
}

variable "storage_name" {
  type        = string
  description = "Nome da Storage Account dedicada ao host e aos pacotes (3–24 minúsculas e dígitos)."
  nullable    = false
}

variable "subnet_id" {
  type        = string
  description = "Subnet delegada da VNet integration; também é a única origem permitida no firewall do storage."
  nullable    = false
}

variable "application_insights_connection_string" {
  description = "Connection string do Application Insights (ingestão autenticada por Entra)."
  type        = string
  sensitive   = true
}

variable "app_settings" {
  description = "App settings da aplicação; AzureWebJobsStorage* e AccountKey são recusados."
  type        = map(string)
  # O host storage é do módulo: só identidade gerenciada, nunca a connection string AzureWebJobsStorage.
  validation {
    condition = alltrue([
      for key, value in var.app_settings :
      !startswith(lower(key), "azurewebjobsstorage") && !strcontains(lower(value), "accountkey=")
    ])
    error_message = "AzureWebJobsStorage* e connection strings com AccountKey são proibidos em app_settings."
  }
}

variable "max_instances" {
  type        = number
  description = "Máximo de instâncias Flex do app."
  nullable    = false
}

variable "tags" {
  type        = map(string)
  description = "Tags do workload."
  nullable    = false
}

variable "apim_auth" {
  description = "Easy Auth restrito à identidade do APIM; nulo mantém o site sem acesso público."
  type = object({
    tenant_id      = string
    app_client_id  = string
    audience       = string
    apim_principal = string
  })
  default = null
}

# IP de egress do runner (sem prefixo) que pode chegar ao SCM. Com ele, o endpoint principal fica sem nenhuma
# regra Allow (default Deny) e o SCM aceita só esse /32, com regras independentes do endpoint principal.
variable "scm_allowed_ip" {
  description = "IPv4 do runner que publica por OneDeploy; nulo mantém o SCM sem acesso público."
  type        = string
  default     = null
  validation {
    condition     = var.scm_allowed_ip == null || can(cidrhost("${var.scm_allowed_ip}/32", 0))
    error_message = "Informe um IPv4 sem prefixo."
  }
}
