terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

module "users_dynamodb" {
  source = "../../modules/dynamodb"

  aws_region = "us-east-1"
  table_name = "users"
  hash_key   = "user_id"
  
  attributes = [
    {
      name = "user_id"
      type = "S"
    }
  ]

  billing_mode = "PAY_PER_REQUEST"
  
  tags = {
    Name        = "users-table"
    Environment = "production"
    Purpose     = "user-management"
  }
}