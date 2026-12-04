output "resource_group_name" {
  description = "Name of the resource group."
  value       = module.resource_group.name
}

output "machine_ip_addresses" {
  description = "Public IPs currently allowed through the Key Vault and Storage firewalls."
  value       = local.machine_ip_addresses
}

output "virtual_network_id" {
  description = "ID of the virtual network."
  value       = module.virtual_network.id
}

output "key_vault_name" {
  description = "Name of the Key Vault."
  value       = module.key_vault.name
}

output "key_vault_uri" {
  description = "URI of the Key Vault. Resolves to a private IP from inside the VNet."
  value       = module.key_vault.vault_uri
}

output "web_app_name" {
  description = "Name of the web app."
  value       = module.linux_web_app.name
}

output "web_app_hostname" {
  description = "Hostname of the web app. Only reachable from inside the VNet."
  value       = module.linux_web_app.default_hostname
}

output "web_app_identity_principal_id" {
  description = "Object ID of the web app's user-assigned managed identity."
  value       = module.web_app_identity.principal_id
}

output "web_app_identity_client_id" {
  description = "Client ID of the web app's user-assigned managed identity."
  value       = module.web_app_identity.client_id
}

output "storage_account_name" {
  description = "Name of the storage account."
  value       = module.storage_account.name
}

output "storage_static_website_url" {
  description = "Static website URL, or null when the static website is off. Only reachable from inside the VNet."
  value       = var.storage_static_website.enabled ? module.storage_account.primary_web_endpoint : null
}

output "storage_container_ids" {
  description = "Blob container IDs, keyed by container name."
  value       = { for name, container in azurerm_storage_container.storage : name => container.id }
}

output "private_endpoint_ips" {
  description = "Private IP of each private endpoint."
  value = merge(
    { for key, endpoint in module.private_endpoint : key => endpoint.private_ip_address },
    { web_app = module.web_app_private_endpoint.private_ip_address },
  )
}
