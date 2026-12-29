# ----------------------------------------
# VPC ID
# ----------------------------------------
output "vpc_id" {
  value = aws_vpc.myVPC.id
}

# ----------------------------------------
# Public Subnet IDs
# ----------------------------------------
output "pub_subnet_ids" {
  value = aws_subnet.myPubSN[*].id
}

# ----------------------------------------
# Private Subnet IDs
# ----------------------------------------
output "pri_subnet_ids" {
  value = aws_subnet.myPriSN[*].id
}

