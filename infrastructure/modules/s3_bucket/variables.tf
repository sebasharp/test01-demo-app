variable "aws_region" {
  description = "The AWS region things are created in"
}

variable "bucket_name" {
  description = "Nombre del bucket S3"
  type        = string
}

variable "force_destroy" {
  description = "Si se debe eliminar aunque tenga objetos"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Etiquetas comunes"
  type        = map(string)
  default     = {}
}
variable "attach_bucket_policy" {
  description = "Si se debe adjuntar una bucket policy"
  type        = bool
  default     = false
}

variable "allowed_principals" {
  description = "Lista de ARNs (roles, usuarios o cuentas) con acceso"
  type        = list(string)
  default     = []
}
