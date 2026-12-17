variable "name_prefix" {
  description = "Prefix used for ALB resource names."
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs for the ALB."
  type        = list(string)
}

variable "security_group_id" {
  description = "ALB security group ID."
  type        = string
}

variable "target_group_arn" {
  description = "Default target group ARN."
  type        = string
}

variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS."
  type        = string
  default     = null
}

variable "http_redirect_to_https" {
  description = "Whether HTTP should redirect to HTTPS when a certificate is configured."
  type        = bool
  default     = true
}

variable "deletion_protection" {
  description = "Whether to block deleting the load balancer through the API."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to supported resources."
  type        = map(string)
  default     = {}
}
