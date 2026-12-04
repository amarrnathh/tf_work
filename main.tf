module "resource_group" {
  source = "./modules/resource_group"

  name     = local.names.resource_group
  location = var.location
  tags     = local.tags
}

module "virtual_network" {
  source = "./modules/virtual_network"

  name                = local.names.virtual_network
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  address_space       = var.vnet_address_space
  tags                = local.tags
}

module "app_subnet" {
  source = "./modules/subnet"

  name                            = local.names.app_subnet
  resource_group_name             = module.resource_group.name
  virtual_network_name            = module.virtual_network.name
  address_prefixes                = var.app_subnet_address_prefixes
  default_outbound_access_enabled = var.app_subnet_default_outbound_access_enabled

  delegation = {
    name         = "app-service"
    service_name = "Microsoft.Web/serverFarms"
    actions      = ["Microsoft.Network/virtualNetworks/subnets/action"]
  }
}

module "endpoint_subnet" {
  source = "./modules/subnet"

  name                            = local.names.endpoint_subnet
  resource_group_name             = module.resource_group.name
  virtual_network_name            = module.virtual_network.name
  address_prefixes                = var.private_endpoint_subnet_address_prefixes
  default_outbound_access_enabled = false
}

module "private_dns_zone" {
  source   = "./modules/private_dns_zone"
  for_each = local.private_dns_zones

  name                = each.value
  resource_group_name = module.resource_group.name

  # Also links the VNet that Terraform runs from, so it can reach the private services by name.
  virtual_network_ids = merge(
    { (local.names.virtual_network) = module.virtual_network.id },
    var.dns_zone_extra_virtual_network_ids,
  )

  tags = local.tags
}

module "key_vault" {
  source = "./modules/key_vault"

  name                       = local.names.key_vault
  location                   = module.resource_group.location
  resource_group_name        = module.resource_group.name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = var.key_vault_sku_name
  purge_protection_enabled   = var.key_vault_purge_protection_enabled
  soft_delete_retention_days = var.key_vault_soft_delete_retention_days
  allowed_ip_addresses       = local.machine_ip_addresses

  # Whoever runs Terraform (a person or a managed identity) needs this to write the secret.
  secrets_officer_principal_ids = {
    machine = data.azurerm_client_config.current.object_id
  }

  tags = local.tags
}

module "storage_account" {
  source = "./modules/storage_account"

  name                                 = local.names.storage_account
  location                             = module.resource_group.location
  resource_group_name                  = module.resource_group.name
  replication_type                     = var.storage_replication_type
  allowed_ip_addresses                 = local.machine_ip_addresses
  blob_soft_delete_retention_days      = var.storage_soft_delete_retention_days
  container_soft_delete_retention_days = var.storage_soft_delete_retention_days
  tags                                 = local.tags
}

# Keyed by container name, so removing one container never recreates the others.
resource "azurerm_storage_container" "storage" {
  for_each = var.storage_containers

  name                  = each.key
  storage_account_id    = module.storage_account.id
  container_access_type = "private"
}

# Private endpoints for Key Vault and Storage. The web app's endpoint is separate (further down)
# because it can only be created after the web app, which itself waits for these.
module "private_endpoint" {
  source   = "./modules/private_endpoint"
  for_each = local.private_endpoints

  name                 = "pe-${replace(each.key, "_", "-")}-${local.name_prefix}"
  location             = module.resource_group.location
  resource_group_name  = module.resource_group.name
  subnet_id            = module.endpoint_subnet.id
  target_resource_id   = each.value.target_resource_id
  subresource_name     = each.value.subresource_name
  private_dns_zone_ids = [module.private_dns_zone[each.key].id]
  tags                 = local.tags
}

# The web app's identity is created on its own, before the app, so its roles are
# already in place when the app first starts and reads its Key Vault secret.
module "web_app_identity" {
  source = "./modules/user_assigned_identity"

