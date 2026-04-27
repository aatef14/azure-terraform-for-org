# This file DECLARES the variables and their types.
# It acts like a "data contract" for your infrastructure.

variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "resource_group_name" {
  description = "Existing resource group name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "location2" {
  description = "Second Azure region (Optional)"
  type        = string
  default     = ""
}

# Naming

variable "naming" {
  type = object({
    env          = string
    project      = string
    project_caps = string
    location_id  = string
  })
}


variable "feature_toggles" {
  type = map(bool)

  default = {
    storage_account = true
    app_service     = true
    key_vault       = true
    apim            = true
    service_bus     = true
    cosmos_db       = true
    redis           = true
    postgresql      = true
    event_grid      = true
    logic_app       = true
    event_hub       = true
    vm_linux        = true
    function_app    = true
    acr             = true
    vm_windows      = true
    azure_bastion   = true
    vnet            = true
    subnet          = true
    log_analytics   = true
    # AI services
    ai_foundry = false
    openai     = false
    ai_search  = false
  }
}


# ===================================================================================
# SERVICE PRINCIPAL VARIABLES (optional — for local runs only)
# In CI/CD, the Azure DevOps Service Connection handles auth automatically.
# Only fill these in terraform.tfvars when running terraform locally.
# ===================================================================================

variable "client_id" {
  type        = string
  description = "Service Principal Client ID (local use only)"
  default     = ""
}

variable "client_secret" {
  type        = string
  sensitive   = true
  description = "Service Principal Client Secret (local use only)"
  default     = ""
}

variable "tenant_id" {
  type        = string
  description = "Service Principal Tenant ID (local use only)"
  default     = ""
}
