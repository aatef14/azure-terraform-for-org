variable "name" {
  description = "Name of the connection"
}

variable "hub_id" {
  description = "ID of the AI Foundry Hub (Workspace)"
}

variable "category" {
  description = "Category of the connection (AIServices, AzureOpenAI, CognitiveSearch, etc.)"
}

variable "target" {
  description = "The target resource ID or endpoint"
}

variable "auth_type" {
  description = "Authentication type (ApiKey, AAD, etc.)"
  default     = "ApiKey"
}

variable "credentials" {
  description = "Credentials for the connection"
  type        = any
  sensitive   = true
}

variable "is_shared" {
  description = "Whether the connection is shared with all users in the workspace"
  default     = true
}

variable "metadata" {
  description = "Additional metadata for the connection"
  type        = any
  default     = {}
}

variable "tags" {
  description = "Tags to apply to the resource"
  type        = map(string)
  default     = {}
}
