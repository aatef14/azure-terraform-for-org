variable "name" {
  description = "Name of the compute instance"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "workspace_id" {
  description = "ID of the AI Foundry Hub (ML Workspace)"
  type        = string
}

variable "vm_size" {
  description = "VM size for the compute instance"
  type        = string
  default     = "Standard_DS11_v2"
}

variable "subnet_id" {
  description = "ID of the subnet for the compute instance"
  type        = string
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}
