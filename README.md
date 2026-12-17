# platform-iac EC2

Terraspace/Terraform infrastructure for a generalized AWS EC2 Ubuntu application deployment.

Prefer plain Terraform without Ruby? See [platform-iac-ec2-terraform](https://github.com/FuzionDev/platform-iac-ec2-terraform), the same stack driven by `terraform` and a Makefile.

## What This Provides

The `ec2_app` stack provisions:

- VPC, public/private subnets, Internet Gateway and route tables. A NAT gateway is off by default, since the instance runs in a public subnet; set `enable_nat_gateway = true` if you move it to a private subnet (about $33 a month).
- ALB security group.
- Ubuntu EC2 instance security group.
- Optional SSH key pair creation.
- Optional SSH ingress from explicit CIDR blocks.
- Ubuntu 24.04 LTS EC2 instance (latest Canonical AMI from SSM, or your own `ami_id`) with user-data bootstrap, an encrypted gp3 root volume and IMDSv2 required.
- Instance profile for AWS Systems Manager Session Manager, so shell access does not need port 22.
- Optional Elastic IP.
- Instance target group and target attachment.
- Shared ALB with HTTP and optional HTTPS listener, dropping requests with invalid headers.
- Prod defaults: instance termination protection, detailed monitoring, VPC flow logs and ALB deletion protection are on when `TS_ENV=prod`.
- Optional Route53 alias record.
- Connection and ALB outputs.

Use this template when you want one VM-style application host bootstrapped by a bash script.

## Layout

```text
app/
  modules/
    alb/
    alb_security_group/
    ec2_instance/
    instance_target_group/
    network/
    route53_alias/
  stacks/
    ec2_app/
config/
  terraform/provider.tf
  stacks/ec2_app/tfvars/
```

Terraspace layers tfvars from `config/stacks/ec2_app/tfvars`. For example, `TS_ENV=dev terraspace up ec2_app` uses `base.tfvars` plus `dev.tfvars`.

## Deploy

```bash
bundle install
aws sts get-caller-identity
TS_ENV=dev terraspace plan ec2_app
TS_ENV=dev terraspace up ec2_app
```

The EC2 stack accepts a `user_data` bash script. The starter tfvars installs Nginx and writes a simple health page.

With `enable_ssm = true` (the default) the instance gets an instance profile for Session Manager, and the `ssm_command` output gives the command:

```bash
aws ssm start-session --target <instance-id>
```

To use SSH instead, provide a key and restrict ingress:

```hcl
ssh_key_name      = "platform-dev"
ssh_public_key    = "ssh-ed25519 AAAA..."
allowed_ssh_cidrs = ["203.0.113.10/32"]
```

For HTTPS, set `certificate_arn`. HTTP redirects to HTTPS by default. For DNS, set:

```hcl
route53 = {
  enabled        = true
  hosted_zone_id = "Z1234567890"
  record_name    = "app.example.com"
}
```

Outputs include `alb_dns_name`, `route53_record`, `instance_public_ip`, `elastic_ip`, `ssh_key_name`, `ssh_command` and `ssm_command`.

## Prod defaults

These settings default to `null`, which means on in `prod` and off everywhere else. Set them in tfvars to override:

```hcl
termination_protection  = true   # block terminating the instance through the API
detailed_monitoring     = true   # one-minute CloudWatch metrics
alb_deletion_protection = true   # block deleting the load balancer
enable_flow_logs        = true   # VPC flow logs to CloudWatch
```

To destroy a prod environment, set them to `false` and apply first.

VPC flow logs go to the CloudWatch log group `/vpc/<name>-<env>/flow-logs` and are kept for `flow_logs_retention_days` (30 by default). They cost about $0.50 per GB ingested, usually a few dollars a month for a small app.

Findings that are by design in a public web template (internet-facing load balancer, HTTP before a certificate is set, outbound access to any address) are listed with reasons in `.trivyignore`, and Trivy scans the prod configuration.

## CI

`.github/workflows/ec2-platform.yml` checks formatting and builds and validates the stack for dev and prod on every pull request. `trivy.yml` runs a report-only Trivy scan whose findings appear in the Security tab. Plan and apply run on manual dispatch through a GitHub OIDC role: set the repository variable `AWS_ROLE_TO_ASSUME` (and optionally `AWS_REGION`), and add required reviewers to the `prod` environment.

## Validation

```bash
terraform fmt -check -recursive app config
TS_ENV=dev TS_VERSION_CHECK=0 bundle exec terraspace build ec2_app
```
