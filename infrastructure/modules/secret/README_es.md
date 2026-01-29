# Módulo de AWS Secrets Manager

Este módulo de Terraform despliega un secreto en AWS Secrets Manager con configuraciones de rotación y políticas de acceso.

## Características

- Crea un secreto en AWS Secrets Manager
- Configura políticas de rotación automática
- Establece políticas de acceso
- Soporta tags para todos los recursos

## Requisitos

| Nombre | Versión |
|--------|---------|
| terraform | >= 1.0 |
| aws | >= 4.0 |

## Uso

```hcl
module "secret" {
  source = "./modules/secret"

  name        = "mi-secreto"
  description = "Secreto para mi aplicación"
  aws_region  = "us-east-1"
  
  secret_string = jsonencode({
    username = "usuario"
    password = "contraseña"
  })
  
  rotation_days = 30
  
  tags = {
    Environment = "production"
    Project     = "mi-proyecto"
  }
}
```

## Variables

| Nombre | Descripción | Tipo | Requerido | Default |
|--------|-------------|------|-----------|---------|
| name | Nombre del secreto | `string` | Sí | - |
| description | Descripción del secreto | `string` | Sí | - |
| aws_region | Región de AWS donde se crearán los recursos | `string` | Sí | - |
| secret_string | Valor del secreto en formato JSON | `string` | No | `null` |
| rotation_days | Días entre rotaciones automáticas | `number` | No | `30` |
| tags | Mapa de tags para aplicar a todos los recursos | `map(string)` | No | `{}` |

## Outputs

| Nombre | Descripción |
|--------|-------------|
| secret_arn | ARN del secreto |
| secret_name | Nombre del secreto |
| secret_version_id | ID de la versión del secreto |

## Recursos Creados

Este módulo crea los siguientes recursos:

1. **Secret** (`aws_secretsmanager_secret`)
   - Secreto con el valor especificado
   - Nombre: Valor de la variable `name`

2. **Secret Version** (`aws_secretsmanager_secret_version`)
   - Versión inicial del secreto
   - Valor: Especificado en la variable `secret_string`

3. **Rotation Schedule** (`aws_secretsmanager_secret_rotation`)
   - Configuración de rotación automática
   - Período: Especificado en la variable `rotation_days`

## Notas

- El valor del secreto debe ser una cadena JSON válida
- La rotación automática es opcional
- Se recomienda usar valores seguros y únicos para cada secreto
- Las políticas de acceso se pueden personalizar según las necesidades específicas 