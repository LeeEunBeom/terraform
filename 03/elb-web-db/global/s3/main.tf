provider "aws" {
  region = "us-east-2"
}

# 1. S3 버킷 생성
resource "aws_s3_bucket" "myTFState" {
  bucket        = "mybuckey-leb-1234-1212"
  force_destroy = true
}

# 2. S3 버전 관리 활성화
resource "aws_s3_bucket_versioning" "enabled" {
  bucket = aws_s3_bucket.myTFState.id

  versioning_configuration {
    status = "Enabled"
  }
}

# 3. S3 서버 측 암호화
resource "aws_s3_bucket_server_side_encryption_configuration" "default" {
  bucket = aws_s3_bucket.myTFState.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# 4. S3 퍼블릭 액세스 차단
resource "aws_s3_bucket_public_access_block" "restricted_public_access" {
  bucket = aws_s3_bucket.myTFState.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# 5. DynamoDB 테이블 생성
resource "aws_dynamodb_table" "myTFLocks" {
  name         = "myTFLocks-table"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }
}