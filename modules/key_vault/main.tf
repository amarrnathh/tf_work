resource "azurerm_key_vault" "this" {
  name                       = var.name
  location                   = var.location
  resource_group_name        = var.resource_group_name
  tenant_id                  = var.tenant_id
  sku_name                   = var.sku_name
  rbac_authorization_enabled = true
  soft_delete_retention_days = var.soft_delete_retention_days
  purge_protection_enabled   = var.purge_protection_enabled
  # Public access is only switched on when IPs are allowed. Everything else is still denied.
  public_network_access_enabled = length(var.allowed_ip_addresses) > 0

  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
    ip_rules       = [for ip in var.allowed_ip_addresses : "${ip}/32"]
  }

  tags = var.tags
}

# Lets the machine running Terraform write secrets. Secrets are created in the root and wait for this role.
resource "azurerm_role_assignment" "secrets_officer" {
  for_each = var.secrets_officer_principal_ids

  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = each.value
}
