# ===================================================================================
# AZURE FUNCTION APP CONFIGURATION
# ===================================================================================
# HOW TO USE:
# 1. Modify the 'function_app_config' map below to change names, SKUs, or networking.
# 2. Toggle the entire service on/off via var.feature_toggles["function_app"].
#
# CRITICAL SAFETY & BREAKING CHANGES:
# - DESTRUCTION: Changing 'name' or 'os_type' triggers a DELETE and CREATE of 
#   the Function App and its Service Plan.
# - NETWORKING: Changing the 'subnet_key' triggers a replacement of the 
#   networking bridge.
# ===================================================================================

locals {
  function_app_config = {
    "func-01" = {
      name                = "func-${var.naming.project}-${var.naming.env}-01"
      os_type             = "Linux"
      sku                 = "EP1"
      zone_balancing      = false
      storage_account_key = "st-1" # Linked to storage-account.tf st-1
      image_name          = "appsvc/staticsite"
      image_tag           = "latest"
      registry_url        = "https://mcr.microsoft.com"
      location            = "swedencentral"
      subnet_key          = "func_sc"
    }
  }
}

################################## Brain of the Function App ##################################
module "function_app" {
  for_each = var.feature_toggles["function_app"] ? local.function_app_config : {}
  source   = "../../modules/function-app-container"

  instance_name  = each.value.name
  func_plan_name = "asp-${each.value.name}"

  location            = each.value.location
  resource_group_name = data.azurerm_resource_group.rg_dev.name

  func_os_type        = each.value.os_type
  func_sku            = each.value.sku
  func_zone_balancing = each.value.zone_balancing

  func_storage_account_name              = try(module.storage_account[each.value.storage_account_key].storage_account_name, null)
  func_storage_account_id                = try(module.storage_account[each.value.storage_account_key].storage_account_id, null)
  func_storage_account_access_key        = try(module.storage_account[each.value.storage_account_key].primary_access_key, null)
  func_storage_account_connection_string = try(module.storage_account[each.value.storage_account_key].primary_connection_string, null)

  func_image_name   = each.value.image_name
  func_image_tag    = each.value.image_tag
  func_registry_url = each.value.registry_url

  subnet_id = try(local.subnets_lookup[each.value.subnet_key], null)
  tags      = local.common_tags_1

  depends_on = [module.vnets, module.storage_account]
}
