# ===================================================================================
# AZURE VNET CONFIGURATION
# ===================================================================================
# HOW TO USE:
# 1. Manage virtual networks in the 'vnets' map.
# 2. Toggle creation via 'var.create_vnet'.
#
# CRITICAL SAFETY & BREAKING CHANGES:
# - DESTRUCTION: Changing the 'name' or 'address_space' (if shrinking) can 
#   trigger a REPLACEMENT of the VNet, which deletes all associated Subnets, 
#   NICs, and IPs.
# - RESOURCE GROUP: Moving to a new RG is a replacement.
# ===================================================================================
locals {
  vnet_lookup = {
    for k, v in module.vnets : k => v.vnet_name
  }
}

################################### START OF VNET FFILE ####################################################



# VET Config
# Whenever you add a new VNet, you must add it to the locals.vnets map.

# eg. if you add a new VNet called "new_vnet", you must add it to the locals.vnets map like this:
# new_vnet = {
#   name          = var.new_vnet_name
#   location      = var.new_vnet_location
#   address_space = var.new_vnet_address_space
# }

# For subnet config go to subnets.tf

# Local block for VNET
locals {

  vnets = {
    # To add more VNets, copy the block below and modify the values
    sc = { # This becomes module.vnets["sc"].vnet_id
      name          = "VNET-${var.naming.project}-${var.naming.env}-${var.naming.location_id}-01"
      location      = var.location #Sweden Central
      address_space = ["10.0.0.0/24"]
    }

  }

}


# VNET Module 
# This will create VNETs based on the local.vnets map

module "vnets" {

  for_each = var.feature_toggles["vnet"] ? local.vnets : {}
  source   = "../../modules/virtual-network"

  vnet_name           = each.value.name
  resource_group_name = data.azurerm_resource_group.rg_dev.name
  location            = each.value.location
  address_space       = each.value.address_space
  tags                = local.common_tags_1
}


#################################### END OF VNET FFILE ####################################################