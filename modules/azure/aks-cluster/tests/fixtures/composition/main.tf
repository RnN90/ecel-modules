# Fixture de composição (Nível 3): representa dependências externas nativas (VNet, Subnets,
# Managed Identity, Private DNS Zone e Log Analytics) conectadas ao módulo azure/aks-cluster.
terraform {
  required_version = ">= 1.15.8, < 2.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 5.14.0, < 6.0"
    }
  }
}

resource "azurerm_resource_group" "this" {
  name     = "rg-ecel-composition"
  location = "eastus2"
}

resource "azurerm_virtual_network" "this" {
  name                = "vnet-ecel-composition"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  address_space       = ["10.10.0.0/16"]
}

resource "azurerm_subnet" "aks_system" {
  name                 = "snet-aks-system"
  resource_group_name  = azurerm_resource_group.this.name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = ["10.10.1.0/24"]
}

resource "azurerm_subnet" "aks_apps" {
  name                 = "snet-aks-apps"
  resource_group_name  = azurerm_resource_group.this.name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = ["10.10.2.0/24"]
}

resource "azurerm_user_assigned_identity" "aks_cp" {
  name                = "id-aks-cp"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
}

resource "azurerm_private_dns_zone" "aks" {
  name                = "privatelink.eastus2.azmk8s.io"
  resource_group_name = azurerm_resource_group.this.name
}

resource "azurerm_log_analytics_workspace" "this" {
  name                = "law-ecel-composition"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

module "aks" {
  source = "../../.."

  name                = "aks-ecel-composition"
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  sku_tier            = "Standard"

  system_node_pool = {
    vm_size              = "Standard_D4s_v5"
    vnet_subnet_id       = azurerm_subnet.aks_system.id
    auto_scaling_enabled = true
    min_count            = 2
    max_count            = 3
  }

  user_node_pools = {
    apps = {
      vm_size              = "Standard_D4s_v5"
      vnet_subnet_id       = azurerm_subnet.aks_apps.id
      auto_scaling_enabled = true
      min_count            = 1
      max_count            = 4
    }
  }

  api_server = {
    private_cluster_enabled = true
    private_dns_zone_id     = azurerm_private_dns_zone.aks.id
  }

  identity = {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.aks_cp.id]
  }

  oms_agent = {
    log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id
  }

  diagnostic_settings = {
    log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id
  }
}

output "aks_id" {
  value = module.aks.id
}

output "aks_oidc_issuer_url" {
  value = module.aks.oidc_issuer_url
}

output "aks_identity_type" {
  value = module.aks.identity.type
}

output "aks_user_node_pools" {
  value = module.aks.user_node_pools
}
