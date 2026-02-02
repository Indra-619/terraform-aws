# 🧪 Testing Guide

This document outlines the testing strategy for the Terraform AWS project. We aim to catch errors early in the development cycle using static analysis and validation tools.

## 🛡️ Types of Tests

We use the following types of tests:

1.  **Formatting Checks (`terraform fmt`)**: Ensures the code follows a consistent style.
2.  **Validation (`terraform validate`)**: Checks for syntax errors and internal consistency.
3.  **Linting (`tflint`)**: (Optional) Checks for best practices and potential errors.

## 🏃 Running Tests

### 1. Static Analysis (Local)

We provide a PowerShell script to run the essential checks easily.

**Prerequisites:**
- Terraform must be installed.
- PowerShell (Core or Windows PowerShell).

**Command:**
```powershell
./scripts/verify_build.ps1
```

**What it does:**
- Runs `terraform fmt -recursive -check` to detect unformatted files.
- Runs `terraform validate` to ensure configuration validity.

### 2. Manual Verification

After deployment, verify the infrastructure by checking:

- **EC2 Dashboard**: Instance is running with the correct name and tags.
- **Security Groups**: Rules are correctly applied (e.g., SSH allowed).
- **Volumes**: Root volume is encrypted.

## 🐛 Troubleshooting Common Issues

- **`Active Configuration has no backend`**: Run `terraform init` to initialize the backend.
- **`Missing required argument`**: Check `variables.tf` and ensure all required variables are set in `terraform.tfvars` or command line.
- **`Error acquiring the state lock`**: If a previous run crashed, you might need to force unlock (use with caution).
