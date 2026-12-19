# Estratégia de Testes e Quality Gates

Este documento descreve o alinhamento do Quality Framework existente no `ecel-modules` com a estratégia **Module-First Engineering** e define a estratégia futura de testes de integração independentes.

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

## Auditoria de Alinhamento ao Module-First Engineering

1. **Dependência de credenciais no CI convencional:** o job `quality` em `.github/workflows/ci.yml` executa sem credenciais AWS/Azure, sem `id-token: write` e sem secrets. Esse modelo é preservado integralmente.
2. **Regra de `policy` vinculada a LABs (`tests/fixtures/contract/policy/foundation.rego`):**
   - A policy `foundation.rego` herdada do `ecel-template` exige `lab_id` (e a fixture `metadata.json` usa `cost_center: "learning"`).
   - Em `ecel-modules`, `scripts/repository_profile.py` aplica o gate `policy` somente à fixture de contrato e marca `NOT APPLICABLE` para os módulos.
   - **Decisão:** a fixture e a policy são preservadas intactas nesta fase para manter a paridade com o `ecel-template` e não enfraquecer gates. Uma eventual generalização de `lab_id` para metadados de catálogo ou consumidores enterprise deve ser avaliada na sincronização futura com o `ecel-template`.
3. **Semântica de resultados:** todos os relatórios registram fielmente `PASS`, `FAIL`, `BLOCKED`, `DEFERRED` e `N/A` conforme a evidência real executada.

## Estratégia Futura de Testes de Integração Independentes

Para promover módulos de `CONTRACT VALIDATED` para `CLOUD VALIDATED` sem depender de LABs consumidores:

1. **Separação de pipelines:**
   - **CI convencional (`ci.yml`):** permanece estático + `terraform test` plan-only com mocks, sem credenciais cloud, rodando em todo PR e push na `main`.
   - **CI de integração cloud (futuro, acionado sob demanda ou pré-release):** workflow dedicado em ambiente sandbox isolado, com OIDC de escopo mínimo e cleanup garantido mesmo em caso de falha.
2. **Escopo dos testes de integração:**
   - Cada módulo terá um conjunto opcional de testes de integração separados dos testes de contrato mockados (ou executados via configuração específica com `examples/`), validando criação real, comportamento de segurança em runtime e destruição limpa.
   - Resultados de integração serão registrados como evidência auditável no ciclo de promoção para `CLOUD VALIDATED`.
3. **Restrição vigente:** nenhuma infraestrutura cloud, workflow com OIDC ou teste de apply/destroy é criado ou executado na Phase 01.
