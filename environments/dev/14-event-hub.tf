# ===================================================================================
# AZURE EVENT HUB CONFIGURATION
# ===================================================================================
# HOW TO USE:
# 1. Modify the 'event_hub_config' map below to change names, SKUs, or capacity.
# 2. Toggle the entire service on/off via var.feature_toggles["event_hub"].
#
# CRITICAL SAFETY & BREAKING CHANGES:
# - DESTRUCTION: Changing 'name' triggers a DELETE and CREATE of the Namespace.
# ===================================================================================

locals {
  event_hub_config = {
    "eh-01" = {
      name                          = "evhns-${var.naming.project}-${var.naming.env}-01"
      sku                           = "Standard"
      capacity                      = 3
      public_network_access_enabled = false
    }
  }
}

################################## Brain of the Event Hub ##################################
module "event_hub" {
  for_each = var.feature_toggles["event_hub"] ? local.event_hub_config : {}
  source   = "../../modules/event-hub"

  name                = each.value.name
  location            = data.azurerm_resource_group.rg_dev.location
  resource_group_name = data.azurerm_resource_group.rg_dev.name

  sku      = each.value.sku
  capacity = each.value.capacity

  public_network_access_enabled = each.value.public_network_access_enabled

  tags = local.common_tags_1

  depends_on = [module.vnets]
}
