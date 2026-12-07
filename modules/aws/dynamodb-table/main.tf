locals {
  table_keys = { for key in [var.hash_key, var.range_key] : key.name => key.type if key != null }
  index_keys = flatten([for index in var.global_secondary_indexes : [for key in [index.hash_key, index.range_key] : key if key != null]])
  # Atributos de chave exclusivos dos índices: um atributo compartilhado é declarado uma única vez.
  index_attributes = { for key in local.index_keys : key.name => key.type... if !contains(keys(local.table_keys), key.name) }
}

# Tabela on-demand: sem capacidade provisionada nem auto scaling a gerenciar; custo proporcional ao uso.
resource "aws_dynamodb_table" "this" {
  name         = var.name
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = var.hash_key.name
  range_key    = var.range_key == null ? null : var.range_key.name
  tags         = var.tags
  attribute {
    name = var.hash_key.name
    type = var.hash_key.type
  }
  dynamic "attribute" {
    for_each = var.range_key == null ? [] : [var.range_key]
    content {
      name = attribute.value.name
      type = attribute.value.type
    }
  }
  dynamic "attribute" {
    for_each = local.index_attributes
    content {
      name = attribute.key
      type = attribute.value[0]
    }
  }
  dynamic "global_secondary_index" {
    for_each = var.global_secondary_indexes
    content {
      name               = global_secondary_index.key
      projection_type    = global_secondary_index.value.projection_type
      non_key_attributes = global_secondary_index.value.non_key_attributes
      key_schema {
        attribute_name = global_secondary_index.value.hash_key.name
        key_type       = "HASH"
      }
      dynamic "key_schema" {
        for_each = global_secondary_index.value.range_key == null ? [] : [global_secondary_index.value.range_key]
        content {
          attribute_name = key_schema.value.name
          key_type       = "RANGE"
        }
      }
    }
  }
  lifecycle {
    precondition {
      condition = alltrue([
        for key in local.index_keys : key.type == try(local.table_keys[key.name], local.index_attributes[key.name][0])
      ])
      error_message = "Um atributo de chave precisa ter o mesmo tipo na tabela e em todos os índices."
    }
  }
}
