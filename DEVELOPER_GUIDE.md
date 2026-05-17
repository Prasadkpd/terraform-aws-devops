# Developer guide

Guide for engineers working in the `terraform-aws-devops` repository. It covers setup, day-to-day Terraform workflows, shared remote state, and how to extend the platform safely.

## Table of contents

1. [Overview](#overview)
2. [Prerequisites](#prerequisites)
3. [Repository layout](#repository-layout)
4. [First-time setup](#first-time-setup)
5. [Daily workflow](#daily-workflow)
6. [Projects](#projects)
7. [Remote state](#remote-state)
8. [Environments](#environments)
9. [Module conventions](#module-conventions)
10. [Security](#security)
11. [Troubleshooting](#troubleshooting)
12. [Related docs](#related-docs)

---

## Overview

This repo is a **multi-project Terraform monorepo** for AWS:

| Project | Path | What it deploys |
|---------|------|-----------------|
| EC2 | [`ec2-instance/`](./ec2-instance/) | Single EC2 instance with SSH key pair |
| EKS | [`eks-cluster/`](./eks-cluster/) | VPC + EKS cluster + managed node groups |

All stacks share **one S3 bucket** and **one DynamoDB lock table**. Each stack has its own state file, identified by a unique S3 `key`.

```
terraform-aws-devops/
├── bootstrap/remote-state/   # Platform: state bucket + lock table (apply once)
├── config/                   # Shared backend examples and state conventions
├── ec2-instance/             # EC2 application stack
└── eks-cluster/              # EKS application stack
```

---

## Prerequisites

Install and configure the following before your first apply.

| Tool | Version | Purpose |
|------|---------|---------|
| [Terraform](https://developer.hashicorp.com/terraform/downloads) | >= 1.5 | Infrastructure as code |
| [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) | v2 | Authentication and `kubectl` config for EKS |
| `kubectl` | recent | Optional; required to use EKS after deploy |
| `git` | any | Version control |

### AWS credentials

Configure a profile (default name in examples: `default`):

```bash
aws configure
# or
aws configure --profile my-profile
```

Verify access:

```bash
aws sts get-caller-identity
```

Set the profile in each project's `environments/dev/terraform.tfvars`:

```hcl
aws_profile = "my-profile"
aws_region  = "us-east-1"
```

### IAM permissions (summary)

Your principal needs permissions to manage resources in the target project **plus** remote state:

- **State:** S3 bucket list/get/put/delete on the state bucket; DynamoDB lock table read/write; KMS encrypt/decrypt if KMS is enabled on the bucket.
- **EC2 stack:** EC2, VPC, key pairs.
- **EKS stack:** VPC, EC2, EKS, IAM role/policy attachments.

See [bootstrap/remote-state/README.md](./bootstrap/remote-state/README.md) for the minimum state-backend IAM actions.

---

## Repository layout

### Platform (`bootstrap/` and `config/`)

| Path | Role |
|------|------|
| `bootstrap/remote-state/` | Creates shared S3 + DynamoDB (+ optional KMS). Uses **local state** in that folder only. |
| `config/backend.shared.hcl.example` | Copy-paste shared `bucket`, `region`, `dynamodb_table` into project `backend.hcl` files. |
| `config/STATE.md` | State key naming rules and how to add new projects. |

### Application stacks (`ec2-instance/`, `eks-cluster/`)

Each stack follows the same pattern:

```
<project>/
├── main.tf              # Wires child modules only
├── variables.tf         # Root inputs (grouped by concern)
├── outputs.tf
├── locals.tf            # Naming, tags, derived values
├── providers.tf         # AWS provider + default_tags
├── versions.tf          # Terraform/providers + backend "s3" {}
├── environments/
│   └── dev/
│       ├── backend.hcl.example      # Remote state (copy → backend.hcl)
│       └── terraform.tfvars.example # Variables (copy → terraform.tfvars)
└── modules/             # Reusable building blocks
```

**Do not commit:**

- `*.tfstate`, `.terraform/`
- `environments/**/backend.hcl`, `environments/**/terraform.tfvars`
- `ec2-instance/secrets/*.pem`
- `*.tfvars` except `*.tfvars.example`

These are listed in the root [`.gitignore`](./.gitignore).

---

## First-time setup

Complete these steps once per machine (and once per AWS account/region for bootstrap).

### Step 1 — Clone the repository

```bash
git clone <repo-url>
cd terraform-aws-devops
```

### Step 2 — Bootstrap shared remote state

```bash
cd bootstrap/remote-state
cp terraform.tfvars.example terraform.tfvars   # optional: customize bucket name
terraform init
terraform plan
terraform apply
terraform output
cd ../..
```

If the default bucket name is taken globally, set a unique name:

```bash
terraform apply -var='state_bucket_name=my-org-terraform-state-unique'
```

Record outputs: `state_bucket_name`, `state_lock_table_name`, `kms_key_arn` (if enabled).

### Step 3 — Configure a project (example: EC2)

```bash
cd ec2-instance

cp environments/dev/backend.hcl.example environments/dev/backend.hcl
cp environments/dev/terraform.tfvars.example environments/dev/terraform.tfvars
```

Edit `backend.hcl`:

- Match `bucket` and `dynamodb_table` to bootstrap outputs.
- Uncomment and set `kms_key_id` if bootstrap used KMS (`enable_kms_encryption = true`).

Edit `terraform.tfvars` for region, profile, and security (e.g. restrict `ssh_allowed_cidr`).

### Step 4 — Initialize and deploy

```bash
terraform init -backend-config=environments/dev/backend.hcl
terraform plan -var-file=environments/dev/terraform.tfvars
terraform apply -var-file=environments/dev/terraform.tfvars
```

Repeat Steps 3–4 for `eks-cluster/` with its own `backend.hcl` key (`eks/dev/terraform.tfstate`).

---

## Daily workflow

Run all commands from the **project directory** (`ec2-instance/` or `eks-cluster/`), not the repo root.

### Standard commands

```bash
# After pulling changes that affect providers or modules
terraform init -backend-config=environments/dev/backend.hcl

# Preview changes
terraform plan -var-file=environments/dev/terraform.tfvars

# Apply changes
terraform apply -var-file=environments/dev/terraform.tfvars

# Inspect outputs
terraform output

# Destroy (use with care)
terraform destroy -var-file=environments/dev/terraform.tfvars
```

### Format and validate (before opening a PR)

```bash
terraform fmt -recursive
terraform validate
```

Run from each changed project directory, and from `bootstrap/remote-state/` if you changed platform code.

### Refresh state

```bash
terraform refresh -var-file=environments/dev/terraform.tfvars
```

### Target a single resource (debugging only)

```bash
terraform apply -var-file=environments/dev/terraform.tfvars \
  -target=module.ec2
```

Avoid `-target` in routine deploys; it can cause drift.

---

## Projects

### EC2 (`ec2-instance/`)

**Modules:**

| Module | Responsibility |
|--------|----------------|
| `ssh-key` | Generates RSA key, registers AWS key pair, writes PEM to `secrets/` |
| `network` | Default VPC (or custom), SSH security group, subnet selection |
| `ec2` | Amazon Linux 2023 instance, IMDSv2 required |

**After apply — SSH:**

```bash
terraform output ssh_command
chmod 400 secrets/ec2-demo.pem
```

**Important defaults:**

- `ssh_allowed_cidr` defaults to `0.0.0.0/0` — restrict in `terraform.tfvars` for non-lab use.
- Requires a **default VPC** unless you set `vpc_id` and `subnet_id`.

Full reference: [ec2-instance/README.md](./ec2-instance/README.md).

### EKS (`eks-cluster/`)

**Modules:**

| Module | Responsibility |
|--------|----------------|
| `vpc` | Dedicated VPC, public/private subnets, NAT per AZ, K8s subnet tags |
| `eks` | Control plane, IAM roles, managed node groups |

**After apply — kubectl:**

```bash
terraform output -raw configure_kubectl | bash
kubectl get nodes
```

**Cost note:** Default layout creates **one NAT gateway per AZ** (production-style). Expect higher cost in dev than a single-NAT design.

Full reference: [eks-cluster/README.md](./eks-cluster/README.md).

---

## Remote state

### How isolation works

```
s3://devops-terraform-state-pl/
├── ec2/dev/terraform.tfstate
├── ec2/prod/terraform.tfstate
├── eks/dev/terraform.tfstate
└── my-app/dev/terraform.tfstate   # future project
```

- **One lock per state file** in DynamoDB (`LockID` = bucket + key path).
- Never use the same `key` for two different stacks.

### Backend file per environment

`environments/dev/backend.hcl` example (EC2):

```hcl
bucket         = "devops-terraform-state-pl"
key            = "ec2/dev/terraform.tfstate"
region         = "us-east-1"
dynamodb_table = "devops-terraform-state-lock"
encrypt        = true
# kms_key_id = "arn:aws:kms:..."   # when KMS enabled in bootstrap
```

### Migrating state keys

If you rename a key or move from an old bucket:

```bash
terraform init -backend-config=environments/dev/backend.hcl -migrate-state
```

Confirm the migration when prompted. Alternatively, copy the object in S3 and re-init.

Details: [config/STATE.md](./config/STATE.md).

---

## Environments

We use **directory-based environments**, not Terraform workspaces.

| Path | Purpose |
|------|---------|
| `environments/dev/` | Development |
| `environments/staging/` | Add when needed (copy from `dev/`) |
| `environments/prod/` | Add when needed (copy from `dev/`) |

Each environment needs:

1. `backend.hcl` — unique `key` (e.g. `ec2/prod/terraform.tfstate`).
2. `terraform.tfvars` — sizing, CIDRs, tags, `environment = "prod"`.

Root variables validate `environment` as one of: `dev`, `staging`, `prod`.

### Adding `staging` or `prod`

```bash
cp -r environments/dev environments/prod
# Edit backend.hcl key: ec2/prod/terraform.tfstate
# Edit terraform.tfvars: environment = "prod", stricter CIDRs, etc.

terraform init -backend-config=environments/prod/backend.hcl
terraform plan -var-file=environments/prod/terraform.tfvars
```

---

## Module conventions

When adding or changing modules under `modules/`:

1. **One concern per module** (e.g. `network`, not `network-and-compute`).
2. Include `versions.tf` with `required_providers` for any provider used in the module.
3. Expose clear `variables.tf` and `outputs.tf`; avoid hidden side effects.
4. Accept `tags` map from root and merge with resource-specific tags.
5. Keep **composition in root `main.tf`** — no business logic in root beyond wiring modules.
6. Use `moved` blocks when renaming resources to preserve state (see `eks-cluster/modules/*/moved.tf`).
7. Add validations on root variables; use `checks.tf` for cross-variable rules (EKS subnet/AZ alignment).

### Adding a new project to the repo

1. Create a new top-level folder (e.g. `my-service/`).
2. Copy structure from `ec2-instance/` (minimal) or `eks-cluster/` (complex).
3. Choose a unique state key: `my-service/dev/terraform.tfstate`.
4. Add a row to the root [README.md](./README.md) project table.
5. Document in `my-service/README.md`.

---

## Security

| Topic | Guidance |
|-------|----------|
| **Secrets** | Never commit `*.pem`, `terraform.tfvars`, or `backend.hcl`. PEM files live in `ec2-instance/secrets/`. |
| **SSH** | Set `ssh_allowed_cidr` to your IP (`x.x.x.x/32`) outside sandboxes. |
| **State bucket** | Encrypted (KMS or SSE-S3), versioned, TLS-only policy from bootstrap. |
| **IMDSv2** | EC2 module requires `http_tokens = "required"`. |
| **EKS** | Current stack is a **demo baseline** — add logging, private API endpoints, and addons before production. |
| **Private keys in state** | TLS private keys are stored in Terraform state; treat the state bucket as highly sensitive. |

---

## Troubleshooting

### `Error acquiring the state lock`

Another process holds the lock (CI job, teammate, crashed run).

```bash
# Only if you're sure no other apply is running:
terraform force-unlock <LOCK_ID>
```

### `AccessDenied` on S3 or DynamoDB

- Confirm AWS profile and account.
- Verify IAM allows state bucket and lock table actions.
- If using KMS, include `kms:Decrypt` and `kms:GenerateDataKey` on the state key.

### `Backend configuration changed`

```bash
terraform init -backend-config=environments/dev/backend.hcl -reconfigure
# or with migration:
terraform init -backend-config=environments/dev/backend.hcl -migrate-state
```

### EC2: cannot SSH / no public IP

- Check `associate_public_ip` and subnet (must be a **public** subnet if using default VPC layout).
- Verify security group and `ssh_allowed_cidr`.

### EKS: `kubectl` cannot connect

```bash
aws eks update-kubeconfig --region <region> --name <cluster_name> --profile <profile>
```

Cluster name defaults to `{project_name}-{environment}` (e.g. `eks-demo-dev`) unless overridden.

### Provider or module errors after pull

```bash
terraform init -upgrade -backend-config=environments/dev/backend.hcl
```

### Bootstrap bucket name already exists

S3 bucket names are global. Pick a unique `state_bucket_name` in `bootstrap/remote-state/terraform.tfvars`.

---

## Related docs

| Document | Contents |
|----------|----------|
| [README.md](./README.md) | Quick start and project index |
| [LEARNING_PLAN.md](./LEARNING_PLAN.md) | Phased roadmap for new AWS/Terraform projects in this repo |
| [config/STATE.md](./config/STATE.md) | State key conventions |
| [bootstrap/remote-state/README.md](./bootstrap/remote-state/README.md) | Platform bootstrap and IAM |
| [ec2-instance/README.md](./ec2-instance/README.md) | EC2-specific deploy and config |
| [eks-cluster/README.md](./eks-cluster/README.md) | EKS-specific deploy and config |

---

## Quick reference card

```bash
# Platform (once)
cd bootstrap/remote-state && terraform init && terraform apply

# Per project, per env
cd ec2-instance   # or eks-cluster
cp environments/dev/backend.hcl.example environments/dev/backend.hcl
cp environments/dev/terraform.tfvars.example environments/dev/terraform.tfvars
terraform init -backend-config=environments/dev/backend.hcl
terraform plan  -var-file=environments/dev/terraform.tfvars
terraform apply -var-file=environments/dev/terraform.tfvars
```
