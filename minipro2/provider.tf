# Terraform Provider 설정
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# AWS Provider 설정
provider "aws" {
  region = var.aws_region

  # AWS 설정 파일
  shared_config_files = ["~/.aws/config"]

  # AWS 인증 정보 파일
  shared_credentials_files = ["~/.aws/credentials"]

  # AWS Profile 설정
  profile = "default"
}