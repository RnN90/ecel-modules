# Module Golden Path (`ecel-modules`)

Este documento define o **Module Golden Path** oficial para criação, especificação, padronização, teste e onboarding de novos módulos Terraform no catálogo `ecel-modules`, sob a estratégia **Module-First Engineering**.

> **Reúso do Quality Framework:** este guia **não** cria um segundo Quality Framework. Todas as validações automatizadas, políticas OPA, toolchain fixada por SHA-256 e regras de conformidade reutilizam integralmente o Quality Framework oficial distribuído pelo [`RnN90/ecel-template`](https://github.com/RnN90/ecel-template) e detalhado em [TESTING_STRATEGY.md](TESTING_STRATEGY.md).

---

## 1. Estrutura de um Módulo e Elementos Condicionais

Cada módulo reside em `modules/<aws|azure>/<nome-em-kebab-case>/`.

### 1.1. Arquivos obrigatórios

| Arquivo / Diretório | Responsabilidade |
| --- | --- |
| `main.tf` | Recursos principais da capacidade tecnológica, `locals` essenciais e `data` sources estritamente necessários |
| `variables.tf` | Inputs tipados, descrições em PT-BR (com termos técnicos em inglês), `default` seguro (quando opcional), `validation` e `nullable` explícito |
| `outputs.tf` | Outputs tipados e documentados (IDs, ARNs/resource IDs, endpoints, identidades), com `sensitive = true` quando aplicável |
| `versions.tf` | Bloco `terraform { required_version ... required_providers { ... } }` com faixas compatíveis testadas |
| `.terraform.lock.hcl` | Lockfile de providers para reprodutibilidade dos testes do catálogo (sem restringir o consumidor) |
| `README.md` | Documentação autossuficiente no padrão ECEL + bloco `<!-- BEGIN_TF_DOCS -->` ... `<!-- END_TF_DOCS -->` |
| `examples/basic/` | Exemplo mínimo funcional e reproduzível com `main.tf` (ou `versions.tf` / `variables.tf` se aplicável), inicializável com `-backend=false` |
| `tests/` | Suíte `*.tftest.hcl` com `command = plan`, `mock_provider`, asserções positivas, `expect_failures` e plano de `examples/` |

### 1.2. Elementos condicionais à complexidade

Crie apenas quando houver benefício claro de legibilidade ou cobertura — **nunca** crie arquivos vazios por convenção:

- `iam.tf`, `network.tf`, `observability.tf`, `locals.tf` ou `data.tf`: permitidos quando `main.tf` ultrapassar ~200 linhas ou agrupar subdomínios coesos dentro da mesma capacidade.
- `examples/complete/`: recomendado para módulos com múltiplos recursos opcionais (ex.: Private Endpoint, integrações condicionais, políticas avançadas).
- `tests/fixtures/<cenario>/`: recomendado para testes de composição entre módulos (Nível 3 em [TESTING_STRATEGY.md](TESTING_STRATEGY.md)).

---

## 2. Module Design Specification (MDS)

Antes de escrever código HCL para uma nova capacidade (transição `PLANNED` → `DESIGNED` no [Modelo de Maturidade](MATURITY_MODEL.md)), o autor deve registrar uma **Module Design Specification (MDS)** proporcional à complexidade do módulo (em PR de design ou documento vinculado à issue/roadmap).

### 2.1. Critério de proporcionalidade

- **Capacidades simples** (ex.: alarme, fila, repositório de container): MDS enxuta cobrindo objetivo, limites, inputs/outputs, segurança, FinOps e estratégia de testes.
- **Capacidades complexas** (ex.: cluster Kubernetes, API Gateway, Key Vault com RBAC/Private Endpoint): MDS completa cobrindo todas as seções aplicáveis do checklist abaixo.

### 2.2. Checklist da Module Design Specification

Incluir somente as seções aplicáveis à capacidade:

1. **Objetivo e escopo:** problema arquitetural resolvido e consumidores-alvo (LABs, plataformas enterprise, IDPs, AI Gateway).
2. **Responsabilidade arquitetural e limites do módulo:** fronteira exata do que é gerenciado pelo módulo vs. o que permanece no root module consumidor.
3. **Recursos gerenciados e dependências externas:** lista de recursos Terraform e pré-requisitos fornecidos pelo consumidor (VPC/VNet, subnets, KMS/Key Vault, Log Analytics, etc.).
4. **Contratos de inputs e outputs:** tabela com tipo, obrigatoriedade, `default`, validações e garantia de estabilidade.
5. **Defaults seguros e segurança (*Secure by Design* / *Least Privilege*):** criptografia, bloqueio de acesso público, identidade gerenciada, ausência de credenciais estáticas e permissões mínimas.
6. **Identidade e acesso:** IAM Roles/Policies, Permissions Boundaries, Managed Identities, Workload Identity / IRSA, OIDC federation.
7. **Networking:** isolamento de rede, subnets privadas, Security Groups/NSGs, Private Endpoints / VPC Endpoints, DNS privado.
8. **Observabilidade:** logs de auditoria, diagnóstico, métricas e tracing integráveis sem acoplar a backends proprietários.
9. **FinOps:** SKUs padrão econômicos, retenção de logs parametrizável, autoscaling com limites e ausência de custos fixos ocultos.
10. **Resiliência:** multi-AZ opcional/padrão conforme criticidade, DLQs, retries limitados e políticas de disponibilidade.
11. **Compatibilidade de providers e versões:** versões mínimas/máximas de Terraform e providers suportadas.
12. **Upgrade, state e rollback:** impacto em state existente, necessidade de blocos `moved`, estratégia de migração e rollback.
13. **Estratégia de testes e critérios de aceite:** casos positivos, negativos (`expect_failures`), composição e critérios de promoção.
14. **Limitações conhecidas:** restrições de API do provedor, dependências regionais ou eventuais findings conhecidos.

### 2.3. Capacidade Tecnológica vs. Composição Arquitetural

| Aspecto | Módulo de Capacidade Tecnológica (`ecel-modules`) | Composição Arquitetural (Consumidor / Root Module) |
| --- | --- | --- |
| **Escopo** | Uma capacidade coesa (ex.: `azure/aks-cluster`, `aws/eks-cluster`, `azure/acr-registry`) | Arquitetura completa de um produto ou LAB (ex.: `AZURE-001`, AI Gateway Platform) |
| **Fronteira** | Não provisiona VPC/VNet global, Remote Backend ou múltiplos domínios desconexos | Conecta rede, identidade, storage, compute, observability e define `provider` / backend |
| **Acoplamento** | Recebe IDs/ARNs de dependências via inputs tipados | Passa outputs de um módulo como inputs de outro |
| **Regra anti-monolito** | Se dois recursos têm lifecycles independentes e múltiplos padrões de reúso (ex.: rede corporativa vs. cluster Kubernetes), devem ser módulos distintos | Compõe os módulos independentes via referências imutáveis por SHA |

---

## 3. Padrões Obrigatórios de Contratos Terraform

1. **Tipagem explícita:** use tipos concretos (`string`, `number`, `bool`, `list(...)`, `map(...)`, `object({...})`, `optional(...)`). Proibido `any`.
2. **Validação fail-closed:** use `validation` em `variables.tf` e `precondition` / `postcondition` em `lifecycle` com mensagens acionáveis em PT-BR (preservando termos técnicos em inglês).
3. **Configurações opcionais:** modele extensões opcionais com objetos `nullable` ou `optional(...)` com defaults seguros explícitos, evitando listas de flags booleanas desconexas.
4. **Dependências injetadas:** recursos externos (subnet IDs, KMS key ARN, Log Analytics Workspace ID) são recebidos como inputs tipados; o módulo não usa `data` sources implícitos por nome mágico.
5. **Tags:** todo módulo que cria recursos taggeáveis expõe `variable "tags" { type = map(string) default = {} }` e aplica `merge(var.tags, ...)` sem embutir nomes de LAB, contas ou identidades pessoais.
6. **Zero configuração de provider/backend:** módulos nunca declaram blocos `provider` ou `backend`.
7. **Estabilidade de endereços:** evite renomear recursos sem `moved` blocks e preserve a compatibilidade retroativa descrita em [MATURITY_MODEL.md](MATURITY_MODEL.md).

---

## 4. Procedimento Operacional de Onboarding de Novo Módulo

1. **Priorização (`PLANNED`):** validar a demanda contra os critérios do [ROADMAP.md](ROADMAP.md) (reúso, segurança, governança ou redução de duplicação) e confirmar que não duplica capacidade existente.
2. **Especificação (`DESIGNED`):** elaborar e revisar a *Module Design Specification* (Seção 2), definindo fronteiras, contrato de inputs/outputs, defaults seguros e estratégia de testes.
3. **Implementação (`IMPLEMENTED`):** criar `modules/<aws|azure>/<nome>/` em branch dedicada, escrever `versions.tf`, `main.tf`, `variables.tf`, `outputs.tf`, gerar `.terraform.lock.hcl` (`terraform init -backend=false`), escrever `examples/basic/` e `tests/*.tftest.hcl`.
4. **Documentação:** redigir `README.md` no padrão ECEL e injetar a tabela do `terraform-docs` (`<!-- BEGIN_TF_DOCS -->` ... `<!-- END_TF_DOCS -->`).
5. **Validação Local (`make repository-check` e `make quality`):** executar todos os Quality Gates aplicáveis (Níveis 1 e 2 em [TESTING_STRATEGY.md](TESTING_STRATEGY.md)).
6. **Revisão e CI (`CONTRACT VALIDATED`):** abrir Pull Request para `main`, validar aprovação integral dos jobs `repository-check` e `quality` no GitHub Actions e realizar merge após revisão técnica.
7. **Catalogação e Release:** atualizar [CATALOG.md](CATALOG.md), [README.md](../README.md) e `CHANGELOG.md`, e publicar release SemVer conforme a `ADR-015`.

---

## 5. Validação Conceitual do Golden Path — Referência `azure/aks`

Para validar que o **Module Golden Path** e o **MDS** comportam capacidades complexas sem gerar módulos monolíticos nem depender de LABs consumidores, aplica-se o modelo conceitualmente ao futuro módulo `modules/azure/aks-cluster` *(apenas referência de design; **não** implementado nesta fase)*:

- **Fronteira de responsabilidade (Anti-Monolito):**
  - **Dentro de `azure/aks-cluster`:** `azurerm_kubernetes_cluster`, default system node pool endurecido, associação de user node pools parametrizados (ou submódulo/módulo dedicado se o lifecycle divergir), OIDC Issuer + Workload Identity habilitados por padrão, Azure RBAC + Entra ID integration, Azure CNI (Overlay/Cilium) configurável, `local_account_disabled = true`, Network Policy habilitada e integração opcional de diagnostic settings.
  - **Fora de `azure/aks-cluster` (responsabilidade do consumidor / outros módulos):** VNet e Subnets (`azure/vnet`), Azure Container Registry (`azure/acr-registry`), Log Analytics Workspace (`azure/log-analytics-app-insights`), Key Vault (`azure/key-vault`), Private DNS Zones e role assignments entre serviços distintos (ex.: `AcrPull` concedido na composição consumidora).
- **Inputs esperados (tipados):** `name`, `resource_group_name`, `location`, `subnet_id` (obrigatório — nunca cria VNet implícita), `kubernetes_version` (validado), `system_node_pool = object({...})`, `user_node_pools = map(object({...}))` opcional, `authorized_ip_ranges` opcional, `log_analytics_workspace_id` opcional, `tags = map(string)`.
- **Segurança & FinOps by default:** `private_cluster_enabled = true` como default seguro (ou explicitamente parametrizável com `validation` e documentação de risco), `sku_tier` explícito (`Free` vs `Standard` documentado em FinOps), autoscaling com `min_count`/`max_count` validados (`min_count <= max_count`).
- **Testes planejados:**
  - *Nível 1:* `fmt`, `validate`, TFLint, Trivy, `terraform-docs`.
  - *Nível 2 (`mock_provider`):* validação de `local_account_disabled = true`, `oidc_issuer_enabled = true`, `workload_identity_enabled = true`, `expect_failures` para CIDR inválido ou `min_count > max_count`, e plano de `examples/basic`.
  - *Nível 3 (Composição):* fixture combinando `azure/vnet` + `azure/log-analytics-app-insights` + `azure/aks-cluster` sem credenciais cloud.
  - *Nível 4 (Futuro Cloud Integration):* root module isolado com OIDC mínimo, orçamento FinOps limitado e cleanup garantido.
