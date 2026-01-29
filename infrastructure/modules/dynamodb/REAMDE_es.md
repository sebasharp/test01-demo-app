# Módulo de DynamoDB Serverless

Este módulo de Terraform despliega una tabla DynamoDB de AWS con configuración serverless (PAY_PER_REQUEST) o provisionada, incluyendo índices secundarios, streams, TTL y otras características avanzadas.

## Características

- Crea una tabla DynamoDB con modo serverless o provisionado
- Configura índices secundarios globales y locales
- Soporta DynamoDB Streams
- Configuración de TTL (Time To Live)
- Cifrado del lado del servidor
- Recuperación point-in-time
- Protección contra eliminación
- Alarmas de CloudWatch para throttling
- Soporta tags para todos los recursos

## Requisitos

| Nombre | Versión |
|--------|---------|
| terraform | >= 1.0 |
| aws | >= 4.0 |

## Uso Básico (Serverless)

```hcl
module "dynamodb_table" {
  source = "./modules/dynamodb_serverless"

  table_name   = "mi-tabla-usuarios"
  aws_region   = "us-east-1"
  billing_mode = "PAY_PER_REQUEST"  # Modo serverless
  
  hash_key  = "user_id"
  range_key = "timestamp"  # Opcional
  
  attributes = [
    {
      name = "user_id"
      type = "S"  # String
    },
    {
      name = "timestamp"
      type = "N"  # Number
    },
    {
      name = "email"
      type = "S"
    }
  ]
  
  # Índice secundario global
  global_secondary_indexes = [
    {
      name     = "email-index"
      hash_key = "email"
    }
  ]
  
  # Configuración TTL
  ttl_enabled        = true
  ttl_attribute_name = "expires_at"
  
  # Habilitar streams
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"
  
  tags = {
    Environment = "production"
    Project     = "mi-proyecto"
  }
}
```

## Uso Avanzado (Modo Provisionado)

```hcl
module "dynamodb_table_provisioned" {
  source = "./modules/dynamodb_serverless"

  table_name   = "mi-tabla-productos"
  aws_region   = "us-east-1"
  billing_mode = "PROVISIONED"
  
  # Capacidades provisionadas
  read_capacity  = 10
  write_capacity = 5
  
  hash_key  = "product_id"
  range_key = "category"
  
  attributes = [
    {
      name = "product_id"
      type = "S"
    },
    {
      name = "category"
      type = "S"
    },
    {
      name = "brand"
      type = "S"
    },
    {
      name = "price"
      type = "N"
    }
  ]
  
  # Múltiples índices secundarios globales
  global_secondary_indexes = [
    {
      name           = "category-price-index"
      hash_key       = "category"
      range_key      = "price"
      read_capacity  = 5
      write_capacity = 5
    },
    {
      name           = "brand-index"
      hash_key       = "brand"
      read_capacity  = 3
      write_capacity = 3
    }
  ]
  
  # Índice secundario local
  local_secondary_indexes = [
    {
      name      = "product-brand-index"
      range_key = "brand"
    }
  ]
  
  # Seguridad y backup
  point_in_time_recovery_enabled = true
  deletion_protection_enabled    = true
  server_side_encryption_enabled = true
  
  tags = {
    Environment = "production"
    Project     = "e-commerce"
    Team        = "backend"
  }
}
```

## Variables

| Nombre | Descripción | Tipo | Requerido | Default |
|--------|-------------|------|-----------|---------|
| `table_name` | Nombre de la tabla DynamoDB | `string` | Sí | - |
| `aws_region` | Región de AWS donde se crearán los recursos | `string` | Sí | - |
| `billing_mode` | Modo de facturación (PAY_PER_REQUEST o PROVISIONED) | `string` | No | `PAY_PER_REQUEST` |
| `hash_key` | Clave de partición de la tabla | `string` | Sí | - |
| `range_key` | Clave de ordenamiento de la tabla | `string` | No | `null` |
| `attributes` | Lista de atributos de la tabla | `list(object)` | Sí | - |
| `read_capacity` | Capacidad de lectura provisionada | `number` | No | `5` |
| `write_capacity` | Capacidad de escritura provisionada | `number` | No | `5` |
| `global_secondary_indexes` | Configuración de índices secundarios globales | `list(object)` | No | `[]` |
| `local_secondary_indexes` | Configuración de índices secundarios locales | `list(object)` | No | `[]` |
| `ttl_enabled` | Habilitar TTL | `bool` | No | `false` |
| `ttl_attribute_name` | Nombre del atributo TTL | `string` | No | `ttl` |
| `point_in_time_recovery_enabled` | Habilitar recuperación point-in-time | `bool` | No | `false` |
| `server_side_encryption_enabled` | Habilitar cifrado del lado del servidor | `bool` | No | `true` |
| `server_side_encryption_kms_key_id` | ID de la clave KMS para cifrado | `string` | No | `null` |
| `stream_enabled` | Habilitar DynamoDB Streams | `bool` | No | `false` |
| `stream_view_type` | Tipo de vista para streams | `string` | No | `NEW_AND_OLD_IMAGES` |
| `deletion_protection_enabled` | Habilitar protección contra eliminación | `bool` | No | `false` |
| `tags` | Mapa de tags para aplicar a todos los recursos | `map(string)` | No | `{}` |

