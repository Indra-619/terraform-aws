# 📏 Standardization Guide

consistency is key to managing infrastructure at scale. This document outlines the standards for this Terraform project.

## 🔤 Naming Conventions

All names must use **`snake_case`**.

### Resources
Format: `[resource_type]_[logical_name]`

- **Good**: `aws_s3_bucket.app_data`, `aws_security_group.web_lb`
- **Bad**: `aws_s3_bucket.AppData`, `aws_security_group.web-lb`

### Variables
Variables should include units or clear descriptors where applicable.

- `instance_count` (not `count`)
- `disk_size_gb` (not `disk_size`)
- `is_enabled` (for booleans)

## 🏷️ Tagging Strategy

Every resource that supports tagging **MUST** have a `tags` arguments merging the `common_tags` variable with resource-specific tags.

**Required Tags:**

| Tag Key | Description | Example |
| :--- | :--- | :--- |
| `Project` | Name of the project | `Alpha` |
| `Environment` | Deploy environment | `dev`, `prod` |
| `ManagedBy` | Tool managing the resource | `Terraform` |
| `Owner` | Team or Person responsible | `PlatformTeam` |

**Implementation Example:**

```hcl
locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_instance" "app" {
  # ... config ...
  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${var.environment}-app"
    Role = "Application Server"
  })
}
```

## 📂 File Structure

Keep modules self-contained and root configurations minimal.

```bash
.
├── main.tf             # 🟢 Calls modules
├── variables.tf        # 📥 Global input variables
├── outputs.tf          # 📤 Key outputs (e.g., LB DNS name)
├── provider.tf         # ☁️ Provider config
├── versions.tf         # 📌 Terraform & Provider version constraints
├── terraform.tfvars    # 📝 Variable values (usually ignored in git)
└── modules/
    └── [module_name]/
        ├── main.tf     # Resources
        ├── variables.tf# Module inputs
        └── outputs.tf  # Module outputs
```

## 🔒 Security Standards

1.  **No Open Access**: Security groups should never allow `0.0.0.0/0` on sensitive ports (SSH/RDP) unless strictly behind a VPN/Bastion.
2.  **Encryption**: Enable encryption at rest for all stateful resources (EBS, S3, RDS).
3.  **Least Privilege**: IAM roles should have only the permissions strictly necessary.
