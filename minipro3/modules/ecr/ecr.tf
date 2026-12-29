# ECR Repository
resource "aws_ecr_repository" "main" {
  name = "${var.project_name}/${var.ecr_repository_name}"

  image_tag_mutability = "IMMUTABLE"

  encryption_configuration {
    encryption_type = "AES256"
  }

  force_delete = false

  tags = {
    Name = "${var.project_name}-ecr"
  }
}