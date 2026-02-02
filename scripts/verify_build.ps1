<#
.SYNOPSIS
    Verifies the Terraform build by running formatting and validation checks.

.DESCRIPTION
    This script runs `terraform fmt` and `terraform validate` to ensure the codebase is clean and syntactically correct.
    It stops on the first error encountered.

.EXAMPLE
    ./scripts/verify_build.ps1
#>

$ErrorActionPreference = "Stop"

Write-Host "🔍 Starting Build Verification..." -ForegroundColor Cyan

# Check for Terraform
if (-not (Get-Command "terraform" -ErrorAction SilentlyContinue)) {
    Write-Error "❌ Terraform is not installed or not in PATH."
    exit 1
}

# 1. Formatting Check
Write-Host "`n📝 Checking Terraform Formatting..." -ForegroundColor Yellow
try {
    terraform fmt -recursive -check
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Formatting looks good." -ForegroundColor Green
    }
    else {
        Write-Error "❌ Formatting check failed. Run 'terraform fmt -recursive' to fix."
        exit 1
    }
}
catch {
    Write-Error "❌ Error running terraform fmt: $_"
    exit 1
}

# 2. Validation
Write-Host "`n🏗️  Validating Configuration..." -ForegroundColor Yellow
try {
    # Check if initialized
    if (-not (Test-Path ".terraform")) {
        Write-Host "⚠️  Project not initialized. Running 'terraform init -backend=false' for validation..." -ForegroundColor DarkGray
        terraform init -backend=false
    }
    
    terraform validate
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Validation successful." -ForegroundColor Green
    }
    else {
        Write-Error "❌ Validation failed."
        exit 1
    }
}
catch {
    Write-Error "❌ Error running terraform validate: $_"
    exit 1
}

Write-Host "`n🎉 Build Verification Passed!" -ForegroundColor Cyan
exit 0
