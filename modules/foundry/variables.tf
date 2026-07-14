variable "name_prefix" {
  description = "Prefix applied to all resource names in this module (e.g. 'aif-dev')."
  type        = string
}

variable "location" {
  description = "Azure region for the Foundry Hub and Project."
  type        = string
}

variable "resource_group_id" {
  description = "Resource ID of the target resource group (parent for AzAPI resources)."
  type        = string
}

variable "hub_friendly_name" {
  description = "Display name for the AI Foundry Hub."
  type        = string
  default     = "AI Foundry Hub"
}

variable "hub_description" {
  description = "Description for the AI Foundry Hub."
  type        = string
  default     = "Azure AI Foundry Hub provisioned via Terraform."
}

variable "project_friendly_name" {
  description = "Display name for the AI Foundry Project."
  type        = string
  default     = "AI Foundry Project"
}

variable "project_description" {
  description = "Description for the AI Foundry Project."
  type        = string
  default     = "Azure AI Foundry Project provisioned via Terraform."
}

variable "storage_account_id" {
  description = "Resource ID of the Storage Account backing the Hub."
  type        = string
}

variable "storage_blob_endpoint" {
  description = "Primary blob endpoint of the Storage Account (target for the storage connection)."
  type        = string
}

variable "key_vault_id" {
  description = "Resource ID of the Key Vault backing the Hub."
  type        = string
}

variable "application_insights_id" {
  description = "Resource ID of the Application Insights instance backing the Hub."
  type        = string
}

variable "search_service_id" {
  description = "Resource ID of the Azure AI Search service to connect."
  type        = string
}

variable "search_endpoint" {
  description = "HTTPS endpoint of the Azure AI Search service to connect."
  type        = string
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace resource ID for diagnostic settings."
  type        = string
}

variable "enable_private_endpoints" {
  description = "When true, disables public network access on the Hub."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to every resource (environment, project, managed_by, cost_center)."
  type        = map(string)
}
