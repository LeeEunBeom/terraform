# ----------------------------------------
# Create DB Subnet Group
# ----------------------------------------
resource "aws_db_subnet_group" "myDBSubnetGroup" {
  name        = "mini2-db-subnet-group"
  description = "DB subnet group for Aurora MySQL"
  subnet_ids  = var.pri_subnet_ids

  tags = {
    Name = "mini2-DBSubnetGroup"
  }
}

# ----------------------------------------
# Create Aurora MySQL Cluster
# ----------------------------------------
resource "aws_rds_cluster" "myDBCluster" {
  cluster_identifier = "mini2-db-cluster"

  # Database Engine
  engine         = var.db_engine
  engine_version = var.db_engine_version

  # Database Configuration
  database_name   = var.db_name
  master_username = var.db_username
  port            = var.db_port

  # Password Management
  manage_master_user_password = true

  # Network Configuration
  db_subnet_group_name   = aws_db_subnet_group.myDBSubnetGroup.name
  vpc_security_group_ids = [var.db_sg_id]

  # Storage Encryption
  storage_encrypted = true

  # Backup Configuration
  backup_retention_period = 1

  # Deletion Configuration
  deletion_protection = false
  skip_final_snapshot = true

  tags = {
    Name = "mini2-DBCluster"
  }
}

# ----------------------------------------
# Create Aurora DB Instances
# ----------------------------------------
resource "aws_rds_cluster_instance" "myDBInstance" {
  count = length(var.az)

  # Instance Configuration
  identifier         = "mini2-db-${count.index + 1}"
  cluster_identifier = aws_rds_cluster.myDBCluster.id
  instance_class     = var.db_instance_class

  # Database Engine
  engine         = aws_rds_cluster.myDBCluster.engine
  engine_version = aws_rds_cluster.myDBCluster.engine_version

  # Network Configuration
  availability_zone    = var.az[count.index]
  db_subnet_group_name = aws_db_subnet_group.myDBSubnetGroup.name
  publicly_accessible  = false

  tags = {
    Name = "mini2-DB${count.index + 1}"
  }
}