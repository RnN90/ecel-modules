# Changelog

## Unreleased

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
