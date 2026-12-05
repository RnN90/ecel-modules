variable "name_prefix" {
  type        = string
  description = "Prefixo do nome do APIM; o sufixo `-api-<8 hex>` muda a cada ciclo de provisionamento."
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

variable "publisher_name" {
  type        = string
  description = "Nome do publicador do APIM."
  nullable    = false
}

variable "publisher_email" {
  type        = string
  description = "E-mail do publicador do APIM."
  nullable    = false
}

variable "api" {
  type = object({
    name         = string
    display_name = string
    path         = string
  })
  description = "API HTTPS sem subscription key; o acesso é controlado pela policy."
  nullable    = false
}

variable "backend_url" {
  type        = string
  description = "URL HTTPS do backend."
  nullable    = false
  validation {
    condition     = startswith(var.backend_url, "https://")
    error_message = "O backend precisa ser HTTPS."
  }
}

variable "operation" {
  type = object({
    id           = string
    display_name = string
    method       = string
    url_template = string
  })
  description = "Operação única exposta pela API."
  nullable    = false
}

variable "policy_xml" {
  type        = string
  description = "Policy XML da API (por exemplo, validate-jwt e autenticação gerenciada no backend)."
  nullable    = false
  validation {
    condition     = strcontains(var.policy_xml, "<policies>")
    error_message = "Informe um documento de policy do APIM."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags do workload."
  nullable    = false
}
