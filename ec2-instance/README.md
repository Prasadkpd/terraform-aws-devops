# Terraform EC2 Instance

Production-style layout for a single EC2 instance with SSH key management, network controls, and S3 remote state. The root module composes focused child modules; environment-specific values live under `environments/`.

## Architecture

```mermaid
flowchart TB
  subgraph bootstrap["../bootstrap/remote-state (shared)"]
    S3[S3 state bucket]
    DDB[DynamoDB lock table]
  end

  subgraph root["Root stack"]
    SK[module.ssh-key]
    NET[module.network]
    EC2[module.ec2]
    SK --> EC2
    NET --> EC2
  end

  bootstrap -->|stores state| root
```

| Layer | Responsibility |
|-------|----------------|
| `../bootstrap/remote-state` | Shared S3 + DynamoDB for all projects (apply once) |
| `modules/ssh-key` | RSA key pair, AWS key pair, PEM on disk |
| `modules/network` | VPC/subnet selection, SSH security group |
| `modules/ec2` | Instance, IMDSv2, AMI resolution |
| `environments/*` | Per-env backend config and variable values |

## Project layout

```
ec2-instance/
├── environments/
│   └── dev/
│       ├── backend.hcl.example
│       └── terraform.tfvars.example
├── modules/
│   ├── ssh-key/
│   ├── network/
│   └── ec2/
├── secrets/                    # Generated PEM keys (gitignored)
├── main.tf                     # Module composition
├── variables.tf
├── outputs.tf
├── locals.tf
├── providers.tf
└── versions.tf
```

## Prerequisites

- Terraform >= 1.5
- AWS CLI configured with EC2, VPC, S3, and DynamoDB permissions
- Default VPC in the target region (or set `vpc_id` / `subnet_id`)

## Deploy (dev)

### 1. Bootstrap shared remote state (once per account)

From the **repository root** (skip if already applied):

```bash
cd ../bootstrap/remote-state
terraform init && terraform apply
cd ../../ec2-instance
```

See [config/STATE.md](../config/STATE.md) for the multi-project key layout. State key: `ec2/dev/terraform.tfstate`.

### 2. Configure environment

```bash
cp environments/dev/backend.hcl.example environments/dev/backend.hcl
cp environments/dev/terraform.tfvars.example environments/dev/terraform.tfvars
# Edit both files as needed
```

### 3. Initialize and apply

```bash
terraform init -backend-config=environments/dev/backend.hcl
terraform plan -var-file=environments/dev/terraform.tfvars
terraform apply -var-file=environments/dev/terraform.tfvars
```

### 4. SSH to the instance

```bash
terraform output ssh_command
chmod 400 secrets/ec2-demo.pem
```

## Configuration reference

| Variable | Description | Default |
|----------|-------------|---------|
| `project_name` | Naming and tags | `ec2-demo` |
| `environment` | `dev`, `staging`, or `prod` | `dev` |
| `instance_type` | EC2 size | `t2.micro` |
| `ssh_allowed_cidr` | SSH source CIDR | `0.0.0.0/0` |
| `vpc_id` / `subnet_id` | Network overrides | default VPC |
| `private_key_filename` | PEM name under `secrets/` | `ec2-demo.pem` |

Provider `default_tags` apply project metadata to all AWS resources.

## Security notes

- PEM keys are written to `secrets/` and excluded from git.
- Restrict `ssh_allowed_cidr` to your IP in non-demo environments.
- EC2 uses **IMDSv2** (`http_tokens = required`).
- Rotate or replace keys by tainting `module.ssh_key` resources when needed.

## Destroy

```bash
terraform destroy -var-file=environments/dev/terraform.tfvars
```

Shared bootstrap resources live in `../bootstrap/remote-state`; retire them only when decommissioning the platform backend.

## Local state (optional)

Remove or comment the `backend "s3" {}` block in `versions.tf`, then run `terraform init -reconfigure` without `-backend-config`.

## Related

- [`eks-cluster`](../eks-cluster/) — multi-module EKS stack with the same bootstrap pattern
