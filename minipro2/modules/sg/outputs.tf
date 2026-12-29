# ----------------------------------------
# ALB Security Group ID
# ----------------------------------------
output "alb_sg_id" {
  value = aws_security_group.myAlbSG.id
}

# ----------------------------------------
# WEB Security Group ID
# ----------------------------------------
output "web_sg_id" {
  value = aws_security_group.myWebSG.id
}

# ----------------------------------------
# DB Security Group ID
# ----------------------------------------
output "db_sg_id" {
  value = aws_security_group.myDbSG.id
}