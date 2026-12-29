# 🧪 Testing Guide

None of these checks create AWS resources.

| Check | Command | What it catches |
|---|---|---|
| Format | `terraform fmt -recursive -check` | Style |
| Validate | `terraform validate` | Syntax and internal consistency |
| Plan tests | `terraform test` | Errors that only appear at plan time, using a mocked AWS provider (Terraform 1.7+) |
| Lint | `tflint --init && tflint` | Provider-specific mistakes (optional locally) |
| Security | `trivy config .` | Misconfigurations (optional locally) |

Run `terraform init -backend=false` first. Note that `make test` runs `fmt`, `validate` and a real `plan`; it does not run `terraform test`.

On Windows, `./scripts/verify_build.ps1` runs the format and validate checks.

The mocked tests do not check the rules of the real AWS API. Only an `apply` in a test account does that.

## 🤖 CI (`.github/workflows/terraform.yml`)

- **Format & Validate:** fmt, init, validate, `terraform test`, TFLint.
- **Security Scan:** Trivy; fails on CRITICAL or HIGH findings.
- **Secrets Scan:** TruffleHog.
- **Terraform Plan:** real plan on pull requests, skipped unless the repository variable `ENABLE_AWS_PLAN` is `true` and the `AWS_ROLE_ARN` secret exists.

## 🔎 After `apply`

- Both instances show as online in Session Manager.
- On the VM, `systemctl is-active nginx` prints `active`.
- Security groups have no inbound rule you did not ask for.
- Root volumes are encrypted.

## 🐛 Troubleshooting

- **`no matching EC2 VPC found`:** tag your VPC, or set `create_vpc = true`.
- **`Invalid index` in `modules/vpc`:** a subnet tagged `Network = public` or `private` is missing.
- **nginx missing on the VM:** the private subnet has no outbound access. Enable the NAT Gateway, then replace the instance: `terraform apply -replace=module.vm.aws_instance.this`.
- **`Error acquiring the state lock`** (remote backend only): use `force-unlock` only when no other run is active.
