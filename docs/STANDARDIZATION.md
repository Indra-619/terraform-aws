# 📏 Standardization Guide

## 🔤 Naming

- **Terraform identifiers** (resources, variables, outputs) use `snake_case`: `aws_security_group.vm_sg`, not `aws_security_group.vm-sg`.
- **AWS resource names** use hyphens: `<project>-<environment>-<role>`, e.g. `my-project-dev-bastion`.
- **Booleans** read as actions or states: `create_vpc`, `enable_nat_gateway`.

## 🏷️ Tagging

`provider.tf` applies `Project`, `Environment` and `ManagedBy` to every resource through `default_tags`. The `bastion` and `vm` modules also receive `local.common_tags` (which adds `Owner`, the caller's ARN) and add a `Name` tag:

```hcl
tags = merge(var.tags, { Name = "${var.name_prefix}-sg" })
```

## 📂 File structure

```
.
├── main.tf           # Calls modules
├── variables.tf      # Input variables
├── outputs.tf        # Key outputs
├── provider.tf       # Provider config
├── versions.tf       # Version constraints
├── tests/            # terraform test files
└── modules/<name>/   # main.tf, variables.tf, outputs.tf
```

`terraform.tfvars` holds local values and is ignored by git.

## 🔒 Security

1. **Closed by default.** No inbound rule without an explicit CIDR. Never open SSH or RDP to `0.0.0.0/0`.
2. **Narrow egress.** Open only the ports needed; justify any scanner suppression in a comment.
3. **Encryption** at rest for all stateful resources.
4. **IMDSv2** required on all instances.
5. **Least privilege** for IAM roles.
6. **ASCII only** in AWS-facing strings: security group descriptions reject characters such as `—`.
