resource "azurerm_virtual_network" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.address_space

  # Empty means Azure DNS, which is what resolves the private DNS zones.
  dns_servers = var.dns_servers

  tags = var.tags
}
