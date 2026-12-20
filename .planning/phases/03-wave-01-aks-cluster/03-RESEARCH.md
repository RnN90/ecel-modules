# Phase 03 — GSD Research: Azure AKS & `azurerm 5.14.0`

## 1. Fontes Oficiais Consultadas

1. **Schema real do provider `hashicorp/azurerm` `5.14.0`** (extraído via `terraform providers schema -json` contra o binário verificado no catálogo).
2. **Microsoft Learn — AKS Baseline Architecture** (`learn.microsoft.com/en-us/azure/architecture/reference-architectures/containers/aks/aks-baseline`).
3. **Terraform Registry — `azurerm_kubernetes_cluster` e `azurerm_kubernetes_cluster_node_pool` (v5.x)**.
4. **Aqua Vulnerability Database (AVD) — Trivy `AVD-AZU-0040` a `AVD-AZU-0043`, `AVD-AZU-0067`**.

## 2. Achados Críticos do Schema `azurerm 5.14.0`

- **Node pools (`default_node_pool` e `azurerm_kubernetes_cluster_node_pool`):**
  - O atributo de autoscaling na v5.x é `auto_scaling_enabled` (não `enable_auto_scaling`).
  - O atributo de IP público nos nós é `node_public_ip_enabled` (default seguro `false`).
  - `upgrade_settings` suporta `max_surge`, `drain_timeout_in_minutes`, `node_soak_duration_in_minutes` e `undrainable_node_behavior`.
  - `temporary_name_for_rotation` permite rotação sem recriação do cluster quando propriedades imutáveis do `default_node_pool` mudam (ex.: `vm_size`, `os_disk_size_gb`, `vnet_subnet_id`, `zones`).
  - `only_critical_addons_enabled = true` aplica o taint `CriticalAddonsOnly=true:NoSchedule` no system pool, isolando workloads de aplicação.
- **Networking (`network_profile`):**
  - `network_plugin`: `"azure"`, `"kubenet"` (em descontinuação), `"none"`.
  - `network_plugin_mode`: `"overlay"` (requer `network_plugin = "azure"` e `pod_cidr`).
  - `network_data_plane`: `"azure"` ou `"cilium"` (Cilium requer `network_plugin = "azure"` e `network_policy = "cilium"` ou `"none"`).
  - `network_policy`: `"azure"`, `"calico"`, `"cilium"`, `"none"`.
  - `load_balancer_sku`: `"standard"` (único recomendado para produção).
  - `outbound_type`: `"loadBalancer"`, `"userDefinedRouting"`, `"managedNATGateway"`, `"userAssignedNATGateway"`, `"none"`.
- **Identidade e RBAC:**
  - `role_based_access_control_enabled = true` + bloco `azure_active_directory_role_based_access_control { azure_rbac_enabled = true, admin_group_object_ids = [...], tenant_id = ... }`.
  - `local_account_disabled = true` desativa credenciais estáticas locais (`kube_admin_config`).
  - `oidc_issuer_enabled = true` e `workload_identity_enabled = true` habilitam Microsoft Entra Workload ID (exigem ambos habilitados em conjunto).
- **Private Cluster & API Server:**
  - `private_cluster_enabled = true` cria endpoint privado para o API Server.
  - `api_server_access_profile { authorized_ip_ranges = [...] }` é incompatível com `private_cluster_enabled = true` (salvo VNet integration específica) e obrigatório quando público para atender `AVD-AZU-0041`.
- **Observabilidade e Segurança:**
  - `oms_agent { log_analytics_workspace_id, msi_auth_for_monitoring_enabled = true }` habilita Container Insights com autenticação via Managed Identity.
  - `monitor_metrics { annotations_allowed, labels_allowed }` habilita o addon de Managed Prometheus no cluster (associação DCE/DCR e Azure Monitor Workspace ficam no consumidor).
  - `azure_policy_enabled = true` habilita Azure Policy (Gatekeeper v3).
  - `key_vault_secrets_provider { secret_rotation_enabled, secret_rotation_interval }` habilita o Secrets Store CSI Driver.
  - `microsoft_defender { log_analytics_workspace_id }` é recurso pago (opt-in, desabilitado por padrão).
  - `azurerm_monitor_diagnostic_setting` encaminha logs do control plane (`kube-apiserver`, `kube-audit-admin`, `guard`, etc.) para Log Analytics ou Storage externo.

## 3. Funcionalidades Preview vs GA

- Todas as funcionalidades expostas como default no módulo são **GA** no AKS e suportadas estavelmente no `azurerm 5.14.0`: Azure CNI Overlay, Azure Network Policy, Cilium dataplane, Workload Identity, OIDC Issuer, Azure RBAC, Private Cluster, Key Vault Secrets Provider CSI, Azure Policy, Container Insights (`oms_agent` com MSI), Managed Prometheus (`monitor_metrics`), `maintenance_window_auto_upgrade` e `maintenance_window_node_os`.
- Funcionalidades Preview ou experimentais (`ai_toolchain_operator_enabled`, `http_application_routing_enabled`, `open_service_mesh_enabled` legado) **não** são habilitadas.
