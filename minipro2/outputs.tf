# ----------------------------------------
# VPC ID
# ----------------------------------------
output "vpc_id" {
  value = module.vpc.vpc_id
}

# ----------------------------------------
# Public Subnet IDs
# ----------------------------------------
output "pub_subnet_ids" {
  value = module.vpc.pub_subnet_ids
}

# ----------------------------------------
# Private Subnet IDs
# ----------------------------------------
output "pri_subnet_ids" {
  value = module.vpc.pri_subnet_ids
}

# ----------------------------------------
# ALB Security Group ID
# ----------------------------------------
output "alb_sg_id" {
  value = module.sg.alb_sg_id
}

# ----------------------------------------
# WEB Security Group ID
# ----------------------------------------
output "web_sg_id" {
  value = module.sg.web_sg_id
}

# ----------------------------------------
# DB Security Group ID
# ----------------------------------------
output "db_sg_id" {
  value = module.sg.db_sg_id
}

# ----------------------------------------
# ALB ARN
# ----------------------------------------
output "alb_arn" {
  value = module.alb.alb_arn
}

# ----------------------------------------
# ALB DNS Name
# ----------------------------------------
output "alb_dns_name" {
  value = module.alb.alb_dns_name
}

# ----------------------------------------
# ALB Web URL
# ----------------------------------------
output "alb_web_url" {
  value = "http://${module.alb.alb_dns_name}"
}

# ----------------------------------------
# Target Group ARN
# ----------------------------------------
output "tg_arn" {
  value = module.alb.tg_arn
}

# ----------------------------------------
# DB Cluster ID
# ----------------------------------------
output "db_cluster_id" {
  value = module.db.db_cluster_id
}

# ----------------------------------------
# DB Writer Endpoint
# ----------------------------------------
output "db_endpoint" {
  value = module.db.db_endpoint
}

# ----------------------------------------
# DB Reader Endpoint
# ----------------------------------------
output "db_reader_endpoint" {
  value = module.db.db_reader_endpoint
}

# ----------------------------------------
# DB Port
# ----------------------------------------
output "db_port" {
  value = module.db.db_port
}

# ----------------------------------------
# Auto Scaling Group Name
# ----------------------------------------
output "asg_name" {
  value = module.asg.asg_name
}

# ----------------------------------------
# Auto Scaling Group ARN
# ----------------------------------------
output "asg_arn" {
  value = module.asg.asg_arn
}

# ----------------------------------------
# Launch Template ID
# ----------------------------------------
output "launch_template_id" {
  value = module.asg.launch_template_id
}

# ----------------------------------------
# Launch Template Version
# ----------------------------------------
output "launch_template_version" {
  value = module.asg.launch_template_version
}

# ----------------------------------------
# Scaling Policy ARN
# ----------------------------------------
output "scaling_policy_arn" {
  value = module.asg.scaling_policy_arn
}