variable "name" {
  type        = string
  description = "The name of the PostgreSQL Flexible Server."
}

variable "resource_group_name" {
  type        = string
  description = "The name of the resource group."
}

variable "location" {
  type        = string
  description = "The Azure region where the PostgreSQL Flexible Server should be created."
}

variable "server_version" {
  type        = string
  default     = "16"
  description = "The version of PostgreSQL to use. Possible values are 11, 12, 13, 14, 15 and 16."
}

variable "administrator_login" {
  type        = string
  description = "The Administrator login for the PostgreSQL Flexible Server."
}

variable "administrator_password" {
  type        = string
  sensitive   = true
  description = "The Administrator password for the PostgreSQL Flexible Server."
}

variable "sku_name" {
  type        = string
  default     = "GP_Standard_D2ds_v5"
  description = "The SKU Name for the PostgreSQL Flexible Server."
}

variable "storage_mb" {
  type        = number
  default     = 131072
  description = "The max storage allowed for the PostgreSQL Flexible Server."
}

variable "delegated_subnet_id" {
  type        = string
  default     = null
  description = "The ID of the virtual network subnet to create the PostgreSQL Flexible Server."
}

variable "private_dns_zone_id" {
  type        = string
  default     = null
  description = "The ID of the private DNS zone to create the PostgreSQL Flexible Server."
}

variable "public_network_access_enabled" {
  type        = bool
  default     = false
  description = "Whether or not public network access is allowed for this server."
}

variable "zone" {
  type        = string
  default     = "1"
  description = "Specifies the Availability Zone in which the PostgreSQL Flexible Server should be located."
}

variable "backup_retention_days" {
  type        = number
  default     = 7
  description = "The backup retention days for the PostgreSQL Flexible Server. Possible values are between 7 and 35 days."
}

variable "geo_redundant_backup_enabled" {
  type        = bool
  default     = false
  description = "Is Geo-Redundant backup enabled for the PostgreSQL Flexible Server?"
}

variable "high_availability" {
  type = object({
    mode                      = string
    standby_availability_zone = optional(string)
  })
  default     = null
  description = "High availability configuration for the PostgreSQL Flexible Server."
}

variable "maintenance_window" {
  type = object({
    day_of_week  = optional(number, 0)
    start_hour   = optional(number, 0)
    start_minute = optional(number, 0)
  })
  default     = null
  description = "Maintenance window for the PostgreSQL Flexible Server."
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "A mapping of tags to assign to the resource."
}



