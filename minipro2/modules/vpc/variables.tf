# VPC CIDR
variable "vpc_cidr" {
  type = string
}

# 
variable "az" {
  type = list(string)
}

# Public Subnet CIDR
variable "pub_cidr" {
  type = list(string)
}

# Private Subnet CIDR
variable "pri_cidr" {
  type = list(string)
}