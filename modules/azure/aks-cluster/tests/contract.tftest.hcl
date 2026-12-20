# Nível 2 — Contract Testing (plan-only com mock_provider, sem credenciais nem integração cloud).
mock_provider "azurerm" {
  override_during = plan
  override_data {
    target = data.azurerm_client_config.current
    values = {
      tenant_id = "00000000-0000-0000-0000-000000000000"
    }
  }
  override_data {
    target = module.aks.data.azurerm_client_config.current
    values = {
      tenant_id = "00000000-0000-0000-0000-000000000000"
    }
  }
}

variables {
  name                = "aks-ecel-contract"
  resource_group_name = "rg-ecel-contract"
  location            = "eastus2"
  system_node_pool = {
    vm_size        = "Standard_D2s_v5"
    vnet_subnet_id = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-net/providers/Microsoft.Network/virtualNetworks/vnet/subnets/snet-sys"
  }
}

run "minimal_secure_defaults" {
  command = plan

  assert {
    condition = (
      azurerm_kubernetes_cluster.this.private_cluster_enabled == true &&
      azurerm_kubernetes_cluster.this.local_account_disabled == true &&
      azurerm_kubernetes_cluster.this.role_based_access_control_enabled == true &&
      azurerm_kubernetes_cluster.this.oidc_issuer_enabled == true &&
      azurerm_kubernetes_cluster.this.workload_identity_enabled == true &&
      azurerm_kubernetes_cluster.this.azure_policy_enabled == true &&
      azurerm_kubernetes_cluster.this.run_command_enabled == false &&
      azurerm_kubernetes_cluster.this.sku_tier == "Free"
    )
    error_message = "Defaults seguros obrigatórios do cluster AKS não foram aplicados."
  }

  assert {
    condition = (
      azurerm_kubernetes_cluster.this.network_profile[0].network_plugin == "azure" &&
      azurerm_kubernetes_cluster.this.network_profile[0].network_plugin_mode == "overlay" &&
      azurerm_kubernetes_cluster.this.network_profile[0].network_policy == "azure" &&
      azurerm_kubernetes_cluster.this.network_profile[0].load_balancer_sku == "standard" &&
      azurerm_kubernetes_cluster.this.default_node_pool[0].only_critical_addons_enabled == true &&
      azurerm_kubernetes_cluster.this.default_node_pool[0].node_public_ip_enabled == false &&
      azurerm_kubernetes_cluster.this.azure_active_directory_role_based_access_control[0].azure_rbac_enabled == true
    )
    error_message = "Defaults de rede, system pool ou Entra ID Azure RBAC divergentes."
  }

  assert {
    condition = (
      length(azurerm_kubernetes_cluster_node_pool.user) == 0 &&
      length(azurerm_monitor_diagnostic_setting.this) == 0
    )
    error_message = "Recursos opcionais não devem ser criados quando omitidos."
  }
}

run "enterprise_multi_pool_cilium_observability" {
  command = plan

  variables {
    sku_tier           = "Standard"
    kubernetes_version = "1.35"
    system_node_pool = {
      name                 = "system"
      vm_size              = "Standard_D4s_v5"
      vnet_subnet_id       = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-net/providers/Microsoft.Network/virtualNetworks/vnet/subnets/snet-sys"
      auto_scaling_enabled = true
      min_count            = 2
      max_count            = 4
      zones                = ["1", "2", "3"]
      os_sku               = "AzureLinux"
    }
    user_node_pools = {
      apps = {
        vm_size              = "Standard_D4s_v5"
        auto_scaling_enabled = true
        min_count            = 2
        max_count            = 8
        zones                = ["1", "2", "3"]
        node_labels          = { tier = "apps" }
      }
      spot = {
        vm_size              = "Standard_D4s_v5"
        auto_scaling_enabled = true
        min_count            = 0
        max_count            = 4
        priority             = "Spot"
        eviction_policy      = "Delete"
        spot_max_price       = -1
        node_taints          = ["kubernetes.azure.com/scalesetpriority=spot:NoSchedule"]
      }
    }
    network = {
      network_plugin      = "azure"
      network_plugin_mode = "overlay"
      network_data_plane  = "cilium"
      network_policy      = "cilium"
      outbound_type       = "userDefinedRouting"
    }
    identity = {
      type         = "UserAssigned"
      identity_ids = ["/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-id/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-aks"]
    }
    key_vault_secrets_provider = {
      enabled = true
    }
    oms_agent = {
      log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-obs/providers/Microsoft.OperationalInsights/workspaces/law"
    }
    monitor_metrics = {}
    diagnostic_settings = {
      log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-obs/providers/Microsoft.OperationalInsights/workspaces/law"
    }
    tags = {
      program = "ECEL"
    }
  }

  assert {
    condition = (
      length(azurerm_kubernetes_cluster_node_pool.user) == 2 &&
      contains(keys(azurerm_kubernetes_cluster_node_pool.user), "apps") &&
      contains(keys(azurerm_kubernetes_cluster_node_pool.user), "spot") &&
      azurerm_kubernetes_cluster_node_pool.user["spot"].priority == "Spot" &&
      length(azurerm_kubernetes_cluster_node_pool.user["spot"].upgrade_settings) == 0 &&
      azurerm_kubernetes_cluster.this.network_profile[0].network_data_plane == "cilium" &&
      azurerm_kubernetes_cluster.this.network_profile[0].network_policy == "cilium" &&
      length(azurerm_monitor_diagnostic_setting.this) == 1 &&
      length(output.user_node_pools) == 2
    )
    error_message = "Configuração enterprise com múltiplos pools, Cilium e observabilidade falhou no plano."
  }
}

