variable "aws_region" {
  description = "The AWS region things are created in"
}

variable "tags" {
  description = "Tags"
  type        = map(string)
}

variable "additional_task_policies" {
  description = "Políticas adicionales en formato JSON para el rol de la tarea Lambda"
  type        = list(any)
  default     = []
}

variable "additional_policy_arns" {
  type        = list(string)
  default     = []
  description = "Lista de ARNs de policies predefinidas de AWS para adjuntar al role de ejecución de la Lambda."
}

variable "lambda_name" {
  description = "Nombre de la función Lambda"
  type        = string
}

variable "timeout" {
  description = "Tiempo de espera para la función Lambda"
  type        = number
  default     = 30
}

variable "memory_size" {
  description = "Tamaño de memoria para la función Lambda"
  type        = number
  default     = 128
}

variable "runtime" {
  description = "Runtime de la función Lambda (ej: python3.9, nodejs18.x, etc.)"
  type        = string
}

variable "handler" {
  description = "Punto de entrada de la función Lambda (ej: index.handler)"
  type        = string
}

variable "filename" {
  description = "Ruta al archivo ZIP de la función Lambda (requerido)"
  type        = string
}

variable "reserved_concurrent_executions" {
  description = "Número de ejecuciones concurrentes reservadas para la función Lambda"
  type        = number
  default     = -1
}

variable "layers" {
  description = "Lista de ARNs de Lambda Layers a utilizar"
  type        = list(string)
  default     = []
}

variable "environment_variable" {
  description = "Variables de entorno para la función Lambda"
  type        = map(string)
  default     = {}
}

variable "ignore_source_code_changes" {
  description = "Si es true, ignora cambios en el código fuente de la lambda una vez desplegada (útil para producción). Los layers siempre se ignoran."
  type        = bool
  default     = false
}
