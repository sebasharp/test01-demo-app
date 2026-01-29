# Cognito Module

Este módulo crea los recursos de AWS Cognito necesarios para autenticación de usuarios.

## Recursos creados

- AWS Cognito User Pool
- AWS Cognito User Pool Domain
- AWS Cognito User Pool Client

## Variables

| Nombre               | Descripción                                       | Tipo        | Requerido |
| -------------------- | ------------------------------------------------- | ----------- | --------- |
| aws_region           | AWS Region                                        | string      | Sí        |
| tags                 | Tags para los recursos                            | map(string) | Sí        |
| cognito_pool_name    | Nombre del Cognito Pool                           | string      | Sí        |
| user_pool_domain     | Dominio del User Pool                             | string      | Sí        |
| userpool_client      | Nombre del cliente del User Pool                  | string      | Sí        |
| frontend_domain_name | Nombre de dominio del frontend para callback URLs | string      | Sí        |

## Outputs

| Nombre                  | Descripción                                  |
| ----------------------- | -------------------------------------------- |
| user_pool_id            | ID del User Pool de Cognito                  |
| user_pool_client_id     | ID del cliente del User Pool de Cognito      |
| user_pool_domain        | Dominio del User Pool de Cognito             |
| user_pool_arn           | ARN del User Pool de Cognito                 |
| user_pool_client_secret | Secreto del cliente del User Pool (sensible) |

## Uso

```hcl
module "cognito" {
  source = "../modules/cognito"

  aws_region           = "us-east-1"
  cognito_pool_name    = "mi-user-pool"
  user_pool_domain     = "mi-dominio"
  userpool_client      = "mi-cliente"
  frontend_domain_name = "mi-frontend.example.com"
  
  tags = {
    Environment = "poc"
    Project     = "mi-proyecto"
  }
}
```