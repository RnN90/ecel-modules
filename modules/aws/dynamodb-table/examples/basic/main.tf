# Exemplo mínimo: tabela on-demand com partition e sort key.
terraform {
  required_version = ">= 1.15.8, < 2.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.73.0, < 7.0"
    }
  }
}

module "table" {
  source = "../.."

  name      = "ecel-example-shipments"
  hash_key  = { name = "pk", type = "S" }
  range_key = { name = "sk", type = "S" }
}

output "table_name" {
  description = "Nome da tabela."
  value       = module.table.name
}
