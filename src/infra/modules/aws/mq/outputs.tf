output "rabbitmq_arn" {
  description = "RabbitMQ broker ARN."
  value       = aws_mq_broker.rabbitmq.arn
}

output "rabbitmq_host_endpoint" {
  description = "RabbitMQ broker host endpoint."
  value       = aws_mq_broker.rabbitmq.instances[0].endpoints[0]

}

output "rabbitmq_secret" {
  description = "RabbitMQ broker secret name."
  value       = aws_secretsmanager_secret.rabbitmq_secret.name
}

output "rabbitmq_secret_arn" {
  description = "RabbitMQ Secret ARN."
  value       = aws_secretsmanager_secret.rabbitmq_secret.arn
}