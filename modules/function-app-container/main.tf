resource "azurerm_service_plan" "this" {
  name                = var.func_plan_name
  location            = var.location
  resource_group_name = var.resource_group_name
  os_type             = var.func_os_type

  sku_name = var.func_sku

  zone_balancing_enabled = var.func_zone_balancing

  tags = var.tags
}

# Instead of creating a new Storage Account, we use the external one provided via variables
# We still create the File Share required for the Function App content
resource "azurerm_storage_share" "this" {
  name               = "function-content"
  storage_account_id = var.func_storage_account_id
  quota              = 50
}

resource "azurerm_linux_function_app" "this" {
  name                = var.instance_name
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = azurerm_service_plan.this.id

  # External Storage Configuration
  storage_account_name       = var.func_storage_account_name
  storage_account_access_key = var.func_storage_account_access_key

  https_only = true

  public_network_access_enabled = false
  virtual_network_subnet_id     = var.subnet_id

  site_config {
    vnet_route_all_enabled = true
    application_stack {
      docker {
        image_tag    = var.func_image_tag
        image_name   = var.func_image_name
        registry_url = var.func_registry_url
      }
    }
  }

  app_settings = {
    WEBSITES_ENABLE_APP_SERVICE_STORAGE      = "true"
    WEBSITE_CONTENTAZUREFILECONNECTIONSTRING = var.func_storage_account_connection_string
    WEBSITE_CONTENTSHARE                     = azurerm_storage_share.this.name
  }

  tags = var.tags

  identity {
    type = "SystemAssigned"
  }

  lifecycle {
    ignore_changes = [
      site_config[0].application_stack[0].docker,
      app_settings
    ]
    # prevent_destroy = true
  }
}
