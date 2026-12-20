# Azure AKS Cluster (`azure/aks-cluster`)

Módulo Terraform de padrão enterprise para provisionamento e gestão do ciclo de vida de clusters **Azure Kubernetes Service (AKS)** sob a estratégia **Module-First Engineering** do catálogo `ecel-modules`.

Consulte a especificação completa de arquitetura, contratos e lifecycle em [MDS.md](MDS.md).

## Visão Geral e Limites de Responsabilidade

- **Gerenciado pelo módulo:**
  - `azurerm_kubernetes_cluster`: control plane, `default_node_pool` (System), networking CNI/Cilium, Entra ID + Azure RBAC, OIDC Issuer + Workload Identity, Azure Policy, Key Vault Secrets Store CSI Driver opcional, Container Insights (`oms_agent`) e Managed Prometheus (`monitor_metrics`).
  - `azurerm_kubernetes_cluster_node_pool`: múltiplos User Node Pools indexados por chave estável de mapa (suporte a autoscaling, Availability Zones, Spot e taints/labels).
  - `azurerm_monitor_diagnostic_setting`: encaminhamento opcional de logs e métricas do control plane.
- **Responsabilidade do consumidor (fora do módulo):**
  - Resource Group, VNet, Subnets, NSGs, Route Tables, NAT Gateway, Azure Firewall, Private DNS Zones customizadas, Log Analytics Workspace, Azure Monitor Workspace (DCE/DCR), ACR, Key Vault, User Assigned Managed Identities e `azurerm_role_assignment` entre recursos independentes.

## Segurança por Padrão (*Secure Defaults*)

- `private_cluster_enabled = true` (quando público, exige `authorized_ip_ranges` não vazio e sem `0.0.0.0/0`).
- `local_account_disabled = true`, `role_based_access_control_enabled = true` e `azure_rbac_enabled = true` (Microsoft Entra ID).
- `oidc_issuer_enabled = true` e `workload_identity_enabled = true`.
- `network_plugin = "azure"`, `network_plugin_mode = "overlay"`, `network_policy = "azure"`, `load_balancer_sku = "standard"`.
- `only_critical_addons_enabled = true` e `node_public_ip_enabled = false` nos node pools.
- `azure_policy_enabled = true` e `run_command_enabled = false`.
- Credenciais administrativas (`kube_config`, `kube_admin_config`) **não** são expostas como outputs. O consumidor deve utilizar Remote State criptografado com acesso restrito.

## Considerações de FinOps

- `sku_tier = "Free"` por padrão (permite `"Standard"`/`"Premium"` em produção com SLA).
- `microsoft_defender_log_analytics_workspace_id` é opt-in (`null` por padrão, evitando custos pagos não solicitados).
- Suporte a User Node Pools `Spot` (`priority = "Spot"`, `eviction_policy`, `spot_max_price`) e autoscaling com `min_count` / `max_count`.

## Contrato e Uso

Consumo imutável via commit SHA completo de 40 caracteres:

```hcl
module "aks" {
  source = "git::https://github.com/RnN90/ecel-modules.git//modules/azure/aks-cluster?ref=<commit-sha-de-40-caracteres>"

  name                = "aks-ecel-platform"
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location

  system_node_pool = {
    vm_size        = "Standard_D4s_v5"
    vnet_subnet_id = azurerm_subnet.aks_system.id
  }

  tags = {
    program     = "ECEL"
    environment = "production"
  }
}
```

Exemplos completos disponíveis em [examples/basic](examples/basic/main.tf) e [examples/enterprise](examples/enterprise/main.tf).

## Maturidade e Validação

