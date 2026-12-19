# Modelo de Maturidade de Módulos

Este documento define o modelo objetivo e auditável de maturidade, promoção, regressão, versionamento e lifecycle para os módulos do catálogo `ecel-modules`.

## Estados de Maturidade

| Estado | Significado |
| --- | --- |
| `PLANNED` | Capacidade priorizada no roadmap, ainda sem *Module Design Specification* aprovada. |
| `DESIGNED` | *Module Design Specification* (contrato de inputs/outputs, defaults seguros, dependências e limites) revisada, antes da implementação HCL. |
| `IMPLEMENTED` | Código Terraform (`main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`), exemplo e documentação inicial escritos conforme o [Module Golden Path](MODULE_GOLDEN_PATH.md). |
| `CONTRACT VALIDATED` | Módulo aprovado em todos os Quality Gates estáticos aplicáveis (`fmt`, `validate`, TFLint, Trivy, `terraform-docs`), com `.terraform.lock.hcl` e `terraform test` (`command = plan` com `mock_provider`) aprovados. |
| `CLOUD VALIDATED` | Módulo aprovado em testes de integração direta executados pelo próprio catálogo contra ambiente cloud real (provisionamento, asserções e cleanup completos), além dos critérios de `CONTRACT VALIDATED`. |
| `ENTERPRISE READY` | Módulo `CLOUD VALIDATED` com conformidade integral de segurança (sem gate `secrets` em `DEFERRED` e sem exceções críticas ou vencidas pendentes), documentação completa, histórico de estabilidade/compatibilidade e suporte formal ao lifecycle. |
| `DEPRECATED` | Módulo substituído ou descontinuado, com substituto indicado, prazo comunicado e guia de migração; remoção apenas em `MAJOR`. |

## Matriz de Critérios e Evidências

| Estado | Critério de entrada | Critério de saída / Evidências obrigatórias | Limitações explícitas |
| --- | --- | --- | --- |
| `PLANNED` | Necessidade arquitetural registrada em issue ou [ROADMAP.md](ROADMAP.md) | Aprovação do escopo e responsabilidade do módulo | Sem código nem contrato |
| `DESIGNED` | Estado `PLANNED` | *Module Design Specification* (inputs, outputs, defaults seguros, limites e estratégia de testes) revisada | Não validado por parser ou scanners |
| `IMPLEMENTED` | Estado `DESIGNED` | Arquivos `.tf`, `examples/`, `tests/` e `README.md` presentes no repositório | Pode conter pendências de lint, segurança ou contrato |
| `CONTRACT VALIDATED` | Estado `IMPLEMENTED` + `.terraform.lock.hcl` | `make repository-check` `PASS`; `terraform-fmt`, `terraform-validate`, `terraform-lint`, `terraform-security`, `documentation` e `module-contract` (`terraform test` plan-only) com status `PASS` no CI/local | **Não** comprova comportamento real da API do provedor nem criação/destruição em nuvem; mocks testam apenas o contrato |
| `CLOUD VALIDATED` | Estado `CONTRACT VALIDATED` | Evidência auditável de `terraform test` de integração real executado diretamente pelo catálogo (`apply → assert → destroy`) em ambiente isolado (Nível 4 em [TESTING_STRATEGY.md](TESTING_STRATEGY.md)) | Pode ainda depender de exceções temporárias de scanner ou aguardar histórico de estabilidade |
| `ENTERPRISE READY` | Estado `CLOUD VALIDATED` | Conformidade integral nos Quality Gates (incluindo `secrets` ativo e sem exceções vencidas/críticas), lifecycle completo e revisão de segurança (Nível 5) | Exige manutenção contínua a cada release de provider ou mudança de contrato |
| `DEPRECATED` | Qualquer módulo publicado com substituto ou fim de vida aprovado | Aviso no `README.md`, `CHANGELOG.md` e `CATALOG.md` com substituto, prazo e guia de migração | Não deve ser adotado por novos consumidores |

## Regras de Promoção e Regressão

