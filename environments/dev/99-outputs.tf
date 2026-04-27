################################################################################
# Networking & Security
################################################################################

output "vnet_ids" {
  description = "A map of Virtual Network keys to their resource IDs"
  value = {
    for k, v in module.vnets : k => v.vnet_id
  }
}

output "subnet_ids" {
  description = "A map of Subnet keys to their resource IDs"
  value       = local.subnets_lookup
}

output "public_ip_addresses" {
  description = "A map of Public IP keys to their actual IP addresses"
  value = {
    for k, v in module.public_ip : k => v.public_ip_address
  }
}

output "route_table_ids" {
  description = "A map of Route Table keys to their resource IDs"
  value = {
    for k, v in module.routetable : k => v.id
  }
}

output "private_endpoint_ips" {
  description = "A map of Private Endpoint names to their private IP addresses"
  value = {
    for k, v in module.private_endpoints : k => v.private_ip_address
  }
}

output "private_endpoint_ids" {
  description = "A map of Private Endpoint names to their resource IDs"
  value = {
    for k, v in module.private_endpoints : k => v.private_endpoint_id
  }
}

################################################################################
# Compute Resources
################################################################################

output "vm_private_ips" {
  description = "Private IP addresses for all Virtual Machines"
  value = {
    for k, v in module.vms : k => v.private_ip
  }
}

output "linux_vm_private_ips" {
  description = "Private IP addresses for Linux VMs"
  value = {
    for k, v in module.vms : k => v.private_ip
    if lower(local.vm_configs[k].os_type) == "linux"
  }
}

output "windows_vm_private_ips" {
  description = "Private IP addresses for Windows VMs"
  value = {
    for k, v in module.vms : k => v.private_ip
    if lower(local.vm_configs[k].os_type) == "windows"
  }
}

################################################################################
# Web Services & API
################################################################################

output "app_service_hostnames" {
  description = "The default hostnames for all enabled App Services"
  value = {
    for k, v in module.app_service : k => v.default_hostname
  }
}

output "function_app_hostnames" {
  description = "The default hostnames for all enabled Function Apps"
  value = {
    for k, v in module.function_app : k => v.default_hostname
  }
}

output "logic_app_hostnames" {
  description = "The default hostnames for all enabled Logic Apps"
  value = {
    for k, v in module.logic_app : k => v.logic_app_default_hostname
  }
}

output "apim_gateway_urls" {
  description = "The Gateway URLs for all API Management instances"
  value = {
    for k, v in module.apim : k => v.apim_gateway_url
  }
}

################################################################################
# Data, Storage & Caching
################################################################################

output "storage_account_ids" {
  description = "A map of Storage Account keys to their resource IDs"
  value = {
    for k, v in module.storage_account : k => v.storage_account_id
  }
}

output "storage_account_names" {
  description = "A map of Storage Account keys to their actual names"
  value = {
    for k, v in module.storage_account : k => v.storage_account_name
  }
}

output "storage_account_primary_access_keys" {
  description = "A map of Storage Account keys to their primary access keys"
  value = {
    for k, v in module.storage_account : k => v.primary_access_key
  }
  sensitive = true
}

output "storage_account_connection_strings" {
  description = "A map of Storage Account keys to their primary connection strings"
  value = {
    for k, v in module.storage_account : k => v.primary_connection_string
  }
  sensitive = true
}

output "redis_cache_hostnames" {
  description = "Hostnames for all enabled Redis Caches"
  value = {
    for k, v in module.redis_cache : k => v.redis_hostname
  }
}

output "redis_cache_keys" {
  description = "Primary access keys for all enabled Redis Caches"
  value = {
    for k, v in module.redis_cache : k => v.primary_access_key
  }
  sensitive = true
}

output "postgresql_fqdns" {
  description = "The Fully Qualified Domain Names for all PostgreSQL servers"
  value = {
    for k, v in module.postgresql : k => v.fqdn
  }
}

output "cosmos_db_endpoints" {
  description = "Endpoints for all enabled Cosmos DB accounts"
  value = {
    for k, v in module.cosmos_db : k => v.endpoint
  }
}

output "cosmos_db_ids" {
  description = "Resource IDs for all enabled Cosmos DB accounts"
  value = {
    for k, v in module.cosmos_db : k => v.account_id
  }
}

output "cosmos_db_primary_keys" {
  description = "Primary keys for all enabled Cosmos DB accounts"
  value = {
    for k, v in module.cosmos_db : k => v.primary_key
  }
  sensitive = true
}

################################################################################
# Messaging & Events
################################################################################

output "service_bus_namespace_ids" {
  description = "Resource IDs for all Service Bus namespaces"
  value = {
    for k, v in module.service_bus : k => v.namespace_id
  }
}

output "service_bus_connection_strings" {
  description = "Primary connection strings for all Service Bus namespaces"
  value = {
    for k, v in module.service_bus : k => v.primary_connection_string
  }
  sensitive = true
}

output "event_hub_namespace_ids" {
  description = "Resource IDs for all Event Hub namespaces"
  value = {
    for k, v in module.event_hub : k => v.eventhub_id
  }
}

output "event_hub_connection_strings" {
  description = "Primary connection strings for all Event Hub namespaces"
  value = {
    for k, v in module.event_hub : k => v.eventhub_default_primary_connection_string
  }
  sensitive = true
}

output "event_grid_namespace_ids" {
  description = "Resource IDs for all Event Grid namespaces"
  value = {
    for k, v in module.event_grid : k => v.eventgrid_id
  }
}

################################################################################
# Security & Registries
################################################################################

output "key_vault_uris" {
  description = "The URIs for all enabled Key Vaults"
  value = {
    for k, v in module.key_vault : k => v.key_vault_uri
  }
}

output "acr_login_servers" {
  description = "Login servers for all enabled Container Registries"
  value = {
    for k, v in module.acr : k => v.acr_login_server
  }
}

output "acr_ids" {
  description = "Resource IDs for all enabled Container Registries"
  value = {
    for k, v in module.acr : k => v.acr_id
  }
}

output "acr_admin_passwords" {
  description = "Admin passwords for all enabled Container Registries (if enabled)"
  value = {
    for k, v in module.acr : k => v.acr_admin_password
  }
  sensitive = true
}

output "bastion_dns_names" {
  description = "The FQDNs for all enabled Bastion Hosts"
  value = {
    for k, v in module.azure_bastion : k => v.bastion_dns_name
  }
}

################################################################################
# AI & Cognitive Services
################################################################################

output "ai_foundry_hub_ids" {
  description = "Resource IDs for all AI Foundry Hubs"
  value = {
    for k, v in module.ai_foundry_hub : k => v.hub_id
  }
}

output "ai_foundry_project_ids" {
  description = "Resource IDs for all AI Foundry Projects"
  value = {
    for k, v in module.ai_foundry_project : k => v.project_id
  }
}

output "openai_endpoints" {
  description = "Endpoints for all enabled OpenAI instances"
  value = {
    for k, v in module.openai : k => v.openai_endpoint
  }
}

output "openai_primary_keys" {
  description = "Primary access keys for all enabled OpenAI instances"
  value = {
    for k, v in module.openai : k => v.primary_key
  }
  sensitive = true
}

output "ai_search_endpoints" {
  description = "Endpoints for all enabled AI Search services"
  value = {
    for k, v in module.ai_search : k => v.search_endpoint
  }
}

output "ai_search_primary_keys" {
  description = "Primary access keys for all enabled AI Search services"
  value = {
    for k, v in module.ai_search : k => v.primary_key
  }
  sensitive = true
}
