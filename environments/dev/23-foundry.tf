# ===================================================================================
# AI FOUNDRY & COGNITIVE SERVICES CONFIGURATION
# ===================================================================================
# This file manages AI Foundry, OpenAI, and Search services.
# Separated into individual maps to allow multiple instances of each service.
# ===================================================================================

locals {
  # -----------------------------------------------------------------------------------
  # 1. AI FOUNDRY HUBS
  # -----------------------------------------------------------------------------------
  ai_hubs = {
    "core" = {
      name                = "tpl-ai-hub"
      storage_account_key = "st-1"
      key_vault_key       = "kv_1"
      public_access       = false
    }
  }

  # -----------------------------------------------------------------------------------
  # 2. AI FOUNDRY PROJECTS
  # -----------------------------------------------------------------------------------
  ai_projects = {
    "core-proj" = {
      name    = "${local.ai_hubs.core.name}-project"
      hub_key = "core"
    }
  }

  # -----------------------------------------------------------------------------------
  # 3. OPENAI SERVICES (Can have multiple)
  # -----------------------------------------------------------------------------------
  openai_instances = {
    "oai-core" = {
      name          = "tpl-openai-poc"
      sku           = "S0"
      public_access = false
      deployments = {
        "gpt-4-1" = {
          model_name    = "gpt-4o"
          model_version = "2024-11-20"
          capacity      = 50
          sku_name      = "GlobalStandard"
        }
        # "text-embedding-3-small" = {
        #   model_name    = "text-embedding-3-small"
        #   model_version = "1"
        #   capacity      = 1
        #   sku_name      = "GlobalStandard"
        # }
      }
    }
    # Future instances can be added here
  }

  # -----------------------------------------------------------------------------------
  # 4. AI SEARCH SERVICES
  # -----------------------------------------------------------------------------------
  search_instances = {
    "search-core" = {
      name          = "tpl-search-poc-01"
      sku           = "standard2"
      public_access = false
    }
  }

  # -----------------------------------------------------------------------------------
  # 5. HUB CONNECTIONS (Explicitly Link Services to Hubs)
  # -----------------------------------------------------------------------------------
  openai_connections = var.feature_toggles["ai_foundry"] && var.feature_toggles["openai"] ? {
    "core-openai" = { hub_key = "core", service_key = "oai-core" }
  } : {}

  search_connections = var.feature_toggles["ai_foundry"] && var.feature_toggles["ai_search"] ? {
    "core-search" = { hub_key = "core", service_key = "search-core" }
  } : {}

  #   ai_compute = {
  #     "dev-agent" = {
  #       name       = "tplagent01"
  #       hub_key    = "core"
  #       vm_size    = "Standard_DS11_v2"
  #       subnet_key = "agent_sc"
  #     }
  #   }
}

# -----------------------------------------------------------------------------------
# MODULE CALLS
# -----------------------------------------------------------------------------------

# AI Foundry Hub
module "ai_foundry_hub" {
  for_each = var.feature_toggles["ai_foundry"] ? local.ai_hubs : {}
  source   = "../../modules/ai-foundry-hub"

  name                = each.value.name
  location            = var.location
  resource_group_name = var.resource_group_name

  storage_account_id = try(module.storage_account[each.value.storage_account_key].storage_account_id, null)
  key_vault_id       = try(module.key_vault[each.value.key_vault_key].key_vault_id, null)

  public_network_access_enabled = each.value.public_access

  tags = merge(local.common_tags_1, { Component = "AI Hub" })
}

# AI Foundry Project
module "ai_foundry_project" {
  for_each = var.feature_toggles["ai_foundry"] ? local.ai_projects : {}
  source   = "../../modules/ai-foundry-project"

  name     = each.value.name
  location = var.location
  hub_id   = try(module.ai_foundry_hub[each.value.hub_key].hub_id, null)

  tags = merge(local.common_tags_1, { Component = "AI Project" })
}

# OpenAI Cognitive Service
module "openai" {
  for_each = var.feature_toggles["openai"] ? local.openai_instances : {}
  source   = "../../modules/open-ai-cognitive"

  name                = each.value.name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku_name            = each.value.sku
  deployments         = each.value.deployments

  public_network_access_enabled = each.value.public_access

  tags = merge(local.common_tags_1, { Component = "OpenAI" })
}

# AI Search Service
module "ai_search" {
  for_each = var.feature_toggles["ai_search"] ? local.search_instances : {}
  source   = "../../modules/ai-search"

  name                = each.value.name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = each.value.sku

  public_network_access_enabled = each.value.public_access

  tags = merge(local.common_tags_1, { Component = "AI Search" })
}

# OpenAI Connection to Hub
module "hub_connection_openai" {
  for_each = local.openai_connections
  source   = "../../modules/ai-foundry-connection"

  name      = "${each.key}-connection"
  hub_id    = try(module.ai_foundry_hub[each.value.hub_key].hub_id, null)
  category  = "AzureOpenAI"
  target    = try(module.openai[each.value.service_key].openai_endpoint, null)
  auth_type = "ApiKey"
  credentials = {
    key = try(module.openai[each.value.service_key].primary_key, null)
  }
  metadata = {
    ApiType    = "Azure"
    ResourceId = try(module.openai[each.value.service_key].openai_id, null)
  }

  tags = merge(local.common_tags_1, { Component = "AI Connection" })
}

# AI Search Connection to Hub
module "hub_connection_search" {
  for_each = local.search_connections
  source   = "../../modules/ai-foundry-connection"

  name      = "${each.key}-connection"
  hub_id    = try(module.ai_foundry_hub[each.value.hub_key].hub_id, null)
  category  = "CognitiveSearch"
  target    = try(module.ai_search[each.value.service_key].search_endpoint, null)
  auth_type = "ApiKey"
  credentials = {
    key = try(module.ai_search[each.value.service_key].primary_key, null)
  }
  metadata = {
    ResourceId = try(module.ai_search[each.value.service_key].search_id, null)
  }

  tags = merge(local.common_tags_1, { Component = "AI Connection" })
}

# # AI Foundry Compute Instance (Agent)
# module "ai_foundry_compute" {
#   for_each = var.feature_toggles["ai_foundry"] ? local.ai_compute : {}
#   source   = "../../modules/ai-foundry-compute"
#
#   name         = each.value.name
#   location     = var.location
#   workspace_id = module.ai_foundry_hub[each.value.hub_key].hub_id
#   vm_size      = each.value.vm_size
#   subnet_id    = local.subnets_lookup[each.value.subnet_key]
#
#   tags = merge(local.common_tags_1, { Component = "AI Compute" })
# }
