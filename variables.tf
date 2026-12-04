# Required inputs: these have no sensible default and must be set in each environment's tfvars.

variable "project" {
  description = "Short project name used in every resource name. 2 to 8 lowercase letters and numbers, because storage account names allow nothing else."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{2,8}$", var.project))
    error_message = "project must be 2 to 8 lowercase letters and numbers."
  }
}

variable "environment" {
  description = "Environment name: dev or prod."
  type        = string

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be dev or prod."
  }
}

variable "allow_current_ip" {
  description = "Allow the public IP of the machine running Terraform through the Key Vault and Storage firewalls. Set to false to make them private endpoint only."
  type        = bool
}

variable "vnet_address_space" {
  description = "IP ranges for the VNet. Use a different range per environment so they can be peered later."
  type        = list(string)
}

variable "app_subnet_address_prefixes" {
  description = "IP range for the web app integration subnet. A /26 or larger is recommended by Microsoft."
  type        = list(string)
}

variable "private_endpoint_subnet_address_prefixes" {
  description = "IP range for the private endpoint subnet."
  type        = list(string)
}

variable "database_connection_string" {
  description = "Database connection string stored in Key Vault. This setup uses a dummy value. Ephemeral, so it is never saved in state or plan files."
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "storage_containers" {
  description = "Blob containers to create. The key is the container name, the value is the list of storage roles the web app gets on it."
  type        = map(list(string))

  validation {
    condition     = alltrue([for name in keys(var.storage_containers) : can(regex("^[a-z0-9](?:[a-z0-9]|-[a-z0-9]){2,62}$", name))])
    error_message = "Container names must be 3 to 63 characters, lowercase letters, numbers and single hyphens, starting and ending with a letter or number."
  }

  validation {
    condition = alltrue([
      for role in flatten(values(var.storage_containers)) :
      contains(["Storage Blob Data Reader", "Storage Blob Data Contributor", "Storage Blob Data Owner", "Storage Blob Delegator"], role)
    ])
    error_message = "Roles must be Storage Blob Data Reader, Storage Blob Data Contributor, Storage Blob Data Owner or Storage Blob Delegator."
  }
}

# Optional inputs: defaults suit dev. nullable = false means passing null also uses the default,
# so the environment folders can leave anything unset that their tfvars do not mention.

variable "location" {
  description = "Azure region for every resource."
  type        = string
  default     = "southindia"
  nullable    = false
}

variable "tags" {
  description = "Extra tags for every resource. project, environment and managed_by are always added."
  type        = map(string)
  default     = {}
  nullable    = false
}

variable "current_ip_lookup_url" {
  description = "Service that returns this machine's public IPv4 address as plain text."
  type        = string
  default     = "https://ipinfo.io/ip"
  nullable    = false
}

variable "dns_zone_extra_virtual_network_ids" {
  description = "Extra VNets to link to the private DNS zones, for example the VNet your build agent runs in. Key is a label, value is the VNet ID."
  type        = map(string)
  default     = {}
  nullable    = false
}

variable "app_subnet_default_outbound_access_enabled" {
  description = "Let the web app reach the internet without a NAT gateway. Needed for things like npm or pip installs during deployment."
  type        = bool
  default     = true
  nullable    = false
}

variable "app_service_plan_sku" {
  description = "App Service plan size, for example B1 for dev and P1v3 for prod."
  type        = string
  default     = "B1"
  nullable    = false
}

variable "app_service_plan_worker_count" {
  description = "Number of App Service plan instances."
  type        = number
  default     = 1
  nullable    = false
}

variable "web_app_application_stack" {
  description = "Runtime for the web app. Set exactly one of node_version, python_version or dotnet_version."
  type = object({
    node_version   = optional(string)
    python_version = optional(string)
    dotnet_version = optional(string)
  })
  default = {
    node_version = "22-lts"
  }
  nullable = false
}

variable "web_app_health_check_path" {
  description = "Health check path for the web app, for example /health. Null turns it off."
  type        = string
  default     = null
}

variable "rbac_propagation_wait" {
  description = "How long to wait after creating role assignments before using them. New roles can take a few minutes to start working."
  type        = string
  default     = "120s"
  nullable    = false
}

variable "key_vault_sku_name" {
  description = "Key Vault pricing tier: standard or premium."
  type        = string
  default     = "standard"
  nullable    = false
}

variable "key_vault_purge_protection_enabled" {
  description = "Block permanent deletion of the vault during the retention period. Cannot be turned off once on. Off by default so non-prod vaults can be recreated quickly."
  type        = bool
  default     = false
  nullable    = false
}

variable "key_vault_soft_delete_retention_days" {
  description = "Days a deleted vault or secret can be recovered. Between 7 and 90."
  type        = number
  default     = 7
  nullable    = false
}

variable "database_connection_string_version" {
  description = "Bump this by 1 whenever database_connection_string changes, so the new value is written to Key Vault."
  type        = number
  default     = 1
  nullable    = false
}

variable "storage_replication_type" {
  description = "Storage replication: LRS, ZRS, GRS, RAGRS, GZRS or RAGZRS."
  type        = string
  default     = "LRS"
  nullable    = false
}

variable "storage_soft_delete_retention_days" {
  description = "Days deleted files and containers can be recovered."
  type        = number
  default     = 7
  nullable    = false
}

variable "storage_static_website" {
  description = "Static website settings. Set enabled = false to turn static website hosting off."
  type = object({
    enabled            = optional(bool, true)
    index_document     = optional(string, "index.html")
    error_404_document = optional(string, "404.html")
  })
  default  = {}
  nullable = false
}
