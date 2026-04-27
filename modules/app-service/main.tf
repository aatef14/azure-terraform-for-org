# Web App service plan
resource "azurerm_service_plan" "this" {
  name                = var.app_service_plan_name
  location            = var.location
  resource_group_name = var.resource_group_name

  os_type                = "Linux"
  sku_name               = var.sku_name
  worker_count           = var.instance_count
  zone_balancing_enabled = var.zone_balancing_enabled
  tags                   = var.tags
}

# App Service web app 
resource "azurerm_linux_web_app" "this" {
  name                = var.instance_name
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = azurerm_service_plan.this.id

  https_only                    = true
  public_network_access_enabled = false
  virtual_network_subnet_id     = var.subnet_id
  app_settings                  = var.app_settings

  site_config {
    always_on           = true
    minimum_tls_version = "1.2"
    http2_enabled       = true

    application_stack {
      docker_image_name = var.docker_image_name
    }
  }
  tags = var.tags

  identity {
    type = "SystemAssigned"
  }

  lifecycle {
    ignore_changes = [
      site_config[0].application_stack[0].docker_image_name,
      sticky_settings,
      app_settings # Optional: ignore if Azure DevOps also manages app settings via Task
    ]
    # prevent_destroy = true
  }
}

