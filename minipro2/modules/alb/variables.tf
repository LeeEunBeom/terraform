# ----------------------------------------
# VPC ID
# ----------------------------------------
variable "vpc_id" {
  type = string
}

# ----------------------------------------
# Public Subnet IDs
# ----------------------------------------
variable "pub_subnet_ids" {
  type = list(string)
}

# ----------------------------------------
# ALB Security Group ID
# ----------------------------------------
variable "alb_sg_id" {
  type = string
}