# Phase 01 — Implementation Plan: Strategic Realignment & Repository Standardization

## 1. Objetivo da Fase

Alinhar documental e estruturalmente o `ecel-modules` à estratégia **Module-First Engineering**, preservando integralmente todos os contratos Terraform, implementações HCL, defaults de segurança, lockfiles, caminhos de módulos, releases históricos e compatibilidade com `AWS-001` e `AZURE-001`.

## 2. Decisões Técnicas Resolvidas

1. **Preservação integral de HCL, contratos e lockfiles:** Nenhum arquivo `.tf`, `.tftest.hcl`, `.terraform.lock.hcl` ou bloco `<!-- BEGIN_TF_DOCS -->`...`<!-- END_TF_DOCS -->` será alterado nesta fase, garantindo compatibilidade byte-a-byte para `AWS-001` e `AZURE-001` e conformidade com `terraform-docs --output-check`.
2. **Preservação do Quality Framework distribuído:** `Makefile`, `scripts/`, `governance/`, `.github/workflows/ci.yml`, `tests/fixtures/contract/` e `template-inventory.json` permanecem intactos para não quebrar a aderência ao `ecel-template` nem enfraquecer gates.
3. **SemVer (`ADR-015`):** A evolução documental/estratégica sem quebra de contrato não exige major version; classificação recomendada para futuro release é `minor` (ou `patch`), sem criação de tag ou release nesta fase.
4. **Estrutura documental consolidada sem duplicação:** `README.md` atua como ponto de entrada; `docs/CATALOG.md`, `docs/ROADMAP.md`, `docs/MATURITY_MODEL.md`, `docs/TESTING_STRATEGY.md` e `docs/TERRAFORM_MODULE_STANDARDS.md` formam a fonte normativa do catálogo.
5. **Governança central (`ecel` e `ecel-template`):** Conflitos normativos identificados são registrados como pendência externa de sincronização (`CONDITIONAL GO` para publicação global até atualização formal da governança central).

## 3. Ondas de Execução

### Onda 1 — Documentação Normativa e Estrutural do Catálogo
- Atualizar `docs/TERRAFORM_MODULE_STANDARDS.md` (Module-First Engineering, 13 princípios, padrão de README dos módulos).
- Criar `docs/CATALOG.md` (inventário oficial dos 11 módulos, contratos, maturidade, consumidores, dependências, releases).
- Criar `docs/ROADMAP.md` (12 domínios tecnológicos independentes de LABs).
- Criar `docs/MATURITY_MODEL.md` (7 estados auditáveis, critérios de entrada/saída, evidências, diferenciação entre análise estática, mocks, homologação indireta via LAB e validação cloud direta).
- Criar `docs/TESTING_STRATEGY.md` (auditoria do Quality Framework, regras de policy, estratégia futura de integração cloud independente).

### Onda 2 — Ponto de Entrada, Contribuição e Padronização dos 11 Módulos
- Atualizar `README.md` e `CONTRIBUTING.md` para Module-First Engineering.
- Padronizar `README.md` de todos os 6 módulos AWS (`dlq-alarm`, `dynamodb-table`, `eventbridge-sqs-route`, `http-api-lambda`, `lambda-function`, `work-queue`) e 5 módulos Azure (`apim-consumption-api`, `cosmos-sql-serverless`, `event-grid-servicebus`, `function-app-flex`, `log-analytics-app-insights`), distinguindo fonte oficial (`ecel-modules`), responsabilidade atual, consumidores conhecidos, histórico de homologação (`Origem:`), FinOps e maturidade, preservando integralmente `<!-- BEGIN_TF_DOCS -->`...`<!-- END_TF_DOCS -->`.
- Atualizar `CHANGELOG.md` com seção `[Unreleased]`.

### Onda 3 — Verificação Oficial e Consolidação GSD
- Executar `make repository-check`, validação Terraform (`fmt -check`, `validate`, `test` com mocks/provider check onde aplicável), verificação de links, política PT-BR, comparação de contratos/lockfiles/HCL com `origin/main` (`git diff`) e checagem de ausência de alterações em `AWS-001`, `AZURE-001` e recursos cloud.
- Registrar commits locais coerentes na branch `docs/module-first-realignment` (sem push).
- Produzir `.planning/phases/01-strategic-realignment/01-HANDOFF.md` e entregáveis finais.

## 4. Critérios de Aceite

Todos os 15 critérios de aceite definidos para a Phase 01 (alinhamento Module-First, consistência dos 11 módulos, independência conceitual de LABs, preservação do histórico legítimo, consumidores identificados, contratos/caminhos/releases intactos, LABs consumidores inalterados, zero recursos cloud criados/modificados, Quality Gates aplicáveis aprovados com ressalvas vigentes, roadmap e modelo de maturidade definidos, conflitos externos documentados, artefatos GSD e handoff consolidados).

## 5. Estratégia de Rollback

Como todas as alterações estão isoladas em commits locais na branch `docs/module-first-realignment` e não modificam contratos HCL, state, tags ou outros repositórios, o rollback completo consiste em retornar à `main`/`origin/main` (`git checkout main` ou `git branch -D docs/module-first-realignment`) ou reverter os commits específicos via `git revert`.
