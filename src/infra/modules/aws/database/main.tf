# --- AWS Secret Manager ---
resource "random_password" "postgresql" {
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "aws_secretsmanager_secret" "postgresql" {
  name                    = "postgres-secret"
  description             = "Postgresql Secret"
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "postgresql" {
  secret_id     = aws_secretsmanager_secret.postgresql.id
  secret_string = random_password.postgresql.result
}

# --- Security Group ---
resource "aws_security_group" "postgres" {
  name        = "postgres-sg"
  description = "Allow Access to PostgreSQL instance"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [var.cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# --- RDS Subnet Group ---
resource "aws_db_subnet_group" "postgres" {
  name       = "subnet-group"
  subnet_ids = var.private_subnet_ids
}

# --- Amazon RDS instance ---
resource "aws_db_instance" "postgres" {
  identifier             = "postgres-instance"
  engine                 = "postgres"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  db_name                = var.postgres_dbname
  username               = var.postgres_username
  password               = aws_secretsmanager_secret_version.postgresql.secret_string
  db_subnet_group_name   = aws_db_subnet_group.postgres.name
  vpc_security_group_ids = [aws_security_group.postgres.id]
  skip_final_snapshot    = true
  publicly_accessible    = false
  apply_immediately      = true
}
