# --- Data & Locals ---
data "aws_availability_zones" "main" {
  state = "available"
}

locals {
  az_names = slice(data.aws_availability_zones.main.names, 0, var.az_count)

  # Create a map for subnets: { "us-east-1a" = "10.0.x.x", ... }
  private_subnet_map = {
    for i, az_name in local.az_names : az_name => cidrsubnet(var.cidr_block, 3, i)
  }

  public_subnet_map = {
    for i, az_name in local.az_names : az_name => cidrsubnet(var.cidr_block, 3, i + var.az_count)
  }
}

# --- VPC ---
resource "aws_vpc" "main" {
  cidr_block           = var.cidr_block
  enable_dns_support   = true
  enable_dns_hostnames = true
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
}

# --- Subnets ---
resource "aws_subnet" "private" {
  for_each = local.private_subnet_map

  vpc_id            = aws_vpc.main.id
  availability_zone = each.key
  cidr_block        = each.value
}

resource "aws_subnet" "public" {
  for_each = local.public_subnet_map

  vpc_id                  = aws_vpc.main.id
  availability_zone       = each.key
  cidr_block              = each.value
  map_public_ip_on_launch = true
}

# --- NAT Gateways ---
resource "aws_eip" "nat" {
  for_each = aws_subnet.public
}

resource "aws_nat_gateway" "nat" {
  for_each = aws_subnet.public

  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = each.value.id
}

# --- Route Tables ---
resource "aws_route_table" "private" {
  for_each = aws_subnet.private

  vpc_id = aws_vpc.main.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat[each.key].id
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }
}

# --- Route Table Associations ---
resource "aws_route_table_association" "private" {
  for_each = aws_subnet.private

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private[each.key].id
}

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

# --- VPC Endpoint ---
resource "aws_security_group" "vpc_endpoint" {
  name        = "vpc-endpoint-sg"
  description = "Allow Access to VPC Endpoint"
  vpc_id      = aws_vpc.main.id
}

resource "aws_security_group_rule" "allow_eks_to_vpce" {
  type              = "ingress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  description       = "Allow EKS to access VPC Endpoint"
  security_group_id = aws_security_group.vpc_endpoint.id
  cidr_blocks       = [var.cidr_block]
}

locals {
  private_route_table_ids = [for route_table in aws_route_table.private : route_table.id]
  private_subnet_ids      = [for subnet in aws_subnet.private : subnet.id]
  interface_services = [
    "secretsmanager",
    "logs",
    "ecr.api",
    "ecr.dkr",
  ]
}

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.${var.primary_region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = local.private_route_table_ids
}

resource "aws_vpc_endpoint" "interface" {
  for_each = toset(local.interface_services)

  vpc_id              = aws_vpc.main.id
  service_name        = "com.amazonaws.${var.primary_region}.${each.value}"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids         = local.private_subnet_ids
  security_group_ids = [aws_security_group.vpc_endpoint.id]
}
