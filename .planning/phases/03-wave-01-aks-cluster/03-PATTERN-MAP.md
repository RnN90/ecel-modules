# Phase 03 — GSD Pattern Map: `modules/azure/aks-cluster`

| Aspecto | Padrão Observado nos Módulos Existentes (`modules/azure/*`) | Aplicação em `modules/azure/aks-cluster` |
| --- | --- | --- |
| Estrutura de arquivos | `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, `.terraform.lock.hcl`, `README.md`, `examples/basic/`, `tests/contract.tftest.hcl` | Mesma estrutura base + `MDS.md`, `examples/enterprise/` e `tests/fixtures/composition/` conforme complexidade prevista no Golden Path |
| `versions.tf` | `required_version = ">= 1.15.8, < 2.0"`, `azurerm = ">= 5.14.0, < 6.0"` | Idêntico (`azurerm 5.14.0` no `.terraform.lock.hcl`), sem providers extras |
| Tipagem e validações | Tipos explícitos (zero `any`), descrições PT-BR com termos técnicos em inglês, `validation` em `variables.tf` | Objetos estruturados com `optional(...)`, `nullable` explícito e `validation` + `lifecycle { precondition }` para regras cruzadas |
| Injeção de dependências | Subnet IDs, LAW IDs, Connection Strings recebidos via variáveis | `system_node_pool.vnet_subnet_id` obrigatório; LAW ID, Private DNS Zone ID e User Assigned Identities recebidos via inputs tipados |
| Tags | `variable "tags" { type = map(string) default = {} }` | Aplicado no cluster e propagado aos node pools com `merge(var.tags, each.value.tags)` |
| Testes de contrato | `tests/contract.tftest.hcl` com `mock_provider "azurerm" { override_during = plan }`, asserts positivos, `expect_failures` e plano de `examples/` | Cobertura completa de defaults seguros, cenários enterprise, múltiplos node pools, incompatibilidades e planejamento de `examples/basic` e `examples/enterprise` |
| Documentação | `README.md` autossuficiente + bloco `<!-- BEGIN_TF_DOCS -->` ... `<!-- END_TF_DOCS -->` | Gerado/verificado via `terraform-docs` do Quality Framework |
