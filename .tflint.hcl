# ============================================================
# .tflint.hcl — TFLint configuration
# https://github.com/terraform-linters/tflint
# Install: brew install tflint
# Run:     tflint
# ============================================================

config {
  module = true
  force = false
}

plugin "aws" {
  enabled = true
  version = "0.36.0"
  source  = "github.com/terraform-linters/tflint-ruleset-aws"
}

# -------------------------------------------
# Rules: https://github.com/terraform-linters/tflint/blob/master/docs/rules/
# -------------------------------------------

# Security / IAM
rule "aws_instance_invalid_type"        { enabled = true } # reject unknown instance types
rule "aws_instance_previous_type"       { enabled = true } # warn if using previous-gen type (e.g. t2 vs t3)
rule "aws_iam_policy_invalid_action"    { enabled = true } # reject invalid IAM actions
rule "aws_iam_policy_invalid_effect"   { enabled = true } # reject invalid effects
rule "aws_iam_policy_statement_invalid" { enabled = true } # check statement structure

# Storage
rule "aws_instance_invalid_root_block_device_type"  { enabled = true } # reject non-gp3 root
rule "aws_instance_invalid_root_block_device_size"  { enabled = true } # warn on undersized root

# Networking
rule "aws_vpc_security_group_invalid_cidr_block" { enabled = true } # reject invalid CIDR
rule "aws_vpc_default_tag"                        { enabled = true } # enforce mandatory tags

# Formatting
rule "terraform_deprecated_interpolation" { enabled = true } # warn on ${ } syntax (use heredoc)
rule "terraform_documented_outputs"        { enabled = true } # require description in outputs
rule "terraform_documented_variables"     { enabled = true } # require description in variables
rule "terraform_naming_convention"        { enabled = true } # enforce snake_case naming
