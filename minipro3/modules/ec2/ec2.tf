# Amazon Linux 2023 최신 AMI 조회
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# SSH Key Pair 등록
resource "aws_key_pair" "build" {
  key_name   = "${var.project_name}-key"
  public_key = file(pathexpand(var.public_key_path))

  tags = {
    Name = "${var.project_name}-key"
  }
}

# Docker Build EC2
resource "aws_instance" "build" {
  ami = var.ami_id
  instance_type = var.instance_type

  # 네트워크 설정
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [var.security_group_id]
  associate_public_ip_address = true

  # SSH Key Pair
  key_name = aws_key_pair.build.key_name

  # IAM Instance Profile
  iam_instance_profile = var.instance_profile_name

  # Root Volume 설정
  root_block_device {
    volume_size           = var.volume_size
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  # IMDSv2 사용
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  # User Data 설정
  user_data = file("${path.module}/user_data.sh")

  user_data_replace_on_change = true

  tags = {
    Name = "${var.project_name}-build-ec2"
  }
}