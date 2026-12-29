# ----------------------------------------
# Public Subnet IDs
# ----------------------------------------
variable "pub_subnet_ids" {
  type = list(string)
}

# ----------------------------------------
# WEB Security Group ID
# ----------------------------------------
variable "web_sg_id" {
  type = string
}

# ----------------------------------------
# Target Group ARN
# ----------------------------------------
variable "tg_arn" {
  type = string
}

# ----------------------------------------
# DB Endpoint
# ----------------------------------------
variable "db_endpoint" {
  type = string
}

# ----------------------------------------
# DB Secret ARN
# ----------------------------------------
variable "db_secret_arn" {
  type = string
}

# ----------------------------------------
# Database Name
# ----------------------------------------
variable "db_name" {
  type = string
}

# ----------------------------------------
# DB Port
# ----------------------------------------
variable "db_port" {
  type = number
}

# ----------------------------------------
# AWS Region
# ----------------------------------------
variable "aws_region" {
  type = string
}

# ----------------------------------------
# EC2 Instance Type
# ----------------------------------------
variable "instance_type" {
  type = string
}

# ----------------------------------------
# ASG Minimum Size
# ----------------------------------------
variable "min_size" {
  type = number
}

# ----------------------------------------
# ASG Maximum Size
# ----------------------------------------
variable "max_size" {
  type = number
}

# ----------------------------------------
# ASG Desired Capacity
# ----------------------------------------
variable "desired_capacity" {
  type = number
}

# ----------------------------------------
# ASG Target CPU Utilization
# ----------------------------------------
variable "cpu_target" {
  type = number
}