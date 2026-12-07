# AWS http-api-lambda

HTTP API do API Gateway com uma rota autenticada por IAM (SigV4) integrada a uma função Lambda, stage com throttling e access logs.

- **Origem:** AWS-001, `api.tf` do root (API, integração, rota, stage, permissão e log group de acesso), homologado em ciclos reais de Deploy e Cleanup.
- **Contrato:**
  - Rota única `MÉTODO /caminho` com `authorization_type = AWS_IAM`, sem rota anônima, `ANY` ou `$default`.
  - Integração `AWS_PROXY` com payload 2.0.
  - Permissão de invocação restrita ao principal `apigateway.amazonaws.com`, à rota, ao stage e à conta de origem.
  - Stage com auto deploy, throttling obrigatório e access logs JSON em log group com retenção de 7 dias por padrão.
  - CORS opcional (`cors`), com origens HTTPS, métodos e headers exatos, sem credenciais do navegador. Não altera a autorização das rotas.
- **Fora do escopo:** a função Lambda (módulo `lambda-function`), domínios customizados, autorizadores JWT e múltiplas rotas.
- **Providers:** declara `aws >= 6.73.0, < 7.0`; o módulo não configura provider, região nem credenciais. O `.terraform.lock.hcl` deste diretório fixa os providers usados pelos testes do catálogo; o consumidor usa o próprio lockfile.
- **Testes:** `tests/contract.tftest.hcl`, plan-only com provider mock: contrato da rota, permissão, throttling e URL, recusa de `ANY` e de stage sem throttling e o exemplo. Não há teste de integração cloud no catálogo; a integração é comprovada pelo ciclo de Deploy e Cleanup do LAB consumidor.

## Uso

Referencie o módulo pelo SHA completo do commit do release aprovado, nunca por branch ou tag:

```hcl
module "api" {
  source = "git::https://github.com/RnN90/ecel-modules.git//modules/aws/http-api-lambda?ref=<sha-de-40-caracteres>"

  name                    = "${local.prefix}-api"
  access_log_group_name   = "/aws/apigateway/${local.prefix}"
  stage_name              = "lab"
  route_key               = "POST /shipment-events"
  function_name           = module.function["ingest"].function_name
  function_invoke_arn     = module.function["ingest"].invoke_arn
  permission_statement_id = "ApiShipmentPost"
  source_account          = var.account_id
  throttling_rate_limit   = 5
  throttling_burst_limit  = 10
}
```

O exemplo executável está em [`examples/basic`](examples/basic/main.tf) e é planejado pelo `terraform test` do módulo.

O bloco abaixo é gerado pelo terraform-docs e verificado pelo gate `documentation`. Ele permanece no idioma emitido pela ferramenta e não deve ser editado manualmente.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.15.8, < 2.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.73.0, < 7.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.73.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_apigatewayv2_api.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/apigatewayv2_api) | resource |
| [aws_apigatewayv2_integration.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/apigatewayv2_integration) | resource |
| [aws_apigatewayv2_route.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/apigatewayv2_route) | resource |
| [aws_apigatewayv2_stage.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/apigatewayv2_stage) | resource |
| [aws_cloudwatch_log_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_group) | resource |
| [aws_lambda_permission.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lambda_permission) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_access_log_group_name"></a> [access\_log\_group\_name](#input\_access\_log\_group\_name) | Nome do log group dos access logs do stage. | `string` | n/a | yes |
| <a name="input_cors"></a> [cors](#input\_cors) | CORS da API, com origens HTTPS exatas. Nulo não configura CORS. Cookies e credenciais do navegador nunca são aceitos. | <pre>object({<br/>    allow_origins   = set(string)<br/>    allow_methods   = set(string)<br/>    allow_headers   = set(string)<br/>    max_age_seconds = optional(number, 300)<br/>  })</pre> | `null` | no |
| <a name="input_function_invoke_arn"></a> [function\_invoke\_arn](#input\_function\_invoke\_arn) | ARN de invocação da função Lambda integrada. | `string` | n/a | yes |
| <a name="input_function_name"></a> [function\_name](#input\_function\_name) | Nome da função Lambda integrada. | `string` | n/a | yes |
| <a name="input_log_retention_days"></a> [log\_retention\_days](#input\_log\_retention\_days) | Retenção dos access logs em dias. | `number` | `7` | no |
| <a name="input_name"></a> [name](#input\_name) | Nome da HTTP API. | `string` | n/a | yes |
| <a name="input_permission_statement_id"></a> [permission\_statement\_id](#input\_permission\_statement\_id) | Statement ID da permissão de invocação na função. | `string` | n/a | yes |
| <a name="input_route_key"></a> [route\_key](#input\_route\_key) | Rota única no formato `MÉTODO /caminho` (por exemplo `POST /shipment-events`). | `string` | n/a | yes |
| <a name="input_source_account"></a> [source\_account](#input\_source\_account) | Conta que origina a invocação da função pela API. | `string` | n/a | yes |
| <a name="input_stage_name"></a> [stage\_name](#input\_stage\_name) | Nome do stage com auto deploy. | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags adicionais dos recursos. Nulo quando o consumidor aplica as tags por `default_tags` no provider. | `map(string)` | `null` | no |
| <a name="input_throttling_burst_limit"></a> [throttling\_burst\_limit](#input\_throttling\_burst\_limit) | Burst máximo das rotas do stage. | `number` | n/a | yes |
| <a name="input_throttling_rate_limit"></a> [throttling\_rate\_limit](#input\_throttling\_rate\_limit) | Limite de requisições por segundo das rotas do stage. | `number` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_api_id"></a> [api\_id](#output\_api\_id) | ID da HTTP API. |
| <a name="output_execution_arn"></a> [execution\_arn](#output\_execution\_arn) | Execution ARN da API. |
| <a name="output_permission_source_account"></a> [permission\_source\_account](#output\_permission\_source\_account) | Conta de origem exigida na permissão de invocação. |
| <a name="output_route_authorization_type"></a> [route\_authorization\_type](#output\_route\_authorization\_type) | Autorização efetiva da rota (sempre AWS\_IAM). |
| <a name="output_route_url"></a> [route\_url](#output\_route\_url) | URL da rota no stage. |
<!-- END_TF_DOCS -->
