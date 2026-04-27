output "bastion_host_id" {
  description = "The ID of the Bastion Host."
  value       = azurerm_bastion_host.example.id
}

output "bastion_dns_name" {
  description = "The fqdn for the Bastion Host."
  value       = azurerm_bastion_host.example.dns_name
}

output "public_ip_id" {
  description = "The ID of the Public IP."
  value       = azurerm_public_ip.example.id
}

output "public_ip_address" {
  description = "The actual IP address allocated for the resource."
  value       = azurerm_public_ip.example.ip_address
}
