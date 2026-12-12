output "vault_id" {
  value = oci_kms_vault.this.id
}

output "data_key_id" {
  value = oci_kms_key.data.id
}
