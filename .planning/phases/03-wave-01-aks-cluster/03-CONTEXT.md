# Phase 03 — GSD Context: Wave 01 Technology Expansion (`azure/aks-cluster`)

## 1. Propósito da Fase

Iniciar oficialmente a **Phase 03 (Wave 01 Technology Expansion)** do catálogo `ecel-modules` com o desenvolvimento do módulo **Azure AKS Cluster** (`modules/azure/aks-cluster`) sob a estratégia **Module-First Engineering** e o padrão **Enterprise-grade Engineering + Professional Efficiency**.

O módulo encapsula a capacidade tecnológica Azure Kubernetes Service (AKS) de forma independente de LABs consumidores, reutilizável por projetos ECEL (`AZURE-001` futuro ou ECEL Enterprise — Cloud Native Application Platform / AI Gateway Enterprise Platform) e por arquiteturas externas.

## 2. Baselines Oficiais

- **`RnN90/ecel`:** `22f2238520ac2528a88425e4bd1b32bcc77854a8`
- **`RnN90/ecel-template`:** `e62c807e4fe3715c805a66e0221519743aaab65b`
- **`RnN90/ecel-modules`:** `e364021b31eefc9e05705ac78ae95909f4777d2c` (release vigente `v0.5.0`)
- **`AWS-001`:** `c9138f470219c23aff8534936d32676f26fa1a8f`
- **`AZURE-001`:** `6a7c49414dfbe28e531a9d232fe24638d874ef78`

## 3. Escopo e Fronteiras

### Dentro do escopo desta rodada
- Discovery, pesquisa técnica oficial e verificação do schema real do provider `hashicorp/azurerm` (`5.14.0`, faixa `>= 5.14.0, < 6.0`).
- Registro GSD completo da Phase 03 (Context, Requirements, Research, Pattern Map, Plan, Verification, Handoff) e **Module Design Specification (`MDS.md`)**.
- Implementação de `modules/azure/aks-cluster/` seguindo o [Module Golden Path](../../../docs/MODULE_GOLDEN_PATH.md), com `examples/basic/`, `examples/enterprise/`, `tests/contract.tftest.hcl`, `tests/fixtures/composition/`, `.terraform.lock.hcl` e `README.md` sincronizado com `terraform-docs`.
- Preparação completa do plano e root module isolado de **Cloud Integration (Nível 4)** sem executar provisionamento cloud.
- Execução dos Quality Gates locais (`make repository-check`, `make quality`, `terraform test`), regressão integral dos 11 módulos existentes e atualização de catálogo/lifecycle (`CONTRACT VALIDATED`, release candidata `v0.6.0`).
- Commits locais na branch de trabalho.

### Fora do escopo (não autorizado nesta rodada)
- `terraform apply`, `terraform destroy`, deploy, cleanup ou criação de recursos/identidades/IAM/RBAC/OIDC na Azure.
- Alteração de Remote State ou Remote Backends.
- `git push`, abertura de PR, merge, tag ou publicação da release `v0.6.0`.
- Alterações funcionais nos 11 módulos existentes ou migração dos consumidores `AWS-001` e `AZURE-001`.
- Implementação do projeto consumidor ECEL Enterprise.

## 4. Segurança da Toolchain e Exceções Vigentes

- Preservadas integralmente as aceitações vigentes até `2027-03-19` UTC (revisões em `2027-01-19` e `2027-02-19`): `RS-003` / `ECEL-FND-013` (`secrets` `DEFERRED`), `DECISION-06` (`TFLint`/`Trivy` no CI) e `AVD-AZU-0010` (restrita a `function-app-flex`).
- **Proibido** estender `AVD-AZU-0010` ao módulo `aks-cluster` ou criar exceções de scanner para aprovar Quality Gates.
