variable "name" {
  type = string
}

variable "keep_last_images" {
  description = "Lifecycle: keep this many tagged images."
  type        = number
  default     = 30
}

variable "untagged_expiry_days" {
  type    = number
  default = 7
}

variable "kms_key_arn" {
  description = "KMS key for image encryption. Null = AES256."
  type        = string
  default     = null
}

variable "pull_principal_arns" {
  description = "Extra IAM principals (e.g. other accounts) allowed to pull."
  type        = list(string)
  default     = []
}

variable "tags" {
  type    = map(string)
  default = {}
}
