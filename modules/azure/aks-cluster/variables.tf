variable "name" {
  type        = string
  nullable    = false
  description = "Nome do cluster Azure Kubernetes Service (AKS)."

  validation {
    condition     = can(regex("^[a-zA-Z0-9][a-zA-Z0-9-]{0,61}[a-zA-Z0-9]$", var.name))
    error_message = "O nome do cluster AKS deve ter entre 2 e 63 caracteres alfanuméricos ou hífen, iniciando e terminando com caractere alfanumérico."
  }
}

variable "resource_group_name" {
  type        = string
  nullable    = false
  description = "Nome do Resource Group externo onde o cluster AKS será provisionado."

  validation {
    condition     = length(trimspace(var.resource_group_name)) > 0
    error_message = "O nome do Resource Group não pode ser vazio."
  }
}

variable "location" {
  type        = string
  nullable    = false
  description = "Região Azure onde o cluster AKS será provisionado."

  validation {
    condition     = length(trimspace(var.location)) > 0
    error_message = "A localização Azure não pode ser vazia."
  }
}

variable "dns_prefix" {
  type        = string
  default     = null
  nullable    = true
  description = "Prefixo DNS para o API Server público ou padrão do cluster. Quando nulo e dns_prefix_private_cluster não for informado, assume o nome do cluster."

  validation {
    condition     = var.dns_prefix == null || can(regex("^[a-zA-Z0-9][a-zA-Z0-9-]{0,52}[a-zA-Z0-9]$", var.dns_prefix))
    error_message = "O dns_prefix deve ter entre 2 e 54 caracteres alfanuméricos ou hífen, iniciando e terminando com caractere alfanumérico."
  }
}

variable "dns_prefix_private_cluster" {
  type        = string
  default     = null
  nullable    = true
  description = "Prefixo DNS específico para Private Cluster quando dns_prefix não for utilizado."

  validation {
    condition     = var.dns_prefix_private_cluster == null || can(regex("^[a-zA-Z0-9][a-zA-Z0-9-]{0,52}[a-zA-Z0-9]$", var.dns_prefix_private_cluster))
    error_message = "O dns_prefix_private_cluster deve ter entre 2 e 54 caracteres alfanuméricos ou hífen."
  }
}

variable "kubernetes_version" {
  type        = string
  default     = null
  nullable    = true
  description = "Versão do Kubernetes para o control plane do AKS (ex.: '1.31' ou '1.31.2'). Quando nulo, utiliza a versão padrão suportada na região."

  validation {
    condition     = var.kubernetes_version == null || can(regex("^\\d+\\.\\d+(\\.\\d+)?$", var.kubernetes_version))
    error_message = "A kubernetes_version deve seguir o formato MAJOR.MINOR ou MAJOR.MINOR.PATCH."
  }
}

variable "sku_tier" {
  type        = string
  default     = "Free"
  nullable    = false
  description = "SKU tier do control plane AKS ('Free', 'Standard' ou 'Premium'). Default 'Free' para FinOps em homologação; recomenda-se 'Standard' em produção com SLA."

  validation {
    condition     = contains(["Free", "Standard", "Premium"], var.sku_tier)
    error_message = "sku_tier deve ser 'Free', 'Standard' ou 'Premium'."
  }
}

variable "support_plan" {
  type        = string
  default     = "KubernetesOfficial"
  nullable    = false
  description = "Plano de suporte do Kubernetes no AKS ('KubernetesOfficial' ou 'AKSLongTermSupport')."

  validation {
    condition     = contains(["KubernetesOfficial", "AKSLongTermSupport"], var.support_plan)
    error_message = "support_plan deve ser 'KubernetesOfficial' ou 'AKSLongTermSupport'."
  }
}

variable "node_resource_group" {
  type        = string
  default     = null
  nullable    = true
  description = "Nome opcional do Resource Group gerenciado pelo AKS para os recursos de infraestrutura dos nós."
}

