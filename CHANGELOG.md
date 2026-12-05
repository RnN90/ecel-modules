# Changelog

## Unreleased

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
