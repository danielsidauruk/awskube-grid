variable "cidr_block" {
  type        = string
  description = "VPC CIDR block."
}

variable "vpc_id" {
  description = "VPC ID."
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs."
  type        = list(string)
}

variable "rabbitmq_username" {
  type        = string
  description = "RabbitMQ username."
}