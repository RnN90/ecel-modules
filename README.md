# ECEL Terraform Modules

Catálogo independente de módulos Terraform de padrão enterprise do projeto **Enterprise Cloud Engineering Labs (ECEL)**, orientado pela estratégia **Module-First Engineering** para AWS e Azure.

![Licença: Apache 2.0](https://img.shields.io/badge/licen%C3%A7a-Apache%202.0-blue) ![Módulos publicados: 11](https://img.shields.io/badge/m%C3%B3dulos%20publicados-11-blue)

O workflow `ci.yml` roda em Pull Requests, pushes na `main` e dispatch manual. O job `repository-check` verifica os padrões do repositório. O job `quality` executa os Quality Gates da fixture e de todos os módulos com a toolchain fixada, sem credenciais cloud. TFLint e Trivy rodam no runner somente sob o aceite DECISION-06 vinculado a este repositório (`governance/remote-scanner-acceptance.json`); fora dele, ficam `BLOCKED`.

## Visão geral

O catálogo adota a estratégia **Module-First Engineering**: o `ecel-modules` evolui como um produto de plataforma independente, com roadmap, governança, contratos, testes, documentação, versionamento e lifecycle próprios.

Os módulos nascem preferencialmente no catálogo a partir de capacidades tecnológicas, necessidades arquiteturais e benefícios concretos de reúso, segurança, governança e manutenção — sem exigir a implementação prévia de um LAB consumidor. Podem ser reutilizados por:

- LABs educacionais AWS, Azure e multicloud;
- Projetos enterprise do ECEL e Internal Developer Platforms (IDPs);
- AI Gateway Enterprise Platform, Kubernetes e Microservices;
- Futuras iniciativas de Cloud Engineering, AI Engineering e consumidores externos.

Composições arquiteturais específicas de cada ambiente permanecem nos respectivos repositórios consumidores.

> **Estado atual:** onze módulos publicados (`6` AWS e `5` Azure) no estado `CONTRACT VALIDATED`, com histórico legítimo de homologação indireta nos consumidores [AWS-001](https://github.com/RnN90/ecel-aws-001-serverless-logistics) e [AZURE-001](https://github.com/RnN90/ecel-azure-001-serverless-logistics). Consulte o inventário completo no [Catálogo Oficial](docs/CATALOG.md).

## Módulos publicados

| Módulo | Provider | Contrato resumido | Maturidade | Consumidores conhecidos |
| --- | --- | --- | --- | --- |
| [`modules/aws/dlq-alarm`](modules/aws/dlq-alarm/README.md) | `hashicorp/aws >= 6.73.0, < 7.0` | Alarme CloudWatch para mensagens visíveis em uma DLQ SQS | `CONTRACT VALIDATED` | AWS-001 |
| [`modules/aws/dynamodb-table`](modules/aws/dynamodb-table/README.md) | `hashicorp/aws >= 6.73.0, < 7.0` | Tabela DynamoDB on-demand com partition key, sort key e GSIs opcionais | `CONTRACT VALIDATED` | AWS-001 |
| [`modules/aws/eventbridge-sqs-route`](modules/aws/eventbridge-sqs-route/README.md) | `hashicorp/aws >= 6.73.0, < 7.0` | Event bus e regra filtrada para fila SQS, com retry limitado, DLQ de entrega e policies restritas | `CONTRACT VALIDATED` | AWS-001 |
| [`modules/aws/http-api-lambda`](modules/aws/http-api-lambda/README.md) | `hashicorp/aws >= 6.73.0, < 7.0` | HTTP API com rota única `AWS_IAM`, integração Lambda, throttling, access logs e CORS opcional | `CONTRACT VALIDATED` | AWS-001 |
| [`modules/aws/lambda-function`](modules/aws/lambda-function/README.md) | `hashicorp/aws >= 6.73.0, < 7.0` | Função Lambda com role própria, permissions boundary obrigatória, política inline mínima, X-Ray e log group | `CONTRACT VALIDATED` | AWS-001 |
| [`modules/aws/work-queue`](modules/aws/work-queue/README.md) | `hashicorp/aws >= 6.73.0, < 7.0` | Fila SQS standard com DLQ dedicada, SSE, redrive de 5 tentativas e `redrive_allow` restrito | `CONTRACT VALIDATED` | AWS-001 |
| [`modules/azure/apim-consumption-api`](modules/azure/apim-consumption-api/README.md) | `hashicorp/azurerm >= 5.14.0, < 6.0` | APIM Consumption com identidade gerenciada, API HTTPS de operação única, policy e serialização policy → operação | `CONTRACT VALIDATED` | AZURE-001 |
| [`modules/azure/cosmos-sql-serverless`](modules/azure/cosmos-sql-serverless/README.md) | `hashicorp/azurerm >= 5.14.0, < 6.0` | Cosmos DB for NoSQL serverless restrito a subnet, sem local auth, com roles de escrita e metadata | `CONTRACT VALIDATED` | AZURE-001 |
| [`modules/azure/event-grid-servicebus`](modules/azure/event-grid-servicebus/README.md) | `hashicorp/azurerm >= 5.14.0, < 6.0` | Event Grid topic → fila Service Bus por identidade gerenciada, com dead-letter em Storage Account dedicada | `CONTRACT VALIDATED` | AZURE-001 |
| [`modules/azure/function-app-flex`](modules/azure/function-app-flex/README.md) | `hashicorp/azurerm >= 5.14.0, < 6.0` e `Azure/azapi >= 2.14.0, < 3.0` | Function App Flex Consumption com host storage por identidade, VNet integration e Easy Auth opcional | `CONTRACT VALIDATED` | AZURE-001 (3×) |
| [`modules/azure/log-analytics-app-insights`](modules/azure/log-analytics-app-insights/README.md) | `hashicorp/azurerm >= 5.14.0, < 6.0` | Log Analytics e Application Insights com `local_authentication_disabled = true` e limites de custo | `CONTRACT VALIDATED` | AZURE-001 |

## Documentação estrutural do catálogo

- [Catálogo Oficial de Módulos](docs/CATALOG.md) — inventário completo, contratos, dependências, evidências e releases aplicáveis.
- [Module Golden Path](docs/MODULE_GOLDEN_PATH.md) — estrutura obrigatória/condicional, *Module Design Specification*, contratos e onboarding de novos módulos.
- [Padrões de Módulos Terraform](docs/TERRAFORM_MODULE_STANDARDS.md) — estratégia Module-First, princípios arquiteturais, interfaces, versionamento (`ADR-015`) e lifecycle.
- [Roadmap de Módulos](docs/ROADMAP.md) — domínios tecnológicos e capacidades candidatas às próximas ondas.
- [Modelo de Maturidade](docs/MATURITY_MODEL.md) — estados auditáveis (`PLANNED` a `ENTERPRISE READY` / `DEPRECATED`), regras de promoção/regressão e gestão de versões.
- [Estratégia de Testes e Quality Gates](docs/TESTING_STRATEGY.md) — auditoria do Quality Framework e estratégia de validação em 5 níveis.

## Ecossistema ECEL

| Repositório | Responsabilidade |
| --- | --- |
| [ecel](https://github.com/RnN90/ecel) | Governança central, padrões de engenharia e programa ECEL |
| [ecel-template](https://github.com/RnN90/ecel-template) | Golden Path para criação de repositórios e Quality Framework |
| **ecel-modules** (este repositório) | Catálogo independente de módulos Terraform de padrão enterprise |
| [ecel-aws-001-serverless-logistics](https://github.com/RnN90/ecel-aws-001-serverless-logistics) | Consumidor: AWS-001 (Enterprise Serverless Logistics Platform) |
| [ecel-azure-001-serverless-logistics](https://github.com/RnN90/ecel-azure-001-serverless-logistics) | Consumidor: AZURE-001 (Enterprise Serverless Logistics Platform) |

## Como um módulo nasce

1. Uma capacidade tecnológica ou necessidade arquitetural é identificada e avaliada quanto a reúso, segurança, governança e manutenção (evitando abstrações sem benefício técnico).
2. O contrato é especificado via *Module Design Specification* (`DESIGNED`) e implementado conforme o [Module Golden Path](docs/MODULE_GOLDEN_PATH.md) em `modules/<aws|azure>/<nome-em-kebab-case>/` com defaults seguros, exemplo reproduzível, `.terraform.lock.hcl`, testes `terraform test` e documentação padronizada.
3. Após revisão técnica e aprovação nos Quality Gates fail-closed, um release SemVer (`ADR-015`) é publicado na `main`.
4. Os consumidores referenciam o módulo pelo commit SHA completo de 40 caracteres associado ao release aprovado.

## Validar localmente

Pré-requisitos: Linux AMD64 com glibc, `make`, Python 3.11.8 ou superior e acesso HTTPS às fontes oficiais das ferramentas.

```sh
make repository-check     # arquivos obrigatórios, caminhos privados e referências imutáveis de módulos
make bootstrap-quality    # baixa, verifica e instala a toolchain em local/quality
make quality              # gates Terraform, policy e secrets + terraform test da fixture e módulos
```

`make quality` executa os gates Terraform (`fmt`, `validate`, TFLint, Trivy, terraform-docs) e de policy sobre `tests/fixtures/contract`, o gate `secrets` sobre todo o conteúdo versionável do repositório (`DEFERRED` até 19/03/2027 UTC pela RS-003, ECEL-FND-013: o Gitleaks não é executado; controles compensatórios são o GitHub Secret Scanning, o Push Protection e a revisão humana do diff) e os testes plan-only da fixture e de cada módulo em `modules/<cloud>/<nome>/`. `DEFERRED` nunca conta como `PASS`: `conformance.json` registra a conformidade parcial. O funcionamento da toolchain está descrito no [Quality Framework](https://github.com/RnN90/ecel-template/blob/main/docs/FRAMEWORK.md) e detalhado em [TESTING_STRATEGY.md](docs/TESTING_STRATEGY.md).

## Estrutura

```text
docs/                               catálogo, padrões, roadmap, maturidade e estratégia de testes
modules/<cloud>/<nome>/             módulos publicados, com exemplos, testes e lockfile de teste
tests/fixtures/contract/            fixture sem provider externo, com testes plan-only
governance/, scripts/, Makefile     cópia do Quality Framework do Golden Path
template-inventory.json             hashes do snapshot distribuído
.planning/                          artefatos de planejamento e estado GSD
```

## Consumo

O consumidor referencia o módulo pelo commit SHA completo do release aprovado, nunca por `main`, branch ou tag móvel:

```hcl
source = "git::https://github.com/RnN90/ecel-modules.git//modules/<aws|azure>/<modulo>?ref=<commit-sha-de-40-caracteres>"
```

Cada módulo traz um exemplo de uso no próprio `README.md`.

## Contribuição, segurança e licença

Veja [CONTRIBUTING.md](CONTRIBUTING.md) e [SECURITY.md](SECURITY.md). Licenciado sob [Apache License 2.0](LICENSE); consulte também [NOTICE](NOTICE).
