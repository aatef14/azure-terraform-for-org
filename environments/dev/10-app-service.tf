# ===================================================================================
# APP SERVICE (WEB APP) CONFIGURATION
# ===================================================================================
# HOW TO USE:
# 1. Modify the 'app_service_config' map below to change names, SKUs, or networking.
# 2. Toggle the entire service on/off via var.feature_toggles["app_service"].
#
# CRITICAL SAFETY & BREAKING CHANGES:
# - DESTRUCTION: Changing 'app_service_name' triggers a DELETE and CREATE of 
#   the Web App and its App Service Plan.
# - NETWORKING: Changing the 'subnet_id' (VNet Integration) will cause a 
#   brief disconnect while the network bridge is rebuilt.
# - REPLACEMENT: Changing 'zone_balancing_enabled' triggers a replacement of 
#   the App Service Plan.
# ===================================================================================

locals {
  app_service_config = {
    ############################## Frontend ##############################
    "fend" = {
      app_service_name       = "app-frontend-${var.naming.project}-${var.naming.env}-01"
      asp_name               = "ASP-appFrontend-${var.naming.project_caps}-${var.naming.env}-01"
      sku_name               = "P1v3"
      instance_count         = 1
      zone_balancing_enabled = false
      docker_image_name      = "mcr.microsoft.com/appsvc/staticsite:latest"
      subnet_key             = "frontend_sc"

      # Environment Variables (App Settings)
      app_settings = {
        "ENV"     = "dev"
        "DEBUG"   = "true"
        "VERSION" = "1.0.0"
      }

      tags = merge(local.common_tags_1, { "Tier" = "Frontend" })
    }

    ############################## Backend ##############################
    # "bend" = {
    #   app_service_name       = "app-backend-${var.naming.project}-${var.naming.env}-01"
    #   asp_name               = "ASP-appBackend-${var.naming.project_caps}-${var.naming.env}-01"
    #   sku_name               = "P1v3"
    #   instance_count         = 3
    #   zone_balancing_enabled = true
    #   docker_image_name      = "mcr.microsoft.com/appsvc/staticsite:latest"
    #   subnet_key             = "backend_sc"

    #   # Environment Variables (App Settings)
    #   app_settings = {
    #     "ENV"     = "dev"
    #     "DEBUG"   = "true"
    #     "VERSION" = "1.0.0"
    #   }
    # }
  }
}

################################## Brain of the App Service ##################################
module "app_service" {
  for_each = var.feature_toggles["app_service"] ? local.app_service_config : {}
  source   = "../../modules/app-service"

  instance_name         = each.value.app_service_name
  app_service_plan_name = each.value.asp_name
  resource_group_name   = data.azurerm_resource_group.rg_dev.name
  location              = data.azurerm_resource_group.rg_dev.location

  sku_name               = each.value.sku_name
  instance_count         = each.value.instance_count
  zone_balancing_enabled = each.value.zone_balancing_enabled
  subnet_id              = try(local.subnets_lookup[each.value.subnet_key], null)
  docker_image_name      = each.value.docker_image_name
  app_settings           = try(each.value.app_settings, {})

  tags = merge(local.common_tags_1, { "Component" = "Web App" }, try(each.value.tags, {}))

  depends_on = [module.vnets]
}
