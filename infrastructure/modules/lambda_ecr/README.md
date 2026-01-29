# Lambda ECR Module

| Este módulo crea una función Lambda de AWS que utiliza una imagen de contenedor alm | Nombre                                 | Descripción | Tipo  | Valor por Defecto | Requerido                                                      |
| ----------------------------------------------------------------------------------- | -------------------------------------- | ----------- | ----- | ----------------- |
| `lambda_name`                                                                       | Nombre de la función Lambda            | `string`    | -     | Sí                |
| `image_uri`                                                                         | URI de la imagen de contenedor en ECR  | `string`    | -     | Sí                |
| `timeout`                                                                           | Tiempo de ejecución máximo en segundos | `number`    | `30`  | No                |
| `memory_size`                                                                       | Memoria en MB para la función Lambda   | `number`    | `128` | No                | en Amazon ECR (Elastic Container Registry) como código fuente. |

## Características

- Función Lambda basada en imágenes de contenedor ECR
- Configuración automática de roles y políticas IAM
- Soporte para variables de entorno
- Configuración opcional de VPC
- Políticas IAM adicionales personalizables
- Configuración de imagen de contenedor flexible

## Prerequisitos

1. **Repositorio ECR**: Debe existir un repositorio ECR con la imagen de contenedor
2. **Imagen subida**: La imagen debe estar subida al repositorio ECR con un tag específico
3. **Permisos**: El rol de ejecución debe tener permisos para descargar la imagen desde ECR

## Uso Básico

```hcl
module "lambda_function" {
  source = "./modules/lambda_ecr"

  lambda_name = "my-container-lambda"
  image_uri   = "123456789012.dkr.ecr.us-east-1.amazonaws.com/my-repo:v1.0.0"

  timeout     = 60
  memory_size = 512

  environment_variables = {
    ENV         = "production"
    LOG_LEVEL   = "info"
  }

  tags = {
    Environment = "production"
    Project     = "my-project"
  }
}
```

## Uso Avanzado

```hcl
module "advanced_lambda" {
  source = "./modules/lambda_ecr"

  lambda_name = "advanced-container-lambda"
  image_uri   = "123456789012.dkr.ecr.us-east-1.amazonaws.com/my-repo:v2.0.0"

  timeout     = 300
  memory_size = 1024

  # Configuración de la imagen de contenedor
  image_config = {
    command           = ["/app/custom-handler"]
    entry_point       = ["/usr/local/bin/python"]
    working_directory = "/app"
  }

  # Variables de entorno
  environment_variables = {
    DATABASE_URL = "postgresql://user:pass@host:5432/db"
    API_KEY      = "secret-api-key"
    REGION       = "us-east-1"
  }

  # Configuración de VPC
  vpc_config = {
    subnet_ids         = ["subnet-12345", "subnet-67890"]
    security_group_ids = ["sg-abcdef"]
  }

  # Políticas IAM adicionales
  additional_task_policies = [
    {
      effect    = "Allow"
      actions   = ["s3:GetObject", "s3:PutObject"]
      resources = ["arn:aws:s3:::my-bucket/*"]
    },
    {
      effect    = "Allow"
      actions   = ["secretsmanager:GetSecretValue"]
      resources = ["arn:aws:secretsmanager:us-east-1:123456789012:secret:my-secret"]
    }
  ]

  # ARNs de políticas adicionales
  additional_policy_arns = [
    "arn:aws:iam::aws:policy/AmazonRDSReadOnlyAccess"
  ]

  tags = {
    Environment = "production"
    Project     = "my-project"
    ManagedBy   = "terraform"
  }
}
```

## Variables de Entrada

| Nombre                     | Descripción                               | Tipo           | Valor por Defecto | Requerido |
| -------------------------- | ----------------------------------------- | -------------- | ----------------- | --------- |
| `lambda_name`              | Nombre de la función Lambda               | `string`       | -                 | Sí        |
| `image_uri`                | URI de la imagen de contenedor en ECR     | `string`       | -                 | Sí        |
| `aws_region`               | Región de AWS donde crear los recursos    | `string`       | `"us-east-1"`     | No        |
| `timeout`                  | Tiempo de ejecución máximo en segundos    | `number`       | `30`              | No        |
| `memory_size`              | Memoria en MB para la función Lambda      | `number`       | `128`             | No        |
| `environment_variables`    | Variables de entorno para la función      | `map(string)`  | `{}`              | No        |
| `image_config`             | Configuración de la imagen de contenedor  | `object`       | `null`            | No        |
| `vpc_config`               | Configuración de VPC                      | `object`       | `null`            | No        |
| `additional_task_policies` | Políticas IAM adicionales                 | `list(object)` | `[]`              | No        |
| `additional_policy_arns`   | ARNs de políticas adicionales             | `list(string)` | `[]`              | No        |
| `tags`                     | Mapa de etiquetas para asignar al recurso | `map(string)`  | `{}`              | No        |

