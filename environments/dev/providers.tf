provider "azurerm" {
  subscription_id = var.subscription_id

  # Set use_managed_identity = true when running on a self-hosted agent VM inside the VNet.
  # Leave managed_identity_client_id null to use the VM's system-assigned identity.
  use_msi   = var.use_managed_identity
  client_id = var.use_managed_identity ? var.managed_identity_client_id : null

  # Required because account keys are turned off on the storage account.
  storage_use_azuread = true

  features {
    key_vault {
      # Never permanently delete a vault or secret on destroy. They stay recoverable.
      purge_soft_delete_on_destroy          = false
      purge_soft_deleted_secrets_on_destroy = false
      recover_soft_deleted_key_vaults       = true
      recover_soft_deleted_secrets          = true
    }

    resource_group {
      prevent_deletion_if_contains_resources = true
    }
  }
}
