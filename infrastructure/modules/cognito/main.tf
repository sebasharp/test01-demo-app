# modules/cognito/main.tf
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = var.tags
  }
}

resource "aws_cognito_user_pool" "cognito_pool" {
  name = var.cognito_pool_name
  password_policy {
    minimum_length    = var.minimum_length
    require_lowercase = var.require_lowercase
    require_uppercase = var.require_uppercase
    require_numbers   = var.require_numbers
    require_symbols   = var.require_symbols
  }
  username_attributes      = ["email"]
  auto_verified_attributes = ["email"]
  admin_create_user_config {
    allow_admin_create_user_only = true
  }

}

resource "aws_cognito_user_pool_domain" "user_pool_domain" {
  domain       = var.user_pool_domain
  user_pool_id = aws_cognito_user_pool.cognito_pool.id
}

resource "aws_cognito_user_pool_client" "userpool_client" {
  name                                 = var.userpool_client
  user_pool_id                         = aws_cognito_user_pool.cognito_pool.id
  allowed_oauth_flows_user_pool_client = var.allowed_oauth_flows_user_pool_client
  allowed_oauth_flows                  = var.allowed_oauth_flows
  allowed_oauth_scopes                 = var.allowed_oauth_scopes
  supported_identity_providers         = var.supported_identity_providers
  explicit_auth_flows                  = var.explicit_auth_flows
  callback_urls                        = var.callback_urls
  logout_urls                          = var.logout_urls
  prevent_user_existence_errors        = var.prevent_user_existence_errors
  enable_token_revocation              = var.enable_token_revocation
}
