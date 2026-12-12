output "compartment_ids" {
  value = merge({ lz = oci_identity_compartment.lz.id }, { for k, c in oci_identity_compartment.child : k => c.id })
}

output "vcn_id" {
  value = oci_core_vcn.this.id
}

output "subnet_ids" {
  value = { public = oci_core_subnet.public.id, private = oci_core_subnet.private.id }
}
