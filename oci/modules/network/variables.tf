variable "name" {
  description = "Name prefix."
  type        = string
}

variable "parent_compartment_id" {
  description = "Tenancy or parent compartment OCID."
  type        = string
}

variable "child_compartments" {
  description = "Compartments to create under the landing-zone compartment (e.g. network, security, apps)."
  type        = list(string)
}

variable "vcn_cidr" {
  description = "VCN CIDR."
  type        = string
}

variable "public_subnet_cidr" {
  description = "Public (load balancer) subnet CIDR."
  type        = string
}

variable "private_subnet_cidr" {
  description = "Private (app) subnet CIDR."
  type        = string
}

variable "admin_cidrs" {
  description = "CIDRs allowed SSH into the private subnet (via bastion/VPN)."
  type        = list(string)
}

variable "freeform_tags" {
  description = "Tags applied to every resource."
  type        = map(string)
}
