output "lambda_arn" {
  value = var.ignore_source_code_changes ? aws_lambda_function.this_protected[0].arn : aws_lambda_function.this[0].arn
}

output "lambda_role_arn" {
  value = aws_iam_role.lambda_role.arn
}

output "cloudwatch_log_group_name" {
  value = "/aws/lambda/${var.lambda_name}"
}

output "lambda_function_name" {
  value = var.ignore_source_code_changes ? aws_lambda_function.this_protected[0].function_name : aws_lambda_function.this[0].function_name
}

output "lambda_invoke_arn" {
  value = var.ignore_source_code_changes ? aws_lambda_function.this_protected[0].invoke_arn : aws_lambda_function.this[0].invoke_arn
}
