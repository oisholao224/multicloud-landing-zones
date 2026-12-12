variable "name" {
  description = "Name prefix, e.g. acme-prod."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "log_retention_days" {
  description = "Log Analytics retention."
  type        = number
}

variable "hub" {
  description = "Hub VNet address space and subnets (name => CIDR)."
  type = object({
    address_space = list(string)
    subnets       = map(string)
  })
}

variable "spokes" {
  description = "Spoke name => address space, subnets and inbound allow rules."
  type = map(object({
    address_space                = list(string)
    subnets                      = map(string)
    allow_inbound_from_hub_ports = optional(list(string), [])
  }))
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
}
