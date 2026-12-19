# Modelo de Maturidade de Módulos

Este documento define o modelo objetivo e auditável de maturidade para os módulos do catálogo `ecel-modules`.

## Estados de Maturidade

| Estado | Significado |
| --- | --- |
| `PLANNED` | Capacidade priorizada no roadmap, ainda sem especificação de contrato aprovada. |
| `DESIGNED` | Contrato (inputs, outputs, defaults de segurança, dependências e escopo) especificado e revisado, antes da implementação HCL. |
| `IMPLEMENTED` | Código Terraform (`main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`), exemplo e documentação inicial escritos. |
| `CONTRACT VALIDATED` | Módulo aprovado em todos os Quality Gates estáticos aplicáveis (`fmt`, `validate`, TFLint, Trivy, `terraform-docs`), com `.terraform.lock.hcl` e `terraform test` (`command = plan` com `mock_provider`) aprovados. |
| `CLOUD VALIDATED` | Módulo aprovado em testes de integração direta executados pelo próprio catálogo contra ambiente cloud real (provisionamento, asserções e cleanup completos), além dos critérios de `CONTRACT VALIDATED`. |
| `ENTERPRISE READY` | Módulo `CLOUD VALIDATED` com conformidade integral de segurança (sem gate `secrets` em `DEFERRED` e sem exceções críticas pendentes), documentação completa, histórico de estabilidade/compatibilidade e suporte formal ao lifecycle. |
| `DEPRECATED` | Módulo substituído ou descontinuado, com substituto indicado, prazo comunicado e guia de migração; remoção apenas em `major`. |

## Matriz de Critérios e Evidências

| Estado | Critério de entrada | Critério de saída / Evidências obrigatórias | Limitações explícitas |
| --- | --- | --- | --- |
| `PLANNED` | Necessidade arquitetural registrada em issue ou roadmap | Aprovação do escopo e responsabilidade do módulo | Sem código nem contrato |
| `DESIGNED` | Estado `PLANNED` | Especificação de inputs, outputs, defaults seguros e dependências revisada | Não validado por parser ou scanners |
| `IMPLEMENTED` | Estado `DESIGNED` | Arquivos `.tf`, `examples/`, `tests/` e `README.md` presentes no repositório | Pode conter pendências de lint, segurança ou contrato |
| `CONTRACT VALIDATED` | Estado `IMPLEMENTED` + `.terraform.lock.hcl` | `make repository-check` `PASS`; `terraform-fmt`, `terraform-validate`, `terraform-lint`, `terraform-security`, `documentation` e `module-contract` (`terraform test` plan-only) com status `PASS` no CI/local | **Não** comprova comportamento real da API do provedor nem criação/destruição em nuvem; mocks testam apenas o contrato |
| `CLOUD VALIDATED` | Estado `CONTRACT VALIDATED` | Evidência auditável de `terraform test` de integração real executado diretamente pelo catálogo (apply → assert → destroy) em ambiente isolado | Pode ainda depender de exceções temporárias de scanner ou aguardar histórico de estabilidade |
| `ENTERPRISE READY` | Estado `CLOUD VALIDATED` | Conformidade integral nos Quality Gates (incluindo `secrets` ativo e sem exceções vencidas/críticas), lifecycle completo e revisão de segurança | Exige manutenção contínua a cada release de provider ou mudança de contrato |
| `DEPRECATED` | Qualquer módulo publicado com substituto ou fim de vida aprovado | Aviso no `README.md`, `CHANGELOG.md` e `CATALOG.md` com substituto, prazo e guia de migração | Não deve ser adotado por novos consumidores |

## Diferenciação Obrigatória de Evidências

Para evitar falsos positivos de prontidão, o catálogo distingue explicitamente quatro níveis de evidência:

1. **Análise estática (`fmt`, `validate`, TFLint, Trivy, `terraform-docs`):** verifica sintaxe, boas práticas, misconfigurations estáticas e sincronismo documental.
2. **Testes mockados (`terraform test` com `mock_provider` e `command = plan`):** verifica validações de variáveis, condicionais, geração de recursos no grafo de plan e outputs esperados, **sem** chamar APIs AWS ou Azure.
3. **Homologação indireta por consumidor (ex.: `AWS-001`, `AZURE-001`):** registra que a implementação correspondente foi executada com sucesso em ciclos reais de Deploy e Cleanup de um consumidor específico. Embora forneça evidência prática relevante, **não** substitui o teste de integração independente do catálogo.
4. **Homologação direta em nuvem e de segurança/lifecycle (`CLOUD VALIDATED` → `ENTERPRISE READY`):** executada de forma independente pelo catálogo, com credenciais isoladas e conformidade integral dos Quality Gates.

## Regras de Promoção e Estado Atual

- Nenhum módulo é promovido automaticamente para `ENTERPRISE READY`.
- Todos os **11 módulos existentes** encontram-se no estado **`CONTRACT VALIDATED`**, com **homologação indireta registrada** nos consumidores `AWS-001` e `AZURE-001`.
- Fatores que impedem a promoção imediata a `CLOUD VALIDATED` / `ENTERPRISE READY`:
  - Ausência de suite de integração cloud independente executada diretamente pelo `ecel-modules`.
  - Gate `secrets` atualmente em `DEFERRED` sob a exceção `RS-003` (`ECEL-FND-013`, válida até `2026-12-28`).
