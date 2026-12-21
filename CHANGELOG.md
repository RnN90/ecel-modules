# Changelog

## v0.7.0 — 2026-12-21

Entrega oficial da **Phase 03 — Wave 02 (Module Dependency Wave)**, classificação **`minor`** conforme `ADR-015`, promovendo `azure/apim-standard-v2`, `azure/cosmos-sql-serverless` (`additional_containers`) e `azure/event-grid-servicebus` (`additional_routes`) para **`CLOUD VALIDATED`** após homologação Nível 4 em `eastus2` com cleanup e reconciliação integral. Zero breaking changes para `AWS-001` e `AZURE-001`. Consuma sempre pelo SHA completo de 40 caracteres do commit do release na `main`.

**Conformidade parcial declarada:** o gate `secrets` permanece `DEFERRED` pela `RS-003` (`ECEL-FND-013`) até `2027-03-19` (UTC), com revisões intermediárias em `2027-01-19` e `2027-02-19`, e `DECISION-06` / `AVD-AZU-0010` (restrita a `function-app-flex`) permanecem vigentes sem ampliação.

- **Novo módulo `modules/azure/apim-standard-v2` (`CLOUD VALIDATED`, `azurerm >= 5.14.0, < 6.0`):**
  - Instância `StandardV2` com Outbound VNet Integration (`External` exigindo NSG associado à subnet delegada `Microsoft.Web/serverFarms`), Managed Identity, hardening TLS/SSL (atributos `azurerm 5.14.0+`), `min_api_version` opcional (`null` por padrão para evitar drift no `StandardV2`), Diagnostic Settings opcionais, `MDS.md`, `examples/basic`, `examples/enterprise` e testes `contract.tftest.hcl` + `composition.tftest.hcl`.
  - Homologação Cloud Integration em `eastus2`: cenários Basic (`HTTP 200` / `404`) e Enterprise (Outbound VNet Integration até backend privado ACI sem IP público, `HTTP 200` autorizado / `HTTP 401` não autorizado, idempotência `0/0/0`, Diagnostic Settings, `terraform destroy` e purge de soft-delete).
- **Evoluções retrocompatíveis (`CLOUD VALIDATED` na cobertura executada; `AZURE-001` preservado):**
  - `modules/azure/cosmos-sql-serverless`: variável opcional `additional_containers` (com TTL por container) + output `additional_containers`, validada em `eastus2` (contrato legado → evolução sem replacements, idempotência `0/0/0`, bloqueio externo VNet `HTTP 401` e cleanup).
  - `modules/azure/event-grid-servicebus`: variável opcional `additional_routes` (fila Service Bus + role assignment + event subscription filtrada) + output `additional_queue_ids`, validada em `eastus2` (contrato legado → evolução sem replacements, publicação CloudEvents 1.0 com bloqueio `HTTP 401` sem role, entrega seletiva em `shipments` e `payments`, idempotência `0/0/0` e cleanup).

## v0.6.0 — 2026-12-20

Entrega oficial do módulo **Azure AKS Cluster** (`modules/azure/aks-cluster`) na **Phase 03 — Wave 01 Technology Expansion**, classificação **`minor`** conforme `ADR-015`. Nenhum contrato, arquivo HCL funcional ou lockfile dos 11 módulos existentes foi alterado; zero breaking changes para `AWS-001` e `AZURE-001`. Consuma sempre pelo SHA completo de 40 caracteres do commit do release na `main`.

**Conformidade parcial declarada:** o gate `secrets` permanece `DEFERRED` pela `RS-003` (`ECEL-FND-013`) até `2027-03-19` (UTC), com revisões intermediárias em `2027-01-19` e `2027-02-19`, e `DECISION-06` / `AVD-AZU-0010` (restrita a `function-app-flex`) permanecem vigentes sem ampliação.

