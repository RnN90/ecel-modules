locals {
  effective_dns_prefix = var.dns_prefix == null && var.dns_prefix_private_cluster == null ? var.name : var.dns_prefix
  system_node_count    = var.system_node_pool.auto_scaling_enabled ? var.system_node_pool.node_count : coalesce(var.system_node_pool.node_count, 2)
  needs_client_config  = var.azure_ad_rbac != null && var.azure_ad_rbac.tenant_id == null && length(var.azure_ad_rbac.admin_group_object_ids) == 0
}

data "azurerm_client_config" "current" {
  count = local.needs_client_config ? 1 : 0
}

resource "azurerm_kubernetes_cluster" "this" {
  name                                = var.name
  location                            = var.location
  resource_group_name                 = var.resource_group_name
  dns_prefix                          = var.dns_prefix_private_cluster == null ? local.effective_dns_prefix : null
  dns_prefix_private_cluster          = var.dns_prefix_private_cluster
  kubernetes_version                  = var.kubernetes_version
  sku_tier                            = var.sku_tier
  support_plan                        = var.support_plan
  node_resource_group                 = var.node_resource_group
  private_cluster_enabled             = var.api_server.private_cluster_enabled
  private_dns_zone_id                 = var.api_server.private_cluster_enabled ? var.api_server.private_dns_zone_id : null
  private_cluster_public_fqdn_enabled = var.api_server.private_cluster_enabled ? var.api_server.private_cluster_public_fqdn_enabled : false
  role_based_access_control_enabled   = true
  local_account_disabled              = var.local_account_disabled
  oidc_issuer_enabled                 = var.oidc_issuer_enabled
  workload_identity_enabled           = var.workload_identity_enabled
  azure_policy_enabled                = var.azure_policy_enabled
  run_command_enabled                 = var.run_command_enabled
  disk_encryption_set_id              = var.disk_encryption_set_id
  automatic_upgrade_channel           = var.automatic_upgrade_channel
  node_os_upgrade_channel             = var.node_os_upgrade_channel
  image_cleaner_enabled               = var.image_cleaner_enabled
  image_cleaner_interval_hours        = var.image_cleaner_interval_hours
  tags                                = var.tags

  default_node_pool {
    name                         = var.system_node_pool.name
    vm_size                      = var.system_node_pool.vm_size
    vnet_subnet_id               = var.system_node_pool.vnet_subnet_id
    pod_subnet_id                = var.system_node_pool.pod_subnet_id
    node_count                   = local.system_node_count
    auto_scaling_enabled         = var.system_node_pool.auto_scaling_enabled
    min_count                    = var.system_node_pool.auto_scaling_enabled ? var.system_node_pool.min_count : null
    max_count                    = var.system_node_pool.auto_scaling_enabled ? var.system_node_pool.max_count : null
    zones                        = length(var.system_node_pool.zones) > 0 ? var.system_node_pool.zones : null
    os_disk_size_gb              = var.system_node_pool.os_disk_size_gb
    os_disk_type                 = var.system_node_pool.os_disk_type
    os_sku                       = var.system_node_pool.os_sku
    kubelet_disk_type            = var.system_node_pool.kubelet_disk_type
    max_pods                     = var.system_node_pool.max_pods
    only_critical_addons_enabled = var.system_node_pool.only_critical_addons_enabled
    host_encryption_enabled      = var.system_node_pool.host_encryption_enabled
    fips_enabled                 = var.system_node_pool.fips_enabled
    node_public_ip_enabled       = var.system_node_pool.node_public_ip_enabled
    node_labels                  = var.system_node_pool.node_labels
    scale_down_mode              = var.system_node_pool.scale_down_mode
    temporary_name_for_rotation  = var.system_node_pool.temporary_name_for_rotation
    orchestrator_version         = var.system_node_pool.orchestrator_version
    tags                         = var.tags

    upgrade_settings {
      max_surge                     = var.system_node_pool.upgrade_settings.max_surge
      drain_timeout_in_minutes      = var.system_node_pool.upgrade_settings.drain_timeout_in_minutes
      node_soak_duration_in_minutes = var.system_node_pool.upgrade_settings.node_soak_duration_in_minutes
    }
  }

  identity {
    type         = var.identity.type
    identity_ids = length(var.identity.identity_ids) > 0 ? var.identity.identity_ids : null
  }

  node_provisioning_profile {
    mode = "Manual"
  }

  dynamic "kubelet_identity" {
    for_each = var.kubelet_identity != null ? [var.kubelet_identity] : []
    content {
      client_id                 = kubelet_identity.value.client_id
      object_id                 = kubelet_identity.value.object_id
      user_assigned_identity_id = kubelet_identity.value.user_assigned_identity_id
    }
  }

  dynamic "azure_active_directory_role_based_access_control" {
    for_each = var.azure_ad_rbac != null ? [var.azure_ad_rbac] : []
    content {
      azure_rbac_enabled     = azure_active_directory_role_based_access_control.value.azure_rbac_enabled
      admin_group_object_ids = length(azure_active_directory_role_based_access_control.value.admin_group_object_ids) > 0 ? azure_active_directory_role_based_access_control.value.admin_group_object_ids : null
      tenant_id              = azure_active_directory_role_based_access_control.value.tenant_id != null ? azure_active_directory_role_based_access_control.value.tenant_id : (local.needs_client_config ? data.azurerm_client_config.current[0].tenant_id : null)
    }
  }

  dynamic "api_server_access_profile" {
    for_each = length(var.api_server.authorized_ip_ranges) > 0 ? [var.api_server.authorized_ip_ranges] : []
    content {
      authorized_ip_ranges = api_server_access_profile.value
    }
  }

  network_profile {
    network_plugin      = var.network.network_plugin
    network_plugin_mode = var.network.network_plugin == "azure" ? var.network.network_plugin_mode : null
    network_data_plane  = var.network.network_data_plane
    network_policy      = var.network.network_policy != "none" ? var.network.network_policy : null
    outbound_type       = var.network.outbound_type
    load_balancer_sku   = var.network.load_balancer_sku
    service_cidr        = var.network.service_cidr
    dns_service_ip      = var.network.dns_service_ip
    pod_cidr            = (var.network.network_plugin == "kubenet" || var.network.network_plugin_mode == "overlay") ? var.network.pod_cidr : null
  }

  storage_profile {
    disk_driver_enabled         = var.storage_profile.disk_driver_enabled
    file_driver_enabled         = var.storage_profile.file_driver_enabled
    blob_driver_enabled         = var.storage_profile.blob_driver_enabled
    snapshot_controller_enabled = var.storage_profile.snapshot_controller_enabled
  }

  dynamic "key_vault_secrets_provider" {
    for_each = var.key_vault_secrets_provider.enabled ? [var.key_vault_secrets_provider] : []
    content {
      secret_rotation_enabled  = key_vault_secrets_provider.value.secret_rotation_enabled
      secret_rotation_interval = key_vault_secrets_provider.value.secret_rotation_interval
    }
  }

  dynamic "microsoft_defender" {
    for_each = var.microsoft_defender_log_analytics_workspace_id != null ? [var.microsoft_defender_log_analytics_workspace_id] : []
    content {
      log_analytics_workspace_id = microsoft_defender.value
    }
  }

  dynamic "oms_agent" {
    for_each = var.oms_agent != null ? [var.oms_agent] : []
    content {
      log_analytics_workspace_id      = oms_agent.value.log_analytics_workspace_id
      msi_auth_for_monitoring_enabled = oms_agent.value.msi_auth_for_monitoring_enabled
      retina_flow_logs_enabled        = oms_agent.value.retina_flow_logs_enabled
    }
  }

  dynamic "monitor_metrics" {
    for_each = var.monitor_metrics != null ? [var.monitor_metrics] : []
    content {
      annotations_allowed = monitor_metrics.value.annotations_allowed
      labels_allowed      = monitor_metrics.value.labels_allowed
    }
  }

  dynamic "maintenance_window_auto_upgrade" {
    for_each = var.maintenance_window_auto_upgrade != null ? [var.maintenance_window_auto_upgrade] : []
    content {
      frequency    = maintenance_window_auto_upgrade.value.frequency
      interval     = maintenance_window_auto_upgrade.value.interval
      duration     = maintenance_window_auto_upgrade.value.duration
      day_of_week  = maintenance_window_auto_upgrade.value.day_of_week
      day_of_month = maintenance_window_auto_upgrade.value.day_of_month
      week_index   = maintenance_window_auto_upgrade.value.week_index
      start_time   = maintenance_window_auto_upgrade.value.start_time
      utc_offset   = maintenance_window_auto_upgrade.value.utc_offset
    }
  }

  dynamic "maintenance_window_node_os" {
    for_each = var.maintenance_window_node_os != null ? [var.maintenance_window_node_os] : []
    content {
      frequency    = maintenance_window_node_os.value.frequency
      interval     = maintenance_window_node_os.value.interval
      duration     = maintenance_window_node_os.value.duration
      day_of_week  = maintenance_window_node_os.value.day_of_week
      day_of_month = maintenance_window_node_os.value.day_of_month
      week_index   = maintenance_window_node_os.value.week_index
      start_time   = maintenance_window_node_os.value.start_time
      utc_offset   = maintenance_window_node_os.value.utc_offset
    }
  }

  lifecycle {
    precondition {
      condition     = !contains(keys(var.user_node_pools), var.system_node_pool.name)
      error_message = "Nenhuma chave em user_node_pools pode colidir com o nome do system_node_pool."
    }

    precondition {
      condition     = var.kubelet_identity == null || can(regex("UserAssigned", var.identity.type))
      error_message = "kubelet_identity explícito exige que o cluster utilize identity.type contendo 'UserAssigned'."
    }

    precondition {
      condition     = !var.local_account_disabled || var.azure_ad_rbac != null
      error_message = "local_account_disabled = true exige azure_ad_rbac habilitado (não nulo)."
    }

    precondition {
      condition     = var.dns_prefix_private_cluster == null || var.api_server.private_cluster_enabled
      error_message = "dns_prefix_private_cluster só pode ser utilizado quando api_server.private_cluster_enabled = true."
    }

    precondition {
      condition     = !(var.dns_prefix != null && var.dns_prefix_private_cluster != null)
      error_message = "Informe apenas dns_prefix ou dns_prefix_private_cluster, nunca ambos simultaneamente."
    }
  }
}

