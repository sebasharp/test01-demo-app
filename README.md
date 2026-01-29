# test01-demo-app

Cliente: Test Personal

## Estructura

```
├── infrastructure/     # Terraform
│   ├── modules/        # Módulos compartidos
│   ├── dev/            # Ambiente desarrollo
│   └── prod/           # Ambiente producción
├── code/
│   ├── lambdas/        # Código de Lambdas
│   └── containers/     # Dockerfiles
├── frontend/           # Apps frontend
└── docs/               # Documentación
```

## CI/CD

| Branch | Ambiente | Acción |
|--------|----------|--------|
| `dev` | DEV | Auto-deploy |
| `main` | PROD | Auto-deploy |

### Secrets requeridos

- `AWS_ACCESS_KEY_ID_DEV`
- `AWS_SECRET_ACCESS_KEY_DEV`
- `AWS_ACCESS_KEY_ID_PROD`
- `AWS_SECRET_ACCESS_KEY_PROD`

## Comandos

```bash
# Agregar componente
infra-cli project add "descripción" --order 1 --name componente --env dev

# Plan
infra-cli plan 01-componente --env dev

# Apply
infra-cli apply 01-componente --env dev
```
