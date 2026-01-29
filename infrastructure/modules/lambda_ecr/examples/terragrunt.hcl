terragrunt = {
  # Configuración del backend remoto
  remote_state {
    backend = "s3"
    config = {
      bucket         = "aquachile-terraform-state"
      key            = "lambda-ecr/terraform.tfstate"
      region         = "us-east-1"
      encrypt        = true
      dynamodb_table = "terraform-locks"
    }
  }

  # Dependencias - requiere que el repositorio ECR exista primero
  dependencies {
    paths = ["../ecr-repository"]
  }
}

# Configuración del módulo Lambda ECR
inputs = {
  lambda_name = "aquachile-chatbot-lambda"
  # Nota: Reemplazar ACCOUNT_ID con el ID real de la cuenta de AWS
  image_uri   = "ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/aquachile-chatbot-lambda:v1.0.0"

  timeout     = 120
  memory_size = 1024

  environment_variables = {
    LOG_LEVEL    = "info"
    ENVIRONMENT  = "production"
    AWS_REGION   = "us-east-1"
  }

  # Configuración de imagen opcional
  image_config = {
    command           = null  # Usar CMD del Dockerfile
    entry_point       = null  # Usar ENTRYPOINT del Dockerfile
    working_directory = "/app"
  }

  # Políticas IAM adicionales para el chatbot
  additional_task_policies = [
    {
      effect    = "Allow"
      actions   = ["bedrock:InvokeModel"]
      resources = ["*"]
    },
    {
      effect    = "Allow"
      actions   = [
        "secretsmanager:GetSecretValue"
      ]
      resources = [
        "arn:aws:secretsmanager:us-east-1:*:secret:aquachile/chatbot/*"
      ]
    }
  ]

  tags = {
    Environment = "production"
    Project     = "aquachile-chatbot"
    ManagedBy   = "terragrunt"
    Component   = "lambda-function"
  }
}