# ============================================================
# Pull Request Template
# ============================================================
name: Pull Request
description: Template for submitting changes to terraform-aws
title: "[TYPE] Brief description"
labels: []
body:
  - type: markdown
    attributes:
      value: |
        ## Summary
        Briefly describe what this PR changes and why.

        ## Checklist
        - [ ] `terraform fmt` passes locally
        - [ ] `terraform validate` passes locally
        - [ ] `tflint` passes locally (if installed)
        - [ ] No secrets or hardcoded values added
        - [ ] Variables documented in `terraform.tfvars.example`
        - [ ] README updated if behaviour changed
