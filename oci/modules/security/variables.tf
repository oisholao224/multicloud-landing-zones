variable "name" {
  description = "Name prefix."
  type        = string
}

variable "tenancy_id" {
  description = "Tenancy OCID (Cloud Guard is configured at tenancy level)."
  type        = string
}

variable "reporting_region" {
  description = "Cloud Guard reporting region."
  type        = string
}

variable "security_compartment_id" {
  description = "Compartment for the vault and keys."
  type        = string
}

variable "lz_compartment_id" {
  description = "Landing-zone compartment monitored by Cloud Guard and scoped by IAM policies."
  type        = string
}

variable "group_policies" {
  description = "IAM group name => list of policy verbs/resources in the LZ compartment."
  type        = map(list(string))
}

variable "freeform_tags" {
  description = "Tags applied to every resource."
  type        = map(string)
}
