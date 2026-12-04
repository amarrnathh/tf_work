data "azurerm_client_config" "current" {}
resource "azurerm_key_vault" "main" {
  name                       = "${var.prefix}-${var.env}-kv"
  location                   = var.location
  resource_group_name        = var.resource_group_name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true
  purge_protection_enabled   = var.purge_protection_enabled
  network_acls {
    default_action             = "Deny"
    bypass                     = "AzureServices"
    ip_rules                   = [var.allowed_ip]
    virtual_network_subnet_ids = [var.subnet_id]
  }
  tags = var.tags
}
