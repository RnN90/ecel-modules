# Phase 02 — GSD Requirements

| ID | Requisito | Plano | Critério Verificável |
| --- | --- | --- | --- |
| `REQ-02-01` | Auditar e regularizar `RS-003` (`ECEL-FND-013`) antes de `2026-12-28`, incluindo validação de `valid_until` em `ecel/scripts/governance_checks.py` | `02.1` | Auditoria de `gitleaks v8.30.1` ou alternativa documentada; sem expiração silenciosa |
| `REQ-02-02` | Auditar e regularizar `DECISION-06` antes de `2026-12-28` e corrigir import `rb002_guard` em `portable_quality.py:61` | `02.1` | Decisão registrada no `remote-scanner-acceptance.json` ou segregação TFLint/Trivy; `portable_quality.py` sem import morto |
| `REQ-02-03` | Auditar e regularizar `AVD-AZU-0010` antes de `2026-12-28` preservando o contrato de `function-app-flex` | `02.1` | Renovação justificada ou plano de evolução sem quebrar `AZURE-001` |
| `REQ-02-04` | Validar `make bootstrap-quality` e `make quality` localmente no `linux-lab03` (18 GB livres em `/`) | `02.1` | Execução local registrada com status real (`PASS`/`DEFERRED`/`BLOCKED`) |
| `REQ-02-05` | Definir e implementar no `ecel-template` modelo de metadata genérico (`lab`, `enterprise`, `platform`, `module-catalog`) com `lab_id` condicional | `02.2` | `foundation.rego` e `metadata.json` suportam os 4 perfis sem fallbacks permissivos |
| `REQ-02-06` | Preservar 100% de compatibilidade com `AWS-001` e `AZURE-001` (adoção opt-in, sem migração forçada) | `02.2`, `02.4` | Testes positivos/negativos de compatibilidade aprovados; consumidores inalterados |
| `REQ-02-07` | Definir Module Golden Path oficial e *Module Design Specification* enxuta | `02.3` | Documento normativo no `ecel-modules` (e referência no `ecel-template`) sem framework concorrente |
| `REQ-02-08` | Evoluir `MATURITY_MODEL.md` com critérios de promoção, regressão, breaking changes, `moved` blocks, upgrade/rollback e elegibilidade de release (`ADR-015`) | `02.3` | Matriz completa de promoção/regressão e checklist de release publicados |
| `REQ-02-09` | Definir estratégia de testes independentes em 5 níveis (Static, Contract, Composition, Cloud Integration, Enterprise Acceptance) | `02.3` | `TESTING_STRATEGY.md` atualizado preservando CI convencional sem credenciais cloud |
| `REQ-02-10` | Validar ponta a ponta a fundação da Phase 02 e mapear dependências reais da Onda 1 de novos módulos | `02.4` | Gates nos 3 repositórios aprovados e matriz de dependências da Onda 1 consolidada |
