# VPC Module
module "vpc" {
  source = "./modules/vpc"

  project_name        = var.project_name
  vpc_cidr            = var.vpc_cidr
  public_subnet_cidrs = var.public_subnet_cidrs
  availability_zones  = var.availability_zones
}

# Security Group Module
module "sg" {
  source = "./modules/sg"

  project_name = var.project_name
  vpc_id       = module.vpc.vpc_id
  my_ip        = var.my_ip
}

# IAM Module
module "iam" {
  source = "./modules/iam"

  project_name       = var.project_name
  ecr_repository_arn = module.ecr.repository_arn
}

# EC2 Module
module "ec2" {
  source = "./modules/ec2"

  project_name    = var.project_name
  ami_id          = var.ami_id
  instance_type   = var.instance_type
  volume_size     = var.volume_size
  public_key_path = var.public_key_path

  subnet_id             = module.vpc.public_subnet_ids[0]
  security_group_id     = module.sg.build_sg_id
  instance_profile_name = module.iam.ec2_instance_profile_name

  depends_on = [
    module.vpc,
    module.sg
  ]
}

# ECR Module
module "ecr" {
  source = "./modules/ecr"

  project_name        = var.project_name
  ecr_repository_name = var.ecr_repository_name
}

# ALB Module
module "alb" {
  source = "./modules/alb"

  project_name      = var.project_name
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  alb_sg_id         = module.sg.alb_sg_id

  depends_on = [
    module.vpc,
    module.sg
  ]
}

# ECS Module
module "ecs" {
  source = "./modules/ecs"

  project_name = var.project_name
  aws_region   = var.aws_region

  # Container 설정
  container_name = var.container_name
  container_port = var.container_port

  # Task 설정
  ecs_cpu           = var.ecs_cpu
  ecs_memory        = var.ecs_memory
  ecs_desired_count = var.ecs_desired_count

  # ECR 설정
  repository_url = module.ecr.repository_url
  image_tag      = var.image_tag

  # IAM 설정
  execution_role_arn = module.iam.ecs_execution_role_arn

  # Network 설정
  public_subnet_ids = module.vpc.public_subnet_ids
  task_sg_id        = module.sg.task_sg_id

  # ALB 설정
  target_group_arn = module.alb.target_group_arn

  # ECS Service 생성 여부
  enable_ecs_service = var.enable_ecs_service

  depends_on = [
    module.alb,
    module.iam,
    module.sg
  ]
}

# CodeConnections Module
module "codeconnections" {
  source = "./modules/codeconnections"

  project_name = var.project_name
}

# S3 Artifact Bucket Module
module "s3" {
  source = "./modules/s3"

  project_name = var.project_name
}

# CodeBuild Module
module "codebuild" {
  source = "./modules/codebuild"

  project_name        = var.project_name
  repository_arn      = module.ecr.repository_arn
  repository_url      = module.ecr.repository_url
  artifact_bucket_arn = module.s3.bucket_arn
  container_name      = var.container_name
}

# CodePipeline Module
module "codepipeline" {
  source = "./modules/codepipeline"

  count = var.enable_ecs_service ? 1 : 0

  project_name = var.project_name

  # GitHub
  github_owner      = var.github_owner
  github_repository = var.github_repository
  github_branch     = var.github_branch

  # CodeConnections
  connection_arn = module.codeconnections.connection_arn

  # S3
  artifact_bucket_name = module.s3.bucket_name
  artifact_bucket_arn  = module.s3.bucket_arn

  # CodeBuild
  codebuild_project_name = module.codebuild.project_name
  codebuild_project_arn  = module.codebuild.project_arn

  # ECS
  ecs_cluster_name    = module.ecs.cluster_name
  ecs_service_name    = module.ecs.service_name
  ecs_service_arn     = module.ecs.service_arn
  task_definition_arn = module.ecs.task_definition_arn

  # IAM
  execution_role_arn = module.iam.ecs_execution_role_arn

  depends_on = [
    module.s3,
    module.codebuild,
    module.ecs
  ]
}