- **Novo módulo `modules/azure/aks-cluster` (`CLOUD VALIDATED`, `azurerm >= 5.14.0, < 6.0`):**
  - *Module Design Specification* (`MDS.md`), `examples/basic/` (`Standard_D2s_v5`), `examples/enterprise/`, `tests/contract.tftest.hcl` (19 runs) e `tests/fixtures/composition/` + `tests/composition.tftest.hcl` (1 run).
  - Secure defaults: Private Cluster (`private_cluster_enabled = true`), `local_account_disabled = true`, Entra ID + Azure RBAC (`role_based_access_control_enabled = true`), OIDC Issuer + Workload Identity habilitados, Azure CNI Overlay + Azure Network Policy, `only_critical_addons_enabled = true`, `node_public_ip_enabled = false`, `azure_policy_enabled = true` e `run_command_enabled = false`.
  - Suporte a múltiplos User Node Pools por chave estável (autoscaling, Availability Zones, Spot sem `max_surge`), Cilium dataplane opcional, Key Vault Secrets Provider CSI opcional, Container Insights (`oms_agent`), Managed Prometheus (`monitor_metrics`) e Diagnostic Settings.
  - Homologação Cloud Integration (Nível 4) executada em `eastus2` com identidade operacional isolada e executor privado na VNet (cenários Basic `Free` e Enterprise `Standard` com Cilium, Workload Identity, Network Policy, Key Vault CSI, idempotência e cleanup integral).

## v0.5.0 — 2026-12-19

Consolidação integral da **Phase 02 — Module Engineering Framework & Lifecycle** (`Plan 02.2`, `Plan 02.3` e `Plan 02.4`), classificação **`minor`** conforme `ADR-015`. Nenhum contrato Terraform dos 11 módulos existentes, arquivo HCL funcional, lockfile ou caminho de módulo foi alterado; zero breaking changes para consumidores (`AWS-001` e `AZURE-001` permanecem em seus SHAs imutáveis atuais). Consuma sempre pelo SHA completo do commit do release, nunca pela tag.

**Conformidade parcial declarada:** o gate `secrets` continua `DEFERRED` pela `RS-003` (`ECEL-FND-013`) até `2027-03-19` (UTC), com revisões intermediárias em `2027-01-19` e `2027-02-19`. Os controles compensatórios são GitHub Secret Scanning, Push Protection e revisão humana do diff. Todos os demais gates aplicáveis da fixture e dos 11 módulos passaram no job `quality` do CI (`DECISION-06` e `AVD-AZU-0010` vigentes até `2027-03-19` UTC).

- **Metadata Genérico e Policies (`Plan 02.2`, `schema_version = 2`):**
  - `tests/fixtures/contract/policy/foundation.rego` e `metadata.json` sincronizados com `RnN90/ecel-template`, adotando o perfil `module-catalog` sem `lab_id`, região cloud ou orçamento artificiais.
  - Consistência normativa sincronizada entre `RnN90/ecel#4` (`22f2238`), `RnN90/ecel-template#3` (`e62c807`) e `RnN90/ecel-modules#12` (`2dd3eca`).
- **Module Golden Path & Lifecycle (`Plan 02.3`):**
  - Novo [docs/MODULE_GOLDEN_PATH.md](docs/MODULE_GOLDEN_PATH.md): estrutura obrigatória/condicional, *Module Design Specification* (MDS), regra anti-monolito, padrões de contratos Terraform, onboarding e validação conceitual com `azure/aks-cluster` (sem implementação HCL).
  - [docs/MATURITY_MODEL.md](docs/MATURITY_MODEL.md): critérios de promoção/regressão e gestão de versões/lifecycle (`ADR-015`, `moved` blocks, *state migration*, *rollback*, `DEPRECATED`).
  - [docs/TESTING_STRATEGY.md](docs/TESTING_STRATEGY.md): estratégia de validação em 5 níveis (Static, Contract, Composition, Cloud Integration, Enterprise Acceptance).
- **Aceite Integrado (`Plan 02.4`):** matriz normativa cross-repo validada, regularização operacional de `RS-003` e `DECISION-06` nos consumidores (`AWS-001#8`, `AZURE-001#12`) e prontidão para a Wave 1 (pós-Phase 02).

