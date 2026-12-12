# Hub-and-spoke network with central Log Analytics. Spokes peer only with the hub;
# shared services (firewall, bastion, gateway) live in the hub subnets.

resource "azurerm_resource_group" "hub" {
  name     = "${var.name}-hub-rg"
  location = var.location
  tags     = var.tags
}

resource "azurerm_log_analytics_workspace" "this" {
  name                = "${var.name}-law"
  location            = var.location
  resource_group_name = azurerm_resource_group.hub.name
  sku                 = "PerGB2018"
  retention_in_days   = var.log_retention_days
  tags                = var.tags
}

resource "azurerm_virtual_network" "hub" {
  name                = "${var.name}-hub-vnet"
  location            = var.location
  resource_group_name = azurerm_resource_group.hub.name
  address_space       = var.hub.address_space
  tags                = var.tags
}

resource "azurerm_subnet" "hub" {
  for_each             = var.hub.subnets
  name                 = each.key
  resource_group_name  = azurerm_resource_group.hub.name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [each.value]
}

# ---- Spokes -----------------------------------------------------------------
resource "azurerm_resource_group" "spoke" {
  for_each = var.spokes
  name     = "${var.name}-${each.key}-rg"
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "spoke" {
  for_each            = var.spokes
  name                = "${var.name}-${each.key}-vnet"
  location            = var.location
  resource_group_name = azurerm_resource_group.spoke[each.key].name
  address_space       = each.value.address_space
  tags                = var.tags
}

locals {
  spoke_subnets = merge([
    for s, cfg in var.spokes : {
      for sn, cidr in cfg.subnets : "${s}/${sn}" => { spoke = s, name = sn, cidr = cidr, ports = cfg.allow_inbound_from_hub_ports }
    }
  ]...)
}

resource "azurerm_subnet" "spoke" {
  for_each             = local.spoke_subnets
  name                 = each.value.name
  resource_group_name  = azurerm_resource_group.spoke[each.value.spoke].name
  virtual_network_name = azurerm_virtual_network.spoke[each.value.spoke].name
  address_prefixes     = [each.value.cidr]
}

resource "azurerm_network_security_group" "spoke" {
  for_each            = local.spoke_subnets
  name                = "${var.name}-${replace(each.key, "/", "-")}-nsg"
  location            = var.location
  resource_group_name = azurerm_resource_group.spoke[each.value.spoke].name
  tags                = var.tags

  dynamic "security_rule" {
    for_each = length(each.value.ports) > 0 ? [1] : []
    content {
      name                       = "allow-from-hub"
      priority                   = 200
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_address_prefixes    = var.hub.address_space
      source_port_range          = "*"
      destination_address_prefix = each.value.cidr
      destination_port_ranges    = each.value.ports
    }
  }

  security_rule {
    name                       = "deny-internet-inbound"
    priority                   = 4000
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_address_prefix      = "Internet"
    source_port_range          = "*"
    destination_address_prefix = "*"
    destination_port_range     = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "spoke" {
  for_each                  = local.spoke_subnets
  subnet_id                 = azurerm_subnet.spoke[each.key].id
  network_security_group_id = azurerm_network_security_group.spoke[each.key].id
}

resource "azurerm_monitor_diagnostic_setting" "nsg" {
  for_each                   = local.spoke_subnets
  name                       = "to-law"
  target_resource_id         = azurerm_network_security_group.spoke[each.key].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id
  enabled_log {
    category_group = "allLogs"
  }
}

resource "azurerm_virtual_network_peering" "hub_to_spoke" {
  for_each                  = var.spokes
  name                      = "hub-to-${each.key}"
  resource_group_name       = azurerm_resource_group.hub.name
  virtual_network_name      = azurerm_virtual_network.hub.name
  remote_virtual_network_id = azurerm_virtual_network.spoke[each.key].id
  allow_forwarded_traffic   = true
  allow_gateway_transit     = true
}

resource "azurerm_virtual_network_peering" "spoke_to_hub" {
  for_each                  = var.spokes
  name                      = "${each.key}-to-hub"
  resource_group_name       = azurerm_resource_group.spoke[each.key].name
  virtual_network_name      = azurerm_virtual_network.spoke[each.key].name
  remote_virtual_network_id = azurerm_virtual_network.hub.id
  allow_forwarded_traffic   = true
}
