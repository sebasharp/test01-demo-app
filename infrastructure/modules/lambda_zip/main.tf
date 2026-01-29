####
# Example
# additional_task_policies = [
#   {
#     effect    = "Allow"
#     actions   = ["bedrock:InvokeModel"]
#     resources = ["*"]
#   },
#   {
#     effect    = "Allow"
#     actions   = ["s3:GetObject"]
#     resources = ["arn:aws:s3:::mi-bucket/*"]
#   }
# ]


provider "aws" {
  region = var.aws_region

  default_tags {
    tags = var.tags
  }
}
# terraform {
#   backend "s3" {}
# }

locals {
  base_task_policy       = file("${path.module}/lambda_policy.json")
  base_policy_object     = jsondecode(local.base_task_policy)
  base_policy_statements = local.base_policy_object.Statement
}

# CloudWatch Logs
data "aws_iam_policy_document" "logs_policy" {
  statement {
    actions   = ["logs:CreateLogGroup"]
    resources = ["*"]
  }

  statement {
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    resources = ["*"]
  }
}


# Crear la política combinada
data "aws_iam_policy_document" "combined_task_policy" {
  dynamic "statement" {
    for_each = local.base_policy_statements
    iterator = base_stmt
    content {
      effect = base_stmt.value.Effect

      actions = toset(
        try(
          tolist([for a in base_stmt.value.Action : a]),
          [base_stmt.value.Action]
        )
      )

      resources = toset(
        try(
          tolist([for r in base_stmt.value.Resource : r]),
          [base_stmt.value.Resource]
        )
      )

    }
  }

  dynamic "statement" {
    for_each = var.additional_task_policies
    iterator = extra_stmt
    content {
      effect    = extra_stmt.value.effect
      actions   = toset(extra_stmt.value.actions)
      resources = toset(extra_stmt.value.resources)
    }
  }
}


################################################################
# Lambda - Role - Policy - Attachment
#################################################################
resource "aws_iam_role" "lambda_role" {
  name = "${var.lambda_name}-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}


resource "aws_iam_policy" "lambda_policy" {
  name        = "${var.lambda_name}-policy"
  description = "IAM policy for ${var.lambda_name} Lambda function"
  policy      = data.aws_iam_policy_document.combined_task_policy.json
}

resource "aws_iam_role_policy_attachment" "lambda_policy_attachment" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}

resource "aws_iam_role_policy_attachment" "lambda_extra_policy_attachment" {
  count      = length(var.additional_policy_arns)
  role       = aws_iam_role.lambda_role.name
  policy_arn = var.additional_policy_arns[count.index]
}

# Lambda function para desarrollo (sin protección de código, pero sí de layers)
resource "aws_lambda_function" "this" {
  count = !var.ignore_source_code_changes ? 1 : 0

  function_name = var.lambda_name
  role          = aws_iam_role.lambda_role.arn
  timeout       = var.timeout
  package_type  = "Zip"
  memory_size   = var.memory_size
  runtime       = var.runtime
  handler       = var.handler

  # Usar el archivo ZIP proporcionado y detectar cambios
  filename         = var.filename
  source_code_hash = filebase64sha256(var.filename)

  reserved_concurrent_executions = var.reserved_concurrent_executions

  layers = var.layers

  environment {
    variables = var.environment_variable
  }

  tags = merge(var.tags, {
    Name = var.lambda_name
  })

  lifecycle {
    ignore_changes = [
      layers,
    ]
  }
}

# Lambda function para producción (con protección de código y layers)
resource "aws_lambda_function" "this_protected" {
  count = var.ignore_source_code_changes ? 1 : 0

  function_name = var.lambda_name
  role          = aws_iam_role.lambda_role.arn
  timeout       = var.timeout
  package_type  = "Zip"
  memory_size   = var.memory_size
  runtime       = var.runtime
  handler       = var.handler

  # Usar el archivo ZIP proporcionado pero ignorar cambios
  filename = var.filename

  reserved_concurrent_executions = var.reserved_concurrent_executions

  layers = var.layers

  environment {
    variables = var.environment_variable
  }

  tags = merge(var.tags, {
    Name = var.lambda_name
  })

  lifecycle {
    ignore_changes = [
      source_code_hash,
      filename,
      layers,
    ]
  }
}
