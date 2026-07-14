output "resource_group_name" {
  description = "Name of the created resource group."
  value       = azurerm_resource_group.this.name
}

output "foundry_hub_id" {
  description = "Resource ID of the AI Foundry Hub."
  value       = module.foundry.hub_id
}

output "foundry_project_id" {
  description = "Resource ID of the AI Foundry Project."
  value       = module.foundry.project_id
}

output "search_endpoint" {
  description = "HTTPS endpoint of the Azure AI Search service."
  value       = module.ai_search.search_endpoint
}

output "key_vault_uri" {
  description = "URI of the Key Vault."
  value       = module.supporting.key_vault_uri
}

output "storage_account_name" {
  description = "Name of the Storage Account."
  value       = module.supporting.storage_account_name
}

output "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics workspace."
  value       = module.supporting.log_analytics_workspace_id
}
