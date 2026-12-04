variable "name" {
  description = "Name of the resource group."
  type        = string

  validation {
    condition     = length(var.name) >= 1 && length(var.name) <= 90
    error_message = "The resource group name must be between 1 and 90 characters."
  }
}

variable "location" {
  description = "Azure region for the resource group, for example southindia."
  type        = string
}

variable "tags" {
  description = "Tags to add to the resource group."
  type        = map(string)
  default     = {}
}
