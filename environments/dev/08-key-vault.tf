# ===================================================================================
# AZURE KEY VAULT CONFIGURATION
# ===================================================================================
# HOW TO USE:
# 1. Modify the 'key_vault_config' map below to change names, SKUs, or networking.
# 2. Toggle the entire service on/off via var.feature_toggles["key_vault"].
#
# CRITICAL SAFETY & BREAKING CHANGES:
# - DESTRUCTION: Changing 'key_vault_name' triggers a DELETE and CREATE of 
#   the Vault. IF Soft-Delete/Purge Protection is ON, you cannot reuse the 
#   name immediately (48h-90 days wait).
# - SKUS: Changing 'key_vault_sku' (Standard to Premium) is generally in-place.
# ===================================================================================

locals {
  key_vault_config = {
    "kv_1" = {
      key_vault_name = "kv-${var.naming.project}-${var.naming.env}-01"
      key_vault_sku  = "standard"
      # --- Enhanced Configurations ---
      rbac_authorization_enabled = false
      purge_protection_enabled   = false
      soft_delete_retention_days = 7

      # Use these to allow specific Azure services to bypass the firewall
      enabled_for_deployment          = false # VMs
      enabled_for_disk_encryption     = false # Disk Encryption
      enabled_for_template_deployment = false # ARM Templates

      # Networking
      public_network_access_enabled = true
      # virtual_network_rules = [
      #   {
      #     subnet_id = try(module.subnet["pep_sc"].subnet_id, null)
      #   }
      # ]
    }
  }

  # --- ACCESS CONTROL MAP ---
  # Using Direct Object IDs to bypass the "403 Forbidden" Directory search
  key_vault_admins = {
    "aatef" = "bc2b88ec-d68d-4db9-9865-1953c77ed3b8"
  }

  # run "az ad signed-in-user show --query id -o tsv" this cmd to get your object id

  # --- SERVICE IDENTITIES ---
  # Automatically collect Managed Identity IDs from compute modules
  service_identities = merge(
    # Function Apps
    { for k, v in module.function_app : "func-${k}" => v.principal_id },
    # App Services (Web Apps)
    { for k, v in module.app_service : "app-${k}" => v.principal_id }
  )
}

################################## Brain of the Key Vault ##################################
module "key_vault" {
  for_each = var.feature_toggles["key_vault"] ? local.key_vault_config : {}
  source   = "../../modules/key-vault"

  key_vault_name      = each.value.key_vault_name
  location            = data.azurerm_resource_group.rg_dev.location
  resource_group_name = data.azurerm_resource_group.rg_dev.name
  tenant_id           = data.azurerm_client_config.current.tenant_id

  key_vault_sku_name = each.value.key_vault_sku

  # Advanced configs
  rbac_authorization_enabled      = try(each.value.rbac_authorization_enabled, true)
  purge_protection_enabled        = try(each.value.purge_protection_enabled, false)
  soft_delete_retention_days      = try(each.value.soft_delete_retention_days, 7)
  enabled_for_deployment          = try(each.value.enabled_for_deployment, false)
  enabled_for_disk_encryption     = try(each.value.enabled_for_disk_encryption, false)
  enabled_for_template_deployment = try(each.value.enabled_for_template_deployment, false)
  public_network_access_enabled   = try(each.value.public_network_access_enabled, false)
  network_acls                    = try(each.value.network_acls, null)

  tags = merge(local.common_tags_1, { "Component" = "Key Vault" })

  # Required for Terraform to read/manage secrets when RBAC is disabled
  admin_object_id = data.azurerm_client_config.current.object_id

  depends_on = [module.vnets]
}

########################## TESTING ACCESS POLICY ##########################

# This is for testing Drift. If you change permissions in the portal, 
# Terraform will try to revert them back to this list on the next apply.

resource "azurerm_key_vault_access_policy" "test_drift" {
  for_each = var.feature_toggles["key_vault"] ? local.key_vault_admins : {}

  key_vault_id = module.key_vault["kv_1"].key_vault_id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = each.value

  secret_permissions = [
    "Get", "List", "Set", "Delete"
  ]
}

# 2. Grant Admin Access (Key Vault Administrator Role)
# resource "azurerm_role_assignment" "admin_access" {
#   for_each = var.feature_toggles["key_vault"] ? local.key_vault_admins : {}

#   scope                = module.key_vault["kv_1"].key_vault_id
#   role_definition_name = "Key Vault Administrator"
#   principal_id         = each.value
# }

# # 3. Service Access (Key Vault Secrets User Role - Read Only)
# # Automatically grants "Get/List" permission to any enabled App or Function
# resource "azurerm_role_assignment" "service_access" {
#   for_each = var.feature_toggles["key_vault"] ? local.service_identities : {}

#   scope                = module.key_vault["kv_1"].key_vault_id
#   role_definition_name = "Key Vault Secrets User"
#   principal_id         = each.value
# }
