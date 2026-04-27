# This file provides the ACTUAL VALUES for the variables.
# It is the only file you usually need to change when adding or removing apps.

# For more information on SKUs check: ./more-info/sku.md
# For more information on variables check: ./more-info/variables.md

# Provider Authentication
# CI/CD: Azure DevOps Service Connection injects credentials automatically.
# Local: Uncomment and fill in the values below to run terraform locally with a Service Principal.

# client_id     = ""
# client_secret = ""
# tenant_id     = ""

subscription_id     = "a055f8cd-2e27-42ab-b83e-ba833f5f7fa4"
resource_group_name = "rg-qe-terraform-codetest"
location            = "swedencentral"
location2           = "uaenorth"

# MODULE TOGGLES (Set to false to prevent creation)
feature_toggles = {

  # Always set vnet and subnet to true before deploying any other resource

  #Network Toggle
  vnet   = false
  subnet = false

  # Monitoring
  log_analytics = false

  # Virtual Machine
  vm_linux   = false
  vm_windows = false

  # Storage Account
  storage_account = false

  # Application Services
  app_service = false
  key_vault   = false
  apim        = false
  service_bus = false
  redis       = false
  postgresql  = false
  event_grid  = false
  logic_app   = false
  event_hub   = false

  cosmos_db    = false
  function_app = false
  acr          = false

  azure_bastion = false

  # AI services — set to true to enable resources + private endpoints
  ai_foundry = false
  openai     = false
  ai_search  = false
}



# Naming

naming = {
  "env"          = "test"
  "project"      = "infra-tpl"
  "project_caps" = "Infra-Template"
  "location_id"  = "sc"
}

