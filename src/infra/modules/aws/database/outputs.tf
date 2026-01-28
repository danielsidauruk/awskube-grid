output "postgres_host_endpoint" {
  description = "PostgreSQL database endpoint."
  value       = aws_db_instance.postgres.address
}

output "postgresql_secret" {
  description = "PostgreSQL Database Secret Name"
  value       = aws_secretsmanager_secret.postgresql.name
}

output "postgresql_secret_arn" {
  description = "PostgreSQL Database Secret ARN"
  value       = aws_secretsmanager_secret.postgresql.arn
}
