# ----------------------------------------
# DB Cluster ID
# ----------------------------------------
output "db_cluster_id" {
  value = aws_rds_cluster.myDBCluster.id
}

# ----------------------------------------
# DB Writer Endpoint
# ----------------------------------------
output "db_endpoint" {
  value = aws_rds_cluster.myDBCluster.endpoint
}

# ----------------------------------------
# DB Reader Endpoint
# ----------------------------------------
output "db_reader_endpoint" {
  value = aws_rds_cluster.myDBCluster.reader_endpoint
}

# ----------------------------------------
# DB Port
# ----------------------------------------
output "db_port" {
  value = aws_rds_cluster.myDBCluster.port
}

# ----------------------------------------
# DB Secret ARN
# ----------------------------------------
output "db_secret_arn" {
  value = aws_rds_cluster.myDBCluster.master_user_secret[0].secret_arn
}