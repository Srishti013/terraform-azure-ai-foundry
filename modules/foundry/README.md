# Module: `foundry`

Provisions the Azure AI Foundry Hub and Project, plus their connections to AI Search and Storage.

## Purpose

The heart of the platform. Foundry's Hub and Project resources are modelled as `Microsoft.MachineLearningServices/workspaces` differentiated by `kind`, and the Foundry-specific properties aren't yet surfaced by the AzureRM provider — so this module uses **AzAPI**. Both the Hub and Project get system-assigned managed identities, and the Hub is wired to Search and Storage with Entra ID (key-less) connections.

## Usage

```hcl
module "foundry" {
  source = "../../modules/foundry"

  name_prefix       = "aif-dev"
  location          = "eastus2"
  resource_group_id = azurerm_resource_group.this.id

  storage_account_id      = module.supporting.storage_account_id
  storage_blob_endpoint   = "https://${module.supporting.storage_account_name}.blob.core.windows.net"
  key_vault_id            = module.supporting.key_vault_id
  application_insights_id = module.supporting.application_insights_id

  search_service_id = module.ai_search.search_service_id
  search_endpoint   = module.ai_search.search_endpoint

  log_analytics_workspace_id = module.supporting.log_analytics_workspace_id
  enable_private_endpoints   = false

  tags = {
    environment = "dev"
    project     = "ai-foundry"
    managed_by  = "terraform"
    cost_center = "genai-platform"
  }
}
```

## Dependency ordering

There is a deliberate two-way relationship between this module and `ai-search`, resolved at the **resource** level (no module cycle):

- The Hub identity (`hub_identity_principal_id`) is consumed by `ai-search` for its RBAC role assignment.
- The Search service ID/endpoint is consumed here for the Hub → Search connection.

Because the Hub and the Search service are each independent roots, and the connection and role assignment are leaves, Terraform builds an acyclic graph.

## Resources created

- `azapi_resource.hub` — AI Foundry Hub (`kind = "Hub"`), system-assigned identity
- `azapi_resource.project` — AI Foundry Project (`kind = "Project"`), bound to the Hub
- `azapi_resource.search_connection` — Hub → AI Search (`CognitiveSearch`, AAD auth)
- `azapi_resource.storage_connection` — Hub → Storage (`AzureBlob`, AAD auth)
- `azurerm_monitor_diagnostic_setting.hub` — Hub logs + metrics → Log Analytics

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| `name_prefix` | Prefix applied to resource names. | `string` | n/a | yes |
| `location` | Azure region. | `string` | n/a | yes |
| `resource_group_id` | Target resource group ID (AzAPI parent). | `string` | n/a | yes |
| `hub_friendly_name` | Hub display name. | `string` | `"AI Foundry Hub"` | no |
| `hub_description` | Hub description. | `string` | `"Azure AI Foundry Hub provisioned via Terraform."` | no |
| `project_friendly_name` | Project display name. | `string` | `"AI Foundry Project"` | no |
| `project_description` | Project description. | `string` | `"Azure AI Foundry Project provisioned via Terraform."` | no |
| `storage_account_id` | Storage Account resource ID. | `string` | n/a | yes |
| `storage_blob_endpoint` | Storage blob endpoint URL. | `string` | n/a | yes |
| `key_vault_id` | Key Vault resource ID. | `string` | n/a | yes |
| `application_insights_id` | Application Insights resource ID. | `string` | n/a | yes |
| `search_service_id` | AI Search service resource ID. | `string` | n/a | yes |
| `search_endpoint` | AI Search HTTPS endpoint. | `string` | n/a | yes |
| `log_analytics_workspace_id` | Log Analytics workspace ID. | `string` | n/a | yes |
| `enable_private_endpoints` | Disable public network access on the Hub. | `bool` | `false` | no |
| `tags` | Tags applied to every resource. | `map(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| `hub_id` | Hub resource ID. |
| `hub_name` | Hub name. |
| `hub_identity_principal_id` | Hub managed identity principal ID. |
| `project_id` | Project resource ID. |
| `project_name` | Project name. |
| `project_identity_principal_id` | Project managed identity principal ID. |
