output "resource_group_name" {
  description = "Name of the resource group."
  value       = module.platform.resource_group_name
}

output "machine_ip_addresses" {
  description = "Public IPs currently allowed through the Key Vault and Storage firewalls."
  value       = module.platform.machine_ip_addresses
}

output "virtual_network_id" {
  description = "ID of the virtual network."
  value       = module.platform.virtual_network_id
}

output "key_vault_name" {
  description = "Name of the Key Vault."
  value       = module.platform.key_vault_name
}

output "key_vault_uri" {
  description = "URI of the Key Vault. Resolves to a private IP from inside the VNet."
  value       = module.platform.key_vault_uri
}

output "web_app_name" {
  description = "Name of the web app."
  value       = module.platform.web_app_name
}

output "web_app_hostname" {
  description = "Hostname of the web app. Only reachable from inside the VNet."
  value       = module.platform.web_app_hostname
}

output "web_app_identity_principal_id" {
  description = "Object ID of the web app's user-assigned managed identity."
  value       = module.platform.web_app_identity_principal_id
}

output "web_app_identity_client_id" {
  description = "Client ID of the web app's user-assigned managed identity."
  value       = module.platform.web_app_identity_client_id
}

output "storage_account_name" {
  description = "Name of the storage account."
  value       = module.platform.storage_account_name
}

output "storage_static_website_url" {
  description = "Static website URL, or null when the static website is off. Only reachable from inside the VNet."
  value       = module.platform.storage_static_website_url
}

output "storage_container_ids" {
  description = "Blob container IDs, keyed by container name."
  value       = module.platform.storage_container_ids
}

output "private_endpoint_ips" {
  description = "Private IP of each private endpoint."
  value       = module.platform.private_endpoint_ips
}
