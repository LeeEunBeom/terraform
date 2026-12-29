# EC2 Instance ID
output "instance_id" {
  value = aws_instance.build.id
}

# EC2 Public IP
output "public_ip" {
  value = aws_instance.build.public_ip
}

# EC2 Private IP
output "private_ip" {
  value = aws_instance.build.private_ip
}

# EC2 Public DNS
output "public_dns" {
  value = aws_instance.build.public_dns
}

# Key Pair Name
output "key_name" {
  value = aws_key_pair.build.key_name
}