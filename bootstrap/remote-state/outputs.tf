output "state_bucket_name" {
  description = "Shared S3 bucket for all Terraform state files."
  value       = aws_s3_bucket.terraform_state.id
}

output "state_bucket_arn" {
  description = "ARN of the shared state bucket."
  value       = aws_s3_bucket.terraform_state.arn
}

output "state_lock_table_name" {
  description = "Shared DynamoDB table for state locking."
  value       = aws_dynamodb_table.terraform_state_lock.name
}

output "state_lock_table_arn" {
  description = "ARN of the shared lock table."
  value       = aws_dynamodb_table.terraform_state_lock.arn
}

output "kms_key_arn" {
  description = "KMS key ARN for state encryption (null when KMS is disabled)."
  value       = try(aws_kms_key.state[0].arn, null)
}

output "aws_region" {
  description = "Region where state resources are deployed."
  value       = var.aws_region
}

output "state_key_prefixes" {
  description = "Recommended S3 key prefixes per project (append {env}/terraform.tfstate)."
  value = {
    ec2 = "ec2"
    eks = "eks"
  }
}

output "backend_shared_config" {
  description = "Shared backend settings to copy into each project's backend.hcl."
  value = {
    bucket         = aws_s3_bucket.terraform_state.id
    region         = var.aws_region
    dynamodb_table = aws_dynamodb_table.terraform_state_lock.name
    encrypt        = true
    kms_key_id     = local.kms_key_arn
  }
}
