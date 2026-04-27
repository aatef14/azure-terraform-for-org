resource "azurerm_redis_cache" "redis" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name

  sku_name            = var.sku_name
  family              = var.family
  capacity            = var.capacity
  minimum_tls_version = var.minimum_tls_version
  non_ssl_port_enabled = var.non_ssl_port_enabled

  shard_count         = var.shard_count
  replicas_per_master = var.replicas_per_master

  public_network_access_enabled = var.public_network_access_enabled
  subnet_id                     = var.subnet_id

  dynamic "redis_configuration" {
    for_each = var.redis_configuration != null ? [var.redis_configuration] : []
    content {
      authentication_enabled           = try(redis_configuration.value.authentication_enabled, null)
      maxmemory_reserved              = try(redis_configuration.value.maxmemory_reserved, null)
      maxmemory_delta                = try(redis_configuration.value.maxmemory_delta, null)
      maxmemory_policy                = try(redis_configuration.value.maxmemory_policy, null)
      maxfragmentationmemory_reserved = try(redis_configuration.value.maxfragmentationmemory_reserved, null)
      rdb_backup_enabled              = try(redis_configuration.value.rdb_backup_enabled, null)
      rdb_backup_frequency            = try(redis_configuration.value.rdb_backup_frequency, null)
      rdb_backup_max_snapshot_count   = try(redis_configuration.value.rdb_backup_max_snapshot_count, null)
      rdb_storage_connection_string   = try(redis_configuration.value.rdb_storage_connection_string, null)
    }
  }

  tags = var.tags

  # lifecycle {
  #   prevent_destroy = true
  # }
}