## Salidas

| Nombre                          | Descripción                            |
| ------------------------------- | -------------------------------------- |
| `lambda_function_arn`           | ARN de la función Lambda               |
| `lambda_function_name`          | Nombre de la función Lambda            |
| `lambda_function_invoke_arn`    | ARN de invocación de la función Lambda |
| `lambda_role_arn`               | ARN del rol IAM de Lambda              |
| `lambda_role_name`              | Nombre del rol IAM de Lambda           |
| `lambda_function_version`       | Última versión publicada de la función |
| `lambda_function_qualified_arn` | ARN calificado de la función Lambda    |

## Ejemplo Completo con ECR

```hcl
# Primero crear el repositorio ECR
module "ecr_repository" {
  source = "./modules/ecr_repository"

  repository_name = "aquachile-chatbot-lambda"
  max_image_count = 3

  tags = {
    Environment = "production"
    Project     = "aquachile-chatbot"
  }
}

# Luego crear la función Lambda
module "chatbot_lambda" {
  source = "./modules/lambda_ecr"

  lambda_name = "aquachile-chatbot-function"
  image_uri   = "${module.ecr_repository.repository_url}:v1.0.0"

  timeout     = 120
  memory_size = 1024

  environment_variables = {
    OPENAI_API_KEY = "your-openai-key"
    LOG_LEVEL      = "info"
    ENVIRONMENT    = "production"
  }

  additional_task_policies = [
    {
      effect    = "Allow"
      actions   = ["bedrock:InvokeModel"]
      resources = ["*"]
    }
  ]

  tags = {
    Environment = "production"
    Project     = "aquachile-chatbot"
    ManagedBy   = "terraform"
  }

  depends_on = [module.ecr_repository]
}
```

## Construcción y Despliegue de Imagen

### 1. Crear Dockerfile

```dockerfile
FROM public.ecr.aws/lambda/python:3.11

# Copiar código de la aplicación
COPY requirements.txt ${LAMBDA_TASK_ROOT}
RUN pip install -r requirements.txt

COPY app.py ${LAMBDA_TASK_ROOT}

# Comando por defecto (puede ser sobrescrito por image_config)
CMD ["app.lambda_handler"]
```

### 2. Construir y Subir Imagen

```bash
# Variables
ACCOUNT_ID="123456789012"
REGION="us-east-1"
REPO_NAME="aquachile-chatbot-lambda"
IMAGE_TAG="v1.0.0"

# Autenticar Docker con ECR
aws ecr get-login-password --region $REGION | docker login --username AWS --password-stdin $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com

# Construir imagen
docker build -t $REPO_NAME:$IMAGE_TAG .

# Etiquetar para ECR
docker tag $REPO_NAME:$IMAGE_TAG $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com/$REPO_NAME:$IMAGE_TAG

# Subir imagen
docker push $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com/$REPO_NAME:$IMAGE_TAG
```

### 3. Aplicar Terraform

```bash
terraform init
terraform plan
terraform apply
```

## Gestión de Versiones

### Estrategia de Versionado

1. **Usar tags semánticos**: `v1.0.0`, `v1.1.0`, `v2.0.0`
2. **Mantener máximo 2 versiones**: Configurado automáticamente por el módulo ECR
3. **Actualizar Lambda**: Cambiar el `image_uri` en Terraform

### Actualizar a Nueva Versión

```hcl
module "chatbot_lambda" {
  source = "./modules/lambda_ecr"
  
  # Cambiar solo el tag de la imagen
  image_uri = "${module.ecr_repository.repository_url}:v1.1.0"
  
  # Resto de configuración...
}
```

## Consideraciones de Seguridad

1. **Permisos IAM Mínimos**: El módulo crea solo los permisos necesarios
2. **Escaneo de Imágenes**: Habilitado por defecto en el módulo ECR
3. **Variables de Entorno Sensibles**: Usar AWS Secrets Manager o Parameter Store
4. **VPC**: Configurar si la Lambda necesita acceso a recursos privados

## Limitaciones

- **Tamaño de Imagen**: Máximo 10 GB
- **Tiempo de Inicio**: Las imágenes de contenedor pueden tener tiempos de inicio más lentos
- **Región**: La imagen ECR debe estar en la misma región que la función Lambda

## Troubleshooting

### Error: "The image manifest or layer media type is not supported"
- Verificar que la imagen esté construida para la arquitectura correcta (x86_64 o arm64)

### Error: "Unable to retrieve image"
- Verificar permisos IAM para acceder al repositorio ECR
- Confirmar que la imagen existe en ECR con el tag especificado

### Lambda no inicia
- Revisar CloudWatch Logs para errores específicos
- Verificar que el CMD o entrypoint esté configurado correctamente