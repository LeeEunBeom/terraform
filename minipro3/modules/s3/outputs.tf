# S3 Bucket Name
output "bucket_name" {
  value = aws_s3_bucket.artifact.bucket
}

# S3 Bucket ARN
output "bucket_arn" {
  value = aws_s3_bucket.artifact.arn
}

# S3 Bucket ID
output "bucket_id" {
  value = aws_s3_bucket.artifact.id
}