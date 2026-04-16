variable "role_name" {
  description = "Name of the IAM role to create"
  type        = string
}

variable "role_description" {
  description = "Description for the IAM role"
  type        = string
  default     = ""
}

variable "oidc_provider_arn" {
  description = "ARN of the EKS cluster OIDC provider"
  type        = string
}

variable "oidc_provider_url" {
  description = "URL of the EKS cluster OIDC provider (without https://)"
  type        = string
}

variable "namespace" {
  description = "Kubernetes namespace of the service account"
  type        = string
}

variable "service_account_name" {
  description = "Name of the Kubernetes service account"
  type        = string
}

variable "additional_service_accounts" {
  description = "Additional service accounts (namespace + name) to trust in the same role"
  type = list(object({
    namespace            = string
    service_account_name = string
  }))
  default = []
}

variable "policy_arns" {
  description = "List of IAM managed policy ARNs to attach to the role"
  type        = list(string)
  default     = []
}

variable "inline_policy" {
  description = "Inline IAM policy JSON document to attach (leave empty to skip)"
  type        = string
  default     = ""
}

variable "role_path" {
  description = "IAM path for the role"
  type        = string
  default     = "/"
}

variable "max_session_duration" {
  description = "Maximum session duration in seconds (3600–43200)"
  type        = number
  default     = 3600
}

variable "create_kubernetes_service_account" {
  description = "Whether to output a Kubernetes ServiceAccount manifest (informational only)"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags to apply to the IAM role"
  type        = map(string)
  default     = {}
}
