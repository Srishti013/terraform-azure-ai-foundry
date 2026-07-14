output "search_service_id" {
  description = "Resource ID of the Azure AI Search service."
  value       = azurerm_search_service.this.id
}

output "search_service_name" {
  description = "Name of the Azure AI Search service."
  value       = azurerm_search_service.this.name
}

output "search_endpoint" {
  description = "HTTPS endpoint of the Azure AI Search service."
  value       = "https://${azurerm_search_service.this.name}.search.windows.net"
}

output "search_identity_principal_id" {
  description = "Principal ID of the search service's system-assigned managed identity."
  value       = azurerm_search_service.this.identity[0].principal_id
}
