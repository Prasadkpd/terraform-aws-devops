# Terraform EKS Cluster

Terraform project that provisions a VPC (public and private subnets, NAT gateways) and an Amazon EKS cluster with managed node groups. Remote state is stored in S3 with DynamoDB locking.

## Prerequisites

- Terraform >= 1.5
- AWS CLI configured with permissions for VPC, EKS, IAM, EC2, and S3
- `kubectl` (optional, for cluster access after deploy)

## Project layout

```
terraform-eks-cluster/
├── versions.tf          # Terraform, provider, and S3 backend
├── providers.tf         # AWS provider
├── variables.tf         # Root input variables
├── main.tf              # VPC and EKS modules
├── outputs.tf           # Cluster and network outputs
├── modules/
│   ├── vpc/             # VPC, subnets, IGW, NAT, routing
│   └── eks/             # EKS cluster, IAM, node groups
└── bootstrap/
    └── remote-state/    # S3 + DynamoDB for remote state (apply first)
```

## Quick start

### 1. Bootstrap remote state (first time only)

```bash
cd bootstrap/remote-state
terraform init && terraform apply
cd ../..
```

### 2. Deploy the cluster

```bash
cd terraform-eks-cluster
terraform init
terraform plan
terraform apply
```

### 3. Configure kubectl

```bash
terraform output -raw configure_kubectl | bash
kubectl get nodes
```

Copy `terraform.tfvars.example` to `terraform.tfvars` to customize region, CIDRs, cluster name, and node groups.

## Configuration

| Variable | Description | Default |
|----------|-------------|---------|
| `aws_region` | AWS region | `us-east-1` |
| `vpc_cidr_block` | VPC CIDR | `10.0.0.0/16` |
| `availability_zones` | AZs for subnets | `us-east-1a/b/c` |
| `private_subnet_cidrs` | Private subnet CIDRs | `10.0.1.0/24` … |
| `public_subnet_cidrs` | Public subnet CIDRs | `10.0.4.0/24` … |
| `cluster_name` | EKS cluster name | `my-eks-cluster` |
| `cluster_version` | Kubernetes version | `1.30` |
| `node_groups` | Managed node group map | one `general` group |

## Remote state

State is stored in S3:

- **Bucket:** `devops-demo-terraform-eks-state-bucket-pl`
- **Key:** `terraform-eks-cluster/terraform.tfstate`
- **Lock table:** `terraform-eks-state-lock-pl`

### Migrating from the old layout

If you previously used the `eks-install` folder with state key `eks-install/terraform.tfstate`, reconfigure the backend after pulling these changes:

```bash
terraform init -migrate-state
```

When prompted, confirm copying state to the new key. Alternatively, copy the object in S3 from `eks-install/terraform.tfstate` to `terraform-eks-cluster/terraform.tfstate`, then run `terraform init`.

Module resource renames are handled with `moved` blocks in `modules/vpc` and `modules/eks`. Run `terraform plan` and expect no replacements if state is current.

## Destroy

```bash
terraform destroy
```

Destroy the EKS stack before removing the bootstrap bucket unless you no longer need that state.

## Related projects

- [`terraform-ec2-instance`](../terraform-ec2-instance/) — single EC2 instance (local state)
