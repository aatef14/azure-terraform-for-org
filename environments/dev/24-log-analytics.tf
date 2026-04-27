# ===================================================================================
# LOG ANALYTICS WORKSPACE CONFIGURATION
# ===================================================================================

locals {
  law_configs = {
    "law-1" = {
      name              = "law-${var.naming.project}-${var.naming.env}-${var.naming.location_id}-01"
      retention_in_days = 30
      sku               = "PerGB2018"
    }
  }
}

module "log_analytics" {
  for_each = var.feature_toggles["log_analytics"] ? local.law_configs : {}
  source   = "../../modules/log-analytics"

  name                = each.value.name
  location            = data.azurerm_resource_group.rg_dev.location
  resource_group_name = data.azurerm_resource_group.rg_dev.name

  retention_in_days = each.value.retention_in_days
  sku               = each.value.sku

  tags = merge(local.common_tags_1, { "Component" = "Monitoring" })
}
