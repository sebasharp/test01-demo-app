# Lambda ZIP Module

This Terraform module allows you to deploy AWS Lambda functions packaged in ZIP format.

## Features

- Support for ZIP-packaged Lambda functions
- Automatic IAM roles and policies management
- Lambda Layers support
- Configurable environment variables
- Customizable additional IAM policies
- Automatic ZIP file generation from source code

## Usage

### Basic example with existing ZIP file

```hcl
module "my_lambda" {
  source = "./modules/lambda_zip"

  aws_region    = "us-east-1"
  lambda_name   = "my-function"
  filename      = "path/to/my-function.zip"
  runtime       = "python3.9"
  handler       = "lambda_function.lambda_handler"
  timeout       = 60
  memory_size   = 256

  environment_variable = {
    ENV = "production"
    LOG_LEVEL = "INFO"
  }

  tags = {
    Environment = "production"
    Project     = "my-project"
  }
}
```

### Example with automatic ZIP generation

```hcl
module "my_lambda" {
  source = "./modules/lambda_zip"

  aws_region    = "us-east-1"
  lambda_name   = "my-function"
  source_path   = "path/to/source/directory"
  runtime       = "python3.9"
  handler       = "app.handler"
  timeout       = 60
  memory_size   = 256

  layers = [
    "arn:aws:lambda:us-east-1:123456789012:layer:my-layer:1"
  ]

  additional_task_policies = [
    {
      effect    = "Allow"
      actions   = ["s3:GetObject"]
      resources = ["arn:aws:s3:::my-bucket/*"]
    }
  ]

  tags = {
    Environment = "production"
    Project     = "my-project"
  }
}
```

### Example with Terragrunt

```hcl
include {
  path = find_in_parent_folders("common.hcl")
}

dependency "layer" {
  config_path = "../layer"
}

dependency "database" {
  config_path = "../../database/rds_mysql"
}

dependency "secret" {
  config_path = "../../database/secret"
}

terraform {
  source = "../../../../modules/lambda_zip"
}

inputs = {
  lambda_name   = "ar2698-cvideo-zip-function"
  runtime       = "python3.9"
  handler       = "lambda_function.lambda_handler"
  source_path   = "./src"  # or filename = "./function.zip"
  timeout       = 30
  memory_size   = 256
  
  layers = [
    dependency.layer.outputs.layer_arn
  ]
  
  environment_variable = {
    "ENV"           = "production"
    "REGION"        = "us-east-1"
    "LAMBDA_NAME"   = "ar2698-cvideo-zip-function"
    "DB_SECRET_ARN" = dependency.secret.outputs.secret_arn
    "DB_HOST"       = dependency.database.outputs.aws_rds_instance
    "DB_PORT"       = dependency.database.outputs.aws_rds_instance_port
    "DB_NAME"       = dependency.database.outputs.aws_rds_instance_db_name
  }
  
  additional_policy_arns = [
    "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole",
    "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
  ]
  
  additional_task_policies = [
    {
      effect    = "Allow"
      actions   = ["secretsmanager:GetSecretValue"]
      resources = [dependency.secret.outputs.secret_arn]
    },
    {
      effect    = "Allow"
      actions   = ["s3:GetObject", "s3:PutObject"]
      resources = ["arn:aws:s3:::my-bucket/*"]
    }
  ]
}
```

## Variables

| Variable                   | Description                                 | Type           | Required | Default |
| -------------------------- | ------------------------------------------- | -------------- | -------- | ------- |
| `aws_region`               | AWS region where to create resources        | `string`       | Yes      | -       |
| `lambda_name`              | Lambda function name                        | `string`       | Yes      | -       |
| `runtime`                  | Lambda function runtime                     | `string`       | Yes      | -       |
| `handler`                  | Lambda function entry point                 | `string`       | Yes      | -       |
| `filename`                 | Path to Lambda function ZIP file            | `string`       | No       | `null`  |
| `source_path`              | Path to source directory for ZIP generation | `string`       | No       | `null`  |
| `timeout`                  | Timeout in seconds                          | `number`       | No       | `30`    |
| `memory_size`              | Memory size in MB                           | `number`       | No       | `128`   |
| `environment_variable`     | Environment variables                       | `map(string)`  | No       | `{}`    |
| `layers`                   | Lambda Layers ARNs                          | `list(string)` | No       | `[]`    |
| `install_dependencies`     | Automatically install dependencies          | `bool`         | No       | `true`  |
| `additional_task_policies` | Additional IAM policies                     | `list(any)`    | No       | `[]`    |
| `additional_policy_arns`   | Predefined IAM policy ARNs                  | `list(string)` | No       | `[]`    |
| `tags`                     | Resource tags                               | `map(string)`  | Yes      | -       |

## Outputs

| Output                      | Description                |
| --------------------------- | -------------------------- |
| `lambda_arn`                | Lambda function ARN        |
| `lambda_role_arn`           | Lambda IAM role ARN        |
| `cloudwatch_log_group_name` | CloudWatch logs group name |
| `lambda_function_name`      | Lambda function name       |
| `lambda_invoke_arn`         | Lambda function invoke ARN |

## Notes

- You must provide either `filename` or `source_path`, but not both
- If you provide `filename`, that ZIP file will be used directly
- If you provide `source_path`, a ZIP file will be automatically generated from that directory
- **Automatic dependencies**: If `install_dependencies = true` and a `requirements.txt` file exists in `source_path`, Python dependencies will be automatically installed in the ZIP
- The module automatically creates basic CloudWatch Logs permissions
- Additional policies can be specified via `additional_task_policies` or `additional_policy_arns`

## Dependency Management

The module supports three approaches for handling dependencies:

### 1. Lambda Layers (Recommended)
```hcl
module "my_lambda" {
  source = "./modules/lambda_zip"
  
  # ... other configurations
  layers = ["arn:aws:lambda:region:account:layer:my-dependencies:1"]
  install_dependencies = false  # Don't install in ZIP
}
```

### 2. Automatic installation in ZIP
```hcl
module "my_lambda" {
  source = "./modules/lambda_zip"
  
  # ... other configurations
  source_path = "./src"  # Must contain requirements.txt
  install_dependencies = true  # Default
}
```

### 3. Pre-prepared ZIP
```hcl
module "my_lambda" {
  source = "./modules/lambda_zip"
  
  # ... other configurations
  filename = "./my-function-with-deps.zip"  # ZIP already includes dependencies
}
```

## Supported Runtimes

- Python: `python3.8`, `python3.9`, `python3.10`, `python3.11`
- Node.js: `nodejs14.x`, `nodejs16.x`, `nodejs18.x`
- Java: `java8`, `java11`, `java17`
- .NET: `dotnetcore3.1`, `dotnet6`
- Go: `go1.x`
- Ruby: `ruby2.7`, `ruby3.0`
- And other AWS Lambda supported runtimes
