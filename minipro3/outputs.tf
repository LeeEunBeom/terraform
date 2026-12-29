# VPC ID
output "vpc_id" {
  value = module.vpc.vpc_id
}

# Public Subnet IDs
output "public_subnet_ids" {
  value = module.vpc.public_subnet_ids
}

# Internet Gateway ID
output "igw_id" {
  value = module.vpc.igw_id
}

# Public Route Table ID
output "public_route_table_id" {
  value = module.vpc.public_route_table_id
}

# EC2 Build Security Group ID
output "build_sg_id" {
  value = module.sg.build_sg_id
}

# ALB Security Group ID
output "alb_sg_id" {
  value = module.sg.alb_sg_id
}

# ECS Task Security Group ID
output "task_sg_id" {
  value = module.sg.task_sg_id
}

# EC2 Build Role ARN
output "ec2_build_role_arn" {
  value = module.iam.ec2_build_role_arn
}

# EC2 Instance Profile Name
output "ec2_instance_profile_name" {
  value = module.iam.ec2_instance_profile_name
}

# ECS Execution Role ARN
output "ecs_execution_role_arn" {
  value = module.iam.ecs_execution_role_arn
}

# EC2 Instance ID
output "ec2_instance_id" {
  value = module.ec2.instance_id
}

# EC2 Public IP
output "ec2_public_ip" {
  value = module.ec2.public_ip
}

# EC2 Private IP
output "ec2_private_ip" {
  value = module.ec2.private_ip
}

# EC2 Public DNS
output "ec2_public_dns" {
  value = module.ec2.public_dns
}

# EC2 SSH 접속 명령어
output "ec2_ssh_command" {
  value = "ssh -i ~/.ssh/minipro3-key ec2-user@${module.ec2.public_ip}"
}

# ECR Repository Name
output "ecr_repository_name" {
  value = module.ecr.repository_name
}

# ECR Repository URL
output "ecr_repository_url" {
  value = module.ecr.repository_url
}

# ECR Repository ARN
output "ecr_repository_arn" {
  value = module.ecr.repository_arn
}

# ECR Registry ID
output "ecr_registry_id" {
  value = module.ecr.registry_id
}

# ALB DNS Name
output "alb_dns_name" {
  value = module.alb.alb_dns_name
}

# ALB Web URL
output "alb_web_url" {
  value = "http://${module.alb.alb_dns_name}"
}

# ALB Target Group ARN
output "target_group_arn" {
  value = module.alb.target_group_arn
}

# ALB Listener ARN
output "alb_listener_arn" {
  value = module.alb.listener_arn
}

# ECS Cluster Name
output "ecs_cluster_name" {
  value = module.ecs.cluster_name
}

# ECS Cluster ARN
output "ecs_cluster_arn" {
  value = module.ecs.cluster_arn
}

# ECS Task Definition ARN
output "ecs_task_definition_arn" {
  value = module.ecs.task_definition_arn
}

# ECS Service Name
output "ecs_service_name" {
  value = module.ecs.service_name
}

# ECS Service 생성 여부
output "ecs_service_enabled" {
  value = var.enable_ecs_service
}

# CloudWatch Log Group
output "ecs_log_group_name" {
  value = module.ecs.log_group_name
}

# GitHub Connection ARN
output "github_connection_arn" {
  value = module.codeconnections.connection_arn
}

# GitHub Connection Name
output "github_connection_name" {
  value = module.codeconnections.connection_name
}

# GitHub Connection Status
output "github_connection_status" {
  value = module.codeconnections.connection_status
}

# S3 Artifact Bucket Name
output "artifact_bucket_name" {
  value = module.s3.bucket_name
}

# S3 Artifact Bucket ARN
output "artifact_bucket_arn" {
  value = module.s3.bucket_arn
}

# CodeBuild Project Name
output "codebuild_project_name" {
  value = module.codebuild.project_name
}

# CodeBuild Project ARN
output "codebuild_project_arn" {
  value = module.codebuild.project_arn
}

# CodeBuild IAM Role ARN
output "codebuild_role_arn" {
  value = module.codebuild.role_arn
}

# CodeBuild Log Group
output "codebuild_log_group" {
  value = module.codebuild.log_group_name
}

# CodePipeline Name
output "codepipeline_name" {
  value = try(module.codepipeline[0].pipeline_name, null)
}

# CodePipeline ARN
output "codepipeline_arn" {
  value = try(module.codepipeline[0].pipeline_arn, null)
}

# CodePipeline IAM Role ARN
output "codepipeline_role_arn" {
  value = try(module.codepipeline[0].role_arn, null)
}