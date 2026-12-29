#!/bin/bash
dnf install -y httpd
echo "MY ASG + LB" > /var/www/html/index.html
systemctl start httpd