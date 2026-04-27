
# This is a data source file.
# It is used to get the data from the existing Azure resources.
# Modify the values in the file to match the existing Azure resources.
# This file cotaines data sources for resourcee groups and private dns zones and vnets.

# Current 
data "azurerm_client_config" "current" {}

# Resource Group Data Sources
data "azurerm_resource_group" "rg_dev" {
  name = var.resource_group_name
}


# Private DNS  Data Sources
# locals {
#   private_dns_zones_ds = {
#     websites   = "privatelink.azurewebsites.net"
#     blob       = "privatelink.blob.core.windows.net"
#     file       = "privatelink.file.core.windows.net"
#     keyvault   = "privatelink.vaultcore.azure.net"
#     apim       = "privatelink.azure-api.net"
#     messaging  = "privatelink.servicebus.windows.net"
#     postgresql = "privatelink.postgres.database.azure.com"
#     redis      = "privatelink.redis.cache.windows.net"
#     eventgrid  = "privatelink.eventgrid.azure.net"
#     cosmos     = "privatelink.documents.azure.com"
#     search     = "privatelink.search.windows.net"
#     openai     = "privatelink.openai.azure.com"
#     aiservices = "privatelink.services.ai.azure.com"
#   }
# }


# data "azurerm_private_dns_zone" "dns_zones" {
#   for_each = local.private_dns_zones_ds

#   name                = each.value
#   resource_group_name = data.azurerm_resource_group.rg_dev.name

#   # IMPORTANT if cross-subscription
#   # provider = azurerm.private_dns
# }