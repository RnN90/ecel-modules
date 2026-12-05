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
}
