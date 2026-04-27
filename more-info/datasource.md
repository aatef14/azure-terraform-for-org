# Azure Private DNS Zones: Data Source vs. Resource

In this infrastructure, we have transitioned from **creating** Private DNS Zones to **referencing existing ones** via Terraform Data Sources. This change is reflected in the `pdns.tf` file being commented out.

## Why?

1.  **Centralized Governance**: In many organizations, Hub-and-Spoke networking means DNS zones are managed by a central platform/network team in a separate Hub subscription.
2.  **Prevention of Duplication**: Attempting to create a DNS zone that already exists in the Resource Group will cause Terraform errors.
3.  **Read-Only Access**: Data sources allow us to retrieve the `ID` of an existing zone without needing permissions to modify it.

## How it works (The `data_source.tf` implementation)

We use a map of DNS zone names and a single `azurerm_private_dns_zone` data block with `for_each` to pull all necessary IDs at once.

### 1. The Map (`data_source.tf`)
```hcl
locals {
  private_dns_zones_ds = {
    websites   = "privatelink.azurewebsites.net"
    blob       = "privatelink.blob.core.windows.net"
    file       = "privatelink.file.core.windows.net"
    keyvault   = "privatelink.vaultcore.azure.net"
    # ... more zones
  }
}
```

### 2. The Data Block (`data_source.tf`)
```hcl
data "azurerm_private_dns_zone" "dns_zones" {
  for_each = local.private_dns_zones_ds

  name                = each.value
  resource_group_name = data.azurerm_resource_group.rg_dev.name
}
```

### 3. Usage in Private Endpoints (`pep.tf`)
When defining a Private Endpoint, we reference the ID from the data source instead of a module:

```hcl
# Old Way (Module Reference)
private_dns_zone_ids = [module.dns_zones["websites"].dns_zone_id]

# New Way (Data Source Reference)
private_dns_zone_ids = [data.azurerm_private_dns_zone.dns_zones["websites"].id]
```

## How to add a new Data Source Zone
To add a new zone to the "lookup" list:
1.  Open `environments/dev/data_source.tf`.
2.  Add the key and the DNS zone name to the `private_dns_zones_ds` map.
3.  Terraform will automatically attempt to fetch it during the next `plan`.

> [!IMPORTANT]
> Since `pdns.tf` is commented out, Terraform will **NOT** create these zones. They must already exist in the target Resource Group.
