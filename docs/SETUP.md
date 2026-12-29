# 🛠️ Setup Guide

## 📋 Prerequisites

- **Terraform** 1.7 or newer is recommended. `versions.tf` allows 1.0, but `terraform test` needs 1.7. CI uses 1.10.0.
  With [tfenv](https://github.com/tfutils/tfenv): `tfenv install latest && tfenv use latest`.
- **AWS CLI v2** to authenticate and use Session Manager: [install guide](https://docs.aws.amazon.com/cli/latest/userguide/install-cliv2.html).

## ⚙️ Configure AWS credentials

Prefer short-lived credentials (IAM Identity Center):

```bash
aws configure sso --profile my-project
export AWS_PROFILE=my-project
```

With an access key instead, run `aws configure --profile my-project`. Never commit keys.

## 🚀 First run

```bash
git clone https://github.com/Indra-619/terraform-aws.git
cd terraform-aws
./setup.sh
```

`setup.sh` formats, initialises and validates the code, then creates `terraform.tfvars` from the example. Edit that file: set `project_name` and `environment`, and choose a VPC mode (see the [README](../README.md#choose-a-vpc-mode)).

## ✅ Verify

```bash
terraform plan
```

With the default `create_vpc = false`, the plan fails until a VPC and subnets with the required tags exist.

## 🧰 Makefile

`make plan` and `make apply` read `terraform.tfvars`.

> **Warning:** `make clean` deletes local `*.tfstate` files. State is local by default, so Terraform would lose track of deployed resources. Run `terraform destroy` first.
