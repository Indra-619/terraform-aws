.PHONY: help init fmt validate plan apply destroy clean test

# ============================================================
# terraform-aws — Makefile
# Usage: make <target>
# ============================================================

TF_CMD      ?= terraform
TF_VAR_FILE ?= -var-file=terraform.tfvars

# Coloured output
BLUE  := $(shell tput setaf 4 2>/dev/null)
GREEN := $(shell tput setaf 2 2>/dev/null)
RED   := $(shell tput setaf 1 2>/dev/null)
RESET := $(shell tput sgr0 2>/dev/null)

# -------------------------------------------
# Core workflows
# -------------------------------------------

help:
	@echo ""
	@echo "${BLUE}terraform-aws${RESET} — available targets:"
	@echo ""
	@echo "  ${GREEN}init${RESET}       Download providers + modules"
	@echo "  ${GREEN}fmt${RESET}        Format all .tf files"
	@echo "  ${GREEN}validate${RESET}   Validate configuration"
	@echo "  ${GREEN}plan${RESET}       Preview changes (dry run)"
	@echo "  ${GREEN}apply${RESET}      Deploy infrastructure"
	@echo "  ${GREEN}destroy${RESET}    Tear down all resources"
	@echo "  ${GREEN}clean${RESET}      Remove .terraform/, .tfstate files"
	@echo "  ${GREEN}test${RESET}       Full pipeline: fmt + validate + plan"
	@echo ""

init: fmt
	@echo "${BLUE}==> Initializing...${RESET}"
	@$(TF_CMD) init -upgrade

fmt:
	@echo "${BLUE}==> Formatting .tf files...${RESET}"
	@$(TF_CMD) fmt -recursive

validate: init
	@echo "${BLUE}==> Validating configuration...${RESET}"
	@$(TF_CMD) validate $(TF_VAR_FILE)

plan: validate
	@echo "${BLUE}==> Planning changes...${RESET}"
	@$(TF_CMD) plan $(TF_VAR_FILE) -out=tfplan

apply: fmt
	@echo "${BLUE}==> Applying changes...${RESET}"
	@$(TF_CMD) apply $(TF_VAR_FILE)

destroy: fmt
	@echo "${RED}==> WARNING: Destroying all resources!${RESET}"
	@$(TF_CMD) destroy $(TF_VAR_FILE)

clean:
	@echo "${BLUE}==> Cleaning local state...${RESET}"
	@rm -rf .terraform
	@rm -f  .terraform.lock.hcl
	@rm -f  tfplan
	@rm -f  *.tfstate
	@rm -f  *.tfstate.*

test: fmt validate plan
	@echo ""
	@echo "${GREEN}==> All checks passed!${RESET}"
