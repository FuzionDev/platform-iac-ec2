variable "name_prefix" {
  description = "Prefix used for EC2 resource names."
  type        = string
}

variable "ami_id" {
  description = "Optional AMI ID. If null, the Ubuntu SSM parameter is used."
  type        = string
  default     = null
}

variable "ubuntu_ami_ssm_parameter" {
  description = "SSM parameter that resolves to the Ubuntu AMI ID."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID for the instance."
  type        = string
}

variable "subnet_tier" {
  description = "Subnet tier for the instance: public or private."
  type        = string
}

variable "associate_public_ip" {
  description = "Whether to associate a public IP with the instance when placed in a public subnet."
  type        = bool
}

variable "create_eip" {
  description = "Whether to allocate and attach an Elastic IP to the instance."
  type        = bool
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
}

variable "user_data" {
  description = "Optional EC2 user-data script."
  type        = string
  default     = null
}

variable "root_volume_size" {
  description = "Root EBS volume size in GiB."
  type        = number
}

variable "enable_ssm" {
  description = "Whether to attach an instance profile that allows AWS Systems Manager Session Manager access."
  type        = bool
  default     = true
}

variable "termination_protection" {
  description = "Whether to block instance termination through the API."
  type        = bool
  default     = false
}

variable "detailed_monitoring" {
  description = "Whether to enable one-minute CloudWatch metrics for the instance."
  type        = bool
  default     = false
}

variable "vpc_id" {
  description = "VPC ID."
  type        = string
}

variable "alb_security_group_id" {
  description = "Security group ID of the ALB."
  type        = string
}

variable "tags" {
  description = "Tags applied to supported resources."
  type        = map(string)
  default     = {}
}
