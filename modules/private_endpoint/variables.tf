variable "name" {
  description = "Name of the private endpoint."
  type        = string
}

variable "location" {
  description = "Azure region. Must match the subnet's VNet region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the private endpoint in."
  type        = string
}

variable "subnet_id" {
  description = "Subnet that gets the private IP."
  type        = string
}

variable "target_resource_id" {
  description = "ID of the resource to connect to privately, for example a Key Vault ID."
  type        = string
}

variable "subresource_name" {
  description = "Which part of the target to connect to, for example vault, blob, web or sites."
  type        = string
}

variable "private_dns_zone_ids" {
  description = "Private DNS zones to register the endpoint's IP in."
  type        = list(string)
}

variable "tags" {
  description = "Tags to add to the private endpoint."
  type        = map(string)
  default     = {}
}
