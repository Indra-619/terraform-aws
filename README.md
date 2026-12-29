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
├── main.tf                  # Root module: wires network/vpc + bastion + vm
├── variables.tf             # Input variables
├── outputs.tf               # Deployed resource outputs
├── provider.tf              # AWS provider + default tags
├── versions.tf              # Terraform and provider version constraints
├── backend.tf               # S3 backend skeleton (commented out; state is local)
├── terraform.tfvars.example # Copy to terraform.tfvars
├── Makefile                 # Shortcuts for common commands
├── setup.sh                 # First-time setup
├── modules/
│   ├── network/             # Creates a new VPC (create_vpc = true)
│   ├── vpc/                 # Looks up an existing VPC by tag (create_vpc = false)
│   ├── bastion/             # Bastion host in the public subnet
│   └── vm/                  # Private VM with nginx
├── tests/                   # terraform test with a mocked AWS provider
├── scripts/                 # verify_build.ps1 (fmt + validate)
└── docs/                    # Setup, testing, standards, contributing
```

## Quick start

You need Terraform and AWS credentials. See [docs/SETUP.md](docs/SETUP.md).

```bash
cp terraform.tfvars.example terraform.tfvars   # then edit it
terraform init
terraform plan
terraform apply
```

Run `terraform destroy` when you are done, so you stop being billed.

### Choose a VPC mode

**New VPC** (`create_vpc = true`): no existing infrastructure needed. Also set `enable_nat_gateway = true` (billed by AWS), otherwise the private VM cannot install nginx or reach Session Manager.

**Existing VPC** (`create_vpc = false`, the default):

| Resource | Required |
|---|---|
| VPC | Tag `Environment = <your-env>`. Exactly one non-default VPC may match |
| Public subnet | Tag `Network = public`, with a route to an Internet Gateway |
| Private subnet | Tag `Network = private`, with outbound internet access (NAT) |

If several subnets carry the same `Network` tag, one of them is picked; keep one of each.

## Connect

Session Manager needs no SSH key. It works in the AWS Console, or from the CLI with the [Session Manager plugin](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-install-plugin.html):

```bash
aws ssm start-session --target "$(terraform output -raw bastion_instance_id)"
aws ssm start-session --target "$(terraform output -raw web_server_instance_id)"
```

**SSH (optional):** set `bastion_ssh_cidrs` to your own IP (each range must be /16 or narrower) and `key_name` to an existing EC2 key pair. The VM accepts SSH only from the bastion.

## Variables

| Variable | Description | Default |
|---|---|---|
| `project_name` | Project name, used in resource names | _(required)_ |
| `environment` | Environment name (e.g. `dev`, `staging`) | _(required)_ |
| `aws_region` | AWS region | `us-east-1` |
| `availability_zone` | AZ suffix for a new VPC (e.g. `a` for `us-east-1a`) | `a` |
| `create_vpc` | Create a new VPC | `false` |
| `enable_nat_gateway` | NAT Gateway for the private subnet (new VPC only) | `false` |
| `bastion_ssh_cidrs` | CIDRs allowed to SSH to the bastion | `[]` |
| `web_ingress_cidrs` | CIDRs allowed to reach HTTP/HTTPS on the VM | `[]` |
| `key_name` | Existing EC2 key pair for SSH | `null` |

Instance types (`t3.micro`) and disk sizes are fixed in `main.tf` and the modules.

## Key security notes

- **No open ports by default**: SSH to the bastion and HTTP/S to the VM need explicit CIDRs (`bastion_ssh_cidrs`, `web_ingress_cidrs`).
- **IMDSv2 required** on both instances.
- **VM has no public IP**.
- **Outbound traffic**: instances may reach ports 80 and 443 anywhere (packages and SSM endpoints).
- **Root volumes encrypted**: All root volumes use `gp3` with encryption at rest.

## Production readiness checklist

- [ ] Change the `t3.micro` instance type in `main.tf`
- [ ] Enable VPC Flow Logs on the created VPC
- [ ] Enable `enable_nat_gateway` if the private subnet needs outbound internet access
- [ ] Store secrets in AWS Secrets Manager or Parameter Store, not in user_data
- [ ] Enable GuardDuty and Security Hub
- [ ] Configure AWS Backup for root and data volumes
- [ ] Move state to an S3 backend (see `backend.tf`)
- [ ] Pin the AMI: a new Ubuntu release currently replaces the instances on the next apply
- [ ] Commit `.terraform.lock.hcl` (currently ignored)
