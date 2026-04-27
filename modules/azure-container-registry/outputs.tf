output "acr_id" {
  description = "The ID of the Container Registry."
  value       = azurerm_container_registry.this.id
}

output "acr_login_server" {
  description = "The URL that can be used to log into the container registry."
  value       = azurerm_container_registry.this.login_server
}

output "acr_admin_username" {
  description = "The Username associated with the Container Registry Admin account - if the admin_enabled flag is set to true."
  value       = azurerm_container_registry.this.admin_username
}

output "acr_admin_password" {
  description = "The Password associated with the Container Registry Admin account - if the admin_enabled flag is set to true."
  value       = azurerm_container_registry.this.admin_password
  sensitive   = true
}
