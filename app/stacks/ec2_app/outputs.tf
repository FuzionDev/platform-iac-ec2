output "vpc_id" {
  description = "VPC ID."
  value       = module.network.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs."
  value       = module.network.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs."
  value       = module.network.private_subnet_ids
}

output "instance_id" {
  description = "EC2 instance ID."
  value       = module.instance.instance_id
}

output "instance_private_ip" {
  description = "EC2 private IP."
  value       = module.instance.private_ip
}

output "instance_public_ip" {
  description = "EC2 public IP. This is null when the instance has no public address."
  value       = module.instance.public_ip
}

output "elastic_ip" {
  description = "Elastic IP when create_eip is enabled."
  value       = module.instance.elastic_ip
}

output "alb_dns_name" {
  description = "Application Load Balancer DNS name."
  value       = module.alb.dns_name
}

output "alb_zone_id" {
  description = "Application Load Balancer hosted zone ID."
  value       = module.alb.zone_id
}

output "route53_record" {
  description = "Route53 record name when enabled."
  value       = module.dns.record_fqdn
}

output "ssh_key_name" {
  description = "Key pair name attached to the instance."
  value       = module.instance.ssh_key_name
}

output "ssm_command" {
  description = "Command to open a shell through SSM Session Manager when enabled."
  value       = module.instance.ssm_command
}

output "ssh_command" {
  description = "SSH command when a public IP and key name are available."
  value       = module.instance.ssh_command
}