variable "system_node_pool" {
  type = object({
    name                         = optional(string, "system")
    vm_size                      = string
    vnet_subnet_id               = string
    pod_subnet_id                = optional(string, null)
    node_count                   = optional(number, null)
    auto_scaling_enabled         = optional(bool, false)
    min_count                    = optional(number, null)
    max_count                    = optional(number, null)
    zones                        = optional(list(string), [])
    os_disk_size_gb              = optional(number, 64)
    os_disk_type                 = optional(string, "Managed")
    os_sku                       = optional(string, "Ubuntu")
    kubelet_disk_type            = optional(string, "OS")
    max_pods                     = optional(number, 30)
    only_critical_addons_enabled = optional(bool, true)
    host_encryption_enabled      = optional(bool, false)
    fips_enabled                 = optional(bool, false)
    node_public_ip_enabled       = optional(bool, false)
    node_labels                  = optional(map(string), {})
    scale_down_mode              = optional(string, "Delete")
    temporary_name_for_rotation  = optional(string, "systemtmp")
    orchestrator_version         = optional(string, null)
    upgrade_settings = optional(object({
      max_surge                     = optional(string, "10%")
      drain_timeout_in_minutes      = optional(number, 30)
      node_soak_duration_in_minutes = optional(number, 0)
    }), {})
  })
  nullable    = false
  description = "Configuração do System Node Pool padrão (default_node_pool). Exige vm_size e vnet_subnet_id externos."

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{0,11}$", var.system_node_pool.name))
    error_message = "O nome do system_node_pool deve ter entre 1 e 12 caracteres alfanuméricos minúsculos, iniciando por letra."
  }

  validation {
    condition     = length(trimspace(var.system_node_pool.vm_size)) > 0 && length(trimspace(var.system_node_pool.vnet_subnet_id)) > 0
    error_message = "vm_size e vnet_subnet_id são obrigatórios no system_node_pool."
  }

  validation {
    condition     = !can(regex("^(?i)Standard_(B[0-9]|A[0-9]+(_v1)?$|A[0-9]+m?$)", var.system_node_pool.vm_size))
    error_message = "SKUs das séries B (burstable) e Av1 não são adequados para system_node_pool no AKS; utilize um SKU elegível (ex.: Standard_D2s_v5 ou superior com >= 2 vCPUs e >= 4 GiB RAM)."
  }

  validation {
    condition = (
      var.system_node_pool.auto_scaling_enabled
      ? (
        var.system_node_pool.min_count != null &&
        var.system_node_pool.max_count != null &&
        var.system_node_pool.min_count >= 1 &&
        var.system_node_pool.min_count <= var.system_node_pool.max_count
      )
      : (var.system_node_pool.node_count == null || var.system_node_pool.node_count >= 1)
    )
    error_message = "Com auto_scaling_enabled = true no system_node_pool, min_count (>= 1) e max_count (min_count <= max_count) são obrigatórios; caso contrário, node_count deve ser >= 1."
  }

  validation {
    condition     = contains(["Managed", "Ephemeral"], var.system_node_pool.os_disk_type)
    error_message = "os_disk_type do system_node_pool deve ser 'Managed' ou 'Ephemeral'."
  }

  validation {
    condition     = contains(["Ubuntu", "AzureLinux"], var.system_node_pool.os_sku)
    error_message = "os_sku do system_node_pool deve ser 'Ubuntu' ou 'AzureLinux'."
  }

  validation {
    condition     = var.system_node_pool.node_public_ip_enabled == false
    error_message = "Por padrão de segurança (Secure by Design), node_public_ip_enabled deve permanecer false no system_node_pool."
  }

  validation {
    condition     = var.system_node_pool.name != var.system_node_pool.temporary_name_for_rotation
    error_message = "temporary_name_for_rotation do system_node_pool não pode ser igual ao nome do pool."
  }
}

