# Exemplo mínimo e econômico: Private Cluster com System Node Pool, Managed Identity e Secure Defaults.
terraform {
  required_version = ">= 1.15.8, < 2.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 5.14.0, < 6.0"
    }
  }
}

module "aks" {
  source = "../.."

  name                = "aks-ecel-basic"
  resource_group_name = "rg-ecel-aks-basic"
  location            = "eastus2"
  sku_tier            = "Free"

  system_node_pool = {
    vm_size        = "Standard_D2s_v5"
    vnet_subnet_id = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-net/providers/Microsoft.Network/virtualNetworks/vnet-basic/subnets/snet-aks"
    node_count     = 1
  }

  tags = {
    program     = "ECEL"
    environment = "homologation"
    managed_by  = "terraform"
  }
}

output "cluster_id" {
  description = "ID do cluster AKS provisionado."
  value       = module.aks.id
}

output "oidc_issuer_url" {
  description = "URL do OIDC Issuer para Workload Identity."
  value       = module.aks.oidc_issuer_url
}
