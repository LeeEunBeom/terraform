# GitHub Connection ARN
output "connection_arn" {
  value = aws_codestarconnections_connection.github.arn
}

# GitHub Connection ID
output "connection_id" {
  value = aws_codestarconnections_connection.github.id
}

# GitHub Connection Status
output "connection_status" {
  value = aws_codestarconnections_connection.github.connection_status
}

# GitHub Connection Name
output "connection_name" {
  value = aws_codestarconnections_connection.github.name
}