- **Estado atual:** `CLOUD VALIDATED` (Nível 1 Static + Nível 2 Contract Testing + Nível 3 Composition Testing + Nível 4 Cloud Integration nos cenários Basic e Enterprise em `eastus2` com cleanup integral).
- **Critérios pendentes para `ENTERPRISE READY` (Nível 5):** regularização definitiva do gate `secrets` (`RS-003` / `ECEL-FND-013`, atualmente `DEFERRED` até `2027-03-19` UTC) e histórico contínuo de estabilidade/upgrade em composição real.
- **Release:** `v0.6.0` (`ADR-015`).

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.15.8, < 2.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | >= 5.14.0, < 6.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | 5.14.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_kubernetes_cluster.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/kubernetes_cluster) | resource |
| [azurerm_kubernetes_cluster_node_pool.user](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/kubernetes_cluster_node_pool) | resource |
| [azurerm_monitor_diagnostic_setting.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/monitor_diagnostic_setting) | resource |
| [azurerm_client_config.current](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/client_config) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_api_server"></a> [api\_server](#input\_api\_server) | Configuração de exposição do API Server. Private Cluster habilitado por padrão; quando público, exige authorized\_ip\_ranges restritos (sem 0.0.0.0/0). | <pre>object({<br/>    private_cluster_enabled             = optional(bool, true)<br/>    private_dns_zone_id                 = optional(string, null)<br/>    private_cluster_public_fqdn_enabled = optional(bool, false)<br/>    authorized_ip_ranges                = optional(list(string), [])<br/>  })</pre> | `{}` | no |
| <a name="input_automatic_upgrade_channel"></a> [automatic\_upgrade\_channel](#input\_automatic\_upgrade\_channel) | Canal de upgrade automático do control plane AKS ('none', 'patch', 'rapid', 'stable', 'node-image'). | `string` | `"patch"` | no |
| <a name="input_azure_ad_rbac"></a> [azure\_ad\_rbac](#input\_azure\_ad\_rbac) | Integração Microsoft Entra ID e Azure RBAC para autorização no Kubernetes. | <pre>object({<br/>    azure_rbac_enabled     = optional(bool, true)<br/>    admin_group_object_ids = optional(list(string), [])<br/>    tenant_id              = optional(string, null)<br/>  })</pre> | `{}` | no |
| <a name="input_azure_policy_enabled"></a> [azure\_policy\_enabled](#input\_azure\_policy\_enabled) | Habilita o add-on Azure Policy (Gatekeeper v3) para governança de workloads no Kubernetes. | `bool` | `true` | no |
| <a name="input_diagnostic_settings"></a> [diagnostic\_settings](#input\_diagnostic\_settings) | Configuração opcional de Diagnostic Settings do control plane AKS para Log Analytics Workspace ou Storage Account externos. | <pre>object({<br/>    name                       = optional(string, "aks-diagnostics")<br/>    log_analytics_workspace_id = optional(string, null)<br/>    storage_account_id         = optional(string, null)<br/>    log_categories             = optional(list(string), ["kube-apiserver", "kube-audit-admin", "kube-controller-manager", "kube-scheduler", "cluster-autoscaler", "guard"])<br/>    metric_categories          = optional(list(string), ["AllMetrics"])<br/>  })</pre> | `null` | no |
| <a name="input_disk_encryption_set_id"></a> [disk\_encryption\_set\_id](#input\_disk\_encryption\_set\_id) | ID opcional de Disk Encryption Set externo para criptografia de discos dos nós com chave gerenciada pelo cliente (CMK). | `string` | `null` | no |
| <a name="input_dns_prefix"></a> [dns\_prefix](#input\_dns\_prefix) | Prefixo DNS para o API Server público ou padrão do cluster. Quando nulo e dns\_prefix\_private\_cluster não for informado, assume o nome do cluster. | `string` | `null` | no |
| <a name="input_dns_prefix_private_cluster"></a> [dns\_prefix\_private\_cluster](#input\_dns\_prefix\_private\_cluster) | Prefixo DNS específico para Private Cluster quando dns\_prefix não for utilizado. | `string` | `null` | no |
| <a name="input_identity"></a> [identity](#input\_identity) | Configuração da Managed Identity do control plane do cluster ('SystemAssigned', 'UserAssigned' ou 'SystemAssigned, UserAssigned'). | <pre>object({<br/>    type         = optional(string, "SystemAssigned")<br/>    identity_ids = optional(list(string), [])<br/>  })</pre> | `{}` | no |
| <a name="input_image_cleaner_enabled"></a> [image\_cleaner\_enabled](#input\_image\_cleaner\_enabled) | Habilita o Image Cleaner para remoção periódica de imagens não utilizadas nos nós. | `bool` | `true` | no |
| <a name="input_image_cleaner_interval_hours"></a> [image\_cleaner\_interval\_hours](#input\_image\_cleaner\_interval\_hours) | Intervalo em horas para execução do Image Cleaner (entre 24 e 2160). | `number` | `48` | no |
| <a name="input_key_vault_secrets_provider"></a> [key\_vault\_secrets\_provider](#input\_key\_vault\_secrets\_provider) | Configuração do Secrets Store CSI Driver para integração com Azure Key Vault externo. | <pre>object({<br/>    enabled                  = optional(bool, false)<br/>    secret_rotation_enabled  = optional(bool, true)<br/>    secret_rotation_interval = optional(string, "2m")<br/>  })</pre> | `{}` | no |
| <a name="input_kubelet_identity"></a> [kubelet\_identity](#input\_kubelet\_identity) | User Assigned Managed Identity opcional e explícita para o kubelet (requer cluster com identity UserAssigned). | <pre>object({<br/>    client_id                 = string<br/>    object_id                 = string<br/>    user_assigned_identity_id = string<br/>  })</pre> | `null` | no |
| <a name="input_kubernetes_version"></a> [kubernetes\_version](#input\_kubernetes\_version) | Versão do Kubernetes para o control plane do AKS (ex.: '1.31' ou '1.31.2'). Quando nulo, utiliza a versão padrão suportada na região. | `string` | `null` | no |
| <a name="input_local_account_disabled"></a> [local\_account\_disabled](#input\_local\_account\_disabled) | Desativa contas locais estáticas (kube\_admin\_config) no AKS. Default true por segurança. | `bool` | `true` | no |
| <a name="input_location"></a> [location](#input\_location) | Região Azure onde o cluster AKS será provisionado. | `string` | n/a | yes |
| <a name="input_maintenance_window_auto_upgrade"></a> [maintenance\_window\_auto\_upgrade](#input\_maintenance\_window\_auto\_upgrade) | Janela de manutenção opcional para upgrades automáticos do cluster. | <pre>object({<br/>    frequency    = string<br/>    interval     = number<br/>    duration     = number<br/>    day_of_week  = optional(string, null)<br/>    day_of_month = optional(number, null)<br/>    week_index   = optional(string, null)<br/>    start_time   = optional(string, "02:00")<br/>    utc_offset   = optional(string, "+00:00")<br/>  })</pre> | `null` | no |
| <a name="input_maintenance_window_node_os"></a> [maintenance\_window\_node\_os](#input\_maintenance\_window\_node\_os) | Janela de manutenção opcional para upgrades de sistema operacional dos nós. | <pre>object({<br/>    frequency    = string<br/>    interval     = number<br/>    duration     = number<br/>    day_of_week  = optional(string, null)<br/>    day_of_month = optional(number, null)<br/>    week_index   = optional(string, null)<br/>    start_time   = optional(string, "03:00")<br/>    utc_offset   = optional(string, "+00:00")<br/>  })</pre> | `null` | no |
| <a name="input_microsoft_defender_log_analytics_workspace_id"></a> [microsoft\_defender\_log\_analytics\_workspace\_id](#input\_microsoft\_defender\_log\_analytics\_workspace\_id) | ID opcional de Log Analytics Workspace externo para habilitar Microsoft Defender for Containers (recurso pago opt-in). | `string` | `null` | no |
| <a name="input_monitor_metrics"></a> [monitor\_metrics](#input\_monitor\_metrics) | Configuração opcional do add-on Managed Prometheus (monitor\_metrics) no cluster AKS. | <pre>object({<br/>    annotations_allowed = optional(string, null)<br/>    labels_allowed      = optional(string, null)<br/>  })</pre> | `null` | no |
| <a name="input_name"></a> [name](#input\_name) | Nome do cluster Azure Kubernetes Service (AKS). | `string` | n/a | yes |
| <a name="input_network"></a> [network](#input\_network) | Configuração de rede do cluster AKS. Default seguro utiliza Azure CNI Overlay com Azure Network Policy e Load Balancer Standard. | <pre>object({<br/>    network_plugin      = optional(string, "azure")<br/>    network_plugin_mode = optional(string, "overlay")<br/>    network_data_plane  = optional(string, "azure")<br/>    network_policy      = optional(string, "azure")<br/>    outbound_type       = optional(string, "loadBalancer")<br/>    load_balancer_sku   = optional(string, "standard")<br/>    service_cidr        = optional(string, "10.240.0.0/16")<br/>    dns_service_ip      = optional(string, "10.240.0.10")<br/>    pod_cidr            = optional(string, "10.244.0.0/16")<br/>  })</pre> | `{}` | no |
| <a name="input_node_os_upgrade_channel"></a> [node\_os\_upgrade\_channel](#input\_node\_os\_upgrade\_channel) | Canal de atualização automática de imagem de SO dos nós ('None', 'Unmanaged', 'SecurityPatch', 'NodeImage'). | `string` | `"NodeImage"` | no |
| <a name="input_node_resource_group"></a> [node\_resource\_group](#input\_node\_resource\_group) | Nome opcional do Resource Group gerenciado pelo AKS para os recursos de infraestrutura dos nós. | `string` | `null` | no |
| <a name="input_oidc_issuer_enabled"></a> [oidc\_issuer\_enabled](#input\_oidc\_issuer\_enabled) | Habilita o OIDC Issuer URL no cluster AKS para federação de identidades (Workload Identity). | `bool` | `true` | no |
| <a name="input_oms_agent"></a> [oms\_agent](#input\_oms\_agent) | Configuração opcional do Container Insights (oms\_agent) apontando para um Log Analytics Workspace externo. | <pre>object({<br/>    log_analytics_workspace_id      = string<br/>    msi_auth_for_monitoring_enabled = optional(bool, true)<br/>    retina_flow_logs_enabled        = optional(bool, false)<br/>  })</pre> | `null` | no |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Nome do Resource Group externo onde o cluster AKS será provisionado. | `string` | n/a | yes |
| <a name="input_run_command_enabled"></a> [run\_command\_enabled](#input\_run\_command\_enabled) | Controla o recurso AKS Run Command. Desabilitado por padrão para reduzir superfície de ataque. | `bool` | `false` | no |
| <a name="input_sku_tier"></a> [sku\_tier](#input\_sku\_tier) | SKU tier do control plane AKS ('Free', 'Standard' ou 'Premium'). Default 'Free' para FinOps em homologação; recomenda-se 'Standard' em produção com SLA. | `string` | `"Free"` | no |
| <a name="input_storage_profile"></a> [storage\_profile](#input\_storage\_profile) | Configuração dos CSI storage drivers gerenciados pelo AKS. | <pre>object({<br/>    disk_driver_enabled         = optional(bool, true)<br/>    file_driver_enabled         = optional(bool, true)<br/>    blob_driver_enabled         = optional(bool, false)<br/>    snapshot_controller_enabled = optional(bool, true)<br/>  })</pre> | `{}` | no |
| <a name="input_support_plan"></a> [support\_plan](#input\_support\_plan) | Plano de suporte do Kubernetes no AKS ('KubernetesOfficial' ou 'AKSLongTermSupport'). | `string` | `"KubernetesOfficial"` | no |
| <a name="input_system_node_pool"></a> [system\_node\_pool](#input\_system\_node\_pool) | Configuração do System Node Pool padrão (default\_node\_pool). Exige vm\_size e vnet\_subnet\_id externos. | <pre>object({<br/>    name                         = optional(string, "system")<br/>    vm_size                      = string<br/>    vnet_subnet_id               = string<br/>    pod_subnet_id                = optional(string, null)<br/>    node_count                   = optional(number, null)<br/>    auto_scaling_enabled         = optional(bool, false)<br/>    min_count                    = optional(number, null)<br/>    max_count                    = optional(number, null)<br/>    zones                        = optional(list(string), [])<br/>    os_disk_size_gb              = optional(number, 64)<br/>    os_disk_type                 = optional(string, "Managed")<br/>    os_sku                       = optional(string, "Ubuntu")<br/>    kubelet_disk_type            = optional(string, "OS")<br/>    max_pods                     = optional(number, 30)<br/>    only_critical_addons_enabled = optional(bool, true)<br/>    host_encryption_enabled      = optional(bool, false)<br/>    fips_enabled                 = optional(bool, false)<br/>    node_public_ip_enabled       = optional(bool, false)<br/>    node_labels                  = optional(map(string), {})<br/>    scale_down_mode              = optional(string, "Delete")<br/>    temporary_name_for_rotation  = optional(string, "systemtmp")<br/>    orchestrator_version         = optional(string, null)<br/>    upgrade_settings = optional(object({<br/>      max_surge                     = optional(string, "10%")<br/>      drain_timeout_in_minutes      = optional(number, 30)<br/>      node_soak_duration_in_minutes = optional(number, 0)<br/>    }), {})<br/>  })</pre> | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags de governança e FinOps aplicadas ao cluster AKS e aos node pools. | `map(string)` | `{}` | no |
| <a name="input_user_node_pools"></a> [user\_node\_pools](#input\_user\_node\_pools) | Mapa de Node Pools adicionais indexado por nome estável do pool (1 a 12 caracteres alfanuméricos minúsculos). | <pre>map(object({<br/>    vm_size                     = string<br/>    vnet_subnet_id              = optional(string, null)<br/>    pod_subnet_id               = optional(string, null)<br/>    mode                        = optional(string, "User")<br/>    node_count                  = optional(number, null)<br/>    auto_scaling_enabled        = optional(bool, false)<br/>    min_count                   = optional(number, null)<br/>    max_count                   = optional(number, null)<br/>    zones                       = optional(list(string), [])<br/>    os_disk_size_gb             = optional(number, 64)<br/>    os_disk_type                = optional(string, "Managed")<br/>    os_sku                      = optional(string, "Ubuntu")<br/>    kubelet_disk_type           = optional(string, "OS")<br/>    max_pods                    = optional(number, 30)<br/>    priority                    = optional(string, "Regular")<br/>    eviction_policy             = optional(string, null)<br/>    spot_max_price              = optional(number, null)<br/>    host_encryption_enabled     = optional(bool, false)<br/>    fips_enabled                = optional(bool, false)<br/>    node_public_ip_enabled      = optional(bool, false)<br/>    node_labels                 = optional(map(string), {})<br/>    node_taints                 = optional(list(string), [])<br/>    scale_down_mode             = optional(string, "Delete")<br/>    orchestrator_version        = optional(string, null)<br/>    temporary_name_for_rotation = optional(string, null)<br/>    tags                        = optional(map(string), {})<br/>    upgrade_settings = optional(object({<br/>      max_surge                     = optional(string, "10%")<br/>      drain_timeout_in_minutes      = optional(number, 30)<br/>      node_soak_duration_in_minutes = optional(number, 0)<br/>    }), {})<br/>  }))</pre> | `{}` | no |
| <a name="input_workload_identity_enabled"></a> [workload\_identity\_enabled](#input\_workload\_identity\_enabled) | Habilita o Microsoft Entra Workload Identity no cluster AKS (requer oidc\_issuer\_enabled = true). | `bool` | `true` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_current_kubernetes_version"></a> [current\_kubernetes\_version](#output\_current\_kubernetes\_version) | Versão efetiva do Kubernetes em execução no cluster. |
| <a name="output_fqdn"></a> [fqdn](#output\_fqdn) | FQDN do API Server do cluster AKS. |
| <a name="output_id"></a> [id](#output\_id) | ID do recurso do cluster AKS. |
| <a name="output_identity"></a> [identity](#output\_identity) | Atributos da Managed Identity do control plane do cluster AKS. |
| <a name="output_kubelet_identity"></a> [kubelet\_identity](#output\_kubelet\_identity) | Atributos da Managed Identity do kubelet para concessão de permissões externas (ex.: AcrPull). |
| <a name="output_location"></a> [location](#output\_location) | Região Azure do cluster AKS. |
| <a name="output_name"></a> [name](#output\_name) | Nome do cluster AKS. |
| <a name="output_node_resource_group"></a> [node\_resource\_group](#output\_node\_resource\_group) | Nome do Resource Group gerenciado pelo AKS para infraestrutura dos nós. |
| <a name="output_node_resource_group_id"></a> [node\_resource\_group\_id](#output\_node\_resource\_group\_id) | ID do Resource Group gerenciado pelo AKS para infraestrutura dos nós. |
| <a name="output_oidc_issuer_url"></a> [oidc\_issuer\_url](#output\_oidc\_issuer\_url) | URL do OIDC Issuer para configuração de Federated Identity Credentials (Workload Identity). |
| <a name="output_portal_fqdn"></a> [portal\_fqdn](#output\_portal\_fqdn) | FQDN de acesso do portal Azure para o cluster AKS. |
| <a name="output_private_fqdn"></a> [private\_fqdn](#output\_private\_fqdn) | FQDN privado do API Server quando private\_cluster\_enabled = true. |
| <a name="output_resource_group_name"></a> [resource\_group\_name](#output\_resource\_group\_name) | Nome do Resource Group do cluster AKS. |
| <a name="output_user_node_pools"></a> [user\_node\_pools](#output\_user\_node\_pools) | Mapa com os identificadores e metadados dos User Node Pools gerenciados. |
<!-- END_TF_DOCS -->
