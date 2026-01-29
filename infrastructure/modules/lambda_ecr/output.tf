# Lambda Function ARN
output "lambda_arn" {
  description = "The ARN of the Lambda function"
  value       = aws_lambda_function.this.arn
}

# Lambda Function Name
output "lambda_function_name" {
  description = "The name of the Lambda function"
  value       = aws_lambda_function.this.function_name
}

# Lambda Invoke ARN
output "lambda_invoke_arn" {
  description = "The invoke ARN of the Lambda function"
  value       = aws_lambda_function.this.invoke_arn
}

# Lambda Role ARN
output "lambda_role_arn" {
  description = "The ARN of the IAM role associated with the Lambda function"
  value       = aws_iam_role.lambda_role.arn
}

# Lambda Role Name
output "lambda_role_name" {
  description = "The name of the IAM role associated with the Lambda function"
  value       = aws_iam_role.lambda_role.name
}

# Lambda Policy ARN
output "lambda_policy_arn" {
  description = "The ARN of the IAM policy associated with the Lambda function"
  value       = aws_iam_policy.lambda_policy.arn
}

# Lambda Version
output "lambda_version" {
  description = "The version of the Lambda function"
  value       = aws_lambda_function.this.version
}

# Lambda Last Modified
output "lambda_last_modified" {
  description = "The date the Lambda function was last modified"
  value       = aws_lambda_function.this.last_modified
}

# Lambda Source Code Hash
output "lambda_source_code_hash" {
  description = "The SHA256 hash of the Lambda function's deployment package"
  value       = aws_lambda_function.this.source_code_hash
}
