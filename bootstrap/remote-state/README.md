# Shared Terraform remote state

Platform-level backend used by **all** Terraform projects in this repository. One S3 bucket and one DynamoDB lock table isolate state by **S3 object key**, not by duplicating infrastructure per project.

## Resources

| Resource | Purpose |
|----------|---------|
| S3 bucket | Versioned, encrypted state storage for every stack |
| DynamoDB | Centralized state locking (`LockID` per state file) |
| KMS key | Optional dedicated encryption for state objects |
| Bucket policy | Denies non-TLS access |

## State key convention

```
s3://{bucket}/{project}/{environment}/terraform.tfstate
```

| Project | Example key |
|---------|-------------|
| EC2 | `ec2/dev/terraform.tfstate` |
| EKS | `eks/dev/terraform.tfstate` |
| New stack | `{project}/{env}/terraform.tfstate` |

## Apply (once per account/region)

```bash
cd bootstrap/remote-state
terraform init
terraform plan
terraform apply
```

Use a **globally unique** bucket name if the default is taken:

```bash
terraform apply -var='state_bucket_name=my-org-terraform-state-unique'
```

Note the outputs — every project’s `backend.hcl` uses the same `bucket`, `region`, and `dynamodb_table`, with a **different** `key`.

```bash
terraform output
```

## Wire a project

1. Copy shared settings from `config/backend.shared.hcl.example` (repo root).
2. Set a unique `key` for that project/environment.
3. Initialize:

```bash
cd ec2-instance
terraform init -backend-config=environments/dev/backend.hcl
```

## IAM (minimum)

Principals running Terraform need:

- `s3:ListBucket` on the state bucket
- `s3:GetObject`, `s3:PutObject`, `s3:DeleteObject` on `arn:aws:s3:::BUCKET/*`
- `dynamodb:GetItem`, `dynamodb:PutItem`, `dynamodb:DeleteItem` on the lock table
- `kms:Decrypt`, `kms:GenerateDataKey` on the state KMS key (if enabled)

## Migrating from per-project buckets

If you previously used separate EC2/EKS state buckets:

1. Apply this shared bootstrap.
2. Copy state objects into the new bucket under the key convention above, **or** run `terraform init -migrate-state` per project after updating `backend.hcl`.
3. Retire old buckets when no longer referenced.

This stack uses **local state** in this directory only.
