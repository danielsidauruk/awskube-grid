output "ecr_repositorie_arns" {
  description = "ARN of each ECR repositories."
  value       = [for r in aws_ecr_repository.main : r.arn]
}
