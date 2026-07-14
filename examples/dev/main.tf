terraform {
  required_version = ">= 1.6"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.100"
    }
    azapi = {
      source  = "azure/azapi"
      version = ">= 2.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

provider "azapi" {
  subscription_id = var.subscription_id
}

data "azurerm_client_config" "current" {}

locals {
  # Single source of truth for naming and tagging across every module.
  name_prefix = "${var.project_name}-${var.environment}"

  tags = {
    environment = var.environment
    project     = var.project_name
    managed_by  = "terraform"
    cost_center = var.cost_center
  }
}

resource "azurerm_resource_group" "this" {
  name     = "${local.name_prefix}-rg"
  location = var.location
  tags     = local.tags
}

# ---------------------------------------------------------------------------
# 1. Supporting platform: Key Vault, Storage, Log Analytics, App Insights
# ---------------------------------------------------------------------------

module "supporting" {
  source = "../../modules/supporting"

  name_prefix         = local.name_prefix
  location            = var.location
  resource_group_name = azurerm_resource_group.this.name
  tenant_id           = data.azurerm_client_config.current.tenant_id

  log_retention_in_days    = var.log_retention_in_days
  storage_replication_type = var.storage_replication_type

  enable_private_endpoints   = var.enable_private_endpoints
  private_endpoint_subnet_id = var.private_endpoint_subnet_id

  tags = local.tags
}

# ---------------------------------------------------------------------------
# 2. Azure AI Foundry Hub + Project (identity created here, consumed by Search)
# ---------------------------------------------------------------------------

module "foundry" {
  source = "../../modules/foundry"

  name_prefix       = local.name_prefix
  location          = var.location
  resource_group_id = azurerm_resource_group.this.id

  storage_account_id      = module.supporting.storage_account_id
  storage_blob_endpoint   = "https://${module.supporting.storage_account_name}.blob.core.windows.net"
  key_vault_id            = module.supporting.key_vault_id
  application_insights_id = module.supporting.application_insights_id

  search_service_id = module.ai_search.search_service_id
  search_endpoint   = module.ai_search.search_endpoint

  log_analytics_workspace_id = module.supporting.log_analytics_workspace_id
  enable_private_endpoints   = var.enable_private_endpoints

  tags = local.tags
}

# ---------------------------------------------------------------------------
# 3. Azure AI Search (grants the Foundry Hub identity RBAC access)
# ---------------------------------------------------------------------------

module "ai_search" {
  source = "../../modules/ai-search"

  name_prefix         = local.name_prefix
  location            = var.location
  resource_group_name = azurerm_resource_group.this.name

  search_sku      = var.search_sku
  replica_count   = var.search_replica_count
  partition_count = var.search_partition_count

  foundry_principal_id       = module.foundry.hub_identity_principal_id
  log_analytics_workspace_id = module.supporting.log_analytics_workspace_id

  enable_private_endpoints   = var.enable_private_endpoints
  private_endpoint_subnet_id = var.private_endpoint_subnet_id

  tags = local.tags
}