variable "user_node_pools" {
  type = map(object({
    vm_size                     = string
    vnet_subnet_id              = optional(string, null)
    pod_subnet_id               = optional(string, null)
    mode                        = optional(string, "User")
    node_count                  = optional(number, null)
    auto_scaling_enabled        = optional(bool, false)
    min_count                   = optional(number, null)
    max_count                   = optional(number, null)
    zones                       = optional(list(string), [])
    os_disk_size_gb             = optional(number, 64)
    os_disk_type                = optional(string, "Managed")
    os_sku                      = optional(string, "Ubuntu")
    kubelet_disk_type           = optional(string, "OS")
    max_pods                    = optional(number, 30)
    priority                    = optional(string, "Regular")
    eviction_policy             = optional(string, null)
    spot_max_price              = optional(number, null)
    host_encryption_enabled     = optional(bool, false)
    fips_enabled                = optional(bool, false)
    node_public_ip_enabled      = optional(bool, false)
    node_labels                 = optional(map(string), {})
    node_taints                 = optional(list(string), [])
    scale_down_mode             = optional(string, "Delete")
    orchestrator_version        = optional(string, null)
    temporary_name_for_rotation = optional(string, null)
    tags                        = optional(map(string), {})
    upgrade_settings = optional(object({
      max_surge                     = optional(string, "10%")
      drain_timeout_in_minutes      = optional(number, 30)
      node_soak_duration_in_minutes = optional(number, 0)
    }), {})
  }))
  default     = {}
  nullable    = false
  description = "Mapa de Node Pools adicionais indexado por nome estável do pool (1 a 12 caracteres alfanuméricos minúsculos)."

  validation {
    condition     = alltrue([for k, _ in var.user_node_pools : can(regex("^[a-z][a-z0-9]{0,11}$", k))])
    error_message = "As chaves de user_node_pools devem ter entre 1 e 12 caracteres alfanuméricos minúsculos, iniciando por letra."
  }

  validation {
    condition = alltrue([
      for _, p in var.user_node_pools : (
        p.auto_scaling_enabled
        ? (p.min_count != null && p.max_count != null && p.min_count >= 0 && p.min_count <= p.max_count && p.max_count >= 1)
        : (p.node_count == null || p.node_count >= 0)
      )
    ])
    error_message = "Em user_node_pools com auto_scaling_enabled = true, min_count e max_count são obrigatórios com 0 <= min_count <= max_count e max_count >= 1."
  }

  validation {
    condition = alltrue([
      for _, p in var.user_node_pools : (
        contains(["Regular", "Spot"], p.priority) &&
        contains(["System", "User"], p.mode) &&
        contains(["Managed", "Ephemeral"], p.os_disk_type) &&
        contains(["Ubuntu", "AzureLinux"], p.os_sku) &&
        (p.priority != "Spot" || p.mode == "User") &&
        (p.eviction_policy == null || contains(["Delete", "Deallocate"], p.eviction_policy)) &&
        p.node_public_ip_enabled == false
      )
    ])
    error_message = "user_node_pools inválidos: verifique priority, mode (Spot exige 'User'), os_disk_type ('Managed'|'Ephemeral'), os_sku ('Ubuntu'|'AzureLinux'), eviction_policy e node_public_ip_enabled = false."
  }
}

