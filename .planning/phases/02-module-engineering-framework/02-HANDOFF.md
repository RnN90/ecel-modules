# Phase 02 Planning Handoff

## 1. Resumo do Planejamento

O planejamento da **Phase 02: Module Engineering Framework & Lifecycle** foi concluído localmente em `.planning/` (sem alterar código, contratos, policies, releases ou repositórios irmãos).

- **Planos consolidados:** `02.1-PLAN.md` (Security & Engineering Readiness — prazo `28/12/2026`), `02.2-PLAN.md` (Generic Metadata, Policies & Governance Sync), `02.3-PLAN.md` (Module Golden Path, Lifecycle & Independent Testing Framework) e `02.4-PLAN.md` (Engineering Foundation Acceptance & Wave 1 Readiness).
- **Ambiente (`linux-lab03`):** partição `/` com **18 GB livres** (bloqueio de espaço resolvido).

## 2. Decisões Estratégicas Consolidadas para Autorização Única

Antes de iniciar a execução do Plan `02.1` e seguintes, solicita-se decisão humana sobre os 4 pontos abaixo (`02-CONTEXT.md` §4):

1. **`RS-003` / `ECEL-FND-013` (Gitleaks):** autorizar auditoria de `gitleaks v8.30.1` via `trivy rootfs` e eventual atualização do lockfile (ou escolha de scanner alternativo) antes de `28/12/2026`.
2. **`DECISION-06` (`TFLint 0.66.0` & `Trivy 0.77.0`):** renovar aceite datado para `TFLint 0.66.0` (sem release upstream mais recente) ou adotar o padrão `AZURE-001` (`AZ-CD-06`: Trivy `0.77.0` ativo e `TFLint` segregado).
3. **`AVD-AZU-0010` (`function-app-flex`):** renovar exceção datada sob `ADR-003` (zero bypass `AzureServices`) ou planejar evolução futura com Private Endpoint + `public_network_access_enabled = false`.
4. **Modelo de Metadata (`project_type`):** aprovar os campos candidatos (`program`, `project_type`, `project_id`, `environment`, `owner`, `cost_center`, `region`, `data_classification`, `budget_usd`, e `lab_id` obrigatório apenas quando `project_type == "lab"`).
