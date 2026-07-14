terraform {
  required_version = ">= 1.6"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.100"
    }
  }
}

# ---------------------------------------------------------------------------
# Azure AI Search
# ---------------------------------------------------------------------------

resource "azurerm_search_service" "this" {
  name                = "${var.name_prefix}-search"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = var.search_sku

  replica_count   = var.replica_count
  partition_count = var.partition_count

  # Key-less: callers authenticate with Entra ID / managed identity only.
  local_authentication_enabled = false

  public_network_access_enabled = !var.enable_private_endpoints

  identity {
    type = "SystemAssigned"
  }

  tags = var.tags
}

# ---------------------------------------------------------------------------
# RBAC: let the Foundry identity query and manage the index
# ---------------------------------------------------------------------------

# Data-plane read/write over documents and indexes.
resource "azurerm_role_assignment" "foundry_search_index_data_contributor" {
  scope                = azurerm_search_service.this.id
  role_definition_name = "Search Index Data Contributor"
  principal_id         = var.foundry_principal_id
}

# Control-plane read of the service definition (needed to resolve endpoints).
resource "azurerm_role_assignment" "foundry_search_service_contributor" {
  scope                = azurerm_search_service.this.id
  role_definition_name = "Search Service Contributor"
  principal_id         = var.foundry_principal_id
}

# ---------------------------------------------------------------------------
# Diagnostics
# ---------------------------------------------------------------------------

resource "azurerm_monitor_diagnostic_setting" "this" {
  name                       = "diag-to-law"
  target_resource_id         = azurerm_search_service.this.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category = "OperationLogs"
  }

  metric {
    category = "AllMetrics"
  }
}

# ---------------------------------------------------------------------------
# Private endpoint (optional)
# ---------------------------------------------------------------------------

resource "azurerm_private_endpoint" "this" {
  count = var.enable_private_endpoints ? 1 : 0

  name                = "${var.name_prefix}-pe-search"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint_subnet_id

  private_service_connection {
    name                           = "${var.name_prefix}-psc-search"
    private_connection_resource_id = azurerm_search_service.this.id
    subresource_names              = ["searchService"]
    is_manual_connection           = false
  }

  tags = var.tags
}
