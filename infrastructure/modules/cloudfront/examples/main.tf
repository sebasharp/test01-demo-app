# Ejemplo básico de uso del módulo CloudFront
terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Variables
variable "aws_region" {
  description = "AWS Region"
  type        = string
  default     = "us-east-1"
}

variable "aws_account_id" {
  description = "AWS Account ID"
  type        = string
}

variable "project_id" {
  description = "Project ID"
  type        = string
  default     = "aquachile-chatbot"
}

variable "stage_name" {
  description = "Stage Name"
  type        = string
  default     = "poc"
}

# Variables locales para naming convention
locals {
  common_tags = {
    Environment = var.stage_name
    Project     = var.project_id
    ManagedBy   = "terraform"
    Team        = "devops"
    Component   = "frontend"
  }
}

# Módulo CloudFront
module "cloudfront" {
  source = "../" # Ajustar la ruta según la ubicación

  aws_region     = var.aws_region
  aws_account_id = var.aws_account_id
  project_id     = var.project_id
  stage_name     = var.stage_name

  s3_cloudfront_bucket_name = "${var.project_id}-frontend-${var.stage_name}"
  cloudfront_oac_name       = "${var.project_id}-oac-${var.stage_name}"

  tags = local.common_tags
}

# Outputs
output "cloudfront_domain_name" {
  description = "Nombre de dominio de la distribución CloudFront"
  value       = module.cloudfront.Cloudfront_Domain_Name
}

output "cloudfront_arn" {
  description = "ARN de la distribución CloudFront"
  value       = module.cloudfront.Cloudfront_Arn
}

output "s3_bucket_id" {
  description = "ID del bucket S3"
  value       = module.cloudfront.CloudFront_S3_Bucket_ID
}

output "s3_bucket_arn" {
  description = "ARN del bucket S3"
  value       = module.cloudfront.CloudFront_S3_Bucket_arn
}
