# ===================================================================================
# AZURE SERVICE BUS CONFIGURATION
# ===================================================================================
# HOW TO USE:
# 1. Modify the 'service_bus_config' map below to change names, SKUs, or capacity.
# 2. Toggle the entire service on/off via var.feature_toggles["service_bus"].
#
# CRITICAL SAFETY & BREAKING CHANGES:
# - DESTRUCTION: Changing 'name' triggers a DELETE and CREATE of the Namespace.
# - SKU UPGRADE: Changing 'sku_name' (e.g. Standard to Premium) triggers replacement.
# ===================================================================================

locals {
  service_bus_config = {
    "sb-01" = {
      name                         = "sbns-${var.naming.project}-${var.naming.env}-01"
      capacity                     = 1
      sku_name                     = "Premium"
      premium_messaging_partitions = 1
    }
  }
}

################################## Brain of the Service Bus ##################################
module "service_bus" {
  for_each = var.feature_toggles["service_bus"] ? local.service_bus_config : {}
  source   = "../../modules/service-bus"

  name                         = each.value.name
  location                     = data.azurerm_resource_group.rg_dev.location
  resource_group_name          = data.azurerm_resource_group.rg_dev.name
  capacity                     = each.value.capacity
  sbus_sku_name                = each.value.sku_name
  premium_messaging_partitions = each.value.premium_messaging_partitions

  depends_on = [module.vnets]
}
