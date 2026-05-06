variable "route53" {
  description = "Optional Route53 alias record configuration."
  type = object({
    enabled                = bool
    hosted_zone_id         = optional(string)
    record_name            = optional(string)
    evaluate_target_health = optional(bool, true)
  })
}

variable "alias_name" {
  description = "Alias target DNS name."
  type        = string
}

variable "alias_zone_id" {
  description = "Alias target hosted zone ID."
  type        = string
}
