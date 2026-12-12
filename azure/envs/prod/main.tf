terraform {
  required_version = ">= 1.6.0"
  backend "azurerm" {}
  required_providers {
    azurerm = { source = "hashicorp/azurerm", version = ">= 4.0, < 5.0" }
  }
}

locals {
  v = yamldecode(file("${path.module}/values.yaml"))
}

provider "azurerm" {
  features {}
  subscription_id = local.v.subscription_id
}

module "network" {
  source             = "../../modules/hub-spoke"
  name               = local.v.name
  location           = local.v.location
  log_retention_days = local.v.log_retention_days
  hub                = local.v.hub
  spokes             = local.v.spokes
  tags               = local.v.tags
}

module "governance" {
  source            = "../../modules/governance"
  name              = local.v.name
  subscription_id   = local.v.subscription_id
  allowed_locations = local.v.governance.allowed_locations
  required_tags     = local.v.governance.required_tags
  defender_plans    = local.v.governance.defender_plans
  budget            = local.v.governance.budget
}

output "hub_vnet_id" {
  value = module.network.hub_vnet_id
}