run "public_cluster_with_restricted_ip_ranges" {
  command = plan

  variables {
    api_server = {
      private_cluster_enabled = false
      authorized_ip_ranges    = ["203.0.113.10/32"]
    }
  }

  assert {
    condition = (
      azurerm_kubernetes_cluster.this.private_cluster_enabled == false &&
      contains(azurerm_kubernetes_cluster.this.api_server_access_profile[0].authorized_ip_ranges, "203.0.113.10/32")
    )
    error_message = "Cluster público com IP restrito deve configurar api_server_access_profile."
  }
}

run "reject_public_cluster_without_ip_ranges" {
  command = plan
  variables {
    api_server = {
      private_cluster_enabled = false
      authorized_ip_ranges    = []
    }
  }
  expect_failures = [var.api_server]
}

run "reject_public_cluster_open_to_internet" {
  command = plan
  variables {
    api_server = {
      private_cluster_enabled = false
      authorized_ip_ranges    = ["0.0.0.0/0"]
    }
  }
  expect_failures = [var.api_server]
}

run "reject_private_cluster_with_authorized_ip_ranges" {
  command = plan
  variables {
    api_server = {
      private_cluster_enabled = true
      authorized_ip_ranges    = ["203.0.113.10/32"]
    }
  }
  expect_failures = [var.api_server]
}

run "reject_incompatible_cilium_with_azure_policy" {
  command = plan
  variables {
    network = {
      network_plugin     = "azure"
      network_data_plane = "cilium"
      network_policy     = "azure"
    }
  }
  expect_failures = [var.network]
}

run "reject_autoscaling_min_greater_than_max" {
  command = plan
  variables {
    system_node_pool = {
      vm_size              = "Standard_D2s_v5"
      vnet_subnet_id       = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-net/providers/Microsoft.Network/virtualNetworks/vnet/subnets/snet-sys"
      auto_scaling_enabled = true
      min_count            = 5
      max_count            = 2
    }
  }
  expect_failures = [var.system_node_pool]
}

run "reject_workload_identity_without_oidc" {
  command = plan
  variables {
    oidc_issuer_enabled       = false
    workload_identity_enabled = true
  }
  expect_failures = [var.workload_identity_enabled]
}

run "reject_spot_system_mode_in_user_pools" {
  command = plan
  variables {
    user_node_pools = {
      badspot = {
        vm_size  = "Standard_D4s_v5"
        mode     = "System"
        priority = "Spot"
      }
    }
  }
  expect_failures = [var.user_node_pools]
}

run "reject_pool_name_collision_with_system" {
  command = plan
  variables {
    user_node_pools = {
      system = {
        vm_size = "Standard_D4s_v5"
      }
    }
  }
  expect_failures = [azurerm_kubernetes_cluster.this]
}

run "reject_kubelet_identity_with_system_assigned" {
  command = plan
  variables {
    identity = {
      type = "SystemAssigned"
    }
    kubelet_identity = {
      client_id                 = "00000000-0000-0000-0000-000000000001"
      object_id                 = "00000000-0000-0000-0000-000000000002"
      user_assigned_identity_id = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-id/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-kubelet"
    }
  }
  expect_failures = [azurerm_kubernetes_cluster.this]
}

run "reject_local_account_disabled_without_entra_rbac" {
  command = plan
  variables {
    local_account_disabled = true
    azure_ad_rbac          = null
  }
  expect_failures = [azurerm_kubernetes_cluster.this]
}

run "reject_private_dns_prefix_on_public_cluster" {
  command = plan
  variables {
    dns_prefix_private_cluster = "aks-priv"
    api_server = {
      private_cluster_enabled = false
      authorized_ip_ranges    = ["203.0.113.10/32"]
    }
  }
  expect_failures = [azurerm_kubernetes_cluster.this]
}

run "reject_invalid_service_cidr" {
  command = plan
  variables {
    network = {
      service_cidr = "not-a-cidr"
    }
  }
  expect_failures = [var.network]
}

run "reject_b_series_system_node_pool" {
  command = plan
  variables {
    system_node_pool = {
      vm_size        = "Standard_B2s"
      vnet_subnet_id = "/subscriptions/00000000-0000-0000-0000-00000000000c/resourceGroups/rg-net/providers/Microsoft.Network/virtualNetworks/vnet/subnets/snet-sys"
    }
  }
  expect_failures = [var.system_node_pool]
}

run "reject_broad_authorized_ip_range" {
  command = plan
  variables {
    api_server = {
      private_cluster_enabled = false
      authorized_ip_ranges    = ["0.0.0.0/1"]
    }
  }
  expect_failures = [var.api_server]
}

run "plan_example_basic" {
  command = plan
  module {
    source = "./examples/basic"
  }
}

run "plan_example_enterprise" {
  command = plan
  module {
    source = "./examples/enterprise"
  }
}
