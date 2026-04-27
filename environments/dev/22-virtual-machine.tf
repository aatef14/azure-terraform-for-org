# ===================================================================================
# VIRTUAL MACHINE CONFIGURATION
# ===================================================================================
# HOW TO USE:
# 1. Add VMs to the 'vm_configs' map. Set 'os_type' to "Linux" or "Windows".
# 2. To delete a VM, simply remove or comment out its block from the map.
#
# PUBLIC IP ASSOCIATION (3 WAYS):
# You have 3 options to give a VM a Public IP, evaluated in this order:
# 1. Automatic: Set `create_public_ip = true` below. The environment will 
#    automatically create and attach a Standard IP for you.
# 2. Explicit ID: Add `public_ip_id = "/subscriptions/..."` to attach 
#    a specific existing IP from any resource group.
# 3. Manual Key Match: Define an IP in `06-public-ip.tf` using the SAME KEY
#    as the VM (e.g. "linux-sha"). It will attach automatically.
#
#
# CRITICAL SAFETY & BREAKING CHANGES:
# - DESTRUCTION: Changing 'name', 'resource_group_name', or 'os_type' triggers 
#   a DELETE and CREATE of the VM (Data loss on OS disk!).
# - SIZE UPGRADE: Changing 'size' is an in-place update (VM will reboot).
# - STORAGE: Changing 'os_disk_storage_account_type' triggers a replacement.
# ===================================================================================

locals {
  # Manage all your VMs in this single map. 
  vm_configs = {

    # Example Linux VM
    "linux-sha" = {
      name             = "vm-linux-sha"
      os_type          = "Linux"
      size             = "Standard_D2s_v3"
      admin_username   = "azureuser"
      admin_password   = "Password123!"
      subnet_key       = "pep_sc"
      create_public_ip = false # Set to true to automatically create a Public IP.

      # For NSG rules please refer to nsg.tf file
      source_image = {
        publisher = "Canonical"
        offer     = "0001-com-ubuntu-server-jammy"
        sku       = "22_04-lts"
        version   = "latest"
      }
    }

    # Example Windows VM
    # "win-sha" = {
    #   name             = "vm-win-sha"
    #   os_type          = "Windows"
    #   size             = "Standard_D2s_v3"
    #   admin_username   = "azureuser"
    #   admin_password   = "Password123!"
    #   subnet_key       = "pep_sc"
    #   create_public_ip = false
    #
    #   source_image = {
    #     publisher = "MicrosoftWindowsServer"
    #     offer     = "WindowsServer"
    #     sku       = "2022-Datacenter"
    #     version   = "latest"
    #   }
    # }

    # Example: Attaching a specific existing Public IP
    # "linux-manual-ip" = {
    #   name             = "vm-linux-manual"
    #   os_type          = "Linux"
    #   ... (other settings) ...
    #   public_ip_id     = "/subscriptions/.../resourceGroups/.../providers/Microsoft.Network/publicIPAddresses/my-existing-pip"
    # }
  }
}

################################## Brain of the Virtual Machines ##################################

module "vms" {
  for_each = {
    for k, v in local.vm_configs : k => v
    if(lower(v.os_type) == "linux" && var.feature_toggles["vm_linux"]) ||
    (lower(v.os_type) == "windows" && var.feature_toggles["vm_windows"])
  }
  source = "../../modules/virtual-machine"

  name                = each.value.name
  os_type             = each.value.os_type
  resource_group_name = data.azurerm_resource_group.rg_dev.name
  location            = data.azurerm_resource_group.rg_dev.location

  size           = each.value.size
  admin_username = each.value.admin_username
  admin_password = each.value.admin_password
  subnet_id      = try(local.subnets_lookup[each.value.subnet_key], null)

  source_image = each.value.source_image

  # New simplified Public IP logic:
  create_public_ip = try(each.value.create_public_ip, false)
  public_ip_id     = try(each.value.public_ip_id, null)

  tags = merge(local.common_tags_1, { "Component" = "Virtual Machine" })

  depends_on = [module.vnets, module.public_ip]
}
