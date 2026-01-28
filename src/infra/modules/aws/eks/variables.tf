variable "primary_region" {
  type        = string
  description = "Primary AWS region."
}

variable "aws_account_id" {
  type        = string
  description = "AWS account ID."
}


# Networking Variables
variable "vpc_id" {
  type        = string
  description = "VPC ID."
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs."
  type        = list(string)
}

variable "cidr_block" {
  type        = string
  description = "VPC CIDR block."
}


# EKS/Kubernetes Variables
variable "namespace" {
  type        = string
  description = "Kubernetes Namespace."
}

variable "service_account" {
  type        = string
  description = "Kubernetes Service Account (IRSA)."
}


# External Service ARNs/References
variable "s3_bucket_arn" {
  type        = string
  description = "S3 Bucket ARN."
}

variable "rabbitmq_arn" {
  description = "RabbitMQ broker ARN."
  type        = string
}

variable "rabbitmq_secret_arn" {
  description = "RabbitMQ secret ARN"
  type        = string
}

variable "postgresql_secret_arn" {
  description = "PostgreSQL secret ARN"
  type        = string
}