  name                = local.names.web_app_identity
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  tags                = local.tags
}

resource "azurerm_role_assignment" "web_app_key_vault_secrets_user" {
  scope                = module.key_vault.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = module.web_app_identity.principal_id
  principal_type       = "ServicePrincipal"
}

# Scoped to single containers (read on assets, write on logs), not the whole storage account.
resource "azurerm_role_assignment" "web_app_storage_container" {
  for_each = local.web_app_container_roles

  scope                = azurerm_storage_container.storage[each.value.container].id
  role_definition_name = each.value.role
  principal_id         = module.web_app_identity.principal_id
  principal_type       = "ServicePrincipal"
}

# New role assignments can take a few minutes to start working.
# Everything that relies on them waits here first.
resource "time_sleep" "rbac_propagation" {
  create_duration = var.rbac_propagation_wait

  depends_on = [
    module.key_vault,
    azurerm_role_assignment.web_app_key_vault_secrets_user,
    azurerm_role_assignment.web_app_storage_container,
  ]
}

# Writing a secret goes straight to the vault, so it needs the private endpoint and the machine's role.
resource "azurerm_key_vault_secret" "database_connection_string" {
  name         = local.database_secret_name
  key_vault_id = module.key_vault.id
  content_type = "text/plain"

  # Write-only: the value goes to Azure but is never saved in the state file.
  # Bump database_connection_string_version to push a new value.
  value_wo         = var.database_connection_string
  value_wo_version = var.database_connection_string_version

  tags = local.tags

  depends_on = [module.private_endpoint, time_sleep.rbac_propagation]
}

# Same as the secret: this goes straight to the storage account, so it waits for the private endpoints.
module "storage_static_website" {
  source = "./modules/storage_static_website"
  count  = var.storage_static_website.enabled ? 1 : 0

  storage_account_id = module.storage_account.id
  index_document     = var.storage_static_website.index_document
  error_404_document = var.storage_static_website.error_404_document

  depends_on = [module.private_endpoint]
}

module "app_service_plan" {
  source = "./modules/app_service_plan"

  name                = local.names.app_service_plan
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  sku_name            = var.app_service_plan_sku
  worker_count        = var.app_service_plan_worker_count
  tags                = local.tags
}

module "linux_web_app" {
  source = "./modules/linux_web_app"

  name                      = local.names.web_app
  location                  = module.resource_group.location
  resource_group_name       = module.resource_group.name
  service_plan_id           = module.app_service_plan.id
  integration_subnet_id     = module.app_subnet.id
  user_assigned_identity_id = module.web_app_identity.id
  application_stack         = var.web_app_application_stack
  health_check_path         = var.web_app_health_check_path

  app_settings = {
    # App Service resolves this from Key Vault at runtime using the app's managed identity.
    # No version in the URI, so secret updates are picked up without a redeploy.
    DATABASE_CONNECTION_STRING = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault_secret.database_connection_string.versionless_id})"

    # Tells Azure SDKs in the app (DefaultAzureCredential) which managed identity to log in with.
    AZURE_CLIENT_ID = module.web_app_identity.client_id

    STORAGE_BLOB_ENDPOINT = module.storage_account.primary_blob_endpoint
  }

  tags = local.tags

  # Start the app only once its roles work and Key Vault is reachable privately,
  # so the Key Vault reference resolves on the first try.
  depends_on = [module.private_endpoint, time_sleep.rbac_propagation]
}

module "web_app_private_endpoint" {
  source = "./modules/private_endpoint"

  name                 = "pe-web-app-${local.name_prefix}"
  location             = module.resource_group.location
  resource_group_name  = module.resource_group.name
  subnet_id            = module.endpoint_subnet.id
  target_resource_id   = module.linux_web_app.id
  subresource_name     = "sites"
  private_dns_zone_ids = [module.private_dns_zone["web_app"].id]
  tags                 = local.tags
}
