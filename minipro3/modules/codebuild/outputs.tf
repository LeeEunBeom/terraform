# CodeBuild Project Name
output "project_name" {
  value = aws_codebuild_project.main.name
}

# CodeBuild Project ARN
output "project_arn" {
  value = aws_codebuild_project.main.arn
}

# CodeBuild IAM Role ARN
output "role_arn" {
  value = aws_iam_role.codebuild.arn
}

# CodeBuild Log Group
output "log_group_name" {
  value = aws_cloudwatch_log_group.codebuild.name
}