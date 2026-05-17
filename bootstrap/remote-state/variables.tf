variable "aws_region" {
  description = "AWS region for the shared state bucket and lock table."
  type        = string
  default     = "us-east-1"
}

variable "organization_name" {
  description = "Organization or platform name used in tags and naming."
  type        = string
  default     = "devops-demo"
}

variable "state_bucket_name" {
  description = "Globally unique S3 bucket name for all Terraform state files."
  type        = string
  default     = "devops-terraform-state-pl"

  validation {
    condition     = length(var.state_bucket_name) >= 3 && length(var.state_bucket_name) <= 63
    error_message = "state_bucket_name must be between 3 and 63 characters."
  }
}

variable "state_lock_table_name" {
  description = "DynamoDB table name for Terraform state locking (shared across projects)."
  type        = string
  default     = "devops-terraform-state-lock"
}

variable "enable_kms_encryption" {
  description = "Use a dedicated KMS key for state bucket encryption."
  type        = bool
  default     = true
}

variable "enable_point_in_time_recovery" {
  description = "Enable DynamoDB point-in-time recovery for the lock table."
  type        = bool
  default     = true
}

variable "state_retention_days" {
  description = "Days to retain noncurrent state object versions (0 disables lifecycle expiration)."
  type        = number
  default     = 90

  validation {
    condition     = var.state_retention_days >= 0
    error_message = "state_retention_days must be >= 0."
  }
}
