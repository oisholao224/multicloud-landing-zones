variable "name" {
  description = "Name prefix."
  type        = string
}

variable "trail_bucket_name" {
  description = "Globally unique S3 bucket for CloudTrail logs."
  type        = string
}

variable "log_retention_days" {
  description = "Days before CloudTrail objects expire."
  type        = number
}

variable "security_hub_standards" {
  description = "Security Hub standards ARNs suffixes to enable, e.g. cis-aws-foundations-benchmark/v/1.4.0."
  type        = list(string)
}

variable "password_policy" {
  description = "IAM account password policy."
  type = object({
    minimum_length = number
    max_age_days   = number
    reuse_prevent  = number
  })
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
}
