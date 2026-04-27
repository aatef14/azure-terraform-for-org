# ===================================================================================
# API MANAGEMENT CONFIGURATION
# ===================================================================================
# HOW TO USE:
# 1. Modify the 'apim_config' map below to change names, SKUs, or networking.
# 2. Toggle the entire service on/off via var.feature_toggles["apim"].
#
# CRITICAL SAFETY & BREAKING CHANGES:
# - PUBLIC ACCESS: Setting 'public_network_access_enabled' to false WITHOUT an 
#   active/approved Private Endpoint in pep.tf will cause a "400 Bad Request" 
#   and lock you out of management.
# - DESTRUCTION: Changing the 'name' or 'resource_group_name' triggers a 
#   DELETE and CREATE of the entire APIM instance (Data loss!).
# - NETWORK MODE: Changing 'virtual_network_type' (Internal/External) usually 
#   triggers a replacement of the instance.
#
# SCALE OUT:
# - Increase 'sku_capacity' to scale units. This is an in-place update.
# ===================================================================================

locals {
  apim_config = {
    "apim-01" = {
      name                 = "apim-${var.naming.project}-${var.naming.env}-01"
      publisher_name       = "Enterprise Organization"
      publisher_email      = "admin@example.com"
      sku_tier             = "Premium"
      sku_capacity         = 1
      virtual_network_type = "Internal" # Possible: None, External, Internal
      subnet_key           = "apim_sc"  # Ex: "apim_sc" get from subnets.tf

      # --- Best Practice Configurations added ---
      # Keep set to true for Pipeline/Management compatibility. 
      # Security is handled by VNet Injection (Internal Mode) and NSGs.
      identity_type = "SystemAssigned"
      # zones                       = ["1", "2", "3"] # Uncomment to enable Availability Zones (requires Premium SKU)
    }
  }
}









################################## Brain of the API Management ##################################
module "apim" {
  for_each = var.feature_toggles["apim"] ? local.apim_config : {}
  source   = "../../modules/api-management"

  name                = each.value.name
  location            = data.azurerm_resource_group.rg_dev.location
  resource_group_name = data.azurerm_resource_group.rg_dev.name

  publisher_name  = each.value.publisher_name
  publisher_email = each.value.publisher_email
  sku_tier        = each.value.sku_tier
  sku_capacity    = each.value.sku_capacity

  virtual_network_type = each.value.virtual_network_type
  subnet_id            = try(local.subnets_lookup[each.value.subnet_key], null)

  # Best practice configurations passed to module
  identity_type = try(each.value.identity_type, "SystemAssigned")
  zones         = try(each.value.zones, null)
  tags          = merge(local.common_tags_1, { "Component" = "API Management" })

  depends_on = [module.vnets, module.service_bus, module.nsg, module.routetable]
}
