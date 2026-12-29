# ALB ARN
output "alb_arn" {
  value = aws_lb.main.arn
}

# ALB DNS Name
output "alb_dns_name" {
  value = aws_lb.main.dns_name
}

# ALB Zone ID
output "alb_zone_id" {
  value = aws_lb.main.zone_id
}

# Target Group ARN
output "target_group_arn" {
  value = aws_lb_target_group.main.arn
}

# Target Group Name
output "target_group_name" {
  value = aws_lb_target_group.main.name
}

# Listener ARN
output "listener_arn" {
  value = aws_lb_listener.http.arn
}