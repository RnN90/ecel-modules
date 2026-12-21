# Roadmap GSD — `ecel-modules`

## Phase 01 — Strategic Realignment & Repository Standardization (`CLOSED`)

- **01:** Realinhamento documental, `CATALOG.md`, `ROADMAP.md`, `MATURITY_MODEL.md`, `TESTING_STRATEGY.md`, padronização dos 11 módulos.
- **01.1:** Sincronização normativa em `ecel#2`, `ecel-template#1` e `ecel-modules#8` + validação em CI.
- **01.2:** Merge coordenado, validação pós-merge e publicação da release `v0.4.1` (`2d89faf7d9dd9e06a682eaf83d0fd9b1b5409aed`).

## Phase 02 — Module Engineering Framework & Lifecycle (`CLOSED — v0.5.0`)

Objetivo: estabelecer fundação de engenharia reutilizável, segura, reproduzível e enterprise para a expansão independente do catálogo.

- **Plan 02.1 — Security & Engineering Readiness (Prioridade Crítica):** Auditoria e plano de regularização das exceções `RS-003`/`ECEL-FND-013`, `DECISION-06` e `AVD-AZU-0010` (prazo `2026-12-28`), correções de código de guarda (`governance_checks.py`, `portable_quality.py`) e validação local da toolchain em `linux-lab03` (18 GB livres em `/`).
- **Plan 02.2 — Generic Metadata, Policies & Governance Sync:** Modelo de metadata genérico (`project_type`, `project_id`, `lab_id` condicional) no `ecel-template` (`foundation.rego`) com backward compatibility para `AWS-001` e `AZURE-001` e adoção opt-in.
- **Plan 02.3 — Module Golden Path, Lifecycle & Independent Testing Framework:** Padrão de criação e *Module Design Specification* enxuta, evolução do `MATURITY_MODEL.md` (promoção e regressão) e estratégia de validação em 5 níveis (Static → Contract → Composition → Cloud Integration → Enterprise Acceptance).
- **Plan 02.4 — Engineering Foundation Acceptance & Wave 1 Readiness:** Validação integrada dos entregáveis 02.1–02.3 e mapeamento de dependências reais da Onda 1 (`VNet`/`VPC`, `Subnets`, `NSG`/`SG`, `Private/VPC Endpoints`, `Private DNS`, `Managed Identity`, `IAM`, `Key Vault`/`KMS`, `ACR`/`ECR`, `AKS`/`EKS`).

## Phase 03 — Wave 1 Technology Expansion (`IN PROGRESS — azure/aks-cluster CLOUD VALIDATED v0.6.0`)

- **Entrega 01 (`modules/azure/aks-cluster`):** Especificado (`MDS.md`), implementado, validado nos Níveis 1–4 (`CLOUD VALIDATED`) com cleanup integral e publicação da release `v0.6.0` (`ADR-015`). Próximas capacidades Wave 1 (`vnet`, `acr-registry`, `key-vault`, `eks-cluster`, etc.) seguem planejadas.
- **Wave 02 (`modules/azure/apim-standard-v2`, `cosmos-sql-serverless`, `event-grid-servicebus`):** `apim-standard-v2` implementado e validado nos Níveis 1–3 (`CONTRACT VALIDATED`), evoluções retrocompatíveis (`additional_containers`, `additional_routes`) implementadas e plano de homologação cloud preparado (release candidata `v0.7.0`, sem publicação antes da validação cloud).
