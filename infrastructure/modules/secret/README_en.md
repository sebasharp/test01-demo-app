# AWS Secrets Manager Module

This Terraform module deploys a secret in AWS Secrets Manager with rotation configurations and access policies.

## Features

- Creates a secret in AWS Secrets Manager
- Configures automatic rotation policies
- Sets up access policies
- Supports tags for all resources

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| aws | >= 4.0 |

## Usage

```hcl
module "secret" {
  source = "./modules/secret"

  name        = "my-secret"
  description = "Secret for my application"
  aws_region  = "us-east-1"
  
  secret_string = jsonencode({
    username = "user"
    password = "password"
  })
  
  rotation_days = 30
  
  tags = {
    Environment = "production"
    Project     = "my-project"
  }
}
```

## Variables

| Name | Description | Type | Required | Default |
|------|-------------|------|----------|---------|
| name | Name of the secret | `string` | Yes | - |
| description | Description of the secret | `string` | Yes | - |
| aws_region | AWS region where resources will be created | `string` | Yes | - |
| secret_string | Secret value in JSON format | `string` | No | `null` |
| rotation_days | Days between automatic rotations | `number` | No | `30` |
| tags | Map of tags to apply to all resources | `map(string)` | No | `{}` |

## Outputs

| Name | Description |
|------|-------------|
| secret_arn | ARN of the secret |
| secret_name | Name of the secret |
| secret_version_id | ID of the secret version |

## Created Resources

This module creates the following resources:

1. **Secret** (`aws_secretsmanager_secret`)
   - Secret with the specified value
   - Name: Value of the `name` variable

2. **Secret Version** (`aws_secretsmanager_secret_version`)
   - Initial version of the secret
   - Value: Specified in the `secret_string` variable

3. **Rotation Schedule** (`aws_secretsmanager_secret_rotation`)
   - Automatic rotation configuration
   - Period: Specified in the `rotation_days` variable

## Notes

- The secret value must be a valid JSON string
- Automatic rotation is optional
- It's recommended to use secure and unique values for each secret
- Access policies can be customized according to specific needs 