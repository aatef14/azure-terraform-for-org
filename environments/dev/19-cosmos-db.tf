# ===================================================================================
# AZURE COSMOS DB CONFIGURATION
# ===================================================================================
# HOW TO USE:
# 1. Modify the 'cosmos_db_config' map below to change names, SKUs, or locations.
# 2. Toggle the entire service on/off via var.feature_toggles["cosmos_db"].
#
# CRITICAL SAFETY & BREAKING CHANGES:
# - DESTRUCTION: Changing 'name' or 'offer_type' triggers a DELETE and CREATE 
#   of the account. ALL DATA in all databases will be PERMANENTLY LOST.
# - KIND: Changing the 'kind' (e.g. MongoDB to GlobalDocumentDB) triggers replacement.
# ===================================================================================

locals {
  cosmos_db_config = {
    "cosmos-01" = {
      name                            = "cosmos-${var.naming.project}-${var.naming.env}-01"
      throughput                      = 1000
      location                        = "uaenorth"
      kind                            = "GlobalDocumentDB"
      offer_type                      = "Standard"
      free_tier_enabled               = true
      database_name                   = "enterprise_memory"
      zone_redundant                  = false
      enable_multiple_write_locations = false
      backup_type                     = "Periodic"
      backup_storage_redundancy       = "Local"
      backup_interval_in_minutes      = 60
      backup_retention_in_hours       = 0
    }
  }
}

################################## Brain of the Cosmos DB ##################################
module "cosmos_db" {
  for_each = var.feature_toggles["cosmos_db"] ? local.cosmos_db_config : {}
  source   = "../../modules/cosmos-db"

  name                            = each.value.name
  resource_group_name             = data.azurerm_resource_group.rg_dev.name
  location                        = each.value.location
  throughput                      = each.value.throughput
  zone_redundant                  = each.value.zone_redundant
  db_name                         = each.value.database_name
  enable_multiple_write_locations = each.value.enable_multiple_write_locations
  cosmos_db_offer_type            = each.value.offer_type
  cosmos_db_kind                  = each.value.kind
  cosmos_db_free_tier_enabled     = each.value.free_tier_enabled
  backup_type                     = each.value.backup_type
  backup_interval_in_minutes      = each.value.backup_interval_in_minutes
  backup_retention_in_hours       = each.value.backup_retention_in_hours
  backup_storage_redundancy       = each.value.backup_storage_redundancy

  depends_on = [module.vnets]
}
