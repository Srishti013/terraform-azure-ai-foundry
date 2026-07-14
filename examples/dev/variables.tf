variable "subscription_id" {
  description = "Azure subscription ID to deploy into."
  type        = string
}

variable "project_name" {
  description = "Short project identifier used in resource names and tags."
  type        = string
  default     = "aifoundry"
}

variable "environment" {
  description = "Deployment environment (dev, test, prod). Used in names and tags."
  type        = string
  default     = "dev"
}

variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "eastus2"
}

variable "cost_center" {
  description = "Cost center tag value for chargeback."
  type        = string
  default     = "genai-platform"
}

variable "log_retention_in_days" {
  description = "Log Analytics retention period."
  type        = number
  default     = 30
}

variable "storage_replication_type" {
  description = "Storage Account replication strategy."
  type        = string
  default     = "LRS"
}

variable "search_sku" {
  description = "Azure AI Search SKU."
  type        = string
  default     = "standard"
}

variable "search_replica_count" {
  description = "Number of AI Search replicas."
  type        = number
  default     = 1
}

variable "search_partition_count" {
  description = "Number of AI Search partitions."
  type        = number
  default     = 1
}

variable "enable_private_endpoints" {
  description = "Deploy in private-endpoint mode (disables public access). Requires private_endpoint_subnet_id."
  type        = bool
  default     = false
}

variable "private_endpoint_subnet_id" {
  description = "Subnet resource ID for private endpoints. Required when enable_private_endpoints is true."
  type        = string
  default     = null
}