resource "azurerm_kubernetes_cluster_node_pool" "user" {
  for_each = var.user_node_pools

  name                        = each.key
  kubernetes_cluster_id       = azurerm_kubernetes_cluster.this.id
  vm_size                     = each.value.vm_size
  vnet_subnet_id              = coalesce(each.value.vnet_subnet_id, var.system_node_pool.vnet_subnet_id)
  pod_subnet_id               = each.value.pod_subnet_id
  mode                        = each.value.mode
  node_count                  = each.value.auto_scaling_enabled ? each.value.node_count : coalesce(each.value.node_count, 1)
  auto_scaling_enabled        = each.value.auto_scaling_enabled
  min_count                   = each.value.auto_scaling_enabled ? each.value.min_count : null
  max_count                   = each.value.auto_scaling_enabled ? each.value.max_count : null
  zones                       = length(each.value.zones) > 0 ? each.value.zones : null
  os_disk_size_gb             = each.value.os_disk_size_gb
  os_disk_type                = each.value.os_disk_type
  os_sku                      = each.value.os_sku
  kubelet_disk_type           = each.value.kubelet_disk_type
  max_pods                    = each.value.max_pods
  priority                    = each.value.priority
  eviction_policy             = each.value.priority == "Spot" ? coalesce(each.value.eviction_policy, "Delete") : null
  spot_max_price              = each.value.priority == "Spot" ? each.value.spot_max_price : null
  host_encryption_enabled     = each.value.host_encryption_enabled
  fips_enabled                = each.value.fips_enabled
  node_public_ip_enabled      = each.value.node_public_ip_enabled
  node_labels                 = each.value.node_labels
  node_taints                 = length(each.value.node_taints) > 0 ? each.value.node_taints : null
  scale_down_mode             = each.value.scale_down_mode
  orchestrator_version        = each.value.orchestrator_version
  temporary_name_for_rotation = each.value.temporary_name_for_rotation
  tags                        = merge(var.tags, each.value.tags)

  dynamic "upgrade_settings" {
    for_each = each.value.priority == "Regular" ? [each.value.upgrade_settings] : []
    content {
      max_surge                     = upgrade_settings.value.max_surge
      drain_timeout_in_minutes      = upgrade_settings.value.drain_timeout_in_minutes
      node_soak_duration_in_minutes = upgrade_settings.value.node_soak_duration_in_minutes
    }
  }
}

resource "azurerm_monitor_diagnostic_setting" "this" {
  count = var.diagnostic_settings != null ? 1 : 0

  name                       = var.diagnostic_settings.name
  target_resource_id         = azurerm_kubernetes_cluster.this.id
  log_analytics_workspace_id = var.diagnostic_settings.log_analytics_workspace_id
  storage_account_id         = var.diagnostic_settings.storage_account_id

  dynamic "enabled_log" {
    for_each = var.diagnostic_settings.log_categories
    content {
      category = enabled_log.value
    }
  }

  dynamic "enabled_metric" {
    for_each = var.diagnostic_settings.metric_categories
    content {
      category = enabled_metric.value
    }
  }
}
