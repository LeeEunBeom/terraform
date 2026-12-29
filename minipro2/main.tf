# ----------------------------------------
# VPC Module
# ----------------------------------------
module "vpc" {
  source = "./modules/vpc"

  vpc_cidr = var.vpc_cidr
  az       = var.az
  pub_cidr = var.pub_cidr
  pri_cidr = var.pri_cidr
}

# ----------------------------------------
# Security Group Module
# ----------------------------------------
module "sg" {
  source = "./modules/sg"

  vpc_id = module.vpc.vpc_id
}

# ----------------------------------------
# ALB Module
# ----------------------------------------
module "alb" {
  source = "./modules/alb"

  vpc_id         = module.vpc.vpc_id
  pub_subnet_ids = module.vpc.pub_subnet_ids
  alb_sg_id      = module.sg.alb_sg_id
}

# ----------------------------------------
# DB Module
# ----------------------------------------
module "db" {
  source = "./modules/db"

  # Network Configuration
  pri_subnet_ids = module.vpc.pri_subnet_ids
  db_sg_id       = module.sg.db_sg_id
  az             = var.az

  # Database Configuration
  db_engine         = var.db_engine
  db_engine_version = var.db_engine_version
  db_instance_class = var.db_instance_class
  db_name           = var.db_name
  db_username       = var.db_username
  db_port           = var.db_port
}

# ----------------------------------------
# Auto Scaling Group Module
# ----------------------------------------
module "asg" {
  source = "./modules/asg"

  # AWS Region
  aws_region = var.aws_region

  # Network Configuration
  pub_subnet_ids = module.vpc.pub_subnet_ids
  web_sg_id      = module.sg.web_sg_id

  # Target Group Configuration
  tg_arn = module.alb.tg_arn

  # Database Configuration
  db_endpoint   = module.db.db_endpoint
  db_secret_arn = module.db.db_secret_arn
  db_name       = var.db_name
  db_port       = var.db_port

  # EC2 Configuration
  instance_type = var.instance_type

  # Auto Scaling Configuration
  min_size         = var.min_size
  max_size         = var.max_size
  desired_capacity = var.desired_capacity

  # Scaling Policy Configuration
  cpu_target = var.cpu_target

  # Module Dependencies
  depends_on = [
    module.vpc,
    module.sg,
    module.alb,
    module.db
  ]
}