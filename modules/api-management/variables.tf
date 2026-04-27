variable "name" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "publisher_name" {
  type = string
}

variable "publisher_email" {
  type = string
}

variable "sku_tier" {
  type        = string
  description = "The tier of the APIM SKU (e.g. Developer, Standard, Premium)"
  default     = "Developer"
}

variable "sku_capacity" {
  type        = number
  description = "The number of units for the APIM SKU (Scale in/out)"
  default     = 1
}

variable "virtual_network_type" {
  type        = string
  default     = "None"
  description = "The type of virtual network in which the API Management service should be placed. Possible values are None, External and Internal."
}

variable "subnet_id" {
  type        = string
  default     = null
  description = "The id of the subnet that will be used for the API Management"
}

variable "public_network_access_enabled" {
  type        = bool
  default     = true
  description = "Whether or not public network access is allowed for this API Management service"
}

variable "identity_type" {
  type        = string
  default     = "SystemAssigned"
  description = "The type of Managed Identity. Possible values are SystemAssigned, UserAssigned"
}

variable "zones" {
  type        = list(string)
  default     = null
  description = "A list of availability zones where this API Management should be deployed"
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Tags to apply to the API Management resource"
}

variable "enable_http2" {
  type        = bool
  default     = true
  description = "Enable HTTP/2 on the APIM gateway"
}


