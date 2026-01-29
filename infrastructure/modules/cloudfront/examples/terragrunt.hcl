# Ejemplo de uso del módulo CloudFront con Terragrunt

include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../modules/cloudfront"
}

inputs = {
  # Configuración básica
  aws_region     = "us-east-1"
  aws_account_id = "123456789012"
  project_id     = "aquachile-chatbot"
  stage_name     = "poc"

  # Configuración del bucket S3
  s3_cloudfront_bucket_name = "aquachile-chatbot-frontend-poc"

  # Configuración de CloudFront
  cloudfront_oac_name = "aquachile-chatbot-oac-poc"

  # Tags
  tags = {
    Environment = "poc"
    Project     = "aquachile-chatbot"
    ManagedBy   = "terragrunt"
    Team        = "devops"
    Component   = "frontend"
  }
}