variable "network" {
  type = object({
    network_plugin      = optional(string, "azure")
    network_plugin_mode = optional(string, "overlay")
    network_data_plane  = optional(string, "azure")
    network_policy      = optional(string, "azure")
    outbound_type       = optional(string, "loadBalancer")
    load_balancer_sku   = optional(string, "standard")
    service_cidr        = optional(string, "10.240.0.0/16")
    dns_service_ip      = optional(string, "10.240.0.10")
    pod_cidr            = optional(string, "10.244.0.0/16")
  })
  default     = {}
  nullable    = false
  description = "Configuração de rede do cluster AKS. Default seguro utiliza Azure CNI Overlay com Azure Network Policy e Load Balancer Standard."

  validation {
    condition = (
      contains(["azure", "kubenet", "none"], var.network.network_plugin) &&
      (var.network.network_plugin_mode == null || var.network.network_plugin_mode == "overlay") &&
      contains(["azure", "cilium"], var.network.network_data_plane) &&
      contains(["azure", "calico", "cilium", "none"], var.network.network_policy) &&
      contains(["loadBalancer", "userDefinedRouting", "managedNATGateway", "userAssignedNATGateway", "none"], var.network.outbound_type) &&
      var.network.load_balancer_sku == "standard" &&
      can(cidrsubnet(var.network.service_cidr, 0, 0)) &&
      can(cidrsubnet("${var.network.dns_service_ip}/32", 0, 0)) &&
      (var.network.pod_cidr == null || can(cidrsubnet(var.network.pod_cidr, 0, 0)))
    )
    error_message = "Configuração de rede inválida: verifique network_plugin, network_plugin_mode ('overlay' ou nulo), network_data_plane, network_policy, outbound_type, load_balancer_sku ('standard') e sintaxe CIDR/IP."
  }

  validation {
    condition = (
      (var.network.network_plugin != "none" || var.network.network_policy == "none") &&
      (var.network.network_data_plane != "cilium" || (var.network.network_plugin == "azure" && contains(["cilium", "none"], var.network.network_policy))) &&
      (var.network.network_policy != "cilium" || var.network.network_data_plane == "cilium") &&
      (var.network.network_policy != "azure" || (var.network.network_plugin == "azure" && var.network.network_data_plane == "azure")) &&
      (var.network.network_plugin_mode != "overlay" || (var.network.network_plugin == "azure" && var.network.pod_cidr != null))
    )
    error_message = "Combinação incompatível de CNI/Dataplane/Network Policy: Cilium exige network_plugin='azure' e network_policy='cilium'|'none'; Azure Network Policy exige network_data_plane='azure'; Overlay exige network_plugin='azure' e pod_cidr."
  }
}

variable "api_server" {
  type = object({
    private_cluster_enabled             = optional(bool, true)
    private_dns_zone_id                 = optional(string, null)
    private_cluster_public_fqdn_enabled = optional(bool, false)
    authorized_ip_ranges                = optional(list(string), [])
  })
  default     = {}
  nullable    = false
  description = "Configuração de exposição do API Server. Private Cluster habilitado por padrão; quando público, exige authorized_ip_ranges restritos (sem 0.0.0.0/0)."

  validation {
    condition = (
      var.api_server.private_cluster_enabled
      ? length(var.api_server.authorized_ip_ranges) == 0
      : (
        length(var.api_server.authorized_ip_ranges) > 0 &&
        alltrue([
          for cidr in var.api_server.authorized_ip_ranges :
          can(cidrsubnet(cidr, 0, 0)) &&
          cidr != "0.0.0.0/0" &&
          cidr != "::/0" &&
          try(tonumber(split("/", cidr)[1]) >= 8, false)
        ])
      )
    )
    error_message = "Combinação inválida em api_server: private_cluster_enabled = true não aceita authorized_ip_ranges; private_cluster_enabled = false exige authorized_ip_ranges com CIDRs válidos, prefixo >= /8 e sem '0.0.0.0/0' ou '::/0'."
  }
}

variable "identity" {
  type = object({
    type         = optional(string, "SystemAssigned")
    identity_ids = optional(list(string), [])
  })
  default     = {}
  nullable    = false
  description = "Configuração da Managed Identity do control plane do cluster ('SystemAssigned', 'UserAssigned' ou 'SystemAssigned, UserAssigned')."

  validation {
    condition = (
      contains(["SystemAssigned", "UserAssigned", "SystemAssigned, UserAssigned"], var.identity.type) &&
      (can(regex("UserAssigned", var.identity.type)) ? length(var.identity.identity_ids) > 0 : length(var.identity.identity_ids) == 0)
    )
    error_message = "Configuração de identity inválida: UserAssigned exige ao menos um ID em identity_ids; SystemAssigned puro não aceita identity_ids."
  }
}

