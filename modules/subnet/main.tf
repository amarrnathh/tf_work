resource "azurerm_subnet" "this" {
  name                              = var.name
  resource_group_name               = var.resource_group_name
  virtual_network_name              = var.virtual_network_name
  address_prefixes                  = var.address_prefixes
  default_outbound_access_enabled   = var.default_outbound_access_enabled
  private_endpoint_network_policies = var.private_endpoint_network_policies

  # App Service VNet integration only works on a subnet delegated to Microsoft.Web/serverFarms.
  dynamic "delegation" {
    for_each = var.delegation == null ? [] : [var.delegation]

    content {
      name = delegation.value.name

      service_delegation {
        name    = delegation.value.service_name
        actions = delegation.value.actions
      }
    }
  }
}
