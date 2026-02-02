# 🛠️ Setup Guide

This guide will help you set up your development environment for managing AWS infrastructure with Terraform.

## 📋 Prerequisites

Ensure you have the following tools installed on your system:

### 1. Terraform
We recommend using [tfenv](https://github.com/tfutils/tfenv) to manage Terraform versions.

**Installation (via Homebrew/Linuxbrew):**
```bash
brew install tfenv
tfenv install min-required
tfenv use min-required
```

Or install manually from [Terraform Downloads](https://www.terraform.io/downloads.html).

### 2. AWS CLI (Version 2)
The AWS Command Line Interface is required for authentication.

- [Install AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/install-cliv2.html)

Verify installation:
```bash
aws --version
```

## ⚙️ Configuration

### 1. Configure AWS Credentials
It is best practice to use AWS Profiles or Environment Variables.

**Option A: AWS Profile (Recommended)**
Run the configuration wizard:
```bash
aws configure --profile my-project
```
- **Access Key ID**: Your access key.
- **Secret Access Key**: Your secret key.
- **Region**: Purpose-built region (e.g., `us-east-1`, `ap-southeast-1`).
- **Output**: `json`.

**Option B: Environment Variables**
```bash
export AWS_ACCESS_KEY_ID="anaccesskey"
export AWS_SECRET_ACCESS_KEY="asecretkey"
export AWS_DEFAULT_REGION="us-east-1"
```

### 2. Initialize the Project

Clone the repository and enter the directory:
```bash
git clone <repository-url>
cd terraform-aws
```

Initialize Terraform to download providers:
```bash
terraform init
```

## ✅ Verification

Run a plan to ensure Terraform can authenticate and read the state (if any).

```bash
terraform plan
```

If successful, you will see output indicating that the infrastructure is up-to-date or showing proposed changes.
