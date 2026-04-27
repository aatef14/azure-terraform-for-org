variable "instance_name" {
  description = "The name of the Logic App Standard"
  type        = string
}

variable "location" {
  description = "The Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group"
  type        = string
}

variable "app_service_plan_name" {
  description = "The name of the App Service Plan for Logic App"
  type        = string
}

variable "sku_name" {
  description = "The SKU name for the App Service Plan (WS1, WS2, WS3)"
  type        = string
  default     = "WS1"
}

variable "zone_balancing_enabled" {
  description = "Whether to enable zone balancing"
  type        = bool
  default     = false
}

variable "storage_account_name" {
  description = "The name of the external storage account used by Logic App"
  type        = string
}

variable "storage_account_access_key" {
  description = "The access key for the external storage account"
  type        = string
  sensitive   = true
}

variable "tags" {
  description = "Tags for the resources"
  type        = map(string)
  default     = {}
}

variable "subnet_id" {
  description = "The ID of the subnet for VNet integration"
  type        = string
  default     = null
}
