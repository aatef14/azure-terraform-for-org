variable "name" {
  type        = string
  description = "Name of the Virtual Machine"
}

variable "os_type" {
  type        = string
  description = "The OS type of the VM (Linux or Windows)"
  validation {
    condition     = contains(["linux", "windows"], lower(var.os_type))
    error_message = "The os_type must be either 'linux' or 'windows'."
  }
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "size" {
  type    = string
  default = "Standard_D2s_v3"
}

variable "admin_username" {
  type    = string
  default = "azureuser"
}

variable "admin_password" {
  type      = string
  sensitive = true
}

variable "subnet_id" {
  type        = string
  description = "The ID of the subnet where the VM NIC will be created"
}

variable "os_disk_storage_account_type" {
  type    = string
  default = "Premium_LRS"
}

variable "os_disk_size_gb" {
  type    = number
  default = 127
}

variable "source_image" {
  type = object({
    publisher = string
    offer     = string
    sku       = string
    version   = string
  })
}


variable "tags" {
  type    = map(string)
  default = {}
}

variable "public_ip_id" {
  type        = string
  default     = null
  description = "The ID of the Public IP to associate with the VM NIC"
}

variable "create_public_ip" {
  type        = bool
  default     = false
  description = "If true, a Public IP will be created specifically for this VM."
}




