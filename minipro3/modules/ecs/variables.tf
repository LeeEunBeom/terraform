variable "project_name" {
  description = "Project Name"
  type        = string
}

variable "aws_region" {
  description = "AWS Region"
  type        = string
}

variable "container_name" {
  description = "Container Name"
  type        = string
}

variable "container_port" {
  description = "Container Port"
  type        = number
}

variable "ecs_cpu" {
  description = "ECS Task CPU"
  type        = number
}

variable "ecs_memory" {
  description = "ECS Task Memory"
  type        = number
}

variable "ecs_desired_count" {
  description = "ECS Desired Task Count"
  type        = number
}

variable "image_tag" {
  description = "ECR Image Tag"
  type        = string
}

variable "repository_url" {
  description = "ECR Repository URL"
  type        = string
}

variable "execution_role_arn" {
  description = "ECS Task Execution Role ARN"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public Subnet IDs"
  type        = list(string)
}

variable "task_sg_id" {
  description = "ECS Task Security Group ID"
  type        = string
}

variable "target_group_arn" {
  description = "ALB Target Group ARN"
  type        = string
}

variable "enable_ecs_service" {
  description = "Enable ECS Service"
  type        = bool
}