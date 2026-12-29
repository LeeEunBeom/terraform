variable "project_name" {
  description = "Project Name"
  type        = string
}

variable "repository_arn" {
  description = "ECR Repository ARN"
  type        = string
}

variable "repository_url" {
  description = "ECR Repository URL"
  type        = string
}

variable "artifact_bucket_arn" {
  description = "S3 Artifact Bucket ARN"
  type        = string
}

variable "container_name" {
  description = "ECS Container Name"
  type        = string
}