# CodePipeline IAM Role
resource "aws_iam_role" "codepipeline" {
  name = "${var.project_name}-codepipeline-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "codepipeline.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-codepipeline-role"
  }
}

# CodePipeline IAM Policy
resource "aws_iam_role_policy" "codepipeline" {
  name = "${var.project_name}-codepipeline-policy"
  role = aws_iam_role.codepipeline.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [

      # GitHub CodeConnections
      {
        Effect = "Allow"

        Action = [
          "codeconnections:UseConnection",
          "codestar-connections:UseConnection"
        ]

        Resource = var.connection_arn
      },

      # S3 Bucket Access
      {
        Effect = "Allow"

        Action = [
          "s3:GetBucketVersioning",
          "s3:GetBucketLocation",
          "s3:GetBucketAcl"
        ]

        Resource = var.artifact_bucket_arn
      },

      # S3 Artifact Access
      {
        Effect = "Allow"

        Action = [
          "s3:GetObject",
          "s3:GetObjectVersion",
          "s3:PutObject"
        ]

        Resource = "${var.artifact_bucket_arn}/*"
      },

      # CodeBuild Access
      {
        Effect = "Allow"

        Action = [
          "codebuild:StartBuild",
          "codebuild:BatchGetBuilds"
        ]

        Resource = var.codebuild_project_arn
      },

      # ECS Task Definition
      {
        Effect = "Allow"

        Action = [
          "ecs:DescribeTaskDefinition",
          "ecs:RegisterTaskDefinition"
        ]

        Resource = "*"
      },

      # ECS Service Update
      {
        Effect = "Allow"

        Action = [
          "ecs:DescribeServices",
          "ecs:UpdateService"
        ]

        Resource = var.ecs_service_arn
      },

      # ECS Task Definition Tag
      {
        Effect = "Allow"

        Action = [
          "ecs:TagResource"
        ]

        Resource = replace(
          var.task_definition_arn,
          "/:[0-9]+$/",
          ":*"
        )

        Condition = {
          StringEquals = {
            "ecs:CreateAction" = "RegisterTaskDefinition"
          }
        }
      },

      # IAM PassRole
      {
        Effect = "Allow"

        Action = [
          "iam:PassRole"
        ]

        Resource = var.execution_role_arn

        Condition = {
          StringEquals = {
            "iam:PassedToService" = [
              "ecs.amazonaws.com",
              "ecs-tasks.amazonaws.com"
            ]
          }
        }
      }
    ]
  })
}