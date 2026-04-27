variable "name" {
  type        = string
  description = "The name of the Redis instance."
}

variable "location" {
  type        = string
  description = "The Azure region where the Redis instance should be created."
}

variable "resource_group_name" {
  type        = string
  description = "The name of the resource group."
}

variable "sku_name" {
  type        = string
  default     = "Standard"
  description = "The SKU of Redis. Possible values are Basic, Standard and Premium."
}

variable "family" {
  type        = string
  default     = "C"
  description = "The SKU family/pricing group to use. For Basic/Standard SKU use C. For Premium SKU use P."
}

variable "capacity" {
  type        = number
  default     = 1
  description = "The size of the Redis cache to deploy. Valid values for Basic/Standard are 0-6. For Premium 1-4."
}

variable "non_ssl_port_enabled" {
  type        = bool
  default     = false
  description = "Whether the non-SSL port (6379) is enabled."
}

variable "minimum_tls_version" {
  type        = string
  default     = "1.2"
  description = "The minimum TLS version to support."
}

variable "redis_configuration" {
  type        = any
  default     = {}
  description = "A redis_configuration block as described in the documentation."
}

variable "shard_count" {
  type        = number
  default     = null
  description = "Only available for Premium SKU. The number of Shards to create on the Redis Cluster."
}

variable "replicas_per_master" {
  type        = number
  default     = null
  description = "Only available for Premium SKU. The number of Replicas to create per Master."
}

variable "public_network_access_enabled" {
  type        = bool
  default     = false
  description = "Whether public network access is allowed for this Redis Cache."
}

variable "subnet_id" {
  type        = string
  default     = null
  description = "Only available for Premium SKU. The ID of the Subnet within which the Redis Cache should be deployed."
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "A mapping of tags to assign to the resource."
}



