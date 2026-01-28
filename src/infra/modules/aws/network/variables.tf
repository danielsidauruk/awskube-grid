variable "cidr_block" {
  type        = string
  description = "VPC CIDR block."
}

variable "primary_region" {
  type        = string
  description = "Primary AWS region."
}

variable "az_count" {
  type        = number
  description = "Number of Availability Zones."
}
