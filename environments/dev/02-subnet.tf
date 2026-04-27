# ===================================================================================
# AZURE SUBNET CONFIGURATION
# ===================================================================================
# HOW TO USE:
# 1. Manage subnets in use 'sec_subnets' (Secondary) or 'pri_subnets' (Primary).
# 2. Add delegations for core services (Postgres, App Service, etc.).
#
# CRITICAL SAFETY & BREAKING CHANGES:
# - DESTRUCTION: Changing the 'name', 'vnet_name', or 'prefix' (if shrinking) 
#   triggers a REPLACEMENT. This will disconnect ALL resources in the subnet.
# - DELEGATION: Removing or changing a delegation requires the subnet to 
#   be empty of that resource type first.
# ===================================================================================

locals {
  # Map of subnet keys to their actual resource IDs
  # This avoids hardcoding subnet IDs in module blocks
  # e.g      pep_qc      = module.subnets_qc["pep"].subnet_id
  # The Master Lookup Map gathers all subnet IDs from all regions automatically.
  # Instead of manual entry, we use 'for' loops to "collect" IDs from our modules.
  # 'merge' combines Secondary (SC) and Primary (QC) results into one single map.
  subnets_lookup = merge(
    # Loops through Sweden Central subnets and maps their keys to their IDs
    # Example of the below logic output will be like this 
    # "pep_sc" = module.subnets_sc["pep_sc"].subnet_id
    { for k, v in module.subnets_sc : k => v.subnet_id },

    # Future-proof: Uncomment the line below when you enable the Primary (QC) module!
    # try({ for k, v in module.subnets_qc : k => v.subnet_id }, {})
  )
}



################################## START OF SUBNET FILE ####################################################

# Subnet Config

# If you want to add subnet to any VNet, you must add it to the locals.qc_subnets or locals.sc_subnets map.
# eg. if you add a new subnet called "new_subnet", you must add it to the locals.qc_subnets map like this:
# new_subnet = {
#   name      = var.new_subnet_name
#   prefix    = var.new_subnet_prefix
#   vnet_name = module.vnets["qc"].vnet_name
#   delegation = {
#     name    = "web-delegation"
#     service = "Microsoft.Web/serverFarms"
#   }
# }

# Data source for VNET use this in case you want to add subnet to existing VNET
# data "azurerm_virtual_network" "sc" {
#   name                = "vnet-test-sc"
#   resource_group_name = var.resource_group_name
# }





# Local block for Sweden Central Subnets
locals {

  sc_subnets = {
    pep_sc = {
      name   = "SNET-pep-${var.naming.project}-${var.naming.env}-${var.naming.location_id}-01"
      prefix = ["10.0.0.0/27"]
    }

    frontend_sc = {
      name   = "SNET-frontend-${var.naming.project}-${var.naming.env}-${var.naming.location_id}-01"
      prefix = ["10.0.0.32/28"]


      delegation = {
        name    = "web-delegation"
        service = "Microsoft.Web/serverFarms"
      }
    }

    # backend_sc = {
    #   name      = "SNET-backend-${var.naming.project}-${var.naming.env}-${var.naming.location_id}-01"
    #   prefix    = ["10.0.0.48/28"]


    #   delegation = {
    #     name    = "web-delegation"
    #     service = "Microsoft.Web/serverFarms"
    #   }
    # }

    # logic_sc = {
    #   name      = "SNET-logic-${var.naming.project}-${var.naming.env}-${var.naming.location_id}-01"
    #   prefix    = ["10.0.0.64/28"]

    #   delegation = {
    #     name    = "web-delegation"
    #     service = "Microsoft.Web/serverFarms"
    #   }
    # }

    # apim_sc = {
    #   name      = "SNET-apim-${var.naming.project}-${var.naming.env}-${var.naming.location_id}-01"
    #   prefix    = ["10.0.0.80/28"]

    #   service_endpoints = ["Microsoft.Storage", "Microsoft.KeyVault", "Microsoft.Sql"]
    # }

    # postgresql_sc = {
    #   name      = "SNET-psql-${var.naming.project}-${var.naming.env}-${var.naming.location_id}-01"
    #   prefix    = ["10.0.0.96/28"]

    #   delegation = {
    #     name    = "psql-delegation"
    #     service = "Microsoft.DBforPostgreSQL/flexibleServers"
    #   }
    # }


  }

}




# This is 
module "subnets_sc" {
  for_each = { for k, v in local.sc_subnets : k => v if var.feature_toggles["subnet"] }
  source   = "../../modules/subnet"

  subnet_name         = each.value.name
  resource_group_name = data.azurerm_resource_group.rg_dev.name
  vnet_name           = try(module.vnets["sc"].vnet_name, "pending-vnet")
  address_prefixes    = each.value.prefix

  delegation        = try(each.value.delegation, null)
  service_endpoints = try(each.value.service_endpoints, [])

  depends_on = [module.vnets]
}

################################## END OF SUBNET FILE ####################################################
