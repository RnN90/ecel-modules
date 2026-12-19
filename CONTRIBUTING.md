# Contribuir com o catálogo de módulos Terraform

Este repositório mantém o catálogo independente de módulos Terraform de padrão enterprise do ECEL. Novos módulos são orientados por capacidades tecnológicas, necessidades arquiteturais e benefícios concretos de reúso, segurança, governança e manutenção — sem exigir a implementação prévia de um LAB consumidor. Composições específicas de ambientes permanecem nos repositórios consumidores.

## Fluxo

1. Abra uma Issue descrevendo a capacidade tecnológica, o problema arquitetural ou defeito, os consumidores potenciais e o critério de aceite.
2. Trabalhe em uma branch curta (`feat/`, `fix/`, `docs/` ou `refactor/`).
3. Abra um Pull Request preenchendo o template: motivação, validação, segurança, custos e Rollback.
4. A integração em `main` é feita por squash merge, com mensagem no padrão Conventional Commits.

## Validação

Execute `make repository-check` e `make quality` com uma toolchain verificada (veja [Validar localmente](README.md#validar-localmente) e [Estratégia de Testes](docs/TESTING_STRATEGY.md)). Todo módulo inclui testes `terraform test` do seu contrato, exemplos reais e `README.md` com bloco gerado pelo `terraform-docs`. Exit codes e findings nunca são alterados ou suprimidos.

## Padrões

Siga os [Padrões de Módulos Terraform](docs/TERRAFORM_MODULE_STANDARDS.md), os [Engineering Standards](https://github.com/RnN90/ecel/blob/main/docs/ENGINEERING_STANDARDS.md) e a [política de documentação](https://github.com/RnN90/ecel/blob/main/docs/LANGUAGE_POLICY.md): prosa em PT-BR com terminologia técnica em inglês. Nunca versione credenciais, Terraform state, dados reais ou evidências privadas.
