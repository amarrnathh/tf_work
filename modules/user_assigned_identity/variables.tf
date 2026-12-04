variable "name" {
  description = "Name of the managed identity."
  type        = string
}

variable "location" {
  description = "Azure region for the managed identity."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the managed identity in."
  type        = string
}

variable "tags" {
  description = "Tags to add to the managed identity."
  type        = map(string)
  default     = {}
}
