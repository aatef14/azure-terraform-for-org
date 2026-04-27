output "private_endpoint_id" {
  description = "The ID of the Private Endpoint."
  value       = azurerm_private_endpoint.this.id
}

output "private_ip_address" {
  description = "The private IP address of the Private Endpoint."
  value       = azurerm_private_endpoint.this.private_service_connection[0].private_ip_address
}

output "network_interface_id" {
  description = "The ID of the network interface created by the Private Endpoint."
  value       = azurerm_private_endpoint.this.network_interface[0].id
}
