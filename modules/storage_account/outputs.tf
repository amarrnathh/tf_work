output "id" {
  description = "ID of the storage account."
  value       = azurerm_storage_account.this.id
}

output "name" {
  description = "Name of the storage account."
  value       = azurerm_storage_account.this.name
}

output "primary_blob_endpoint" {
  description = "Blob endpoint URL. Resolves to the private endpoint IP from inside the VNet."
  value       = azurerm_storage_account.this.primary_blob_endpoint
}

output "primary_web_endpoint" {
  description = "Static website URL (works once static website hosting is turned on). Resolves to the private endpoint IP from inside the VNet."
  value       = azurerm_storage_account.this.primary_web_endpoint
}

output "container_ids" {
  description = "Container resource IDs, keyed by container name. Use these as role assignment scopes."
  value       = { for name, container in azurerm_storage_container.this : name => container.id }
}
