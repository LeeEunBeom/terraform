# ----------------------------------------
# ALB ARN
# ----------------------------------------
output "alb_arn" {
  value = aws_lb.myALB.arn
}

# ----------------------------------------
# ALB DNS Name
# ----------------------------------------
output "alb_dns_name" {
  value = aws_lb.myALB.dns_name
}

# ----------------------------------------
# Target Group ARN
# ----------------------------------------
output "tg_arn" {
  value = aws_lb_target_group.myTG.arn
}