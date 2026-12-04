provider "azurerm" {
  subscription_id     = var.subscription_id
  storage_use_azuread = true
  features {}
}

data "azurerm_client_config" "current" {}

# My public IP, 
data "http" "my_ip" {
  url = "https://ipinfo.io/ip"
}

locals {
  my_ip = trimspace(data.http.my_ip.response_body)
  tags  = merge(var.tags, { project = var.project, environment = var.environment })
}

resource "azurerm_resource_group" "main" {
  name     = "${var.project}-${var.environment}-rg"
  location = var.location
  tags     = local.tags
}

module "vnet" {
  source              = "./modules/vnet"
  prefix              = var.project
  env                 = var.environment
  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  address_space       = var.address_space
  tags                = local.tags
}

resource "azurerm_subnet" "app" {
  name                            = "${var.project}-${var.environment}-app-snet"
  resource_group_name             = azurerm_resource_group.main.name
  virtual_network_name            = module.vnet.name
  address_prefixes                = [var.subnet_prefix]
  default_outbound_access_enabled = true
  service_endpoint {
    service = "Microsoft.KeyVault"
  }
  service_endpoint {
    service = "Microsoft.Storage"
  }
  delegation {
    name = "app-service"
    service_delegation {
      name    = "Microsoft.Web/serverFarms"
      actions = ["Microsoft.Network/virtualNetworks/subnets/action"]
    }
  }
}

module "keyvault" {
  source                   = "./modules/keyvault"
  prefix                   = var.project
  env                      = var.environment
  location                 = var.location
  resource_group_name      = azurerm_resource_group.main.name
  purge_protection_enabled = var.environment == "prod"
  allowed_ip               = local.my_ip
  subnet_id                = azurerm_subnet.app.id
  tags                     = local.tags
}

# So terraform can write the secret.
resource "azurerm_role_assignment" "terraform_kv" {
  scope                = module.keyvault.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

# A new role takes a couple of minutes to work. Without this the first apply fails with 403.
resource "time_sleep" "wait_for_role" {
  create_duration = "120s"
  depends_on      = [azurerm_role_assignment.terraform_kv]
}

resource "azurerm_key_vault_secret" "db" {
  name         = "database-connection-string"
  key_vault_id = module.keyvault.id

  # value_wo is not saved in the state file. Bump the version to change the value.
  value_wo         = var.database_connection_string
  value_wo_version = var.database_connection_string_version

  depends_on = [time_sleep.wait_for_role]
}

module "storage" {
  source              = "./modules/storage"
  prefix              = var.project
  env                 = var.environment
  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  replication_type    = var.storage_replication_type
  containers          = ["assets", "logs"]
  allowed_ip          = local.my_ip
  subnet_id           = azurerm_subnet.app.id
  tags                = local.tags
}

module "webapp" {
  source              = "./modules/webapp"
  prefix              = var.project
  env                 = var.environment
  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  sku                 = var.app_service_plan_sku
  worker_count        = var.app_service_plan_worker_count
  subnet_id           = azurerm_subnet.app.id
  tags                = local.tags
  app_settings = {
    DATABASE_CONNECTION_STRING = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault_secret.db.versionless_id})"
  }
}

# So the web app can read the secret.
resource "azurerm_role_assignment" "app_kv" {
  scope                = module.keyvault.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = module.webapp.principal_id
}

# So the web app can read and write blobs.
resource "azurerm_role_assignment" "app_storage" {
  scope                = module.storage.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = module.webapp.principal_id
}
