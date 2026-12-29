# 🙌 Contributing Guide

## 🌿 Branches

Work on a branch and open a pull request against `main`.

| Branch | Purpose |
|---|---|
| `feature/*` | New infrastructure features |
| `fix/*` | Bug fixes |
| `docs/*`, `chore/*` | Documentation and maintenance |

## 🛠️ Workflow

1. Fork and clone the repository.
2. Create a branch, e.g. `git switch -c feature/add-rds`.
3. Make your changes.
4. Run the checks in [TESTING.md](TESTING.md): `terraform fmt -recursive`, `terraform validate`, `terraform test`.
5. Run `terraform plan` against a test account if you have one.

## 📝 Commit messages

[Conventional Commits](https://www.conventionalcommits.org/):

```text
<type>(<scope>): <short summary>
```

Examples: `feat(vpc): add database subnets`, `fix(vm): require IMDSv2`, `docs: update setup guide`.

## 🔍 Pre-commit

`.pre-commit-config.yaml` does not work as committed (it references a hook and a var file that do not exist). Run the checks above by hand until it is fixed.

## 🚀 Pull requests

1. Push your branch and open a PR against `main`.
2. Fill in the PR template.
3. Wait for CI and review, then address feedback.
