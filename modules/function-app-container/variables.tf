variable "func_plan_name" {
  type = string
}

variable "func_os_type" {
  type = string
}

variable "func_sku" {
  type = string
}

variable "func_zone_balancing" {
  type = bool
}

variable "instance_name" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "func_storage_account_name" {
  type = string
}

variable "func_storage_account_access_key" {
  type      = string
  sensitive = true
}

variable "func_storage_account_connection_string" {
  type      = string
  sensitive = true
}

variable "func_storage_account_id" {
  type = string
}

variable "func_image_name" {
  type    = string
  default = "mcr.microsoft.com/azure-functions/python"
}

variable "func_image_tag" {
  type    = string
  default = "4-python3.11"
}

variable "func_registry_url" {
  type    = string
  default = "https://mcr.microsoft.com"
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



