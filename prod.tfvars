subscription_id = "00000000-0000-0000-0000-000000000000" # redacted
project         = "task"
environment     = "prod"
location        = "southindia"

tags = {
  owner = "platform-team"
}

address_space = "10.20.0.0/24"
subnet_prefix = "10.20.0.0/26"

app_service_plan_sku          = "P1v3"
app_service_plan_worker_count = 2
storage_replication_type      = "GRS"

# Not set here. Pass it with: export TF_VAR_database_connection_string='...'
database_connection_string_version = 1
