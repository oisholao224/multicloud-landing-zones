variable "name" {
  description = "Name prefix."
  type        = string
}

variable "subscription_id" {
  description = "Subscription the guardrails apply to (GUID)."
  type        = string
}

variable "allowed_locations" {
  description = "Regions resources may be created in."
  type        = list(string)
}

variable "required_tags" {
  description = "Tag names every resource group must carry."
  type        = list(string)
}

variable "defender_plans" {
  description = "Defender for Cloud plans to set to Standard."
  type        = list(string)
}

variable "budget" {
  description = "Monthly subscription budget and alert recipients."
  type = object({
    amount         = number
    start_date     = string
    thresholds     = list(number)
    contact_emails = list(string)
  })
}
