# --- AWS Secret Manager ---
resource "random_password" "rabbitmq" {
  length           = 16
  special          = true
  override_special = "!#$%&*()-_+[]{}<>?"
}

resource "aws_secretsmanager_secret" "rabbitmq_secret" {
  name                    = "rabbitmq-secret"
  description             = "Rabbitmq Secret"
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "rabbitmq" {
  secret_id     = aws_secretsmanager_secret.rabbitmq_secret.id
  secret_string = random_password.rabbitmq.result
}

# --- Security Group ---
resource "aws_security_group" "rabbitmq" {
  name        = "rabbitmq-sg"
  description = "Allow Access to RabbitMQ instance"
  vpc_id      = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Security Group Rules
resource "aws_security_group_rule" "rabbitmq_ingress_amqps" {
  security_group_id = aws_security_group.rabbitmq.id
  type              = "ingress"
  description       = "RabbitMQ AMQPS (SSL/TLS) protocol"
  from_port         = 5671
  to_port           = 5671
  protocol          = "tcp"
  cidr_blocks       = [var.cidr_block]
}

resource "aws_security_group_rule" "rabbitmq_ingress_ui" {
  security_group_id = aws_security_group.rabbitmq.id
  type              = "ingress"
  description       = "RabbitMQ Management UI (8161)"
  from_port         = 8161
  to_port           = 8161
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
}

# --- Amazon MQ ---
resource "aws_mq_broker" "rabbitmq" {
  broker_name        = "rabbitmq-broker"
  engine_type        = "RabbitMQ"
  engine_version     = "3.13"
  host_instance_type = "mq.t3.micro"
  deployment_mode    = "SINGLE_INSTANCE"
  # deployment_mode = "ACTIVE_STANDBY_MULTI_AZ"
  # subnet_ids      = var.private_subnet_ids
  security_groups            = [aws_security_group.rabbitmq.id]
  subnet_ids                 = [var.private_subnet_ids[0]]
  publicly_accessible        = false
  apply_immediately          = true
  auto_minor_version_upgrade = true

  user {
    username = var.rabbitmq_username
    password = aws_secretsmanager_secret_version.rabbitmq.secret_string
  }
}
