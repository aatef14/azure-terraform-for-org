# Centralized list of Private Endpoints
# line 7 - 18 comented out to use the data source instead




# locals { # This is block generates resources IDs for private DNS zones
#   dns_zone_ids = {
#     for k, v in module.dns_zones : k => v.dns_zone_id
#   }
#   # Code Explanation:
#   # 1. for k, v in module.dns_zones : k => v.dns_zone_id
#   #    - This is a for expression that iterates over the dns_zones module inpdns.tf file
#   #    - k is the key (e.g. "websites")
#   #    - v is the value (e.g. { dns_zone_id = "privatelink.azurewebsites.net" })
#   #    - k => v.dns_zone_id means it will create a map where the key is the DNS zone name and the value is the DNS zone ID
#   # 2. dns_zone_ids is a map that contains the DNS zone IDs for all enabled DNS zones
# }

# line 7 - 18 comented out to use the data source instead

# Possible entry in private_dns_zones_ids
# private_dns_zone_ids = [local.dns_zone_ids["websites"]]

locals {

  private_endpoints = { # To add more copy the block and paste it below, and modify the name and other values
    # Frontend Web App  
    frond_end = {
      enabled             = var.feature_toggles["app_service"]
      name                = "pep-${local.app_service_config["fend"].app_service_name}"
      location            = var.location
      resource_group_name = var.resource_group_name

      subnet                         = "pep_sc" # Get the subnet ID from the locals.pep_subnets map in subnet.tf file
      private_connection_resource_id = try(module.app_service["fend"].app_service_id, null)
      subresource_names              = ["sites"]
      private_dns_zone_ids           = []
      tags                           = local.common_tags_1
    }
    # Backend Web App
    # backend_end = {
    #   enabled             = var.feature_toggles["app_service"]
    #   name                = "pep-${var.app_service_config["bend"].app_service_name}"
    #   location            = var.location
    #   resource_group_name = var.resource_group_name

    #   subnet                         = "pep_sc" # Get the subnet ID from the locals.pep_subnets map
    #   private_connection_resource_id = try(module.app_service["bend"].app_service_id, null)
    #   subresource_names              = ["sites"]
    #   private_dns_zone_ids           = []
    #   tags                           = local.common_tags_1
    # }
    # Storage Account (Blob)
    storage_blob = {
      enabled             = var.feature_toggles["storage_account"]
      name                = "pep-${local.storage_accounts["st-1"].name}-blob"
      location            = var.location
      resource_group_name = var.resource_group_name

      subnet                         = "pep_sc" # Get the subnet ID from the locals.pep_subnets map
      private_connection_resource_id = try(module.storage_account["st-1"].storage_account_id, null)
      subresource_names              = ["blob"]
      private_dns_zone_ids           = []
      tags                           = local.common_tags_1
    }
    # Storage Account (File)
    storage_file = {
      enabled             = var.feature_toggles["storage_account"]
      name                = "pep-${local.storage_accounts["st-1"].name}-file"
      location            = var.location
      resource_group_name = var.resource_group_name

      subnet                         = "pep_sc" # Get the subnet ID from the locals.pep_subnets map
      private_connection_resource_id = try(module.storage_account["st-1"].storage_account_id, null)
      subresource_names              = ["file"]
      private_dns_zone_ids           = []
      tags                           = local.common_tags_1
    }
    # Key Vault
    keyvault = {
      enabled             = var.feature_toggles["key_vault"]
      name                = "pep-${local.key_vault_config["kv_1"].key_vault_name}"
      location            = var.location
      resource_group_name = var.resource_group_name

      subnet                         = "pep_sc" # Get the subnet ID from the locals.pep_subnets map
      private_connection_resource_id = try(module.key_vault["kv_1"].key_vault_id, null)
      subresource_names              = ["vault"]
      private_dns_zone_ids           = []
      tags                           = local.common_tags_1
    }
    # Redis Cache
    redis = {
      enabled             = var.feature_toggles["redis"]
      name                = "pep-${local.redis_config["redis-01"].name}"
      location            = var.location
      resource_group_name = var.resource_group_name

      subnet                         = "pep_sc" # Get the subnet ID from the locals.pep_subnets map
      private_connection_resource_id = try(module.redis_cache["redis-01"].redis_id, null)
      subresource_names              = ["redisCache"]
      private_dns_zone_ids           = []
      tags                           = local.common_tags_1
    }
    # Service Bus
    service_bus = {
      enabled             = var.feature_toggles["service_bus"]
      name                = "pep-${local.service_bus_config["sb-01"].name}"
      location            = var.location
      resource_group_name = var.resource_group_name

      subnet                         = "pep_sc" # Get the subnet ID from the locals.pep_subnets map
      private_connection_resource_id = try(module.service_bus["sb-01"].namespace_id, null)
      subresource_names              = ["namespace"]
      private_dns_zone_ids           = []
      tags                           = local.common_tags_1
    }

    # Logic App
    logic_app = {
      enabled             = var.feature_toggles["logic_app"]
      name                = "pep-${local.logic_app_config["logic-01"].name}"
      location            = var.location
      resource_group_name = var.resource_group_name

      subnet                         = "pep_sc" # Get the subnet ID from the locals.pep_subnets map
      private_connection_resource_id = try(module.logic_app["logic-01"].logic_app_id, null)
      subresource_names              = ["sites"]
      private_dns_zone_ids           = []
      tags                           = local.common_tags_1
    }
    # Function App
    function_app = {
      enabled             = var.feature_toggles["function_app"]
      name                = "pep-${local.function_app_config["func-01"].name}"
      location            = var.location
      resource_group_name = var.resource_group_name

      subnet                         = "pep_sc" # Get the subnet ID from the locals.pep_subnets map
      private_connection_resource_id = try(module.function_app["func-01"].function_app_id, null)
      subresource_names              = ["sites"]
      private_dns_zone_ids           = []
      tags                           = local.common_tags_1
    }
    # PostgreSQL
    postgresql = {
      enabled             = var.feature_toggles["postgresql"]
      name                = "pep-${local.postgresql_config["psql-01"].name}"
      location            = var.location
      resource_group_name = var.resource_group_name

      subnet                         = "pep_sc" # Subnet ID from locals.subnets_lookup
      private_connection_resource_id = try(module.postgresql["psql-01"].postgresql_id, null)
      subresource_names              = ["postgresqlServer"]
      private_dns_zone_ids           = []
      tags                           = local.common_tags_1
    }

    # ------------------------------------------------------------------
    # AI FOUNDRY ENDPOINTS
    # ------------------------------------------------------------------

    # AI Foundry Hub  (subresource: aifoundry)
    # privatelink.api.azureml.ms
    ai_foundry_hub = {
      enabled             = var.feature_toggles["ai_foundry"]
      name                = "pep-${local.ai_hubs["core"].name}"
      location            = var.location
      resource_group_name = var.resource_group_name

      subnet                         = "pep_sc"
      private_connection_resource_id = try(module.ai_foundry_hub["core"].hub_id, null)
      subresource_names              = ["aifoundry"]
      private_dns_zone_ids           = []
      tags                           = local.common_tags_1
    }

    # OpenAI / AI Services  (subresource: account)
    # privatelink.openai.azure.com / privatelink.services.ai.azure.com
    openai = {
      enabled             = var.feature_toggles["openai"]
      name                = "pep-${local.openai_instances["oai-core"].name}"
      location            = var.location
      resource_group_name = var.resource_group_name

      subnet                         = "pep_sc"
      private_connection_resource_id = try(module.openai["oai-core"].openai_id, null)
      subresource_names              = ["account"]
      private_dns_zone_ids           = []
      tags                           = local.common_tags_1
    }

    # AI Search  (subresource: searchService)
    # privatelink.search.windows.net
    ai_search = {
      enabled             = var.feature_toggles["ai_search"]
      name                = "pep-${local.search_instances["search-core"].name}"
      location            = var.location
      resource_group_name = var.resource_group_name

      subnet                         = "pep_sc"
      private_connection_resource_id = try(module.ai_search["search-core"].search_id, null)
      subresource_names              = ["searchService"]
      private_dns_zone_ids           = []
      tags                           = local.common_tags_1
    }

    # Azure Container Registry
    acr = {
      enabled             = var.feature_toggles["acr"]
      name                = "pep-${local.acr_config["acr-01"].name}"
      location            = var.location
      resource_group_name = var.resource_group_name

      subnet                         = "pep_sc"
      private_connection_resource_id = try(module.acr["acr-01"].acr_id, null)
      subresource_names              = ["registry"]
      private_dns_zone_ids           = []
      tags                           = local.common_tags_1
    }

    # Cosmos DB
    cosmos_db = {
      enabled             = var.feature_toggles["cosmos_db"]
      name                = "pep-${local.cosmos_db_config["cosmos-01"].name}"
      location            = var.location
      resource_group_name = var.resource_group_name

      subnet                         = "pep_sc"
      private_connection_resource_id = try(module.cosmos_db["cosmos-01"].account_id, null)
      subresource_names              = ["Sql"]
      private_dns_zone_ids           = []
      tags                           = local.common_tags_1
    }

    # Event Hub
    event_hub = {
      enabled             = var.feature_toggles["event_hub"]
      name                = "pep-${local.event_hub_config["eh-01"].name}"
      location            = var.location
      resource_group_name = var.resource_group_name

      subnet                         = "pep_sc"
      private_connection_resource_id = try(module.event_hub["eh-01"].eventhub_id, null)
      subresource_names              = ["namespace"]
      private_dns_zone_ids           = []
      tags                           = local.common_tags_1
    }

    # Event Grid
    event_grid = {
      enabled             = var.feature_toggles["event_grid"]
      name                = "pep-${local.event_grid_config["eg-01"].name}"
      location            = var.location
      resource_group_name = var.resource_group_name

      subnet                         = "pep_sc"
      private_connection_resource_id = try(module.event_grid["eg-01"].eventgrid_id, null)
      subresource_names              = ["topic"]
      private_dns_zone_ids           = []
      tags                           = local.common_tags_1
    }
  }

  # This block filters the private endpoints that are enabled
  enabled = {
    for k, v in local.private_endpoints : k => v if v.enabled
  }

}


# This block creates the private endpoints - brain
module "private_endpoints" {
  source = "../../modules/private-endpoint"

  for_each = local.enabled

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  subnet_id           = try(local.subnets_lookup[each.value.subnet], null) # Get the subnet ID from the locals.subnets_lookup map

  private_connection_resource_id = each.value.private_connection_resource_id
  subresource_names              = each.value.subresource_names
  private_dns_zone_ids           = each.value.private_dns_zone_ids

  tags = local.common_tags_1
}
