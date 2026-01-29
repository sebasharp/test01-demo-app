variable "api_name" {
  description = "Nombre de la API Gateway"
  type        = string
}

variable "api_description" {
  description = "Descripción de la API"
  type        = string
  default     = ""
}

variable "endpoint_type" {
  description = "Tipo de endpoint (REGIONAL, EDGE, PRIVATE)"
  type        = string
  default     = "REGIONAL"
}

variable "stage_name" {
  description = "Nombre del stage"
  type        = string
  default     = "prod"
}

variable "resource_path" {
  description = "Path del recurso"
  type        = string
  default     = "{proxy+}"
}

variable "http_method" {
  description = "Método HTTP"
  type        = string
  default     = "ANY"
}

variable "authorizer_invoke_arn" {
  description = "ARN de invocación del Lambda Authorizer"
  type        = string
}

variable "authorizer_function_arn" {
  description = "ARN de la función Lambda Authorizer"
  type        = string
}

variable "backend_lambda_invoke_arn" {
  description = "ARN de invocación de la Lambda backend"
  type        = string
}

variable "backend_lambda_function_name" {
  description = "Nombre de la función Lambda backend"
  type        = string
}

variable "auth_header_name" {
  description = "Nombre del header de autorización"
  type        = string
  default     = "Authorization"
}

variable "authorizer_ttl" {
  description = "TTL del cache del authorizer en segundos"
  type        = number
  default     = 300
}

variable "log_retention_days" {
  description = "Días de retención de logs"
  type        = number
  default     = 7
}

variable "tags" {
  description = "Tags para los recursos"
  type        = map(string)
  default     = {}
}
