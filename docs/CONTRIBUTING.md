# 🙌 Contributing Guide

We welcome contributions to improve this infrastructure! Please follow these guidelines to ensure a smooth collaboration process.

## 🌿 Branching Strategy

We follow the **Git Flow** basic principles:

| Branch | Purpose | Protected? |
|--------|---------|------------|
| `main` | Production-ready code. | ✅ Yes |
| `feature/*` | New infrastructure features (e.g., `feature/add-rds`). | ❌ No |
| `fix/*` | Bug fixes (e.g., `fix/security-group-rule`). | ❌ No |
| `chore/*` | Maintenance, docs, upgrades (e.g., `chore/update-readme`). | ❌ No |

## 🛠️ Development Workflow

1.  **Fork & Clone**: Fork the repo and clone it locally.
2.  **Create Branch**: `git checkout -b feature/my-new-feature`
3.  **Make Changes**: Edit the Terraform code.
4.  **Format**: Always run `terraform fmt -recursive` to ensure style consistency.
5.  **Validate**: Run `terraform validate` to check for syntax errors.
6.  **Plan**: Run `terraform plan` to ensure your changes result in the expected infrastructure updates.

## 📝 Commit Messages

We use [Conventional Commits](https://www.conventionalcommits.org/) to automate changelogs and semantic versioning.

**Structure:**
```text
<type>(<scope>): <short summary>

<detailed description>

<footer>
```

**Examples:**
- `feat(vpc): add private subnets for database`
- `fix(ec2): update instance type to t3.medium`
- `docs(readme): fix typo in setup instructions`

## 🔍 Pre-Commit Hooks (Optional but Recommended)

We recommend using [pre-commit](https://pre-commit.com/) to automatically check your code before committing.

1. Install `pre-commit`.
2. Run `pre-commit install`.

This will automatically run `terraform fmt` and `tflint` (if installed) on your changes.

## 🚀 Pull Request Process

1.  Push your branch to your fork.
2.  Open a Pull Request (PR) against `main`.
3.  Fill out the PR template describing your changes.
4.  Wait for review and address any feedback.
