# ===================================================================================
# PUBLIC IP CONFIGURATION
# ===================================================================================
# HOW TO USE:
#
# OPTION A: AUTOMATIC VM IPS (Recommended)
# - Just set `create_public_ip = true` inside the VM's block in `virtual-machines.tf`.
# - This file will automatically generate a Standard Static IP named 'vm-name-pip'.
#
# OPTION B: MANUAL / STANDALONE IPS
# - Define them in the 'manual_ips' map below.
# - Use this for Application Gateways, Load Balancers, or specialized VM IPs.
# - TIP: If you give a manual IP the SAME KEY as a VM (e.g. "linux-sha"), 
#   it will automatically attach to that VM.
#
# CRITICAL SAFETY:
# - DESTRUCTION: Changing 'name', 'allocation_method', or 'sku' triggers a DELETE/CREATE.
# - DELAY: This module has a 90-second safety delay on deletion to ensure Azure
#   releases the IP from attached resources.
# ===================================================================================

locals {
  # 1. Manually defined IPs (Add your custom IPs here)
  manual_ips = {
    # Example: A manual IP that will automatically attach to VM "linux-sha"
    # "linux-sha" = {
    #   name              = "pip-special-custom-01"
    #   allocation_method = "Static"
    #   sku               = "Standard"
    # }

    # Example: A standalone IP for an Application Gateway
    # "app-gw" = {
    #   name              = "pip-appgw-dev-01"
    #   allocation_method = "Static"
    #   sku               = "Standard"
    # }
  }

  # Merge them all for the module to process
  public_ip_configs = local.manual_ips
}


################################## Brain of the Public IPs ##################################

module "public_ip" {
  for_each = local.public_ip_configs
  source   = "../../modules/public-ip"

  name                = each.value.name
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = try(each.value.allocation_method, "Static")
  sku                 = try(each.value.sku, "Standard")

  tags = merge(local.common_tags_1, { "Component" = "Network" })
}
