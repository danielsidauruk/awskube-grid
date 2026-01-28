# # --- EKS Cluster ---
# resource "aws_eks_cluster" "main" {
#   name     = "eks-cluster"
#   role_arn = aws_iam_role.container_cluster.arn

#   vpc_config {
#     security_group_ids = [
#       aws_security_group.cluster.id,
#       aws_security_group.cluster_nodes.id
#     ]

#     subnet_ids              = var.private_subnet_ids
#     endpoint_private_access = true
#     endpoint_public_access  = true
#   }

#   depends_on = [
#     aws_iam_role_policy_attachment.eks_cluster_policy,
#     aws_iam_role_policy_attachment.eks_vpc_controller_policy,
#     # aws_cloudwatch_log_group.container_cluster
#   ]
# }

# # --- EKS Node Group ---
# resource "aws_eks_node_group" "main" {
#   node_group_name = "eks-nodegroup"
#   cluster_name    = aws_eks_cluster.main.name
#   node_role_arn   = aws_iam_role.container_node_group.arn
#   subnet_ids      = var.private_subnet_ids

#   scaling_config {
#     desired_size = 3
#     min_size     = 1
#     max_size     = 4
#   }

#   update_config {
#     max_unavailable = 1
#   }

#   ami_type       = "AL2023_x86_64_STANDARD"
#   instance_types = ["t3.medium"]

#   depends_on = [
#     aws_iam_role_policy_attachment.eks_worker_node_policy,
#     aws_iam_role_policy_attachment.eks_cni_policy,
#     aws_iam_role_policy_attachment.eks_ecr_policy,
#   ]
# }

# # --- EKS Cluster Security Group ---
# resource "aws_security_group" "cluster" {
#   name        = "cluster"
#   description = "Allow access to Cluster"
#   vpc_id      = var.vpc_id

#   egress {
#     from_port = 0
#     to_port   = 0

#     protocol    = "-1"
#     cidr_blocks = [var.cidr_block]
#   }
# }

# resource "aws_security_group_rule" "cluster_ingress_https" {
#   security_group_id = aws_security_group.cluster.id
#   type              = "ingress"
#   cidr_blocks       = [var.cidr_block]
#   from_port         = 443
#   to_port           = 443
#   description       = "Cluster Ingress HTTPs"
#   protocol          = "tcp"
# }

# resource "aws_security_group_rule" "nodeport_cluster_tcp" {
#   security_group_id = aws_security_group.cluster.id
#   type              = "ingress"
#   cidr_blocks       = [var.cidr_block]
#   from_port         = 30000
#   to_port           = 32768
#   description       = "Nodeport Cluster Ingress tcp"
#   protocol          = "tcp"
# }

# resource "aws_security_group_rule" "nodeport_cluster_udp" {
#   security_group_id = aws_security_group.cluster.id
#   type              = "ingress"
#   cidr_blocks       = [var.cidr_block]
#   from_port         = 30000
#   to_port           = 32768
#   description       = "Nodeport Cluster udp"
#   protocol          = "udp"
# }

# # --- EKS Node Security Group ---
# resource "aws_security_group" "cluster_nodes" {
#   name        = "cluster-nodes"
#   description = "Allow access to Cluster Nodes"
#   vpc_id      = var.vpc_id

#   egress {
#     from_port = 0
#     to_port   = 0

#     protocol    = "-1"
#     cidr_blocks = [var.cidr_block]
#   }
# }

# resource "aws_security_group_rule" "nodeport_tcp" {
#   security_group_id = aws_security_group.cluster_nodes.id
#   type              = "ingress"
#   cidr_blocks       = [var.cidr_block]
#   from_port         = 30000
#   to_port           = 32768
#   description       = "Nodeport tcp"
#   protocol          = "tcp"
# }

# # --- EKS Cluster IAM Role ---
# data "aws_iam_policy_document" "container_cluster_assume_role" {
#   statement {
#     effect = "Allow"

