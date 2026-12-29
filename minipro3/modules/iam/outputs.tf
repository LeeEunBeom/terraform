# EC2 Build Role Name
output "ec2_build_role_name" {
  value = aws_iam_role.ec2_build.name
}

# EC2 Build Role ARN
output "ec2_build_role_arn" {
  value = aws_iam_role.ec2_build.arn
}

# EC2 Instance Profile Name
output "ec2_instance_profile_name" {
  value = aws_iam_instance_profile.ec2_build.name
}

# ECS Execution Role ARN
output "ecs_execution_role_arn" {
  value = aws_iam_role.ecs_execution.arn
}