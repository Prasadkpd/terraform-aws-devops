# Terraform EKS Cluster

Production-style layout for a VPC-backed Amazon EKS cluster with managed node groups and S3 remote state. The root stack composes `vpc` and `eks` modules; per-environment settings live under `environments/`.

## Architecture

```mermaid
flowchart TB
  subgraph bootstrap["../bootstrap/remote-state (shared)"]
    S3[S3 state bucket]
    DDB[DynamoDB lock table]
  end

  subgraph root["Root stack"]
    VPC[module.vpc]
    EKS[module.eks]
    VPC --> EKS
  end

  bootstrap -->|stores state| root
```

| Layer | Responsibility |
|-------|----------------|
| `../bootstrap/remote-state` | Shared S3 + DynamoDB for all projects (apply once) |
| `modules/vpc` | VPC, public/private subnets, IGW, NAT, routing |
| `modules/eks` | Control plane, IAM, managed node groups |
| `environments/*` | Per-env backend config and variable values |

## Project layout

```
eks-cluster/
├── environments/
│   └── dev/
│       ├── backend.hcl.example
│       └── terraform.tfvars.example
├── modules/
│   ├── vpc/
│   │   ├── vpc.tf
│   │   ├── subnets.tf
│   │   ├── gateways.tf
│   │   └── routing.tf
│   └── eks/
│       ├── cluster.tf
│       ├── iam.tf
│       └── node_groups.tf
├── main.tf
├── locals.tf
├── variables.tf
├── outputs.tf
├── checks.tf
├── providers.tf
└── versions.tf
```

## Prerequisites

- Terraform >= 1.5
- AWS CLI with VPC, EKS, IAM, EC2, S3, and DynamoDB permissions
- `kubectl` (optional, after deploy)

## Deploy (dev)

### 1. Bootstrap shared remote state (once per account)

From the **repository root** (skip if already applied):

```bash
cd ../bootstrap/remote-state
terraform init && terraform apply
cd ../../eks-cluster
```

See [config/STATE.md](../config/STATE.md). State key: `eks/dev/terraform.tfstate`.

### 2. Configure environment

```bash
cp environments/dev/backend.hcl.example environments/dev/backend.hcl
cp environments/dev/terraform.tfvars.example environments/dev/terraform.tfvars
```

### 3. Initialize and apply

```bash
terraform init -backend-config=environments/dev/backend.hcl
terraform plan -var-file=environments/dev/terraform.tfvars
terraform apply -var-file=environments/dev/terraform.tfvars
```

### 4. Configure kubectl

```bash
terraform output -raw configure_kubectl | bash
kubectl get nodes
```

## Configuration reference

| Variable | Description | Default |
|----------|-------------|---------|
| `project_name` | Naming and tags | `eks-demo` |
| `environment` | `dev`, `staging`, or `prod` | `dev` |
| `cluster_name` | EKS name override | `{project}-{env}` |
| `cluster_version` | Kubernetes version | `1.30` |
| `vpc_cidr_block` | VPC CIDR | `10.0.0.0/16` |
| `node_groups` | Managed node group map | one `general` group |

Provider `default_tags` apply project metadata to supported AWS resources.

## State and migrations

| Topic | Detail |
|-------|--------|
| Default state key | `eks/dev/terraform.tfstate` |
| Old key | `terraform-eks-cluster/dev/terraform.tfstate` or `terraform-eks-cluster/terraform.tfstate` — use `terraform init -migrate-state` when changing `backend.hcl` |
| Legacy `eks-install` key | See migration notes below |

Module resource renames are handled with `moved` blocks in `modules/vpc`, `modules/eks`, and bootstrap.

### Migrating from the old layout

**Backend key change** (root `versions.tf` no longer hardcodes the backend):

```bash
cp environments/dev/backend.hcl.example environments/dev/backend.hcl
terraform init -backend-config=environments/dev/backend.hcl -migrate-state
```

**From `eks-install/terraform.tfstate`:** copy the S3 object to the new key or run `terraform init -migrate-state` when prompted.

## Destroy

```bash
terraform destroy -var-file=environments/dev/terraform.tfvars
```

Shared bootstrap lives in `../bootstrap/remote-state`; remove only when retiring the platform backend.

## Related

- [`ec2-instance`](../ec2-instance/) — modular EC2 stack with the same environment pattern
