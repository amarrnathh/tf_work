variable "name" {
  description = "Name of the virtual network."
  type        = string
}

variable "location" {
  description = "Azure region for the virtual network."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the virtual network in."
  type        = string
}

variable "address_space" {
  description = "IP ranges for the virtual network, for example [\"10.10.0.0/24\"]."
  type        = list(string)

  validation {
    condition     = length(var.address_space) > 0 && alltrue([for cidr in var.address_space : can(cidrhost(cidr, 0))])
    error_message = "Give at least one valid CIDR range, for example 10.10.0.0/24."
  }
}

variable "dns_servers" {
  description = "Custom DNS servers. Leave empty to use Azure DNS."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags to add to the virtual network."
  type        = map(string)
  default     = {}
}
