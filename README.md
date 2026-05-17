# terraform-aws-devops

Terraform projects for AWS infrastructure with a **shared remote state backend** for multi-project management.

**New to the repo?** Start with the [Developer guide](./DEVELOPER_GUIDE.md).  
**Building more projects?** Follow the [Learning plan](./LEARNING_PLAN.md) (phased AWS + Terraform path).

## Projects

| Project | Description | State key (dev) |
|---------|-------------|-----------------|
| [ec2-instance](./ec2-instance/) | Modular EC2 + SSH | `ec2/dev/terraform.tfstate` |
| [eks-cluster](./eks-cluster/) | VPC + EKS | `eks/dev/terraform.tfstate` |

## Shared remote state (start here)

One S3 bucket and one DynamoDB table serve **all** stacks. Isolation is by S3 object `key`, not separate buckets.

```
bootstrap/remote-state/     ← apply once per AWS account/region
config/
  backend.shared.hcl.example
  STATE.md                  ← key naming conventions
```

```bash
cd bootstrap/remote-state
cp terraform.tfvars.example terraform.tfvars   # optional
terraform init && terraform apply
```

Then in any project:

```bash
cp environments/dev/backend.hcl.example environments/dev/backend.hcl
terraform init -backend-config=environments/dev/backend.hcl
```

| Resource | Default name |
|----------|----------------|
| S3 bucket | `devops-terraform-state-pl` |
| DynamoDB lock table | `devops-terraform-state-lock` |
| Encryption | KMS (optional) + versioning + TLS-only policy |

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.5
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) configured

See the [Developer guide](./DEVELOPER_GUIDE.md) for setup, workflows, and conventions. See each project README for stack-specific details.
