variable "aws_region" {
  description = "The AWS region things are created in"
  type        = string
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "table_name" {
  description = "Nombre de la tabla DynamoDB"
  type        = string
}

variable "billing_mode" {
  description = "Modo de facturación para DynamoDB (PAY_PER_REQUEST o PROVISIONED)"
  type        = string
  default     = "PAY_PER_REQUEST"
  validation {
    condition     = contains(["PAY_PER_REQUEST", "PROVISIONED"], var.billing_mode)
    error_message = "billing_mode debe ser 'PAY_PER_REQUEST' o 'PROVISIONED'."
  }
}

variable "hash_key" {
  description = "Clave de partición (hash key) de la tabla"
  type        = string
}

variable "range_key" {
  description = "Clave de ordenamiento (range key) de la tabla (opcional)"
  type        = string
  default     = null
}

variable "attributes" {
  description = "Lista de atributos de la tabla"
  type = list(object({
    name = string
    type = string
  }))
}

variable "read_capacity" {
  description = "Capacidad de lectura provisionada (solo para modo PROVISIONED)"
  type        = number
  default     = 5
}

variable "write_capacity" {
  description = "Capacidad de escritura provisionada (solo para modo PROVISIONED)"
  type        = number
  default     = 5
}

variable "global_secondary_indexes" {
  description = "Configuración de índices secundarios globales"
  type = list(object({
    name            = string
    hash_key        = string
    range_key       = optional(string)
    projection_type = optional(string, "ALL")
    read_capacity   = optional(number, 5)
    write_capacity  = optional(number, 5)
  }))
  default = []
}

variable "local_secondary_indexes" {
  description = "Configuración de índices secundarios locales"
  type = list(object({
    name            = string
    range_key       = string
    projection_type = optional(string, "ALL")
  }))
  default = []
}

variable "ttl_enabled" {
  description = "Habilitar TTL (Time To Live)"
  type        = bool
  default     = false
}

variable "ttl_attribute_name" {
  description = "Nombre del atributo TTL"
  type        = string
  default     = "ttl"
}

variable "point_in_time_recovery_enabled" {
  description = "Habilitar recuperación point-in-time"
  type        = bool
  default     = false
}

variable "server_side_encryption_enabled" {
  description = "Habilitar cifrado del lado del servidor"
  type        = bool
  default     = true
}

variable "server_side_encryption_kms_key_id" {
  description = "ID de la clave KMS para cifrado (opcional)"
  type        = string
  default     = null
}

variable "stream_enabled" {
  description = "Habilitar DynamoDB Streams"
  type        = bool
  default     = false
}

variable "stream_view_type" {
  description = "Tipo de vista para DynamoDB Streams"
  type        = string
  default     = "NEW_AND_OLD_IMAGES"
  validation {
    condition = contains([
      "KEYS_ONLY",
      "NEW_IMAGE",
      "OLD_IMAGE",
      "NEW_AND_OLD_IMAGES"
    ], var.stream_view_type)
    error_message = "stream_view_type debe ser uno de: KEYS_ONLY, NEW_IMAGE, OLD_IMAGE, NEW_AND_OLD_IMAGES."
  }
}

variable "deletion_protection_enabled" {
  description = "Habilitar protección contra eliminación"
  type        = bool
  default     = false
}
