# CodePipeline Name
output "pipeline_name" {
  value = aws_codepipeline.main.name
}

# CodePipeline ARN
output "pipeline_arn" {
  value = aws_codepipeline.main.arn
}

# CodePipeline IAM Role ARN
output "role_arn" {
  value = aws_iam_role.codepipeline.arn
}