# ============================================================
# .tflint.hcl — TFLint configuration
# https://github.com/terraform-linters/tflint
# CI: tflint --init && tflint
# ============================================================

config {
  force = false
}

plugin "aws" {
  enabled = true
  version = "0.36.0"
  source  = "github.com/terraform-linters/tflint-ruleset-aws"
}

# ------------------------------------------
# Core rules (proven stable with tflint 0.54.0 + aws plugin 0.36.0)
# ------------------------------------------

rule "aws_instance_invalid_type"    { enabled = true }
rule "aws_instance_previous_type"   { enabled = true }
rule "terraform_documented_outputs" { enabled = true }
rule "terraform_documented_variables" { enabled = true }
rule "terraform_naming_convention"  { enabled = true }
