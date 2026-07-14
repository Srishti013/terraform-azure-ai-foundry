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

locals {
  # AI Foundry Hub and Project are modelled as MachineLearningServices
  # workspaces differentiated by `kind`. AzureRM does not yet expose the
  # Foundry-specific properties, so we use AzAPI — see docs/design-decisions.md.
  workspace_api_version = "Microsoft.MachineLearningServices/workspaces@2024-10-01"
}

# ---------------------------------------------------------------------------
# Azure AI Foundry Hub
# ---------------------------------------------------------------------------

resource "azapi_resource" "hub" {
  type      = local.workspace_api_version
  name      = "${var.name_prefix}-hub"
  location  = var.location
  parent_id = var.resource_group_id
  tags      = var.tags

  kind = "Hub"

  identity {
    type = "SystemAssigned"
  }

  body = {
    properties = {
      friendlyName        = var.hub_friendly_name
      description         = var.hub_description
      storageAccount      = var.storage_account_id
      keyVault            = var.key_vault_id
      applicationInsights = var.application_insights_id

      publicNetworkAccess = var.enable_private_endpoints ? "Disabled" : "Enabled"
    }
  }

  response_export_values = ["identity.principalId"]
}

# ---------------------------------------------------------------------------
# Azure AI Foundry Project (child workspace bound to the Hub)
# ---------------------------------------------------------------------------

resource "azapi_resource" "project" {
  type      = local.workspace_api_version
  name      = "${var.name_prefix}-project"
  location  = var.location
  parent_id = var.resource_group_id
  tags      = var.tags

  kind = "Project"

  identity {
    type = "SystemAssigned"
  }

  body = {
    properties = {
      friendlyName  = var.project_friendly_name
      description   = var.project_description
      hubResourceId = azapi_resource.hub.id
    }
  }

  response_export_values = ["identity.principalId"]
}

# ---------------------------------------------------------------------------
# Connection: Hub -> Azure AI Search (Entra ID auth, no keys)
# ---------------------------------------------------------------------------

resource "azapi_resource" "search_connection" {
  type      = "Microsoft.MachineLearningServices/workspaces/connections@2024-10-01"
  name      = "search-connection"
  parent_id = azapi_resource.hub.id

  body = {
    properties = {
      category      = "CognitiveSearch"
      target        = var.search_endpoint
      authType      = "AAD"
      isSharedToAll = true
      metadata = {
        ApiType    = "Azure"
        ResourceId = var.search_service_id
      }
    }
  }
}

# ---------------------------------------------------------------------------
# Connection: Hub -> Storage Account (Entra ID auth, no keys)
# ---------------------------------------------------------------------------

resource "azapi_resource" "storage_connection" {
  type      = "Microsoft.MachineLearningServices/workspaces/connections@2024-10-01"
  name      = "storage-connection"
  parent_id = azapi_resource.hub.id

  body = {
    properties = {
      category      = "AzureBlob"
      target        = var.storage_blob_endpoint
      authType      = "AAD"
      isSharedToAll = true
      metadata = {
        ApiType    = "Azure"
        ResourceId = var.storage_account_id
      }
    }
  }
}

# ---------------------------------------------------------------------------
# Diagnostics on the Hub
# ---------------------------------------------------------------------------

resource "azurerm_monitor_diagnostic_setting" "hub" {
  name                       = "diag-to-law"
  target_resource_id         = azapi_resource.hub.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category = "AmlComputeJobEvent"
  }

  metric {
    category = "AllMetrics"
  }
}
