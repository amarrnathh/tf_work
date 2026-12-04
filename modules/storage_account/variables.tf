variable "name" {
  description = "Name of the storage account. Must be globally unique, 3 to 24 lowercase letters and numbers."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.name))
    error_message = "Storage account names must be 3 to 24 characters, lowercase letters and numbers only."
  }
}

variable "location" {
  description = "Azure region for the storage account."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the storage account in."
  type        = string
}

variable "allowed_ip_addresses" {
  description = "Public IPv4 addresses allowed through the firewall, for example the machine running Terraform. Empty list means private endpoint access only."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for ip in var.allowed_ip_addresses : can(regex("^(\\d{1,3}\\.){3}\\d{1,3}$", ip))])
    error_message = "Give plain IPv4 addresses without a prefix, for example 203.0.113.10."
  }
}

variable "replication_type" {
  description = "How many copies Azure keeps and where: LRS, ZRS, GRS, RAGRS, GZRS or RAGZRS."
  type        = string
  default     = "LRS"

  validation {
    condition     = contains(["LRS", "ZRS", "GRS", "RAGRS", "GZRS", "RAGZRS"], var.replication_type)
    error_message = "replication_type must be one of LRS, ZRS, GRS, RAGRS, GZRS or RAGZRS."
  }
}

variable "blob_versioning_enabled" {
  description = "Keep older versions of a file when it is overwritten."
  type        = bool
  default     = true
}

variable "blob_soft_delete_retention_days" {
  description = "Days a deleted file can still be recovered. Between 1 and 365."
  type        = number
  default     = 7

  validation {
    condition     = var.blob_soft_delete_retention_days >= 1 && var.blob_soft_delete_retention_days <= 365
    error_message = "blob_soft_delete_retention_days must be between 1 and 365."
  }
}

variable "container_soft_delete_retention_days" {
  description = "Days a deleted container can still be recovered. Between 1 and 365."
  type        = number
  default     = 7

  validation {
    condition     = var.container_soft_delete_retention_days >= 1 && var.container_soft_delete_retention_days <= 365
    error_message = "container_soft_delete_retention_days must be between 1 and 365."
  }
}

variable "containers" {
  description = "Private blob containers to create. The key is the container name (3 to 63 lowercase letters, numbers and hyphens)."
  type = map(object({
    metadata = optional(map(string), {})
  }))
  default = {}

  validation {
    condition     = alltrue([for name in keys(var.containers) : can(regex("^[a-z0-9](?:[a-z0-9]|-[a-z0-9]){2,62}$", name))])
    error_message = "Container names must be 3 to 63 characters, lowercase letters, numbers and single hyphens, starting and ending with a letter or number."
  }
}

variable "tags" {
  description = "Tags to add to the storage account."
  type        = map(string)
  default     = {}
}
