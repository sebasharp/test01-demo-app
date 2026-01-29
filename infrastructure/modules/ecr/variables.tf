variable "aws_region" {
  description = "The AWS region things are created in"
}

variable "tags" {
  description = "Tags"
  type        = map(string)
}

variable "repository_name" {
  description = "The name of the ECR repository"
  type        = string
}

variable "image_tag_mutability" {
  description = "The image tag mutability"
  type        = string
  default     = "MUTABLE"
}