## v0.4.2 — 2026-12-19

Formalização das decisões de segurança do **Plan 02.1** e correção no Quality Framework (classificação `patch` conforme `ADR-015`). Nenhum contrato Terraform dos 11 módulos, arquivo HCL funcional, lockfile ou caminho de módulo foi alterado; os consumidores `AWS-001` e `AZURE-001` permanecem em seus SHAs imutáveis atuais (`0b0aebb`, `a08183d`, `4b0f76f`). Consuma sempre pelo SHA completo do commit do release, nunca pela tag.

**Conformidade parcial declarada:** o gate `secrets` continua `DEFERRED` pela `RS-003` (`ECEL-FND-013`) até `2027-03-19` (UTC), com revisões intermediárias em `2027-01-19` e `2027-02-19`. O Gitleaks (`8.24.3`/`8.30.1`) permanece bloqueado; os controles compensatórios são GitHub Secret Scanning, Push Protection e revisão humana do diff. Todos os demais gates aplicáveis da fixture e dos 11 módulos passaram no job `quality` do CI.

- **Quality Framework (`scripts/portable_quality.py`):** corrigido o import `rb002_guard` → `remote_scanner_guard` (preservando o comportamento fail-closed).
- **Exceções formalizadas até `2027-03-19` (UTC), com revisões intermediárias em `2027-01-19` e `2027-02-19`:**
  - `RS-003` (`ECEL-FND-013`): gate `secrets` mantido em `DEFERRED` após inelegibilidade da candidata `gitleaks v8.30.1`.
  - `DECISION-06`: `governance/remote-scanner-acceptance.json` atualizado com escopo restrito aos 9 CVEs analisados em `opa 1.23.0`, `terraform-docs 0.25.1`, `tflint 0.66.0` e `trivy 0.77.0`.
  - `AVD-AZU-0010`: renovado marcador `#trivy:ignore:AVD-AZU-0010:exp:2027-03-19` em `modules/azure/function-app-flex/main.tf` sem alteração de contrato ou recursos.
- **Roadmap (`docs/ROADMAP.md`):** registrada avaliação futura de Private Endpoint + `public_network_access_enabled = false` no `function-app-flex` e diretriz da Onda 1 para `ECEL — AI Gateway Enterprise Platform`.

## v0.4.1 — 2026-12-19

Realinhamento estratégico e padronização documental do catálogo (**Phase 01: Module-First Engineering**, classificação `patch` conforme `ADR-015`). Nenhum contrato Terraform, arquivo HCL, default de segurança, lockfile ou caminho de módulo foi alterado; os outros módulos e releases anteriores permanecem compatíveis. Consuma sempre pelo SHA completo do commit do release, nunca pela tag.

**Conformidade parcial declarada:** o gate `secrets` continua `DEFERRED` pela `RS-003` (`ECEL-FND-013`) até 28/12/2026. O Gitleaks não é executado; os controles compensatórios são o GitHub Secret Scanning, o Push Protection e a revisão humana do diff. Todos os demais gates aplicáveis da fixture e dos 11 módulos passaram no job `quality` do CI.

