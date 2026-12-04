output "id" {
  description = "Resource ID of the managed identity. Attach it to resources with this."
  value       = azurerm_user_assigned_identity.this.id
}

output "principal_id" {
  description = "Object ID of the managed identity. Use it in role assignments."
  value       = azurerm_user_assigned_identity.this.principal_id
}

output "client_id" {
  description = "Client ID of the managed identity. Apps pass this to Azure SDKs to pick this identity."
  value       = azurerm_user_assigned_identity.this.client_id
}
