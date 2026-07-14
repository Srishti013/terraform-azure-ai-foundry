# Module: `supporting`

Provisions the shared platform dependencies that Azure AI Foundry relies on: secrets, state, and observability.

## Purpose

A single module for the "boring but critical" foundation — Key Vault, Storage, Log Analytics, and Application Insights — so the Foundry and AI Search modules can stay focused on their own concerns. Everything here is RBAC-first, key-less, and wired into diagnostics by default.

## Usage

```hcl
module "supporting" {
  source = "../../modules/supporting"

  name_prefix         = "aif-dev"
  location            = "eastus2"
  resource_group_name = azurerm_resource_group.this.name
  tenant_id           = data.azurerm_client_config.current.tenant_id

  log_retention_in_days    = 30
  storage_replication_type = "LRS"

  enable_private_endpoints   = false
  private_endpoint_subnet_id = null

  tags = {
    environment = "dev"
    project     = "ai-foundry"
    managed_by  = "terraform"
    cost_center = "genai-platform"
  }
}
```

## Resources created

- `azurerm_log_analytics_workspace` — PerGB2018, configurable retention (30-day default)
- `azurerm_application_insights` — web type, linked to the workspace
- `azurerm_key_vault` — RBAC authorization mode, purge protection on
- `azurerm_storage_account` — StorageV2, blob versioning on, HNS off, shared keys disabled
- `azurerm_monitor_diagnostic_setting` — Key Vault and Storage blob logs → Log Analytics
- `azurerm_private_endpoint` — Key Vault + Storage (only when `enable_private_endpoints = true`)

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| `name_prefix` | Prefix applied to all resource names. | `string` | n/a | yes |
| `location` | Azure region. | `string` | n/a | yes |
| `resource_group_name` | Existing resource group name. | `string` | n/a | yes |
| `tenant_id` | Azure AD tenant ID for the Key Vault. | `string` | n/a | yes |
| `log_retention_in_days` | Log Analytics retention. | `number` | `30` | no |
| `storage_replication_type` | Storage replication (LRS/ZRS/GRS/...). | `string` | `"LRS"` | no |
| `enable_private_endpoints` | Disable public access and provision private endpoints. | `bool` | `false` | no |
| `private_endpoint_subnet_id` | Subnet ID for private endpoints. | `string` | `null` | no |
| `tags` | Tags applied to every resource. | `map(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| `log_analytics_workspace_id` | Log Analytics workspace resource ID. |
| `application_insights_id` | Application Insights resource ID. |
| `application_insights_connection_string` | App Insights connection string (sensitive). |
| `key_vault_id` | Key Vault resource ID. |
| `key_vault_uri` | Key Vault URI. |
| `storage_account_id` | Storage Account resource ID. |
| `storage_account_name` | Storage Account name. |