- **Posicionamento estratégico:** atualização de `README.md`, `CONTRIBUTING.md` e `docs/TERRAFORM_MODULE_STANDARDS.md` para **Module-First Engineering**, com formalização dos 13 princípios arquiteturais e sincronização normativa em `RnN90/ecel` (PR #2) e `RnN90/ecel-template` (PR #1).
- **Catálogo, roadmap, maturidade e testes:** criação de `docs/CATALOG.md`, `docs/ROADMAP.md` (12 domínios independentes de LABs), `docs/MATURITY_MODEL.md` (7 estados auditáveis) e `docs/TESTING_STRATEGY.md`.
- **Padronização dos 11 módulos existentes:** atualização dos `README.md` de `modules/aws/*` (6) e `modules/azure/*` (5) com distinção explícita entre fonte oficial (`ecel-modules`), responsabilidade atual, segurança/FinOps, consumidores conhecidos (`AWS-001` e `AZURE-001`), maturidade (`CONTRACT VALIDATED`) e histórico legítimo de homologação, mantendo intactos os blocos `terraform-docs`.
- **Compatibilidade dos consumidores:** `AWS-001` e `AZURE-001` permanecem inalterados em seus SHAs imutáveis (`0b0aebb`, `a08183d`, `4b0f76f`).

## v0.4.0 — 2026-12-07

Adição compatível em `modules/aws/http-api-lambda`; os outros módulos não mudam. Consuma pelo SHA completo do commit do release, nunca pela tag.

**Conformidade parcial declarada:** o gate `secrets` continua DEFERRED pela RS-003 (ECEL-FND-013) até 28/12/2026, com os mesmos controles compensatórios do v0.2.0.

- **`cors`** (opcional, nulo por padrão): origens HTTPS, métodos e headers exatos, validados um a um, sem curinga (nem parcial) e sem credenciais do navegador. As rotas continuam com `AWS_IAM`.
- **Consumidor:** frontend do AWS-001 (Phase 02.3).

## v0.3.0 — 2026-12-07

Adição compatível em `modules/aws/dynamodb-table`; os outros módulos não mudam. Consuma pelo SHA completo do commit do release, nunca pela tag.

**Conformidade parcial declarada:** o gate `secrets` continua DEFERRED pela RS-003 (ECEL-FND-013) até 28/12/2026, com os mesmos controles compensatórios do v0.2.0.

- **`global_secondary_indexes`** (opcional, vazio por padrão): índices secundários globais com chaves tipadas e projeção `KEYS_ONLY`, `INCLUDE` ou `ALL`. Usa `key_schema`, porque `hash_key` e `range_key` do índice estão obsoletos no provider 6.73.0.
- **`index_arns`**: ARN de cada índice, para permissões de `Query` restritas.
- **Consumidor:** listagem de remessas do AWS-001 (Phase 02.2.3).

## v0.2.0 — 2026-12-05

Extração agrupada dos componentes Terraform reutilizáveis do AWS-001 e do AZURE-001 (Phase 02.1.2). Adição compatível: `modules/aws/work-queue` não mudou. Consuma pelo SHA completo do commit do release, nunca pela tag.

**Conformidade parcial declarada:** o gate `secrets` continua DEFERRED pela RS-003 (ECEL-FND-013) até 28/12/2026. O Gitleaks não é executado; os controles compensatórios são o GitHub Secret Scanning, o Push Protection e a revisão humana do diff.

### Módulos novos

| Módulo | Origem homologada |
| --- | --- |
| `modules/aws/lambda-function` | AWS-001 `functions.tf`: log group, role com boundary, política inline e função |
| `modules/aws/http-api-lambda` | AWS-001 `api.tf`: HTTP API, integração, rota IAM, stage, permissão e log group de acesso |
| `modules/aws/eventbridge-sqs-route` | AWS-001 `main.tf`: bus, regra, DLQ de entrega, policies das filas e target |
| `modules/aws/dynamodb-table` | AWS-001 `main.tf`: tabela on-demand |
| `modules/aws/dlq-alarm` | AWS-001 `api.tf`: alarmes das DLQs |
| `modules/azure/function-app-flex` | AZURE-001 `modules/flex-app` |
| `modules/azure/event-grid-servicebus` | AZURE-001 `modules/event-transport` |
| `modules/azure/cosmos-sql-serverless` | AZURE-001 `modules/shipment-store` |
| `modules/azure/log-analytics-app-insights` | AZURE-001 root: workspace e Application Insights |
| `modules/azure/apim-consumption-api` | AZURE-001 `api.tf`: ciclo, APIM, API, operação e policy |

### Decisões de granularidade

- **Granularidade por capacidade com contrato de segurança próprio.** Recursos que só existem para a capacidade ficam no módulo:
  - IAM e CloudWatch Logs vão com a função Lambda (role, boundary, política mínima e log group) e com a HTTP API (permissão de invocação e access logs);
  - Storage Accounts e Managed Identities vão com o Function App (host storage por identidade) e com o transporte de eventos (dead-letter);
  - as role assignments internas da capacidade também ficam no módulo, por exemplo a identidade do topic na fila e no dead-letter.
- **Sem módulos genéricos de Storage Account ou Managed Identity.** As duas contas do AZURE-001 têm regras de rede diferentes: só a de runtime precisa da exceção AVD-AZU-0010. Separá-las num módulo comum ampliaria essa exceção ou criaria uma abstração sem segundo consumidor.
- **Fora do catálogo:**
  - DLQ de processamento, event source mapping e role assignments entre capacidades: dependem dos principais e das regras de negócio de cada LAB e pertencem à composição;
  - S3, VPC e componentes sem consumidor concreto.
- **HCL preservado.**
  - Só valores de negócio viraram inputs: nomes, rotas, filtros de evento, database e container, partition key, policy XML.
  - Defaults que antes eram constantes reproduzem exatamente os valores homologados.
  - Tags dos módulos AWS são opcionais (nulas): o AWS-001 aplica tags por `default_tags`, e o plan continua idêntico.
- **Endereços.**
  - Nomes de recursos com sentido de negócio passaram a nomes genéricos (`this`, `queue`, `writer`).
  - Os consumidores registram a correspondência em blocos `moved`.
  - `function-app-flex` mantém todos os endereços do `flex-app`.

### Testes

- Cada módulo tem `tests/contract.tftest.hcl` plan-only com provider mock e um exemplo planejado.
- Os runs de contrato do AZURE-001 (`consumer_access` e `deadletter_scope`) foram migrados sem alterar asserts nem expect_failures. Mudaram só endereços renomeados e inputs de negócio, agora explícitos.

- O exemplo do `lambda-function` usa um stub sintético (`handlers.zip`, 164 bytes) gerado de forma determinística a partir de `handlers.py`, versionado ao lado; o comando de geração está no README do módulo.

## v0.1.0 — 2026-12-05

Primeiro release do catálogo (ADR-015). Consuma pelo SHA completo do commit do release, nunca pela tag.

**Conformidade parcial declarada:** o gate `secrets` está DEFERRED pela RS-003 (ECEL-FND-013) até 28/12/2026. O Gitleaks não é executado e o scanner completo de secrets não cobriu este release. Controles compensatórios ativos: GitHub Secret Scanning, Push Protection e revisão humana do diff. Todos os demais gates aplicáveis da fixture e de `modules/aws/work-queue` passaram no job `quality` do commit do release.

### Revisão upstream dos scanners

- Revisão de 05/12/2026 15:17Z registrada em `governance/remote-scanner-acceptance.json`: TFLint 0.66.0 e Trivy 0.77.0 continuam as releases oficiais mais recentes. O aceite não foi renovado (aprovação, validade e condições inalteradas).

### Ocorrência: execução local do Gitleaks 8.24.3 (ECEL-FND-013)

- Em 05/12/2026, antes da adoção do framework RS-003 no catálogo, o binário afetado foi executado 4 vezes em linux-lab03, todas por `gitleaks detect --no-git --redact` sobre conteúdo próprio dos repositórios, sem credenciais cloud:
  - 2 pelo `repository_profile.py` do catálogo, numa verificação local sobre a cópia versionável do ecel-modules (ambas por volta de 14:54Z);
  - 2 pelo `make secret-check` do Azure-001, na validação dos PRs #3 e #4.
- Resultado das execuções: "no leaks found"; a saída ficou em logs temporários locais, não publicados.
- Verificação sem reexecutar o binário:
  - integridade: SHA-256 igual ao receipt homologado (`e18325d5…`), inclusive na cópia `~/.local/bin/gitleaks`;
  - nenhum processo remanescente;
  - nenhum crontab, unidade de usuário ou alteração em arquivos de shell, SSH ou Git;
  - nenhum arquivo inesperado alterado no período.
- Conclusão: sem indícios de exposição ou comprometimento. Limite: não há captura de rede retroativa.
- O binário não voltou a ser executado. No catálogo, o job `quality` e o `make quality` não o executam (RS-003).

### Primeiro módulo: `modules/aws/work-queue`

- Extraído sem alteração do AWS-001 (`terraform/modules/work-queue`): `main.tf`, `variables.tf`, `outputs.tf` e `versions.tf` byte a byte idênticos, inclusive validações, defaults e requisitos de providers.
- Testes de contrato transferidos do AWS-001 (`queue_contract`, `queue_reject_bad_name`, `queue_reject_bad_timeout`) e exemplo `examples/basic` planejado pelo `terraform test`, com provider mock.
- `.terraform.lock.hcl` do módulo fixa `hashicorp/aws 6.73.0` com os mesmos hashes do AWS-001, para os testes do catálogo.
- `repository_profile.py` descobre `modules/<cloud>/<nome>/`, inicializa cada módulo pelo lockfile (filesystem mirror quando `PROVIDER_MIRROR` é informado) e executa fmt, validate, TFLint, Trivy, terraform-docs e `terraform test`. A fixture mantém todos os gates.
- ADR-015 aprovada: SemVer do repositório inteiro e consumo pelo SHA completo do commit do release.

### Validação e publicação autônomas do catálogo

- Job `quality` no `ci.yml` existente: bootstrap da toolchain fixada, providers dos módulos adquiridos uma única vez por `terraform providers mirror` (verificados pelos lockfiles) e `make quality` fail-closed sobre a fixture e todos os módulos. Sem credenciais cloud, `id-token` ou secrets.
- Lock da toolchain alinhado ao do `ecel-template`, já homologado no ECEL (Trivy 0.77.0).
- `quality_gates.py` e `bootstrap_quality.py` iguais aos homologados no AWS-001 (RS-003, ECEL-FND-013): gate `secrets` DEFERRED até 28/12/2026, sem executar o Gitleaks, e `conformance.json` com a conformidade parcial. DEFERRED nunca conta como PASS.
- `repository_profile.py` passa a ler o status de cada gate da evidência do framework, não do exit code.
- TFLint e Trivy no runner: `remote_scanner_guard.py` igual ao do AWS-001, com registro próprio (`governance/remote-scanner-acceptance.json`) que estende a DECISION-06 ao catálogo. Vínculo por `repository_id`, só o job `quality` do `ci.yml`; mesmas versões, condições e validade (até 28/12/2026), sem renovação automática. `governance/repository.json` ganha o `repository_id`.
- Removido `scripts/rb002_guard.py`: o aceite RB-002 cobria só os repositórios anteriores e a homologação manual encerrada.
- Release somente de commit da `main` com o job `quality` aprovado.

### Homologação inicial do GitHub Actions

- `quality.yml` ativo somente por `workflow_dispatch` no runner `ubuntu-26.04`, sem artifacts, cache, secrets ou OIDC; evidências no job summary.
- Guard do aceite remoto temporário (`scripts/rb002_guard.py`): fora do escopo, prazo ou primeira execução aprovados, TFLint, Trivy e a auditoria de binários bloqueiam.

### Revisão final de engenharia

- Removidos a fixture Python comum, `metadata.json` e `policy/` duplicados, `pyproject.toml`/`uv.lock` sem projeto, diretórios placeholder (`modules/aws`, `modules/azure`, `examples`, `policies`, `terraform`), `docs/CONSUMERS.json` vazio e cópias de documentos do template.
- `make quality` valida a fixture de contrato com o perfil de aplicabilidade; a policy passa a avaliar os metadados da própria fixture.
- README e padrões de módulos reestruturados e revisados editorialmente.

### Histórico anterior

- Bootstrap inicial e política de documentação preservados no histórico.
- Localização integral da prosa e preservação da terminologia técnica.
- Consolidação de contratos, testes e consumo de módulos Terraform, com referências às fontes oficiais.
- Framework, pins, locks, licenças e fixtures técnicas preservados. Sem release, Deployment ou ativação de Workflow.
