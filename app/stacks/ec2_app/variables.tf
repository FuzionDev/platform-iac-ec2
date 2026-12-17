variable "aws_region" {
  description = "AWS region for this deployment."
  type        = string
}

variable "name" {
  description = "Application or platform name."
  type        = string
}

variable "environment" {
  description = "Environment name such as dev, staging, or prod."
  type        = string
}

variable "tags" {
  description = "Tags applied to supported resources."
  type        = map(string)
  default     = {}
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
}

variable "availability_zones" {
  description = "Availability zones to use. Leave empty to select from the region."
  type        = list(string)
  default     = []
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets."
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets."
  type        = list(string)
}

variable "enable_nat_gateway" {
  description = "Whether private subnets get outbound internet through a NAT gateway. Off by default: the instance runs in a public subnet. Turn it on if you set instance_subnet_tier = \"private\"."
  type        = bool
  default     = false
}

variable "single_nat_gateway" {
  description = "Whether to use a single shared NAT gateway."
  type        = bool
  default     = true
}

variable "ami_id" {
  description = "Optional AMI ID. If null, the Ubuntu SSM parameter is used."
  type        = string
  default     = null
}

variable "ubuntu_ami_ssm_parameter" {
  description = "SSM parameter that resolves to the Ubuntu AMI ID. Defaults to the latest Canonical Ubuntu 24.04 LTS (noble) amd64 image."
  type        = string
  default     = "/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id"
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "instance_subnet_tier" {
  description = "Subnet tier for the instance: public or private."
  type        = string
  default     = "public"

  validation {
    condition     = contains(["public", "private"], var.instance_subnet_tier)
    error_message = "instance_subnet_tier must be public or private."
  }
}

variable "associate_public_ip" {
  description = "Whether to associate a public IP with the instance when placed in a public subnet."
  type        = bool
  default     = true
}

variable "create_eip" {
  description = "Whether to allocate and attach an Elastic IP to the instance."
  type        = bool
  default     = true
}

variable "ssh_key_name" {
  description = "Existing key pair name, or name for a created key pair when ssh_public_key is set."
  type        = string
  default     = null
}

variable "ssh_public_key" {
  description = "Optional SSH public key material. When set, a key pair is created."
  type        = string
  default     = null
}

variable "allowed_ssh_cidrs" {
  description = "CIDR blocks allowed to SSH to the instance. Leave empty to disable SSH ingress."
  type        = list(string)
  default     = []
}

variable "app_port" {
  description = "Port the instance application listens on."
  type        = number
  default     = 80
}

variable "health_check_path" {
  description = "ALB target group health check path."
  type        = string
  default     = "/"
}

variable "user_data" {
  description = "Optional EC2 user-data script."
  type        = string
  default     = null
}

variable "root_volume_size" {
  description = "Root EBS volume size in GiB."
  type        = number
  default     = 30
}

variable "enable_ssm" {
  description = "Whether the instance can be reached through AWS Systems Manager Session Manager."
  type        = bool
  default     = true
}

variable "termination_protection" {
  description = "Block instance termination through the API. Null means on in prod, off elsewhere."
  type        = bool
  default     = null
}

variable "detailed_monitoring" {
  description = "One-minute CloudWatch metrics for the instance. Null means on in prod, off elsewhere."
  type        = bool
  default     = null
}

variable "alb_deletion_protection" {
  description = "Block deleting the load balancer through the API. Null means on in prod, off elsewhere."
  type        = bool
  default     = null
}

variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS. Leave null to create only HTTP."
  type        = string
  default     = null
}

variable "http_redirect_to_https" {
  description = "Whether HTTP should redirect to HTTPS when a certificate is configured."
  type        = bool
  default     = true
}

variable "route53" {
  description = "Optional Route53 alias record for the ALB."
  type = object({
    enabled                = bool
    hosted_zone_id         = optional(string)
    record_name            = optional(string)
    evaluate_target_health = optional(bool, true)
  })
  default = {
    enabled = false
  }
}

variable "enable_flow_logs" {
  description = "Send VPC flow logs to CloudWatch Logs. Null means on in prod, off elsewhere."
  type        = bool
  default     = null
}

variable "flow_logs_retention_days" {
  description = "Days to keep VPC flow logs in CloudWatch."
  type        = number
  default     = 30
}
