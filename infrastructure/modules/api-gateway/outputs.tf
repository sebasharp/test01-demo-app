output "api_id" {
  description = "ID de la API Gateway"
  value       = aws_api_gateway_rest_api.main.id
}

output "api_arn" {
  description = "ARN de la API Gateway"
  value       = aws_api_gateway_rest_api.main.arn
}

output "api_endpoint" {
  description = "URL de la API Gateway"
  value       = aws_api_gateway_stage.main.invoke_url
}

output "stage_name" {
  description = "Nombre del stage"
  value       = aws_api_gateway_stage.main.stage_name
}

output "execution_arn" {
  description = "ARN de ejecución de la API Gateway"
  value       = aws_api_gateway_rest_api.main.execution_arn
}
