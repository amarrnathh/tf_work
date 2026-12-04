variable "name" {
  description = "Name of the App Service plan."
  type        = string
}

variable "location" {
  description = "Azure region for the plan."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the plan in."
  type        = string
}

variable "sku_name" {
  description = "Plan size, for example B1, S1 or P1v3. Basic (B1) or higher is needed for VNet integration and private endpoints."
  type        = string
  default     = "B1"

  validation {
    condition     = !contains(["F1", "D1"], var.sku_name)
    error_message = "Free (F1) and Shared (D1) plans do not support VNet integration or private endpoints. Use B1 or higher."
  }
}

variable "worker_count" {
  description = "Number of instances to run."
  type        = number
  default     = 1

  validation {
    condition     = var.worker_count >= 1
    error_message = "worker_count must be 1 or more."
  }
}

variable "zone_balancing_enabled" {
  description = "Spread instances across availability zones. Needs a Premium SKU, a region with zones, and at least 2 workers."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags to add to the plan."
  type        = map(string)
  default     = {}
}
