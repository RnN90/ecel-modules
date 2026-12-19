# AWS: `lambda-function`

## Visão geral e responsabilidade

Provisiona uma função AWS Lambda com IAM role de execução dedicada, `permissions_boundary` obrigatória, política inline mínima (`Least Privilege`), tracing X-Ray e CloudWatch Log Group dedicado.

- **Responsabilidade do módulo:** log group `/aws/lambda/<name>`, IAM role com trust policy restrita a `lambda.amazonaws.com` e boundary obrigatória, política inline mínima e função Lambda.
- **Fora do escopo:** empacotamento da aplicação, event source mappings, permissões de invocação externas (ex.: API Gateway) e recursos de dados — pertencem à composição consumidora ou a outros módulos.

## Arquitetura e segurança

- IAM Role exige `permissions_boundary_arn` e `role_path` explícitos.
- Política inline `runtime` concede apenas: escrita de logs no próprio log group, X-Ray restrito à `region` informada (`aws:RequestedRegion`) e os `policy_statements` declarados pelo consumidor (validados contra ações com curinga e recursos `*`).
- A função declara dependência explícita da política inline para nascer com permissão de logging.
- Tracing X-Ray ativo (`Active`) e `reserved_concurrent_executions` obrigatório.
- Declara `hashicorp/aws >= 6.73.0, < 7.0`; não configura `provider`, região nem credenciais.

## Considerações de FinOps

- `reserved_concurrent_executions` obrigatório e `timeout_seconds` / `memory_size` validados limitam o consumo máximo concorrente e a duração por execução.
- Log group com retenção padrão de `7` dias (`log_retention_days`).

## Contrato e uso

Referencie o módulo pelo commit SHA completo de 40 caracteres associado a um release aprovado:

```hcl
module "function" {
  source   = "git::https://github.com/RnN90/ecel-modules.git//modules/aws/lambda-function?ref=<sha-de-40-caracteres>"
  for_each = local.handlers

  name                           = "${local.prefix}-${each.key}"
  role_path                      = "/platform/workload/"
  permissions_boundary_arn       = var.boundary_arn
  region                         = var.region
  handler                        = "handlers.${each.key}"
  package_path                   = var.package_path
  timeout_seconds                = local.timeout
  reserved_concurrent_executions = 2
  environment_variables          = each.value.environment
  policy_statements              = each.value.permissions
}
```

- O input `tags` é opcional (`null` por padrão), compatível com consumidores que utilizam `default_tags` no provider AWS.
- O exemplo reproduzível está em [`examples/basic`](examples/basic/main.tf) e é planejado pelo `terraform test`.
- **Pacote sintético do exemplo:** `examples/basic/package/handlers.zip` é um stub sintético de 164 bytes (contendo apenas `handlers.py`), gerado deterministicamente (data fixa, modo `0644`, sem compressão). Para regenerar dentro de `examples/basic/package/`:

  ```sh
  python3 -I -c 'import zipfile; i = zipfile.ZipInfo("handlers.py", (1980, 1, 1, 0, 0, 0)); i.external_attr = 0o644 << 16; z = zipfile.ZipFile("handlers.zip", "w"); z.writestr(i, open("handlers.py", "rb").read()); z.close()'
  ```

- O `.terraform.lock.hcl` deste diretório fixa os providers usados nos testes do catálogo; o consumidor mantém seu próprio lockfile.

## Testes e maturidade

- **Estado de maturidade:** `CONTRACT VALIDATED` (conforme o [Modelo de Maturidade](../../../docs/MATURITY_MODEL.md)).
- **Testes do catálogo (`tests/contract.tftest.hcl`):** 6 runs `plan-only` com `mock_provider` (`function_contract`, `policy_is_least_privilege`, `reject_wildcard_permission`, `reject_wildcard_resource`, `reject_missing_boundary`, `example_basic`). Não há teste de integração cloud executado diretamente pelo catálogo.

