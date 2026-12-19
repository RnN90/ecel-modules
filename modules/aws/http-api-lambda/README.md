# AWS: `http-api-lambda`

## Visão geral e responsabilidade

Provisiona uma HTTP API (API Gateway v2) com rota única autenticada por `AWS_IAM` (SigV4), integração `AWS_PROXY` para uma função Lambda, stage com throttling obrigatório, access logs JSON e suporte opcional a CORS estrito.

- **Responsabilidade do módulo:** API Gateway v2 HTTP API, integração Lambda, rota única autenticada, stage com throttling e access logs, log group dedicado e `aws_lambda_permission` restrita.
- **Fora do escopo:** função Lambda (por exemplo, módulo `lambda-function`), domínios customizados, autorizadores JWT e múltiplas rotas — pertencem à composição consumidora.

## Arquitetura e segurança

- Rota única no formato `MÉTODO /caminho` com `authorization_type = "AWS_IAM"`; recusa rotas anônimas, `ANY` ou `$default`.
- Integração `AWS_PROXY` com `payload_format_version = "2.0"`.
- Permissão de invocação Lambda restrita ao principal `apigateway.amazonaws.com`, ao `execution_arn`, ao `stage_name`, à rota e ao `source_account`.
- Stage com `auto_deploy = true`, throttling obrigatório (`throttling_rate_limit` e `throttling_burst_limit`) e access logs em formato JSON.
- CORS opcional (`cors`, `null` por padrão): valida origens HTTPS exatas, métodos e headers explícitos, sem curingas (nem parciais) e com `allow_credentials = false`, preservando a autenticação `AWS_IAM` da rota.
- Declara `hashicorp/aws >= 6.73.0, < 7.0`; não configura `provider`, região nem credenciais.

## Considerações de FinOps

- Retenção do log group de access logs configurada por padrão em `7` dias (`log_retention_days`), evitando acúmulo indefinido no CloudWatch Logs.
- Throttling obrigatório no stage protege contra picos de invocação e custos inesperados.

## Contrato e uso

Referencie o módulo pelo commit SHA completo de 40 caracteres associado a um release aprovado:

```hcl
module "api" {
  source = "git::https://github.com/RnN90/ecel-modules.git//modules/aws/http-api-lambda?ref=<sha-de-40-caracteres>"

  name                    = "${local.prefix}-api"
  access_log_group_name   = "/aws/apigateway/${local.prefix}"
  stage_name              = "v1"
  route_key               = "POST /shipment-events"
  function_name           = module.function["ingest"].function_name
  function_invoke_arn     = module.function["ingest"].invoke_arn
  permission_statement_id = "ApiShipmentPost"
  source_account          = var.account_id
  throttling_rate_limit   = 5
  throttling_burst_limit  = 10
}
```

- O input `tags` é opcional (`null` por padrão), compatível com consumidores que utilizam `default_tags` no provider AWS.
- O exemplo reproduzível está em [`examples/basic`](examples/basic/main.tf) e é planejado pelo `terraform test`.
- O `.terraform.lock.hcl` deste diretório fixa os providers usados nos testes do catálogo; o consumidor mantém seu próprio lockfile.

## Testes e maturidade

- **Estado de maturidade:** `CONTRACT VALIDATED` (conforme o [Modelo de Maturidade](../../../docs/MATURITY_MODEL.md)).
- **Testes do catálogo (`tests/contract.tftest.hcl`):** 18 runs `plan-only` com `mock_provider` (contrato da rota, permissão, throttling, URL, CORS ausente/exato, 12 validações negativas de CORS, recusa de `ANY` e stage sem throttling, e `example_basic`). Não há teste de integração cloud executado diretamente pelo catálogo.

## Fonte, consumidores e histórico

- **Fonte oficial da implementação:** `ecel-modules` (`modules/aws/http-api-lambda`).
- **Consumidores conhecidos:** `ecel-aws-001-serverless-logistics` (`AWS-001`).
- **Histórico de desenvolvimento e homologação:** extraído inicialmente de `AWS-001` (`api.tf` do root: API, integração, rota, stage, permissão e log group de acesso), onde foi homologado indiretamente em ciclos reais de Deploy e Cleanup do consumidor; evoluído na `v0.4.0` com suporte opcional a `cors`.

O bloco abaixo é gerado pelo `terraform-docs` e verificado pelo gate `documentation`. Ele permanece no idioma emitido pela ferramenta e não deve ser editado manualmente.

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
