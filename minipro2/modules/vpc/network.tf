# ----------------------------------------
# VPC 생성
# ----------------------------------------
resource "aws_vpc" "myVPC" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "mini2-VPC"
  }
}

# ----------------------------------------
# Internet Gateway 생성 및 VPC 연결
# ----------------------------------------
resource "aws_internet_gateway" "myIGW" {
  vpc_id = aws_vpc.myVPC.id

  tags = {
    Name = "mini2-IGW"
  }
}

# ----------------------------------------
# Create Public Subnets
# ----------------------------------------
resource "aws_subnet" "myPubSN" {
  count = length(var.pub_cidr)

  vpc_id                  = aws_vpc.myVPC.id
  cidr_block              = var.pub_cidr[count.index]
  availability_zone       = var.az[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "mini2-PubSN${count.index + 1}"
  }
}

# ----------------------------------------
# Create Private Subnets
# ----------------------------------------
resource "aws_subnet" "myPriSN" {
  count = length(var.pri_cidr)

  vpc_id                  = aws_vpc.myVPC.id
  cidr_block              = var.pri_cidr[count.index]
  availability_zone       = var.az[count.index]
  map_public_ip_on_launch = false

  tags = {
    Name = "mini2-PriSN${count.index + 1}"
  }
}

# ----------------------------------------
# Create Public Route Table
# ----------------------------------------
resource "aws_route_table" "myPubRT" {
  vpc_id = aws_vpc.myVPC.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.myIGW.id
  }

  tags = {
    Name = "mini2-PubRT"
  }
}

# ----------------------------------------
# Associate Public Subnets with Public RT
# ----------------------------------------
resource "aws_route_table_association" "myPubRTassoc" {
  count = length(aws_subnet.myPubSN)

  subnet_id      = aws_subnet.myPubSN[count.index].id
  route_table_id = aws_route_table.myPubRT.id
}

# ----------------------------------------
# Create Private Route Table
# ----------------------------------------
resource "aws_route_table" "myPriRT" {
  vpc_id = aws_vpc.myVPC.id

  tags = {
    Name = "mini2-PriRT"
  }
}

# ----------------------------------------
# Associate Private Subnets with Private RT
# ----------------------------------------
resource "aws_route_table_association" "myPriRTassoc" {
  count = length(aws_subnet.myPriSN)

  subnet_id      = aws_subnet.myPriSN[count.index].id
  route_table_id = aws_route_table.myPriRT.id
}