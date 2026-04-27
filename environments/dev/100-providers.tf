terraform {
  required_version = ">= 1.5.0" # Supports pipeline 1.5.7 and latest local versions (e.g. 1.14.5)

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.0.0" # Allows latest 4.x versions
    }
    azapi = {
      source  = "azure/azapi"
      version = ">= 2.0.0" # Allows latest 2.x versions
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = ">= 3.0.0" # Allows latest 3.x versions
    }
    time = {
      source  = "hashicorp/time"
      version = ">= 0.11.0"
    }
  }
}


provider "azurerm" {
  features {
    api_management {
      purge_soft_delete_on_destroy = false
    }
    key_vault {
      purge_soft_delete_on_destroy    = false
      recover_soft_deleted_key_vaults = true
    }
  }
  resource_provider_registrations = "core"
  subscription_id                 = var.subscription_id

  # SERVICE PRINCIPAL (local use only)
  # CI/CD: Service Connection injects ARM_CLIENT_ID / ARM_TENANT_ID / ARM_CLIENT_SECRET automatically.
  # Local: Fill in terraform.tfvars and uncomment the lines below.
  # client_id     = var.client_id
  # tenant_id     = var.tenant_id
  # client_secret = var.client_secret
}

# This provider is used to register the private DNS zones in different subscription
# provider "azurerm" {
#   features {}
#   alias                           = "private_dns"
#   resource_provider_registrations = "Microsoft.Network"
#   subscription_id                 = ""

#   # Service Principal 
#   # client_id = "value"
#   # tenant_id = "value"
#   # client_secret = "value"
# }

provider "azapi" {
}

provider "azuread" {
}
