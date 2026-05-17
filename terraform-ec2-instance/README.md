# Terraform EC2 Instance

Minimal Terraform project that provisions a single Amazon EC2 instance in AWS. Use it to learn Terraform basics or as a starting point for simple workloads.

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.5
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) configured with credentials (`aws configure` or a named profile)
- An AWS account with permission to create EC2 instances

## Project layout

| File | Purpose |
|------|---------|
| `versions.tf` | Terraform and provider version constraints |
| `providers.tf` | AWS provider configuration |
| `variables.tf` | Input variables (region, AMI, instance type, etc.) |
| `main.tf` | EC2 instance resource |
| `outputs.tf` | Instance ID, public IP, and availability zone |

## Quick start

```bash
cd terraform-ec2-instance
terraform init
terraform plan
terraform apply
```

After apply, note the outputs:

```bash
terraform output
```

## Configuration

Override defaults with a `terraform.tfvars` file or CLI flags:

```hcl
aws_region    = "us-east-1"
aws_profile   = "default"
ami_id        = "ami-091138d0f0d41ff90"
instance_type = "t2.micro"
instance_name = "my-demo-instance"
```

Example:

```bash
terraform apply -var="instance_type=t3.micro"
```

**AMI note:** The default AMI is for `us-east-1`. If you change `aws_region`, look up a current Amazon Linux AMI for that region (for example with `aws ec2 describe-images`).

## Destroy resources

```bash
terraform destroy
```

## State

This project uses a **local** backend (state stored in `terraform.tfstate` in this directory). Do not commit state files; they are listed in `.gitignore`.

For team or production use, configure a remote backend (for example S3 + DynamoDB), similar to the `terraform-eks-cluster` project in this repo.

## Related projects

- [`terraform-eks-cluster`](../terraform-eks-cluster/) — EKS cluster with VPC modules and remote state
