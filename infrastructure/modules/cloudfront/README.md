# CloudFront Module

Este módulo de Terraform crea una distribución de CloudFront con un bucket S3 como origen, configurado con Origin Access Control (OAC) para servir contenido web estático de forma segura.

## Características

- ✅ Distribución de CloudFront con configuración optimizada para aplicaciones SPA
- ✅ Bucket S3 con configuración de seguridad
- ✅ Origin Access Control (OAC) para acceso seguro
- ✅ Manejo de errores 403/404 redirigidos a index.html (ideal para SPAs)
- ✅ Redirección automática de HTTP a HTTPS
- ✅ Versionado del bucket S3 deshabilitado (la app maneja versionado vía CloudFront y Git)
- ✅ Configuración de tags consistente

## Uso

### Ejemplo básico

```hcl
module "cloudfront" {
  source = "./modules/cloudfront"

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
    ManagedBy   = "terraform"
    Team        = "devops"
  }
}
```

### Ejemplo completo en un proyecto

```hcl
# terraform/02-frontend/main.tf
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

# Variables locales
locals {
  common_tags = {
    Environment = var.stage_name
    Project     = var.project_id
    ManagedBy   = "terraform"
    Team        = "devops"
  }
}

# Módulo CloudFront
module "cloudfront" {
  source = "../modules/cloudfront"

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
```

### Archivo de variables (terraform/02-frontend/variables.tf)

```hcl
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
}

variable "stage_name" {
  description = "Stage Name (poc, dev, prod)"
  type        = string
}
```

### Archivo de valores (terraform/02-frontend/poc.tfvars)

```hcl
aws_region     = "us-east-1"
aws_account_id = "123456789012"
project_id     = "aquachile-chatbot"
stage_name     = "poc"
```

## Comandos de despliegue

```bash
# Navegar al directorio del frontend
cd terraform/02-frontend

# Inicializar Terraform
terraform init

# Planificar el despliegue
terraform plan -var-file=poc.tfvars

# Aplicar los cambios
terraform apply -var-file=poc.tfvars

# Para destruir la infraestructura
terraform destroy -var-file=poc.tfvars
```

## Variables de entrada

| Variable                    | Descripción                                | Tipo          | Requerida | Valor por defecto |
| --------------------------- | ------------------------------------------ | ------------- | --------- | ----------------- |
| `aws_region`                | Región de AWS donde desplegar los recursos | `string`      | ✅         | -                 |
| `aws_account_id`            | ID de la cuenta de AWS                     | `string`      | ✅         | -                 |
| `project_id`                | Identificador del proyecto                 | `string`      | ✅         | -                 |
| `stage_name`                | Nombre del entorno (poc, dev, prod)        | `string`      | ✅         | -                 |
| `s3_cloudfront_bucket_name` | Nombre del bucket S3 para CloudFront       | `string`      | ✅         | -                 |
| `cloudfront_oac_name`       | Nombre del Origin Access Control           | `string`      | ✅         | -                 |
| `tags`                      | Map de tags para aplicar a los recursos    | `map(string)` | ✅         | -                 |

## Outputs

| Output                     | Descripción                                     |
| -------------------------- | ----------------------------------------------- |
| `CloudFront_S3_Bucket_ID`  | ID del bucket S3 creado                         |
| `CloudFront_S3_Bucket_arn` | ARN del bucket S3 creado                        |
| `Cloudfront_Arn`           | ARN de la distribución CloudFront               |
| `Cloudfront_Domain_Name`   | Nombre de dominio de la distribución CloudFront |

## Recursos creados

Este módulo crea los siguientes recursos de AWS:

1. **aws_s3_bucket**: Bucket principal para almacenar los archivos estáticos
2. **aws_s3_bucket_versioning**: Configuración de versionado del bucket
3. **aws_s3_bucket_public_access_block**: Bloqueo de acceso público directo
4. **aws_cloudfront_distribution**: Distribución CloudFront
5. **aws_cloudfront_origin_access_control**: Control de acceso al origen
6. **aws_s3_bucket_policy**: Política del bucket para permitir acceso desde CloudFront

## Configuración especial para SPAs

Este módulo está optimizado para Single Page Applications (SPAs) con las siguientes configuraciones:

- **Error 403/404 → index.html**: Los errores de rutas no encontradas se redirigen a `index.html` con código 200, permitiendo que el router de la SPA maneje la navegación
- **Redirección HTTPS**: Todo el tráfico HTTP se redirige automáticamente a HTTPS
- **Cache optimizado**: Configuración de cache para archivos estáticos

## Subir archivos al bucket

Una vez desplegada la infraestructura, puedes subir tus archivos de la aplicación web:

```bash
# Sincronizar archivos locales con el bucket S3
aws s3 sync ./dist/ s3://your-bucket-name --delete

# Invalidar cache de CloudFront para ver cambios inmediatamente
aws cloudfront create-invalidation --distribution-id YOUR_DISTRIBUTION_ID --paths "/*"
```

## Notas importantes

- El bucket S3 se crea con versionado deshabilitado (la app maneja versionado vía CloudFront y Git)
- El acceso público directo al bucket está bloqueado por seguridad
- Solo CloudFront puede acceder al bucket mediante OAC
- La distribución CloudFront puede tardar 10-15 minutos en desplegarse completamente
- Los cambios en CloudFront pueden tardar hasta 24 horas en propagarse globalmente

## Prerequisitos

- Terraform >= 1.0
- AWS CLI configurado con las credenciales apropiadas
- Permisos de AWS para crear recursos de S3 y CloudFront

## Compatibilidad

- AWS Provider: ~> 5.0
- Terraform: >= 1.0