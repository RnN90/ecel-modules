# Module Design Specification (MDS) — `azure/aks-cluster`

- **Módulo:** `modules/azure/aks-cluster`
- **Provider:** `hashicorp/azurerm` (`>= 5.14.0, < 6.0`, lockfile em `5.14.0`)
- **Domínio:** Containers and Kubernetes
- **Estratégia:** Module-First Engineering
- **Maturidade atual:** `CLOUD VALIDATED` (Nível 4 homologada em `eastus2`; critérios Nível 5 pendentes para `ENTERPRISE READY`: gate `secrets` ativo sem `RS-003` `DEFERRED` e histórico contínuo de operação)

---

## 1. Objetivo e Escopo

Fornecer um módulo Terraform reutilizável e de padrão enterprise para provisionamento e gestão do ciclo de vida de clusters **Azure Kubernetes Service (AKS)**, desacoplado de LABs e consumidores específicos (`AZURE-001`, ECEL Enterprise — Cloud Native Application Platform / AI Gateway Enterprise Platform, ou projetos externos).

## 2. Arquitetura e Limites de Responsabilidade

| Responsabilidade do Módulo (`azure/aks-cluster`) | Responsabilidade do Consumidor (Root Module / Outros Módulos) |
| --- | --- |
| Cluster AKS (`azurerm_kubernetes_cluster`) com control plane gerenciado e `default_node_pool` (System) | Resource Group (`azurerm_resource_group`) |
| User Node Pools (`azurerm_kubernetes_cluster_node_pool`) indexados por chave estável de mapa | VNet, Subnets, NSGs, Route Tables, NAT Gateway, Azure Firewall (`BYO VNet`) |
| Encaminhamento opcional de Diagnostic Settings do control plane (`azurerm_monitor_diagnostic_setting`) | Log Analytics Workspace, Azure Monitor Workspace (DCE/DCR), Key Vault, ACR |
| Configuração interna de OIDC Issuer, Workload Identity, Entra ID + Azure RBAC, CNI/Cilium e addons AKS | Private DNS Zones externas (quando `private_dns_zone_id` customizado é usado) |
| Validações fail-closed de compatibilidade de rede, autoscaling, identidade e exposição do API server | User Assigned Managed Identities externas e todos os `azurerm_role_assignment` entre recursos |

**Regra anti-monolito:** o módulo nunca cria Resource Groups, VNets, Subnets, NSGs, Route Tables, NAT Gateways, Firewalls, ACR, Key Vault, Log Analytics Workspace, Azure Monitor Workspace, Private DNS Zones, identidades externas ou role assignments entre capacidades independentes.

## 3. Recursos Terraform Gerenciados

1. `azurerm_kubernetes_cluster.this` (1 instância obrigatória).
2. `azurerm_kubernetes_cluster_node_pool.user` (`for_each = var.user_node_pools`, 0..N instâncias com endereços estáveis por chave de mapa).
3. `azurerm_monitor_diagnostic_setting.this` (`count = var.diagnostic_settings != null ? 1 : 0`, 0..1 instância opcional).

## 4. Contratos de Inputs e Outputs (Resumo)

- **Inputs obrigatórios:** `name`, `resource_group_name`, `location`, `system_node_pool` (`vm_size` e `vnet_subnet_id` obrigatórios).
- **Inputs opcionais principais:** `dns_prefix`, `dns_prefix_private_cluster`, `kubernetes_version`, `sku_tier` (`"Free"`), `support_plan` (`"KubernetesOfficial"`), `node_resource_group`, `user_node_pools` (`{}`), `network` (Azure CNI Overlay + Azure Network Policy por padrão), `api_server` (`private_cluster_enabled = true` por padrão), `identity` (`SystemAssigned` por padrão), `kubelet_identity`, `oidc_issuer_enabled` (`true`), `workload_identity_enabled` (`true`), `local_account_disabled` (`true`), `azure_ad_rbac` (`azure_rbac_enabled = true`), `azure_policy_enabled` (`true`), `run_command_enabled` (`false`), `disk_encryption_set_id`, `key_vault_secrets_provider`, `microsoft_defender_log_analytics_workspace_id`, `storage_profile`, `oms_agent`, `monitor_metrics`, `diagnostic_settings`, `automatic_upgrade_channel` (`"patch"`), `node_os_upgrade_channel` (`"NodeImage"`), `maintenance_window_auto_upgrade`, `maintenance_window_node_os`, `image_cleaner_enabled` (`true`), `image_cleaner_interval_hours` (`48`), `tags` (`{}`).
- **Outputs:** `id`, `name`, `location`, `resource_group_name`, `node_resource_group`, `node_resource_group_id`, `fqdn`, `private_fqdn`, `portal_fqdn`, `current_kubernetes_version`, `oidc_issuer_url`, `identity`, `kubelet_identity`, `user_node_pools`.
- **Dados sensíveis:** `kube_config`, `kube_config_raw`, `kube_admin_config` e `kube_admin_config_raw` **não** são expostos como outputs. Mesmo com `local_account_disabled = true`, atributos internos do provider permanecem no Terraform State; por isso o consumidor deve operar com Remote State criptografado e acesso restrito.

## 5. Segurança, Identidade e Networking

