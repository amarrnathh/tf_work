# Only values that are required or differ from the defaults in the root variables.tf.

# Dummy value. Replace with the real dev subscription ID before running plan.
subscription_id = "00000000-0000-0000-0000-000000000000"

project     = "tfwork"
environment = "dev"

# Allow this machine's public IP through the Key Vault and Storage firewalls.
# Set to false to make them private endpoint only.
allow_current_ip = true

tags = {
  owner       = "platform-team"
  cost_center = "dev"
}

vnet_address_space                       = ["10.10.0.0/24"]
app_subnet_address_prefixes              = ["10.10.0.0/26"]
private_endpoint_subnet_address_prefixes = ["10.10.0.64/27"]

# Container name = the web app's roles on it.
storage_containers = {
  assets = ["Storage Blob Data Reader"]
  logs   = ["Storage Blob Data Contributor", "Storage Blob Delegator"]
}

# Dummy value so dev runs as-is. For a real secret, delete this line and export
# TF_VAR_database_connection_string instead (a value here would override it).
database_connection_string = "Server=tcp:sql-dummy-dev.database.windows.net,1433;Database=appdb;User ID=appuser;Password=REPLACE_ME;Encrypt=True;"
