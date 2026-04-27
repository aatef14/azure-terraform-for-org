# 🏗️ Terraform Infrastructure Template

This template is a production-ready framework for provisioning Azure resources with a **Security-First** mindset. It uses a modular architecture to ensure infrastructure is consistent, scalable, and fully isolated from the public internet.

---

## 📂 Project Structure

```text
. (Root Repository)
├── modules/                    # 🏗️ REUSABLE BUILDING BLOCKS (Shared Logic)
│   ├── vnet/                   # Virtual Network
│   ├── subnet/                 # Subnets
│   ├── key-vault/              # Secrets Management
│   ├── app-service/            # Docker-based Web Apps
│   ├── function-app-container/ # Docker-based Functions
│   ├── postgresql/             # Managed Databases
│   └── (others...)             # AI, Redis, Bus, etc.
├── environments/               # 🌍 ENVIRONMENT DEFINITIONS
│   ├── dev/                    # Development (Source of Truth)
│   ├── stg/                    # Staging
│   └── prod/                   # Production
├── more-info/                  # 📖 Reference Guides & Documentation
├── scripts/                    # 🛠️ Automation (Sync Scripts)
└── README.md                   # This file
```

### Environment File Breakdown

Each environment directory (`dev/`, `stg/`, `prod/`) contains chronologically numbered files based on resource deployment dependencies to ensure smooth provisioning:

| File Prefix | Purpose | Who Edits? |
| :--- | :--- | :--- |
| **`00-terraform.auto.tfvars`** | ✏️ **PRIMARY CONFIG** — Values, toggles, and service definitions | Everyone |
| **`00-*`** | Core setup files (`backend.tf`, `data_source.tf`, `main.tf`) | Terraform devs |
| **`01-virtual-network.tf`** | 🌐 Networking — Virtual Networks definitions | Terraform devs |
| **`02-subnet.tf`** | 🔀 **SUBNET MANAGEMENT** — Uncomment/add subnets here when enabling new services | Everyone |
| **`03-private-endpoint.tf`** | 🔒 Centralized Private Endpoints map | Terraform devs |
| **`04-07`** | NSGs, Route Tables, Public IPs, Private DNS Zones | Terraform devs |
| **`08-23`** | Application Services (Key Vault, Storage, App Service, Databases, VMs, AI Foundry) | Terraform devs |
| **`24-25`** | Monitoring & Logging (Log Analytics Workspace, Diagnostic Settings) | Terraform devs |
| **`98-variables.tf`** | Data contract — variable declarations, types, and feature toggles | Terraform devs |
| **`99-outputs.tf`** | Infrastructure outputs | Terraform devs |
| **`100-providers.tf`** | Terraform provider configuration (AzureRM, AzureAD, AzAPI) | Terraform devs |
| **`run-security-scan.*`** | 🛡️ Security scan automation scripts (Checkov) | Everyone |

---

## 🛡️ Security & Compliance

This template integrates **Checkov** for static code analysis to enforce cloud security best practices before deployment.
*   **Automated Scanning**: Run `./run-security-scan.sh` (Linux/Mac) or `.\run-security-scan.ps1` (Windows) to validate your configurations against Azure security benchmarks.
*   **Hardened Configurations**: Modules are pre-configured to pass Checkov policies (e.g., enforcing `https_only`, minimum TLS 1.2, disabling FTP, and disabling public network access by default).
*   **State Drift Prevention**: Features like `sticky_settings` are managed via lifecycle rules to prevent drift when using Azure DevOps deployment tasks.

---

## 🛡️ Networking & Architecture (The Security Triangle)

To ensure maximum security, this template follows a **Private-Link-First** strategy. Resources are hidden from the public internet using three core pillars:

### 1. 🌐 VNet Integration (Outbound)
All apps (Logic Apps, Function Apps, Web Apps) are "injected" into a Virtual Network.
*   **Purpose**: Allows the app to talk to other private resources (like a Database or Key Vault).
*   **Setting**: `vnet_route_all_enabled = true` ensures even internet traffic goes through your secure network.
*   **Multi-Region**: Two VNets — Primary Region (`vnet_pri`) and Secondary Region (`vnet_sec`) — provide geographic distribution.

