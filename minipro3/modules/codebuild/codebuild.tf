# CodeBuild CloudWatch Log Group
resource "aws_cloudwatch_log_group" "codebuild" {
  name              = "/aws/codebuild/${var.project_name}-codebuild"
  retention_in_days = 7

  tags = {
    Name = "${var.project_name}-codebuild-log"
  }
}

# CodeBuild Project
resource "aws_codebuild_project" "main" {
  name          = "${var.project_name}-codebuild"
  description   = "Docker Build and ECR Push"
  build_timeout = 15
  service_role  = aws_iam_role.codebuild.arn

  # Source
  source {
    type      = "CODEPIPELINE"
    buildspec = "03/buildspec.yml"
  }

  # Artifact
  artifacts {
    type = "CODEPIPELINE"
  }

  # Build Environment
  environment {
    compute_type    = "BUILD_GENERAL1_SMALL"
    image           = "aws/codebuild/amazonlinux-x86_64-standard:6.0"
    type            = "LINUX_CONTAINER"
    privileged_mode = true

    environment_variable {
      name  = "REPOSITORY_URI"
      value = var.repository_url
    }

    environment_variable {
      name  = "CONTAINER_NAME"
      value = var.container_name
    }
  }

  # CloudWatch Logs
  logs_config {
    cloudwatch_logs {
      status      = "ENABLED"
      group_name  = aws_cloudwatch_log_group.codebuild.name
      stream_name = "build"
    }
  }

  depends_on = [
    aws_iam_role_policy.codebuild
  ]

  tags = {
    Name = "${var.project_name}-codebuild"
  }
}