variable "kubelet_identity" {
  type = object({
    client_id                 = string
    object_id                 = string
    user_assigned_identity_id = string
  })
  default     = null
  nullable    = true
  description = "User Assigned Managed Identity opcional e explícita para o kubelet (requer cluster com identity UserAssigned)."
}

variable "oidc_issuer_enabled" {
  type        = bool
  default     = true
  nullable    = false
  description = "Habilita o OIDC Issuer URL no cluster AKS para federação de identidades (Workload Identity)."
}

variable "workload_identity_enabled" {
  type        = bool
  default     = true
  nullable    = false
  description = "Habilita o Microsoft Entra Workload Identity no cluster AKS (requer oidc_issuer_enabled = true)."

  validation {
    condition     = !var.workload_identity_enabled || var.oidc_issuer_enabled
    error_message = "workload_identity_enabled = true exige oidc_issuer_enabled = true."
  }
}

variable "local_account_disabled" {
  type        = bool
  default     = true
  nullable    = false
  description = "Desativa contas locais estáticas (kube_admin_config) no AKS. Default true por segurança."
}

variable "azure_ad_rbac" {
  type = object({
    azure_rbac_enabled     = optional(bool, true)
    admin_group_object_ids = optional(list(string), [])
    tenant_id              = optional(string, null)
  })
  default     = {}
  nullable    = true
  description = "Integração Microsoft Entra ID e Azure RBAC para autorização no Kubernetes."
}

variable "azure_policy_enabled" {
  type        = bool
  default     = true
  nullable    = false
  description = "Habilita o add-on Azure Policy (Gatekeeper v3) para governança de workloads no Kubernetes."
}

variable "run_command_enabled" {
  type        = bool
  default     = false
  nullable    = false
  description = "Controla o recurso AKS Run Command. Desabilitado por padrão para reduzir superfície de ataque."
}

variable "disk_encryption_set_id" {
  type        = string
  default     = null
  nullable    = true
  description = "ID opcional de Disk Encryption Set externo para criptografia de discos dos nós com chave gerenciada pelo cliente (CMK)."
}

variable "key_vault_secrets_provider" {
  type = object({
    enabled                  = optional(bool, false)
    secret_rotation_enabled  = optional(bool, true)
    secret_rotation_interval = optional(string, "2m")
  })
  default     = {}
  nullable    = false
  description = "Configuração do Secrets Store CSI Driver para integração com Azure Key Vault externo."
}

variable "microsoft_defender_log_analytics_workspace_id" {
  type        = string
  default     = null
  nullable    = true
  description = "ID opcional de Log Analytics Workspace externo para habilitar Microsoft Defender for Containers (recurso pago opt-in)."
}

variable "storage_profile" {
  type = object({
    disk_driver_enabled         = optional(bool, true)
    file_driver_enabled         = optional(bool, true)
    blob_driver_enabled         = optional(bool, false)
    snapshot_controller_enabled = optional(bool, true)
  })
  default     = {}
  nullable    = false
  description = "Configuração dos CSI storage drivers gerenciados pelo AKS."
}

variable "oms_agent" {
  type = object({
    log_analytics_workspace_id      = string
    msi_auth_for_monitoring_enabled = optional(bool, true)
    retina_flow_logs_enabled        = optional(bool, false)
  })
  default     = null
  nullable    = true
  description = "Configuração opcional do Container Insights (oms_agent) apontando para um Log Analytics Workspace externo."
}

