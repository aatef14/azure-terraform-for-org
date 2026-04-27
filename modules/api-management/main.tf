resource "azurerm_api_management" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name

  publisher_name  = var.publisher_name
  publisher_email = var.publisher_email

  sku_name = "${var.sku_tier}_${var.sku_capacity}"

  virtual_network_type = var.virtual_network_type

  dynamic "virtual_network_configuration" {
    for_each = var.subnet_id != null ? [1] : []
    content {
      subnet_id = var.subnet_id
    }
  }

  public_network_access_enabled = var.public_network_access_enabled
  zones                         = var.zones


  identity {
    type = var.identity_type
  }

  tags = var.tags

  # lifecycle {
  #   prevent_destroy = true
  # }
}
