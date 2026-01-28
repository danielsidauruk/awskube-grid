data "aws_partition" "current" {}
data "aws_caller_identity" "current" {}

module "network" {
  source = "./modules/aws/network"

  primary_region = var.primary_region
  cidr_block     = var.cidr_block
  az_count       = var.az_count
}

module "database" {
  source = "./modules/aws/database"

  cidr_block        = var.cidr_block
  postgres_username = var.username
  postgres_dbname   = var.postgres_dbname

  vpc_id             = module.network.vpc_id
  private_subnet_ids = module.network.private_subnet_ids
}

module "storage" {
  source = "./modules/aws/storage"

  primary_region = var.primary_region
}

module "mq" {
  source = "./modules/aws/mq"

  cidr_block        = var.cidr_block
  rabbitmq_username = var.username

  vpc_id             = module.network.vpc_id
  private_subnet_ids = module.network.private_subnet_ids
}

module "memory" {
  source = "./modules/aws/memory"

  cidr_block = var.cidr_block

  vpc_id             = module.network.vpc_id
  private_subnet_ids = module.network.private_subnet_ids
}

module "eks" {
  source = "./modules/aws/eks"

  aws_account_id  = data.aws_caller_identity.current.account_id
  namespace       = var.namespace
  service_account = var.service_account_name
  primary_region  = var.primary_region
  cidr_block      = var.cidr_block

  vpc_id                = module.network.vpc_id
  private_subnet_ids    = module.network.private_subnet_ids
  s3_bucket_arn         = module.storage.s3_bucket_arn
  rabbitmq_arn          = module.mq.rabbitmq_arn
  rabbitmq_secret_arn   = module.mq.rabbitmq_secret_arn
  postgresql_secret_arn = module.database.postgresql_secret_arn

  # depends_on = [module.ecr]
}

module "ecr" {
  source = "./modules/aws/ecr"


  project_name   = var.project_name
  aws_account_id = data.aws_caller_identity.current.account_id
}

# module "iam" {
#   source = "./modules/aws/iam"

#   project_name      = var.project_name
#   admin_users       = var.admin_users
#   ecr_image_pushers = var.ecr_image_pushers
#   aws_region        = var.primary_region

#   aws_account_id       = data.aws_caller_identity.current.account_id
#   ecr_repositorie_arns = module.ecr.ecr_repositorie_arns
# }
