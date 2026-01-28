# --- IAM Groups & Membership ---
resource "aws_iam_group" "admin" {
  name = "admin-group"
}

resource "aws_iam_group_membership" "admin" {
  name  = "admin-membership"
  users = var.admin_users
  group = aws_iam_group.admin.name
}

# --- Admin Console Policy Document ---
data "aws_iam_policy_document" "admin_access" {
  # Combined all service-level permissions into cleaner blocks
  statement {
    sid    = "FullAccessServices"
    effect = "Allow"
    actions = [
      "eks:*", "elasticache:*", "s3:*", "s3-object-lambda:*",
      "rds:*", "cloudwatch:*", "logs:*", "events:*",
      "ecr:*", "ecr-public:*", "elasticloadbalancing:*",
      "acm:*", "waf-regional:*", "wafv2:*", "shield:*",
      "ec2:*", "directconnect:*", "vpc-lattice:*", "network-firewall:*",
      "kms:*"
    ]
    resources = ["*"]
  }

  statement {
    sid       = "SSMParameters"
    effect    = "Allow"
    actions   = ["ssm:GetParameter", "ssm:GetParameters", "ssm:GetParametersByPath"]
    resources = ["arn:aws:ssm:*:${var.aws_account_id}:parameter/*"]
  }

  statement {
    sid    = "IAMandSecurityDiscovery"
    effect = "Allow"
    actions = [
      "iam:ListRoles", "iam:GetRole", "iam:PassRole",
      "iam:ListPolicies", "iam:GetPolicy", "iam:GetPolicyVersion",
      "iam:CreateServiceLinkedRole", "iam:DeleteServiceLinkedRole"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "admin_access" {
  name   = "admin-policy"
  policy = data.aws_iam_policy_document.admin_access.json
}

resource "aws_iam_group_policy_attachment" "admin_attach" {
  group      = aws_iam_group.admin.name
  policy_arn = aws_iam_policy.admin_access.arn
}

# --- ECR Image Pusher Role ---
resource "aws_iam_role" "ecr_image_pusher" {
  name = "ecr-pusher-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        # AWS = [for user in var.ecr_image_pushers : "arn:aws:iam::${var.aws_account_id}:user/${user}"]
      }
    }]
  })
}

resource "aws_iam_role_policy" "ecr_image_pusher" {
  name = "EcrPushPermissions"
  role = aws_iam_role.ecr_image_pusher.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid = "EcrAccess"
        Action = [
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "ecr:BatchCheckLayerAvailability",
          "ecr:PutImage",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload"
        ]
        Effect   = "Allow"
        Resource = var.ecr_repositorie_arns
      },
      {
        Sid      = "SsmAccess"
        Action   = ["ssm:GetParameter"]
        Effect   = "Allow"
        Resource = ["arn:aws:ssm:*:${var.aws_account_id}:parameter/*"]
      }
    ]
  })
}