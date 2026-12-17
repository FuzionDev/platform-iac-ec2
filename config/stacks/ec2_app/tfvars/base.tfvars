aws_region  = "us-east-1"
name        = "platform"
environment = "dev"

tags = {
  Owner      = "platform"
  Repository = "platform-iac-ec2"
}

vpc_cidr             = "10.30.0.0/16"
availability_zones   = []
public_subnet_cidrs  = ["10.30.0.0/24", "10.30.1.0/24"]
private_subnet_cidrs = ["10.30.10.0/24", "10.30.11.0/24"]
enable_nat_gateway   = false # turn on if instance_subnet_tier = "private" (about $33 a month)
single_nat_gateway   = true

instance_type        = "t3.micro"
instance_subnet_tier = "public"
associate_public_ip  = true
create_eip           = true
app_port             = 80
health_check_path    = "/"
root_volume_size     = 30

allowed_ssh_cidrs = []

user_data = <<-EOT
#!/usr/bin/env bash
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y nginx

cat >/var/www/html/index.html <<'HTML'
platform-iac EC2 app is running
HTML

systemctl enable nginx
systemctl restart nginx
EOT

certificate_arn = null

route53 = {
  enabled = false
}
