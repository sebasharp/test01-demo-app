output "table_name" {
  description = "Nombre de la tabla DynamoDB"
  value       = aws_dynamodb_table.this.name
}

output "table_arn" {
  description = "ARN de la tabla DynamoDB"
  value       = aws_dynamodb_table.this.arn
}

output "table_id" {
  description = "ID de la tabla DynamoDB"
  value       = aws_dynamodb_table.this.id
}

output "table_stream_arn" {
  description = "ARN del stream de DynamoDB (si está habilitado)"
  value       = var.stream_enabled ? aws_dynamodb_table.this.stream_arn : null
}

output "table_stream_label" {
  description = "Label del stream de DynamoDB (si está habilitado)"
  value       = var.stream_enabled ? aws_dynamodb_table.this.stream_label : null
}

output "hash_key" {
  description = "Clave de partición de la tabla"
  value       = aws_dynamodb_table.this.hash_key
}

output "range_key" {
  description = "Clave de ordenamiento de la tabla"
  value       = aws_dynamodb_table.this.range_key
}

output "billing_mode" {
  description = "Modo de facturación de la tabla"
  value       = aws_dynamodb_table.this.billing_mode
}

output "read_capacity" {
  description = "Capacidad de lectura provisionada"
  value       = var.billing_mode == "PROVISIONED" ? aws_dynamodb_table.this.read_capacity : null
}

output "write_capacity" {
  description = "Capacidad de escritura provisionada"
  value       = var.billing_mode == "PROVISIONED" ? aws_dynamodb_table.this.write_capacity : null
}

output "global_secondary_indexes" {
  description = "Información de los índices secundarios globales"
  value = [
    for gsi in aws_dynamodb_table.this.global_secondary_index : {
      name            = gsi.name
      hash_key        = gsi.hash_key
      range_key       = gsi.range_key
      projection_type = gsi.projection_type
    }
  ]
}

output "local_secondary_indexes" {
  description = "Información de los índices secundarios locales"
  value = [
    for lsi in aws_dynamodb_table.this.local_secondary_index : {
      name            = lsi.name
      range_key       = lsi.range_key
      projection_type = lsi.projection_type
    }
  ]
}
