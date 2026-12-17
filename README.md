# platform-iac EC2

Terraspace/Terraform infrastructure for a generalized AWS EC2 Ubuntu application deployment.

Prefer plain Terraform without Ruby? See [platform-iac-ec2-terraform](https://github.com/FuzionDev/platform-iac-ec2-terraform), the same stack driven by `terraform` and a Makefile.

## What This Provides

The `ec2_app` stack provisions:

- VPC, public/private subnets, Internet Gateway, route tables, and optional NAT.
- ALB security group.
- Ubuntu EC2 instance security group.
- Optional SSH key pair creation.
- Optional SSH ingress from explicit CIDR blocks.
- Ubuntu EC2 instance with user-data bootstrap.
- Optional Elastic IP.
- Instance target group and target attachment.
- Shared ALB with HTTP and optional HTTPS listener.
- Optional Route53 alias record.
- Connection and ALB outputs.

Use this branch when you want one VM-style application host bootstrapped by a bash script.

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

To enable SSH, provide a key and restrict ingress:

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

Outputs include `alb_dns_name`, `route53_record`, `instance_public_ip`, `elastic_ip`, `ssh_key_name`, and `ssh_command`.

## Validation

```bash
terraform fmt -recursive
TS_ENV=dev terraspace build ec2_app
```
