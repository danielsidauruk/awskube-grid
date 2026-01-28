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

# Credentials & Services
variable "postgres_username" {
  type        = string
  description = "PostgreSQL username."
}

variable "postgres_dbname" {
  type        = string
  description = "PostgreSQL database name."
}