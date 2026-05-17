moved {
  from = aws_s3_bucket.terraform-eks-state-bucket
  to   = aws_s3_bucket.terraform_state
}

moved {
  from = aws_s3_bucket_versioning.terraform-eks-state-bucket-versioning
  to   = aws_s3_bucket_versioning.terraform_state
}

moved {
  from = aws_s3_bucket_server_side_encryption_configuration.terraform-eks-state-bucket-server-side-encryption-configuration
  to   = aws_s3_bucket_server_side_encryption_configuration.terraform_state
}

moved {
  from = aws_dynamodb_table.terraform-eks-state-lock-table
  to   = aws_dynamodb_table.terraform_state_lock
}
