variable "nsg_name" {
  description = "Name of the Network Security Group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "security_rules" {
  description = "Map of security rules where the key is the rule name"
  type = map(object({
    priority                   = number
    direction                  = string
    access                     = string
    protocol                   = string
    source_port_range          = optional(string)
    destination_port_range     = optional(string)
    source_address_prefix      = optional(string)
    destination_address_prefix = optional(string)
  }))
  default = {}
}

variable "subnet_ids" {
  description = "Map of subnet keys to subnet IDs to associate with this NSG"
  type        = map(string)
  default     = {}
}

variable "nic_ids" {
  description = "Map of Network Interface keys to IDs to associate with this NSG"
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags for the NSG"
  type        = map(string)
  default     = {}
}
