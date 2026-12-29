#!/bin/bash

# ----------------------------------------
# Shell Script Configuration
# ----------------------------------------
set -euo pipefail

# ----------------------------------------
# User Data Logging
# ----------------------------------------
exec > >(tee -a /var/log/mini2-user-data.log) 2>&1

echo "Starting Mini Project 2 User Data"

# ----------------------------------------
# Terraform Template Variables
# ----------------------------------------
AWS_REGION="${aws_region}"
DB_HOST="${db_endpoint}"
DB_PORT="${db_port}"
DB_NAME="${db_name}"
DB_SECRET_ARN="${db_secret_arn}"

# ----------------------------------------
# Enable AWS SSM Agent
# ----------------------------------------
if rpm -q amazon-ssm-agent > /dev/null 2>&1; then
  systemctl enable --now amazon-ssm-agent
  systemctl is-active amazon-ssm-agent
else
  echo "SSM Agent is not installed"
fi

# ----------------------------------------
# Install Apache and PHP Packages
# ----------------------------------------
dnf install -y \
  httpd \
  php8.4 \
  php8.4-cli \
  php8.4-fpm \
  php8.4-mysqlnd \
  mariadb105 \
  jq \
  awscli-2

# ----------------------------------------
# Check Installed Packages
# ----------------------------------------
httpd -v
php -v
mysql --version
aws --version
jq --version

# ----------------------------------------
# Create Web Root Directory
# ----------------------------------------
mkdir -p /var/www/html

# ----------------------------------------
# Get EC2 Metadata Token
# ----------------------------------------
TOKEN=$(curl -fsS --retry 3 --connect-timeout 3 \
  -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")

# ----------------------------------------
# Get EC2 Instance Information
# ----------------------------------------
INSTANCE_INFO=$(curl -fsS --retry 3 --connect-timeout 3 \
  -H "X-aws-ec2-metadata-token: $TOKEN" \
  "http://169.254.169.254/latest/dynamic/instance-identity/document")

# ----------------------------------------
# Save EC2 Instance Information
# ----------------------------------------
mkdir -p /etc/mini2

echo "$INSTANCE_INFO" | jq -e '{
  instanceId,
  privateIp,
  availabilityZone,
  region,
  instanceType
}' > /etc/mini2/instance.json

chmod 644 /etc/mini2/instance.json

unset TOKEN
unset INSTANCE_INFO

# ----------------------------------------
# Retrieve DB Secret from Secrets Manager
# ----------------------------------------
echo "Retrieving database credentials"

DB_SECRET=""

for attempt in {1..12}; do
  if DB_SECRET=$(aws secretsmanager get-secret-value \
    --secret-id "$DB_SECRET_ARN" \
    --region "$AWS_REGION" \
    --query SecretString \
    --output text \
    --no-cli-pager); then
    break
  fi

  echo "Waiting for Secrets Manager: attempt $attempt"
  sleep 10
done

# ----------------------------------------
# Validate DB Secret
# ----------------------------------------
if [ -z "$DB_SECRET" ]; then
  echo "Failed to retrieve database credentials"
  exit 1
fi

# ----------------------------------------
# Extract DB Credentials
# ----------------------------------------
DB_USERNAME=$(printf '%s' "$DB_SECRET" | jq -er '.username | strings | select(length > 0)')
DB_PASSWORD=$(printf '%s' "$DB_SECRET" | jq -er '.password | strings | select(length > 0)')

unset DB_SECRET

echo "Database credentials retrieved successfully"

# ----------------------------------------
# Create Temporary MySQL Client Config
# ----------------------------------------
MYSQL_CONFIG=$(mktemp)

chmod 600 "$MYSQL_CONFIG"

trap 'rm -f "$MYSQL_CONFIG"' EXIT

{
  printf '[client]\n'
  printf 'host=%s\n' "$DB_HOST"
  printf 'port=%s\n' "$DB_PORT"
  printf 'user=%s\n' "$DB_USERNAME"
  printf 'password="%s"\n' "$DB_PASSWORD"
  printf 'connect-timeout=5\n'
} > "$MYSQL_CONFIG"

# ----------------------------------------
# Wait for Aurora MySQL
# ----------------------------------------
echo "Waiting for Aurora MySQL"

DB_READY=0

for attempt in {1..30}; do
  if mysql --defaults-extra-file="$MYSQL_CONFIG" \
    -D "$DB_NAME" \
    -e "SELECT 1;" > /dev/null 2>&1; then

    DB_READY=1

    echo "Database connection successful"
    break
  fi

  echo "Waiting for database: attempt $attempt"
  sleep 10
done

# ----------------------------------------
# Check Database Connection
# ----------------------------------------
if [ "$DB_READY" -ne 1 ]; then
  echo "Database connection failed"
  exit 1
