# Compartment hierarchy + VCN with public/private subnets, IGW, NAT and Service Gateway.
resource "oci_identity_compartment" "lz" {
  compartment_id = var.parent_compartment_id
  name           = "${var.name}-lz"
  description    = "Landing zone for ${var.name}"
  enable_delete  = false
  freeform_tags  = var.freeform_tags
}

resource "oci_identity_compartment" "child" {
  for_each       = toset(var.child_compartments)
  compartment_id = oci_identity_compartment.lz.id
  name           = "${var.name}-${each.value}"
  description    = "${each.value} resources for ${var.name}"
  enable_delete  = false
  freeform_tags  = var.freeform_tags
}

locals {
  net_cmp = oci_identity_compartment.child["network"].id
}

data "oci_core_services" "all" {
  filter {
    name   = "name"
    values = ["All .* Services In Oracle Services Network"]
    regex  = true
  }
}

resource "oci_core_vcn" "this" {
  compartment_id = local.net_cmp
  cidr_blocks    = [var.vcn_cidr]
  display_name   = "${var.name}-vcn"
  dns_label      = substr(replace(var.name, "-", ""), 0, 15)
  freeform_tags  = var.freeform_tags
}

resource "oci_core_internet_gateway" "this" {
  compartment_id = local.net_cmp
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-igw"
  freeform_tags  = var.freeform_tags
}

resource "oci_core_nat_gateway" "this" {
  compartment_id = local.net_cmp
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-nat"
  freeform_tags  = var.freeform_tags
}

resource "oci_core_service_gateway" "this" {
  compartment_id = local.net_cmp
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-sgw"
  services {
    service_id = data.oci_core_services.all.services[0].id
  }
  freeform_tags = var.freeform_tags
}

resource "oci_core_route_table" "public" {
  compartment_id = local.net_cmp
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-public-rt"
  route_rules {
    destination       = "0.0.0.0/0"
    network_entity_id = oci_core_internet_gateway.this.id
  }
}

resource "oci_core_route_table" "private" {
  compartment_id = local.net_cmp
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-private-rt"
  route_rules {
    destination       = "0.0.0.0/0"
    network_entity_id = oci_core_nat_gateway.this.id
  }
  route_rules {
    destination       = data.oci_core_services.all.services[0].cidr_block
    destination_type  = "SERVICE_CIDR_BLOCK"
    network_entity_id = oci_core_service_gateway.this.id
  }
}

resource "oci_core_security_list" "public" {
  compartment_id = local.net_cmp
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-public-sl"
  ingress_security_rules {
    protocol = "6"
    source   = "0.0.0.0/0"
    tcp_options {
      min = 443
      max = 443
    }
  }
  egress_security_rules {
    protocol    = "all"
    destination = var.vcn_cidr
  }
}

resource "oci_core_security_list" "private" {
  compartment_id = local.net_cmp
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-private-sl"

  ingress_security_rules {
    protocol = "6"
    source   = var.public_subnet_cidr
    tcp_options {
      min = 8080
      max = 8080
    }
  }

  dynamic "ingress_security_rules" {
    for_each = var.admin_cidrs
    content {
      protocol = "6"
      source   = ingress_security_rules.value
      tcp_options {
        min = 22
        max = 22
      }
    }
  }

  egress_security_rules {
    protocol    = "all"
    destination = "0.0.0.0/0"
  }
}

resource "oci_core_subnet" "public" {
  compartment_id    = local.net_cmp
  vcn_id            = oci_core_vcn.this.id
  cidr_block        = var.public_subnet_cidr
  display_name      = "${var.name}-public"
  dns_label         = "pub"
  route_table_id    = oci_core_route_table.public.id
  security_list_ids = [oci_core_security_list.public.id]
  freeform_tags     = var.freeform_tags
}

resource "oci_core_subnet" "private" {
  compartment_id             = local.net_cmp
  vcn_id                     = oci_core_vcn.this.id
  cidr_block                 = var.private_subnet_cidr
  display_name               = "${var.name}-private"
  dns_label                  = "priv"
  prohibit_public_ip_on_vnic = true
  route_table_id             = oci_core_route_table.private.id
  security_list_ids          = [oci_core_security_list.private.id]
  freeform_tags              = var.freeform_tags
}