### 2. 🔒 Private Endpoints (Inbound)
Instead of a public URL, we create a Private Endpoint (**PEP**) for every service.
*   **Purpose**: This gives the service a **private IP address** within your VNet.
*   **Security**: Public network access is explicitly **disabled** at the resource level.
*   **Centralized**: All PEPs are defined in `pep.tf` using a data-driven `locals` map, filtered by feature toggles.

### 3. 📛 Private DNS Zones (Resolution)
Because resources use private IPs, we need a way to translate names (e.g., `myservice.azurewebsites.net`) to those private IPs.
*   **Purpose**: The `pdns` module creates "Zones" (the phonebook) and links them to your VNets.
*   **Flexibility**: You can either **create** new zones using `pdns.tf` or **reference** existing ones in `data_source.tf` (simply uncomment the relevant block).
*   **Toggle-Aware**: DNS zones are only active for enabled services.

---

## 🔐 Identity & Access Control (Key Vault)

This template uses **System-Assigned Managed Identities** and **Automated Access Policies** to secure your credentials.

### 1. Managed Identities
All compute services (Web Apps, Function Apps) are provisioned with a Managed Identity. This gives the app a unique ID in Azure AD without requiring a password or secret.

### 2. Azure RBAC Roles (Recommended)
Access to Key Vault is managed via standard Azure Roles (IAM):
*   **Admins**: Assigned the **"Key Vault Administrator"** role for full management of secrets, keys, and certificates.
*   **Services**: Any enabled App or Function is automatically assigned the **"Key Vault Secrets User"** role. This is a secure, read-only role that allows apps to read secrets without permission to manage them.
*   **Least Privilege**: This model follows modern security standards and replaces the legacy Access Policy model.

> [!IMPORTANT]
> **Permission Requirement**: To assign RBAC roles, the Service Principal or Service Connection running Terraform MUST have **'Owner'** or **'User Access Administrator'** permissions on the subscription. 'Contributor' is not enough to manage role assignments.

---

---

## 🚀 How to Provision Resources

*For users who just want to create resources.*

### 1. The Toggle System
In `terraform.tfvars`, turn entire categories on or off using **Feature Toggles**:
```hcl
feature_toggles = {
  storage_account = true
  app_service     = true
  function_app    = false   # Disabled — won't be created
  # ...
}

# AI services have separate toggles
enable_ai_foundry = true
enable_ai_search  = true
enable_openai     = true
```

### 2. Dynamic Placement (The Subnet Lookup Map)
When adding an app, you simply specify its `subnet_key`. The system automatically looks up the correct Resource ID from the `local.subnets_lookup` map in `subnet.tf`.

```hcl
# In subnet.tf — the subnet lookup map
locals {
  subnets_lookup = {
    pep_pri   = module.subnets_pri["pep"].subnet_id
    fend_pri  = module.subnets_pri["frontend"].subnet_id
    # ...
  }
}
```

### 3. Adding a New Web App Instance
Just add an entry to the `app_service_config` map in `app-service.tf` (or `terraform.tfvars`):
```hcl
app_service_config = {
  "fend" = {
    app_service_name       = "app-frontend-${var.naming.project}-${var.naming.env}-01"
    sku_name               = "P1v3"
    subnet_key             = "frontend_sc" # Refers to local.subnets_lookup
    zone_balancing_enabled = true
    docker_image_name      = "mcr.microsoft.com/appsvc/staticsite:latest"
    app_settings           = { "DEBUG" = "true" }
  }
}
```

### 4. Deployment Steps
1. Navigate to the target environment directory (e.g., `environments/dev/`).
2. Run `terraform init`.
3. Run `terraform plan` to audit changes.
4. Run `terraform apply` to deploy.
5. To sync environments, use the scripts in `scripts/` folder.

---

## 🖥️ Unified Virtual Machine Module

Our **`vm`** module provides a simplified, data-driven way to manage both Linux and Windows workloads consistently:

*   **OS Type Toggle**: Set `os_type` to `"Linux"` or `"Windows"` within your `local.vm_configs` in `virtual-machines.tf`.
*   **No Public IP (By Default)**: VMs are private by default. Public IPs can be added dynamically via `public-ip.tf`.
*   **Automatic NSG Association**: Managed via the `nsg.tf` file using the `nic_ids` map.
*   **Scale-via-Locals**: VMs are managed directly inside `virtual-machines.tf` for granular control without cluttering `.tfvars`.

