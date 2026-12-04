output "id" {
  description = "ID of the private DNS zone."
  value       = azurerm_private_dns_zone.this.id
}

output "name" {
  description = "Name of the private DNS zone."
  value       = azurerm_private_dns_zone.this.name
}

output "virtual_network_link_ids" {
  description = "IDs of the VNet links, keyed by the label you passed in."
  value       = { for key, link in azurerm_private_dns_zone_virtual_network_link.this : key => link.id }
}
