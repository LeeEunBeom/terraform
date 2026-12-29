# AWS Region
variable "aws_region" {
  default = "ap-northeast-2"
}

# VPC CIDR
variable "vpc_cidr" {
  default = "10.0.0.0/16"
}

# 
variable "az" {
  default = ["ap-northeast-2a", "ap-northeast-2c"]
}

# Public Subnet CIDR
variable "pub_cidr" {
  default = ["10.0.1.0/24", "10.0.2.0/24"]
}

# Private Subnet CIDR
variable "pri_cidr" {
  default = ["10.0.11.0/24", "10.0.12.0/24"]
}

# ----------------------------------------
# DB Engine
# ----------------------------------------
variable "db_engine" {
  type    = string
  default = "aurora-mysql"
}

# ----------------------------------------
# DB Engine Version
# ----------------------------------------
variable "db_engine_version" {
  type    = string
  default = "8.0.mysql_aurora.3.10.3"
}

# ----------------------------------------
# DB Instance Class
# ----------------------------------------
variable "db_instance_class" {
  type    = string
  default = "db.t4g.medium"
}

# ----------------------------------------
# Database Name
# ----------------------------------------
variable "db_name" {
  type    = string
  default = "miniprodb"
}

# ----------------------------------------
# DB Master Username
# ----------------------------------------
variable "db_username" {
  type    = string
  default = "admin"
}

# ----------------------------------------
# DB Port
# ----------------------------------------
variable "db_port" {
  type    = number
  default = 3306
}

# ----------------------------------------
# EC2 Instance Type
# ----------------------------------------
variable "instance_type" {
  type    = string
  default = "t3.micro"
}

# ----------------------------------------
# ASG Minimum Size
# ----------------------------------------
variable "min_size" {
  type    = number
  default = 2
}

# ----------------------------------------
# ASG Maximum Size
# ----------------------------------------
variable "max_size" {
  type    = number
  default = 4
}

# ----------------------------------------
# ASG Desired Capacity
# ----------------------------------------
variable "desired_capacity" {
  type    = number
  default = 2
}

# ----------------------------------------
# ASG Target CPU Utilization
# ----------------------------------------
variable "cpu_target" {
  type    = number
  default = 50
}