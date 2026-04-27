# ===================================================================================
# CENTRAL DIAGNOSTIC SETTINGS
# ===================================================================================
# This file manages all diagnostic connections in one place.
# It connects your resources (VMs, KV, etc.) to the Log Analytics Workspace.

locals {
  law_id = try(module.log_analytics["law-1"].id, null)
}

# 1. Virtual Machine Diagnostics
module "diagnostics_vms" {
  for_each = (var.feature_toggles["log_analytics"] && var.feature_toggles["vm_linux"]) ? module.vms : {}
  source   = "../../modules/diagnostic-setting"

  resource_name              = "ds-${local.vm_configs[each.key].name}"
  target_resource_id         = each.value.vm_id
  log_analytics_workspace_id = local.law_id

  metric_categories = ["AllMetrics"]
}

# 2. Key Vault Diagnostics
module "diagnostics_kv" {
  for_each = (var.feature_toggles["log_analytics"] && var.feature_toggles["key_vault"]) ? module.key_vault : {}
  source   = "../../modules/diagnostic-setting"

  resource_name              = each.key
  target_resource_id         = each.value.key_vault_id
  log_analytics_workspace_id = local.law_id

  log_categories    = ["AuditEvent"]
  metric_categories = ["AllMetrics"]
}

# 3. App Service Diagnostics
module "diagnostics_app" {
  for_each = (var.feature_toggles["log_analytics"] && var.feature_toggles["app_service"]) ? module.app_service : {}
  source   = "../../modules/diagnostic-setting"

  resource_name              = "ds-${local.app_service_config[each.key].app_service_name}"
  target_resource_id         = each.value.app_service_id
  log_analytics_workspace_id = local.law_id

  log_categories    = ["AppServiceHTTPLogs", "AppServiceConsoleLogs", "AppServiceAppLogs"]
  metric_categories = ["AllMetrics"]
}

# 4. Redis Cache Diagnostics
module "diagnostics_redis" {
  for_each = (var.feature_toggles["log_analytics"] && var.feature_toggles["redis"]) ? module.redis_cache : {}
  source   = "../../modules/diagnostic-setting"

  resource_name              = each.key
  target_resource_id         = each.value.redis_id
  log_analytics_workspace_id = local.law_id

  metric_categories = ["AllMetrics"]
}
