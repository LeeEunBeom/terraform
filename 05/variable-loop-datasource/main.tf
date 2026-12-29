# Provider 설정
provider "aws" {
    region = var.aws_region
}

# VPC 생성
resource "aws_vpc" "main" {
    cidr_block = "190.160.0.0/16"
    instance_tenancy = "default"
    tags = {
        Name = "Main"
        Admin = "leb"
        Location = "Seoul"
    }
}

# Subnet 생성
resource "aws_subnet" "subnets" {
    count = "${length(data.aws_availability_zones.azs.names)}"

    vpc_id = "${aws_vpc.main.id}"
    cidr_block = "${element(var.vsubnet_cidr, count.index)}"

    tags = {
        Name = "Subnet1"
        Admin = "leb"
        Location = "seoul"
    }
}
