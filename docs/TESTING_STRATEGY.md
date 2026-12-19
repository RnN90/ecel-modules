# Estratégia de Testes e Quality Gates

Este documento descreve o alinhamento do Quality Framework existente no `ecel-modules` com a estratégia **Module-First Engineering** e define a estratégia em **5 níveis** de validação em camadas.

## Arquitetura Atual do Quality Framework

O `ecel-modules` consome o Quality Framework oficial do ECEL distribuído a partir do `ecel-template` (`template-inventory.json`), preservando integralmente o comportamento **fail-closed**:

| Gate / Mecanismo | Alvo | Estado esperado | Observação |
| --- | --- | --- | --- |
| `make repository-check` (`scripts/repository_checks.py`) | Repositório inteiro | `PASS` | Verifica arquivos obrigatórios, ausência de caminhos privados de usuário, pinning de actions/módulos Git (40-char SHA) e `.terraform-version` (`1.15.8`) |
| `terraform-fmt` | Fixture + todos os módulos | `PASS` | `terraform fmt -check -recursive` |
| `terraform-validate` | Fixture + todos os módulos | `PASS` | Inicializado com `-backend=false -lockfile=readonly` usando `.terraform.lock.hcl` (e `PROVIDER_MIRROR` no CI) |
| `terraform-lint` (`TFLint 0.66.0`) | Fixture + todos os módulos | `PASS` (sob `DECISION-06` no CI) / `RS-001` local | Fora do aceite vigente (`expires_on: 2027-03-19` UTC), retorna `BLOCKED` |
| `terraform-security` (`Trivy 0.77.0`) | Fixture + todos os módulos | `PASS` (sob `DECISION-06` no CI) / `RS-001` local | Severidades `HIGH,CRITICAL`, `--skip-check-update` |
| `documentation` (`terraform-docs 0.25.1`) | Fixture + todos os módulos | `PASS` | `markdown table --output-file README.md --output-mode inject --output-check .` |
| `policy` (`OPA 1.23.0`) | `tests/fixtures/contract` | `PASS` | Avalia `metadata.json` da fixture contra `policy/foundation.rego`. Módulos recebem `N/A` explícito |
| `secrets` (`Gitleaks 8.24.3`) | Conteúdo versionável | `DEFERRED` (até `2027-03-19` UTC) | Suspenso pela `RS-003` (`ECEL-FND-013`). `DEFERRED` nunca conta como `PASS`; `conformance.json` registra conformidade parcial |
| `module-contract` (`terraform test`) | Todos os módulos | `PASS` | `command = plan` com `mock_provider`, cobrindo contratos positivos, `expect_failures` e `examples/basic` |
| `supplementary-module-contract` | `tests/fixtures/contract` | `PASS` | `terraform test` plan-only sem provider externo |
| Gates Python (`ruff`, `mypy`, `pytest`, `uv`, `pip-audit`) | — | `NOT APPLICABLE` | Catálogo não contém produto Python nem dependências `uv` |

## Estratégia de Validação em 5 Níveis

1. **Nível 1 — Static Validation (Ativo em todo PR e push na `main`):**
   - `make repository-check`, `terraform fmt`, `terraform validate`, `TFLint`, `Trivy`, `Secret Scanning` (`DEFERRED` sob `RS-003` até `2027-03-19` UTC com GitHub Secret Scanning + Push Protection + revisão humana como controles compensatórios), `terraform-docs` e `OPA` (`foundation.rego` `schema_version = 2` sobre `tests/fixtures/contract/metadata.json`).
   - Execução 100% livre de credenciais cloud e reproduzível via `PROVIDER_MIRROR` / `.terraform.lock.hcl`.
2. **Nível 2 — Contract Testing (Ativo em todo PR e push na `main`):**
   - `terraform test` (`command = plan`) com `mock_provider`, cobrindo asserções positivas, `expect_failures` para validações de entrada e `precondition`s, verificação de outputs, testes de regressão e planejamento dos diretórios `examples/`.
3. **Nível 3 — Composition Testing (Planejado para expansão multi-módulo, sem credenciais cloud):**
   - Fixtures dedicadas que combinam múltiplos módulos do catálogo (ex.: rede + observabilidade + compute/AKS/EKS) via referências locais ou SHAs imutáveis, executando `terraform test` (`command = plan`) com `mock_provider` para validar compatibilidade entre outputs/inputs, ausência de ciclos, detecção de *replacement* inesperado e aderência de contratos compostos.
4. **Nível 4 — Cloud Integration (Estratégia futura para promoção a `CLOUD VALIDATED`):**
   - Homologação real independente dos LABs consumidores, executada em workflow dedicado sob demanda ou pré-release:
     - **Isolamento e identidade:** root modules de teste isolados, identidades segregadas via OIDC com permissões mínimas e Remote State segregado por execução.
     - **Controles e FinOps:** Quality Gates pré-execução, estimativas e limites rígidos de custo, aprovação explícita quando aplicável ao ambiente alvo e cleanup (`destroy`) garantido mesmo em caso de falha.
     - **Evidência:** logs sanitizados de criação, asserções em runtime e destruição completa anexados à promoção para `CLOUD VALIDATED`.
5. **Nível 5 — Enterprise Acceptance & Regression (Critério para `ENTERPRISE READY`):**
   - Conformidade integral sem gates `DEFERRED` (incluindo Secret Scanning ativo e zero exceções vencidas/críticas), validação contínua de compatibilidade retroativa para consumidores (`AWS-001`, `AZURE-001`, plataformas enterprise) e verificação de estabilidade/upgrade paths documentados.

## Auditoria de Alinhamento ao Module-First Engineering

1. **Dependência de credenciais no CI convencional:** o job `quality` em `.github/workflows/ci.yml` executa sem credenciais AWS/Azure, sem `id-token: write` e sem secrets. Esse modelo é preservado integralmente nos Níveis 1, 2 e 3.
2. **Modelo genérico de metadata (`schema_version = 2`, Plan 02.2):**
   - A policy `foundation.rego` herdada do `ecel-template` suporta os quatro perfis (`lab`, `enterprise`, `platform`, `module-catalog`) em modo *fail-closed* e sem fallbacks permissivos.
   - Em `ecel-modules`, `tests/fixtures/contract/metadata.json` adota o perfil `module-catalog` (sem `lab_id`, `region`, `environment` ou `budget_usd` artificiais), e `scripts/repository_profile.py` segue marcando `policy` como `NOT APPLICABLE` para os módulos individuais.
   - Consumidores legados (`AWS-001` e `AZURE-001`) preservam seus contratos e policies próprias mediante adoção **opt-in** de snapshots.
3. **Semântica de resultados:** todos os relatórios registram fielmente `PASS`, `FAIL`, `BLOCKED`, `DEFERRED` e `N/A` conforme a evidência real executada.
4. **Restrição vigente na Phase 02:** nenhuma infraestrutura cloud, workflow com OIDC ou teste de `apply`/`destroy` (Nível 4) é criado ou executado nesta fase.
