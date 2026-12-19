# Phase 02 — GSD Research & Pattern Mapping

## 1. Pesquisa de Exceções de Segurança (Verificado em 19/12/2026)

- **`RS-003` / `ECEL-FND-013` (Gitleaks `8.24.3`, expira `2026-12-28`):**
  - `gitleaks/gitleaks` possui release **`v8.30.1`** (`2026-03-21`), que corrige `CVE-2026-63728`, porém compila sobre **`go 1.24.11`** (`go.mod` em `v8.30.1`).
  - Gap detectado: `ecel/scripts/governance_checks.py:629-646` não verifica `valid_until` (`2026-12-28`) nem presença de credenciais cloud no gate `G07`, diferentemente de `ecel-modules/scripts/quality_gates.py:40-44` e `azure/.../scripts/secrets_gate.py:45-54`.
  - `ecel-template/docs/TOOLCHAIN_SECURITY.md` omite a ocorrência/exceção do Gitleaks `8.24.3`.
- **`DECISION-06` (TFLint `0.66.0` & Trivy `0.77.0`, expira `2026-12-28`):**
  - Verificado via GitHub Releases API: `tflint v0.66.0` (`2026-11-08`) e `trivy v0.77.0` (`2026-12-01`) continuam sendo as releases oficiais mais recentes.
  - Trivy `0.77.0` (Go `1.27.4`) zerou os achados OSV anteriores; os 4 achados MEDIUM/UNKNOWN remanescentes pertencem ao TFLint `0.66.0`.
  - `remote-scanner-acceptance.json:29` está com `checked_at` de `2026-12-05T15:17:14+00:00`, gerando warnings no CI.
  - Defeito latente: `ecel-modules/scripts/portable_quality.py:61` referencia `from rb002_guard import check as remote` (arquivo removido no `v0.1.0`; só não falha porque `CatalogToolchain` sobrescreve `require_local_risk_acceptance`).
- **`AVD-AZU-0010` (`modules/azure/function-app-flex/main.tf:28`, expira `2026-12-28`):**
  - Causa técnica: `azurerm_storage_account.runtime` usa `network_rules { default_action = "Deny"; bypass = ["None"]; virtual_network_subnet_ids = [var.subnet_id] }` para impedir bypass cross-tenant de `"AzureServices"`. Flex Consumption (`FC1`) acessa a Storage Account via VNet integration + service endpoint `Microsoft.Storage` + User-Assigned Managed Identity (`Storage Blob Data Owner`), incluindo fetch de pacotes no `OneDeploy`.
  - `AZURE-001/tests/test_terraform_hygiene.py:161-181` exige exatamente `#trivy:ignore:AVD-AZU-0010:exp:2026-12-28` no bloco `network_rules`.

## 2. Pattern Mapping: Metadata, Policies & Consumidores

- **`ecel-template/validation/quality-project/policy/foundation.rego:5`:** exige `{"program", "environment", "data_classification", "owner", "cost_center", "lab_id", "region"}`, `data_classification == "synthetic"` e `budget_usd > 0`.
- **`ecel-modules/tests/fixtures/contract/`:** cópia exata da fixture do `ecel-template`; `repository_profile.py:135-136` marca `policy` como `NOT APPLICABLE` para os módulos.
- **`AWS-001`:** usa `governance/metadata.json` (sem `owner`, com `cost_center: "ecel-learning"`, `lab_id: "aws-001"`) e `governance/policy/lab.rego` própria; `terraform/environments/lab/main.tf:9-15` lê `governance/metadata.json` para montar `local.tags` (`default_tags` no provider AWS).
- **`AZURE-001`:** usa `governance/metadata.json` (sem `owner` nem `budget_usd`, `cost_center: "ecel"`, `lab_id: "azure-001"`), não executa gate `policy` e define `local.tags` diretamente em HCL.
- **`governance/repository.json` (`role`):** nenhum script valida o campo `role` atualmente; `AWS-001` e `AZURE-001` usam `"lab"`, `ecel-modules` usa `"modules"`, `ecel-template` usa `"template"`.
