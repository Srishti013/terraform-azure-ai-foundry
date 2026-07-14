terraform {
  required_version = ">= 1.6"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.100"
    }
  }
}

locals {
  # Deterministic, collision-resistant suffix for globally-unique names
  # (Storage accounts and Key Vaults share a global namespace).
  name_suffix = substr(sha1("${var.resource_group_name}-${var.name_prefix}"), 0, 6)

  storage_account_name = lower(replace("${var.name_prefix}st${local.name_suffix}", "-", ""))
  key_vault_name       = "${var.name_prefix}-kv-${local.name_suffix}"

  # Resources that receive a private endpoint when private mode is enabled.
  # Keyed so for_each stays stable if new targets are added later.
  private_endpoint_targets = var.enable_private_endpoints ? {
    keyvault = {
      resource_id = azurerm_key_vault.this.id
      subresource = "vault"
    }
    storage_blob = {
      resource_id = azurerm_storage_account.this.id
      subresource = "blob"
    }
  } : {}
}

# ---------------------------------------------------------------------------
# Log Analytics + Application Insights (the observability backbone)
# ---------------------------------------------------------------------------

resource "azurerm_log_analytics_workspace" "this" {
  name                = "${var.name_prefix}-law"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = var.log_retention_in_days
  tags                = var.tags
}

resource "azurerm_application_insights" "this" {
  name                = "${var.name_prefix}-appi"
  location            = var.location
  resource_group_name = var.resource_group_name
  workspace_id        = azurerm_log_analytics_workspace.this.id
  application_type    = "web"
  tags                = var.tags
}

# ---------------------------------------------------------------------------
# Key Vault (RBAC authorization mode — no legacy access policies)
# ---------------------------------------------------------------------------

resource "azurerm_key_vault" "this" {
  name                = local.key_vault_name
  location            = var.location
  resource_group_name = var.resource_group_name
  tenant_id           = var.tenant_id
  sku_name            = "standard"

  # RBAC over access policies — see docs/design-decisions.md.
  enable_rbac_authorization = true

  purge_protection_enabled   = true
  soft_delete_retention_days = 7

  public_network_access_enabled = !var.enable_private_endpoints

  network_acls {
    bypass         = "AzureServices"
    default_action = var.enable_private_endpoints ? "Deny" : "Allow"
  }

  tags = var.tags
}

resource "azurerm_monitor_diagnostic_setting" "key_vault" {
  name                       = "diag-to-law"
  target_resource_id         = azurerm_key_vault.this.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  enabled_log {
    category = "AuditEvent"
  }

  metric {
    category = "AllMetrics"
  }
}

# ---------------------------------------------------------------------------
# Storage Account (blob versioning on, hierarchical namespace off)
# ---------------------------------------------------------------------------

resource "azurerm_storage_account" "this" {
  name                     = local.storage_account_name
  location                 = var.location
  resource_group_name      = var.resource_group_name
  account_tier             = "Standard"
  account_replication_type = var.storage_replication_type
  account_kind             = "StorageV2"

  # Foundry default workspace storage does not require Data Lake semantics.
  is_hns_enabled = false

  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  shared_access_key_enabled       = false
  allow_nested_items_to_be_public = false

  public_network_access_enabled = !var.enable_private_endpoints

  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 7
    }

    container_delete_retention_policy {
      days = 7
    }
  }

  network_rules {
    default_action = var.enable_private_endpoints ? "Deny" : "Allow"
    bypass         = ["AzureServices"]
  }

  tags = var.tags
}

resource "azurerm_monitor_diagnostic_setting" "storage_blob" {
  name                       = "diag-to-law"
  target_resource_id         = "${azurerm_storage_account.this.id}/blobServices/default"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  enabled_log {
    category = "StorageRead"
  }

  enabled_log {
    category = "StorageWrite"
  }

  enabled_log {
    category = "StorageDelete"
  }

  metric {
    category = "Transaction"
  }
}

# ---------------------------------------------------------------------------
# Private endpoints (optional)
# ---------------------------------------------------------------------------

resource "azurerm_private_endpoint" "this" {
  for_each = local.private_endpoint_targets

  name                = "${var.name_prefix}-pe-${each.key}"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint_subnet_id

  private_service_connection {
    name                           = "${var.name_prefix}-psc-${each.key}"
    private_connection_resource_id = each.value.resource_id
    subresource_names              = [each.value.subresource]
    is_manual_connection           = false
  }

  tags = var.tags
}
