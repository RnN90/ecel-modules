# Phase 03 — Cloud Integration Evidence (`modules/azure/aks-cluster`)

- **Data:** 2026-12-20
- **Região:** `eastus2`
- **Provider:** `hashicorp/azurerm 5.14.0` (`-lockfile=readonly`)
- **Identidade operacional:** `id-ecel-modval-ops-202612201725` (UAMI isolada no RG `rg-ecel-modval-aks-202612201725`, sem `Owner`, sem `User Access Administrator`, sem escopo de Subscription/Tenant)
- **Executor privado:** `vm-ecel-modval-exec` (`Standard_B2s`, `snet-exec`, sem IP público, acesso via `az vm run-command invoke`, `kubelogin -l msi`)

## Matriz de Rastreabilidade por Funcionalidade

| Funcionalidade | Implementação | Static (N1) | Contract (N2) | Composition (N3) | Cloud Integration (N4) | Resultado | Limitação / Observação N5 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Cluster AKS (`Free` e `Standard`) | `azurerm_kubernetes_cluster.this` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` | — |
| System Node Pool (`Standard_D2s_v5`, `only_critical_addons_enabled`) | `default_node_pool` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` | `Standard_B2s` bloqueado via validação (série B) |
| User Node Pools (`apps` Regular + `spot` Spot sem `max_surge`) | `azurerm_kubernetes_cluster_node_pool.user` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` | Spot `min=0` validado na API; agendamento em Spot sujeito à capacidade regional |
| Private Cluster + Private DNS externo | `private_cluster_enabled = true`, `private_dns_zone_id` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` | — |
| Azure CNI Overlay + Cilium Dataplane & Network Policy | `network_profile` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` | Tráfego permitido (`200`) e negado (`timeout`) comprovados |
| Entra ID + Azure RBAC + Local Accounts Disabled | `azure_active_directory_role_based_access_control` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` | `--admin` rejeitado; API sem auth retornou `401` |
| OIDC Issuer + Workload Identity | `oidc_issuer_enabled`, `workload_identity_enabled` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` | Token OIDC trocado no Entra ID; leitura em `wi-test` (`200`) e negação em `tfstate` (`403`) |
| Key Vault Secrets Provider CSI | `key_vault_secrets_provider` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` | Montagem via `wi-sa` validada por SHA-256; pod sem `wi-sa` retido em `Pending` |
| Azure Policy (Gatekeeper v3) | `azure_policy_enabled = true` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` | Pods `azure-policy` e `gatekeeper-system` `Running` |
| Container Insights (`oms_agent` com MSI) | `oms_agent` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` | Pods `ama-logs` `Running` e LAW configurado |
| Diagnostic Settings (Control Plane) | `azurerm_monitor_diagnostic_setting.this` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` | `aks-diagnostics` confirmado via `az monitor diagnostic-settings list` |
| Managed Prometheus (`monitor_metrics`) | `monitor_metrics` | `PASS` | `PASS` | `PASS` | `PASS` (addon) | `PASS` | Add-on `ama-metrics` `Running`; ingestão completa exige Azure Monitor Workspace + DCR/DCE externos |
| Maintenance Windows | `maintenance_window_auto_upgrade` | `PASS` | `PASS` | `PASS` | `PASS` (API) | `PASS` | Configuração aceita pela API; disparo temporal não aguardado |
| Idempotência Terraform | `plan -detailed-exitcode` | `N/A` | `N/A` | `N/A` | `PASS` | `PASS` | `No changes` após `apply` em ambos os cenários |
| Cleanup & Reconciliação | `destroy` + `az group delete` + `kv purge` | `N/A` | `N/A` | `N/A` | `PASS` | `PASS` | `rg-ecel-modval-aks-202612201725` e `kvecemod20261220` removidos/purgados |
