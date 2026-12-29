#!/bin/bash
set -euxo pipefail

# Docker 및 Git 설치
dnf install -y docker git

# Docker 서비스 시작 및 부팅 시 자동 실행
systemctl enable --now docker

# Docker 서비스 상태 확인
systemctl is-active docker

# 설치 버전 확인
docker --version
git --version
aws --version

# Docker 프로젝트 디렉터리 생성
mkdir -p /home/ec2-user/docker/myrepo

# 디렉터리 소유권 변경
chown -R ec2-user:ec2-user /home/ec2-user/docker

# 초기화 완료 기록
echo "User Data Completed" > /var/log/minipro3-init.log