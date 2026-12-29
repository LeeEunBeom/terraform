# ----------------------------------------
# Private Subnet IDs
# ----------------------------------------
variable "pri_subnet_ids" {
  type = list(string)
}

# ----------------------------------------
# DB Security Group ID
# ----------------------------------------
variable "db_sg_id" {
  type = string
}

# ----------------------------------------
# Availability Zones
# ----------------------------------------
variable "az" {
  type = list(string)
}

# ----------------------------------------
# DB Engine
# ----------------------------------------
variable "db_engine" {
  type = string
}

# ----------------------------------------
# DB Engine Version
# ----------------------------------------
variable "db_engine_version" {
  type = string
}

# ----------------------------------------
# DB Instance Class
# ----------------------------------------
variable "db_instance_class" {
  type = string
}

# ----------------------------------------
# Database Name
# ----------------------------------------
variable "db_name" {
  type = string
}

# ----------------------------------------
# DB Master Username
# ----------------------------------------
variable "db_username" {
  type = string
}

# ----------------------------------------
# DB Port
# ----------------------------------------
variable "db_port" {
  type = number
}