#!/bin/bash

# ===================================================================================
# TERRAFORM SECURITY SCAN AUTOMATION (BASH)
# ===================================================================================
# This script automates the generation of a Terraform plan, converts it to JSON, 
# and executes a Checkov security scan. It also handles dependency installation.
# ===================================================================================

# Exit immediately if a command exits with a non-zero status
set -e

echo -e "\n\033[0;36m[0/3] Checking Dependencies...\033[0m"

# Check for Python
if ! command -v python &> /dev/null; then
    echo -e "\033[0;31mError: Python is not installed. Please install Python to run Checkov.\033[0m"
    exit 1
fi

# Check for Checkov
if ! python -m checkov.main --version &> /dev/null; then
    echo -e "\033[0;33mCheckov not found. Attempting to install via pip...\033[0m"
    python -m pip install --upgrade pip
    python -m pip install checkov
    echo -e "\033[0;32mCheckov installed successfully!\033[0m"
fi

echo -e "\n\033[0;36m[1/3] Generating Terraform Plan...\033[0m"
terraform plan --out tfplan

echo -e "\n\033[0;36m[2/3] Converting Plan to JSON for analysis...\033[0m"
terraform show -json tfplan > tfplan.json

echo -e "\n\033[0;36m[3/3] Running Checkov Security Scan on Plan File...\033[0m"
# Scanning the generated JSON plan ensures we only scan active resources!
python -m checkov.main -f tfplan.json --config-file ../../.checkov.yaml

echo -e "\n\033[0;32m=====================================================================\033[0m"
echo -e "\033[0;32mScan Process Finished\033[0m"
echo -e "\033[0;32m=====================================================================\033[0m"