#     principals {
#       type        = "Service"
#       identifiers = ["eks.amazonaws.com"]
#     }

#     actions = ["sts:AssumeRole"]
#   }
# }

# resource "aws_iam_role" "container_cluster" {
#   name               = "cluster-role"
#   assume_role_policy = data.aws_iam_policy_document.container_cluster_assume_role.json
# }

# resource "aws_iam_role_policy_attachment" "eks_cluster_policy" {
#   policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
#   role       = aws_iam_role.container_cluster.name
# }

# resource "aws_iam_role_policy_attachment" "eks_vpc_controller_policy" {
#   policy_arn = "arn:aws:iam::aws:policy/AmazonEKSVPCResourceController"
#   role       = aws_iam_role.container_cluster.name
# }

# # --- EKS Node Group IAM Role ---
# data "aws_iam_policy_document" "container_node_group" {

#   statement {
#     sid     = "EKSNodeAssumeRole"
#     actions = ["sts:AssumeRole"]

#     principals {
#       type        = "Service"
#       identifiers = ["ec2.amazonaws.com"]
#     }
#   }
# }

# resource "aws_iam_role" "container_node_group" {
#   name               = "nodegroup-role"
#   assume_role_policy = data.aws_iam_policy_document.container_node_group.json
# }

# # EKS Worker Node
# resource "aws_iam_role_policy_attachment" "eks_worker_node_policy" {
#   policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
#   role       = aws_iam_role.container_node_group.name
# }

# # CNI
# resource "aws_iam_role_policy_attachment" "eks_cni_policy" {
#   policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
#   role       = aws_iam_role.container_node_group.name
# }

# # ECR
# resource "aws_iam_role_policy_attachment" "eks_ecr_policy" {
#   policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
#   role       = aws_iam_role.container_node_group.name
# }

# # CloudWatch
# resource "aws_iam_role_policy_attachment" "cloudwatch" {
#   policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
#   role       = aws_iam_role.container_node_group.name
# }

# # ALB
# resource "aws_iam_role_policy_attachment" "alb" {
#   policy_arn = aws_iam_policy.alb_controller.arn
#   role       = aws_iam_role.container_node_group.name
# }

# # --- AWS Load Balancer Controller IAM ---
# data "aws_iam_policy_document" "alb_assume_role" {
#   statement {
#     effect = "Allow"

#     principals {
#       type        = "Service"
#       identifiers = ["ec2.amazonaws.com"]
#     }

#     actions = ["sts:AssumeRole"]
#   }
# }

# resource "aws_iam_role" "alb_controller" {
#   name               = "aws-load-balancer-controller-role"
#   assume_role_policy = data.aws_iam_policy_document.alb_assume_role.json
# }

# resource "aws_iam_policy" "alb_controller" {
#   name        = "AWSLoadBalancerControllerIAMPolicy"
#   description = "Policy for the AWS Load Balancer Controller"
#   policy      = file("${path.module}/files/alb-controller-policy.json")
# }

# resource "aws_iam_role_policy_attachment" "alb_controller" {
#   role       = aws_iam_role.alb_controller.name
#   policy_arn = aws_iam_policy.alb_controller.arn
# }

# # --- EKS OIDC and Workload Identity IAM ---
# data "tls_certificate" "container_cluster_oidc" {
#   url = aws_eks_cluster.main.identity[0].oidc[0].issuer
# }

# resource "aws_iam_openid_connect_provider" "container_cluster_oidc" {
#   client_id_list  = ["sts.amazonaws.com"]
#   thumbprint_list = [data.tls_certificate.container_cluster_oidc.certificates[0].sha1_fingerprint]
#   url             = data.tls_certificate.container_cluster_oidc.url
# }

# data "aws_iam_policy_document" "workload_identity_assume_role_policy" {
#   statement {
#     actions = ["sts:AssumeRoleWithWebIdentity"]
#     effect  = "Allow"

