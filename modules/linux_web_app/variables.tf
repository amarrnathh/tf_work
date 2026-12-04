variable "name" {
  description = "Name of the web app. Must be globally unique because it becomes <name>.azurewebsites.net."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9][a-zA-Z0-9-]{0,58}[a-zA-Z0-9]$", var.name))
    error_message = "Web app names must be 2 to 60 characters, letters, numbers and hyphens, and cannot start or end with a hyphen."
  }
}

variable "location" {
  description = "Azure region for the web app. Must match the App Service plan."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the web app in."
  type        = string
}

variable "service_plan_id" {
  description = "ID of the Linux App Service plan to run on."
  type        = string
}

variable "integration_subnet_id" {
  description = "Subnet for outbound VNet integration. Must be delegated to Microsoft.Web/serverFarms."
  type        = string
}

variable "user_assigned_identity_id" {
  description = "Resource ID of the user-assigned managed identity the app logs in with. Also used for Key Vault references."
  type        = string
}

variable "always_on" {
  description = "Keep the app loaded even when idle. Avoids slow first requests."
  type        = bool
  default     = true
}

variable "health_check_path" {
  description = "Path App Service calls to check the app is healthy, for example /health. Leave null to turn off."
  type        = string
  default     = null
}

variable "application_stack" {
  description = "Language runtime for the app. Set exactly one of node_version, python_version or dotnet_version."
  type = object({
    node_version   = optional(string)
    python_version = optional(string)
    dotnet_version = optional(string)
  })
  default = {
    node_version = "22-lts"
  }

  validation {
    condition     = length(compact([var.application_stack.node_version, var.application_stack.python_version, var.application_stack.dotnet_version])) == 1
    error_message = "Set exactly one of node_version, python_version or dotnet_version."
  }
}

variable "app_settings" {
  description = "App settings (environment variables). Use @Microsoft.KeyVault(SecretUri=...) values to pull secrets from Key Vault."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags to add to the web app."
  type        = map(string)
  default     = {}
}
