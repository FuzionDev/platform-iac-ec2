locals {
  selected_ami_id   = var.ami_id != null ? var.ami_id : data.aws_ssm_parameter.ubuntu[0].value
  instance_key_name = var.ssh_public_key != null ? aws_key_pair.this[0].key_name : var.ssh_key_name
  public_ip         = var.create_eip ? aws_eip.this[0].public_ip : aws_instance.this.public_ip
}

data "aws_ssm_parameter" "ubuntu" {
  count = var.ami_id == null ? 1 : 0

  name = var.ubuntu_ami_ssm_parameter
}

resource "aws_key_pair" "this" {
  count = var.ssh_public_key != null ? 1 : 0

  key_name   = coalesce(var.ssh_key_name, "${var.name_prefix}-ssh")
  public_key = var.ssh_public_key

  tags = merge(var.tags, {
    Name = coalesce(var.ssh_key_name, "${var.name_prefix}-ssh")
  })
}

resource "aws_security_group" "instance" {
  #checkov:skip=CKV_AWS_382:Outbound to any address is needed for image pulls, package installs and AWS APIs.
  name        = "${var.name_prefix}-instance-sg"
  description = "Allow ALB and optional SSH traffic to the EC2 instance"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Application from ALB"
    from_port       = var.app_port
    to_port         = var.app_port
    protocol        = "tcp"
    security_groups = [var.alb_security_group_id]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-instance-sg"
  })
}

resource "aws_security_group_rule" "ssh" {
  for_each = toset(var.allowed_ssh_cidrs)

  type              = "ingress"
  description       = "SSH from ${each.value}"
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  cidr_blocks       = [each.value]
  security_group_id = aws_security_group.instance.id
}

resource "aws_instance" "this" {
  #checkov:skip=CKV_AWS_88:In the default public-subnet layout the instance can have a public IP; set associate_public_ip = false or use a private subnet to remove it.
  ami                         = local.selected_ami_id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.instance.id]
  key_name                    = local.instance_key_name
  associate_public_ip_address = var.subnet_tier == "public" ? var.associate_public_ip : false
  user_data                   = var.user_data
  iam_instance_profile        = var.enable_ssm ? aws_iam_instance_profile.this[0].name : null
  disable_api_termination     = var.termination_protection
  monitoring                  = var.detailed_monitoring

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }

  root_block_device {
    volume_size = var.root_volume_size
    volume_type = "gp3"
    encrypted   = true
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-instance"
  })
}

resource "aws_eip" "this" {
  count = var.create_eip ? 1 : 0

  domain   = "vpc"
  instance = aws_instance.this.id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-eip"
  })
}

# Lets you open a shell with `aws ssm start-session` instead of opening port 22.
resource "aws_iam_role" "this" {
  count = var.enable_ssm ? 1 : 0

  name = "${var.name_prefix}-instance-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "ssm" {
  count = var.enable_ssm ? 1 : 0

  role       = aws_iam_role.this[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "this" {
  count = var.enable_ssm ? 1 : 0

  name = "${var.name_prefix}-instance-profile"
  role = aws_iam_role.this[0].name

  tags = var.tags
}
