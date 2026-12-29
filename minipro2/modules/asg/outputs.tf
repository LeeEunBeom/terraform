# ----------------------------------------
# Auto Scaling Group Name
# ----------------------------------------
output "asg_name" {
  value = aws_autoscaling_group.myASG.name
}

# ----------------------------------------
# Auto Scaling Group ARN
# ----------------------------------------
output "asg_arn" {
  value = aws_autoscaling_group.myASG.arn
}

# ----------------------------------------
# Launch Template ID
# ----------------------------------------
output "launch_template_id" {
  value = aws_launch_template.myLT.id
}

# ----------------------------------------
# Launch Template Version
# ----------------------------------------
output "launch_template_version" {
  value = aws_launch_template.myLT.latest_version
}

# ----------------------------------------
# Scaling Policy ARN
# ----------------------------------------
output "scaling_policy_arn" {
  value = aws_autoscaling_policy.myASGPolicy.arn
}