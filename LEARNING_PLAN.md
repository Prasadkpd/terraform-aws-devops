# AWS Terraform learning plan

A step-by-step path to build new projects in this repository. Each step adds a folder under the monorepo, uses the **shared remote state** backend, and follows the same layout as [`ec2-instance/`](./ec2-instance/) and [`eks-cluster/`](./eks-cluster/).

**Companion docs:** [Developer guide](./DEVELOPER_GUIDE.md) · [State conventions](./config/STATE.md) · [Bootstrap](./bootstrap/remote-state/README.md)

---

## How to use this plan

1. Complete phases in order unless you already have the skills (see prerequisites per step).
2. For each new project: create the folder → modules → `environments/dev/` → apply in **dev** only until comfortable.
3. Track progress in the [checklist](#progress-checklist) below.
4. After each project, write a short `README.md` and add a row to the root [README.md](./README.md) project table.

**Time guide:** ~1–2 weeks per project part-time (evenings). Adjust to your pace.

---

## Progress checklist

| Phase | Project folder | State key (`dev`) | Status |
|-------|----------------|-------------------|--------|
| 0 | *(platform)* | — | ⬜ Bootstrap applied |
| 1a | `ec2-instance/` | `ec2/dev/terraform.tfstate` | ⬜ Done (exists in repo) |
| 1b | `eks-cluster/` | `eks/dev/terraform.tfstate` | ⬜ Done (exists in repo) |
| 2 | `vpc-shared/` | `vpc/dev/terraform.tfstate` | ⬜ |
| 3 | `static-site/` | `static-site/dev/terraform.tfstate` | ⬜ |
| 4 | `rds-postgres/` | `rds/dev/terraform.tfstate` | ⬜ |
| 5 | `ecs-service/` | `ecs/dev/terraform.tfstate` | ⬜ |
| 6 | `api-lambda/` | `api/dev/terraform.tfstate` | ⬜ |
| 7 | `iam-cicd/` | `iam/dev/terraform.tfstate` | ⬜ |
| 8 | `eks-addons/` *(or extend eks-cluster)* | `eks-addons/dev/terraform.tfstate` | ⬜ |
| 9 | Capstone | your choice | ⬜ |

---

## Phase 0 — Platform foundation

**Goal:** Understand shared state and repo conventions.

| Item | Action |
|------|--------|
| Read | [DEVELOPER_GUIDE.md](./DEVELOPER_GUIDE.md) (sections 1–8) |
| Apply | `bootstrap/remote-state` once in your AWS account |
| Practice | `terraform init` / `plan` / `apply` on `ec2-instance` or `eks-cluster` in **dev** |

**Skills:** S3 backend, DynamoDB locking, `backend.hcl`, `terraform.tfvars`, provider `default_tags`.

**Exit criteria:** You can explain why EC2 and EKS use different state **keys** but the same **bucket**.

---

## Phase 1 — Core stacks (already in repo)

Study these before building new projects. They are your **templates**.

### 1a — `ec2-instance/` (compute + security basics)

| Topic | Where to look |
|-------|----------------|
| Module composition | `main.tf`, `locals.tf` |
| SSH + keys | `modules/ssh-key/` |
| Security groups | `modules/network/` |
| IMDSv2 | `modules/ec2/main.tf` |

**Exercise:** Add `environments/staging/` with a stricter `ssh_allowed_cidr` and different `instance_type`.

### 1b — `eks-cluster/` (networking + orchestration)

| Topic | Where to look |
|-------|----------------|
| VPC, subnets, NAT | `modules/vpc/` |
| EKS + IAM | `modules/eks/` |
| Cross-variable checks | `checks.tf` |

**Exercise:** Change node group `desired_size` via `terraform.tfvars` and run `plan` only.

**Exit criteria:** You can add a variable, pass it through a module, and read `terraform output`.

---

## Phase 2 — Shared VPC (`vpc-shared/`)

**Why next:** Stops depending on the default VPC; other projects will consume this VPC via remote state.

| | |
|--|--|
| **Folder** | `vpc-shared/` |
| **State key** | `vpc/dev/terraform.tfstate` |
| **AWS services** | VPC, subnets (public/private), IGW, NAT (start with **single NAT** for dev cost), route tables |
| **Prerequisites** | Phase 1 complete |

### Suggested modules

```
vpc-shared/
├── modules/
│   └── vpc/          # reuse ideas from eks-cluster/modules/vpc (simplified)
├── main.tf
├── outputs.tf        # vpc_id, public_subnet_ids, private_subnet_ids
└── environments/dev/
```

### Learning objectives

- Export outputs for other stacks.
- Use `data "terraform_remote_state"` in `ec2-instance` (later) to pick `subnet_id`.
- Tag subnets for future EKS (`kubernetes.io/cluster/...`) even if EKS is separate.

### Deliverables

- [ ] `README.md` with outputs table
- [ ] `terraform apply` in dev
- [ ] Document remote state consumer snippet in README

### Stretch goals

- Variable `single_nat_gateway = true` for dev
- VPC flow logs to CloudWatch

**Estimated effort:** 1–2 weeks

---

## Phase 3 — Static website (`static-site/`)

**Why:** Learn managed services without servers; cheap to run.

| | |
|--|--|
| **Folder** | `static-site/` |
| **State key** | `static-site/dev/terraform.tfstate` |
| **AWS services** | S3 (private), CloudFront, OAC/OAI, ACM (us-east-1 for CF), optional Route 53 |
| **Prerequisites** | Phase 0; Phase 2 optional |

### Suggested modules

```
static-site/
├── modules/
│   ├── storage/      # S3 bucket, versioning, encryption
│   ├── cdn/          # CloudFront distribution
│   └── dns/          # Route 53 (optional)
```

### Learning objectives

- Bucket policies (no public ACLs; CloudFront-only access).
- `aws_cloudfront_origin_access_control`.
- Outputs: `cloudfront_domain_name`, `website_url`.

### Deliverables

- [ ] Upload `index.html` via `aws s3 sync` or Terraform `aws_s3_object`
- [ ] HTTPS URL in `terraform output`

### Stretch goals

- WAF web ACL
- Custom domain + ACM validation

**Estimated effort:** 1 week

---

## Phase 4 — Managed database (`rds-postgres/`)

**Why:** Data layer + private networking + secrets.

| | |
|--|--|
| **Folder** | `rds-postgres/` |
| **State key** | `rds/dev/terraform.tfstate` |
| **AWS services** | RDS PostgreSQL, DB subnet group, security groups, Secrets Manager or SSM |
| **Prerequisites** | **Phase 2** (`vpc-shared` private subnets) |

### Suggested modules

```
rds-postgres/
├── modules/
│   ├── security/     # SG allowing 5432 from app SG only
│   └── database/     # RDS instance, subnet group, parameter group
```

### Learning objectives

- `terraform_remote_state` → VPC subnet IDs.
- `multi_az = false` in dev; `true` in prod via `terraform.tfvars`.
- Never put master password in git; use `random_password` + Secrets Manager.

### Deliverables

- [ ] Connect from a bastion or EC2 in same VPC (test query)
- [ ] `staging` / `prod` env folders with different instance classes

### Stretch goals

- RDS Proxy
- Automated backups + retention variables

**Estimated effort:** 1–2 weeks

---

## Phase 5 — Containers without Kubernetes (`ecs-service/`)

**Why:** Bridge between EC2 and EKS; common in production.

| | |
|--|--|
| **Folder** | `ecs-service/` |
| **State key** | `ecs/dev/terraform.tfstate` |
| **AWS services** | ECR, ECS Fargate, ALB, target groups, IAM task roles |
| **Prerequisites** | Phase 2 |

### Suggested modules

```
ecs-service/
├── modules/
│   ├── ecr/
│   ├── cluster/      # ECS cluster
│   ├── service/      # task definition, service
│   └── alb/          # load balancer + listener
```

### Learning objectives

- Task execution role vs task role.
- ALB → Fargate health checks.
- Push a sample image to ECR and deploy.

### Deliverables

- [ ] HTTP 200 from ALB DNS name
- [ ] README with “build and deploy” steps

### Stretch goals

- Auto scaling on CPU
- AWS Copilot comparison note in README (optional reading)

**Estimated effort:** 2 weeks

---

## Phase 6 — Serverless API (`api-lambda/`)

**Why:** Event-driven design, IAM at function granularity.

| | |
|--|--|
| **Folder** | `api-lambda/` |
| **State key** | `api/dev/terraform.tfstate` |
| **AWS services** | API Gateway HTTP API, Lambda, DynamoDB, IAM |
| **Prerequisites** | Phase 0 |

### Suggested modules

```
api-lambda/
├── modules/
│   ├── api/          # API Gateway routes
│   ├── function/     # Lambda + IAM
│   └── table/        # DynamoDB on-demand
```

### Learning objectives

- `aws_lambda_permission` for API invoke.
- Environment variables from SSM (not hardcoded secrets).
- `terraform apply` then `curl` the invoke URL.

### Deliverables

- [ ] CRUD or hello-world API
- [ ] CloudWatch log group per function

### Stretch goals

- Lambda layers
- X-Ray tracing

**Estimated effort:** 1–2 weeks

---

## Phase 7 — CI/CD identity (`iam-cicd/`)

**Why:** Deploy Terraform from GitHub Actions safely (no long-lived keys on laptops).

| | |
|--|--|
| **Folder** | `iam-cicd/` |
| **State key** | `iam/dev/terraform.tfstate` |
| **AWS services** | IAM OIDC provider (GitHub), IAM roles, policies |
| **Prerequisites** | Phases 1–3 any one applied |

### Learning objectives

- Trust policy with `token.actions.githubusercontent.com`.
- Least-privilege policy per repo/path (e.g. only `ec2-instance/*` state prefix).
- Document workflow YAML in `docs/` or project README (plan on PR, apply on main).

### Deliverables

- [ ] GitHub Actions job that runs `terraform plan` on PR
- [ ] Role can read/write **only** the dev state key you choose

### Stretch goals

- OIDC for GitLab
- Separate roles per environment (dev vs prod)

**Estimated effort:** 1 week

---

## Phase 8 — Kubernetes production basics (`eks-addons/`)

**Why:** EKS in the repo is minimal; this phase adds what real clusters need.

**Option A — new folder** `eks-addons/` with remote state from `eks-cluster`  
**Option B — extend** `eks-cluster/modules/` (fewer state files)

| | |
|--|--|
| **State key** | `eks-addons/dev/terraform.tfstate` *(if separate)* |
| **AWS / K8s** | EKS addons, IRSA, AWS Load Balancer Controller, cluster autoscaler, control plane logging |
| **Prerequisites** | Phase 1b, Phase 2 recommended |

### Learning objectives

- `aws_eks_addon` (vpc-cni, kube-proxy, coredns).
- OIDC provider + IAM role for service account (IRSA).
- Enable `enabled_cluster_log_types`.

### Deliverables

- [ ] Deploy sample app + Ingress → ALB
- [ ] `kubectl get pods -A` healthy

### Stretch goals

- External DNS + Route 53
- Pod Identity (newer than IRSA where applicable)

**Estimated effort:** 2–3 weeks

---

## Phase 9 — Capstone (choose one)

Pick **one** integrated scenario and use **multiple state files** + `terraform_remote_state`.

| Capstone | Projects combined | Story |
|----------|---------------------|--------|
| **A. Three-tier app** | `vpc-shared` + `rds-postgres` + `ecs-service` | Web API + DB in private subnets |
| **B. Cloud-native** | `vpc-shared` + `eks-cluster` + `eks-addons` + `rds-postgres` | App on K8s with managed DB |
| **C. Serverless product** | `api-lambda` + `static-site` | SPA front + API back |
| **D. Platform engineer** | `iam-cicd` + all dev stacks | Full CI plan/apply with OIDC |

### Capstone deliverables

- [ ] Architecture diagram in project README (mermaid)
- [ ] `dev` and `staging` environments for at least two stacks
- [ ] Cost estimate section (NAT, EKS, RDS rough monthly)
- [ ] `terraform destroy` runbook for dev teardown

**Estimated effort:** 3–4 weeks

---

## Template: add any new project

Copy this checklist when starting a new folder.

### 1. Create structure

```bash
NEW_PROJECT=my-app   # e.g. static-site
mkdir -p $NEW_PROJECT/{environments/dev,modules}
cp -r ec2-instance/{versions.tf,providers.tf,locals.tf} $NEW_PROJECT/  # starting point
touch $NEW_PROJECT/{main.tf,variables.tf,outputs.tf,README.md}
```

### 2. Configure backend

`environments/dev/backend.hcl`:

```hcl
bucket         = "devops-terraform-state-pl"
key            = "my-app/dev/terraform.tfstate"   # UNIQUE
region         = "us-east-1"
dynamodb_table = "devops-terraform-state-lock"
encrypt        = true
```

### 3. Root `main.tf` pattern

```hcl
module "example" {
  source = "./modules/example"
  tags   = local.common_tags
  # ...
}
```

### 4. Register in repo

- Add row to root [README.md](./README.md) project table
- Add row to [config/STATE.md](./config/STATE.md) diagram
- Add phase row to this file’s [checklist](#progress-checklist)

### 5. Validate

```bash
cd $NEW_PROJECT
terraform fmt -recursive
terraform init -backend-config=environments/dev/backend.hcl
terraform validate
terraform plan -var-file=environments/dev/terraform.tfvars
```

---

## Skills matrix (what each phase teaches)

| Skill | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
|-------|---|---|---|---|---|---|---|---|---|
| Terraform modules | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Remote state / backends | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| VPC networking | | ✓ | | ✓ | ✓ | | | ✓ | ✓ |
| IAM roles & policies | ✓ | | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Load balancing | | | ✓ | | ✓ | ✓ | | ✓ | ✓ |
| Containers | | | | | ✓ | | | ✓ | ✓ |
| Serverless | | | | | | ✓ | | | ✓ |
| Kubernetes | ✓ | | | | | | | ✓ | ✓ |
| Secrets management | ✓ | | | ✓ | | ✓ | | | ✓ |
| CI/CD for IaC | | | | | | | ✓ | | ✓ |

---

## Cost and safety reminders

- **Dev only** until Phase 9: use small instance sizes, single NAT, destroy when idle.
- Set **AWS Budgets** alerts in the console (not required in Terraform for learning).
- Never commit: `terraform.tfvars`, `backend.hcl`, `*.pem`, state files.
- After EKS or multi-NAT VPC: run `terraform destroy` in reverse dependency order (apps → cluster → VPC).

---

## Suggested reading (external)

| Topic | Resource |
|-------|----------|
| Terraform AWS provider | [registry.terraform.io/hashicorp/aws](https://registry.terraform.io/providers/hashicorp/aws/latest/docs) |
| AWS Well-Architected | [AWS WA Framework](https://docs.aws.amazon.com/wellarchitected/latest/framework/welcome.html) |
| EKS best practices | [AWS EKS Best Practices Guides](https://aws.github.io/aws-eks-best-practices/) |
| Terraform style | [HashiCorp Terraform style guide](https://developer.hashicorp.com/terraform/language/style) |

---

## What to do today

1. Mark Phase 0 and Phase 1 complete if `ec2-instance` and `eks-cluster` already apply cleanly.
2. Start **Phase 2 (`vpc-shared/`)** — highest leverage for everything after.
3. Open a git branch: `feat/vpc-shared` and follow the [template](#template-add-any-new-project).

When you finish a phase, update the [checklist](#progress-checklist) (change ⬜ to ✅ in your copy or in a PR).
