# Estado do Planejamento (GSD)

- **Fase ativa:** Phase 01.1 — Governance Synchronization & CI Validation (`CONCLUÍDA — GO para merge na ordem definida`)
- **Branches & PRs abertos (sem merge):**
  - `RnN90/ecel`: `docs/module-first-governance` (`c9726f4`) → PR #2 (`https://github.com/RnN90/ecel/pull/2`)
  - `RnN90/ecel-template`: `docs/module-first-template` (`55024fa`) → PR #1 (`https://github.com/RnN90/ecel-template/pull/1`)
  - `RnN90/ecel-modules`: `docs/module-first-realignment` → PR #8 (`https://github.com/RnN90/ecel-modules/pull/8`)
- **Último release publicado (`ecel-modules`):** `v0.4.0` (`4b0f76fe04b553159ad07ea8b9641024464ac761`)
- **Avaliação SemVer (`ADR-015`):** `v0.4.1` (`patch`) recomendada após merge (somente alterações documentais/governança, sem alteração de contratos Terraform).

## Resultados de Validação Consolidados

- `ecel` (local): `26` unit tests `OK`; `scripts/governance_checks.py` `G01`–`G06`, `G08` `PASS`, `G07` `DEFERRED` (`ECEL-FND-013`).
- `ecel-template` (local + CI run `50509255808`): `6` unit tests `OK`; `make repository-check` `PASS` (`success`).
- `ecel-modules` (local + CI run `50509130742`): `repository-check` `PASS`; `quality` `PASS` em todos os gates aplicáveis da fixture e dos 11 módulos (`66` runs `terraform test` `passed`); `secrets` `DEFERRED` (`RS-003` / `ECEL-FND-013`); gates Python `NOT APPLICABLE`.
- **Ordem recomendada de merge:** 1) `RnN90/ecel#2` → 2) `RnN90/ecel-template#1` → 3) `RnN90/ecel-modules#8`.
