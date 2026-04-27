# ===================================================================================
# ROUTE TABLE CONFIGURATION
# ===================================================================================
# HOW TO USE:
# 1. Define Route Tables in 'route_configs'.
# 2. 'routes': Define the routing logic (e.g., 0.0.0.0/0 to Firewall).
# 3. 'subnets': Add subnet keys to associate this Route Table with subnets.
#
# CRITICAL SAFETY & BREAKING CHANGES:
# - DESTRUCTION: Changing the 'name' triggers a DELETE and CREATE.
# - UPDATES: Adding/Changing routes is in-place but may cause brief 
#   network re-routing shifts.
# ===================================================================================

locals {
  route_configs = {
    ########################################## Route Table for APIM ##########################################
    # apim = {
    #   name                          = "rt-${local.apim_config["apim-01"].name}"
    #   bgp_route_propagation_enabled = true
    #   routes = {
    #     "apim-management-internet" = { # This is route name
    #       address_prefix = "ApiManagement"
    #       next_hop_type  = "Internet"
    #     }
    #   }
    #   subnets = ["apim_sc"]
    #
    # }
  }

  ########################################## Route Table for  ##########################################  

  # Add more Route Tables here following the same pattern
  # firewall_rt = {
  #   name                          = "rt-firewall"
  #   bgp_route_propagation_enabled = false
  #   routes                        = {
  #     "route1" = {
  #       address_prefix = "prefix"
  #       next_hop_type  = "type"
  #       next_hop_ip_address = "ip_address"
  #     }
  #   }
  #   subnets                       = ["pep_sc"]
  # }
}


module "routetable" {
  for_each = local.route_configs
  source   = "../../modules/route-table"

  rt_name                       = each.value.name
  location                      = var.location
  resource_group_name           = try(each.value.resource_group, var.resource_group_name)
  bgp_route_propagation_enabled = each.value.bgp_route_propagation_enabled
  routes                        = each.value.routes
  subnet_ids                    = { for s_key in each.value.subnets : s_key => local.subnets_lookup[s_key] }
  tags                          = local.common_tags_1

  depends_on = [module.subnets_sc]
}
