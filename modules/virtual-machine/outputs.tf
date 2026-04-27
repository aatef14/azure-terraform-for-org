output "vm_id" {
  description = "The ID of the Virtual Machine"
  value       = local.is_linux ? azurerm_linux_virtual_machine.this[0].id : azurerm_windows_virtual_machine.this[0].id
}

output "nic_id" {
  description = "The ID of the Network Interface"
  value       = azurerm_network_interface.this.id
}

output "private_ip" {
  description = "The private IP address of the machine"
  value       = azurerm_network_interface.this.private_ip_address
}


