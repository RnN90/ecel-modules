resource "aws_cloudwatch_event_bus" "this" {
  name = var.bus_name
  tags = var.tags
}

resource "aws_cloudwatch_event_rule" "this" {
  name           = var.rule_name
  event_bus_name = aws_cloudwatch_event_bus.this.name
  tags           = var.tags
  event_pattern = jsonencode({
    source      = var.event_sources
    detail-type = var.detail_types
  })
}

# DLQ de entrega do EventBridge (falhas antes de a mensagem chegar à fila de destino).
resource "aws_sqs_queue" "dead_letter" {
  name                      = var.dead_letter_queue_name
  sqs_managed_sse_enabled   = true
  message_retention_seconds = var.dead_letter_retention_seconds
  tags                      = var.tags
}

locals {
  destinations = {
    target      = { url = var.target_queue.url, arn = var.target_queue.arn }
    dead_letter = { url = aws_sqs_queue.dead_letter.id, arn = aws_sqs_queue.dead_letter.arn }
  }
}

# SendMessage somente pelo serviço EventBridge e somente a partir desta regra (aws:SourceArn).
resource "aws_sqs_queue_policy" "this" {
  for_each  = local.destinations
  queue_url = each.value.url
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "events.amazonaws.com" }
      Action    = "sqs:SendMessage"
      Resource  = each.value.arn
      Condition = { ArnEquals = { "aws:SourceArn" = aws_cloudwatch_event_rule.this.arn } }
    }]
  })
}

resource "aws_cloudwatch_event_target" "this" {
  rule           = aws_cloudwatch_event_rule.this.name
  event_bus_name = aws_cloudwatch_event_bus.this.name
  arn            = var.target_queue.arn
  retry_policy {
    maximum_event_age_in_seconds = var.maximum_event_age_seconds
    maximum_retry_attempts       = var.maximum_retry_attempts
  }
  dead_letter_config {
    arn = aws_sqs_queue.dead_letter.arn
  }
  depends_on = [aws_sqs_queue_policy.this]
}
