# ===================================================================================
# AZURE STORAGE ACCOUNT CONFIGURATION
# ===================================================================================
# This file manages Storage Accounts and their associated containers and file shares.
# It uses a local-driven approach for scalability and ease of management.
#
# HOW TO USE:
# 1. Modify the 'storage_accounts' map below to manage accounts.
# 2. Add 'containers' or 'file_shares' nested blocks for resource provisioning.
# 3. Use 'public_network_access_enabled' to toggle public access (Defaults to true).
#
# CRITICAL SAFETY & BREAKING CHANGES:
# - DESTRUCTION: Changing the 'name' of a storage account triggers a DELETE and 
#   CREATE action. ALL DATA in all containers/shares will be PERMANENTLY LOST.
# - REPLICATION: Changing 'replication_type' (e.g., LRS -> GRS) is generally 
#   non-destructive but may incur costs and take time to synchronize.
# - NETWORK ACLS: Modifying storage firewall rules can block access for CI/CD agents.
# ===================================================================================
locals {
  storage_accounts = {
    #################################### Storage Account -1 ####################################
    "st-1" = {
      name                          = "st${replace(var.naming.project, "-", "")}${var.naming.env}01"
      tier                          = "Standard"
      replication_type              = "LRS"
      kind                          = "StorageV2"
      public_network_access_enabled = false

      # Example: Override public access (Defaults to true in Dev anyway)
      # public_network_access_enabled = true

      # Example: Define CORS Rules for the storage account
      # cors_rules = [
      #   {
      #     allowed_headers    = ["*"]
      #     allowed_methods    = ["GET", "OPTIONS", "POST", "PUT"]
      #     allowed_origins    = ["https://yourwebsite.com"]
      #     exposed_headers    = ["*"]
      #     max_age_in_seconds = 200
      #   }
      # ]

      containers = {
        "logs" = {
          container_name        = "logs"
          container_access_type = "private"
        },
        "test" = {
          container_name        = "test"
          container_access_type = "private"
        },
      }

      # file_shares = {
      #   "share1" = {
      #     share_name = "share1"
      #     quota      = 1024
      #   }
      # }

    },
    #################################### Storage Account -2 ####################################


    # "st-logic" = {
    #   name             = "stlogicdevsc01"
    #   tier             = "Standard"
    #   replication_type = "LRS"
    #   kind             = "StorageV2"
    #   containers = {
    #     "workflow-state" = { 
    #       container_name        = "workflow-state"
    #       container_access_type = "private" 
    #     }
    #   }
    # }
    #################################### Storage Account -3 ####################################
  }
}

# -----------------------------------------------------------------------------------
# STORAGE ACCOUNT MODULE CALL
# -----------------------------------------------------------------------------------
# This block iterates through the 'storage_accounts' local map and provisions 
# resources based on the feature toggle state.
# -----------------------------------------------------------------------------------
module "storage_account" {
  for_each = var.feature_toggles["storage_account"] ? local.storage_accounts : {}
  source   = "../../modules/storage-account"

  name                = each.value.name
  resource_group_name = data.azurerm_resource_group.rg_dev.name
  location            = var.location

  account_tier                  = each.value.tier
  account_replication_type      = each.value.replication_type
  account_kind                  = each.value.kind
  containers                    = each.value.containers
  file_shares                   = try(each.value.file_shares, {})
  public_network_access_enabled = each.value.public_network_access_enabled

  # Optional settings with inherited defaults
  cors_rules = try(each.value.cors_rules, [])

  # Resource Tagging
  tags = merge(local.common_tags_1, { "Component" = "Storage Account" }, try(each.value.tags, {}))

  depends_on = [module.vnets]
}
