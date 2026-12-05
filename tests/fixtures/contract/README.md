# Fixture de contrato

Fixture sem provider externo que valida o fluxo de testes do catálogo de módulos. Ela usa somente o recurso `terraform_data` do provider embutido `terraform`, sem backend, recursos cloud ou Deployment, e não é um módulo publicável.

- `contract.tftest.hcl`: dois testes plan-only, um com entrada válida e outro que espera a rejeição de uma entrada inválida.
- `metadata.json` e `policy/`: entrada sintética e regras Rego avaliadas pelo gate de policy.

O bloco abaixo é gerado pelo terraform-docs e verificado pelo gate `documentation`. Ele permanece no idioma emitido pela ferramenta e não deve ser editado manualmente.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | = 1.15.8 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_terraform"></a> [terraform](#provider\_terraform) | n/a |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [terraform_data.baseline](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/resources/data) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_label"></a> [label](#input\_label) | Synthetic provider-free contract label. | `string` | `"synthetic"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_baseline"></a> [baseline](#output\_baseline) | n/a |
<!-- END_TF_DOCS -->
