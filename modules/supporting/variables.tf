variable "name_prefix" {
  description = "Prefix applied to all resource names in this module (e.g. 'aif-dev')."
  type        = string
}

variable "location" {
  description = "Azure region for all resources."
  type        = string
}

variable "resource_group_name" {
  description = "Name of an existing resource group to deploy into."
  type        = string
}

variable "tenant_id" {
  description = "Azure AD tenant ID used for the Key Vault."
  type        = string
}

variable "log_retention_in_days" {
  description = "Retention period for the Log Analytics workspace."
  type        = number
  default     = 30
}

variable "storage_replication_type" {
  description = "Replication strategy for the Storage Account (LRS, ZRS, GRS, ...)."
  type        = string
  default     = "LRS"

  validation {
    condition     = contains(["LRS", "ZRS", "GRS", "RAGRS", "GZRS", "RAGZRS"], var.storage_replication_type)
    error_message = "storage_replication_type must be one of LRS, ZRS, GRS, RAGRS, GZRS, RAGZRS."
  }
}

variable "enable_private_endpoints" {
  description = "When true, disables public network access and provisions private endpoints for Key Vault and Storage."
  type        = bool
  default     = false
}

variable "private_endpoint_subnet_id" {
  description = "Subnet resource ID for private endpoints. Required when enable_private_endpoints is true."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to every resource (environment, project, managed_by, cost_center)."
  type        = map(string)
}
