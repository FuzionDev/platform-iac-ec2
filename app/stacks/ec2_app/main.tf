locals {
  name_prefix = "${var.name}-${var.environment}"
  common_tags = merge(var.tags, {
    Environment = var.environment
    ManagedBy   = "terraspace"
    Project     = var.name
  })

  instance_subnet_ids = var.instance_subnet_tier == "private" ? module.network.private_subnet_ids : module.network.public_subnet_ids

  is_prod = var.environment == "prod"

  # Safe defaults in prod, easy-to-destroy ones elsewhere; explicit values in tfvars always win.
  termination_protection  = coalesce(var.termination_protection, local.is_prod)
  detailed_monitoring     = coalesce(var.detailed_monitoring, local.is_prod)
  alb_deletion_protection = coalesce(var.alb_deletion_protection, local.is_prod)
  enable_flow_logs        = coalesce(var.enable_flow_logs, local.is_prod)
}

module "network" {
  source = "../../modules/network"

  name_prefix              = local.name_prefix
  vpc_cidr                 = var.vpc_cidr
  availability_zones       = var.availability_zones
  public_subnet_cidrs      = var.public_subnet_cidrs
  private_subnet_cidrs     = var.private_subnet_cidrs
  enable_nat_gateway       = var.enable_nat_gateway
  single_nat_gateway       = var.single_nat_gateway
  enable_flow_logs         = local.enable_flow_logs
  flow_logs_retention_days = var.flow_logs_retention_days
  tags                     = local.common_tags
}

module "alb_security_group" {
  source = "../../modules/alb_security_group"

  name_prefix = local.name_prefix
  vpc_id      = module.network.vpc_id
  tags        = local.common_tags
}

module "instance" {
  source = "../../modules/ec2_instance"

  name_prefix              = local.name_prefix
  ami_id                   = var.ami_id
  ubuntu_ami_ssm_parameter = var.ubuntu_ami_ssm_parameter
  instance_type            = var.instance_type
  subnet_id                = local.instance_subnet_ids[0]
  subnet_tier              = var.instance_subnet_tier
  associate_public_ip      = var.associate_public_ip
  create_eip               = var.create_eip
  ssh_key_name             = var.ssh_key_name
  ssh_public_key           = var.ssh_public_key
  allowed_ssh_cidrs        = var.allowed_ssh_cidrs
  app_port                 = var.app_port
  user_data                = var.user_data
  root_volume_size         = var.root_volume_size
  enable_ssm               = var.enable_ssm
  termination_protection   = local.termination_protection
  detailed_monitoring      = local.detailed_monitoring
  vpc_id                   = module.network.vpc_id
  alb_security_group_id    = module.alb_security_group.security_group_id
  tags                     = local.common_tags
}

module "target_group" {
  source = "../../modules/instance_target_group"

  name_prefix       = local.name_prefix
  app_port          = var.app_port
  health_check_path = var.health_check_path
  instance_id       = module.instance.instance_id
  vpc_id            = module.network.vpc_id
  tags              = local.common_tags
}

module "alb" {
  source = "../../modules/alb"

  name_prefix            = local.name_prefix
  public_subnet_ids      = module.network.public_subnet_ids
  security_group_id      = module.alb_security_group.security_group_id
  target_group_arn       = module.target_group.target_group_arn
  certificate_arn        = var.certificate_arn
  http_redirect_to_https = var.http_redirect_to_https
  deletion_protection    = local.alb_deletion_protection
  tags                   = local.common_tags
}

module "dns" {
  source = "../../modules/route53_alias"

  route53       = var.route53
  alias_name    = module.alb.dns_name
  alias_zone_id = module.alb.zone_id
}
