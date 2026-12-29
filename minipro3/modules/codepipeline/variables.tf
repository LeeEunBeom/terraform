variable "project_name" {
  description = "Project Name"
  type        = string
}

variable "github_owner" {
  description = "GitHub Owner"
  type        = string
}

variable "github_repository" {
  description = "GitHub Repository"
  type        = string
}

variable "github_branch" {
  description = "GitHub Branch"
  type        = string
}

variable "connection_arn" {
  description = "GitHub Connection ARN"
  type        = string
}

variable "artifact_bucket_name" {
  description = "S3 Artifact Bucket Name"
  type        = string
}

variable "artifact_bucket_arn" {
  description = "S3 Artifact Bucket ARN"
  type        = string
}

variable "codebuild_project_name" {
  description = "CodeBuild Project Name"
  type        = string
}

variable "codebuild_project_arn" {
  description = "CodeBuild Project ARN"
  type        = string
}

variable "ecs_cluster_name" {
  description = "ECS Cluster Name"
  type        = string
}

variable "ecs_service_name" {
  description = "ECS Service Name"
  type        = string
}

variable "ecs_service_arn" {
  description = "ECS Service ARN"
  type        = string
}

variable "task_definition_arn" {
  description = "ECS Task Definition ARN"
  type        = string
}

variable "execution_role_arn" {
  description = "ECS Task Execution Role ARN"
  type        = string
}