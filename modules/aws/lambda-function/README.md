# AWS lambda-function

Função Lambda com role de execução própria, permissions boundary obrigatória, política inline mínima e log group dedicado.

- **Origem:** AWS-001, recursos `aws_cloudwatch_log_group.function`, `aws_iam_role.function`, `aws_iam_role_policy.function` e `aws_lambda_function.handler` do root, homologados em ciclos reais de Deploy e Cleanup. O HCL dos recursos foi preservado; só os valores do LAB viraram inputs.
- **Contrato:**
  - Role com `permissions_boundary` obrigatória, path informado e confiança somente em `lambda.amazonaws.com`.
  - Política inline `runtime`: logs apenas no próprio log group, X-Ray com `aws:RequestedRegion` restrito à região e as permissões declaradas pelo consumidor, sempre Allow, com ações sem curinga e recurso explícito.
  - Tracing X-Ray ativo, concorrência reservada obrigatória, timeout e memória validados.
  - Log group `/aws/lambda/<name>` com retenção de 7 dias por padrão; a função depende da política, para nascer com permissão de log.
- **Fora do escopo:** pacote da aplicação, triggers (event source mappings, permissões de invocação) e recursos de dados. Ficam na composição ou em outros módulos.
- **Providers:** declara `aws >= 6.73.0, < 7.0`; o módulo não configura provider, região nem credenciais. O `.terraform.lock.hcl` deste diretório fixa os providers usados pelos testes do catálogo; o consumidor usa o próprio lockfile.
- **Testes:** `tests/contract.tftest.hcl`, plan-only com provider mock: contrato de role, política e função, recusa de curingas e de boundary inválida e o exemplo. Não há teste de integração cloud no catálogo; a integração é comprovada pelo ciclo de Deploy e Cleanup do LAB consumidor.
- **Pacote do exemplo:** `examples/basic/package/handlers.zip` é um stub sintético de 164 bytes, sem dependências nem código da aplicação. Ele contém só `handlers.py`, versionado ao lado, e é gerado de forma determinística (data fixa, modo 0644, sem compressão). Para regenerar dentro de `examples/basic/package/`:

  ```sh
  python3 -I -c 'import zipfile; i = zipfile.ZipInfo("handlers.py", (1980, 1, 1, 0, 0, 0)); i.external_attr = 0o644 << 16; z = zipfile.ZipFile("handlers.zip", "w"); z.writestr(i, open("handlers.py", "rb").read()); z.close()'
  ```

## Uso

Referencie o módulo pelo SHA completo do commit do release aprovado, nunca por branch ou tag:

```hcl
module "function" {
  source   = "git::https://github.com/RnN90/ecel-modules.git//modules/aws/lambda-function?ref=<sha-de-40-caracteres>"
  for_each = local.handlers

  name                           = "${local.prefix}-${each.key}"
  role_path                      = "/ecel/aws-001/"
  permissions_boundary_arn       = var.boundary_arn
  region                         = local.profile.region
  handler                        = "handlers.${each.key}"
  package_path                   = var.package_path
  timeout_seconds                = local.timeout
  reserved_concurrent_executions = 2
  environment_variables          = each.value.environment
  policy_statements              = each.value.permissions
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
