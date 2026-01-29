variable "aws_region" {
  description = "The AWS region things are created in"
}

variable "tags" {
  description = "Tags"
  type        = map(string)
}

variable "name" {
  description = "Nombre del secret"
  type        = string
}

variable "description" {
  description = "Descripción del secret"
  type        = string
  default     = "Secret creado por Terraform"
}

variable "secret_string" {
  description = "Secret string in JSON format"
  type        = map(string)
}
