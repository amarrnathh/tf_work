output "id" {
  description = "ID of the web app."
  value       = azurerm_linux_web_app.this.id
}

output "name" {
  description = "Name of the web app."
  value       = azurerm_linux_web_app.this.name
}

output "default_hostname" {
  description = "Hostname of the web app. Resolves to the private endpoint IP from inside the VNet."
  value       = azurerm_linux_web_app.this.default_hostname
}
