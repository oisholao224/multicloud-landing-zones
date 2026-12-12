# Backend values can't be variables, so they are passed at init time from values.yaml:
#   ../../../scripts/init-backend.sh aws/envs/prod
terraform {
  required_version = ">= 1.6.0"
  backend "s3" {}
  required_providers {
    aws = { source = "hashicorp/aws", version = ">= 5.50, < 6.0" }
  }
}

locals {
  v = yamldecode(file("${path.module}/values.yaml"))
}

provider "aws" {
  region = local.v.region
  default_tags {
    tags = local.v.tags
  }
}

module "vpc" {
  source                  = "../../modules/vpc"
  name                    = local.v.name
  cidr                    = local.v.vpc.cidr
  azs                     = local.v.vpc.azs
  subnet_newbits          = local.v.vpc.subnet_newbits
  single_nat_gateway      = local.v.vpc.single_nat_gateway
  flow_log_retention_days = local.v.vpc.flow_log_retention_days
  tags                    = local.v.tags
}

module "security_baseline" {
  source                 = "../../modules/security-baseline"
  name                   = local.v.name
  trail_bucket_name      = local.v.security.trail_bucket_name
  log_retention_days     = local.v.security.log_retention_days
  security_hub_standards = local.v.security.security_hub_standards
  password_policy        = local.v.security.password_policy
  tags                   = local.v.tags
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "subnet_ids" {
  value = module.vpc.subnet_ids
}
