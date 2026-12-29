# EC2 Build Security Group ID
output "build_sg_id" {
  value = aws_security_group.build.id
}

# ALB Security Group ID
output "alb_sg_id" {
  value = aws_security_group.alb.id
}

# ECS Task Security Group ID
output "task_sg_id" {
  value = aws_security_group.task.id
}