- **Promoção:** exige comprovação objetiva de todos os critérios de saída do estado alvo; nenhum módulo é promovido automaticamente para `CLOUD VALIDATED` ou `ENTERPRISE READY`.
- **Regressão obrigatória de estado:** um módulo regride automaticamente (ou tem sua elegibilidade bloqueada) quando:
  - um Quality Gate aplicável falha após alteração de código, provider ou toolchain (`CONTRACT VALIDATED` → `IMPLEMENTED`);
  - uma exceção de segurança aplicável expira sem renovação formal ou remediação (`ENTERPRISE READY` → `CLOUD VALIDATED` / `BLOCKED`);
  - uma mudança incompatível de provider ou CVE crítico sem mitigação invalida a homologação cloud anterior (`ENTERPRISE READY` → `CONTRACT VALIDATED`);
  - um contrato é marcado para descontinuação formal (`→ DEPRECATED`).

## Diferenciação Obrigatória de Evidências

Para evitar falsos positivos de prontidão, o catálogo distingue explicitamente quatro níveis de evidência:

1. **Análise estática (`fmt`, `validate`, TFLint, Trivy, `terraform-docs`):** verifica sintaxe, boas práticas, misconfigurations estáticas e sincronismo documental.
2. **Testes mockados (`terraform test` com `mock_provider` e `command = plan`):** verifica validações de variáveis, condicionais, geração de recursos no grafo de plan e outputs esperados, **sem** chamar APIs AWS ou Azure.
3. **Homologação indireta por consumidor (ex.: `AWS-001`, `AZURE-001`):** registra que a implementação correspondente foi executada com sucesso em ciclos reais de Deploy e Cleanup de um consumidor específico. Embora forneça evidência prática relevante, **não** substitui o teste de integração independente do catálogo.
4. **Homologação direta em nuvem e de segurança/lifecycle (`CLOUD VALIDATED` → `ENTERPRISE READY`):** executada de forma independente pelo catálogo, com credenciais isoladas e conformidade integral dos Quality Gates.

## Gestão de Versões, Contratos e Lifecycle (`ADR-015`)

O catálogo preserva integralmente a **ADR-015**:

- **SemVer por repositório (`MAJOR.MINOR.PATCH`):**
  - `PATCH`: correções internas sem alteração de contrato nem recriação de recursos, atualizações documentais e regularizações de governança/qualidade.
  - `MINOR`: novos módulos, novos inputs opcionais com defaults retrocompatíveis, novos outputs, evolução do framework de engenharia do catálogo sem breaking changes.
  - `MAJOR`: *breaking changes* (remoção/renomeação de variáveis ou outputs, alteração de defaults funcionais/de segurança que modifiquem comportamento existente, mudança de endereços de recursos sem `moved`, atualização incompatível de `required_providers` ou remoção de módulo `DEPRECATED`).
- **Consumo imutável e elegibilidade de release:** todo release é publicado exclusivamente sobre um commit homologado na `main` com Quality Gates aprovados; consumidores referenciam o commit SHA completo de 40 caracteres. Módulos devem atingir no mínimo `CONTRACT VALIDATED` para compor um release publicado.
- **Preservação de state, `moved` blocks e upgrades:**
  - Evite alterar endereços de recursos Terraform. Quando uma refatoração exigir mudança de endereço dentro do mesmo módulo, inclua blocos `moved` explícitos e documente o *upgrade path* no `CHANGELOG.md` e no `README.md` do módulo.
  - Alterações que exijam *replacement* destrutivo ou migração manual de state devem ser classificadas como `MAJOR`, acompanhadas de guia passo a passo de *state migration* e procedimento de *rollback* (retorno ao SHA anterior + orientação de state).
- **Processo de Deprecation (`DEPRECATED`):**
  - Exige anúncio explícito no `README.md` do módulo, `docs/CATALOG.md` e `CHANGELOG.md`, indicando módulo/versão substituta, janela mínima de transição e guia de migração. A remoção física do código ocorre somente em release `MAJOR` subsequente.

## Estado Atual do Catálogo

- Todos os **11 módulos existentes** encontram-se no estado **`CONTRACT VALIDATED`**, com **homologação indireta registrada** nos consumidores `AWS-001` e `AZURE-001`.
- Fatores que impedem a promoção imediata a `CLOUD VALIDATED` / `ENTERPRISE READY`:
  - Ausência de suite de integração cloud independente executada diretamente pelo `ecel-modules` (Nível 4).
  - Gate `secrets` atualmente em `DEFERRED` sob a exceção `RS-003` (`ECEL-FND-013`, válida até `2027-03-19` UTC, com revisões intermediárias em `2027-01-19` e `2027-02-19`).
