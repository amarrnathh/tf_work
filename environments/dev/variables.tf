# Azure login settings for this environment. These stay here, not in the shared platform code.

variable "subscription_id" {
  description = "Azure subscription to deploy into. Leave null to use ARM_SUBSCRIPTION_ID or your az login default."
  type        = string
  default     = null
}

variable "use_managed_identity" {
  description = "Log Terraform in with the managed identity of the machine it runs on (for example a self-hosted agent VM). False uses az login."
  type        = bool
  default     = false
}

variable "managed_identity_client_id" {
  description = "Client ID of a user-assigned managed identity for Terraform to use. Leave null to use the machine's system-assigned identity."
  type        = string
  default     = null
}

# Required: set in the tfvars file.

variable "project" {
  description = "Short project name used in every resource name. 2 to 8 lowercase letters and numbers, because storage account names allow nothing else."
  type        = string
}

variable "environment" {
  description = "Environment name: dev or prod."
  type        = string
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

# Optional: unset values (null) use the default in the shared platform code at the repo root.

variable "location" {
  description = "Azure region for every resource. Leave unset to use the platform default."
  type        = string
  default     = null
}

variable "tags" {
  description = "Extra tags for every resource. project, environment and managed_by are always added. Leave unset to use the platform default."
  type        = map(string)
  default     = null
}

variable "current_ip_lookup_url" {
  description = "Service that returns this machine's public IPv4 address as plain text. Leave unset to use the platform default."
  type        = string
  default     = null
}

variable "dns_zone_extra_virtual_network_ids" {
  description = "Extra VNets to link to the private DNS zones, for example the VNet your build agent runs in. Key is a label, value is the VNet ID. Leave unset to use the platform default."
  type        = map(string)
  default     = null
}

variable "app_subnet_default_outbound_access_enabled" {
  description = "Let the web app reach the internet without a NAT gateway. Needed for things like npm or pip installs during deployment. Leave unset to use the platform default."
  type        = bool
  default     = null
}

variable "app_service_plan_sku" {
  description = "App Service plan size, for example B1 for dev and P1v3 for prod. Leave unset to use the platform default."
  type        = string
  default     = null
}

variable "app_service_plan_worker_count" {
  description = "Number of App Service plan instances. Leave unset to use the platform default."
  type        = number
  default     = null
}

variable "web_app_application_stack" {
  description = "Runtime for the web app. Set exactly one of node_version, python_version or dotnet_version. Leave unset to use the platform default."
  type = object({
    node_version   = optional(string)
    python_version = optional(string)
    dotnet_version = optional(string)
  })
  default = null
}

variable "web_app_health_check_path" {
  description = "Health check path for the web app, for example /health. Null turns it off. Leave unset to use the platform default."
  type        = string
  default     = null
}

variable "rbac_propagation_wait" {
  description = "How long to wait after creating role assignments before using them. New roles can take a few minutes to start working. Leave unset to use the platform default."
  type        = string
  default     = null
}

variable "key_vault_sku_name" {
  description = "Key Vault pricing tier: standard or premium. Leave unset to use the platform default."
  type        = string
  default     = null
}

variable "key_vault_purge_protection_enabled" {
  description = "Block permanent deletion of the vault during the retention period. Cannot be turned off once on. Off by default so non-prod vaults can be recreated quickly. Leave unset to use the platform default."
  type        = bool
  default     = null
}

variable "key_vault_soft_delete_retention_days" {
  description = "Days a deleted vault or secret can be recovered. Between 7 and 90. Leave unset to use the platform default."
  type        = number
  default     = null
}

variable "database_connection_string_version" {
  description = "Bump this by 1 whenever database_connection_string changes, so the new value is written to Key Vault. Leave unset to use the platform default."
  type        = number
  default     = null
}

variable "storage_replication_type" {
  description = "Storage replication: LRS, ZRS, GRS, RAGRS, GZRS or RAGZRS. Leave unset to use the platform default."
  type        = string
  default     = null
}

variable "storage_soft_delete_retention_days" {
  description = "Days deleted files and containers can be recovered. Leave unset to use the platform default."
  type        = number
  default     = null
}

variable "storage_static_website" {
  description = "Static website settings. Set enabled = false to turn static website hosting off. Leave unset to use the platform default."
  type = object({
    enabled            = optional(bool)
    index_document     = optional(string)
    error_404_document = optional(string)
  })
  default = null
}

variable "storage_containers" {
  description = "Blob containers to create. The key is the container name. web_app_role is the storage role the web app gets on that container, or null for none. Leave unset to use the platform default."
  type = map(object({
    metadata     = optional(map(string))
    web_app_role = optional(string)
  }))
  default = null
}
