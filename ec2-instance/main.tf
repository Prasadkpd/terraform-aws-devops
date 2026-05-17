module "ssh_key" {
  source = "./modules/ssh-key"

  key_name           = local.key_pair_name
  private_key_path   = local.private_key_path
  tags               = merge(local.common_tags, { Name = local.key_pair_name })
}

module "network" {
  source = "./modules/network"

  name_prefix        = local.name_prefix
  ssh_allowed_cidr   = var.ssh_allowed_cidr
  vpc_id             = var.vpc_id
  subnet_id          = var.subnet_id
  tags               = local.common_tags
}

module "ec2" {
  source = "./modules/ec2"

  name                 = local.instance_name
  instance_type        = var.instance_type
  ami_id               = var.ami_id
  key_name             = module.ssh_key.key_pair_name
  subnet_id            = module.network.subnet_id
  security_group_ids   = [module.network.security_group_id]
  associate_public_ip  = var.associate_public_ip
  tags                 = local.common_tags
}
