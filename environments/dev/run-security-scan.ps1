# ===================================================================================
# TERRAFORM SECURITY SCAN AUTOMATION
# ===================================================================================
# This script automates the generation of a Terraform plan, converts it to JSON, 
# and executes a Checkov security scan. It also handles dependency installation.
# ===================================================================================

$ErrorActionPreference = "Stop"

# --- Dependency Check & Resolution ---
Write-Host "[0/3] Checking Dependencies..." -ForegroundColor Cyan

# Check if Python is installed
if (-not (Get-Command "python" -ErrorAction SilentlyContinue)) {
    Write-Host "Error: Python is not installed. Please install Python to run Checkov." -ForegroundColor Red
    exit 1
}

# Check if Checkov is installed via Python module
$checkovInstalled = python -m checkov.main --version 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Checkov not found. Attempting to install via pip..." -ForegroundColor Yellow
    python -m pip install --upgrade pip
    python -m pip install checkov
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Error: Failed to install Checkov. Please install it manually: pip install checkov" -ForegroundColor Red
        exit 1
    }
    Write-Host "Checkov installed successfully!" -ForegroundColor Green
}

Write-Host "`n[1/3] Generating Terraform Plan..." -ForegroundColor Cyan
terraform plan --out tfplan
if ($LASTEXITCODE -eq 1) { exit 1 }

Write-Host "`n[2/3] Converting Plan to JSON for analysis..." -ForegroundColor Cyan
terraform show -json tfplan > tfplan.json

Write-Host "`n[3/3] Running Checkov Security Scan on Plan File..." -ForegroundColor Cyan
# Scanning the generated JSON plan ensures we only scan active resources!
python -m checkov.main -f tfplan.json --config-file ../../.checkov.yaml

Write-Host "`n=====================================================================" -ForegroundColor Green
Write-Host "Scan Process Finished" -ForegroundColor Green
Write-Host "=====================================================================" -ForegroundColor Green
