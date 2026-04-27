# App Service Plan for Logic App (Workflow Standard)
resource "azurerm_service_plan" "logic" {
  name                = var.app_service_plan_name
  location            = var.location
  resource_group_name = var.resource_group_name
  zone_balancing_enabled = var.zone_balancing_enabled
  os_type  = "Windows"
  sku_name = var.sku_name

  tags = var.tags
}

# Logic App Standard - Using External Storage Account
resource "azurerm_logic_app_standard" "this" {
  name                       = var.instance_name
  location                   = var.location
  resource_group_name        = var.resource_group_name
  app_service_plan_id        = azurerm_service_plan.logic.id
  
  # External Storage Configuration
  storage_account_name       = var.storage_account_name
  storage_account_access_key = var.storage_account_access_key
  
  https_only                   = true
  virtual_network_subnet_id     = var.subnet_id

  site_config {
    always_on                = true
    min_tls_version          = "1.2"
    dotnet_framework_version = "v6.0"
    vnet_route_all_enabled   = true
  }

  app_settings = {
    "WEBSITE_VNET_ROUTE_ALL"      = "1"
    "WEBSITE_CONTENTOVERVNET"     = "1"
  }

  tags = var.tags
}
