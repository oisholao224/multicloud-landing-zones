# Subscription guardrails: Azure Policy, Defender for Cloud, and a cost budget.
locals {
  scope = "/subscriptions/${var.subscription_id}"
  builtin = {
    allowed_locations     = "/providers/Microsoft.Authorization/policyDefinitions/e56962a6-4747-49cd-b67b-bf8b01975c4c"
    require_tag_on_rg     = "/providers/Microsoft.Authorization/policyDefinitions/96670d01-0a4d-4649-9c89-2d3abc0a5025"
    microsoft_cloud_bench = "/providers/Microsoft.Authorization/policySetDefinitions/1f3afdf9-d0c9-4c3d-847f-89da613e70a8"
  }
}

resource "azurerm_subscription_policy_assignment" "allowed_locations" {
  name                 = "${var.name}-allowed-locations"
  subscription_id      = local.scope
  policy_definition_id = local.builtin.allowed_locations
  parameters           = jsonencode({ listOfAllowedLocations = { value = var.allowed_locations } })
}

resource "azurerm_subscription_policy_assignment" "require_tag" {
  for_each             = toset(var.required_tags)
  name                 = "${var.name}-require-tag-${each.value}"
  subscription_id      = local.scope
  policy_definition_id = local.builtin.require_tag_on_rg
  parameters           = jsonencode({ tagName = { value = each.value } })
}

resource "azurerm_subscription_policy_assignment" "benchmark" {
  name                 = "${var.name}-mcsb"
  display_name         = "Microsoft Cloud Security Benchmark (audit)"
  subscription_id      = local.scope
  policy_definition_id = local.builtin.microsoft_cloud_bench
}

resource "azurerm_security_center_subscription_pricing" "this" {
  for_each      = toset(var.defender_plans)
  tier          = "Standard"
  resource_type = each.value
}

resource "azurerm_consumption_budget_subscription" "this" {
  name            = "${var.name}-monthly"
  subscription_id = local.scope
  amount          = var.budget.amount
  time_grain      = "Monthly"

  time_period {
    start_date = var.budget.start_date
  }

  dynamic "notification" {
    for_each = var.budget.thresholds
    content {
      enabled        = true
      threshold      = notification.value
      operator       = "GreaterThanOrEqualTo"
      threshold_type = notification.value > 100 ? "Forecasted" : "Actual"
      contact_emails = var.budget.contact_emails
    }
  }
}
