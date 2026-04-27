# ===================================================================================
# AZURE BASTION CONFIGURATION
# ===================================================================================
# HOW TO USE:
# 1. Modify the 'azure_bastion_config' map below to change names, SKUs, or scaling.
# 2. Toggle the entire service on/off via var.feature_toggles["azure_bastion"].
#
# CRITICAL SAFETY & BREAKING CHANGES:
# - DESTRUCTION: Changing 'name' triggers a DELETE and CREATE of the Bastion.
# - PIP: Changing 'pip_name' triggers a replacement of the Public IP.
# ===================================================================================

locals {
  azure_bastion_config = {
    "bas-01" = {
      name        = "bas-${var.naming.project}-${var.naming.env}-01"
      sku         = "Standard"
      scale_units = 2
      pip_name    = "pip-bas-${var.naming.project}-${var.naming.env}-01"
      subnet_key  = "apim_sc"
    }
  }
}

################################## Brain of the Azure Bastion ##################################
module "azure_bastion" {
  for_each = var.feature_toggles["azure_bastion"] ? local.azure_bastion_config : {}
  source   = "../../modules/azure-bastion"

  azure_bastion_name                = each.value.name
  azure_bastion_resource_group_name = data.azurerm_resource_group.rg_dev.name
  azure_bastion_location            = data.azurerm_resource_group.rg_dev.location

  azure_bastion_sku         = each.value.sku
  azure_bastion_scale_units = each.value.scale_units

  azure_bastion_pip_name  = each.value.pip_name
  azure_bastion_subnet_id = try(local.subnets_lookup[each.value.subnet_key], null)
}
