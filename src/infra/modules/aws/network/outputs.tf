output "private_subnet_ids" {
  description = "List of Public Subnets"
  value       = [for subnet in aws_subnet.private : subnet.id]
}

output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}