variable "monitor_metrics" {
  type = object({
    annotations_allowed = optional(string, null)
    labels_allowed      = optional(string, null)
  })
  default     = null
  nullable    = true
  description = "Configuração opcional do add-on Managed Prometheus (monitor_metrics) no cluster AKS."
}

variable "diagnostic_settings" {
  type = object({
    name                       = optional(string, "aks-diagnostics")
    log_analytics_workspace_id = optional(string, null)
    storage_account_id         = optional(string, null)
    log_categories             = optional(list(string), ["kube-apiserver", "kube-audit-admin", "kube-controller-manager", "kube-scheduler", "cluster-autoscaler", "guard"])
    metric_categories          = optional(list(string), ["AllMetrics"])
  })
  default     = null
  nullable    = true
  description = "Configuração opcional de Diagnostic Settings do control plane AKS para Log Analytics Workspace ou Storage Account externos."

  validation {
    condition     = var.diagnostic_settings == null || (var.diagnostic_settings.log_analytics_workspace_id != null || var.diagnostic_settings.storage_account_id != null)
    error_message = "Quando diagnostic_settings for informado, ao menos log_analytics_workspace_id ou storage_account_id deve ser definido."
  }
}

variable "automatic_upgrade_channel" {
  type        = string
  default     = "patch"
  nullable    = false
  description = "Canal de upgrade automático do control plane AKS ('none', 'patch', 'rapid', 'stable', 'node-image')."

  validation {
    condition     = contains(["none", "patch", "rapid", "stable", "node-image"], var.automatic_upgrade_channel)
    error_message = "automatic_upgrade_channel deve ser 'none', 'patch', 'rapid', 'stable' ou 'node-image'."
  }
}

variable "node_os_upgrade_channel" {
  type        = string
  default     = "NodeImage"
  nullable    = false
  description = "Canal de atualização automática de imagem de SO dos nós ('None', 'Unmanaged', 'SecurityPatch', 'NodeImage')."

  validation {
    condition     = contains(["None", "Unmanaged", "SecurityPatch", "NodeImage"], var.node_os_upgrade_channel)
    error_message = "node_os_upgrade_channel deve ser 'None', 'Unmanaged', 'SecurityPatch' ou 'NodeImage'."
  }
}

variable "maintenance_window_auto_upgrade" {
  type = object({
    frequency    = string
    interval     = number
    duration     = number
    day_of_week  = optional(string, null)
    day_of_month = optional(number, null)
    week_index   = optional(string, null)
    start_time   = optional(string, "02:00")
    utc_offset   = optional(string, "+00:00")
  })
  default     = null
  nullable    = true
  description = "Janela de manutenção opcional para upgrades automáticos do cluster."
}

variable "maintenance_window_node_os" {
  type = object({
    frequency    = string
    interval     = number
    duration     = number
    day_of_week  = optional(string, null)
    day_of_month = optional(number, null)
    week_index   = optional(string, null)
    start_time   = optional(string, "03:00")
    utc_offset   = optional(string, "+00:00")
  })
  default     = null
  nullable    = true
  description = "Janela de manutenção opcional para upgrades de sistema operacional dos nós."
}

variable "image_cleaner_enabled" {
  type        = bool
  default     = true
  nullable    = false
  description = "Habilita o Image Cleaner para remoção periódica de imagens não utilizadas nos nós."
}

variable "image_cleaner_interval_hours" {
  type        = number
  default     = 48
  nullable    = false
  description = "Intervalo em horas para execução do Image Cleaner (entre 24 e 2160)."

  validation {
    condition     = var.image_cleaner_interval_hours >= 24 && var.image_cleaner_interval_hours <= 2160
    error_message = "image_cleaner_interval_hours deve estar entre 24 e 2160 horas."
  }
}

variable "tags" {
  type        = map(string)
  default     = {}
  nullable    = false
  description = "Tags de governança e FinOps aplicadas ao cluster AKS e aos node pools."
}