- **Secure Defaults:**
  - `private_cluster_enabled = true` (API Server privado por padrão; quando `false`, exige `authorized_ip_ranges` não vazio e sem `0.0.0.0/0`).
  - `local_account_disabled = true` + `role_based_access_control_enabled = true` + `azure_active_directory_role_based_access_control { azure_rbac_enabled = true }`.
  - `oidc_issuer_enabled = true` + `workload_identity_enabled = true`.
  - `network_plugin = "azure"`, `network_plugin_mode = "overlay"`, `network_policy = "azure"`, `load_balancer_sku = "standard"`.
  - `only_critical_addons_enabled = true` e `node_public_ip_enabled = false` no `default_node_pool` (e `node_public_ip_enabled = false` por padrão nos `user_node_pools`).
  - `azure_policy_enabled = true`, `run_command_enabled = false`.
- **Identidade:** separa identidade do control plane (`identity`), identidade do kubelet (`kubelet_identity`, opcional quando `UserAssigned` é usada) e identidade de workloads (via `oidc_issuer_url` + federated identity credentials criadas pelo consumidor).
- **Networking:** suporta Azure CNI tradicional, Azure CNI Overlay (padrão) e Cilium (`network_data_plane = "cilium"`, `network_policy = "cilium"`), com validação fail-closed contra combinações inválidas.

## 6. Observabilidade, Resiliência, Escalabilidade e FinOps

- **Observabilidade:** `oms_agent` (Container Insights com `msi_auth_for_monitoring_enabled = true`), `monitor_metrics` (Managed Prometheus) e `azurerm_monitor_diagnostic_setting` desacoplados da criação do Log Analytics / Azure Monitor Workspace.
- **Resiliência e Escalabilidade:** suporte a Availability Zones (`zones`), autoscaling (`auto_scaling_enabled`, `min_count`, `max_count`), `upgrade_settings` (`max_surge`, `drain_timeout_in_minutes`, `node_soak_duration_in_minutes`), `maintenance_window_auto_upgrade` e `maintenance_window_node_os`.
- **FinOps:** `sku_tier = "Free"` por padrão (permite `"Standard"`/`"Premium"` em produção), suporte a User Node Pools `Spot` (`priority = "Spot"`, `eviction_policy`, `spot_max_price`), `microsoft_defender` opt-in (não habilitado por padrão por ser pago) e `examples/basic/` dimensionado para baixo custo sem abrir mão dos defaults seguros.

## 7. Compatibilidade, Upgrade, Rollback, Replacement e State Migration

- **Compatibilidade:** Terraform `>= 1.15.8, < 2.0` e `azurerm >= 5.14.0, < 6.0`.
- **Alterações que provocam *Replacement* (ForceNew):**
  - No cluster: `name`, `location`, `resource_group_name`, `dns_prefix`, `dns_prefix_private_cluster`, `node_resource_group`, `private_cluster_enabled`, `private_dns_zone_id`, `network_profile.network_plugin`, `network_profile.network_plugin_mode`, `network_profile.service_cidr`, `network_profile.dns_service_ip`, `network_profile.pod_cidr`, `network_profile.outbound_type`.
  - No `default_node_pool`: alterações em `vm_size`, `os_disk_size_gb`, `os_disk_type`, `os_sku`, `vnet_subnet_id`, `pod_subnet_id`, `zones`, `fips_enabled`, `host_encryption_enabled`, `max_pods` exigem rotação via `temporary_name_for_rotation` (já parametrizado com default `"systemtmp"`) ou recriação.
  - Em `user_node_pools`: renomear uma chave no mapa `var.user_node_pools` destrói e recria o pool correspondente, a menos que o consumidor utilize bloco `moved`.
- **Upgrade e Rollback:**
  - Upgrades de versão Kubernetes devem seguir `n-1` / `n` suportados pela região Azure e janelas de manutenção configuradas.
  - Rollback de versão do módulo: retornar ao commit SHA anterior; atenção que downgrades de `kubernetes_version` não são suportados pela API do AKS.

## 8. Estratégia de Testes, Critérios de Aceite e Limitações Conhecidas

- **Nível 1 (Static):** `make repository-check`, `terraform fmt`, `terraform validate`, `TFLint`, `Trivy` (`HIGH,CRITICAL` = 0), `terraform-docs`.
- **Nível 2 (Contract):** `tests/contract.tftest.hcl` com `mock_provider "azurerm"` validando defaults seguros, múltiplos pools, autoscaling, Spot, Cilium, Entra ID/RBAC, observabilidade, outputs, `expect_failures` e planejamento de `examples/basic` e `examples/enterprise`.
- **Nível 3 (Composition):** `tests/fixtures/composition/` validando integração com VNet, Subnets, Managed Identity, Private DNS e Log Analytics representativos.
- **Nível 4 (Cloud Integration):** homologada em `eastus2` nos cenários Basic (`Free`, `Standard_D2s_v5`) e Enterprise (`Standard`, Cilium, User+Spot pools, Workload Identity, Key Vault CSI, Network Policy, Observabilidade) com idempotência e cleanup integral reconciliado.
- **Limitações conhecidas:**
  - `azurerm_kubernetes_cluster` armazena atributos sensíveis no Terraform State; exige Remote State criptografado no consumidor.
  - Quando `private_cluster_enabled = true` com `private_dns_zone_id` customizado, o consumidor deve conceder `Private DNS Zone Contributor` à identidade do cluster antes da criação.
  - `monitor_metrics` habilita a coleta no cluster; a associação DCR/DCE ao Azure Monitor Workspace ocorre no consumidor.
