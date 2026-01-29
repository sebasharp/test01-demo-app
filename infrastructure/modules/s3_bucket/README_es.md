# Módulo de Amazon S3

Este módulo de Terraform despliega un bucket de Amazon S3 con configuraciones de seguridad, versionamiento y políticas de ciclo de vida.

## Características

- Crea un bucket S3
- Configura versionamiento
- Establece políticas de ciclo de vida
- Configura encriptación
- Implementa políticas de acceso
- Soporta tags para todos los recursos

## Requisitos

| Nombre | Versión |
|--------|---------|
| terraform | >= 1.0 |
| aws | >= 4.0 |

## Uso

```hcl
module "s3_bucket" {
  source = "./modules/s3_bucket"

  bucket_name = "mi-bucket"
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
    Project     = "mi-proyecto"
  }
}
```

## Variables

| Nombre | Descripción | Tipo | Requerido | Default |
|--------|-------------|------|-----------|---------|
| bucket_name | Nombre del bucket S3 | `string` | Sí | - |
| aws_region | Región de AWS donde se crearán los recursos | `string` | Sí | - |
| versioning | Habilita el versionamiento del bucket | `bool` | No | `true` |
| lifecycle_rules | Reglas de ciclo de vida para el bucket | `list(object)` | No | `[]` |
| tags | Mapa de tags para aplicar a todos los recursos | `map(string)` | No | `{}` |

## Outputs

| Nombre | Descripción |
|--------|-------------|
| bucket_id | ID del bucket S3 |
| bucket_arn | ARN del bucket S3 |
| bucket_domain_name | Nombre de dominio del bucket S3 |

## Recursos Creados

Este módulo crea los siguientes recursos:

1. **S3 Bucket** (`aws_s3_bucket`)
   - Bucket para almacenamiento de objetos
   - Nombre: Valor de la variable `bucket_name`

2. **Bucket Versioning** (`aws_s3_bucket_versioning`)
   - Configuración de versionamiento del bucket
   - Opcional, configurable a través de la variable `versioning`

3. **Lifecycle Rules** (`aws_s3_bucket_lifecycle_configuration`)
   - Reglas para gestionar el ciclo de vida de los objetos
   - Configurable a través de la variable `lifecycle_rules`

## Notas

- El bucket se crea con encriptación habilitada por defecto
- Se recomienda configurar reglas de ciclo de vida para gestionar el almacenamiento
- Las políticas de acceso se pueden personalizar según las necesidades específicas
- Se implementan las mejores prácticas de seguridad de AWS 