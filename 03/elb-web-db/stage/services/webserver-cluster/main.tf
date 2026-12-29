terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

provider "aws" {
  region = "us-east-2"
}

# Default VPC 정보 조회
data "aws_vpc" "default" {
  default = true
}

# Default VPC에 속한 Subnet 정보 조회
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# MySQL 원격 상태 파일 조회
data "terraform_remote_state" "myRemoteState" {
  backend = "s3"

  config = {
    bucket = "mybuckey-leb-1234-1212"
    key    = "global/s3/terraform.tfstate"
    region = "us-east-2"
  }
}

# EC2 Instance를 위한 Security Group
resource "aws_security_group" "myInstanceSG" {
  name   = "myInstanceSG"
  vpc_id = data.aws_vpc.default.id

  ingress {
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.myALB-SG.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ALB를 위한 Security Group
resource "aws_security_group" "myALB-SG" {
  name   = "myALB-SG"
  vpc_id = data.aws_vpc.default.id

  # HTTP 요청 허용
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # 모든 아웃바운드 허용
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Amazon Linux 2023 최신 AMI 조회
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-kernel-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

# Launch Template 생성
resource "aws_launch_template" "myLaunchTemplate" {
  name_prefix   = "myLaunchTemplate-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"

  vpc_security_group_ids = [
    aws_security_group.myInstanceSG.id
  ]

  user_data = base64encode(templatefile("user-data.sh", {
    server_port = 8080

    db_address = data.terraform_remote_state.myRemoteState.outputs.address
    db_port    = data.terraform_remote_state.myRemoteState.outputs.port
  }))

  lifecycle {
    create_before_destroy = true
  }
}

# Target Group 생성
resource "aws_lb_target_group" "myALB-TG" {
  name     = "myALB-TG"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = data.aws_vpc.default.id

  health_check {
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 15
    timeout             = 3
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

# Auto Scaling Group 생성
resource "aws_autoscaling_group" "MyASG" {
  name = "myASG"

  launch_template {
    id      = aws_launch_template.myLaunchTemplate.id
    version = aws_launch_template.myLaunchTemplate.latest_version
  }

  vpc_zone_identifier = data.aws_subnets.default.ids

  target_group_arns = [
    aws_lb_target_group.myALB-TG.arn
  ]

  health_check_type         = "ELB"
  health_check_grace_period = 300

  min_size         = 2
  max_size         = 10
  desired_capacity = 2

  tag {
    key                 = "Name"
    value               = "myASG"
    propagate_at_launch = true
  }

  depends_on = [
    aws_lb_listener_rule.myALB-Listener-Rule
  ]
}

# Application Load Balancer 생성
resource "aws_lb" "myALB" {
  name               = "myALB"
  internal           = false
  load_balancer_type = "application"

  subnets = data.aws_subnets.default.ids

  security_groups = [
    aws_security_group.myALB-SG.id
  ]
}

# ALB Listener 생성
resource "aws_lb_listener" "myALB-Listener" {
  load_balancer_arn = aws_lb.myALB.arn

  port     = 80
  protocol = "HTTP"

  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "text/plain"
      message_body = "404: page not found"
      status_code  = 404
    }
  }
}

# Listener Rule 생성
resource "aws_lb_listener_rule" "myALB-Listener-Rule" {
  listener_arn = aws_lb_listener.myALB-Listener.arn

  priority = 100

  condition {
    path_pattern {
      values = ["*"]
    }
  }

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.myALB-TG.arn
  }
}