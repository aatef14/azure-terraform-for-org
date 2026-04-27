# ===================================================================================
# AZURE CONTAINER REGISTRY CONFIGURATION
# ===================================================================================
# HOW TO USE:
# 1. Modify the 'acr_config' map below to change names, SKUs, or networking.
# 2. Toggle the entire service on/off via var.feature_toggles["acr"].
#
# CRITICAL SAFETY & BREAKING CHANGES:
# - DESTRUCTION: Changing the 'name' triggers a DELETE and CREATE of the Registry.
#   ALL IMAGES will be PERMANENTLY LOST.
# - SKUS: Changing 'sku' (e.g. Standard to Premium) is generally in-place.
# ===================================================================================

locals {
  acr_config = {
    "acr-01" = {
      name          = "acr${replace(var.naming.project, "-", "")}${var.naming.env}01"
      sku           = "Premium"
      admin_enabled = false
    }
  }
}

################################## Brain of the ACR ##################################
module "acr" {
  for_each = var.feature_toggles["acr"] ? local.acr_config : {}
  source   = "../../modules/azure-container-registry"

  name                = each.value.name
  resource_group_name = data.azurerm_resource_group.rg_dev.name
  location            = data.azurerm_resource_group.rg_dev.location
  sku                 = each.value.sku
  admin_enabled       = each.value.admin_enabled

  tags = local.common_tags_1

  depends_on = [module.vnets]
}
