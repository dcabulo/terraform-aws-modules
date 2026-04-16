variable "repositories" {
  description = "Map of ECR repository configurations keyed by logical name"
  type = map(object({
    name                 = string
    image_tag_mutability = optional(string, "IMMUTABLE")
    scan_on_push         = optional(bool, true)
    force_delete         = optional(bool, false)
    encryption_type      = optional(string, "AES256")
    kms_key              = optional(string)

    # Lifecycle policy settings
    lifecycle_policy = optional(object({
      tagged_image_count   = optional(number, 10)
      untagged_image_days  = optional(number, 14)
      keep_prefixes        = optional(list(string), ["prod-", "stable-"])
    }))

    # Cross-account pull access
    allowed_read_principals = optional(list(string), [])
    allowed_push_principals = optional(list(string), [])

    tags = optional(map(string), {})
  }))
}

variable "tags" {
  description = "Tags to apply to all repositories"
  type        = map(string)
  default     = {}
}
