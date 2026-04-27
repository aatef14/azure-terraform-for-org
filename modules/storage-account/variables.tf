variable "name" {
  description = "Storage account name"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}
variable "account_tier" {
  type        = string
  description = "Storage account tier"
}

variable "account_replication_type" {
  type        = string
  description = "Replication type"
}

variable "account_kind" {
  type        = string
  description = "Storage account kind"
}

variable "tags" {
  type = map(string)
  default = {}
}

variable "containers" {
  description = "A map of containers to create"
  type = map(object({
    container_name        = string
    container_access_type = optional(string, "private")
  }))
  default = {}
}

variable "public_network_access_enabled" {
  description = "Whether or not public network access is allowed for the storage account."
  type        = bool
  default     = false
}

variable "cors_rules" {
  description = "A list of CORS rules to apply to the blob properties."
  type = list(object({
    allowed_headers    = list(string)
    allowed_methods    = list(string)
    allowed_origins    = list(string)
    exposed_headers    = list(string)
    max_age_in_seconds = number
  }))
  default = []
}
variable "file_shares" {
  description = "A map of file shares to create"
  type = map(object({
    share_name = string
    quota      = optional(number, 5120)
  }))
  default = {}
}



