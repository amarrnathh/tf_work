variable "name" {
  description = "Name of the Key Vault. Must be globally unique, 3 to 24 characters, letters, numbers and hyphens."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-]{1,22}[a-zA-Z0-9]$", var.name))
    error_message = "Key Vault names must be 3 to 24 characters, start with a letter, end with a letter or number, and use only letters, numbers and hyphens."
  }
}

variable "location" {
  description = "Azure region for the Key Vault."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the Key Vault in."
  type        = string
}

variable "tenant_id" {
  description = "Microsoft Entra tenant ID that the Key Vault trusts."
  type        = string
}

variable "sku_name" {
  description = "Key Vault pricing tier: standard or premium."
  type        = string
  default     = "standard"

  validation {
    condition     = contains(["standard", "premium"], var.sku_name)
    error_message = "sku_name must be standard or premium."
  }
}

variable "soft_delete_retention_days" {
  description = "Days a deleted vault or secret can still be recovered. Between 7 and 90."
  type        = number
  default     = 90

  validation {
    condition     = var.soft_delete_retention_days >= 7 && var.soft_delete_retention_days <= 90
    error_message = "soft_delete_retention_days must be between 7 and 90."
  }
}

variable "purge_protection_enabled" {
  description = "Stop anyone from permanently deleting the vault before the retention period ends. Cannot be turned off once on."
  type        = bool
  default     = true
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

variable "secrets_officer_principal_ids" {
  description = "Identities that can create and update secrets. The key is a label you choose, the value is the object ID."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags to add to the Key Vault and its secrets."
  type        = map(string)
  default     = {}
}
