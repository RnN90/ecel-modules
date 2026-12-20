# Plano de Homologação Cloud (Nível 4) e Critérios Nível 5 — `azure/aks-cluster`

> **Status:** PREPARADO (não executado nesta rodada — nenhuma ação cloud autorizada).

## 1. Arquitetura de Isolamento e Identidade

- **Root module isolado:** diretório dedicado efêmero para homologação Nível 4 (ex.: `tests/cloud-integration/aks-cluster/`, não provisionado nesta rodada), consumindo `modules/azure/aks-cluster` via referência local ou SHA candidato.
- **Resource Group dedicado:** `rg-ecel-modval-aks-<run_id>` (criado no início da execução e destruído ao término).
- **Remote State segregado:** Storage Account dedicada à validação do catálogo com container `tfstate-modval` e chave `aks-cluster/<run_id>.tfstate` (criptografia em repouso + bloqueio de acesso público).
- **Identidade de execução:** Service Principal / User Assigned Managed Identity federada via **OIDC** (GitHub Actions ou runner autorizado) com escopo estrito ao Resource Group `rg-ecel-modval-aks-<run_id>`:
  - `Contributor` no Resource Group de validação (para criar VNet, Subnets, LAW, Managed Identity, Private DNS e AKS).
  - `User Access Administrator` restrito ao escopo do `rg-ecel-modval-aks-<run_id>` (ou `Role Based Access Control Administrator` com condição) apenas para atribuir `Network Contributor` / `Private DNS Zone Contributor` à identidade do cluster e `Azure Kubernetes Service RBAC Cluster Admin` à identidade de teste.
  - **Proibido:** permissões em nível de Subscription ou Tenant.

## 2. Região, Quotas, SKUs e Estimativa de Custo

- **Região candidata:** `eastus2` (alinhada ao `AZURE-001` e ampla disponibilidade de quotas/AZs).
- **Verificação prévia de quotas:**
  - `Standard BS Family vCPUs` >= 4 vCPUs (ou `Standard DSv5 Family vCPUs` >= 8 vCPUs para cenário multi-pool).
  - `Public IP Addresses` >= 2 (para Load Balancer Standard / outbound).
  - `Managed Clusters` >= 1.
- **SKUs candidatos:**
  - **Cenário Econômico (Basic):** Control Plane `sku_tier = "Free"`, 1 node `Standard_B2s` (2 vCPU, 4 GiB) ou `Standard_D2s_v5` (caso `B2s` tenha restrição de CNI/pods).
  - **Cenário Enterprise (opcional):** Control Plane `sku_tier = "Standard"`, System Pool 2x `Standard_D2s_v5`, User Pool 1x `Standard_D2s_v5`.
- **Estimativa de custo (janela de 2 horas, `eastus2`):**
  - Cenário Basic (`Free` tier + 1x `Standard_B2s` + disco 64 GB + LB Standard): **~USD 0.15 a USD 0.35** por execução completa (~60–90 min).
  - Cenário Enterprise (`Standard` tier $0.10/h + 3x `Standard_D2s_v5` ~$0.096/h cada + LAW mínimo): **~USD 0.60 a USD 0.90** por execução (~60–90 min).
- **Limite rígido de duração:** timeout máximo de **120 minutos** (`destroy` automático em `always()` mesmo em caso de falha).

## 3. Dependências Externas e Conectividade para Testes

- **Dependências criadas no root module de homologação:** VNet (`10.20.0.0/16`), Subnet System (`10.20.1.0/24`), Subnet Apps (`10.20.2.0/24`), Log Analytics Workspace (`retention_in_days = 30`, `daily_quota_gb = 0.5`), User Assigned Managed Identity (para Workload Identity test).
- **Estratégia de conectividade:**
  - Para teste com `private_cluster_enabled = false` + `authorized_ip_ranges = ["<runner_ip>/32"]`: acesso direto autenticado via Entra ID (`kubelogin` / `az aks get-credentials` com RBAC).
  - Para teste com `private_cluster_enabled = true`: execução via runner privado na VNet ou `az aks command invoke` / jumpbox efêmero na VNet (sem expor API server público).

## 4. Plano de Execução, Testes Funcionais e Cleanup

1. **Pre-flight:** `terraform fmt`, `terraform validate`, `make quality`, verificação de quota e orçamento.
2. **Deploy (`apply`):** provisionar dependências externas + `module.aks` e registrar tempo e outputs (`id`, `oidc_issuer_url`, `identity`).
3. **Testes funcionais em runtime:**
   - Estado do cluster (`Succeeded` / `Running`) e dos node pools.
   - Nodes `Ready` (`kubectl get nodes`).
   - Acesso autenticado à API Kubernetes via Entra ID / Azure RBAC (confirmar que conta local admin está desativada).
   - Deploy de workload sintético (Deployment + Service ClusterIP + Pod de teste).
   - Comunicação interna Service ↔ Pod e resolução DNS via CoreDNS (`nslookup kubernetes.default`).
   - Workload Identity: ServiceAccount anotado com `azure.workload.identity/client-id` + Federated Identity Credential obtendo token OIDC.
   - Controles de rede e segurança: verificação de Network Policy, `only_critical_addons_enabled` (taint no system pool) e Azure Policy Gatekeeper pods.
   - Idempotência: segundo `terraform plan -detailed-exitcode` retornando `0` (no changes).
4. **Cleanup e reconciliação:**
   - `terraform destroy -auto-approve` completo.
   - Verificação pós-destroy (`az group exists --name rg-ecel-modval-aks-<run_id>` == `false`), incluindo verificação do `node_resource_group` (`MC_*`) e ausência de discos/IPs/LBs órfãos.
5. **Sanitização de evidências:** remover tokens, IDs de subscription completos ou dados sensíveis dos logs antes de anexar ao relatório de promoção para `CLOUD VALIDATED`.

## 5. Critérios Nível 5 — Promoção Futura a `ENTERPRISE READY`

- Módulo `CLOUD VALIDATED` com evidência completa do Nível 4 arquivada.
- Conformidade integral dos Quality Gates **sem** gates `DEFERRED` (regularização definitiva de `RS-003` / `secrets`).
- Zero exceções de segurança vencidas ou críticas.
- Histórico de estabilidade/compatibilidade e guia de upgrade validado em composição real (ex.: ECEL Enterprise).