## Outputs

| Nombre | Descripción |
|--------|-------------|
| `table_name` | Nombre de la tabla DynamoDB |
| `table_arn` | ARN de la tabla DynamoDB |
| `table_id` | ID de la tabla DynamoDB |
| `table_stream_arn` | ARN del stream de DynamoDB |
| `table_stream_label` | Label del stream de DynamoDB |
| `hash_key` | Clave de partición de la tabla |
| `range_key` | Clave de ordenamiento de la tabla |
| `billing_mode` | Modo de facturación de la tabla |
| `read_capacity` | Capacidad de lectura provisionada |
| `write_capacity` | Capacidad de escritura provisionada |
| `global_secondary_indexes` | Información de los índices secundarios globales |
| `local_secondary_indexes` | Información de los índices secundarios locales |

## Recursos Creados

Este módulo crea los siguientes recursos:

1. **DynamoDB Table** (`aws_dynamodb_table`)
   - Tabla principal con configuración serverless o provisionada
   - Nombre: Valor de la variable `table_name`

2. **CloudWatch Alarms** (`aws_cloudwatch_metric_alarm`)
   - Alarmas de throttling para lectura y escritura (solo en modo provisionado)
   - Monitoreo de rendimiento de la tabla

## Tipos de Atributos DynamoDB

- `S` - String
- `N` - Number  
- `B` - Binary

## Tipos de Stream View

- `KEYS_ONLY` - Solo las claves de los elementos modificados
- `NEW_IMAGE` - El elemento completo después de la modificación
- `OLD_IMAGE` - El elemento completo antes de la modificación
- `NEW_AND_OLD_IMAGES` - Ambas imágenes del elemento

## Notas Importantes

- **Modo Serverless (PAY_PER_REQUEST)**: Recomendado para cargas de trabajo impredecibles o aplicaciones nuevas
- **Modo Provisionado**: Mejor para cargas de trabajo predecibles con patrones de tráfico consistentes
- Los índices secundarios locales solo se pueden crear en tablas con clave de ordenamiento
- La protección contra eliminación previene la eliminación accidental de la tabla
- Los streams de DynamoDB son útiles para triggers y replicación de datos
- El TTL permite la eliminación automática de elementos expirados

## Ejemplos de Casos de Uso

### 1. Tabla de Sesiones de Usuario (Serverless con TTL)
```hcl
module "user_sessions" {
  source = "./modules/dynamodb_serverless"
  
  table_name = "user-sessions"
  hash_key   = "session_id"
  
  attributes = [
    { name = "session_id", type = "S" }
  ]
  
  ttl_enabled        = true
  ttl_attribute_name = "expires_at"
  
  tags = { Purpose = "session-management" }
}
```

### 2. Tabla de Productos E-commerce (Provisionado con GSI)
```hcl
module "products" {
  source = "./modules/dynamodb_serverless"
  
  table_name     = "products"
  billing_mode   = "PROVISIONED"
  read_capacity  = 20
  write_capacity = 10
  
  hash_key = "product_id"
  
  attributes = [
    { name = "product_id", type = "S" },
    { name = "category", type = "S" },
    { name = "price", type = "N" }
  ]
  
  global_secondary_indexes = [
    {
      name           = "category-price-index"
      hash_key       = "category"
      range_key      = "price"
      read_capacity  = 10
      write_capacity = 5
    }
  ]
  
  point_in_time_recovery_enabled = true
  deletion_protection_enabled    = true
}
```