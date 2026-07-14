variable "name_prefix" {
  description = "Prefix applied to all resource names in this module (e.g. 'aif-dev')."
  type        = string
}

variable "location" {
  description = "Azure region for the search service."
  type        = string
}

variable "resource_group_name" {
  description = "Name of an existing resource group to deploy into."
  type        = string
}

variable "search_sku" {
  description = "SKU for the Azure AI Search service."
  type        = string
  default     = "standard"

  validation {
    condition     = contains(["basic", "standard", "standard2", "standard3", "storage_optimized_l1", "storage_optimized_l2"], var.search_sku)
    error_message = "search_sku must be a valid Azure AI Search SKU."
  }
}

variable "replica_count" {
  description = "Number of search replicas (query throughput / availability)."
  type        = number
  default     = 1
}

variable "partition_count" {
  description = "Number of search partitions (index size / write throughput)."
  type        = number
  default     = 1
}

variable "foundry_principal_id" {
  description = "Principal (object) ID of the Foundry managed identity to grant Search access."
  type        = string
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace resource ID for diagnostic settings."
  type        = string
}

variable "enable_private_endpoints" {
  description = "When true, disables public network access and provisions a private endpoint."
  type        = bool
  default     = false
}

variable "private_endpoint_subnet_id" {
  description = "Subnet resource ID for the private endpoint. Required when enable_private_endpoints is true."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to every resource (environment, project, managed_by, cost_center)."
  type        = map(string)
}
