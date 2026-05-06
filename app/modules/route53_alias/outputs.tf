output "record_fqdn" {
  description = "Route53 record FQDN when enabled."
  value       = try(aws_route53_record.this[0].fqdn, null)
}
