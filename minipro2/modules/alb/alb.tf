# ----------------------------------------
# Create Application Load Balancer
# ----------------------------------------
resource "aws_lb" "myALB" {
  name                       = "mini2-ALB"
  internal                   = false
  load_balancer_type         = "application"
  security_groups            = [var.alb_sg_id]
  subnets                    = var.pub_subnet_ids
  enable_deletion_protection = false

  tags = {
    Name = "mini2-ALB"
  }
}

# ----------------------------------------
# Create Target Group
# ----------------------------------------
resource "aws_lb_target_group" "myTG" {
  name        = "mini2-TG"
  port        = 80
  protocol    = "HTTP"
  target_type = "instance"
  vpc_id      = var.vpc_id

  # Health Check
  health_check {
    enabled             = true
    protocol            = "HTTP"
    port                = "traffic-port"
    path                = "/health.html"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = "200"
  }

  tags = {
    Name = "mini2-TG"
  }
}

# ----------------------------------------
# Create ALB Listener
# ----------------------------------------
resource "aws_lb_listener" "myListener" {
  load_balancer_arn = aws_lb.myALB.arn
  port              = 80
  protocol          = "HTTP"

  # Forward traffic to Target Group
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.myTG.arn
  }

  tags = {
    Name = "mini2-Listener"
  }
}