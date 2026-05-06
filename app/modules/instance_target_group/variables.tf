variable "name_prefix" {
  description = "Prefix used for target group names."
  type        = string
}

variable "app_port" {
  description = "Application port on the instance."
  type        = number
}

variable "health_check_path" {
  description = "ALB target group health check path."
  type        = string
}

variable "instance_id" {
  description = "EC2 instance ID to attach."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID."
  type        = string
}

variable "tags" {
  description = "Tags applied to supported resources."
  type        = map(string)
  default     = {}
}