fi

# ----------------------------------------
# Create Database Table
# ----------------------------------------
echo "Creating database table"

mysql --defaults-extra-file="$MYSQL_CONFIG" \
  -D "$DB_NAME" <<'SQL'

CREATE TABLE IF NOT EXISTS messages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    message VARCHAR(255) NOT NULL,
    hostname VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

SQL

echo "Database table created successfully"

# ----------------------------------------
# Verify Database Table
# ----------------------------------------
mysql --defaults-extra-file="$MYSQL_CONFIG" \
  -D "$DB_NAME" \
  -e "DESCRIBE messages;"

echo "Database table verification completed"

# ----------------------------------------
# Create PHP Database Credentials
# ----------------------------------------
INSTANCE_ID=$(jq -er '.instanceId' /etc/mini2/instance.json)

if [[ ! "$INSTANCE_ID" =~ ^i-[0-9a-f]+$ ]]; then
  echo "Invalid EC2 instance ID"
  exit 1
fi

if [[ ! "$DB_NAME" =~ ^[A-Za-z0-9_]+$ ]]; then
  echo "Invalid database name"
  exit 1
fi

APP_DB_USER="web_$INSTANCE_ID"

APP_DB_PASSWORD=$(php -r 'echo bin2hex(random_bytes(24));')

# ----------------------------------------
# Create PHP Database User
# ----------------------------------------
echo "Creating PHP database user"

mysql --defaults-extra-file="$MYSQL_CONFIG" \
  -D "$DB_NAME" <<SQL

CREATE USER IF NOT EXISTS '$APP_DB_USER'@'%'
IDENTIFIED BY '$APP_DB_PASSWORD';

ALTER USER '$APP_DB_USER'@'%'
IDENTIFIED BY '$APP_DB_PASSWORD';

GRANT SELECT, INSERT
ON \`$DB_NAME\`.\`messages\`
TO '$APP_DB_USER'@'%';

SQL

echo "PHP database user created successfully"

# ----------------------------------------
# Create Database Configuration
# ----------------------------------------
install -d -m 750 -o root -g apache /etc/mini2

install -m 640 -o root -g apache \
  /dev/null /etc/mini2/database.json

printf '%s' "$APP_DB_PASSWORD" | jq -Rs \
  --arg host "$DB_HOST" \
  --arg port "$DB_PORT" \
  --arg database "$DB_NAME" \
  --arg username "$APP_DB_USER" \
  '{
    host: $host,
    port: $port,
    database: $database,
    username: $username,
    password: .
  }' > /etc/mini2/database.json

# ----------------------------------------
# Clean Up Database Credentials
# ----------------------------------------
rm -f "$MYSQL_CONFIG"
trap - EXIT

unset DB_USERNAME
unset DB_PASSWORD
unset APP_DB_PASSWORD

# ----------------------------------------
# Deploy PHP Web Application
# ----------------------------------------
echo "Deploying PHP web application"

printf '%s' '${index_php_b64}' | base64 -d \
  > /var/www/html/index.php

# ----------------------------------------
# Set PHP File Permissions
# ----------------------------------------
chown root:apache /var/www/html/index.php
chmod 644 /var/www/html/index.php

# ----------------------------------------
# Validate PHP Syntax
# ----------------------------------------
php -l /var/www/html/index.php

echo "PHP application deployed successfully"

# ----------------------------------------
# Configure Apache Directory Index
# ----------------------------------------
cat > /etc/httpd/conf.d/mini2.conf <<'EOF'
<Directory "/var/www/html">
    DirectoryIndex index.php index.html
    Options -Indexes
    AllowOverride None
    Require all granted
</Directory>
EOF

# ----------------------------------------
# Validate Apache Configuration
# ----------------------------------------
httpd -t

# ----------------------------------------
# Set Database Configuration Permissions
# ----------------------------------------
chown root:apache /etc/mini2/database.json
chmod 640 /etc/mini2/database.json

echo "Database configuration created"

# ----------------------------------------
# Create ALB Health Check Page
# ----------------------------------------
echo "OK" > /var/www/html/health.html

chmod 644 /var/www/html/health.html

# ----------------------------------------
# Enable PHP-FPM Service
# ----------------------------------------
systemctl enable --now php-fpm

# ----------------------------------------
# Enable Apache Service
# ----------------------------------------
systemctl enable --now httpd

# ----------------------------------------
# Check Service Status
# ----------------------------------------
systemctl is-active php-fpm
systemctl is-active httpd

# ----------------------------------------
# Check PHP MySQL Modules
# ----------------------------------------
php -m | grep -E 'mysqli|pdo_mysql'

# ----------------------------------------
# Check Local HTTP Service
# ----------------------------------------
curl -fsS http://localhost/health.html

echo "Web Server Initialization Completed"