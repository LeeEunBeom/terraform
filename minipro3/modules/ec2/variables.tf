variable "project_name" {
  description = "Project Name"
  type        = string
}

variable "instance_type" {
  description = "EC2 Instance Type"
  type        = string
}

variable "volume_size" {
  description = "EC2 Root Volume Size"
  type        = number
}

variable "public_key_path" {
  description = "SSH Public Key Path"
  type        = string
}

variable "subnet_id" {
  description = "Public Subnet ID"
  type        = string
}

variable "security_group_id" {
  description = "EC2 Security Group ID"
  type        = string
}

variable "instance_profile_name" {
  description = "EC2 IAM Instance Profile Name"
  type        = string
}

variable "ami_id" {
  description = "EC2 AMI ID"
  type        = string
}