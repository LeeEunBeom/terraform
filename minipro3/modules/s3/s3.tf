# CodePipeline Artifact Bucket
resource "aws_s3_bucket" "artifact" {
  bucket_prefix = "${var.project_name}-artifacts-"

  force_destroy = false

  tags = {
    Name = "${var.project_name}-artifacts"
  }
}

# S3 Block Public Access
resource "aws_s3_bucket_public_access_block" "artifact" {
  bucket = aws_s3_bucket.artifact.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# S3 Server Side Encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "artifact" {
  bucket = aws_s3_bucket.artifact.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}