---

## 🧠 AI Foundry Integration

The template includes full support for **Azure AI Foundry** with:
*   **AI Foundry Hub** — Central workspace for AI projects (requires Storage Account + Key Vault)
*   **AI Foundry Project** — Individual AI project linked to the Hub
*   **Azure OpenAI** — GPT-4o and text-embedding model deployments
*   **AI Search** — Cognitive Search for RAG patterns
*   **Automatic Connections** — Hub-to-OpenAI and Hub-to-Search connections are auto-created
*   **Private Endpoints** — All AI services get PEPs for secure access

Enable AI features independently:
```hcl
enable_ai_foundry = true    # Hub + Project
enable_ai_search  = true    # Cognitive Search
enable_openai     = true    # Azure OpenAI
```

---

## 🛠️ Development & Extension

*For Terraform Developers extending the template.*

### Step 1: Create the Module
1. Create a new folder in `modules/my-new-service/`.
2. Define `main.tf`, `variables.tf`, and `outputs.tf`.

### Step 2: Update Data Contract
Update `environments/dev/variables.tf` to include:
- A `map(object({...}))` variable for the new service config.
- A feature toggle key in the `feature_toggles` default map.

### Step 3: Add the Module
Add a `module` block in `main.tf` using `for_each`:
```hcl
module "my_service" {
  for_each = var.feature_toggles["my_service"] ? var.my_service_config : {}
  source   = "../../modules/my-new-service"
  name     = each.value.name
  # ... other variables
}
```

### Step 4: Add Private Endpoint (if needed)
Add an entry in `pep.tf`'s `local.private_endpoints` map:
```hcl
my_service = {
  enabled                        = var.feature_toggles["my_service"]
  name                           = "pep-${var.my_service_config["svc_1"].name}"
  subnet                         = "pri"
  private_connection_resource_id = module.my_service["svc_1"].service_id
  subresource_names              = ["mySubresource"]
  private_dns_zone_ids           = [local.dns_zone_ids["my_dns_key"]]
  # ...
}
```

### Step 5: Add DNS Zone (if needed)
Add an entry in `pdns.tf`'s `local.private_dns_zones` map:
```hcl
my_dns_key = var.feature_toggles["my_service"] ? "privatelink.myservice.azure.com" : null
```

### Step 6: Sync Environments
Run the sync script to propagate changes to `stg/` and `prod/`.

---

## 💡 Key Design Patterns

*   **Scale-via-Data**: We use `for_each` loops instead of static blocks. Scale by editing `.tfvars` (or internal maps in `vnet.tf/subnet.tf`) without touching core logic.
*   **Toggle-Driven**: Every service category can be independently enabled/disabled via `feature_toggles`.
*   **Avoid Numeric Indices**: We use name-based keys (e.g., `["fend"]`, `["qc"]`) instead of `[0]` to prevent accidental resource destruction during shifts.
*   **Centralized PEP Registry**: All private endpoints (except AI) are defined in a single `locals` map in `pep.tf`, filtered by the `enabled` flag.
*   **Decoupling**: We separate **Compute** (`main.tf`), **VNet** (`vnet.tf`), **Subnets** (`subnet.tf`), **DNS** (`pdns.tf`), **Security** (`pep.tf`), and **AI** (`foundry.tf`) into split files for clarity.
*   **Auto-Naming**: Standardized prefixes (e.g., `pep-`, `snet-`, `vnet-`) ensure compliance.
*   **Multi-Region**: Multiple VNets across Primary and Secondary regions are provisioned from a single map for easy consistency.

---

## 📖 Reference Guides
*   **[Provisioning Guide](more-info/PROVISIONING_GUIDE.md)**
*   **[SKU Reference Guide](more-info/sku.md)**
*   **[Private DNS & PEP Flow](more-info/pdns.md)**
*   **[Data Source Architecture (DNS)](more-info/datasource.md)**
*   **[AI Foundry Hub Guide](more-info/foundry.md)**

---

## 📜 License
This project is licensed under the Apache-2.0 License. See [LICENSE](LICENSE) for details.
