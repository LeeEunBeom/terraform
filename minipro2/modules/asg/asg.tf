# ----------------------------------------
# Latest Amazon Linux 2023 AMI
# ----------------------------------------
data "aws_ssm_parameter" "myAMIParameter" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# ----------------------------------------
# Amazon Linux 2023 AMI Information
# ----------------------------------------
data "aws_ami" "myAMI" {
  owners = ["137112412989"]

  filter {
    name   = "image-id"
    values = [data.aws_ssm_parameter.myAMIParameter.value]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

# ----------------------------------------
# User Data Template
# ----------------------------------------
locals {
  user_data_script = templatefile("${path.module}/user_data.sh", {
    aws_region    = var.aws_region
    db_endpoint   = var.db_endpoint
    db_port       = var.db_port
    db_name       = var.db_name
    db_secret_arn = var.db_secret_arn
    index_php_b64 = filebase64("${path.module}/index.php")
  })

  user_data_encoded = base64gzip(local.user_data_script)
}

# ----------------------------------------
# Create Launch Template
# ----------------------------------------
resource "aws_launch_template" "myLT" {
  name_prefix            = "mini2-LT-"
  description            = "Launch Template for WEB Servers"
  update_default_version = true

  # AMI and Instance Type
  image_id      = data.aws_ami.myAMI.id
  instance_type = var.instance_type

  # Security Group
  vpc_security_group_ids = [var.web_sg_id]

  # IAM Instance Profile
  iam_instance_profile {
    name = aws_iam_instance_profile.myEC2Profile.name
  }

  # User Data
  user_data = local.user_data_encoded

  # Instance Metadata Service
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  # EC2 Instance Tags
  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "mini2-WEB"
    }
  }

  # Launch Template Tags
  tags = {
    Name = "mini2-LT"
  }

  # User Data Size Validation
  lifecycle {
    precondition {
      condition     = floor(length(trim(local.user_data_encoded, "=")) * 3 / 4) <= 16384
      error_message = "Compressed user data exceeds the EC2 16 KiB limit."
    }
  }
}

# ----------------------------------------
# Create Auto Scaling Group
# ----------------------------------------
resource "aws_autoscaling_group" "myASG" {
  name = "mini2-ASG"

  # Capacity Configuration
  min_size         = var.min_size
  max_size         = var.max_size
  desired_capacity = var.desired_capacity

  # Network Configuration
  vpc_zone_identifier = var.pub_subnet_ids

  # Target Group Configuration
  target_group_arns = [var.tg_arn]

  # Health Check Configuration
  health_check_type         = "ELB"
  health_check_grace_period = 600

  # Capacity Wait Configuration
  min_elb_capacity          = 2
  wait_for_capacity_timeout = "20m"

  # Launch Template Configuration
  launch_template {
    id      = aws_launch_template.myLT.id
    version = aws_launch_template.myLT.latest_version
  }

  # Instance Refresh Configuration
  instance_refresh {
    strategy = "Rolling"

    preferences {
      min_healthy_percentage = 100
      max_healthy_percentage = 150
      instance_warmup        = 300
    }
  }

  # EC2 Instance Tags
  tag {
    key                 = "Name"
    value               = "mini2-WEB"
    propagate_at_launch = true
  }

  # IAM Policy Dependencies
  depends_on = [
    aws_iam_role_policy.mySecretPolicy,
    aws_iam_role_policy_attachment.mySSMPolicy
  ]

  # Allow Dynamic Scaling
  lifecycle {
    ignore_changes = [desired_capacity]
  }
}

# ----------------------------------------
# Create Auto Scaling Policy
# ----------------------------------------
resource "aws_autoscaling_policy" "myASGPolicy" {
  name                   = "mini2-CPU-Policy"
  autoscaling_group_name = aws_autoscaling_group.myASG.name

  # Scaling Policy Type
  policy_type = "TargetTrackingScaling"

  # Instance Warmup
  estimated_instance_warmup = 300

  # Target Tracking Configuration
  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value     = var.cpu_target
    disable_scale_in = false
  }
}