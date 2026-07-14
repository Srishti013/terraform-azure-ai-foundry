# Module: `ai-search`

Provisions an Azure AI Search service and grants the Foundry managed identity RBAC access to it.

## Purpose

Foundry uses Azure AI Search as its vector/retrieval store. This module stands up a key-less Search service (Entra ID auth only), assigns the least-privilege roles Foundry needs, and streams operational logs to Log Analytics.

## Usage

```hcl
module "ai_search" {
  source = "../../modules/ai-search"

  name_prefix         = "aif-dev"
  location            = "eastus2"
  resource_group_name = azurerm_resource_group.this.name

  search_sku      = "standard"
  replica_count   = 1
  partition_count = 1

  foundry_principal_id       = module.foundry.hub_identity_principal_id
  log_analytics_workspace_id = module.supporting.log_analytics_workspace_id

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

> **Ordering note:** `foundry_principal_id` comes from the `foundry` module's hub identity, and the `foundry` module in turn consumes this module's `search_service_id`. In `examples/dev` the dependency is resolved by passing the hub identity into this module and the search ID into the Foundry connection.

## Resources created

- `azurerm_search_service` — Standard SKU by default, system-assigned identity, local auth disabled
- `azurerm_role_assignment` — `Search Index Data Contributor` for the Foundry identity
- `azurerm_role_assignment` — `Search Service Contributor` for the Foundry identity
- `azurerm_monitor_diagnostic_setting` — OperationLogs + metrics → Log Analytics
- `azurerm_private_endpoint` — only when `enable_private_endpoints = true`

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| `name_prefix` | Prefix applied to resource names. | `string` | n/a | yes |
| `location` | Azure region. | `string` | n/a | yes |
| `resource_group_name` | Existing resource group name. | `string` | n/a | yes |
| `search_sku` | Search service SKU. | `string` | `"standard"` | no |
| `replica_count` | Number of replicas. | `number` | `1` | no |
| `partition_count` | Number of partitions. | `number` | `1` | no |
| `foundry_principal_id` | Foundry managed identity principal ID. | `string` | n/a | yes |
| `log_analytics_workspace_id` | Log Analytics workspace ID. | `string` | n/a | yes |
| `enable_private_endpoints` | Disable public access + add private endpoint. | `bool` | `false` | no |
| `private_endpoint_subnet_id` | Subnet ID for private endpoint. | `string` | `null` | no |
| `tags` | Tags applied to every resource. | `map(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| `search_service_id` | Search service resource ID. |
| `search_service_name` | Search service name. |
| `search_endpoint` | HTTPS endpoint of the search service. |
| `search_identity_principal_id` | Principal ID of the search service identity. |
