# Remote state bootstrap

One-time Terraform stack that creates the S3 bucket and DynamoDB table used by the root EKS project for remote state and locking.

Apply this **before** the main cluster configuration if the bucket and table do not exist yet.

## Apply

```bash
cd bootstrap/remote-state
terraform init
terraform plan
terraform apply
```

Defaults match the backend in the root `versions.tf`:

- Bucket: `devops-demo-terraform-eks-state-bucket-pl`
- Lock table: `terraform-eks-state-lock-pl`
- Region: `us-east-1`

Override with `terraform.tfvars` or `-var` if needed.

## Outputs

| Output | Description |
|--------|-------------|
| `state_bucket_name` | S3 bucket for Terraform state |
| `state_lock_table_name` | DynamoDB table for state locking |

This stack uses **local state** in this directory. Do not commit `terraform.tfstate` files.
