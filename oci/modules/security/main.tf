# Cloud Guard, customer-managed encryption keys, and least-privilege IAM groups.
resource "oci_cloud_guard_cloud_guard_configuration" "this" {
  compartment_id   = var.tenancy_id
  reporting_region = var.reporting_region
  status           = "ENABLED"
}

data "oci_cloud_guard_detector_recipes" "oracle" {
  compartment_id = var.tenancy_id
  depends_on     = [oci_cloud_guard_cloud_guard_configuration.this]
}

resource "oci_cloud_guard_target" "lz" {
  compartment_id       = var.lz_compartment_id
  display_name         = "${var.name}-lz-target"
  target_resource_id   = var.lz_compartment_id
  target_resource_type = "COMPARTMENT"

  dynamic "target_detector_recipes" {
    for_each = [for r in data.oci_cloud_guard_detector_recipes.oracle.detector_recipe_collection[0].items : r if r.owner == "ORACLE"]
    content {
      detector_recipe_id = target_detector_recipes.value.id
    }
  }
  freeform_tags = var.freeform_tags
}

resource "oci_kms_vault" "this" {
  compartment_id = var.security_compartment_id
  display_name   = "${var.name}-vault"
  vault_type     = "DEFAULT"
  freeform_tags  = var.freeform_tags
}

resource "oci_kms_key" "data" {
  compartment_id      = var.security_compartment_id
  display_name        = "${var.name}-data-key"
  management_endpoint = oci_kms_vault.this.management_endpoint
  protection_mode     = "HSM"
  key_shape {
    algorithm = "AES"
    length    = 32
  }
  freeform_tags = var.freeform_tags
}

resource "oci_identity_group" "this" {
  for_each       = var.group_policies
  compartment_id = var.tenancy_id
  name           = "${var.name}-${each.key}"
  description    = "${each.key} for ${var.name}"
  freeform_tags  = var.freeform_tags
}

data "oci_identity_compartment" "lz" {
  id = var.lz_compartment_id
}

resource "oci_identity_policy" "this" {
  for_each       = var.group_policies
  compartment_id = var.lz_compartment_id
  name           = "${var.name}-${each.key}-policy"
  description    = "Least-privilege grants for ${each.key}"
  statements = [
    for s in each.value : "Allow group ${oci_identity_group.this[each.key].name} to ${s} in compartment ${data.oci_identity_compartment.lz.name}"
  ]
  freeform_tags = var.freeform_tags
}
