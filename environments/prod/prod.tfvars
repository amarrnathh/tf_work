# Only values that are required or differ from the defaults in the root variables.tf.

# Dummy value. Replace with the real prod subscription ID before running plan.
subscription_id = "00000000-0000-0000-0000-000000000000"

project     = "tfwork"
environment = "prod"

# Allow this machine's public IP through the Key Vault and Storage firewalls.
# Set to false to make them private endpoint only.
allow_current_ip = true

tags = {
  owner       = "platform-team"
  cost_center = "prod"
}

# Different range from dev so the two VNets can be peered later without overlap.
vnet_address_space                       = ["10.20.0.0/24"]
app_subnet_address_prefixes              = ["10.20.0.0/26"]
private_endpoint_subnet_address_prefixes = ["10.20.0.64/27"]

# Container name = the web app's roles on it.
storage_containers = {
  assets = ["Storage Blob Data Reader"]
  logs   = ["Storage Blob Data Contributor", "Storage Blob Delegator"]
}

app_service_plan_sku          = "P1v3"
app_service_plan_worker_count = 2
web_app_health_check_path     = "/health"

# Prod vault cannot be permanently deleted, and deleted secrets stay recoverable for 90 days.
key_vault_purge_protection_enabled   = true
key_vault_soft_delete_retention_days = 90

storage_replication_type           = "GRS"
storage_soft_delete_retention_days = 30

# database_connection_string is not set here on purpose. Pass it from the shell with
# TF_VAR_database_connection_string so the secret never lands in git. See README.md in this folder.
