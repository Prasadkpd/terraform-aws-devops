# Multi-project state layout

## Overview

```
Account / Region
└── S3: devops-terraform-state-pl          (one bucket)
    ├── ec2/dev/terraform.tfstate          (EC2 stack)
    ├── ec2/prod/terraform.tfstate
    ├── eks/dev/terraform.tfstate          (EKS stack)
    └── eks/prod/terraform.tfstate
└── DynamoDB: devops-terraform-state-lock  (one table, many locks)
```

## Adding a new project

1. Bootstrap is already applied (`bootstrap/remote-state`).
2. Create `environments/{env}/backend.hcl` in your project:

```hcl
bucket         = "devops-terraform-state-pl"
key            = "my-app/dev/terraform.tfstate"
region         = "us-east-1"
dynamodb_table = "devops-terraform-state-lock"
encrypt        = true
```

3. Run `terraform init -backend-config=environments/dev/backend.hcl`.

## Rules

- **Never** share the same `key` between two stacks.
- Use `{project}/{environment}/terraform.tfstate` for clarity.
- Do not commit `backend.hcl` or `terraform.tfvars` (secrets/local overrides).
