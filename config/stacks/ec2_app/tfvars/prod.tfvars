environment = "prod"

tags = {
  Owner      = "platform"
  Repository = "platform-iac-ec2"
  Env        = "prod"
}

# Set certificate_arn and route53 records for a production domain.
# Restrict allowed_ssh_cidrs to known addresses, or leave it empty and use SSM.
