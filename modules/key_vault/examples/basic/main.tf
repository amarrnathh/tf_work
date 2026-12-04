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

data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "example" {
  name     = "rg-example-kv"
  location = "southindia"
}

# Run this from inside a VNet that can reach the vault, because public access is turned off.
module "key_vault" {
  source = "../.."

  name                       = "kv-example-dev-001"
  location                   = azurerm_resource_group.example.location
  resource_group_name        = azurerm_resource_group.example.name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  purge_protection_enabled   = false
  soft_delete_retention_days = 7

  secrets_officer_principal_ids = {
    machine = data.azurerm_client_config.current.object_id
  }
}