#     condition {
#       test     = "StringEquals"
#       variable = "${replace(aws_iam_openid_connect_provider.container_cluster_oidc.url, "https://", "")}:sub"
#       values   = ["system:serviceaccount:${var.namespace}:${var.service_account_name}"]
#     }

#     principals {
#       identifiers = [aws_iam_openid_connect_provider.container_cluster_oidc.arn]
#       type        = "Federated"
#     }
#   }
# }

# resource "aws_iam_role" "workload_identity" {
#   name               = "workload-identity"
#   assume_role_policy = data.aws_iam_policy_document.workload_identity_assume_role_policy.json
# }

# data "aws_iam_policy_document" "workload_identity_policy" {
#   statement {
#     effect = "Allow"
#     actions = [
#       "secretsmanager:GetSecretValue",
#       "secretsmanager:DescribeSecret",
#     ]

#     resources = [
#       "arn:aws:secretsmanager:${var.primary_region}:${var.aws_account_id}:secret:*",
#     ]
#   }

#   statement {
#     effect = "Allow"
#     actions = [
#       "s3:ListBucket",
#       "s3:PutObject",
#       "s3:GetObject",
#       "s3:DeleteObject",
#     ]
#     resources = [var.s3_bucket_arn]
#   }

#   statement {
#     effect = "Allow"
#     actions = [
#       "mq:Connect",
#       "mq:Receive",
#       "mq:Send"
#     ]
#     resources = [
#       var.rabbitmq_arn
#     ]
#   }
# }

# resource "aws_iam_policy" "workload_identity" {
#   name        = "workload-identity"
#   description = "Policy for Workload Identity"
#   policy      = data.aws_iam_policy_document.workload_identity_policy.json
# }

# resource "aws_iam_role_policy_attachment" "workload_identity_policy" {
#   role       = aws_iam_role.workload_identity.name
#   policy_arn = aws_iam_policy.workload_identity.arn
# }

# # --- EKS Connector IAM Role ---
# data "aws_iam_policy_document" "eks_connector_assume_role_policy" {
#   version = "2012-10-17"

#   statement {
#     effect = "Allow"
#     principals {
#       type        = "Service"
#       identifiers = ["ssm.amazonaws.com"]
#     }
#     actions = ["sts:AssumeRole"]
#   }
# }

# resource "aws_iam_role" "eks_connector" {
#   name               = "AmazonEKSConnectorAgentRole"
#   assume_role_policy = data.aws_iam_policy_document.eks_connector_assume_role_policy.json
# }

# data "aws_iam_policy_document" "eks_connector" {
#   version = "2012-10-17"

#   statement {
#     sid       = "SsmControlChannel"
#     effect    = "Allow"
#     actions   = ["ssmmessages:CreateControlChannel"]
#     resources = ["arn:aws:eks:*:*:cluster/*"]
#   }

#   statement {
#     sid    = "ssmDataplaneOperations"
#     effect = "Allow"
#     actions = [
#       "ssmmessages:CreateDataChannel",
#       "ssmmessages:OpenDataChannel",
#       "ssmmessages:OpenControlChannel"
#     ]
#     resources = ["*"]
#   }
# }

# resource "aws_iam_policy" "eks_connector" {
#   name   = "AmazonEKSConnectorAgentPolicy"
#   policy = data.aws_iam_policy_document.eks_connector.json
# }

# resource "aws_iam_role_policy_attachment" "eks_connector" {
#   role       = aws_iam_role.eks_connector.name
#   policy_arn = aws_iam_policy.eks_connector.arn
# }

# # --- EKS CloudWatch Log Group ---
# # resource "aws_cloudwatch_log_group" "container_cluster" {
# #   name              = "/aws/eks/${local.cluster_name}/cluster"
# #   retention_in_days = 7

# #   tags = {
# #     Name        = "${var.project_name}-${var.environment_name}-cloudwatch"
# #     application = var.project_name
# #     environment = var.environment_name
# #   }
# # }
