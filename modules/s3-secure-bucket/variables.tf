variable "name" {
  description = "Bucket name (globally unique)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$", var.name))
    error_message = "Bucket names must be 3-63 chars: lowercase letters, numbers, dots and hyphens."
  }
}

variable "kms_key_arn" {
  description = "KMS key for SSE-KMS. Leave null for SSE-S3 (AES256)."
  type        = string
  default     = null
}

variable "noncurrent_version_expiration_days" {
  description = "Delete old object versions after this many days."
  type        = number
  default     = 90
}

variable "access_log_bucket" {
  description = "Bucket that receives server access logs. Null disables access logging."
  type        = string
  default     = null
}

variable "force_destroy" {
  description = "Allow terraform destroy to delete a non-empty bucket. Keep false for real data."
  type        = bool
  default     = false
}

variable "tags" {
  type    = map(string)
  default = {}
}
