terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Network Module
module "network" {
  source = "./modules/network"

  vpc_cidr         = var.vpc_cidr
  num_competitors  = var.num_competitors
}

# Security Module
module "security" {
  source = "./modules/security"

  vpc_id           = module.network.vpc_id
  allowed_cidr     = var.allowed_cidr
  num_competitors  = var.num_competitors
  subnet_cidrs     = module.network.subnet_cidrs
}

# Compute Module
module "compute" {
  source = "./modules/compute"

  num_competitors             = var.num_competitors
  subnet_ids                  = module.network.subnet_ids
  windows_sg_id               = module.security.windows_sg_id
  ubuntu_sg_id                = module.security.ubuntu_sg_id
  intra_subnet_sg_ids         = module.security.intra_subnet_sg_ids
  dc_ami                      = var.dc_ami
  win_client_ami              = var.win_client_ami
  linux_client_ami            = var.linux_client_ami
  dc_instance_type            = var.dc_instance_type
  win_client_instance_type    = var.win_client_instance_type
  linux_client_instance_type  = var.linux_client_instance_type
  key_pair_name               = var.key_pair_name

  depends_on = [module.network, module.security]
}
