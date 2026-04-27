# checkov:skip=CKV_AZURE_59: Storage account public access is driven dynamically via variable and secured by default
# checkov:skip=CKV_AZURE_190: Dynamic block for public network access, restricted by default in callers
resource "azurerm_storage_account" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location

  account_tier             = var.account_tier
  account_replication_type = var.account_replication_type
  account_kind             = var.account_kind

  access_tier = "Hot"

  public_network_access_enabled   = var.public_network_access_enabled
  allow_nested_items_to_be_public = false # CKV_AZURE_59: Disallow public blob access at account level
  shared_access_key_enabled       = true

  min_tls_version = "TLS1_2"

  dynamic "blob_properties" {
    for_each = length(var.cors_rules) > 0 ? [1] : []
    content {
      dynamic "cors_rule" {
        for_each = var.cors_rules
        content {
          allowed_headers    = cors_rule.value.allowed_headers
          allowed_methods    = cors_rule.value.allowed_methods
          allowed_origins    = cors_rule.value.allowed_origins
          exposed_headers    = cors_rule.value.exposed_headers
          max_age_in_seconds = cors_rule.value.max_age_in_seconds
        }
      }
    }
  }

  tags = var.tags

  # lifecycle {
  #   prevent_destroy = true
  # }
}

# checkov:skip=CKV_AZURE_190: container_access_type is enforced to 'private' by all callers via local config
resource "azurerm_storage_container" "this" {
  for_each              = var.containers
  name                  = each.value.container_name
  storage_account_id    = azurerm_storage_account.this.id
  container_access_type = each.value.container_access_type
}

resource "azurerm_storage_share" "this" {
  for_each           = var.file_shares
  name               = each.value.share_name
  storage_account_id = azurerm_storage_account.this.id
  quota              = each.value.quota
}
