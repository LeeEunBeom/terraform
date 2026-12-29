# ECR Repository Name
output "repository_name" {
  value = aws_ecr_repository.main.name
}

# ECR Repository URL
output "repository_url" {
  value = aws_ecr_repository.main.repository_url
}

# ECR Repository ARN
output "repository_arn" {
  value = aws_ecr_repository.main.arn
}

# ECR Registry ID
output "registry_id" {
  value = aws_ecr_repository.main.registry_id
}