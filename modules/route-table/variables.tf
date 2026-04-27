variable "rt_name" {
  description = "Name of the Route Table"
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

variable "bgp_route_propagation_enabled" {
  description = "Whether to enable BGP route propagation"
  type        = bool
  default     = true
}

variable "routes" {
  description = "Map of routes where the key is the route name"
  type = map(object({
    address_prefix         = string
    next_hop_type          = string
    next_hop_in_ip_address = optional(string)
  }))
  default = {}
}

variable "subnet_ids" {
  description = "Map of subnet keys to subnet IDs to associate with this Route Table"
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags for the Route Table"
  type        = map(string)
  default     = {}
}
