# Phase 03 — GSD Execution Plan: `modules/azure/aks-cluster`

## Ondas de Execução

1. **Onda 1 — Design e Especificação (`PLANNED` → `DESIGNED`):**
   - Consolidar Context, Requirements, Research, Pattern Map e `modules/azure/aks-cluster/MDS.md`.
2. **Onda 2 — Implementação Core e Exemplos (`DESIGNED` → `IMPLEMENTED`):**
   - Implementar `versions.tf`, `variables.tf`, `main.tf`, `outputs.tf`, `.terraform.lock.hcl`.
   - Implementar `examples/basic/` e `examples/enterprise/`.
   - Gerar `README.md` com `terraform-docs`.
3. **Onda 3 — Testes de Contrato, Composição e Preparação Cloud (`IMPLEMENTED` → `CONTRACT VALIDATED`):**
   - Implementar `tests/contract.tftest.hcl` (positivos, negativos `expect_failures`, `examples/`).
   - Implementar `tests/fixtures/composition/` (Nível 3: VNet + Subnets + Managed Identity + Log Analytics + Private DNS + AKS mockados/nativos).
   - Documentar preparação de Nível 4 (Cloud Integration) e critérios de Nível 5 (Enterprise Acceptance).
4. **Onda 4 — Quality Gates, Regressão, Catálogo e Revisão Independente:**
   - Executar `make repository-check`, `make quality` (todos os módulos + fixture) e `terraform test`.
   - Atualizar `docs/CATALOG.md`, `docs/ROADMAP.md`, `CHANGELOG.md`, `.planning/STATE.md` e `.planning/ROADMAP.md`.
   - Executar revisão técnica independente e registrar commits locais.
