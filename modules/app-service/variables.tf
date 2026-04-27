variable "app_service_plan_name" {
  type = string
}

variable "instance_name" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "sku_name" {
  type = string
}

variable "docker_image_name" {
  type = string
}

variable "zone_balancing_enabled" {
  type = bool
}

variable "subnet_id" {
  description = "The ID of the subnet for VNet integration"
  type        = string
  default     = null
}

variable "instance_count" {
  type = number
  default = 1
}

variable "app_settings" {
  type        = map(string)
  description = "A map of app settings for the Web App"
  default     = {}
}

variable "tags" {
  type = map(string)
  default = {}
}



