# General Application Info
variable "project_name" {
  type        = string
  description = "Project Name."
}

# Security & Access
variable "admin_users" {
  type        = list(string)
  description = "List of admin usernames."
}

variable "ecr_image_pushers" {
  type        = string
  description = "Identifier for ECR image pushers."
}

variable "aws_account_id" {
  type        = string
  description = "AWS account ID."
}

variable "aws_region" {
  description = "AWS region."
  type        = string
}

variable "ecr_repositorie_arns" {
  description = "ARNs of ECR repositories."
  type        = list(string)
}