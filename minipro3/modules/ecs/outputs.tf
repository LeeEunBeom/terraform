# ECS Cluster Name
output "cluster_name" {
  value = aws_ecs_cluster.main.name
}

# ECS Cluster ARN
output "cluster_arn" {
  value = aws_ecs_cluster.main.arn
}

# ECS Task Definition ARN
output "task_definition_arn" {
  value = aws_ecs_task_definition.main.arn
}

# ECS Task Definition Family
output "task_family" {
  value = aws_ecs_task_definition.main.family
}

# ECS Service Name
output "service_name" {
  value = try(aws_ecs_service.main[0].name, null)
}

# ECS Service ARN
output "service_arn" {
  value = try(aws_ecs_service.main[0].id, null)
}

# CloudWatch Log Group
output "log_group_name" {
  value = aws_cloudwatch_log_group.ecs.name
}