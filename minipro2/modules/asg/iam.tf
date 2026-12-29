# ----------------------------------------
# Create IAM Role for EC2
# ----------------------------------------
resource "aws_iam_role" "myEC2Role" {
  name = "mini2-EC2-Role"

  # Trust Policy
  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "ec2.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name = "mini2-EC2-Role"
  }
}

# ----------------------------------------
# Create Secrets Manager Access Policy
# ----------------------------------------
resource "aws_iam_role_policy" "mySecretPolicy" {
  name = "mini2-SecretsManager-Policy"
  role = aws_iam_role.myEC2Role.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "secretsmanager:GetSecretValue"
        ]

        Resource = var.db_secret_arn
      }
    ]
  })
}

# ----------------------------------------
# Create IAM Instance Profile
# ----------------------------------------
resource "aws_iam_instance_profile" "myEC2Profile" {
  name = "mini2-EC2-Profile"
  role = aws_iam_role.myEC2Role.name

  tags = {
    Name = "mini2-EC2-Profile"
  }
}

# ----------------------------------------
# Attach SSM Managed Instance Policy
# ----------------------------------------
resource "aws_iam_role_policy_attachment" "mySSMPolicy" {
  role       = aws_iam_role.myEC2Role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}