## Fonte, consumidores e histórico

- **Fonte oficial da implementação:** `ecel-modules` (`modules/aws/lambda-function`).
- **Consumidores conhecidos:** `ecel-aws-001-serverless-logistics` (`AWS-001`).
- **Histórico de desenvolvimento e homologação:** extraído inicialmente de `AWS-001` (recursos `aws_cloudwatch_log_group.function`, `aws_iam_role.function`, `aws_iam_role_policy.function` e `aws_lambda_function.handler` do root), onde foi homologado indiretamente em ciclos reais de Deploy e Cleanup do consumidor.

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
| [aws_cloudwatch_log_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_group) | resource |
| [aws_iam_role.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_lambda_function.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lambda_function) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_environment_variables"></a> [environment\_variables](#input\_environment\_variables) | Variáveis de ambiente não sensíveis da função. | `map(string)` | `{}` | no |
| <a name="input_handler"></a> [handler](#input\_handler) | Entrypoint da função no pacote (por exemplo `handlers.ingest`). | `string` | n/a | yes |
| <a name="input_log_retention_days"></a> [log\_retention\_days](#input\_log\_retention\_days) | Retenção do log group da função em dias. | `number` | `7` | no |
| <a name="input_memory_size"></a> [memory\_size](#input\_memory\_size) | Memória da função em MB. | `number` | `128` | no |
| <a name="input_name"></a> [name](#input\_name) | Nome da função, da role IAM e do sufixo do log group `/aws/lambda/<name>`. | `string` | n/a | yes |
| <a name="input_package_path"></a> [package\_path](#input\_package\_path) | Caminho local do ZIP reprodutível da função; o hash do arquivo dispara o update do código. | `string` | n/a | yes |
| <a name="input_permissions_boundary_arn"></a> [permissions\_boundary\_arn](#input\_permissions\_boundary\_arn) | ARN da permissions boundary obrigatória da role da função. | `string` | n/a | yes |
| <a name="input_policy_statements"></a> [policy\_statements](#input\_policy\_statements) | Permissões adicionais (sempre Allow), cada uma com ações e um recurso explícito; curingas são recusados. | <pre>list(object({<br/>    actions  = list(string)<br/>    resource = string<br/>  }))</pre> | `[]` | no |
| <a name="input_region"></a> [region](#input\_region) | Região permitida na condição `aws:RequestedRegion` das permissões de X-Ray. | `string` | n/a | yes |
| <a name="input_reserved_concurrent_executions"></a> [reserved\_concurrent\_executions](#input\_reserved\_concurrent\_executions) | Concorrência reservada: limita custo e o impacto sobre a cota da conta. | `number` | n/a | yes |
| <a name="input_role_path"></a> [role\_path](#input\_role\_path) | Path da role IAM, alinhado à permissions boundary da plataforma. | `string` | n/a | yes |
| <a name="input_runtime"></a> [runtime](#input\_runtime) | Runtime gerenciado da função. | `string` | `"python3.13"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags adicionais dos recursos. Nulo quando o consumidor aplica as tags por `default_tags` no provider. | `map(string)` | `null` | no |
| <a name="input_timeout_seconds"></a> [timeout\_seconds](#input\_timeout\_seconds) | Timeout da função em segundos. | `number` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | ARN da função. |
| <a name="output_function_name"></a> [function\_name](#output\_function\_name) | Nome da função. |
| <a name="output_invoke_arn"></a> [invoke\_arn](#output\_invoke\_arn) | ARN de invocação para integrações do API Gateway. |
| <a name="output_log_group_name"></a> [log\_group\_name](#output\_log\_group\_name) | Nome do log group da função. |
| <a name="output_log_retention_days"></a> [log\_retention\_days](#output\_log\_retention\_days) | Retenção efetiva do log group, em dias. |
| <a name="output_role_arn"></a> [role\_arn](#output\_role\_arn) | ARN da role de execução. |
<!-- END_TF_DOCS -->
