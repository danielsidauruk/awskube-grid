variable "vpc_id" {
  description = "VPC ID."
  type        = string
}

variable "cidr_block" {
  type        = string
  description = "VPC CIDR block."
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs."
  type        = list(string)
}
