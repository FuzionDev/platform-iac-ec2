output "instance_id" {
  description = "EC2 instance ID."
  value       = aws_instance.this.id
}

output "private_ip" {
  description = "EC2 private IP."
  value       = aws_instance.this.private_ip
}

output "public_ip" {
  description = "EC2 public IP, or null when there is no public address."
  value       = local.public_ip == "" ? null : local.public_ip
}

output "elastic_ip" {
  description = "Elastic IP when create_eip is enabled."
  value       = try(aws_eip.this[0].public_ip, null)
}

output "security_group_id" {
  description = "Instance security group ID."
  value       = aws_security_group.instance.id
}

output "ssh_key_name" {
  description = "Key pair name attached to the instance."
  value       = local.instance_key_name
}

output "ssh_command" {
  description = "SSH command when a public IP and key name are available."
  value       = local.instance_key_name == null || local.public_ip == "" ? null : "ssh -i <path-to-private-key> ubuntu@${local.public_ip}"
}

output "ssm_command" {
  description = "Command to open a shell through SSM Session Manager when enabled."
  value       = var.enable_ssm ? "aws ssm start-session --target ${aws_instance.this.id}" : null
}
