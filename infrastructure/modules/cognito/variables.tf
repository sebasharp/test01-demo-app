# modules/cognito/variables.tf

variable "aws_region" {
  description = "AWS Region"
  type        = string
}

variable "tags" {
  description = "Tags"
  type        = map(string)
}

variable "cognito_pool_name" {
  description = "Cognito Pool Name"
  type        = string
}

variable "user_pool_domain" {
  description = "User Pool Domain"
  type        = string
}

variable "userpool_client" {
  description = "User Pool Client Name"
  type        = string
}

variable "allowed_oauth_flows_user_pool_client" {
  description = "Whether the client is allowed to follow the OAuth protocol when interacting with Cognito user pools"
  type        = bool
}

variable "allowed_oauth_flows" {
  description = "List of allowed OAuth flows"
  type        = list(string)
}

variable "allowed_oauth_scopes" {
  description = "List of allowed OAuth scopes"
  type        = list(string)
}

variable "supported_identity_providers" {
  description = "List of provider names for the identity providers that are supported on this client"
  type        = list(string)
}

variable "explicit_auth_flows" {
  description = "List of authentication flows"
  type        = list(string)
}

variable "callback_urls" {
  description = "Additional callback URLs (localhost URLs will be added automatically)"
  type        = list(string)
  default     = []
}

variable "logout_urls" {
  description = "Additional logout URLs (localhost URLs will be added automatically)"
  type        = list(string)
  default     = []
}

variable "prevent_user_existence_errors" {
  description = "Choose which errors and responses are returned by Cognito APIs during authentication, account confirmation, and password recovery"
  type        = string
  default     = "ENABLED"
}

variable "enable_token_revocation" {
  description = "Enables or disables token revocation"
  type        = bool
  default     = true
}

#password policy variables
variable "minimum_length" {
  description = "Minimum length of the password"
  type        = number
  default     = 8
}
variable "require_lowercase" {
  description = "Whether to require lowercase letters in the password"
  type        = bool
  default     = true
}
variable "require_uppercase" {
  description = "Whether to require uppercase letters in the password"
  type        = bool
  default     = true
}
variable "require_numbers" {
  description = "Whether to require numbers in the password"
  type        = bool
  default     = true
}
variable "require_symbols" {
  description = "Whether to require symbols in the password"
  type        = bool
  default     = false
}
