# Estado do Planejamento (GSD)

- **Fase ativa:** Phase 02 — Module Engineering Framework & Lifecycle (`Plan 02.1 formalizado e pronto para PRs/merge; Plan 02.2 pronto para execução após merge do Plan 02.1`)
- **Decisões de segurança formalizadas (validade `2027-03-19` UTC; revisões em `2027-01-19` e `2027-02-19`, sem renovação automática):**
  - `RS-003` / `ECEL-FND-013` (Gitleaks suspenso; `detect-secrets` candidato complementar futuro; TruffleHog avaliável sob licença/uso)
  - `DECISION-06` (`opa 1.23.0`, `terraform-docs 0.25.1`, `tflint 0.66.0`, `trivy 0.77.0` — restrita aos 9 CVEs analisados em `02.1-SECURITY-ASSESSMENT.md`)
  - `AVD-AZU-0010` (`modules/azure/function-app-flex/main.tf:28` — `#trivy:ignore:AVD-AZU-0010:exp:2027-03-19`, sob `ADR-003`)
- **Branches de PR do Plan 02.1:**
  - `RnN90/ecel`: `fix/g07-exception-expiry`
  - `RnN90/ecel-template`: `docs/toolchain-security-audit`
  - `RnN90/ecel-modules`: `fix/plan-02-1-security-readiness`
- **Avaliação SemVer (`ADR-015`):** `v0.4.2` (`patch`) candidata no `ecel-modules` (não publicada).
