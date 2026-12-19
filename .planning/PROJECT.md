# ECEL Modules — Projeto e Posicionamento Estratégico

## Visão

Catálogo independente de módulos Terraform de padrão enterprise do projeto **Enterprise Cloud Engineering Labs (ECEL)** sob a estratégia **Module-First Engineering**, com roadmap, governança, contratos, testes, documentação, versionamento e lifecycle próprios.

## Histórico de Fases

- **Phase 01 (01, 01.1 e 01.2) — CONCLUÍDA (`PASS / CLOSED`):** Realinhamento estratégico para **Module-First Engineering**, sincronização normativa de `RnN90/ecel` (`a9d653c`), `RnN90/ecel-template` (`d0d52ad`) e `RnN90/ecel-modules` (`2d89faf`), padronização documental dos 11 módulos existentes (6 AWS, 5 Azure) e publicação da release `v0.4.1` (`patch`, `ADR-015`).
- **Phase 02 — EM PLANEJAMENTO:** *Module Engineering Framework & Lifecycle* — regularização das exceções de segurança (`28/12/2026`), modelo genérico de metadata, Module Golden Path, evolução do Module Lifecycle, estratégia de testes independentes em 5 níveis e preparação da Onda 1 de expansão tecnológica.

## Posicionamento e Princípios

- **Estratégia oficial:** **Module-First Engineering** (formalizada em `RnN90/ecel`, `RnN90/ecel-template` e `RnN90/ecel-modules`).
- **Princípios arquiteturais:** Module-First Development, Infrastructure as Code Reusability, Infrastructure as a Platform Product, Single Source of Truth, Secure by Design, Least Privilege, Backward Compatibility, Consumer Independence, Immutable Consumption, Reproducibility, Composable Architecture, Independent Module Lifecycle e Quality Gates fail-closed.
- **Versionamento (`ADR-015`):** SemVer por repositório e consumo imutável por commit SHA completo de 40 caracteres.
- **Política de documentação:** PT-BR com terminologia técnica em inglês (`LANGUAGE_POLICY.md`).
