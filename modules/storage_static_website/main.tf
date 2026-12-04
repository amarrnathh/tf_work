# This call goes straight to the storage account, not through Azure Resource Manager.
# With public access off, run it only after the blob private endpoint and its DNS record exist.
resource "azurerm_storage_account_static_website" "this" {
  storage_account_id = var.storage_account_id
  index_document     = var.index_document
  error_404_document = var.error_404_document
}
