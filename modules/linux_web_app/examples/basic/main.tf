terraform {
  required_version = ">= 1.11.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16"
    }
  }
}

provider "azurerm" {
  features {}
  storage_use_azuread = true
}

resource "azurerm_resource_group" "example" {
  name     = "rg-example-app"
  location = "southindia"
}

resource "azurerm_virtual_network" "example" {
  name                = "vnet-example"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
  address_space       = ["10.10.0.0/24"]
}

resource "azurerm_subnet" "app" {
  name                 = "snet-app-example"
  resource_group_name  = azurerm_resource_group.example.name
  virtual_network_name = azurerm_virtual_network.example.name
  address_prefixes     = ["10.10.0.0/26"]

  delegation {
    name = "app-service"

    service_delegation {
      name    = "Microsoft.Web/serverFarms"
      actions = ["Microsoft.Network/virtualNetworks/subnets/action"]
    }
  }
}

resource "azurerm_service_plan" "example" {
  name                = "asp-example"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
  os_type             = "Linux"
  sku_name            = "B1"
}

resource "azurerm_user_assigned_identity" "example" {
  name                = "id-app-example"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
}

module "linux_web_app" {
  source = "../.."

  name                      = "app-example-dev-001"
  location                  = azurerm_resource_group.example.location
  resource_group_name       = azurerm_resource_group.example.name
  service_plan_id           = azurerm_service_plan.example.id
  integration_subnet_id     = azurerm_subnet.app.id
  user_assigned_identity_id = azurerm_user_assigned_identity.example.id
  application_stack         = { python_version = "3.12" }

  app_settings = {
    # Replace with a real secret URI. The app identity needs Key Vault Secrets User on the vault.
    DATABASE_CONNECTION_STRING = "@Microsoft.KeyVault(SecretUri=https://kv-example.vault.azure.net/secrets/database-connection-string)"
  }
}
