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

# Crear la política combinada para tareas adicionales
data "aws_iam_policy_document" "combined_task_policy" {
  # Política base para logs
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

  # Políticas adicionales definidas por el usuario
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

  tags = merge(var.tags, {
    Name = "${var.lambda_name}-role"
  })
}

resource "aws_iam_policy" "lambda_policy" {
  name        = "${var.lambda_name}-policy"
  description = "IAM policy for ${var.lambda_name} Lambda function"
  policy      = data.aws_iam_policy_document.combined_task_policy.json

  tags = merge(var.tags, {
    Name = "${var.lambda_name}-policy"
  })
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

################################################################
# Lambda Function
#################################################################
resource "aws_lambda_function" "this" {
  function_name = var.lambda_name
  role          = aws_iam_role.lambda_role.arn
  timeout       = var.timeout
  package_type  = "Image"
  memory_size   = var.memory_size
  image_uri     = var.image_uri
  # handler       = var.handler

  dynamic "image_config" {
    for_each = var.image_config != null ? [var.image_config] : []
    content {
      command           = try(image_config.value.command, null)
      entry_point       = try(image_config.value.entry_point, null)
      working_directory = try(image_config.value.working_directory, null)
    }
  }

  dynamic "environment" {
    for_each = length(var.environment_variables) > 0 ? [var.environment_variables] : []
    content {
      variables = environment.value
    }
  }

  dynamic "vpc_config" {
    for_each = var.vpc_config != null ? [var.vpc_config] : []
    content {
      subnet_ids         = vpc_config.value.subnet_ids
      security_group_ids = vpc_config.value.security_group_ids
    }
  }

  tags = merge(var.tags, {
    Name = var.lambda_name
  })

  depends_on = [
    aws_iam_role_policy_attachment.lambda_policy_attachment,
    aws_iam_role_policy_attachment.lambda_extra_policy_attachment
  ]
}
