# Exemplo Enterprise: BYO VNet, Private Cluster, Entra ID + Azure RBAC, Workload Identity,
# System + User Node Pools com autoscaling e observabilidade desacoplada.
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

  name                = "aks-ecel-enterprise"
  resource_group_name = "rg-ecel-aks-enterprise"
  location            = "eastus2"
  sku_tier            = "Standard"
  kubernetes_version  = "1.31"

  system_node_pool = {
    name                         = "system"
    vm_size                      = "Standard_D4s_v5"
    vnet_subnet_id               = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-net/providers/Microsoft.Network/virtualNetworks/vnet-ent/subnets/snet-aks-sys"
    auto_scaling_enabled         = true
    min_count                    = 2
    max_count                    = 4
    zones                        = ["1", "2", "3"]
    os_sku                       = "AzureLinux"
    only_critical_addons_enabled = true
  }

  user_node_pools = {
    apps = {
      vm_size              = "Standard_D4s_v5"
      vnet_subnet_id       = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-net/providers/Microsoft.Network/virtualNetworks/vnet-ent/subnets/snet-aks-apps"
      auto_scaling_enabled = true
      min_count            = 2
      max_count            = 10
      zones                = ["1", "2", "3"]
      os_sku               = "AzureLinux"
      node_labels          = { workload = "general" }
    }
    batch = {
      vm_size              = "Standard_D4s_v5"
      vnet_subnet_id       = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-net/providers/Microsoft.Network/virtualNetworks/vnet-ent/subnets/snet-aks-apps"
      auto_scaling_enabled = true
      min_count            = 0
      max_count            = 5
      priority             = "Spot"
      eviction_policy      = "Delete"
      spot_max_price       = -1
      node_taints          = ["kubernetes.azure.com/scalesetpriority=spot:NoSchedule"]
      node_labels          = { workload = "batch" }
    }
  }

  network = {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
    network_data_plane  = "cilium"
    network_policy      = "cilium"
    outbound_type       = "userDefinedRouting"
    service_cidr        = "10.240.0.0/16"
    dns_service_ip      = "10.240.0.10"
    pod_cidr            = "10.244.0.0/16"
  }

  api_server = {
    private_cluster_enabled = true
    private_dns_zone_id     = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-dns/providers/Microsoft.Network/privateDnsZones/privatelink.eastus2.azmk8s.io"
  }

  identity = {
    type         = "UserAssigned"
    identity_ids = ["/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-id/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-aks-cp"]
  }

  azure_ad_rbac = {
    azure_rbac_enabled     = true
    admin_group_object_ids = ["11111111-1111-1111-1111-111111111111"]
  }

  key_vault_secrets_provider = {
    enabled                 = true
    secret_rotation_enabled = true
  }

  oms_agent = {
    log_analytics_workspace_id      = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-obs/providers/Microsoft.OperationalInsights/workspaces/law-ecel"
    msi_auth_for_monitoring_enabled = true
  }

  monitor_metrics = {}

  diagnostic_settings = {
    log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-obs/providers/Microsoft.OperationalInsights/workspaces/law-ecel"
  }

  maintenance_window_auto_upgrade = {
    frequency   = "Weekly"
    interval    = 1
    duration    = 4
    day_of_week = "Sunday"
    start_time  = "02:00"
  }

  tags = {
    program     = "ECEL"
    environment = "production"
    cost_center = "platform"
  }
}

output "cluster_id" {
  description = "ID do cluster AKS enterprise."
  value       = module.aks.id
}

output "private_fqdn" {
  description = "FQDN privado do API Server."
  value       = module.aks.private_fqdn
}
