variable "role_name" {
  type = string
}

variable "github_repository" {
  description = "owner/repo allowed to assume the role, e.g. yotambt1/eks-gitops-platform."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", var.github_repository))
    error_message = "Use the form owner/repo."
  }
}

variable "allowed_refs" {
  description = "Which workflow runs may assume the role: branch refs (refs/heads/main), tags (refs/tags/v*) or environments (environment:production). Never use * here."
  type        = list(string)
  default     = ["refs/heads/main"]

  validation {
    condition     = length(var.allowed_refs) > 0 && !contains(var.allowed_refs, "*")
    error_message = "List at least one ref, and don't allow every ref with *."
  }
}

variable "create_oidc_provider" {
  description = "Create the GitHub OIDC provider. Set false if the account already has one (only one per account)."
  type        = bool
  default     = true
}

variable "oidc_provider_arn" {
  description = "Existing provider ARN when create_oidc_provider = false."
  type        = string
  default     = null
}

variable "managed_policy_arns" {
  description = "AWS managed or customer policies to attach."
  type        = list(string)
  default     = []
}

variable "inline_policy_json" {
  description = "Optional inline policy (JSON) with exactly the permissions the workflow needs."
  type        = string
  default     = null
}

variable "max_session_duration" {
  type    = number
  default = 3600
}

variable "tags" {
  type    = map(string)
  default = {}
}
