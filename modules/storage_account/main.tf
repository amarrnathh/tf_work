resource "azurerm_storage_account" "this" {
  name                             = var.name
  location                         = var.location
  resource_group_name              = var.resource_group_name
  account_kind                     = "StorageV2"
  account_tier                     = "Standard"
  account_replication_type         = var.replication_type
  access_tier                      = "Hot"
  https_traffic_only_enabled       = true
  min_tls_version                  = "TLS1_2"
  allow_nested_items_to_be_public  = false
  cross_tenant_replication_enabled = false
  # Public access is only switched on when IPs are allowed. Everything else is still denied.
  public_network_access = length(var.allowed_ip_addresses) > 0 ? "Enabled" : "Disabled"

  # Microsoft Entra ID logins only: no account keys, SAS tokens or SFTP local users.
  # Terraform needs storage_use_azuread = true in the provider block because of this.
  shared_access_key_enabled       = false
  default_to_oauth_authentication = true
  local_user_enabled              = false

  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices"]

    # Storage rejects /32, so plain IPs are passed as-is.
    ip_rules = var.allowed_ip_addresses
  }

  blob_properties {
    versioning_enabled = var.blob_versioning_enabled

    delete_retention_policy {
      days = var.blob_soft_delete_retention_days
    }

    container_delete_retention_policy {
      days = var.container_soft_delete_retention_days
    }
  }

  tags = var.tags
}

# Keyed by container name, so removing one container never recreates the others.
resource "azurerm_storage_container" "this" {
  for_each = var.containers

  name                  = each.key
  storage_account_id    = azurerm_storage_account.this.id
  container_access_type = "private"
  metadata              = each.value.metadata
}
