# ===================================================================================
# AZURE POSTGRESQL FLEXIBLE SERVER CONFIGURATION
# ===================================================================================
# HOW TO USE:
# 1. Modify the 'postgresql_config' map below to change names, SKUs, or networking.
# 2. Toggle the entire service on/off via var.feature_toggles["postgresql"].
#
# CRITICAL SAFETY & BREAKING CHANGES:
# - DESTRUCTION: Changing 'name', 'resource_group_name', or 'location' triggers 
#   a DELETE and CREATE of the database (Data loss!).
# - NETWORKING: Changing 'delegated_subnet_id' or 'private_dns_zone_id' 
#   triggers a replacement.
# - STORAGE: Reducing 'storage_mb' is NOT supported and will cause a failure.
# ===================================================================================

locals {
  postgresql_config = {
    "psql-01" = {
      name                   = "PSQL-${var.naming.project_caps}-${var.naming.env}-01"
      administrator_login    = try(nonsensitive(data.azurerm_key_vault_secret.psql_username[0].value), null)
      administrator_password = try(nonsensitive(data.azurerm_key_vault_secret.psql_password[0].value), null)
      sku_name               = "GP_Standard_D2ds_v5"
      storage_mb             = 131072
      server_version         = "16"
      zone                   = "3"

      # Backup & Maintenance
      backup_retention_days        = 7
      geo_redundant_backup_enabled = false

      # VNet Integration (requires pre-configured subnet and DNS zone)
      # subnet_key             = "psql_sc" 
      # private_dns_zone_key   = "psql_dns"

      # High Availability
      # high_availability = {
      #   mode = "ZoneRedundant"
      #   standby_availability_zone = "1"
      # }
    }
  }
}

# Data source to fetch the secret created in Key Vault
data "azurerm_key_vault_secret" "psql_password" {
  count        = var.feature_toggles["postgresql"] ? 1 : 0
  name         = "password" # Name of the secret in the image
  key_vault_id = try(module.key_vault["kv_1"].key_vault_id, null)

  depends_on = [module.key_vault]
}


data "azurerm_key_vault_secret" "psql_username" {
  count        = var.feature_toggles["postgresql"] ? 1 : 0
  name         = "username" # Name of the secret in the image
  key_vault_id = try(module.key_vault["kv_1"].key_vault_id, null)

  depends_on = [module.key_vault]
}

################################## Brain of the PostgreSQL ##################################
module "postgresql" {
  for_each = var.feature_toggles["postgresql"] ? nonsensitive(local.postgresql_config) : {}
  source   = "../../modules/postgresql"

  name                = each.value.name
  resource_group_name = data.azurerm_resource_group.rg_dev.name
  location            = data.azurerm_resource_group.rg_dev.location

  administrator_login    = each.value.administrator_login
  administrator_password = each.value.administrator_password
  sku_name               = each.value.sku_name
  storage_mb             = each.value.storage_mb
  server_version         = try(each.value.server_version, "16")
  zone                   = try(each.value.zone, "1")

  # Delegation & DNS
  delegated_subnet_id = try(local.subnets_lookup[each.value.subnet_key], null)
  private_dns_zone_id = try(each.value.private_dns_zone_id, null) # Typically found in data sources or variables

  # Advanced Manageable Configs
  backup_retention_days        = try(each.value.backup_retention_days, 7)
  geo_redundant_backup_enabled = try(each.value.geo_redundant_backup_enabled, false)
  high_availability            = try(each.value.high_availability, null)
  maintenance_window           = try(each.value.maintenance_window, null)

  tags = merge(local.common_tags_1, { "Component" = "PostgreSQL" }, try(each.value.tags, {}))

  depends_on = [module.vnets]
}
