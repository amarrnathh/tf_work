subscription_id = "00000000-0000-0000-0000-000000000000" # redacted
project         = "task"
environment     = "dev"
location        = "southindia"

tags = {
  owner = "platform-team"
}

address_space = "10.10.0.0/24"
subnet_prefix = "10.10.0.0/26"

app_service_plan_sku          = "B1"
app_service_plan_worker_count = 1
storage_replication_type      = "LRS"

# Dummy value. Use TF_VAR_database_connection_string for a real one.
database_connection_string         = "Server=tcp:sql-dev.database.windows.net,1433;Database=appdb;User ID=appuser;Password=REDACTED;"
database_connection_string_version = 1
