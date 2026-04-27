# ===================================================================================
# AZURE LOGIC APP CONFIGURATION
# ===================================================================================
# HOW TO USE:
# 1. Modify the 'logic_app_config' map below to change names, SKUs, or networking.
# 2. Toggle the entire service on/off via var.feature_toggles["logic_app"].
#
# CRITICAL SAFETY & BREAKING CHANGES:
# - DESTRUCTION: Changing 'name' triggers a DELETE and CREATE of the Logic App 
#   and its App Service Plan.
# - NETWORKING: Changing the 'subnet_key' triggers a replacement of the 
#   networking bridge.
# ===================================================================================

locals {
  logic_app_config = {
    "logic-01" = {
      name                   = "LOGIC-${var.naming.project_caps}-${var.naming.env}-01"
      sku_name               = "WS1"
      zone_balancing_enabled = false
      storage_account_key    = "st-1" # Linked to storage-account.tf st-1
      location               = "swedencentral"
      subnet_key             = "logic_sc"
    }
  }
}

################################## Brain of the Logic App ##################################
module "logic_app" {
  for_each = var.feature_toggles["logic_app"] ? local.logic_app_config : {}
  source   = "../../modules/logic-app"

  instance_name       = each.value.name
  location            = each.value.location
  resource_group_name = data.azurerm_resource_group.rg_dev.name

  app_service_plan_name      = "ASP-${each.value.name}"
  sku_name                   = each.value.sku_name
  zone_balancing_enabled     = each.value.zone_balancing_enabled
  storage_account_name       = try(module.storage_account[each.value.storage_account_key].storage_account_name, null)
  storage_account_access_key = try(module.storage_account[each.value.storage_account_key].primary_access_key, null)
  subnet_id                  = try(local.subnets_lookup[each.value.subnet_key], null)

  tags = local.common_tags_1

  depends_on = [module.vnets, module.storage_account]
}
