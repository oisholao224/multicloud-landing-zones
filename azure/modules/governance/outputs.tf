output "policy_assignment_ids" {
  value = concat([azurerm_subscription_policy_assignment.allowed_locations.id, azurerm_subscription_policy_assignment.benchmark.id], [for a in azurerm_subscription_policy_assignment.require_tag : a.id])
}
