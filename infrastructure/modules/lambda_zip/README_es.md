# Lambda ZIP Module

Este módulo de Terraform permite desplegar funciones AWS Lambda empaquetadas en formato ZIP.

## Características

- Soporte para funciones Lambda empaquetadas en ZIP
- Gestión automática de roles y políticas IAM
- Soporte para Lambda Layers
- Variables de entorno configurables
- Políticas IAM adicionales personalizables
- Generación automática de archivos ZIP desde código fuente

## Uso

### Ejemplo básico con archivo ZIP existente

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

### Ejemplo con generación automática de ZIP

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

### Ejemplo con protección de código en producción

```hcl
module "my_lambda_prod" {
  source = "./modules/lambda_zip"

  aws_region    = "us-east-1"
  lambda_name   = "my-function-prod"
  source_path   = "path/to/source/directory"
  runtime       = "python3.9"
  handler       = "app.handler"
  timeout       = 60
  memory_size   = 256

  # 🔒 IMPORTANTE: Esto evita que el código se actualice automáticamente
  ignore_source_code_changes = true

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

### Ejemplo con Terragrunt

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
  source_path   = "./src"  # o filename = "./function.zip"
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

| Variable                     | Descripción                                | Tipo           | Requerido | Valor por defecto |
| ---------------------------- | ------------------------------------------ | -------------- | --------- | ----------------- |
| `aws_region`                 | Región de AWS donde crear los recursos     | `string`       | Sí        | -                 |
| `lambda_name`                | Nombre de la función Lambda                | `string`       | Sí        | -                 |
| `runtime`                    | Runtime de la función Lambda               | `string`       | Sí        | -                 |
| `handler`                    | Punto de entrada de la función Lambda      | `string`       | Sí        | -                 |
| `filename`                   | Ruta al archivo ZIP de la función          | `string`       | No        | `null`            |
| `source_path`                | Ruta al directorio fuente para generar ZIP | `string`       | No        | `null`            |
| `timeout`                    | Tiempo de espera en segundos               | `number`       | No        | `30`              |
| `memory_size`                | Tamaño de memoria en MB                    | `number`       | No        | `128`             |
| `environment_variable`       | Variables de entorno                       | `map(string)`  | No        | `{}`              |
| `layers`                     | ARNs de Lambda Layers                      | `list(string)` | No        | `[]`              |
| `install_dependencies`       | Instalar automáticamente dependencies      | `bool`         | No        | `true`            |
| `ignore_source_code_changes` | Ignora cambios en código fuente (prod)     | `bool`         | No        | `false`           |
| `additional_task_policies`   | Políticas IAM adicionales                  | `list(any)`    | No        | `[]`              |
| `additional_policy_arns`     | ARNs de políticas IAM predefinidas         | `list(string)` | No        | `[]`              |
| `tags`                       | Tags para los recursos                     | `map(string)`  | Sí        | -                 |

## Outputs

| Output                      | Descripción                            |
| --------------------------- | -------------------------------------- |
| `lambda_arn`                | ARN de la función Lambda               |
| `lambda_role_arn`           | ARN del rol IAM de la función          |
| `cloudwatch_log_group_name` | Nombre del grupo de logs de CloudWatch |
| `lambda_function_name`      | Nombre de la función Lambda            |
| `lambda_invoke_arn`         | ARN de invocación de la función Lambda |

## Notas

- Debe proporcionar `filename` o `source_path`, pero no ambos
- Si proporciona `filename`, se usará ese archivo ZIP directamente
- Si proporciona `source_path`, se generará automáticamente un archivo ZIP desde ese directorio
- **Dependencias automáticas**: Si `install_dependencies = true` y existe un archivo `requirements.txt` en `source_path`, se instalarán automáticamente las dependencias de Python en el ZIP
- El módulo crea automáticamente los permisos básicos de CloudWatch Logs
- Las políticas adicionales se pueden especificar mediante `additional_task_policies` o `additional_policy_arns`

## Gestión de Dependencias

El módulo soporta tres enfoques para manejar dependencias:

### 1. Lambda Layers (Recomendado)
```hcl
module "my_lambda" {
  source = "./modules/lambda_zip"
  
  # ... otras configuraciones
  layers = ["arn:aws:lambda:region:account:layer:my-dependencies:1"]
  install_dependencies = false  # No instalar en el ZIP
}
```

### 2. Instalación automática en ZIP
```hcl
module "my_lambda" {
  source = "./modules/lambda_zip"
  
  # ... otras configuraciones
  source_path = "./src"  # Debe contener requirements.txt
  install_dependencies = true  # Por defecto
}
```

### 3. ZIP pre-preparado
```hcl
module "my_lambda" {
  source = "./modules/lambda_zip"
  
  # ... otras configuraciones
  filename = "./my-function-with-deps.zip"  # ZIP ya incluye dependencias
}
```

## Protección de Código en Producción

La variable `ignore_source_code_changes` permite proteger funciones Lambda en producción de actualizaciones accidentales del código:

### ¿Cuándo usarla?
- **Entornos de producción**: Evita que cambios en el código local afecten la lambda en producción
- **CI/CD separado**: Cuando el despliegue de código se maneja por un pipeline independiente
- **Lambdas críticas**: Para funciones que requieren procesos de aprobación para cambios de código

### ¿Qué hace?
Cuando `ignore_source_code_changes = true`:
- ✅ **Permite** cambios en configuración (memoria, timeout, variables de entorno, etc.)
- ❌ **Bloquea** actualizaciones automáticas del código fuente (`source_code_hash`, `filename`)
- ❌ **Evita** regeneración del ZIP y reinstalación de dependencias

### Ejemplo de uso:
```hcl
# Desarrollo - permite actualizaciones de código
module "lambda_dev" {
  source = "./modules/lambda_zip"
  # ...
  ignore_source_code_changes = false  # default
}

# Producción - protege el código
module "lambda_prod" {
  source = "./modules/lambda_zip"
  # ...
  ignore_source_code_changes = true  # 🔒 Código protegido
}
```

⚠️ **Importante**: Con esta opción habilitada, necesitarás actualizar el código manualmente o través de otros medios (AWS CLI, Console, CI/CD pipeline).

## Runtimes soportados

- Python: `python3.8`, `python3.9`, `python3.10`, `python3.11`
- Node.js: `nodejs14.x`, `nodejs16.x`, `nodejs18.x`
- Java: `java8`, `java11`, `java17`
- .NET: `dotnetcore3.1`, `dotnet6`
- Go: `go1.x`
- Ruby: `ruby2.7`, `ruby3.0`
- Y otros runtimes soportados por AWS Lambda
