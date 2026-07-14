output "hub_id" {
  description = "Resource ID of the AI Foundry Hub."
  value       = azapi_resource.hub.id
}

output "hub_name" {
  description = "Name of the AI Foundry Hub."
  value       = azapi_resource.hub.name
}

output "hub_identity_principal_id" {
  description = "Principal ID of the Hub's system-assigned managed identity. Grant this access to dependent services (e.g. AI Search)."
  value       = azapi_resource.hub.output.identity.principalId
}

output "project_id" {
  description = "Resource ID of the AI Foundry Project."
  value       = azapi_resource.project.id
}

output "project_name" {
  description = "Name of the AI Foundry Project."
  value       = azapi_resource.project.name
}

output "project_identity_principal_id" {
  description = "Principal ID of the Project's system-assigned managed identity."
  value       = azapi_resource.project.output.identity.principalId
}
