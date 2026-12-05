# Padrões de módulos Terraform

Fonte oficial dos padrões de desenvolvimento, teste, versionamento e consumo dos Shared Modules ECEL.

## Estratégia

A decisão ARCH-REPO, aprovada em 28/11/2026, estabelece um repositório compartilhado desde o início e módulos desenvolvidos sob demanda dos consumidores. Nenhum LAB depende de um catálogo completo para começar. Um módulo nasce da extração de uma implementação já homologada em um LAB: preserva o HCL, transforma em inputs apenas os valores específicos do LAB e não cria variantes especulativas. VPC, EC2 e componentes sem consumidor concreto continuam fora do catálogo.

Uma composição permanece no LAB quando o encapsulamento não traz benefício concreto de reúso, governança ou segurança.

A granularidade é a de uma capacidade com contrato de segurança próprio (por exemplo, função com role e boundary, ou rota HTTP autenticada com permissão de invocação), não a de um recurso isolado. Recursos auxiliares que só existem para essa capacidade, como log groups, identidades gerenciadas e Storage Accounts dedicadas, ficam no mesmo módulo. Role assignments e permissões entre capacidades pertencem à composição do LAB, que conhece os principais.

## Estrutura de um módulo

```text
modules/<aws|azure>/<nome-em-kebab-case>/
├── main.tf
├── variables.tf
├── outputs.tf
├── versions.tf
├── README.md        # gerado pelo terraform-docs + decisões, limites e exemplos
├── examples/        # exemplos reais do contrato
└── tests/           # testes terraform test
```

Crie somente os arquivos pertinentes; não crie arquivos vazios por convenção.

## Interfaces

- Recursos, variáveis e outputs usam `snake_case`, sem conta, região ou LAB embutidos nos nomes.
- Inputs são tipados e descritos, com validações de limites e combinações e nullability explícita. Evite `any`.
- Outputs documentam tipo, significado e estabilidade. Dados sensíveis são marcados como `sensitive`, o que não substitui criptografia.
- Defaults são seguros: Least Privilege, nenhuma exposição pública, criptografia e logging adequados ao contrato.
- Tags (`program`, `lab_id`, `owner`, `environment`, `cost_center`) chegam por input tipado e são compostas no root module, sem identidade pessoal embutida.
- Mudanças de comportamento e de defaults fazem parte do contrato e são tratadas como mudanças de versão.

## Providers e responsabilidades

O módulo declara `required_providers` com source e faixas de compatibilidade testadas. Ele nunca configura providers, backends ou credenciais. O root module consumidor define providers, aliases, região, conta, Remote Backend e o provider lockfile. Exceções exigem justificativa no contrato.

Evite caminhos absolutos, dados específicos de um LAB, permissões excessivas, recursos auxiliares implícitos e fallbacks permissivos que ocultem falhas. Use validations e preconditions para mensagens úteis. `prevent_destroy` e `ignore_changes` são aplicados somente com justificativa.

## Testes

| Nível | Como |
| --- | --- |
| Estático | `terraform fmt`, `terraform validate`, TFLint, Trivy, terraform-docs e, na fixture, OPA e secrets, executados por `make quality` e pelo job `quality` do CI |
| Contrato | `terraform test` com `command = plan`, asserts e `expect_failures` |
| Integração cloud | Somente com conta, identidade e autorização específicas; ainda não executada |

Mocks de providers testam o contrato, não a nuvem. Exemplos e fixtures inicializam com `terraform init -backend=false -input=false`.

Todo diretório `modules/<cloud>/<nome>/` é validado automaticamente. Para isso, cada módulo traz:

- `.terraform.lock.hcl` com as versões e hashes do provider usados nos testes do catálogo. Sem ele, o módulo fica BLOCKED. O lockfile não restringe o consumidor, que usa o próprio.
- `tests/*.tftest.hcl` com `mock_provider`, incluindo um `run` que planeja cada exemplo de `examples/`.
- README com o bloco do terraform-docs gerado no próprio diretório do módulo.

No CI, os providers são adquiridos uma única vez por `terraform providers mirror`, verificados pelos lockfiles, e os gates usam somente esse mirror.

A fixture em `tests/fixtures/contract` usa somente o provider embutido `terraform` e valida o fluxo de testes do catálogo. Ela não é um módulo.

## Versionamento (ADR-015)

A ADR-015, aprovada em 05/12/2026, versiona o repositório inteiro com SemVer:

| Mudança | Versão |
| --- | --- |
| Correção sem alteração de contrato | patch |
| Adição compatível | minor |
| Breaking change ou default incompatível | major |

Cada release registrará o commit SHA completo, o changelog, os módulos alterados, a matriz de compatibilidade e testes e as orientações de upgrade. Versionar o repositório inteiro simplifica revisão e release, mas exige coordenar mudanças em módulos não relacionados. Versionamento independente por módulo só será adotado diante de necessidade real e de nova decisão.

Um release só é publicado depois de o commit passar pelos Quality Gates aplicáveis aos módulos alterados.

## Consumo

O consumidor referencia o módulo pelo commit SHA associado a um release aprovado, porque tags podem ser movidas. Formato da referência:

```hcl
source = "git::https://github.com/RnN90/ecel-modules.git//modules/aws/<modulo>?ref=<commit-sha-de-40-caracteres>"
```

O `.terraform.lock.hcl` fixa providers, não módulos Git. O catálogo é público, portanto o consumo não exige credenciais. Ao consumir um módulo, o LAB registra o caminho, a versão SemVer e o SHA no próprio repositório.

## Ciclo de vida

- **Deprecation:** exige substituto, prazo comunicado, consumidores afetados e orientação de migração. Remoções incompatíveis ocorrem somente em major.
- **Rollback:** restaure a referência aprovada anterior e revise state, schema e plan. Não presuma que um downgrade seja seguro.
- **Publicação:** Pull Request revisado, testes, changelog e defaults seguros precedem qualquer release. O release é criado somente sobre um commit da `main` cujo job `quality` do `ci.yml` concluiu com sucesso, sem FAIL nem BLOCKED; o SHA completo desse commit é o que os LABs consomem. Validações de LABs consumidores não substituem nem condicionam o release. Deployment e cleanup nunca fazem parte do CI de validação do catálogo.

## Referências

- [Terraform Modules](https://developer.hashicorp.com/terraform/language/modules)
- [Dependency Lock File](https://developer.hashicorp.com/terraform/language/files/dependency-lock)
- [Terraform Tests](https://developer.hashicorp.com/terraform/language/tests)
