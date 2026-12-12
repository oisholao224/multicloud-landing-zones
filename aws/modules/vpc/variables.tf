variable "name" {
  description = "Name prefix, e.g. acme-prod."
  type        = string
}

variable "cidr" {
  description = "VPC CIDR."
  type        = string
}

variable "azs" {
  description = "Availability zones to spread subnets across."
  type        = list(string)
}

variable "subnet_newbits" {
  description = "Bits added to the VPC prefix for each subnet (e.g. 4 turns a /16 into /20s)."
  type        = number
}

variable "single_nat_gateway" {
  description = "One NAT for all AZs (cheaper, non-prod) vs one per AZ (HA)."
  type        = bool
}

variable "flow_log_retention_days" {
  description = "CloudWatch retention for VPC flow logs."
  type        = number
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
}
