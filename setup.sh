#!/usr/bin/env bash
# ============================================================
# setup.sh — First-time setup for terraform-aws
# Run once after cloning: ./setup.sh
# ============================================================

set -euo pipefail

BLUE='\033[0;34m'
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[0;33m'
RESET='\033[0m'

log()  { echo -e "${BLUE}[setup]${RESET} $*"; }
warn() { echo -e "${YELLOW}[warn]${RESET} $*"; }
ok()   { echo -e "${GREEN}[ok]${RESET}   $*"; }
die()  { echo -e "${RED}[die]${RESET}  $*" >&2; exit 1; }

# -------------------------------------------
# Detect tools
# -------------------------------------------
check() {
  if command -v "$1" &>/dev/null; then
    ok "$1 found: $(command -v "$1")"
  else
    warn "$1 not found — install it for best experience"
  fi
}

log "Checking installed tools..."
check terraform
check tflint
check tfsec
check checkov
check aws
echo ""

# -------------------------------------------
# Terraform: fmt + init + validate
# -------------------------------------------
if command -v terraform &>/dev/null; then
  log "Running: terraform fmt -recursive..."
  terraform fmt -recursive

  log "Running: terraform init..."
  terraform init -upgrade

  log "Running: terraform validate..."
  if terraform validate; then
    ok "terraform validate passed"
  else
    die "terraform validate FAILED — fix errors before proceeding"
  fi
else
  die "terraform not found — aborting"
fi

# -------------------------------------------
# Copy tfvars.example → terraform.tfvars
# -------------------------------------------
if [ ! -f terraform.tfvars ]; then
  log "Creating terraform.tfvars from example..."
  cp terraform.tfvars.example terraform.tfvars
  ok "Created terraform.tfvars — edit it with your values"
else
  ok "terraform.tfvars already exists — skipping"
fi

# -------------------------------------------
# Check for required AWS credentials
# -------------------------------------------
if command -v aws &>/dev/null; then
  log "Checking AWS credentials..."
  if aws sts get-caller-identity &>/dev/null; then
    ACCOUNT=$(aws sts get-caller-identity --query 'Account' --output text)
    ok "AWS credentials OK — Account: $ACCOUNT"
  else
    warn "AWS credentials not configured — run 'aws configure' first"
  fi
fi

echo ""
log "Setup complete."
log "Next steps:"
log "  1. Edit terraform.tfvars with your values"
log "  2. Tag your VPC (if create_vpc=false):"
log "       VPC:          Environment = <your-env>"
log "       Public subnet:  Environment = <your-env>, Network = public"
log "       Private subnet: Environment = <your-env>, Network = private"
log "  3. Run: make plan"
log "  4. Review plan, then: make apply"
echo ""
