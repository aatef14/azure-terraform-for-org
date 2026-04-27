# ===================================================================================
# NETWORK SECURITY GROUP (NSG) CONFIGURATION
# ===================================================================================
# HOW TO USE:
# 1. Manage NSGs in the 'nsg_configs' map.
# 2. 'rules'  : Define inbound/outbound rules here.
# 3. 'subnets': Add subnet keys (from 02-subnet.tf) to apply the NSG to a whole subnet.
# 4. 'vm_keys': List VM keys to attach NICs — module block resolves the NIC IDs automatically.
#               e.g. vm_keys = ["linux-sha", "linux-sha2"]  → leave [] if no VMs.
#
# CRITICAL SAFETY & BREAKING CHANGES:
# - DESTRUCTION: Changing the 'name' triggers a DELETE and CREATE of the NSG.
# - CONNECTIVITY: Removing an NSG rule (like 3443 for APIM) will instantly 
#   block traffic to that service.
# - UPDATES: Adding or modifying rules is an in-place update (No downtime).
# ===================================================================================

locals {
  # NSG Configuration managed directly in this file
  # This avoids the need for terraform.tfvars for NSG management


  nsg_configs = {
    ################################### APIM NSG ###################################

    # apim = {
    #   name           = "nsg-${local.apim_config["apim-01"].name}"
    #   resource_group = var.resource_group_name
    #   rules = {
    #     "AllowAPIManagement" = { # This is rule name
    #       priority                   = 100
    #       direction                  = "Inbound"
    #       access                     = "Allow"
    #       protocol                   = "Tcp"
    #       source_port_range          = "*"
    #       destination_port_range     = "3443"
    #       source_address_prefix      = "ApiManagement"
    #       destination_address_prefix = "VirtualNetwork"
    #     },
    #     "AllowAzureLoadBalancer" = { # This is rule name
    #       priority                   = 110
    #       direction                  = "Inbound"
    #       access                     = "Allow"
    #       protocol                   = "Tcp"
    #       source_port_range          = "*"
    #       destination_port_range     = "6390"
    #       source_address_prefix      = "AzureLoadBalancer"
    #       destination_address_prefix = "VirtualNetwork"
    #     }
    #   }
    #   subnets = ["apim_sc"] # Get subnet id from local.subnets_lookup
    #   vm_keys = []           # No VMs — NSG attaches to subnet only
    # },

    ################################### Linux SHA VM NSG ###################################

    # linux-SHA = { # Comment to disable linux vm
    #   name           = "nsg-${local.vm_configs["linux-sha"].name}"
    #   resource_group = var.resource_group_name
    #   rules          = {}
    #   subnets        = []            # Get subnet id from local.subnets_lookup
    #   vm_keys        = ["linux-sha"] # Add more VM keys here e.g. ["linux-sha", "linux-sha2"]
    # },

    ################################### windows-jumpbox NSG ###################################

    # windows-jumpbox = { # Comment to disable windows vm
    #   name           = "nsg-${local.vm_config["win-jumpbox"].name}"
    #   resource_group = var.resource_group_name
    #   rules          = {
    #     "AllowRDP" = {
    #       priority                   = 100
    #       direction                  = "Inbound"
    #       access                     = "Allow"
    #       protocol                   = "Tcp"
    #       source_port_range          = "*"
    #       destination_port_range     = "3389"
    #       source_address_prefix      = "*"
    #       destination_address_prefix = "VirtualNetwork"
    #     }
    #   }
    #   subnets  = []
    #   vm_keys  = ["win-jumpbox"] # Add more VM keys here
    # }


    ################################### Example ###################################

    # Add more NSGs here following the same pattern
    # example_vm = {
    #   name    = "nsg-example-vm"
    #   rules   = {
    #     "AllowAll" = {
    #       priority = 100
    #       # ... rules ...
    #     }
    #   }
    #   subnets = ["pep_sc"]
    #   vm_keys = ["example-vm"] # Add more VM keys here
    # }
  }
}

module "nsg" {
  for_each = local.nsg_configs
  source   = "../../modules/network-security-group"

  nsg_name            = each.value.name
  location            = var.location
  resource_group_name = try(each.value.resource_group, var.resource_group_name)
  security_rules      = each.value.rules
  subnet_ids          = { for s_key in each.value.subnets : s_key => local.subnets_lookup[s_key] }
  nic_ids             = { for k in each.value.vm_keys : k => module.vms[k].nic_id if(var.feature_toggles["vm_linux"] || var.feature_toggles["vm_windows"]) && contains(keys(local.vm_configs), k) }
  tags                = local.common_tags_1

  depends_on = [module.subnets_sc]
}
