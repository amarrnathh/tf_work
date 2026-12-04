# Deploys the whole platform for prod. Values come from prod.tfvars; anything not set there
# uses the default in the shared platform code at the repo root.
module "platform" {
  source = "../.."

  environment                                = var.environment
  allow_current_ip                           = var.allow_current_ip
  vnet_address_space                         = var.vnet_address_space
  app_subnet_address_prefixes                = var.app_subnet_address_prefixes
  private_endpoint_subnet_address_prefixes   = var.private_endpoint_subnet_address_prefixes
  database_connection_string                 = var.database_connection_string
  project                                    = var.project
  location                                   = var.location
  tags                                       = var.tags
  current_ip_lookup_url                      = var.current_ip_lookup_url
  dns_zone_extra_virtual_network_ids         = var.dns_zone_extra_virtual_network_ids
  app_subnet_default_outbound_access_enabled = var.app_subnet_default_outbound_access_enabled
  app_service_plan_sku                       = var.app_service_plan_sku
  app_service_plan_worker_count              = var.app_service_plan_worker_count
  web_app_application_stack                  = var.web_app_application_stack
  web_app_health_check_path                  = var.web_app_health_check_path
  rbac_propagation_wait                      = var.rbac_propagation_wait
  key_vault_sku_name                         = var.key_vault_sku_name
  key_vault_purge_protection_enabled         = var.key_vault_purge_protection_enabled
  key_vault_soft_delete_retention_days       = var.key_vault_soft_delete_retention_days
  database_connection_string_version         = var.database_connection_string_version
  storage_replication_type                   = var.storage_replication_type
  storage_soft_delete_retention_days         = var.storage_soft_delete_retention_days
  storage_static_website                     = var.storage_static_website
  storage_containers                         = var.storage_containers
}
