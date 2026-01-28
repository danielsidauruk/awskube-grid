locals {
  repositories = toset(["main", "consumer"])
}

resource "aws_ecr_repository" "main" {
  for_each = local.repositories

  name                 = "${var.project_name}-ecr-${each.value}"
  image_tag_mutability = "MUTABLE"
  force_delete         = true
}

resource "aws_ecr_lifecycle_policy" "main" {
  for_each   = aws_ecr_repository.main
  repository = each.value.name

  policy = jsonencode({
    rules = [{
      rulePriority = 1,
      description  = "Expire untagged images older than 30 days"
      selection = {
        tagStatus   = "untagged"
        countType   = "sinceImagePushed"
        countUnit   = "days"
        countNumber = 30
      }
      action = {
        type = "expire"
      }
    }]
  })
}

# data "aws_iam_policy_document" "ecr_image_pusher_assume_role" {
#   version = "2012-10-17"

#   statement {
#     effect = "Allow"
#     principals {
#       type        = "AWS"
#       identifiers = ["arn:aws:iam::${var.aws_account_id}:user/${var.ecr_image_pusher}"]
#     }
#     actions = ["sts:AssumeRole"]
#   }
# }

# data "aws_iam_policy_document" "ecr_image_pusher" {
#   version = "2012-10-17"

#   statement {
#     effect = "Allow"
#     actions = [
#       "ecr:GetDownloadUrlForLayer",
#       "ecr:BatchGetImage",
#       "ecr:BatchCheckLayerAvailability",
#       "ecr:PutImage",
#       "ecr:InitiateLayerUpload",
#       "ecr:UploadLayerPart",
#       "ecr:CompleteLayerUpload"
#     ]
#     resources = [for r in aws_ecr_repository.main : r.arn]
#   }

#   statement {
#     effect    = "Allow"
#     actions   = ["ssm:GetParameter"]
#     resources = ["arn:aws:ssm:*:${var.aws_account_id}:parameter/*"]
#   }
# }

# resource "aws_iam_role" "ecr_image_pusher" {
#   name               = "ecr-image-pusher"
#   assume_role_policy = data.aws_iam_policy_document.ecr_image_pusher_assume_role.json
# }

# resource "aws_iam_policy" "ecr_image_pusher" {
#   name   = "ecr-image-pusher"
#   policy = data.aws_iam_policy_document.ecr_image_pusher.json
# }

# resource "aws_iam_role_policy_attachment" "ecr_image" {
#   policy_arn = aws_iam_policy.ecr_image_pusher.arn
#   role       = aws_iam_role.ecr_image_pusher.name
# }
