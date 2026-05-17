locals {
  common_tags = {
    Organization = var.organization_name
    ManagedBy    = "terraform"
    Component    = "remote-state"
    Purpose      = "shared-terraform-state"
  }

  sse_algorithm = var.enable_kms_encryption ? "aws:kms" : "AES256"
  kms_key_arn   = var.enable_kms_encryption ? aws_kms_key.state[0].arn : null
}
