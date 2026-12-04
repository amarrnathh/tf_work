variable "name" {
  description = "DNS zone name, for example privatelink.vaultcore.azure.net."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the DNS zone in."
  type        = string
}

variable "virtual_network_ids" {
  description = "VNets to link to this zone. The key is a short label used in the link name, the value is the VNet ID."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags to add to the DNS zone and its links."
  type        = map(string)
  default     = {}
}
