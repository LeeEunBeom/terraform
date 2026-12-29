# VPC ID
output "vpc_id" {
  value = aws_vpc.main.id
}

# Public Subnet ID 목록
output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

# Internet Gateway ID
output "igw_id" {
  value = aws_internet_gateway.main.id
}

# Public Route Table ID
output "public_route_table_id" {
  value = aws_route_table.public.id
}