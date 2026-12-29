# ----------------------------------------
# Create ALB Security Group
# ----------------------------------------
resource "aws_security_group" "myAlbSG" {
  name        = "mini2-ALB-SG"
  description = "Security group for ALB"
  vpc_id      = var.vpc_id

  tags = {
    Name = "mini2-ALB-SG"
  }
}

# ----------------------------------------
# Create WEB Security Group
# ----------------------------------------
resource "aws_security_group" "myWebSG" {
  name        = "mini2-WEB-SG"
  description = "Security group for WEB servers"
  vpc_id      = var.vpc_id

  tags = {
    Name = "mini2-WEB-SG"
  }
}

# ----------------------------------------
# Create DB Security Group
# ----------------------------------------
resource "aws_security_group" "myDbSG" {
  name        = "mini2-DB-SG"
  description = "Security group for MySQL DB Cluster"
  vpc_id      = var.vpc_id

  tags = {
    Name = "mini2-DB-SG"
  }
}

# ----------------------------------------
# ALB Inbound Rule - HTTP
# ----------------------------------------
resource "aws_vpc_security_group_ingress_rule" "myAlbSG_in_80" {
  security_group_id = aws_security_group.myAlbSG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
  description       = "Allow HTTP from Internet"
}

# ----------------------------------------
# WEB Inbound Rule - HTTP from ALB
# ----------------------------------------
resource "aws_vpc_security_group_ingress_rule" "myWebSG_in_80" {
  security_group_id            = aws_security_group.myWebSG.id
  referenced_security_group_id = aws_security_group.myAlbSG.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
  description                  = "Allow HTTP from ALB"
}

# ----------------------------------------
# DB Inbound Rule - MySQL from WEB
# ----------------------------------------
resource "aws_vpc_security_group_ingress_rule" "myDbSG_in_3306" {
  security_group_id            = aws_security_group.myDbSG.id
  referenced_security_group_id = aws_security_group.myWebSG.id
  from_port                    = 3306
  to_port                      = 3306
  ip_protocol                  = "tcp"
  description                  = "Allow MySQL from WEB"
}

# ----------------------------------------
# ALB Outbound Rule - HTTP to WEB
# ----------------------------------------
resource "aws_vpc_security_group_egress_rule" "myAlbSG_out_80" {
  security_group_id            = aws_security_group.myAlbSG.id
  referenced_security_group_id = aws_security_group.myWebSG.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
  description                  = "Allow HTTP to WEB"
}

# ----------------------------------------
# WEB Outbound Rule - Allow All
# ----------------------------------------
resource "aws_vpc_security_group_egress_rule" "myWebSG_out_all" {
  security_group_id = aws_security_group.myWebSG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  description       = "Allow all outbound traffic"
}

