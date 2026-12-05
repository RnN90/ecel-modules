# ECEL Terraform Modules

Catálogo de módulos Terraform reutilizáveis para os LABs ECEL em AWS e Azure, desenvolvido de forma incremental a partir das necessidades reais dos LABs.

![Licença: Apache 2.0](https://img.shields.io/badge/licen%C3%A7a-Apache%202.0-blue) ![Módulos publicados: 1](https://img.shields.io/badge/m%C3%B3dulos%20publicados-11-blue)


O workflow `ci.yml` roda em Pull Requests, pushes na `main` e dispatch manual. O job `repository-check` verifica os padrões do repositório. O job `quality` executa os Quality Gates da fixture e de todos os módulos com a toolchain fixada, sem credenciais cloud. TFLint e Trivy rodam no runner somente sob o aceite DECISION-06 vinculado a este repositório (`governance/remote-scanner-acceptance.json`); fora dele, ficam BLOCKED.

## Visão geral

O catálogo segue a estratégia **Incremental Shared Modules**: ele existe desde o início do programa, mas um módulo só é criado quando um LAB precisa dele e o encapsulamento traz benefício real de reúso, segurança ou manutenção. Composições específicas de um LAB permanecem no próprio LAB.

> **Estado atual:** onze módulos cloud extraídos das implementações homologadas do [AWS-001](https://github.com/RnN90/ecel-aws-001-serverless-logistics) e do [AZURE-001](https://github.com/RnN90/ecel-azure-001-serverless-logistics). Os LABs mantêm a composição arquitetural, as configurações específicas, a aplicação, os exercícios e o Assessment. O repositório contém também os padrões de módulos e uma fixture de contrato que valida o fluxo de testes.

## Módulos

| Módulo | Provider | Contrato | Consumidores |
| --- | --- | --- | --- |
| [`modules/aws/dlq-alarm`](modules/aws/dlq-alarm/README.md) | `hashicorp/aws >= 6.73.0, < 7.0` | Alarme CloudWatch para qualquer mensagem visível em uma DLQ SQS | AWS-001 |
| [`modules/aws/dynamodb-table`](modules/aws/dynamodb-table/README.md) | `hashicorp/aws >= 6.73.0, < 7.0` | Tabela DynamoDB on-demand com partition key e sort key opcional | AWS-001 |
| [`modules/aws/eventbridge-sqs-route`](modules/aws/eventbridge-sqs-route/README.md) | `hashicorp/aws >= 6.73.0, < 7.0` | Event bus e regra filtrada para uma fila SQS, com retry limitado, DLQ de entrega e policies restritas à regra | AWS-001 |
| [`modules/aws/http-api-lambda`](modules/aws/http-api-lambda/README.md) | `hashicorp/aws >= 6.73.0, < 7.0` | HTTP API com rota única autenticada por IAM, integração Lambda, throttling e access logs | AWS-001 |
| [`modules/aws/lambda-function`](modules/aws/lambda-function/README.md) | `hashicorp/aws >= 6.73.0, < 7.0` | Função Lambda com role própria, permissions boundary obrigatória, política inline mínima, X-Ray e log group | AWS-001 |
| [`modules/aws/work-queue`](modules/aws/work-queue/README.md) | `hashicorp/aws >= 6.73.0, < 7.0` | Fila SQS standard com DLQ dedicada, SSE, redrive de 5 tentativas e redrive allow restrito à origem | AWS-001 |
| [`modules/azure/apim-consumption-api`](modules/azure/apim-consumption-api/README.md) | `hashicorp/azurerm >= 5.14.0, < 6.0` | APIM Consumption com identidade gerenciada, API HTTPS de operação única, policy do consumidor e serialização policy → operação | AZURE-001 |
| [`modules/azure/cosmos-sql-serverless`](modules/azure/cosmos-sql-serverless/README.md) | `hashicorp/azurerm >= 5.14.0, < 6.0` | Cosmos DB for NoSQL serverless restrito a uma subnet, sem local auth, com roles de dados de escrita e de metadata | AZURE-001 |
| [`modules/azure/event-grid-servicebus`](modules/azure/event-grid-servicebus/README.md) | `hashicorp/azurerm >= 5.14.0, < 6.0` | Event Grid topic → fila Service Bus por identidade gerenciada, com dead-letter em Storage Account dedicada | AZURE-001 |
| [`modules/azure/function-app-flex`](modules/azure/function-app-flex/README.md) | `hashicorp/azurerm >= 5.14.0, < 6.0` e `Azure/azapi >= 2.14.0, < 3.0` | Function App Flex Consumption com host storage e publicação somente por identidade, VNet integration e Easy Auth opcional | AZURE-001 (2×) |
| [`modules/azure/log-analytics-app-insights`](modules/azure/log-analytics-app-insights/README.md) | `hashicorp/azurerm >= 5.14.0, < 6.0` | Log Analytics e Application Insights somente com autenticação Entra e limites de custo | AZURE-001 |

## Ecossistema ECEL

| Repositório | Responsabilidade |
| --- | --- |
| [ecel](https://github.com/RnN90/ecel) | Governança, padrões de engenharia, roadmap e catálogo |
| [ecel-template](https://github.com/RnN90/ecel-template) | Golden Path para criar LABs e Quality Framework |
| **ecel-modules** (este repositório) | Catálogo incremental de módulos Terraform |
| [ecel-aws-001-serverless-logistics](https://github.com/RnN90/ecel-aws-001-serverless-logistics) | AWS-001: Enterprise Serverless Logistics Platform |

## Como um módulo nasce

1. Um LAB identifica um requisito de infraestrutura e consulta o catálogo.
2. Se nenhum contrato existente atende, avalia-se se o encapsulamento compensa; se não compensar, o recurso fica no LAB.
3. O módulo é criado em `modules/<aws|azure>/<nome-do-modulo>/` com o menor contrato útil, testes, exemplo e README.
4. Após revisão e Quality Gates, um release é publicado e o LAB consome o módulo pelo commit SHA do release.

Interfaces, compatibilidade, versionamento e consumo estão detalhados nos [padrões de módulos](docs/TERRAFORM_MODULE_STANDARDS.md).

## Validar localmente

Pré-requisitos: Linux AMD64 com glibc, `make`, Python 3.11.8 ou superior e acesso HTTPS às fontes oficiais das ferramentas.

```sh
make repository-check     # arquivos obrigatórios, caminhos privados e referências imutáveis de módulos
make bootstrap-quality    # baixa, verifica e instala a toolchain em local/quality
make quality              # gates Terraform, policy e secrets + terraform test da fixture
```

`make quality` executa os gates Terraform (`fmt`, `validate`, TFLint, Trivy, terraform-docs) e de policy sobre `tests/fixtures/contract`, o gate `secrets` sobre todo o conteúdo versionável do repositório (DEFERRED até 28/12/2026 pela RS-003, ECEL-FND-013: o Gitleaks não é executado; controles compensatórios são o GitHub Secret Scanning, o Push Protection e a revisão humana do diff) e os dois testes plan-only da fixture. DEFERRED nunca conta como PASS: `conformance.json` registra a conformidade parcial. Cada diretório `modules/<cloud>/<nome>/` é descoberto automaticamente: `terraform init -backend=false -lockfile=readonly` pelo `.terraform.lock.hcl` do módulo (com `PROVIDER_MIRROR`, somente pelo filesystem mirror), os mesmos gates Terraform e terraform-docs e o `terraform test` do módulo com provider mock. Lockfile ausente ou init com falha bloqueiam; a policy de metadata de LAB fica na fixture. Os gates Python são registrados como N/A porque o catálogo não contém código Python. O funcionamento da toolchain está descrito no [Quality Framework](https://github.com/RnN90/ecel-template/blob/main/docs/FRAMEWORK.md).

## Estrutura

```text
docs/TERRAFORM_MODULE_STANDARDS.md  padrões de interface, testes, versionamento e consumo
modules/<cloud>/<nome>/             módulos publicados, com exemplos, testes e lockfile de teste
tests/fixtures/contract/            fixture sem provider externo, com testes plan-only
governance/, scripts/, Makefile     cópia do Quality Framework do Golden Path
template-inventory.json             hashes do snapshot distribuído
```

## Consumo

O LAB referencia o módulo pelo commit SHA completo do release aprovado, nunca por `main`, branch ou tag móvel. Cada módulo traz o exemplo de uso no próprio README.

## Contribuição, segurança e licença

Veja [CONTRIBUTING.md](CONTRIBUTING.md) e [SECURITY.md](SECURITY.md). Licenciado sob [Apache License 2.0](LICENSE); consulte também [NOTICE](NOTICE).
