# Checkov Security Scan Guide

Checkov is a static code analysis tool for Infrastructure as Code (IaC). It scans your Terraform files for security vulnerabilities, compliance issues, and best practice violations before any resources are actually deployed to Azure.

---

## 1. Local Usage (Developer Machine)

Testing locally allows you to fix security issues **before** pushing code to the repository.

### A. Using the CLI (Terminal)
If you want to run a full project scan manually, use the terminal:

1.  **Navigate to your environment**:
    ```powershell
    cd environments/dev
    ```
2.  **Run the automated scan script**:
    ```powershell
    ./run-security-scan.ps1
    ```
    This script generates a Terraform plan, converts it to JSON, and scans it.

3.  **Where to see the output**:
    Checkov results are stored in the `checkov-results/` folder:
    *   **`results_cli.txt`**: A human-readable text file containing all failures and remediation guides.
    *   **`results_junitxml.xml`**: A machine-readable file used by the pipeline.

---

## 2. Pipeline Usage (Azure DevOps)

The pipeline ensures that no "insecure" code ever reaches your production environment.

### A. The Workflow
In [`azure-pipelines.yml`](../azure-pipelines.yml), the scan happens in the **Checkov Stage**:
1.  **Plan**: Generates a `tfplan.json`.
2.  **Scan**: Checkov runs against the `tfplan.json` (this is more accurate than scanning raw files because it evaluates variables and loops).
3.  **Validate**: If `soft-fail` is set to `false` in `.checkov.yaml`, the pipeline will **stop and fail** if any "HIGH" severity issues are found.

### B. Where to see results in the Pipeline
You don't need to read logs in the pipeline. Instead:
1.  Go to your **Pipeline Run** in Azure DevOps.
2.  Click on the **Tests** tab at the top.
3.  You will see a visual dashboard of all **Passed** and **Failed** security checks.
4.  Click on a failed test to see the **Remediation Guide** (the same "Guide" text you see in your local YAML policies).

---

## 3. Configuration (`.checkov.yaml`)

The [`.checkov.yaml`](../.checkov.yaml) file in the root directory controls how Checkov behaves:

| Setting | Purpose |
| :--- | :--- |
| `quiet: true` | Only shows failures (hides the noise of passing tests). |
| `soft-fail: false` | Forces the pipeline to fail if a violation is found. |
| `external-checks-dir` | Tells Checkov where to find your custom Azure policies. |
| `check` | A whitelist of specific policies to run (prevents 1000s of irrelevant checks). |

---

## 4. Custom Policies

Custom policies are stored in the [`Checkov-policies/`](../Checkov-policies/) directory. These are YAML files that define your specific business rules, such as:
*   **Naming Conventions**: Ensuring VNETs start with `VNET-`.
*   **Resource Protection**: Ensuring `prevent_destroy` is enabled on critical resources.
*   **Network Security**: Blocking public access to Storage Accounts or Databases.

**Example Policy Structure:**
```yaml
metadata:
  name: "Ensure Subnet starts with SNET-"
  id: "CUSTOM_AZURE_PREFIX_SNET_001"
  guideline: "Rename the resource. Must start with 'SNET-'"
definition:
  attribute: "name"
  operator: "starting_with"
  value: "SNET-"
```
