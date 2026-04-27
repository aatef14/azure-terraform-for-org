# ===================================================================================
# AZURE CACHE FOR REDIS CONFIGURATION
# ===================================================================================
# HOW TO USE:
# 1. Modify the 'redis_config' map below to change names, SKUs, or networking.
# 2. Toggle the entire service on/off via var.feature_toggles["redis"].
#
# CRITICAL SAFETY & BREAKING CHANGES:
# - DESTRUCTION: Changing 'name', 'resource_group_name', or 'location' triggers 
#   a DELETE and CREATE of the Redis instance (Data loss!).
# - NETWORKING: Changing the 'subnet_id' (VNet Injection) triggers a replacement.
# - SKU UPGRADE: Basic/Standard to Premium is a replacement.
# ===================================================================================

locals {
  redis_config = {
    "redis-01" = {
      name     = "redis-${var.naming.project}-${var.naming.env}-01"
      sku_name = "Premium"
      family   = "P"
      capacity = 1

      # Optional manageable configs
      shard_count                   = 1
      replicas_per_master           = 1
      minimum_tls_version           = "1.2"
      public_network_access_enabled = false

      # For Premium SKU, you can inject directly into a subnet
      # subnet_key        = "redis_sc" 

      redis_configuration = {
        maxmemory_policy = "allkeys-lru"
      }
    }
  }
}

################################## Brain of the Redis Cache ##################################
module "redis_cache" {
  for_each = var.feature_toggles["redis"] ? local.redis_config : {}
  source   = "../../modules/cache-for-redis"

  name                = each.value.name
  location            = data.azurerm_resource_group.rg_dev.location
  resource_group_name = data.azurerm_resource_group.rg_dev.name

  sku_name            = each.value.sku_name
  capacity            = each.value.capacity
  family              = each.value.family
  minimum_tls_version = try(each.value.minimum_tls_version, "1.2")

  shard_count         = try(each.value.shard_count, null)
  replicas_per_master = try(each.value.replicas_per_master, null)

  public_network_access_enabled = try(each.value.public_network_access_enabled, false)
  subnet_id                     = try(local.subnets_lookup[each.value.subnet_key], null)
  redis_configuration           = try(each.value.redis_configuration, {})

  tags = merge(local.common_tags_1, { "Component" = "Redis Cache" })

  depends_on = [module.vnets]
}
