variable "name" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "sku_name" {
  type    = string
  default = "S0"
}
variable "public_network_access_enabled" {
  type    = bool
  default = true
}
variable "tags" {
  type    = map(string)
  default = {}
}
variable "deployments" {
  type = map(object({
    model_name    = string
    model_version = string
    capacity      = optional(number, 1) # Default to 1 (usually 1K TPM) if not specified
    sku_name      = optional(string, "Standard")
  }))
  default = {}
}
