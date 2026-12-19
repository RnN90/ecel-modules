# ECEL Modules — Projeto e Posicionamento Estratégico

## Visão

Evoluir o `ecel-modules` de um repositório de extração reativa (*Incremental Shared Modules*) para um **catálogo independente de módulos Terraform de padrão enterprise** sob a estratégia **Module-First Engineering**, com roadmap, governança, contratos, testes, documentação, versionamento e lifecycle próprios.

## Posicionamento Estratégico

- **Estratégia anterior:** *Incremental Shared Modules* (ARCH-REPO), na qual módulos nasciam exclusivamente a partir de implementações homologadas nos LABs.
- **Nova estratégia:** **Module-First Engineering**. Os módulos nascem preferencialmente no `ecel-modules`, orientados por capacidades tecnológicas, necessidades arquiteturais e benefícios concretos de reúso, segurança, governança e manutenção, sem exigir a implementação prévia de um LAB consumidor.
- **Consumidores-alvo:** LABs educacionais AWS, Azure e multicloud; projetos enterprise do ECEL; AI Gateway Enterprise Platform; Internal Developer Platforms (IDPs); projetos de Kubernetes e Microservices; projetos futuros de Cloud Engineering e AI Engineering; e consumidores externos.

## Princípios Arquiteturais

1. Module-First Development
2. Infrastructure as Code Reusability
3. Infrastructure as a Platform Product
4. Single Source of Truth
5. Secure by Design
6. Least Privilege
7. Backward Compatibility
8. Consumer Independence
9. Immutable Consumption
10. Reproducibility
11. Composable Architecture
12. Independent Module Lifecycle
13. Quality Gates fail-closed

## Restrições de Governança e Segurança

- Versionamento do repositório inteiro via SemVer (`ADR-015`) e consumo imutável por commit SHA completo de 40 caracteres.
- Proibição de criação indiscriminada de módulos ou abstrações monolíticas sem benefício técnico.
- Separação estrita entre responsabilidades do módulo (capacidade tecnológica) e composição do consumidor (root module, providers, backends, identidade e autorizações entre capacidades).
- Política de documentação PT-BR com terminologia técnica em inglês (`LANGUAGE_POLICY.md`).
- Sincronização da governança central (`RnN90/ecel` e `RnN90/ecel-template`) dependente de aprovação externa antes de execução nos respectivos repositórios.
