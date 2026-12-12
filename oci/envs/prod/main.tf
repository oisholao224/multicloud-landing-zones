terraform {
  required_version = ">= 1.6.0"
  backend "s3" {}
  required_providers {
    oci = { source = "oracle/oci", version = ">= 6.0, < 7.0" }
  }
}

locals {
  v = yamldecode(file("${path.module}/values.yaml"))
}

provider "oci" {
  region = local.v.region
}

module "network" {
  source                = "../../modules/network"
  name                  = local.v.name
  parent_compartment_id = local.v.tenancy_id
  child_compartments    = local.v.compartments
  vcn_cidr              = local.v.network.vcn_cidr
  public_subnet_cidr    = local.v.network.public_subnet_cidr
  private_subnet_cidr   = local.v.network.private_subnet_cidr
  admin_cidrs           = local.v.network.admin_cidrs
  freeform_tags         = local.v.freeform_tags
}

module "security" {
  source                  = "../../modules/security"
  name                    = local.v.name
  tenancy_id              = local.v.tenancy_id
  reporting_region        = local.v.region
  security_compartment_id = module.network.compartment_ids["security"]
  lz_compartment_id       = module.network.compartment_ids["lz"]
  group_policies          = local.v.security.group_policies
  freeform_tags           = local.v.freeform_tags
}

output "vcn_id" {
  value = module.network.vcn_id
}
