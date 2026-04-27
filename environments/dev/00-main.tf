

# To enable or disable any service, go to the terraform.tfvars file and change the value of the feature toggle

# Local variables for common settings
# locals are useful for values you want to reuse multiple times in this file
locals {
  common_tags_1 = {
    Environment = "Development"
    Project     = var.naming.project_caps
    Scope       = "Primary Region"
    Region      = "Primary Region"
    Managed-by  = "Terraform"

  }
}


# Azure VNET config (Managed in vnet.tf and subnets.tf)

################################## START OF MAIN FILE ####################################################


# Storage account config moved to storage-account.tf

# WEB APP SERVICE CONFIG - Moved to app-service.tf


# Azure Cache for Redis config - Moved to redis.tf


# Azure Function App - Moved to function-app.tf


# Azure Key Vault - Moved to key-vault.tf


# Azure API Management module moved to api-management.tf

# Azure Service Bus - Moved to service-bus.tf

# Azure Cosmos DB - Moved to cosmos-db.tf

# Azure PostgreSQL Flexible Server - Moved to postgresql.tf

# Azure Event Grid Namespace - Moved to event-grid.tf

# Azure Logic App Standard - Moved to logic-app.tf

# Azure Event Hub Namespace - Moved to event-hub.tf



# Azure Container Registry - Moved to acr.tf


# Azure Bastion - Moved to azure-bastion.tf


################################## END OF MAIN FILE ####################################################
