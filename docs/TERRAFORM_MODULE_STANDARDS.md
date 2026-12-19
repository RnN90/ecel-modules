# Padrões de módulos Terraform

Fonte oficial dos padrões de desenvolvimento, teste, versionamento, documentação e consumo do catálogo `ecel-modules`.

> **Nota de governança:** este documento formaliza a evolução estratégica do catálogo para **Module-First Engineering**, já sincronizada com os repositórios normativos [`RnN90/ecel`](https://github.com/RnN90/ecel) (`README.md`, `docs/PROGRAM.md`, `docs/ARCHITECTURE.md` — `ARCH-REPO`, e padrões de metadata genérico) e [`RnN90/ecel-template`](https://github.com/RnN90/ecel-template) (Golden Path e Quality Framework). Para o passo a passo operacional de criação de módulos, consulte o [Module Golden Path](MODULE_GOLDEN_PATH.md).

## Estratégia: Module-First Engineering

O `ecel-modules` opera como um catálogo independente de módulos Terraform de padrão enterprise, com roadmap, governança, contratos, testes, documentação, versionamento e lifecycle próprios.

Os módulos nascem preferencialmente no `ecel-modules`, podendo posteriormente ser reutilizados por LABs educacionais (AWS, Azure e multicloud), projetos enterprise do ECEL, AI Gateway Enterprise Platform, Internal Developer Platforms (IDPs), projetos de Kubernetes e Microservices, futuras iniciativas de Cloud/AI Engineering e consumidores externos. A existência ou implementação prévia de um consumidor não é condição obrigatória para o desenvolvimento de um módulo.

A criação de novos módulos deve ser orientada por capacidades tecnológicas, necessidades arquiteturais e benefícios concretos de reúso, segurança, governança e manutenção, evitando abstrações especulativas ou sem benefício técnico.

### Princípios arquiteturais

- **Module-First Development:** capacidades reutilizáveis nascem preferencialmente no catálogo com contrato e testes próprios.
- **Infrastructure as Code Reusability:** contratos genéricos, tipados e desacoplados de consumidores específicos.
- **Infrastructure as a Platform Product:** cada módulo é tratado como produto versionado, documentado e com lifecycle definido.
- **Single Source of Truth:** o `ecel-modules` é a fonte oficial da implementação e dos padrões de módulos Terraform no ecossistema ECEL.
- **Secure by Design:** defaults seguros por padrão (criptografia, ausência de exposição pública indevida, logging e auditoria).
- **Least Privilege:** permissões mínimas explícitas; políticas e role assignments restritos ao escopo estritamente necessário.
- **Backward Compatibility:** evolução de contratos preservando compatibilidade sempre que possível; breaking changes restritas a major versions.
- **Consumer Independence:** módulos não embutem nomes, contas, regiões, backends ou regras de negócio de um consumidor específico.
- **Immutable Consumption:** consumo obrigatório via commit SHA completo de 40 caracteres associado a release aprovado.
- **Reproducibility:** versões de Terraform e providers declaradas com faixas compatíveis e verificadas por lockfiles nos testes do catálogo.
- **Composable Architecture:** módulos representam capacidades tecnológicas coesas, componíveis entre si no root module consumidor.
- **Independent Module Lifecycle:** maturidade, validação e evolução rastreadas independentemente do ciclo de vida de qualquer consumidor.
- **Quality Gates fail-closed:** ferramentas ausentes, falhas de integridade ou violações de política bloqueiam a aprovação; exceções são explícitas e com prazo definido.

### Granularidade e separação de responsabilidades

A granularidade adequada é a de uma capacidade tecnológica com contrato de segurança próprio (por exemplo, função com role e boundary, ou rota HTTP autenticada com permissão de invocação), não a de um recurso isolado sem valor de encapsulamento nem a de arquiteturas monolíticas completas.

- **No módulo:** recursos da capacidade e recursos auxiliares que só existem para ela (log groups, DLQs dedicadas, identidades gerenciadas da capacidade, Storage Accounts dedicadas).
- **No consumidor (root module):** composição arquitetural, configuração de `provider`, aliases, região, conta/subscription, Remote Backend, identidade de execução e role assignments/autorizações entre capacidades distintas.
- **Equivalência AWS e Azure:** ambos os provedores seguem padrões equivalentes de engenharia, segurança e qualidade, respeitando as particularidades técnicas de cada provedor sem exigir simetria artificial.

## Estrutura de um módulo

```text
modules/<aws|azure>/<nome-em-kebab-case>/
├── main.tf
├── variables.tf
├── outputs.tf
├── versions.tf
├── .terraform.lock.hcl
├── README.md        # documentação padronizada + bloco gerado pelo terraform-docs
├── examples/        # exemplos reais e reproduzíveis do contrato
└── tests/           # testes terraform test (plan-only com mock_provider)
```

Crie somente os arquivos pertinentes; não crie arquivos vazios por convenção.

## Padrão de documentação de módulos (`README.md`)

A documentação individual de cada módulo deve ser autossuficiente para um profissional externo que não conheça o ECEL nem os consumidores históricos, preservando integralmente os marcadores `<!-- BEGIN_TF_DOCS -->` e `<!-- END_TF_DOCS -->` gerados pelo `terraform-docs`.

Seções recomendadas (incluir apenas as aplicáveis ao módulo, sem seções vazias ou conteúdo genérico e sem declarar características inexistentes no código):

1. **Visão geral e responsabilidade:** propósito técnico, recursos principais e fronteira do que permanece na composição consumidora.
2. **Arquitetura e segurança:** fluxo, controles de segurança, Least Privilege, criptografia e logging implementados no HCL.
3. **Considerações de FinOps:** modelo de cobrança, limites de consumo, retenção de logs ou controles de custo implementados.
4. **Contrato e uso:** exemplo funcional com referência imutável por commit SHA e observações sobre inputs obrigatórios/opcionais e `tags`.
5. **Testes e maturidade:** estado no [Modelo de Maturidade](MATURITY_MODEL.md), diferenciando testes estáticos/mockados do catálogo e eventuais evidências indiretas em consumidores.
6. **Fonte, consumidores e histórico:** distinção explícita entre fonte oficial (`ecel-modules`), consumidores conhecidos e histórico legítimo de desenvolvimento e homologação.
7. **Bloco `terraform-docs`:** `Requirements`, `Providers`, `Modules`, `Resources`, `Inputs` e `Outputs` entre `<!-- BEGIN_TF_DOCS -->` e `<!-- END_TF_DOCS -->`.

## Interfaces

- Recursos, variáveis e outputs usam `snake_case`, sem conta, região ou identificador de consumidor embutidos nos nomes.
- Inputs são tipados e descritos em PT-BR (com terminologia técnica em inglês), com `validation` de limites/combinações e nullability explícita. Evite `any`.
- Outputs documentam tipo, significado e estabilidade. Dados sensíveis são marcados como `sensitive`, o que não substitui criptografia.
- Defaults são seguros: Least Privilege, nenhuma exposição pública, criptografia e logging adequados ao contrato.
- Tags são recebidas por input tipado (`tags`), sem identidade pessoal embutida; o consumidor compõe as tags padrão no root module.
- Mudanças de comportamento e de defaults fazem parte do contrato e são tratadas como mudanças de versão.

## Providers e responsabilidades

O módulo declara `required_providers` com `source` e faixas de compatibilidade testadas. Ele nunca configura `provider`, backends ou credenciais. O root module consumidor define providers, aliases, região, conta/subscription, Remote Backend e seu próprio `.terraform.lock.hcl`. Exceções exigem justificativa explícita no contrato.

Evite caminhos absolutos, dados específicos de um consumidor, permissões excessivas, recursos auxiliares implícitos e fallbacks permissivos que ocultem falhas. Use `validation` e `precondition` para mensagens úteis. `prevent_destroy` e `ignore_changes` são aplicados somente com justificativa técnica documentada.

## Testes

| Nível | Como |
| --- | --- |
| Nível 1 — Estático | `make repository-check`, `terraform fmt`, `terraform validate`, TFLint, Trivy, `terraform-docs` e, na fixture, OPA (`schema_version = 2`) e secrets (`DEFERRED` sob RS-003 até `2027-03-19` UTC) |
| Nível 2 — Contrato | `terraform test` com `command = plan`, `mock_provider`, `assert`, `expect_failures` e planejamento de `examples/` |
| Níveis 3 a 5 — Composição, Cloud e Enterprise | Estratégia em camadas definida em [TESTING_STRATEGY.md](TESTING_STRATEGY.md) |

Mocks de providers testam o contrato, não a nuvem. Exemplos e fixtures inicializam com `terraform init -backend=false -input=false`.

Todo diretório `modules/<cloud>/<nome>/` é validado automaticamente. Para isso, cada módulo traz:

- `.terraform.lock.hcl` com as versões e hashes do provider usados nos testes do catálogo. Sem ele, o módulo fica `BLOCKED`. O lockfile não restringe o consumidor, que usa o próprio.
- `tests/*.tftest.hcl` com `mock_provider`, incluindo um `run` que planeja cada exemplo de `examples/`.
- `README.md` com o bloco do `terraform-docs` atualizado no próprio diretório do módulo.

No CI, os providers são adquiridos uma única vez por `terraform providers mirror`, verificados pelos lockfiles, e os gates usam somente esse mirror. A fixture em `tests/fixtures/contract` usa somente o provider embutido `terraform` e valida o fluxo de testes do catálogo.

## Versionamento (ADR-015)

A ADR-015, aprovada em 05/12/2026, versiona o repositório inteiro com SemVer:

| Mudança | Versão |
| --- | --- |
| Correção ou ajuste documental sem alteração de contrato | `patch` |
| Adição compatível (novo módulo, novo input opcional ou novo output) | `minor` |
| Breaking change ou default incompatível | `major` |

Cada release registrará o commit SHA completo, o changelog, os módulos alterados, a matriz de compatibilidade e testes e as orientações de upgrade. Versionar o repositório inteiro simplifica revisão e release, mas exige coordenar mudanças em módulos não relacionados. Versionamento independente por módulo só será adotado diante de necessidade real e de nova decisão.

Um release só é publicado depois de o commit passar pelos Quality Gates aplicáveis aos módulos alterados.

## Consumo

O consumidor referencia o módulo pelo commit SHA completo (40 caracteres) associado a um release aprovado, porque tags podem ser movidas. Formato da referência:

```hcl
source = "git::https://github.com/RnN90/ecel-modules.git//modules/<aws|azure>/<modulo>?ref=<commit-sha-de-40-caracteres>"
```

O `.terraform.lock.hcl` fixa providers, não módulos Git. O catálogo é público, portanto o consumo não exige credenciais. Ao consumir um módulo, o consumidor deve registrar o caminho, a versão SemVer e o SHA no próprio repositório.

## Ciclo de vida

- **Deprecation:** exige substituto, prazo comunicado, consumidores afetados e orientação de migração. Remoções incompatíveis ocorrem somente em `major`.
- **Rollback:** restaure a referência aprovada anterior e revise state, schema e plan. Não presuma que um downgrade seja seguro.
- **Publicação:** Pull Request revisado, testes, changelog e defaults seguros precedem qualquer release. O release é criado somente sobre um commit da `main` cujo job `quality` do `ci.yml` concluiu com sucesso, sem `FAIL` nem `BLOCKED`; o SHA completo desse commit é o que os consumidores utilizam. Validações de consumidores não substituem nem condicionam o release do catálogo. Deployment e cleanup nunca fazem parte do CI de validação estática do catálogo.

## Referências

- [Catálogo de Módulos](CATALOG.md)
- [Roadmap de Módulos](ROADMAP.md)
- [Modelo de Maturidade](MATURITY_MODEL.md)
- [Estratégia de Testes e Quality Gates](TESTING_STRATEGY.md)
- [Terraform Modules](https://developer.hashicorp.com/terraform/language/modules)
- [Dependency Lock File](https://developer.hashicorp.com/terraform/language/files/dependency-lock)
- [Terraform Tests](https://developer.hashicorp.com/terraform/language/tests)
