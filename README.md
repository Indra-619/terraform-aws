# terraform-aws — AWS EC2 Starter Template

> **⚠️ Status: Learning / starter template — NOT production-ready.**
> This repository is intended as a starting point for learning Terraform on AWS.
> Do not deploy to production without reviewing and hardening every module.

[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.0.0-623CE4?logo=terraform)](https://terraform.io)
[![AWS Provider](https://img.shields.io/badge/AWS%20Provider-%3E%3D5.0-232F3E?logo=amazon-aws)](https://registry.terraform.io/providers/hashicorp/aws/latest)

## What it deploys

| Component | Description |
|---|---|
| **VPC** (optional) | `/16` VPC with `/24` public and `/24` private subnets in one AZ, plus IGW and route tables. Skipped if `create_vpc = false`. |
| **Bastion** | `t3.micro` in the public subnet. No inbound SSH by default. IAM role with `AmazonSSMManagedInstanceCore` so you can connect via Session Manager (no SSH key needed). |
| **VM** | `t3.micro` in the private subnet. SSH **only from the bastion SG**. IAM role with `AmazonSSMManagedInstanceCore`. Idempotent `nginx` user_data. |

## Project structure

```
.
├── main.tf                 # Root module — wires network/vpc + bastion + vm
├── backend.tf              # S3+DynamoDB backend skeleton (disabled by default)
├── provider.tf             # AWS provider + default tags
├── versions.tf             # Terraform and provider version constraints
├── variables.tf            # Input variables
├── outputs.tf              # Deployed resource outputs
├── .gitignore
├── README.md
└── modules/
    ├── network/            # Optional: creates a new VPC from scratch
    ├── vpc/                # Data sources: looks up existing VPC by tag
    ├── bastion/            # Bastion host in the public subnet
    └── vm/                 # Private VM with bastion-based SSH
```

## Quick start

### 1 — Use an existing VPC (`create_vpc = false`, default)

Tag your existing VPC and subnets before running:

| Resource | Required tags |
|---|---|
| VPC | `Environment = <your-env>` |
| Public subnet | `Environment = <your-env>`, `Network = public` |
| Private subnet | `Environment = <your-env>`, `Network = private` |

### 2 — Create a new VPC (`create_vpc = true`)

```hcl
create_vpc = true
```

No pre-existing infrastructure needed — the module creates everything.

### 3 — Run Terraform

```bash
terraform init
terraform validate   # must pass before any apply
terraform plan
terraform apply
```

### 4 — Connect

**Session Manager (recommended — no SSH key needed):**

```bash
aws ssm start-session --target <bastion-instance-id>
aws ssm start-session --target <vm-instance-id>
```

**SSH (optional):** set `bastion_ssh_cidrs` to your own IP. Each range must be /16 or narrower. Set `key_name` to an existing key pair, or use EC2 Instance Connect for the bastion.

> A new VPC needs `enable_nat_gateway = true` (billed by AWS) for Session Manager on the private VM and for the nginx install.

## Required variables

| Variable | Description | Default |
|---|---|---|
| `project_name` | Project name — used in resource naming | _(no default)_ |
| `environment` | Environment name (e.g. `dev`, `staging`) | _(no default)_ |
| `aws_region` | AWS region | `us-east-1` |
| `create_vpc` | Create a new VPC? | `false` |
| `availability_zone` | AZ suffix (e.g. `a` for `us-east-1a`) | `a` |
| `bastion_ssh_cidrs` | CIDRs allowed to SSH to the bastion | `[]` |
| `web_ingress_cidrs` | CIDRs allowed to reach HTTP/S on the VM | `[]` |
| `enable_nat_gateway` | NAT Gateway for the private subnet (new VPC only) | `false` |
| `key_name` | Existing EC2 key pair for SSH | `null` |

## Key security notes

- **No open ports by default**: SSH to the bastion and HTTP/S to the VM need explicit CIDRs (`bastion_ssh_cidrs`, `web_ingress_cidrs`).
- **IMDSv2 required** on both instances.
- **VM has no public IP**: The private subnet has no IGW route.
- **Session Manager**: IAM roles with `AmazonSSMManagedInstanceCore` let you access
  instances via the AWS Console browser-based terminal, with no SSH key. On a new VPC the
  private VM needs `enable_nat_gateway = true` for this.
- **Root volumes encrypted**: All root volumes use `gp3` with encryption at rest.

## Production readiness checklist

- [ ] Replace default `t3.micro` with an appropriate instance type
- [ ] Enable VPC Flow Logs on the created VPC
- [ ] Enable `enable_nat_gateway` if the private subnet needs outbound internet access
- [ ] Store secrets in AWS Secrets Manager or Parameter Store, not in user_data
- [ ] Enable GuardDuty and Security Hub
- [ ] Configure AWS Backup for root and data volumes
- [ ] Replace local backend with S3+DynamoDB (see `backend.tf`)
