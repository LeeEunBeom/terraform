# EC2 Build Security Group
resource "aws_security_group" "build" {
  name        = "${var.project_name}-build-sg"
  description = "Security Group for Docker Build EC2"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.project_name}-build-sg"
  }
}

# EC2 SSH 접근 허용
resource "aws_vpc_security_group_ingress_rule" "build_ssh" {
  security_group_id = aws_security_group.build.id

  cidr_ipv4   = var.my_ip
  ip_protocol = "tcp"
  from_port   = 22
  to_port     = 22

  description = "Allow SSH from My IP"
}

# EC2 HTTP 접근 허용
resource "aws_vpc_security_group_ingress_rule" "build_http" {
  security_group_id = aws_security_group.build.id

  cidr_ipv4   = var.my_ip
  ip_protocol = "tcp"
  from_port   = 80
  to_port     = 80

  description = "Allow HTTP from My IP"
}

# EC2 Outbound
resource "aws_vpc_security_group_egress_rule" "build_all" {
  security_group_id = aws_security_group.build.id

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"

  description = "Allow All Outbound"
}

# ALB Security Group
resource "aws_security_group" "alb" {
  name        = "${var.project_name}-alb-sg"
  description = "Security Group for ALB"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.project_name}-alb-sg"
  }
}

# ALB HTTP 접근 허용
resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id

  cidr_ipv4   = var.my_ip
  ip_protocol = "tcp"
  from_port   = 80
  to_port     = 80

  description = "Allow HTTP from My IP"
}

# ALB Outbound
resource "aws_vpc_security_group_egress_rule" "alb_all" {
  security_group_id = aws_security_group.alb.id

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"

  description = "Allow All Outbound"
}

# ECS Task Security Group
resource "aws_security_group" "task" {
  name        = "${var.project_name}-task-sg"
  description = "Security Group for ECS Task"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.project_name}-task-sg"
  }
}

# ALB에서 ECS Task 접근 허용
resource "aws_vpc_security_group_ingress_rule" "task_http" {
  security_group_id = aws_security_group.task.id

  referenced_security_group_id = aws_security_group.alb.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80

  description = "Allow HTTP from ALB"
}

# ECS Task Outbound
resource "aws_vpc_security_group_egress_rule" "task_all" {
  security_group_id = aws_security_group.task.id

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"

  description = "Allow All Outbound"
}