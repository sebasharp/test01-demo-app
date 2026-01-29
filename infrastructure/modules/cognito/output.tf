# modules/cognito/output.tf

output "user_pool_id" {
  description = "ID del User Pool de Cognito"
  value       = aws_cognito_user_pool.cognito_pool.id
}

output "user_pool_client_id" {
  description = "ID del cliente del User Pool de Cognito"
  value       = aws_cognito_user_pool_client.userpool_client.id
}

output "user_pool_domain" {
  description = "Dominio del User Pool de Cognito"
  value       = aws_cognito_user_pool_domain.user_pool_domain.domain
}

output "user_pool_arn" {
  description = "ARN del User Pool de Cognito"
  value       = aws_cognito_user_pool.cognito_pool.arn
}

output "user_pool_client_secret" {
  description = "Secreto del cliente del User Pool de Cognito (sensible)"
  value       = aws_cognito_user_pool_client.userpool_client.client_secret
  sensitive   = true
}
