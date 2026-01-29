# Amazon S3 Module

This Terraform module deploys an Amazon S3 bucket with security configurations, versioning, and lifecycle policies.

## Features

- Creates an S3 bucket
- Configures versioning
- Sets up lifecycle policies
- Configures encryption
- Implements access policies
- Supports tags for all resources

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| aws | >= 4.0 |

## Usage

```hcl
module "s3_bucket" {
  source = "./modules/s3_bucket"

  bucket_name = "my-bucket"
  aws_region  = "us-east-1"
  
  versioning = true
  
  lifecycle_rules = [
    {
      id      = "cleanup-old-versions"
      enabled = true
      expiration = {
        days = 90
      }
    }
  ]
  
  tags = {
    Environment = "production"
    Project     = "my-project"
  }
}
```

## Variables

| Name | Description | Type | Required | Default |
|------|-------------|------|----------|---------|
| bucket_name | Name of the S3 bucket | `string` | Yes | - |
| aws_region | AWS region where resources will be created | `string` | Yes | - |
| versioning | Enables bucket versioning | `bool` | No | `true` |
| lifecycle_rules | Lifecycle rules for the bucket | `list(object)` | No | `[]` |
| tags | Map of tags to apply to all resources | `map(string)` | No | `{}` |

## Outputs

| Name | Description |
|------|-------------|
| bucket_id | ID of the S3 bucket |
| bucket_arn | ARN of the S3 bucket |
| bucket_domain_name | Domain name of the S3 bucket |

## Created Resources

This module creates the following resources:

1. **S3 Bucket** (`aws_s3_bucket`)
   - Bucket for object storage
   - Name: Value of the `bucket_name` variable

2. **Bucket Versioning** (`aws_s3_bucket_versioning`)
   - Bucket versioning configuration
   - Optional, configurable through the `versioning` variable

3. **Lifecycle Rules** (`aws_s3_bucket_lifecycle_configuration`)
   - Rules for managing object lifecycle
   - Configurable through the `lifecycle_rules` variable

## Notes

- The bucket is created with encryption enabled by default
- It's recommended to configure lifecycle rules to manage storage
- Access policies can be customized according to specific needs
- AWS security best practices are implemented 