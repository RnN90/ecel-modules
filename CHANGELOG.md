# Changelog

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
