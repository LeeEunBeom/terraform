# AWS 리전
variable "aws_region" {
  description = "AWS Region"
  type        = string
  default     = "ap-northeast-2"
}

# 프로젝트 이름
variable "project_name" {
  description = "Project Name"
  type        = string
  default     = "minipro3"
}

# VPC CIDR
variable "vpc_cidr" {
  description = "VPC CIDR Block"
  type        = string
  default     = "10.20.0.0/16"
}

# 퍼블릭 서브넷 CIDR
variable "public_subnet_cidrs" {
  description = "Public Subnet CIDR Blocks"
  type        = list(string)
  default     = ["10.20.1.0/24", "10.20.2.0/24"]
}

# 가용 영역
variable "availability_zones" {
  description = "Availability Zones"
  type        = list(string)
  default     = ["ap-northeast-2a", "ap-northeast-2c"]
}

# 관리자 공인 IP
variable "my_ip" {
  description = "My Public IP Address"
  type        = string
}

# EC2 Instance Type
variable "instance_type" {
  description = "EC2 Instance Type"
  type        = string
  default     = "t3.micro"
}

# EC2 Root Volume Size
variable "volume_size" {
  description = "EC2 Root Volume Size"
  type        = number
  default     = 16
}

# SSH Public Key Path
variable "public_key_path" {
  description = "SSH Public Key Path"
  type        = string
  default     = "~/.ssh/minipro3-key.pub"
}

# ECR Repository Name
variable "ecr_repository_name" {
  description = "ECR Repository Name"
  type        = string
  default     = "myecr"
}

# ECS Container Name
variable "container_name" {
  description = "ECS Container Name"
  type        = string
  default     = "myweb"
}

# ECS Container Port
variable "container_port" {
  description = "ECS Container Port"
  type        = number
  default     = 80
}

# ECS CPU
variable "ecs_cpu" {
  description = "ECS Task CPU"
  type        = number
  default     = 256
}

# ECS Memory
variable "ecs_memory" {
  description = "ECS Task Memory"
  type        = number
  default     = 512
}

# ECS Desired Count
variable "ecs_desired_count" {
  description = "ECS Desired Task Count"
  type        = number
  default     = 1
}

# ECR Image Tag
variable "image_tag" {
  description = "Initial ECR Image Tag"
  type        = string
  default     = "initial"
}

# ECS Service 생성 여부
variable "enable_ecs_service" {
  description = "Enable ECS Service"
  type        = bool
  default     = false
}

# GitHub Repository Name
variable "github_repository" {
  description = "GitHub Repository Name"
  type        = string
  default     = "terraform"
}

# GitHub Branch
variable "github_branch" {
  description = "GitHub Branch Name"
  type        = string
  default     = "main"
}

# GitHub Owner
variable "github_owner" {
  description = "GitHub Account Name"
  type        = string
  default     = ""
}

# EC2 AMI ID
variable "ami_id" {
  description = "Amazon Linux 2023 AMI ID"
  type        = string
}