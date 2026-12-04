variable "name" {
  description = "Name of the subnet."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group of the virtual network."
  type        = string
}

variable "virtual_network_name" {
  description = "Name of the virtual network to create the subnet in."
  type        = string
}

variable "address_prefixes" {
  description = "IP ranges for the subnet, for example [\"10.10.0.0/26\"]."
  type        = list(string)

  validation {
    condition     = length(var.address_prefixes) > 0 && alltrue([for cidr in var.address_prefixes : can(cidrhost(cidr, 0))])
    error_message = "Give at least one valid CIDR range, for example 10.10.0.0/26."
  }
}

variable "default_outbound_access_enabled" {
  description = "Allow outbound internet access without a NAT gateway or firewall. Set to false for subnets that only hold private endpoints."
  type        = bool
  default     = false
}

variable "private_endpoint_network_policies" {
  description = "Network policies for private endpoints in this subnet. One of Disabled, Enabled, NetworkSecurityGroupEnabled, RouteTableEnabled."
  type        = string
  default     = "Disabled"

  validation {
    condition     = contains(["Disabled", "Enabled", "NetworkSecurityGroupEnabled", "RouteTableEnabled"], var.private_endpoint_network_policies)
    error_message = "Use one of Disabled, Enabled, NetworkSecurityGroupEnabled or RouteTableEnabled."
  }
}

variable "delegation" {
  description = "Hand this subnet to one Azure service. Leave null for no delegation."
  type = object({
    name         = string
    service_name = string
    actions      = optional(list(string), [])
  })
  default = null
}
